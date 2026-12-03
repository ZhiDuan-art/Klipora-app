import AppKit
import Foundation
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Creative Agent Models

struct CreativeAttachment: Identifiable, Equatable {
    let id = UUID()
    let path: String

    var url: URL { URL(fileURLWithPath: path) }
    var filename: String { url.lastPathComponent }
    var ext: String { url.pathExtension.lowercased() }

    static let imageExts: Set<String> = ["png", "jpg", "jpeg", "webp", "tif", "tiff", "heic", "bmp", "svg", "gif"]
    static let videoExts: Set<String> = ["mp4", "mov", "m4v", "webm", "mkv"]
    static let audioExts: Set<String> = ["wav", "mp3", "flac", "m4a", "aac"]

    var iconName: String {
        if Self.imageExts.contains(ext) { return "photo" }
        if Self.videoExts.contains(ext) { return "film" }
        if Self.audioExts.contains(ext) { return "waveform" }
        if ext == "pdf" { return "doc.text.fill" }
        if ["xlsx", "xls", "csv", "tsv"].contains(ext) { return "tablecells" }
        if ["docx", "doc", "rtf", "pages"].contains(ext) { return "doc.richtext" }
        return "doc.plaintext"
    }

    var badgeText: String {
        if Self.imageExts.contains(ext) { return "圖片" }
        if Self.videoExts.contains(ext) { return "影片" }
        if Self.audioExts.contains(ext) { return "音訊" }
        if ext == "pdf" { return "PDF" }
        if ["xlsx", "xls", "csv", "tsv"].contains(ext) { return "表格" }
        if ["docx", "doc", "rtf", "pages"].contains(ext) { return "文件" }
        return "檔案"
    }
}

enum CreativeExecutionMode: String, CaseIterable, Identifiable {
    case auto
    case plan

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .auto: return "Auto"
        case .plan: return "先確認計畫"
        }
    }

    var detailLabel: String {
        switch self {
        case .auto: return "Auto · 直接調度工具產出成品"
        case .plan: return "先確認計畫 · 先擬定分鏡與工具清單再動手"
        }
    }

    var iconName: String {
        switch self {
        case .auto: return "bolt.shield"
        case .plan: return "checklist"
        }
    }
}

struct CreativeActivityStep: Identifiable, Equatable {
    let id = UUID()
    let text: String
    var isDone: Bool = false
    let timestamp = Date()
}

struct CreativeChatMessage: Identifiable, Equatable {
    enum Role: String {
        case user
        case assistant
    }

    let id = UUID()
    let role: Role
    var text: String
    var attachments: [CreativeAttachment] = []
    var deliverables: [String] = []
    var timelineSummary: String? = nil
    var activityNote: String = ""
    var activitySteps: [CreativeActivityStep] = []
    var elapsedSeconds: Int = 0
    var isStreaming: Bool = false
    var isError: Bool = false
    var agentName: String? = nil
    let createdAt = Date()
}

// MARK: - Creative Agent Session Manager

@MainActor
final class CreativeAgentManager: ObservableObject {
    static let shared = CreativeAgentManager()

    private static let selectedAgentKey = "Klipora.creativeAgent.selectedAgent"
    private static let executionModeKey = "Klipora.creativeAgent.executionMode"
    private static let customPathPrefix = "Klipora.creativeAgent.customPath."

    @Published var selectedAgent: AgentCLIKind {
        didSet { UserDefaults.standard.set(selectedAgent.rawValue, forKey: Self.selectedAgentKey) }
    }
    @Published var executionMode: CreativeExecutionMode {
        didSet { UserDefaults.standard.set(executionMode.rawValue, forKey: Self.executionModeKey) }
    }
    @Published var detectedAgents: [AgentCLIKind: String] = [:]
    @Published var messages: [CreativeChatMessage] = []
    @Published var draftText: String = ""
    @Published var attachments: [CreativeAttachment] = []
    @Published var isRunning: Bool = false
    @Published var showOnboardingSheet: Bool = false
    @Published var showSkillHubSheet: Bool = false
    @Published var heroDissolving: Bool = false
    @Published var copiedToast: String? = nil

    private var sessionID: String = UUID().uuidString
    private var runningProcess: Process? = nil

    private init() {
        let savedAgent = UserDefaults.standard.string(forKey: Self.selectedAgentKey) ?? ""
        self.selectedAgent = AgentCLIKind(rawValue: savedAgent) ?? .antigravity
        let savedMode = UserDefaults.standard.string(forKey: Self.executionModeKey) ?? ""
        self.executionMode = CreativeExecutionMode(rawValue: savedMode) ?? .auto
        refreshDetectedAgents()
    }

    var hasAnyAgent: Bool { !detectedAgents.isEmpty }
    var selectedAgentBinary: String? { detectedAgents[selectedAgent] }
    var isConversationActive: Bool { !messages.isEmpty }

    func customBinaryPath(for kind: AgentCLIKind) -> String? {
        let raw = UserDefaults.standard.string(forKey: Self.customPathPrefix + kind.rawValue)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return raw.isEmpty ? nil : raw
    }

