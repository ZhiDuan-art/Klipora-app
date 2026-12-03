import Foundation
import Network

// MARK: - Klipora Local Streamable HTTP MCP Server (127.0.0.1 loopback only)

@MainActor
final class KliporaMCPServer: ObservableObject {
    static let shared = KliporaMCPServer()

    @Published private(set) var isRunning: Bool = false
    @Published private(set) var boundPort: Int? = nil
    @Published private(set) var lastError: String? = nil
    @Published private(set) var requestCount: Int = 0

    private weak var studio: Studio?
    private var listener: NWListener?
    private let networkQueue = DispatchQueue(label: "local.klipora.mcp.network", qos: .userInitiated)
    private let connectionTracker = MCPConnectionTracker()
    private var validSessions: Set<String> = []

    private init() {}

    func attach(studio: Studio) {
        self.studio = studio
    }

    func start(port: Int) {
        let clampedPort = (1024...65535).contains(port) ? port : 17499
        if isRunning, boundPort == clampedPort, listener != nil {
            return
        }
        stop()

        guard let nwPort = NWEndpoint.Port(rawValue: UInt16(clampedPort)) else {
            lastError = "無效的連接埠：\(clampedPort)"
            isRunning = false
            return
        }

        do {
            let params = NWParameters.tcp
            params.allowLocalEndpointReuse = true
            params.requiredLocalEndpoint = NWEndpoint.hostPort(host: .ipv4(.loopback), port: nwPort)

            let newListener = try NWListener(using: params)
            self.listener = newListener
            self.lastError = nil

            newListener.stateUpdateHandler = { [weak self] state in
                Task { @MainActor [weak self] in
                    guard let self, self.listener === newListener else { return }
                    switch state {
                    case .ready:
                        self.isRunning = true
                        self.boundPort = clampedPort
                        self.lastError = nil
                    case .failed(let err):
                        self.isRunning = false
                        self.boundPort = nil
                        self.lastError = "MCP 伺服器啟動失敗（Port \(clampedPort)）：\(err.localizedDescription)"
                        newListener.cancel()
                        self.listener = nil
                    case .cancelled:
                        self.isRunning = false
                        self.boundPort = nil
                    default:
                        break
                    }
                }
            }

            newListener.newConnectionHandler = { [weak self] connection in
                self?.handleIncomingConnection(connection)
            }

            newListener.start(queue: networkQueue)
        } catch {
            self.isRunning = false
            self.boundPort = nil
            self.lastError = "無法綁定 127.0.0.1:\(clampedPort)：\(error.localizedDescription)"
        }
    }

    func stop() {
        listener?.stateUpdateHandler = nil
        listener?.newConnectionHandler = nil
        listener?.cancel()
        listener = nil
        isRunning = false
        boundPort = nil
        validSessions.removeAll()
        let tracker = connectionTracker
        networkQueue.async {
            tracker.cancelAll()
        }
    }

    // MARK: - Connection & HTTP/1.1 Framing

    nonisolated private static let maxHeaderBytes = 64 * 1024
    nonisolated private static let maxBodyBytes = 2 * 1024 * 1024

    nonisolated private func handleIncomingConnection(_ connection: NWConnection) {
        let tracker = connectionTracker
        let queue = networkQueue
        let state = MCPConnectionState(connection: connection, queue: queue) { [weak tracker] closedState in
            queue.async {
                tracker?.remove(closedState)
            }
        }
        tracker.add(state)
        connection.start(queue: networkQueue)

        // Idle timeout guard (15 seconds) so hung clients never leak file descriptors
        let timeoutWork = DispatchWorkItem { [weak state] in
            state?.finishWithError(statusCode: 408, statusText: "Request Timeout", body: #"{"error":"Request timeout"}"#)
        }
        state.timeoutWork = timeoutWork
        networkQueue.asyncAfter(deadline: .now() + 15.0, execute: timeoutWork)

        receiveNextChunk(state: state)
    }

    nonisolated private func receiveNextChunk(state: MCPConnectionState) {
        state.connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] data, _, isComplete, error in
            guard let self else {
                state.cancel()
                return
            }
            if state.isFinished { return }
            if let error {
                _ = error
                state.cancel()
                return
            }
            if let data, !data.isEmpty {
                state.buffer.append(data)
            }

            switch Self.tryParseHTTPRequest(from: state.buffer) {
            case .needMoreData:
                if isComplete {
                    state.finishWithError(statusCode: 400, statusText: "Bad Request", body: #"{"error":"Incomplete HTTP request"}"#)
                } else {
                    self.receiveNextChunk(state: state)
                }
            case .invalid(let status, let text, let message):
                state.finishWithError(statusCode: status, statusText: text, body: Self.jsonErrorString(message))
            case .parsed(let request):
                state.timeoutWork?.cancel()
                Task { @MainActor [weak self] in
                    guard let self else {
                        state.cancelOnQueue()
                        return
                    }
                    let response = await self.routeHTTPRequest(request)
                    self.networkQueue.async {
                        state.send(response: response)
                    }
                }
            }
        }
    }