    func setCustomBinaryPath(_ path: String?, for kind: AgentCLIKind) {
        if let path, !path.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            UserDefaults.standard.set(path.trimmingCharacters(in: .whitespacesAndNewlines), forKey: Self.customPathPrefix + kind.rawValue)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.customPathPrefix + kind.rawValue)
        }
        refreshDetectedAgents()
    }

    func refreshDetectedAgents() {
        let fm = FileManager.default
        let home = fm.homeDirectoryForCurrentUser.path
        var searchDirs: [String] = [
            "/opt/homebrew/bin",
            "/usr/local/bin",
            "\(home)/.local/bin",
            "\(home)/.bun/bin",
            "\(home)/Library/pnpm",
            "\(home)/.npm-global/bin",
            "/Applications/Antigravity.app/Contents/Resources/app/bin",
            "/Applications/Gemini.app/Contents/Resources/app/bin",
            "/Applications/Codex.app/Contents/Resources",
        ]
        if let envPath = ProcessInfo.processInfo.environment["PATH"] {
            searchDirs.append(contentsOf: envPath.split(separator: ":").map(String.init))
        }

        var found: [AgentCLIKind: String] = [:]
        for kind in AgentCLIKind.allCases {
            if let custom = customBinaryPath(for: kind), fm.isExecutableFile(atPath: custom) {
                found[kind] = custom
                continue
            }
            outer: for dir in searchDirs where !dir.isEmpty {
                for bin in kind.binaryNames {
                    let cand = (dir as NSString).appendingPathComponent(bin)
                    if fm.isExecutableFile(atPath: cand) {
                        found[kind] = cand
                        break outer
                    }
                }
            }
        }
        detectedAgents = found

        if detectedAgents[selectedAgent] == nil {
            for preferred in [AgentCLIKind.antigravity, .claude, .codex] {
                if detectedAgents[preferred] != nil {
                    selectedAgent = preferred
                    break
                }
            }
        }
    }

    func addAttachments(urls: [URL]) {
        let fm = FileManager.default
        var existing = Set(attachments.map { URL(fileURLWithPath: $0.path).standardizedFileURL.path })
        var added: [CreativeAttachment] = []
        for raw in urls {
            let std = raw.standardizedFileURL
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: std.path, isDirectory: &isDir), !isDir.boolValue else { continue }
            if existing.insert(std.path).inserted {
                added.append(CreativeAttachment(path: std.path))
            }
        }
        if !added.isEmpty {
            attachments.append(contentsOf: added)
        }
    }

    func removeAttachment(_ item: CreativeAttachment) {
        attachments.removeAll { $0.id == item.id }
    }

    func startNewConversation() {
        stopRunning()
        messages = []
        attachments = []
        draftText = ""
        heroDissolving = false
        sessionID = UUID().uuidString
    }

    func stopRunning() {
        if let proc = runningProcess, proc.isRunning {
            let pid = proc.processIdentifier
            if pid > 0 {
                kill(-pid, SIGTERM)
            }
            proc.terminate()
        }
        runningProcess = nil
        isRunning = false
        if let idx = messages.indices.last, messages[idx].role == .assistant, messages[idx].isStreaming {
            messages[idx].isStreaming = false
            messages[idx].activityNote = "已手動停止"
        }
    }

    func copyToClipboard(_ text: String, toast: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        copiedToast = toast
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            if self?.copiedToast == toast {
                self?.copiedToast = nil
            }
        }
    }

    func sendCurrentMessage(app: Studio) {
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty || !attachments.isEmpty else { return }
        guard !isRunning else { return }

        refreshDetectedAgents()
        guard let agentBin = selectedAgentBinary else {
            showOnboardingSheet = true
            return
        }

        let promptText = trimmed.isEmpty ? "請檢視我附加的參考素材，並建議或協助我開始創作。" : trimmed
        let currentAttachments = attachments
        let wasFirstMessage = messages.isEmpty

        draftText = ""
        attachments = []

        if wasFirstMessage {
            withAnimation(.easeInOut(duration: 0.45)) {
                heroDissolving = true
            }
        }

        let userMsg = CreativeChatMessage(
            role: .user,
            text: promptText,
            attachments: currentAttachments
        )
        let assistantMsg = CreativeChatMessage(
            role: .assistant,
            text: "",
            activityNote: "正在連線 \(selectedAgent.displayName)…",
            isStreaming: true,
            agentName: selectedAgent.displayName
        )
        let assistantID = assistantMsg.id

        let appendAndRun = { [weak self] in
            guard let self else { return }
            withAnimation(.easeOut(duration: 0.25)) {
                self.messages.append(userMsg)
                self.messages.append(assistantMsg)
            }
            self.launchBridge(
                assistantID: assistantID,
                promptText: promptText,
                attachments: currentAttachments.map(\.path),
                agent: self.selectedAgent,
                agentBin: agentBin,
                mode: self.executionMode,
                app: app
            )
        }

        if wasFirstMessage {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.36, execute: appendAndRun)
        } else {
            appendAndRun()
        }
    }

    private func sessionDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Klipora/AgentSessions/\(sessionID)", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }

    private func launchBridge(
        assistantID: UUID,
        promptText: String,
        attachments: [String],
        agent: AgentCLIKind,
        agentBin: String,
        mode: CreativeExecutionMode,
        app: Studio
    ) {
        guard let scriptURL = Bundle.main.resourceURL?.appendingPathComponent("creative_agent.py"),
              FileManager.default.fileExists(atPath: scriptURL.path) else {
            updateAssistant(id: assistantID) { msg in
                msg.isStreaming = false
                msg.isError = true
                msg.text = "找不到內建的 creative_agent.py 橋接腳本，請重新建置 Klipora.app。"
            }
            return
        }

        let sessionDir = sessionDirectory()
        writeProjectSnapshot(to: sessionDir.appendingPathComponent("project_snapshot.json"), app: app)
        let reqFile = sessionDir.appendingPathComponent("turn-\(Int(Date().timeIntervalSince1970)).json")

        let historyPayload: [[String: String]] = messages.dropLast(2).suffix(8).map { msg in
            ["role": msg.role.rawValue, "text": msg.text]
        }

        let skillReg = LocalSkillRegistry.shared
        skillReg.refresh(preferredAgent: agent)
        let serializeSkill: (DiscoveredSkill) -> [String: Any] = { sk in
            [
                "id": sk.id,
                "name": sk.name,
                "description": sk.description,
                "origin": sk.origin.rawValue,
                "directoryPath": sk.directoryPath,
                "skillFilePath": sk.skillFilePath,
                "hasScripts": sk.hasScripts,
            ]
        }

        let datedOutputsDir = datedDirectory(under: app.defaultOutputDirectory)
        try? FileManager.default.createDirectory(at: datedOutputsDir, withIntermediateDirectories: true)

        var payload: [String: Any] = [
            "agent": agent.rawValue,
            "agentBinary": agentBin,
            "mode": mode.rawValue,
            "message": promptText,
            "attachments": attachments,
            "history": historyPayload,
            "sessionDir": sessionDir.path,
            "outputsDir": datedOutputsDir.path,
            "comfyEndpoint": app.endpoint,
            "voiceboxEndpoint": "http://127.0.0.1:17495",
            "colabGPU": app.cloudGPU,
            "availableSkills": skillReg.enabledSkills.map(serializeSkill),
        ]
        if let selSkill = skillReg.selectedSkill {
            payload["selectedSkill"] = serializeSkill(selSkill)
        }
        if let chrome = skillReg.runtimeHealth.chromePath {
            payload["chromePath"] = chrome
        }
        if let ffmpeg = skillReg.runtimeHealth.ffmpegPath {
            payload["ffmpegPath"] = ffmpeg
        }

        do {
            let data = try JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted])
            try data.write(to: reqFile, options: .atomic)
        } catch {
            updateAssistant(id: assistantID) { msg in
                msg.isStreaming = false
                msg.isError = true
                msg.text = "無法建立 Agent 請求檔：\(error.localizedDescription)"
            }
            return
        }

        isRunning = true
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: PortabilitySetupManager.resolvePythonExecutable(preferColabTool: false))
        proc.arguments = ["-u", scriptURL.path, reqFile.path]
        proc.standardInput = FileHandle.nullDevice

        let outPipe = Pipe()
        proc.standardOutput = outPipe
        proc.standardError = outPipe
        runningProcess = proc

        do {
            try proc.run()
        } catch {
            isRunning = false
            runningProcess = nil
            updateAssistant(id: assistantID) { msg in
                msg.isStreaming = false
                msg.isError = true
                msg.text = "無法啟動本機 Python 橋接程序：\(error.localizedDescription)"
            }
            return
        }

        let handle = outPipe.fileHandleForReading
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            var buffer = Data()
            while true {
                let chunk = handle.availableData
                if chunk.isEmpty { break }
                buffer.append(chunk)
                while let nl = buffer.firstIndex(of: 0x0A) {
                    let lineData = buffer.subdata(in: buffer.startIndex..<nl)
                    buffer.removeSubrange(buffer.startIndex...nl)
                    guard let line = String(data: lineData, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
                          !line.isEmpty else { continue }
                    DispatchQueue.main.async {
                        self?.handleBridgeLine(line, assistantID: assistantID, app: app)
                    }
                }
            }
            proc.waitUntilExit()
            DispatchQueue.main.async {
                guard let self else { return }
                self.isRunning = false
                self.runningProcess = nil
                self.updateAssistant(id: assistantID) { msg in
                    if msg.isStreaming {
                        msg.isStreaming = false
                        msg.activityNote = ""
                    }
                }
            }
        }
    }

    private func handleBridgeLine(_ line: String, assistantID: UUID, app: Studio) {
        guard let data = line.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let event = obj["event"] as? String else {
            return
        }

        switch event {
        case "status", "tool":
            let txt = (obj["text"] as? String) ?? ""
            guard !txt.isEmpty else { return }
            updateAssistant(id: assistantID) { msg in
                msg.activityNote = txt
                for i in msg.activitySteps.indices {
                    msg.activitySteps[i].isDone = true
                }
                if msg.activitySteps.last?.text != txt {
                    msg.activitySteps.append(CreativeActivityStep(text: txt, isDone: false))
                    if msg.activitySteps.count > 12 {
                        msg.activitySteps.removeFirst(msg.activitySteps.count - 12)
                    }
                }
            }
        case "heartbeat":
            let elapsed = (obj["elapsed"] as? Int) ?? 0
            let hint = (obj["hint"] as? String) ?? ""
            updateAssistant(id: assistantID) { msg in
                msg.elapsedSeconds = elapsed
                if !hint.isEmpty {
                    msg.activityNote = hint
                    if msg.activitySteps.last?.text != hint {
                        for i in msg.activitySteps.indices { msg.activitySteps[i].isDone = true }
                        msg.activitySteps.append(CreativeActivityStep(text: hint, isDone: false))
                        if msg.activitySteps.count > 12 {
                            msg.activitySteps.removeFirst(msg.activitySteps.count - 12)
                        }
                    }
                }
            }
        case "delta":
            let chunk = (obj["text"] as? String) ?? ""
            guard !chunk.isEmpty else { return }
            updateAssistant(id: assistantID) { msg in
                if msg.text.isEmpty {
                    msg.text = chunk
                } else if !msg.text.hasSuffix("\n") && !chunk.hasPrefix("\n") {
                    msg.text += "\n" + chunk
                } else {
                    msg.text += chunk
                }
            }
        case "deliverables":
            let paths = (obj["paths"] as? [String]) ?? []
            guard !paths.isEmpty else { return }
            updateAssistant(id: assistantID) { msg in
                for p in paths where !msg.deliverables.contains(p) {
                    msg.deliverables.append(p)
                }
            }
            for p in paths {
                if !app.project.media.contains(p) {
                    app.project.media.append(p)
                }
            }
            if let first = paths.first {
                app.generateSelection = first
            }
        case "timeline_actions":
            if let actions = obj["actions"] as? [String: Any] {
                let summary = applyCreativeTimelineActions(actions, app: app)
                updateAssistant(id: assistantID) { msg in
                    msg.timelineSummary = summary
                }
            }
        case "error":
            let errMsg = (obj["message"] as? String) ?? "發生未知錯誤"
            updateAssistant(id: assistantID) { msg in
                msg.isStreaming = false
                msg.isError = true
                msg.activityNote = ""
                msg.text = msg.text.isEmpty ? errMsg : (msg.text + "\n\n" + errMsg)
            }
        case "done":
            updateAssistant(id: assistantID) { msg in
                msg.isStreaming = false
                msg.activityNote = ""
                for i in msg.activitySteps.indices {
                    msg.activitySteps[i].isDone = true
                }
            }
        default:
            break
        }
    }

    private func updateAssistant(id: UUID, mutate: (inout CreativeChatMessage) -> Void) {
        guard let idx = messages.firstIndex(where: { $0.id == id }) else { return }
        mutate(&messages[idx])
    }

    private func writeProjectSnapshot(to url: URL, app: Studio) {
        let mt = app.project.multitrack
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
            "aspect": app.timelineOutput.aspect,
            "mediaLibrary": app.project.media,
            "videoTracks": vTracks,
            "audioTracks": aTracks,
            "textTracks": tTracks
        ]
        if let data = try? JSONSerialization.data(withJSONObject: snapshot, options: [.prettyPrinted]) {
            try? data.write(to: url, options: .atomic)
        }
    }

    private var activeAssemblyTask: Task<Bool, Never>? = nil
    private var activeAssemblyID: UUID? = nil

    func awaitActiveAssembly() async -> Bool {
        guard let task = activeAssemblyTask else { return true }
        return await task.value
    }

    func applyCreativeTimelineActions(_ actions: [String: Any], app: Studio) -> String {
        activeAssemblyTask?.cancel()
        activeAssemblyTask = nil
        activeAssemblyID = nil

        let clearExisting = (actions["clearExisting"] as? Bool) ?? false
        let requestedAspect = (actions["aspect"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)

        let replaceAudioSpecs = (actions["replaceAudioClips"] as? [[String: Any]]) ?? []
        let videoSpecs = (actions["videoClips"] as? [[String: Any]]) ?? []
        let audioSpecs = (actions["audioClips"] as? [[String: Any]]) ?? []
        let subtitleSpecs = (actions["subtitles"] as? [[String: Any]]) ?? []

        let hasOperations = clearExisting || !replaceAudioSpecs.isEmpty || !videoSpecs.isEmpty || !audioSpecs.isEmpty || !subtitleSpecs.isEmpty
        let shouldSwitch = (actions["switchToEdit"] as? Bool) ?? hasOperations
        let autoExport = (actions["autoExport"] as? Bool) ?? false

        let existingEnd = clearExisting ? 0.0 : app.currentMultitrackLayout().totalDuration
        let preserveOffsets = (actions["preserveOffsets"] as? Bool) ?? false
        let baseOffset = (!clearExisting && !preserveOffsets && existingEnd > 0.05) ? existingEnd : 0.0

        // Pre-register all valid media files into the Media Library immediately
        var allPaths: [String] = []
        for s in replaceAudioSpecs {
            if let p = (s["newPath"] as? String) ?? (s["path"] as? String), FileManager.default.fileExists(atPath: p) {
                allPaths.append(p)
            }
        }
        for s in videoSpecs {
            if let p = s["path"] as? String, FileManager.default.fileExists(atPath: p) { allPaths.append(p) }
        }
        for s in audioSpecs {
            if let p = s["path"] as? String, FileManager.default.fileExists(atPath: p) { allPaths.append(p) }
        }
        if !allPaths.isEmpty {
            app.registerMedia(allPaths)
            if let first = allPaths.first {
                app.editSelection = first
            }
        }

        // Switch immediately to Edit workspace so the user watches Klipora assemble tracks live!
        if shouldSwitch {
            withAnimation(.easeInOut(duration: 0.2)) {
                app.workspace = .edit
            }
        }

        // Record ONE clean Undo step before live animated assembly
        let history = MultitrackHistoryManager.shared
        let startRevision = app.projectRevision
        let startSeqID = app.activeSequenceID
        history.bindProjectIfNeeded(revision: startRevision)
        history.recordBeforeMutation(current: app.activeMultitrack, label: "AI 自動組裝時間軸", coalesceWindow: 0)

        if let aspect = requestedAspect, !aspect.isEmpty {
            app.project.aspect = aspect
            var out = app.timelineOutput
            out.aspect = aspect
            app.timelineOutput = out
        }

        let totalOps = replaceAudioSpecs.count + videoSpecs.count + audioSpecs.count + subtitleSpecs.count

        let assemblyID = UUID()
        activeAssemblyID = assemblyID

        let task = Task<Bool, Never> { @MainActor [weak self] in
            defer {
                if self?.activeAssemblyID == assemblyID {
                    self?.activeAssemblyTask = nil
                    self?.activeAssemblyID = nil
                }
            }
            @MainActor func canContinue() -> Bool {
                guard !Task.isCancelled else { return false }
                return app.projectRevision == startRevision && app.activeSequenceID == startSeqID
            }
            @MainActor func mutateSuppressed(_ body: (inout MultitrackTimeline) -> Void) {
                history.suppressRecording = true
                defer { history.suppressRecording = false }
                app.mutateMultitrack(body)
            }

            if clearExisting {
                guard canContinue() else { return false }
                history.setPersistentBanner("AI 正在重置並建立全新多軌時間軸…")
                mutateSuppressed { mt in
                    mt.videoTracks = [VideoTrack(name: "V1 主軌")]
                    mt.audioTracks = [AudioTrack(name: "A1 旁白/音效")]
                    mt.textTracks = [TextTrack(name: "T1 字幕")]
                    mt.shapeTracks = []
                }
                try? await Task.sleep(nanoseconds: 140_000_000)
            }

            var stepIdx = 0

            // 1. In-place audio replacements (preserves track layout & timing!)
            for spec in replaceAudioSpecs {
                guard canContinue() else { return false }
                guard let newPath = (spec["newPath"] as? String) ?? (spec["path"] as? String),
                      FileManager.default.fileExists(atPath: newPath) else { continue }
                stepIdx += 1
                let fname = URL(fileURLWithPath: newPath).lastPathComponent
                history.setPersistentBanner("AI 正在替換配音 \(stepIdx)/\(max(1, totalOps)) · \(fname)")
                let targetTrack = spec["trackIndex"] as? Int
                let targetClipIdx = spec["clipIndex"] as? Int
                let oldPath = spec["oldPath"] as? String
                let matchFilename = spec["matchFilename"] as? String
                withAnimation(.easeOut(duration: 0.16)) {
                    mutateSuppressed { mt in
                        if let tIdx = targetTrack, let cIdx = targetClipIdx,
                           mt.audioTracks.indices.contains(tIdx),
                           mt.audioTracks[tIdx].clips.indices.contains(cIdx) {
                            mt.audioTracks[tIdx].clips[cIdx].path = newPath
                        } else if let old = oldPath {
                            for tIdx in mt.audioTracks.indices {
                                for cIdx in mt.audioTracks[tIdx].clips.indices {
                                    if mt.audioTracks[tIdx].clips[cIdx].path == old {
                                        mt.audioTracks[tIdx].clips[cIdx].path = newPath
                                    }
                                }
                            }
                        } else if let mf = matchFilename {
                            for tIdx in mt.audioTracks.indices {
                                for cIdx in mt.audioTracks[tIdx].clips.indices {
                                    if URL(fileURLWithPath: mt.audioTracks[tIdx].clips[cIdx].path).lastPathComponent == mf {
                                        mt.audioTracks[tIdx].clips[cIdx].path = newPath
                                    }
                                }
                            }
                        }
                    }
                }
                try? await Task.sleep(nanoseconds: 140_000_000)
            }

            // 2. Video clips
            for spec in videoSpecs {
                guard canContinue() else { return false }
                guard let path = spec["path"] as? String,
                      FileManager.default.fileExists(atPath: path) else { continue }
                stepIdx += 1
                let fname = URL(fileURLWithPath: path).lastPathComponent
                history.setPersistentBanner("AI 正在放入影像 \(stepIdx)/\(max(1, totalOps)) · \(fname)")
                withAnimation(.easeOut(duration: 0.16)) {
                    mutateSuppressed { mt in
                        let trackIndex = max(0, (spec["trackIndex"] as? Int) ?? 0)
                        while mt.videoTracks.count <= trackIndex {
                            mt.videoTracks.append(VideoTrack(name: "V\(mt.videoTracks.count + 1)"))
                        }
                        let startAt = baseOffset + max(0, (spec["start"] as? Double) ?? 0)
                        var clip = VideoClip(path: path, timelineStart: MultitrackLayout.roundTime(startAt))
                        if let trimStart = spec["trimStart"] as? Double, trimStart > 0 {
                            clip.start = TimelineLayout.formatTrimSeconds(trimStart)
                        }
                        if let trimEnd = spec["trimEnd"] as? Double, trimEnd > 0 {
                            clip.end = TimelineLayout.formatTrimSeconds(trimEnd)
                        } else if let dur = spec["duration"] as? Double, dur > 0 {
                            let baseStart = (spec["trimStart"] as? Double) ?? 0
                            clip.end = TimelineLayout.formatTrimSeconds(baseStart + dur)
                        }
                        if let vol = spec["volume"] as? Double {
                            clip.volume = max(0, min(2.0, vol))
                        }
                        if let spd = spec["speed"] as? Double, spd >= 0.25, spd <= 4.0 {
                            clip.speed = spd
                        }
                        if let filter = spec["filterPreset"] as? String, !filter.isEmpty {
                            clip.filterPreset = filter
                        }
                        mt.videoTracks[trackIndex].clips.append(clip)
                    }
                }
                try? await Task.sleep(nanoseconds: 130_000_000)
            }

            // 3. Audio clips
            for spec in audioSpecs {
                guard canContinue() else { return false }
                guard let path = spec["path"] as? String,
                      FileManager.default.fileExists(atPath: path) else { continue }
                stepIdx += 1
                let fname = URL(fileURLWithPath: path).lastPathComponent
                history.setPersistentBanner("AI 正在放入音訊 \(stepIdx)/\(max(1, totalOps)) · \(fname)")
                withAnimation(.easeOut(duration: 0.16)) {
                    mutateSuppressed { mt in
                        let trackIndex = max(0, (spec["trackIndex"] as? Int) ?? 0)
                        while mt.audioTracks.count <= trackIndex {
                            mt.audioTracks.append(AudioTrack(name: "A\(mt.audioTracks.count + 1)"))
                        }
                        let startAt = baseOffset + max(0, (spec["start"] as? Double) ?? 0)
                        let srcStart = max(0, (spec["sourceStart"] as? Double) ?? 0)
                        let srcEnd = spec["sourceEnd"] as? Double
                        let vol = max(0, min(2.0, (spec["volume"] as? Double) ?? 1.0))
                        let fadeIn = max(0, (spec["fadeIn"] as? Double) ?? 0)
                        let fadeOut = max(0, (spec["fadeOut"] as? Double) ?? 0)
                        let clip = AudioClip(
                            path: path,
                            timelineStart: MultitrackLayout.roundTime(startAt),
                            sourceStart: srcStart,
                            sourceEnd: srcEnd,
                            volume: vol,
                            fadeIn: fadeIn,
                            fadeOut: fadeOut
                        )
                        mt.audioTracks[trackIndex].clips.append(clip)
                    }
                }
                try? await Task.sleep(nanoseconds: 120_000_000)
            }

            // 4. Subtitles
            for spec in subtitleSpecs {
                guard canContinue() else { return false }
                guard let text = spec["text"] as? String,
                      !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
                stepIdx += 1
                history.setPersistentBanner("AI 正在排入字幕 \(stepIdx)/\(max(1, totalOps)) · \(text.prefix(14))")
                withAnimation(.easeOut(duration: 0.14)) {
                    mutateSuppressed { mt in
                        if mt.textTracks.isEmpty {
                            mt.textTracks.append(TextTrack(name: "T1 字幕"))
                        }
                        let startAt = baseOffset + max(0, (spec["start"] as? Double) ?? 0)
                        let dur = max(0.3, (spec["duration"] as? Double) ?? 3.0)
                        let fontSize = max(16, min(120, (spec["fontSize"] as? Double) ?? 44))
                        let posY = max(0.08, min(0.95, (spec["posY"] as? Double) ?? 0.86))
                        let sub = TextClip(
                            text: text,
                            timelineStart: MultitrackLayout.roundTime(startAt),
                            duration: MultitrackLayout.roundTime(dur),
                            fontSize: fontSize,
                            posY: posY
                        )
                        mt.textTracks[0].clips.append(sub)
                    }
                }
                try? await Task.sleep(nanoseconds: 90_000_000)
            }

            guard canContinue() else { return false }
            await app.loadMultitrackDurations(forceRetry: true)
            guard canContinue() else { return false }
            history.showToast("✅ AI 自動剪輯完成（按 ⌘Z 可一鍵還原）", duration: 3.5)

            if autoExport {
                try? await Task.sleep(nanoseconds: 500_000_000)
                if canContinue() { app.export() }
            }
            return true
        }
        activeAssemblyTask = task
        history.onCancelLiveAssembly = { [weak self] in
            self?.activeAssemblyTask?.cancel()
            if self?.activeAssemblyID == assemblyID {
                self?.activeAssemblyTask = nil
                self?.activeAssemblyID = nil
            }
        }

        var parts: [String] = []
        if !replaceAudioSpecs.isEmpty { parts.append("替換 \(replaceAudioSpecs.count) 段配音") }
        if !videoSpecs.isEmpty { parts.append("\(videoSpecs.count) 段影像") }
        if !audioSpecs.isEmpty { parts.append("\(audioSpecs.count) 段音訊") }
        if !subtitleSpecs.isEmpty { parts.append("\(subtitleSpecs.count) 條字幕") }
        return parts.isEmpty ? "已更新剪輯時間軸設定" : "已即時同步至剪輯時間軸（\(parts.joined(separator: " · "))）"
    }
}

// MARK: - IME-Aware Placeholder TextEditor (Zero CJK Marked-Text Overlap)

private final class IMEPlaceholderNSTextView: NSTextView {
    var placeholderText: String = "" {
        didSet { needsDisplay = true }
    }
    var onCommandReturn: (() -> Void)? = nil

    override func setMarkedText(_ string: Any, selectedRange: NSRange, replacementRange: NSRange) {
        super.setMarkedText(string, selectedRange: selectedRange, replacementRange: replacementRange)
        needsDisplay = true
    }

    override func unmarkText() {
        super.unmarkText()
        needsDisplay = true
    }

    override func insertText(_ string: Any, replacementRange: NSRange) {
        super.insertText(string, replacementRange: replacementRange)
        needsDisplay = true
    }

    override func didChangeText() {
        super.didChangeText()
        needsDisplay = true
    }

    override func keyDown(with event: NSEvent) {
        let mods = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if mods.contains(.command) && (event.keyCode == 36 || event.keyCode == 76) {
            if hasMarkedText() {
                unmarkText()
                didChangeText()
            }
            onCommandReturn?()
            return
        }
        super.keyDown(with: event)
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        if string.isEmpty && !hasMarkedText() && !placeholderText.isEmpty {
            let pad = textContainer?.lineFragmentPadding ?? 5
            let inset = textContainerInset
            let rect = NSRect(
                x: inset.width + pad,
                y: inset.height,
                width: max(0, bounds.width - (inset.width + pad) * 2),
                height: max(0, bounds.height - inset.height * 2)
            )
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font ?? NSFont.systemFont(ofSize: 14),
                .foregroundColor: NSColor.white.withAlphaComponent(0.38)
            ]
            (placeholderText as NSString).draw(in: rect, withAttributes: attrs)
        }
    }
}