    // MARK: - HTTP Routing & Security Checks

    private func routeHTTPRequest(_ req: MCPHTTPRequest) async -> MCPHTTPResponse {
        // Reject any in-flight request if automation was disabled while socket was open
        guard isRunning && PortabilitySetupManager.shared.automationEnabled else {
            return .json(status: 503, statusText: "Service Unavailable", body: #"{"error":"Automation server is disabled"}"#)
        }

        // DNS rebinding guard: validate Host & Origin headers (must be loopback if present)
        if let host = req.headers["host"], !Self.isLoopbackHostHeader(host) {
            return .json(status: 403, statusText: "Forbidden", body: #"{"error":"Forbidden Host header"}"#)
        }
        if let origin = req.headers["origin"], !Self.isLoopbackOriginHeader(origin) {
            return .json(status: 403, statusText: "Forbidden", body: #"{"error":"Forbidden Origin header"}"#)
        }

        let pathOnly = req.target.split(separator: "?", maxSplits: 1).first.map(String.init) ?? req.target

        // Public local health probe (no sensitive data)
        if req.method == "GET" && pathOnly == "/health" {
            let payload: [String: Any] = [
                "status": "ok",
                "service": "klipora-mcp",
                "version": Self.appVersionString(),
                "tools": Self.toolDefinitions().count
            ]
            return .jsonObject(status: 200, statusText: "OK", object: payload)
        }

        guard pathOnly == "/mcp" else {
            return .json(status: 404, statusText: "Not Found", body: #"{"error":"Not found. Use POST /mcp or GET /health."}"#)
        }

        if req.method == "OPTIONS" {
            return MCPHTTPResponse(
                statusCode: 204,
                statusText: "No Content",
                headers: [
                    "Allow": "POST, DELETE, OPTIONS",
                    "Access-Control-Allow-Methods": "POST, DELETE, OPTIONS",
                    "Access-Control-Allow-Headers": "Authorization, Content-Type, Accept, Mcp-Session-Id"
                ],
                body: Data()
            )
        }

        // Authenticate Bearer token for all /mcp operations
        let expectedToken = PortabilitySetupManager.shared.automationToken
        guard Self.verifyBearerToken(authHeader: req.headers["authorization"], expected: expectedToken) else {
            return MCPHTTPResponse(
                statusCode: 401,
                statusText: "Unauthorized",
                headers: [
                    "Content-Type": "application/json; charset=utf-8",
                    "WWW-Authenticate": "Bearer realm=\"Klipora MCP\""
                ],
                body: Data(#"{"jsonrpc":"2.0","error":{"code":-32001,"message":"Unauthorized: invalid or missing Bearer token"},"id":null}"#.utf8)
            )
        }

        if req.method == "GET" {
            return MCPHTTPResponse(
                statusCode: 405,
                statusText: "Method Not Allowed",
                headers: [
                    "Allow": "POST, DELETE",
                    "Content-Type": "application/json; charset=utf-8"
                ],
                body: Data(#"{"error":"Use POST /mcp for Streamable HTTP JSON-RPC requests."}"#.utf8)
            )
        }

        let incomingSessionID = req.headers["mcp-session-id"]?.trimmingCharacters(in: .whitespacesAndNewlines)

        if req.method == "DELETE" {
            guard let sid = incomingSessionID, !sid.isEmpty, validSessions.remove(sid) != nil else {
                return .json(status: 404, statusText: "Not Found", body: #"{"error":"Unknown or already terminated MCP session"}"#)
            }
            return .jsonObject(status: 200, statusText: "OK", object: ["status": "session_closed"])
        }

        guard req.method == "POST" else {
            return MCPHTTPResponse(
                statusCode: 405,
                statusText: "Method Not Allowed",
                headers: ["Allow": "POST, DELETE"],
                body: Data()
            )
        }

        // Parse JSON-RPC 2.0 body (single object or batch array)
        guard !req.body.isEmpty,
              let parsed = try? JSONSerialization.jsonObject(with: req.body, options: []) else {
            return .jsonObject(
                status: 400,
                statusText: "Bad Request",
                object: Self.rpcError(id: NSNull(), code: -32700, message: "Parse error: invalid JSON")
            )
        }

        // Validate Mcp-Session-Id per MCP Streamable HTTP 2025-03-26 when provided on non-initialize calls
        let isInitializeCall: Bool = {
            if let single = parsed as? [String: Any] {
                return (single["method"] as? String) == "initialize"
            }
            if let batch = parsed as? [[String: Any]] {
                return batch.contains { ($0["method"] as? String) == "initialize" }
            }
            return false
        }()

        if !isInitializeCall, let sid = incomingSessionID, !sid.isEmpty {
            guard validSessions.contains(sid) else {
                return .json(status: 404, statusText: "Not Found", body: #"{"error":"MCP session not found or terminated"}"#)
            }
        }

        requestCount += 1

        if let single = parsed as? [String: Any] {
            var responseSessionID = incomingSessionID
            if (single["method"] as? String) == "initialize" {
                let freshSID = UUID().uuidString
                validSessions.insert(freshSID)
                responseSessionID = freshSID
            }
            if let rpcResponse = await handleJSONRPCMessage(single) {
                var extra: [String: String] = [:]
                if let sid = responseSessionID, !sid.isEmpty {
                    extra["Mcp-Session-Id"] = sid
                }
                return .jsonObject(status: 200, statusText: "OK", object: rpcResponse, extraHeaders: extra)
            } else {
                var extra: [String: String] = [:]
                if let sid = responseSessionID, !sid.isEmpty {
                    extra["Mcp-Session-Id"] = sid
                }
                return MCPHTTPResponse(
                    statusCode: 202,
                    statusText: "Accepted",
                    headers: extra,
                    body: Data()
                )
            }
        } else if let batch = parsed as? [[String: Any]], !batch.isEmpty {
            var responseSessionID = incomingSessionID
            var responses: [[String: Any]] = []
            for item in batch {
                if (item["method"] as? String) == "initialize" {
                    let freshSID = UUID().uuidString
                    validSessions.insert(freshSID)
                    responseSessionID = freshSID
                }
                if let resp = await handleJSONRPCMessage(item) {
                    responses.append(resp)
                }
            }
            var extra: [String: String] = [:]
            if let sid = responseSessionID, !sid.isEmpty {
                extra["Mcp-Session-Id"] = sid
            }
            if responses.isEmpty {
                return MCPHTTPResponse(
                    statusCode: 202,
                    statusText: "Accepted",
                    headers: extra,
                    body: Data()
                )
            }
            let data = (try? JSONSerialization.data(withJSONObject: responses, options: [])) ?? Data("[]".utf8)
            extra["Content-Type"] = "application/json; charset=utf-8"
            return MCPHTTPResponse(
                statusCode: 200,
                statusText: "OK",
                headers: extra,
                body: data
            )
        } else {
            return .jsonObject(
                status: 400,
                statusText: "Bad Request",
                object: Self.rpcError(id: NSNull(), code: -32600, message: "Invalid Request")
            )
        }
    }

    // MARK: - MCP JSON-RPC 2.0 Dispatcher

    private func handleJSONRPCMessage(_ message: [String: Any]) async -> [String: Any]? {
        guard let method = message["method"] as? String else {
            if let id = message["id"] {
                return Self.rpcError(id: id, code: -32600, message: "Invalid Request: missing method")
            }
            return nil
        }

        let hasID = message.keys.contains("id")
        let idValue: Any = message["id"] ?? NSNull()
        let params = (message["params"] as? [String: Any]) ?? [:]

        // Notifications have no "id" and must NOT receive a JSON-RPC response body
        if !hasID || method.hasPrefix("notifications/") {
            return nil
        }

        switch method {
        case "initialize":
            let requestedVersion = (params["protocolVersion"] as? String) ?? "2025-03-26"
            let supported = ["2025-03-26", "2024-11-05"]
            let negotiated = supported.contains(requestedVersion) ? requestedVersion : "2025-03-26"
            let result: [String: Any] = [
                "protocolVersion": negotiated,
                "capabilities": [
                    "tools": [
                        "listChanged": false
                    ]
                ],
                "serverInfo": [
                    "name": "klipora",
                    "version": Self.appVersionString()
                ],
                "instructions": "Klipora local Apple Silicon video studio MCP server. Use klipora_get_status and klipora_get_project_snapshot to inspect the active workspace, klipora_get_output_directory to locate today's Jobs folder, and klipora_import_media / klipora_assemble_timeline / klipora_export_timeline to drive the live multitrack editor."
            ]
            return Self.rpcResult(id: idValue, result: result)

        case "ping":
            return Self.rpcResult(id: idValue, result: [:])

        case "tools/list":
            return Self.rpcResult(id: idValue, result: ["tools": Self.toolDefinitions()])

        case "resources/list":
            return Self.rpcResult(id: idValue, result: ["resources": []])

        case "prompts/list":
            return Self.rpcResult(id: idValue, result: ["prompts": []])

        case "tools/call":
            guard let toolName = params["name"] as? String, !toolName.isEmpty else {
                return Self.rpcError(id: idValue, code: -32602, message: "Missing tool name")
            }
            let args = (params["arguments"] as? [String: Any]) ?? [:]
            let toolResult = await executeTool(name: toolName, arguments: args)
            return Self.rpcResult(id: idValue, result: toolResult)

        default:
            return Self.rpcError(id: idValue, code: -32601, message: "Method not found: \(method)")
        }
    }

    // MARK: - Tool Implementations (@MainActor)

    private func executeTool(name: String, arguments: [String: Any]) async -> [String: Any] {
        switch name {
        case "klipora_get_status":
            let setup = PortabilitySetupManager.shared
            var payload: [String: Any] = [
                "appVersion": Self.appVersionString(),
                "mcpEndpoint": setup.automationEndpoint,
                "outputDirectory": setup.todayDatedFolderPath,
                "voiceboxPort": setup.voiceboxPort
            ]
            if let studio {
                let mt = studio.project.multitrack
                let layout = studio.currentMultitrackLayout()
                payload["workspace"] = studio.workspace.rawValue
                payload["projectPath"] = studio.projectURL?.path ?? ""
                payload["aspect"] = studio.timelineOutput.aspect
                payload["mediaCount"] = studio.project.media.count
                payload["timelineDurationSeconds"] = (layout.totalDuration * 1000).rounded() / 1000
                payload["videoTrackCount"] = mt?.videoTracks.count ?? 0
                payload["audioTrackCount"] = mt?.audioTracks.count ?? 0
                payload["textTrackCount"] = mt?.textTracks.count ?? 0
                payload["statusMessage"] = studio.status
            } else {
                payload["studioAttached"] = false
            }
            return Self.toolJSONResult(payload)

        case "klipora_get_project_snapshot":
            guard let studio else {
                return Self.toolErrorResult("Klipora main window is not attached yet.")
            }
            let mt = studio.project.multitrack
            let vTracks: [[String: Any]] = (mt?.videoTracks ?? []).enumerated().map { idx, t in
                [
                    "trackIndex": idx,
                    "name": t.name,
                    "clips": t.clips.map { c -> [String: Any] in
                        [
                            "path": c.path,
                            "timelineStart": c.timelineStart,
                            "start": c.start,
                            "end": c.end,
                            "volume": c.volume,
                            "speed": c.speed
                        ]
                    }
                ]
            }
            let aTracks: [[String: Any]] = (mt?.audioTracks ?? []).enumerated().map { idx, t in
                [
                    "trackIndex": idx,
                    "name": t.name,
                    "clips": t.clips.map { c -> [String: Any] in
                        [
                            "path": c.path,
                            "timelineStart": c.timelineStart,
                            "sourceStart": c.sourceStart,
                            "volume": c.volume
                        ]
                    }
                ]
            }
            let tTracks: [[String: Any]] = (mt?.textTracks ?? []).enumerated().map { idx, t in
                [
                    "trackIndex": idx,
                    "name": t.name,
                    "subtitles": t.clips.map { c -> [String: Any] in
                        [
                            "text": c.text,
                            "timelineStart": c.timelineStart,
                            "duration": c.duration
                        ]
                    }
                ]
            }
            let snapshot: [String: Any] = [
                "projectPath": studio.projectURL?.path ?? "",
                "workspace": studio.workspace.rawValue,
                "aspect": studio.timelineOutput.aspect,
                "totalDurationSeconds": (studio.currentMultitrackLayout().totalDuration * 1000).rounded() / 1000,
                "mediaLibrary": studio.project.media,
                "videoTracks": vTracks,
                "audioTracks": aTracks,
                "textTracks": tTracks
            ]
            return Self.toolJSONResult(snapshot)

        case "klipora_switch_workspace":
            guard let studio else {
                return Self.toolErrorResult("Klipora main window is not attached yet.")
            }
            guard let raw = (arguments["workspace"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                  let target = Workspace(rawValue: raw) else {
                return Self.toolErrorResult("Invalid workspace. Expected one of: create, generate, edit.")
            }
            studio.workspace = target
            return Self.toolJSONResult(["switchedTo": target.rawValue])

        case "klipora_import_media":
            guard let studio else {
                return Self.toolErrorResult("Klipora main window is not attached yet.")
            }
            let rawPaths = (arguments["paths"] as? [String]) ?? []
            guard !rawPaths.isEmpty else {
                return Self.toolErrorResult("Provide a non-empty array of local file paths in 'paths'.")
            }
            let fm = FileManager.default
            var existing: [String] = []
            var missing: [String] = []
            for p in rawPaths {
                let expanded = (p as NSString).expandingTildeInPath
                if fm.fileExists(atPath: expanded) {
                    existing.append(expanded)
                } else {
                    missing.append(p)
                }
            }
            guard !existing.isEmpty else {
                return Self.toolErrorResult("None of the specified files exist: \(missing.joined(separator: ", "))")
            }
            let switchTarget: Workspace? = (arguments["switchToEdit"] as? Bool) == true ? .edit : nil
            studio.importPaths(existing, selectingIn: switchTarget)
            return Self.toolJSONResult([
                "imported": existing,
                "missing": missing,
                "mediaLibraryCount": studio.project.media.count
            ])

        case "klipora_assemble_timeline":
            guard let studio else {
                return Self.toolErrorResult("Klipora main window is not attached yet.")
            }
            let normalized = Self.normalizeTimelineActionArguments(arguments)
            let summary = CreativeAgentManager.shared.applyCreativeTimelineActions(normalized, app: studio)
            let completed = await CreativeAgentManager.shared.awaitActiveAssembly()
            guard completed else {
                return Self.toolErrorResult("Timeline assembly was cancelled or superseded before completion.")
            }
            let finalDuration = (studio.currentMultitrackLayout().totalDuration * 1000).rounded() / 1000
            return Self.toolJSONResult([
                "status": "completed",
                "summary": summary,
                "workspace": studio.workspace.rawValue,
                "aspect": studio.timelineOutput.aspect,
                "totalDurationSeconds": finalDuration
            ])

        case "klipora_export_timeline":
            guard let studio else {
                return Self.toolErrorResult("Klipora main window is not attached yet.")
            }
            guard !studio.busy else {
                return Self.toolErrorResult("Klipora is currently busy with another task; wait for it to finish before exporting.")
            }
            let layout = studio.currentMultitrackLayout()
            guard !layout.isEmpty, layout.totalDuration > 0.01 else {
                return Self.toolErrorResult("Timeline is empty; add clips before exporting.")
            }
            if layout.hasInvalidTransitions {
                return Self.toolErrorResult("Timeline has transitions longer than adjacent clips; fix transitions before exporting.")
            }
            if let dims = studio.timelineOutput.dimensions {
                guard let px = dims.pixels,
                      let w = px["width"], let h = px["height"],
                      w >= 64, w <= 4096, h >= 64, h <= 4096,
                      w.isMultiple(of: 2), h.isMultiple(of: 2) else {
                    return Self.toolErrorResult("Invalid custom export dimensions; width and height must be even integers between 64 and 4096.")
                }
            }
            studio.export()
            return Self.toolJSONResult([
                "status": "save_dialog_opened",
                "timelineDurationSeconds": (layout.totalDuration * 1000).rounded() / 1000,
                "note": "Opened Klipora's native macOS save dialog for the user to pick the destination MP4 and confirm export."
            ])

        case "klipora_open_project":
            guard let studio else {
                return Self.toolErrorResult("Klipora main window is not attached yet.")
            }
            guard let rawPath = arguments["path"] as? String, !rawPath.isEmpty else {
                return Self.toolErrorResult("Missing required parameter 'path'.")
            }
            let expanded = (rawPath as NSString).expandingTildeInPath
            guard FileManager.default.fileExists(atPath: expanded) else {
                return Self.toolErrorResult("Project file not found: \(expanded)")
            }
            studio.openProject(at: URL(fileURLWithPath: expanded))
            return Self.toolJSONResult([
                "status": "opened",
                "path": expanded
            ])

        case "klipora_list_skills":
            let skills: [[String: Any]] = LocalSkillRegistry.shared.skills.map { s in
                [
                    "id": s.id,
                    "name": s.name,
                    "description": s.description,
                    "origin": s.origin.rawValue,
                    "hasScripts": s.hasScripts,
                    "directoryPath": s.directoryPath,
                    "skillFilePath": s.skillFilePath
                ]
            }
            return Self.toolJSONResult([
                "count": skills.count,
                "skills": skills
            ])

        case "klipora_get_output_directory":
            let path = PortabilitySetupManager.shared.todayDatedFolderPath
            try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
            return Self.toolJSONResult([
                "todayOutputDirectory": path,
                "outputRootDirectory": PortabilitySetupManager.shared.outputRootPath
            ])

        default:
            return Self.toolErrorResult("Unknown tool: \(name)")
        }
    }

    // Normalize optional alias keys (e.g. timelineStart -> start) so CreativeAgentManager.applyCreativeTimelineActions
    // receives the exact fields it expects.
    nonisolated private static func normalizeTimelineActionArguments(_ args: [String: Any]) -> [String: Any] {
        var out = args
        func normalizeArray(_ key: String) {
            guard var items = out[key] as? [[String: Any]] else { return }
            for i in items.indices {
                if items[i]["start"] == nil, let ts = items[i]["timelineStart"] {
                    items[i]["start"] = ts
                }
            }
            out[key] = items
        }
        normalizeArray("videoClips")
        normalizeArray("audioClips")
        normalizeArray("subtitles")
        return out
    }

    // MARK: - Tool Schemas

    nonisolated static func toolDefinitions() -> [[String: Any]] {
        [
            [
                "name": "klipora_get_status",
                "description": "Get Klipora app version, active workspace (create/generate/edit), open project path, aspect ratio, timeline duration, track counts, and today's output directory.",
                "inputSchema": [
                    "type": "object",
                    "properties": [:],
                    "additionalProperties": false
                ]
            ],
            [
                "name": "klipora_get_project_snapshot",
                "description": "Return a complete JSON snapshot of the active Klipora project including mediaLibrary, videoTracks, audioTracks, textTracks (subtitles), and total duration.",
                "inputSchema": [
                    "type": "object",
                    "properties": [:],
                    "additionalProperties": false
                ]
            ],
            [
                "name": "klipora_switch_workspace",
                "description": "Switch the active Klipora UI tab between 'create', 'generate', and 'edit'.",
                "inputSchema": [
                    "type": "object",
                    "properties": [
                        "workspace": [
                            "type": "string",
                            "enum": ["create", "generate", "edit"],
                            "description": "Target Klipora workspace."
                        ]
                    ],
                    "required": ["workspace"],
                    "additionalProperties": false
                ]
            ],
            [
                "name": "klipora_import_media",
                "description": "Import one or more local image, video, or audio file paths into the active Klipora project's Media Library.",
                "inputSchema": [
                    "type": "object",
                    "properties": [
                        "paths": [
                            "type": "array",
                            "items": ["type": "string"],
                            "description": "Absolute local file paths to import."
                        ],
                        "switchToEdit": [
                            "type": "boolean",
                            "description": "If true, switch to the Edit workspace after importing."
                        ]
                    ],
                    "required": ["paths"],
                    "additionalProperties": false
                ]
            ],
            [
                "name": "klipora_assemble_timeline",
                "description": "Assemble or update clips on Klipora's live multitrack timeline (videoClips, audioClips, replaceAudioClips, subtitles) and await completion before returning.",
                "inputSchema": [
                    "type": "object",
                    "properties": [
                        "clearExisting": ["type": "boolean", "description": "Clear existing timeline tracks before assembling."],
                        "aspect": ["type": "string", "description": "Target aspect ratio, e.g. '16:9', '9:16', '1:1'."],
                        "preserveOffsets": ["type": "boolean", "description": "Preserve explicit start offsets when appending."],
                        "switchToEdit": ["type": "boolean", "description": "Switch to Edit workspace so changes appear live."],
                        "autoExport": ["type": "boolean", "description": "Automatically open export dialog after assembly."],
                        "videoClips": [
                            "type": "array",
                            "items": [
                                "type": "object",
                                "properties": [
                                    "path": ["type": "string"],
                                    "trackIndex": ["type": "integer"],
                                    "start": ["type": "number", "description": "Placement time on timeline in seconds."],
                                    "trimStart": ["type": "number", "description": "Source trim-in seconds."],
                                    "trimEnd": ["type": "number", "description": "Source trim-out seconds."],
                                    "duration": ["type": "number", "description": "Desired clip duration in seconds (used if trimEnd omitted)."],
                                    "volume": ["type": "number"],
                                    "speed": ["type": "number"],
                                    "filterPreset": ["type": "string"]
                                ],
                                "required": ["path"]
                            ]
                        ],
                        "audioClips": [
                            "type": "array",
                            "items": [
                                "type": "object",
                                "properties": [
                                    "path": ["type": "string"],
                                    "trackIndex": ["type": "integer"],
                                    "start": ["type": "number", "description": "Placement time on timeline in seconds."],
                                    "sourceStart": ["type": "number", "description": "Source trim-in seconds."],
                                    "sourceEnd": ["type": "number", "description": "Source trim-out seconds."],
                                    "volume": ["type": "number"],
                                    "fadeIn": ["type": "number"],
                                    "fadeOut": ["type": "number"]
                                ],
                                "required": ["path"]
                            ]
                        ],
                        "subtitles": [
                            "type": "array",
                            "items": [
                                "type": "object",
                                "properties": [
                                    "text": ["type": "string"],
                                    "start": ["type": "number", "description": "Placement time on timeline in seconds."],
                                    "duration": ["type": "number", "description": "Subtitle display duration in seconds."]
                                ],
                                "required": ["text"]
                            ]
                        ]
                    ]
                ]
            ],
            [
                "name": "klipora_export_timeline",
                "description": "Validate the active multitrack timeline and open Klipora's native macOS save dialog to export the final MP4.",
                "inputSchema": [
                    "type": "object",
                    "properties": [:],
                    "additionalProperties": false
                ]
            ],
            [
                "name": "klipora_open_project",
                "description": "Open an existing Klipora .studio.json project file.",
                "inputSchema": [
                    "type": "object",
                    "properties": [
                        "path": ["type": "string", "description": "Absolute path to the .studio.json project file."]
                    ],
                    "required": ["path"],
                    "additionalProperties": false
                ]
            ],
            [
                "name": "klipora_list_skills",
                "description": "List all local Skills discovered by Klipora across Codex, Claude Code, Antigravity, and Klipora.",
                "inputSchema": [
                    "type": "object",
                    "properties": [:],
                    "additionalProperties": false
                ]
            ],
            [
                "name": "klipora_get_output_directory",
                "description": "Return today's unified Klipora output directory (~/Library/Application Support/Klipora/Jobs/YYYY-MM-DD), creating it if needed.",
                "inputSchema": [
                    "type": "object",
                    "properties": [:],
                    "additionalProperties": false
                ]
            ]
        ]
    }

    // MARK: - Helpers (Auth, HTTP Parser, JSON-RPC Formatting)

    nonisolated private static func appVersionString() -> String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.2.6"
    }

    nonisolated static func verifyBearerToken(authHeader: String?, expected: String) -> Bool {
        guard let authHeader, !expected.isEmpty else { return false }
        let trimmed = authHeader.trimmingCharacters(in: .whitespacesAndNewlines)
        let prefix = "bearer "
        guard trimmed.lowercased().hasPrefix(prefix) else { return false }
        let candidate = String(trimmed.dropFirst(prefix.count)).trimmingCharacters(in: .whitespacesAndNewlines)
        let a = Array(candidate.utf8)
        let b = Array(expected.utf8)
        guard a.count == b.count, !a.isEmpty else { return false }
        var diff: UInt8 = 0
        for i in 0..<a.count {
            diff |= (a[i] ^ b[i])
        }
        return diff == 0
    }

    nonisolated static func isLoopbackHostHeader(_ rawHost: String) -> Bool {
        let h = rawHost.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if h == "127.0.0.1" || h.hasPrefix("127.0.0.1:") { return true }
        if h == "localhost" || h.hasPrefix("localhost:") { return true }
        if h == "[::1]" || h.hasPrefix("[::1]:") { return true }
        return false
    }

    nonisolated static func isLoopbackOriginHeader(_ rawOrigin: String) -> Bool {
        guard let url = URL(string: rawOrigin.trimmingCharacters(in: .whitespacesAndNewlines)),
              let host = url.host?.lowercased() else {
            return false
        }
        return host == "127.0.0.1" || host == "localhost" || host == "::1"
    }

    nonisolated private static func rpcResult(id: Any, result: Any) -> [String: Any] {
        ["jsonrpc": "2.0", "id": id, "result": result]
    }

    nonisolated private static func rpcError(id: Any, code: Int, message: String) -> [String: Any] {
        ["jsonrpc": "2.0", "id": id, "error": ["code": code, "message": message]]
    }

    nonisolated private static func toolJSONResult(_ object: Any) -> [String: Any] {
        let text: String
        if let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]),
           let str = String(data: data, encoding: .utf8) {
            text = str
        } else {
            text = "{}"
        }
        return [
            "content": [["type": "text", "text": text]],
            "isError": false
        ]
    }

    nonisolated private static func toolErrorResult(_ message: String) -> [String: Any] {
        [
            "content": [["type": "text", "text": message]],
            "isError": true
        ]
    }

    nonisolated private static func jsonErrorString(_ message: String) -> String {
        if let data = try? JSONSerialization.data(withJSONObject: ["error": message], options: []),
           let str = String(data: data, encoding: .utf8) {
            return str
        }
        return #"{"error":"Bad request"}"#
    }

    nonisolated private static func tryParseHTTPRequest(from buffer: Data) -> MCPHTTPParseResult {
        let delimiter = Data([0x0D, 0x0A, 0x0D, 0x0A]) // \r\n\r\n
        guard let headerRange = buffer.range(of: delimiter) else {
            if buffer.count > maxHeaderBytes {
                return .invalid(431, "Request Header Fields Too Large", "Headers exceed limit")
            }
            return .needMoreData
        }

        let headerData = buffer[..<headerRange.lowerBound]
        guard let headerString = String(data: headerData, encoding: .utf8) else {
            return .invalid(400, "Bad Request", "Invalid UTF-8 in HTTP headers")
        }

        let lines = headerString.components(separatedBy: "\r\n")
        guard let requestLine = lines.first, !requestLine.isEmpty else {
            return .invalid(400, "Bad Request", "Missing HTTP request line")
        }

        let parts = requestLine.split(separator: " ", omittingEmptySubsequences: true)
        guard parts.count >= 2 else {
            return .invalid(400, "Bad Request", "Malformed HTTP request line")
        }

        let method = String(parts[0]).uppercased()
        let target = String(parts[1])

        var headers: [String: String] = [:]
        for line in lines.dropFirst() {
            if let colon = line.firstIndex(of: ":") {
                let key = line[..<colon].trimmingCharacters(in: .whitespaces).lowercased()
                let value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
                if !key.isEmpty {
                    headers[key] = value
                }
            }
        }

        if let te = headers["transfer-encoding"], !te.isEmpty {
            return .invalid(400, "Bad Request", "Chunked transfer-encoding is not supported; send Content-Length.")
        }

        var contentLength = 0
        if let clRaw = headers["content-length"] {
            guard let parsedCL = Int(clRaw), parsedCL >= 0 else {
                return .invalid(400, "Bad Request", "Invalid Content-Length header")
            }
            if parsedCL > maxBodyBytes {
                return .invalid(413, "Payload Too Large", "Request body exceeds 2 MiB limit")
            }
            contentLength = parsedCL
        }

        let bodyStart = headerRange.upperBound
        let availableBody = buffer.count - bodyStart
        if availableBody < contentLength {
            return .needMoreData
        }

        let body = contentLength > 0 ? Data(buffer[bodyStart..<(bodyStart + contentLength)]) : Data()
        return .parsed(MCPHTTPRequest(method: method, target: target, headers: headers, body: body))
    }
}

// MARK: - Internal HTTP Support Types

private struct MCPHTTPRequest {
    let method: String
    let target: String
    let headers: [String: String]
    let body: Data
}

private enum MCPHTTPParseResult {
    case needMoreData
    case invalid(Int, String, String)
    case parsed(MCPHTTPRequest)
}

private struct MCPHTTPResponse {
    let statusCode: Int
    let statusText: String
    let headers: [String: String]
    let body: Data

    static func json(status: Int, statusText: String, body: String, extraHeaders: [String: String] = [:]) -> MCPHTTPResponse {
        var h = extraHeaders
        h["Content-Type"] = "application/json; charset=utf-8"
        return MCPHTTPResponse(statusCode: status, statusText: statusText, headers: h, body: Data(body.utf8))
    }

    static func jsonObject(status: Int, statusText: String, object: Any, extraHeaders: [String: String] = [:]) -> MCPHTTPResponse {
        let data = (try? JSONSerialization.data(withJSONObject: object, options: [])) ?? Data("{}".utf8)
        var h = extraHeaders
        h["Content-Type"] = "application/json; charset=utf-8"
        return MCPHTTPResponse(statusCode: status, statusText: statusText, headers: h, body: data)
    }

    func serialized() -> Data {
        var head = "HTTP/1.1 \(statusCode) \(statusText)\r\n"
        var allHeaders = headers
        allHeaders["Content-Length"] = "\(body.count)"
        allHeaders["Connection"] = "close"
        allHeaders["Cache-Control"] = "no-store"
        for (k, v) in allHeaders {
            head += "\(k): \(v)\r\n"
        }
        head += "\r\n"
        var out = Data(head.utf8)
        out.append(body)
        return out
    }
}

private final class MCPConnectionTracker: @unchecked Sendable {
    private var connections: [ObjectIdentifier: MCPConnectionState] = [:]

    func add(_ state: MCPConnectionState) {
        connections[ObjectIdentifier(state)] = state
    }

    func remove(_ state: MCPConnectionState) {
        connections.removeValue(forKey: ObjectIdentifier(state))
    }

    func cancelAll() {
        let snapshot = Array(connections.values)
        connections.removeAll()
        for state in snapshot {
            state.cancel()
        }
    }
}

private final class MCPConnectionState: @unchecked Sendable {
    let connection: NWConnection
    let queue: DispatchQueue
    var buffer = Data()
    var timeoutWork: DispatchWorkItem?
    var isFinished = false
    private let onClosed: (MCPConnectionState) -> Void

    init(connection: NWConnection, queue: DispatchQueue, onClosed: @escaping (MCPConnectionState) -> Void) {
        self.connection = connection
        self.queue = queue
        self.onClosed = onClosed
    }

    func send(response: MCPHTTPResponse) {
        guard !isFinished else { return }
        isFinished = true
        timeoutWork?.cancel()
        let payload = response.serialized()
        // Strongly retain `self` and `connection` until send completes so socket cleanup never skips
        connection.send(content: payload, completion: .contentProcessed { _ in
            self.connection.cancel()
            self.onClosed(self)
        })
    }

    func finishWithError(statusCode: Int, statusText: String, body: String) {
        send(response: .json(status: statusCode, statusText: statusText, body: body))
    }

    func cancel() {
        guard !isFinished else { return }
        isFinished = true
        timeoutWork?.cancel()
        connection.cancel()
        onClosed(self)
    }

    func cancelOnQueue() {
        queue.async {
            self.cancel()
        }
    }
}