private struct IMEAwarePlaceholderTextEditor: NSViewRepresentable {
    @Binding var text: String
    let placeholder: String
    var onCommandReturn: (() -> Void)? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false

        let textView = IMEPlaceholderNSTextView()
        textView.delegate = context.coordinator
        textView.font = NSFont.systemFont(ofSize: 14)
        textView.textColor = NSColor.white.withAlphaComponent(0.94)
        textView.insertionPointColor = NSColor.white
        textView.drawsBackground = false
        textView.isRichText = false
        textView.allowsUndo = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainerInset = NSSize(width: 2, height: 6)
        textView.textContainer?.widthTracksTextView = true
        textView.placeholderText = placeholder
        textView.onCommandReturn = onCommandReturn
        textView.string = text

        scrollView.documentView = textView
        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? IMEPlaceholderNSTextView else { return }
        context.coordinator.parent = self
        textView.placeholderText = placeholder
        textView.onCommandReturn = onCommandReturn
        // Never clobber active CJK IME marked text composition
        if !textView.hasMarkedText() && textView.string != text {
            textView.string = text
            textView.needsDisplay = true
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: IMEAwarePlaceholderTextEditor
        init(_ parent: IMEAwarePlaceholderTextEditor) { self.parent = parent }

        func textDidChange(_ notification: Notification) {
            guard let tv = notification.object as? NSTextView else { return }
            if !tv.hasMarkedText() {
                parent.text = tv.string
            }
            tv.needsDisplay = true
        }
    }
}

// MARK: - Character Disintegration Hero Headline

private struct DissolvingCreativeHeadline: View {
    let text: String
    let dissolving: Bool

    private var characters: [Character] { Array(text) }

    var body: some View {
        HStack(spacing: 2) {
            ForEach(Array(characters.enumerated()), id: \.offset) { idx, ch in
                let angle = Double(idx) * 1.15 - 2.4
                let dx = dissolving ? CGFloat(cos(angle) * Double(26 + (idx % 4) * 14)) : 0
                let dy = dissolving ? CGFloat(-22 - Double((idx * 17) % 34)) : 0
                let rot = dissolving ? Double(((idx % 2 == 0) ? 1 : -1) * (8 + (idx % 5) * 4)) : 0

                Text(String(ch))
                    .font(.system(size: 32, weight: .semibold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.white, Color.white.opacity(0.76)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .offset(x: dx, y: dy)
                    .rotationEffect(.degrees(rot))
                    .scaleEffect(dissolving ? 0.62 : 1.0)
                    .blur(radius: dissolving ? 6 : 0)
                    .opacity(dissolving ? 0 : 1)
                    .animation(
                        .easeOut(duration: 0.42).delay(Double(idx) * 0.022),
                        value: dissolving
                    )
            }
        }
        .accessibilityLabel(text)
    }
}

// MARK: - Main Creative Agent Workspace View

struct CreativeAgentWorkspaceView: View {
    @ObservedObject var app: Studio
    @ObservedObject private var manager = CreativeAgentManager.shared
    @ObservedObject private var skillRegistry = LocalSkillRegistry.shared
    @StateObject private var dropState = CreativeDropState()

    private let quickStarters: [(String, String)] = [
        ("sparkles", "幫我生成一張電影感霓虹雨夜海報（16:9）"),
        ("film", "把附上的企劃與圖片做成一支 30 秒宣傳短片"),
        ("waveform", "幫這段腳本配一段溫暖自然的女聲旁白"),
    ]

    var body: some View {
        ZStack {
            StudioWarmGlowBackground(intensity: 0.72, base: canvas)

            if !manager.isConversationActive {
                emptyHeroLayout
                    .transition(.opacity)
            } else {
                activeConversationLayout
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $manager.showOnboardingSheet) {
            AgentOnboardingSheet(manager: manager)
        }
        .sheet(isPresented: $manager.showSkillHubSheet) {
            LocalSkillHubSheet(registry: skillRegistry)
        }
        .onAppear {
            manager.refreshDetectedAgents()
            skillRegistry.refresh(preferredAgent: manager.selectedAgent)
        }
    }

    // MARK: Empty Hero State

    private var emptyHeroLayout: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 36)

            VStack(spacing: 22) {
                DissolvingCreativeHeadline(
                    text: "一句話開始你的創作",
                    dissolving: manager.heroDissolving
                )

                if !manager.hasAnyAgent && !manager.heroDissolving {
                    onboardingPromptBanner
                        .frame(maxWidth: 720)
                }

                composerCard
                    .frame(maxWidth: 740)

                if !manager.heroDissolving {
                    HStack(spacing: 8) {
                        ForEach(quickStarters, id: \.1) { icon, prompt in
                            Button {
                                manager.draftText = prompt
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: icon)
                                        .font(.system(size: 10.5))
                                        .foregroundStyle(StudioTheme.neutralAccent)
                                    Text(prompt)
                                        .font(.system(size: 11.5))
                                        .foregroundStyle(StudioTheme.textSecondary)
                                        .lineLimit(1)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6.5)
                                .background(Color.white.opacity(0.05), in: Capsule())
                                .overlay(Capsule().strokeBorder(Color.white.opacity(0.08), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: 760)
                }
            }
            .padding(.horizontal, 28)

            Spacer(minLength: 64)
        }
    }

    private var onboardingPromptBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "link.badge.plus")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(StudioTheme.neutralAccent)
            VStack(alignment: .leading, spacing: 2) {
                Text("尚未偵測到本機 AI Agent（Antigravity / Claude Code / Codex CLI）")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(StudioTheme.textPrimary)
                Text("接入你本機已登入的 AI Agent 後，即可在此直接一句話出圖、出片段或組裝整支影片。")
                    .font(.system(size: 11))
                    .foregroundStyle(StudioTheme.textSecondary)
            }
            Spacer()
            Button("開啟接入引導") {
                manager.showOnboardingSheet = true
            }
            .buttonStyle(KliporaPillButtonStyle(variant: .primary, compact: true))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(StudioTheme.neutralAccent.opacity(0.32), lineWidth: 1)
        )
    }

    // MARK: Active Conversation State

    private var activeConversationLayout: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(manager.selectedAgentBinary != nil ? StudioTheme.success : StudioTheme.warning)
                        .frame(width: 7, height: 7)
                    Text(manager.selectedAgent.displayName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(StudioTheme.textPrimary)
                    Text("· \(manager.executionMode.shortLabel)")
                        .font(.system(size: 11))
                        .foregroundStyle(StudioTheme.textMuted)
                }
                Spacer()
                Button {
                    manager.showSkillHubSheet = true
                } label: {
                    Label("Skills (\(skillRegistry.enabledSkills.count))", systemImage: "sparkles.rectangle.stack")
                }
                .buttonStyle(KliporaPillButtonStyle(variant: .subtle, compact: true))

                Button {
                    manager.showOnboardingSheet = true
                } label: {
                    Label("Agent 接入設定", systemImage: "slider.horizontal.3")
                }
                .buttonStyle(KliporaPillButtonStyle(variant: .subtle, compact: true))

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        manager.startNewConversation()
                    }
                } label: {
                    Label("開新對話", systemImage: "plus.bubble")
                }
                .buttonStyle(KliporaPillButtonStyle(variant: .secondary, compact: true))
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 10)

            Divider().overlay(Color.white.opacity(0.06))

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 18) {
                        ForEach(manager.messages) { msg in
                            messageRow(msg)
                                .id(msg.id)
                        }
                    }
                    .frame(maxWidth: 780)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 22)
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: manager.messages.count) { _, _ in
                    if let last = manager.messages.last {
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            composerCard
                .frame(maxWidth: 780)
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 18)
        }
    }

    @ViewBuilder
    private func messageRow(_ msg: CreativeChatMessage) -> some View {
        if msg.role == .user {
            HStack {
                Spacer(minLength: 80)
                VStack(alignment: .trailing, spacing: 8) {
                    if !msg.attachments.isEmpty {
                        HStack(spacing: 6) {
                            ForEach(msg.attachments) { item in
                                HStack(spacing: 5) {
                                    Image(systemName: item.iconName)
                                        .font(.system(size: 10.5))
                                        .foregroundStyle(StudioTheme.neutralAccent)
                                    Text(item.filename)
                                        .font(.system(size: 11))
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.08), in: Capsule())
                            }
                        }
                    }
                    Text(msg.text)
                        .font(.system(size: 13.5))
                        .foregroundStyle(StudioTheme.textPrimary)
                        .textSelection(.enabled)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white.opacity(0.09))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                        )
                }
            }
        } else {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(StudioTheme.neutralAccent.opacity(0.18))
                        .frame(width: 28, height: 28)
                    Image(systemName: "sparkles")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(StudioTheme.neutralAccent)
                }
                .padding(.top, 2)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Text(msg.agentName ?? "Klipora Agent")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(StudioTheme.textSecondary)
                        if msg.isStreaming {
                            HStack(spacing: 5) {
                                ProgressView()
                                    .controlSize(.mini)
                                Text(msg.activityNote.isEmpty ? "處理中…" : msg.activityNote)
                                    .font(.system(size: 11))
                                    .foregroundStyle(StudioTheme.neutralAccent)
                                    .lineLimit(1)
                                if msg.elapsedSeconds > 0 {
                                    Text("· \(msg.elapsedSeconds)s")
                                        .font(.system(size: 10.5, design: .monospaced))
                                        .foregroundStyle(StudioTheme.textMuted)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(StudioTheme.neutralAccent.opacity(0.12), in: Capsule())
                        }
                    }

                    if !msg.activitySteps.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(msg.activitySteps.suffix(5)) { step in
                                HStack(spacing: 6) {
                                    if step.isDone || !msg.isStreaming {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 10.5))
                                            .foregroundStyle(StudioTheme.success)
                                    } else {
                                        ProgressView()
                                            .controlSize(.mini)
                                            .scaleEffect(0.75)
                                            .frame(width: 11, height: 11)
                                    }
                                    Text(step.text)
                                        .font(.system(size: 11.5))
                                        .foregroundStyle(step.isDone ? StudioTheme.textMuted : StudioTheme.textPrimary)
                                        .lineLimit(1)
                                        .truncationMode(.tail)
                                }
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.07), lineWidth: 1)
                        )
                    }

                    if !msg.text.isEmpty {
                        Text(msg.text)
                            .font(.system(size: 13.5))
                            .foregroundStyle(msg.isError ? StudioTheme.warning : StudioTheme.textPrimary)
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if msg.isStreaming {
                        Text("正在分析需求與規劃工作流…")
                            .font(.system(size: 12.5))
                            .foregroundStyle(StudioTheme.textMuted)
                    }

                    if let timelineSummary = msg.timelineSummary {
                        HStack(spacing: 10) {
                            Image(systemName: "timeline.selection")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(StudioTheme.success)
                            Text(timelineSummary)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(StudioTheme.textPrimary)
                            Spacer()
                            Button("前往剪輯頁查看") {
                                withAnimation(.easeInOut(duration: 0.16)) {
                                    app.workspace = .edit
                                }
                            }
                            .buttonStyle(KliporaPillButtonStyle(variant: .primary, compact: true))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(StudioTheme.success.opacity(0.12), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .strokeBorder(StudioTheme.success.opacity(0.32), lineWidth: 1)
                        )
                    }

                    if !msg.deliverables.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("產出素材（已自動匯入素材庫）")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(StudioTheme.textSecondary)
                            ForEach(msg.deliverables, id: \.self) { path in
                                deliverableCard(path: path)
                            }
                        }
                        .padding(.top, 4)
                    }
                }
                Spacer(minLength: 24)
            }
        }
    }

    private func deliverableCard(path: String) -> some View {
        let item = CreativeAttachment(path: path)
        return HStack(spacing: 12) {
            if CreativeAttachment.imageExts.contains(item.ext), let nsImg = NSImage(contentsOfFile: path) {
                Image(nsImage: nsImg)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 42)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(Color.white.opacity(0.07))
                        .frame(width: 64, height: 42)
                    Image(systemName: item.iconName)
                        .font(.system(size: 16))
                        .foregroundStyle(StudioTheme.neutralAccent)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(item.filename)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(StudioTheme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Text(item.badgeText)
                    .font(.system(size: 10.5))
                    .foregroundStyle(StudioTheme.textMuted)
            }

            Spacer()

            Button("加入剪輯") {
                app.addToTimeline(path)
                withAnimation(.easeInOut(duration: 0.16)) {
                    app.workspace = .edit
                }
            }
            .buttonStyle(KliporaPillButtonStyle(variant: .primary, compact: true))

            Button("預覽") {
                app.generateSelection = path
                withAnimation(.easeInOut(duration: 0.16)) {
                    app.workspace = .generate
                }
            }
            .buttonStyle(KliporaPillButtonStyle(variant: .secondary, compact: true))

            Button {
                NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
            } label: {
                Image(systemName: "folder")
            }
            .buttonStyle(KliporaPillButtonStyle(variant: .subtle, compact: true))
            .help("在 Finder 顯示")
        }
        .padding(10)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.white.opacity(0.09), lineWidth: 1)
        )
    }

    // MARK: Composer Card (Matches Reference Layout)

    @ViewBuilder
    private var attachmentsStrip: some View {
        if !manager.attachments.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(manager.attachments) { item in
                        HStack(spacing: 5) {
                            Image(systemName: item.iconName)
                                .font(.system(size: 10.5))
                                .foregroundStyle(StudioTheme.neutralAccent)
                            Text(item.filename)
                                .font(.system(size: 11))
                                .foregroundStyle(StudioTheme.textPrimary)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .frame(maxWidth: 160, alignment: .leading)
                            Button {
                                manager.removeAttachment(item)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 11))
                                    .foregroundStyle(StudioTheme.textMuted)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.08), in: Capsule())
                    }
                }
            }
        }
    }

    private var composerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            attachmentsStrip

            IMEAwarePlaceholderTextEditor(
                text: $manager.draftText,
                placeholder: "輸入你想創作的內容，或拖放圖片、影片、文件進來（⌘ + Return 送出）",
                onCommandReturn: {
                    if !manager.isRunning && (!manager.draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !manager.attachments.isEmpty) {
                        manager.sendCurrentMessage(app: app)
                    }
                }
            )
            .frame(minHeight: 54, maxHeight: 150)

            HStack(spacing: 10) {
                // "+" Attachment Button
                Button {
                    openAttachmentPanel()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(StudioTheme.textSecondary)
                        .frame(width: 28, height: 28)
                        .background(Color.white.opacity(0.06), in: Circle())
                }
                .buttonStyle(.plain)
                .help("加入參考素材（圖片、影片、音訊、PDF、Word、Excel、任意檔案）")

                // Agent Selector Dropdown right next to "+"
                Menu {
                    ForEach(AgentCLIKind.allCases) { kind in
                        let installed = manager.detectedAgents[kind] != nil
                        Button {
                            manager.selectedAgent = kind
                            skillRegistry.refresh(preferredAgent: kind)
                            if !installed {
                                manager.showOnboardingSheet = true
                            }
                        } label: {
                            HStack {
                                Text("\(kind.displayName) · \(installed ? "已就緒" : "未安裝")")
                                if manager.selectedAgent == kind {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                    Divider()
                    Button("AI Agent 接入引導與路徑設定…") {
                        manager.showOnboardingSheet = true
                    }
                    Button("重新偵測本機 Agent") {
                        manager.refreshDetectedAgents()
                        skillRegistry.refresh(preferredAgent: manager.selectedAgent)
                    }
                } label: {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(manager.selectedAgentBinary != nil ? StudioTheme.success : StudioTheme.warning)
                            .frame(width: 6.5, height: 6.5)
                        Text(manager.selectedAgent.displayName)
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(StudioTheme.textPrimary)
                        Image(systemName: "chevron.up")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(StudioTheme.textMuted)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.05), in: Capsule())
                    .contentShape(Capsule())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()

                // Local Skill Selector Dropdown right next to Agent Selector
                Menu {
                    Button {
                        skillRegistry.selectedSkillID = nil
                    } label: {
                        if skillRegistry.selectedSkillID == nil {
                            Label("自動偵測搭配（已啟用 \(skillRegistry.enabledSkills.count) 個 Skills）", systemImage: "checkmark")
                        } else {
                            Text("自動偵測搭配（已啟用 \(skillRegistry.enabledSkills.count) 個 Skills）")
                        }
                    }
                    if !skillRegistry.enabledSkills.isEmpty {
                        Divider()
                        ForEach(skillRegistry.enabledSkills) { sk in
                            Button {
                                skillRegistry.selectedSkillID = sk.id
                            } label: {
                                let label = "\(sk.name) · \(sk.origin.rawValue)"
                                if skillRegistry.selectedSkillID == sk.id {
                                    Label(label, systemImage: "checkmark")
                                } else {
                                    Text(label)
                                }
                            }
                        }
                    }
                    Divider()
                    Button("管理本機 Skills（共 \(skillRegistry.skills.count) 個）…") {
                        manager.showSkillHubSheet = true
                    }
                    Button("重新掃描本機 Skills") {
                        skillRegistry.refresh(preferredAgent: manager.selectedAgent)
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "sparkles.rectangle.stack")
                            .font(.system(size: 11))
                            .foregroundStyle(skillRegistry.selectedSkill != nil ? StudioTheme.neutralAccent : StudioTheme.textSecondary)
                        Text(skillRegistry.selectedSkill?.name ?? "Skill：自動 (\(skillRegistry.enabledSkills.count))")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(skillRegistry.selectedSkill != nil ? StudioTheme.textPrimary : StudioTheme.textSecondary)
                            .lineLimit(1)
                        Image(systemName: "chevron.up")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(StudioTheme.textMuted)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(
                        skillRegistry.selectedSkill != nil ? StudioTheme.neutralAccent.opacity(0.16) : Color.white.opacity(0.05),
                        in: Capsule()
                    )
                    .contentShape(Capsule())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()

                Spacer()

                // Mode Selector ("Auto ^" / "先確認計畫 ^")
                Menu {
                    ForEach(CreativeExecutionMode.allCases) { mode in
                        Button {
                            manager.executionMode = mode
                        } label: {
                            if manager.executionMode == mode {
                                Label(mode.detailLabel, systemImage: "checkmark")
                            } else {
                                Text(mode.detailLabel)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: manager.executionMode.iconName)
                            .font(.system(size: 11))
                            .foregroundStyle(StudioTheme.textSecondary)
                        Text(manager.executionMode.shortLabel)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(StudioTheme.textSecondary)
                        Image(systemName: "chevron.up")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(StudioTheme.textMuted)
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .contentShape(Capsule())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()

                // Circular Send / Stop Button
                if manager.isRunning {
                    Button {
                        manager.stopRunning()
                    } label: {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(Color.red.opacity(0.85), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .help("停止目前任務")
                } else {
                    let canSend = !manager.draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !manager.attachments.isEmpty
                    Button {
                        manager.sendCurrentMessage(app: app)
                    } label: {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(
                                canSend ? StudioTheme.neutralAccent : Color.white.opacity(0.14),
                                in: Circle()
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(!canSend)
                    .keyboardShortcut(.return, modifiers: [.command])
                    .help("送出（⌘ + Return）")
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(red: 0.085, green: 0.088, blue: 0.098))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    dropState.isTargeted ? StudioTheme.neutralAccent : Color.white.opacity(0.11),
                    lineWidth: dropState.isTargeted ? 1.6 : 1
                )
        )
        .shadow(color: Color.black.opacity(0.35), radius: 20, x: 0, y: 10)
        .onDrop(of: [UTType.fileURL], isTargeted: $dropState.isTargeted) { providers in
            handleDroppedProviders(providers)
        }
    }

    private func openAttachmentPanel() {
        let panel = NSOpenPanel()
        panel.title = "選擇參考素材或檔案"
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.allowedContentTypes = [.item]
        if panel.runModal() == .OK {
            manager.addAttachments(urls: panel.urls)
        }
    }

    private func handleDroppedProviders(_ providers: [NSItemProvider]) -> Bool {
        var matched = false
        for provider in providers where provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            matched = true
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                var resolved: URL? = nil
                if let data = item as? Data, let str = String(data: data, encoding: .utf8) {
                    resolved = URL(string: str)
                } else if let url = item as? URL {
                    resolved = url
                }
                if let url = resolved {
                    DispatchQueue.main.async {
                        manager.addAttachments(urls: [url])
                    }
                }
            }
        }
        return matched
    }
}

private final class CreativeDropState: ObservableObject {
    @Published var isTargeted: Bool = false
}

// MARK: - AI Agent Onboarding & Connection Guide Sheet

struct AgentOnboardingSheet: View {
    @ObservedObject var manager: CreativeAgentManager
    @Environment(\.dismiss) private var dismiss

    private struct AgentGuideSpec {
        let kind: AgentCLIKind
        let subtitle: String
        let installCommand: String
        let websiteURL: String
    }

    private let specs: [AgentGuideSpec] = [
        AgentGuideSpec(
            kind: .antigravity,
            subtitle: "安裝 Gemini / Antigravity 桌面版並啟用 agy CLI，登入帳號即可使用（免額外 API Key）。",
            installCommand: "which agy || ls /Applications/Antigravity.app",
            websiteURL: "https://antigravity.google"
        ),
        AgentGuideSpec(
            kind: .claude,
            subtitle: "Anthropic 官方終端 Agent；使用本機已登入的 Claude 帳號，適合長腳本規劃與多步驟工具調度。",
            installCommand: "npm install -g @anthropic-ai/claude-code && claude login",
            websiteURL: "https://docs.anthropic.com/en/docs/claude-code"
        ),
        AgentGuideSpec(
            kind: .codex,
            subtitle: "OpenAI 官方 Codex CLI；使用本機已登入的 ChatGPT / OpenAI 帳號，穩定執行檔案與剪輯管線。",
            installCommand: "npm install -g @openai/codex && codex login",
            websiteURL: "https://github.com/openai/codex"
        ),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("接入本機 AI Agent")
                        .font(.title3.weight(.semibold))
                    Text("Klipora 直接驅動你電腦上已安裝的 AI Agent，不需額外訂閱或填寫 API Key。")
                        .font(.caption)
                        .foregroundStyle(StudioTheme.textSecondary)
                }
                Spacer()
                Button("重新偵測") {
                    manager.refreshDetectedAgents()
                }
                .buttonStyle(KliporaPillButtonStyle(variant: .secondary, compact: true))
            }

            if let toast = manager.copiedToast {
                Text(toast)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(StudioTheme.success)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(StudioTheme.success.opacity(0.14), in: Capsule())
            }

            VStack(spacing: 10) {
                ForEach(specs, id: \.kind) { spec in
                    let detectedPath = manager.detectedAgents[spec.kind]
                    let isSelected = manager.selectedAgent == spec.kind
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(detectedPath != nil ? StudioTheme.success : StudioTheme.warning)
                                .frame(width: 8, height: 8)
                            Text(spec.kind.displayName)
                                .font(.system(size: 13.5, weight: .semibold))
                            if detectedPath != nil {
                                Text("已就緒")
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(StudioTheme.success.opacity(0.18), in: Capsule())
                                    .foregroundStyle(StudioTheme.success)
                            } else {
                                Text("未安裝")
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(StudioTheme.warning.opacity(0.18), in: Capsule())
                                    .foregroundStyle(StudioTheme.warning)
                            }
                            Spacer()
                            if detectedPath != nil {
                                Button(isSelected ? "目前使用中" : "切換使用") {
                                    manager.selectedAgent = spec.kind
                                }
                                .buttonStyle(KliporaPillButtonStyle(variant: isSelected ? .primary : .secondary, compact: true))
                                .disabled(isSelected)
                            }
                        }

                        Text(spec.subtitle)
                            .font(.caption)
                            .foregroundStyle(StudioTheme.textSecondary)

                        if let path = detectedPath {
                            Text("執行檔：\(path)")
                                .font(.system(size: 10.5, design: .monospaced))
                                .foregroundStyle(StudioTheme.textMuted)
                                .lineLimit(1)
                                .truncationMode(.middle)
                        } else {
                            HStack(spacing: 8) {
                                Text(spec.installCommand)
                                    .font(.system(size: 10.5, design: .monospaced))
                                    .foregroundStyle(StudioTheme.textPrimary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.black.opacity(0.32), in: RoundedRectangle(cornerRadius: 6))
                                Button("複製指令") {
                                    manager.copyToClipboard(spec.installCommand, toast: "已複製 \(spec.kind.displayName) 安裝指令")
                                }
                                .buttonStyle(KliporaPillButtonStyle(variant: .subtle, compact: true))
                            }
                        }

                        HStack(spacing: 8) {
                            Button("手動指定執行檔…") {
                                chooseCustomBinary(for: spec.kind)
                            }
                            .buttonStyle(KliporaPillButtonStyle(variant: .subtle, compact: true))

                            if manager.customBinaryPath(for: spec.kind) != nil {
                                Button("清除自訂路徑") {
                                    manager.setCustomBinaryPath(nil, for: spec.kind)
                                }
                                .buttonStyle(KliporaPillButtonStyle(variant: .subtle, compact: true))
                            }

                            Spacer()

                            if let url = URL(string: spec.websiteURL) {
                                Link("官方文件 ↗", destination: url)
                                    .font(.caption)
                            }
                        }
                    }
                    .padding(12)
                    .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(
                                isSelected ? StudioTheme.neutralAccent.opacity(0.55) : Color.white.opacity(0.08),
                                lineWidth: 1
                            )
                    )
                }
            }

            HStack {
                Text("提示：安裝完畢後在終端機完成一次登入，再按右上角「重新偵測」即可開始創作。")
                    .font(.caption2)
                    .foregroundStyle(StudioTheme.textMuted)
                Spacer()
                Button("完成") { dismiss() }
                    .buttonStyle(KliporaPillButtonStyle(variant: .primary, compact: true))
            }
        }
        .padding(20)
        .frame(width: 600)
        .background(panel)
    }

    private func chooseCustomBinary(for kind: AgentCLIKind) {
        let dialog = NSOpenPanel()
        dialog.title = "選擇 \(kind.displayName) 執行檔"
        dialog.canChooseFiles = true
        dialog.canChooseDirectories = false
        dialog.allowsMultipleSelection = false
        dialog.showsHiddenFiles = true
        if dialog.runModal() == .OK, let url = dialog.url {
            manager.setCustomBinaryPath(url.path, for: kind)
            manager.selectedAgent = kind
        }
    }
}
