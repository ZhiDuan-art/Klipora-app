import AppKit
import Foundation
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Local Skill Model

enum SkillOrigin: String, CaseIterable, Identifiable {
    case codex = "Codex"
    case sharedAgents = "Agents"
    case claude = "Claude Code"
    case antigravity = "Antigravity"
    case klipora = "Klipora"

    var id: String { rawValue }

    var badgeColor: Color {
        switch self {
        case .codex: return Color(red: 0.35, green: 0.78, blue: 0.62)
        case .sharedAgents: return Color(red: 0.45, green: 0.68, blue: 0.96)
        case .claude: return Color(red: 0.90, green: 0.56, blue: 0.34)
        case .antigravity: return Color(red: 0.68, green: 0.52, blue: 0.98)
        case .klipora: return StudioTheme.coral
        }
    }
}

enum SkillCapabilityTier: String {
    case knowledgeOnly = "知識指引"
    case scriptEnabled = "含腳本／渲染器"
}

struct DiscoveredSkill: Identifiable, Equatable {
    let id: String
    let name: String
    let description: String
    let version: String?
    let author: String?
    let compatibility: String?
    let origin: SkillOrigin
    let directoryPath: String
    let skillFilePath: String
    let hasScripts: Bool
    let hasAssets: Bool
    let alternatePaths: [String]

    var tier: SkillCapabilityTier {
        hasScripts ? .scriptEnabled : .knowledgeOnly
    }

    var isKliporaManaged: Bool {
        origin == .klipora
    }

    /// Compact tilde path for display only (never persisted as an absolute path).
    var displayPath: String {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        if directoryPath.hasPrefix(home) {
            return "~" + String(directoryPath.dropFirst(home.count))
        }
        return directoryPath
    }
}

struct SkillRuntimeHealth: Equatable {
    let chromePath: String?
    let ffmpegPath: String?
    let pythonPath: String?

    static func probe() -> SkillRuntimeHealth {
        let fm = FileManager.default
        let chromeCandidates = [
            "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
            "/Applications/Chromium.app/Contents/MacOS/Chromium",
            "\(fm.homeDirectoryForCurrentUser.path)/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
        ]
        let chrome = chromeCandidates.first(where: { fm.isExecutableFile(atPath: $0) })

        let ffmpegCandidates = [
            "/opt/homebrew/bin/ffmpeg",
            "/usr/local/bin/ffmpeg",
            Bundle.main.resourceURL?.appendingPathComponent("runtime/bin/ffmpeg").path ?? ""
        ]
        let ffmpeg = ffmpegCandidates.first(where: { !$0.isEmpty && fm.isExecutableFile(atPath: $0) })

        let pythonCandidates = [
            "/opt/homebrew/bin/python3",
            "/usr/local/bin/python3",
            "/usr/bin/python3"
        ]
        let python = pythonCandidates.first(where: { fm.isExecutableFile(atPath: $0) })

        return SkillRuntimeHealth(chromePath: chrome, ffmpegPath: ffmpeg, pythonPath: python)
    }
}

// MARK: - Dynamic Cross-Mac Local Skill Registry

@MainActor
final class LocalSkillRegistry: ObservableObject {
    static let shared = LocalSkillRegistry()

    // Persists ONLY skill IDs (never absolute filesystem paths) so switching Macs never breaks links.
    private static let selectedSkillIDKey = "Klipora.skills.selectedSkillID"
    private static let disabledSkillIDsKey = "Klipora.skills.disabledSkillIDs"

    @Published var skills: [DiscoveredSkill] = []
    @Published var selectedSkillID: String? {
        didSet {
            if let id = selectedSkillID, !id.isEmpty {
                UserDefaults.standard.set(id, forKey: Self.selectedSkillIDKey)
            } else {
                UserDefaults.standard.removeObject(forKey: Self.selectedSkillIDKey)
            }
        }
    }
    @Published var disabledSkillIDs: Set<String> {
        didSet {
            UserDefaults.standard.set(Array(disabledSkillIDs).sorted(), forKey: Self.disabledSkillIDsKey)
        }
    }
    @Published var runtimeHealth: SkillRuntimeHealth = .probe()
    @Published var statusBanner: String? = nil

    private init() {
        let savedSelected = UserDefaults.standard.string(forKey: Self.selectedSkillIDKey)
        self.selectedSkillID = (savedSelected?.isEmpty == false) ? savedSelected : nil
        let savedDisabled = UserDefaults.standard.stringArray(forKey: Self.disabledSkillIDsKey) ?? []
        self.disabledSkillIDs = Set(savedDisabled)
        refresh(preferredAgent: nil)
    }

    /// Klipora-managed directory for user-imported skills (independent of Klipora.app bundle).
    static var kliporaManagedSkillsDirectory: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return appSupport.appendingPathComponent("Klipora/skills", isDirectory: true)
    }

    var enabledSkills: [DiscoveredSkill] {
        skills.filter { !disabledSkillIDs.contains($0.id) }
    }

    var selectedSkill: DiscoveredSkill? {
        guard let id = selectedSkillID else { return nil }
        return enabledSkills.first(where: { $0.id == id })
    }

    func isEnabled(_ skill: DiscoveredSkill) -> Bool {
        !disabledSkillIDs.contains(skill.id)
    }

    func setEnabled(_ enabled: Bool, for skill: DiscoveredSkill) {
        if enabled {
            disabledSkillIDs.remove(skill.id)
        } else {
            disabledSkillIDs.insert(skill.id)
            if selectedSkillID == skill.id {
                selectedSkillID = nil
            }
        }
    }

    func refresh(preferredAgent: AgentCLIKind? = nil) {
        runtimeHealth = .probe()
        let home = FileManager.default.homeDirectoryForCurrentUser

        // Dynamically resolve all standard Agent skill roots relative to current Mac user's home.
        var scanRoots: [(SkillOrigin, URL)] = [
            (.codex, home.appendingPathComponent(".codex/skills", isDirectory: true)),
            (.sharedAgents, home.appendingPathComponent(".agents/skills", isDirectory: true)),
            (.claude, home.appendingPathComponent(".claude/skills", isDirectory: true)),
            (.antigravity, home.appendingPathComponent(".gemini/antigravity/skills", isDirectory: true)),
            (.klipora, Self.kliporaManagedSkillsDirectory),
        ]

        // Put currently selected Agent's root first for deduplication precedence.
        if let preferredAgent {
            let preferredOrigin: SkillOrigin = {
                switch preferredAgent {
                case .codex: return .codex
                case .claude: return .claude
                case .antigravity: return .antigravity
                }
            }()
            scanRoots.sort { lhs, rhs in
                if lhs.0 == preferredOrigin && rhs.0 != preferredOrigin { return true }
                if rhs.0 == preferredOrigin && lhs.0 != preferredOrigin { return false }
                return false
            }
        }

        let fm = FileManager.default
        var byID: [String: DiscoveredSkill] = [:]
        var orderedIDs: [String] = []

        for (origin, rootURL) in scanRoots {
            guard fm.fileExists(atPath: rootURL.path),
                  let children = try? fm.contentsOfDirectory(
                    at: rootURL,
                    includingPropertiesForKeys: [.isDirectoryKey],
                    options: [.skipsHiddenFiles]
                  ) else { continue }

            for dir in children.sorted(by: { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }) {
                var isDir: ObjCBool = false
                guard fm.fileExists(atPath: dir.path, isDirectory: &isDir), isDir.boolValue else { continue }
                let skillFile = dir.appendingPathComponent("SKILL.md")
                guard fm.fileExists(atPath: skillFile.path) else { continue }

                let parsed = Self.parseSkillFrontmatter(at: skillFile)
                let folderSlug = dir.lastPathComponent
                let id = (parsed.name?.isEmpty == false ? parsed.name! : folderSlug)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased()
                let displayName = parsed.name ?? folderSlug
                let desc = parsed.description ?? "（無描述，請查看 SKILL.md）"
                let hasScripts = fm.fileExists(atPath: dir.appendingPathComponent("scripts").path)
                let hasAssets = fm.fileExists(atPath: dir.appendingPathComponent("assets").path)

                if let existing = byID[id] {
                    if !existing.alternatePaths.contains(dir.path) && existing.directoryPath != dir.path {
                        byID[id] = DiscoveredSkill(
                            id: existing.id,
                            name: existing.name,
                            description: existing.description,
                            version: existing.version ?? parsed.version,
                            author: existing.author ?? parsed.author,
                            compatibility: existing.compatibility ?? parsed.compatibility,
                            origin: existing.origin,
                            directoryPath: existing.directoryPath,
                            skillFilePath: existing.skillFilePath,
                            hasScripts: existing.hasScripts || hasScripts,
                            hasAssets: existing.hasAssets || hasAssets,
                            alternatePaths: existing.alternatePaths + [dir.path]
                        )
                    }
                } else {
                    orderedIDs.append(id)
                    byID[id] = DiscoveredSkill(
                        id: id,
                        name: displayName,
                        description: desc,
                        version: parsed.version,
                        author: parsed.author,
                        compatibility: parsed.compatibility,
                        origin: origin,
                        directoryPath: dir.path,
                        skillFilePath: skillFile.path,
                        hasScripts: hasScripts,
                        hasAssets: hasAssets,
                        alternatePaths: []
                    )
                }
            }
        }

        // Prioritize script-enabled creative skills (like papercraft) near the top, then alphabetical.
        let list = orderedIDs.compactMap { byID[$0] }.sorted { a, b in
            if a.hasScripts != b.hasScripts { return a.hasScripts && !b.hasScripts }
            return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
        }
        skills = list

        if let sel = selectedSkillID, !enabledSkills.contains(where: { $0.id == sel }) {
            selectedSkillID = nil
        }
    }

    // MARK: Import Local Folder or ZIP into Klipora Managed Skills Directory

    func importSkill(from url: URL) {
        let fm = FileManager.default
        let destRoot = Self.kliporaManagedSkillsDirectory
        do {
            try fm.createDirectory(at: destRoot, withIntermediateDirectories: true)
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: url.path, isDirectory: &isDir) else {
                statusBanner = "找不到所選檔案或資料夾。"
                return
            }

            if isDir.boolValue {
                let skillFile = url.appendingPathComponent("SKILL.md")
                guard fm.fileExists(atPath: skillFile.path) else {
                    statusBanner = "所選資料夾根目錄缺少 SKILL.md，無法匯入。"
                    return
                }
                let targetDir = destRoot.appendingPathComponent(url.lastPathComponent, isDirectory: true)
                if fm.fileExists(atPath: targetDir.path) {
                    try fm.removeItem(at: targetDir)
                }
                try fm.copyItem(at: url, to: targetDir)
                refresh()
                statusBanner = "已複製匯入 Skill「\(url.lastPathComponent)」至 Klipora 受管目錄。"
            } else if url.pathExtension.lowercased() == "zip" {
                let tmp = fm.temporaryDirectory.appendingPathComponent("klipora-skill-import-\(UUID().uuidString)", isDirectory: true)
                try fm.createDirectory(at: tmp, withIntermediateDirectories: true)
                defer { try? fm.removeItem(at: tmp) }

                let unzip = Process()
                unzip.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
                unzip.arguments = ["-x", "-k", url.path, tmp.path]
                try unzip.run()
                unzip.waitUntilExit()
                guard unzip.terminationStatus == 0 else {
                    statusBanner = "解壓 ZIP 失敗，請確認檔案未損毀。"
                    return
                }

                // Locate directory containing SKILL.md (up to 2 levels deep)
                guard let skillFolder = Self.findSkillFolder(in: tmp) else {
                    statusBanner = "ZIP 壓縮包內找不到 SKILL.md。"
                    return
                }
                let folderName = skillFolder == tmp ? url.deletingPathExtension().lastPathComponent : skillFolder.lastPathComponent
                let targetDir = destRoot.appendingPathComponent(folderName, isDirectory: true)
                if fm.fileExists(atPath: targetDir.path) {
                    try fm.removeItem(at: targetDir)
                }
                try fm.copyItem(at: skillFolder, to: targetDir)
                refresh()
                statusBanner = "已從 ZIP 匯入 Skill「\(folderName)」。"
            } else {
                statusBanner = "請選擇包含 SKILL.md 的資料夾或 .zip 壓縮包。"
            }
        } catch {
            statusBanner = "匯入失敗：\(error.localizedDescription)"
        }
    }

    func removeKliporaManagedSkill(_ skill: DiscoveredSkill) {
        guard skill.isKliporaManaged else { return }
        do {
            try FileManager.default.removeItem(atPath: skill.directoryPath)
            if selectedSkillID == skill.id { selectedSkillID = nil }
            refresh()
            statusBanner = "已移除 Klipora 受管 Skill「\(skill.name)」。"
        } catch {
            statusBanner = "移除失敗：\(error.localizedDescription)"
        }
    }

    // MARK: YAML Frontmatter Parser (Zero External Dependencies)

    private struct ParsedFrontmatter {
        var name: String?
        var description: String?
        var version: String?
        var author: String?
        var compatibility: String?
    }

    private static func findSkillFolder(in root: URL) -> URL? {
        let fm = FileManager.default
        if fm.fileExists(atPath: root.appendingPathComponent("SKILL.md").path) {
            return root
        }
        guard let children = try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else {
            return nil
        }
        for child in children {
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: child.path, isDirectory: &isDir), isDir.boolValue else { continue }
            if fm.fileExists(atPath: child.appendingPathComponent("SKILL.md").path) {
                return child
            }
            if let nested = try? fm.contentsOfDirectory(at: child, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) {
                for sub in nested {
                    if fm.fileExists(atPath: sub.appendingPathComponent("SKILL.md").path) {
                        return sub
                    }
                }
            }
        }
        return nil
    }

    private static func parseSkillFrontmatter(at url: URL) -> ParsedFrontmatter {
        guard let content = try? String(contentsOf: url, encoding: .utf8) else {
            return ParsedFrontmatter()
        }
        let lines = content.components(separatedBy: .newlines)
        guard lines.first?.trimmingCharacters(in: .whitespaces) == "---" else {
            return ParsedFrontmatter()
        }

        var fmLines: [String] = []
        for line in lines.dropFirst() {
            if line.trimmingCharacters(in: .whitespaces) == "---" { break }
            fmLines.append(line)
        }

        var result = ParsedFrontmatter()
        var currentBlockKey: String? = nil
        var blockBuffer: [String] = []

        func flushBlock() {
            guard let key = currentBlockKey else { return }
            let joined = blockBuffer.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
            if !joined.isEmpty {
                switch key {
                case "description": result.description = joined
                case "compatibility": result.compatibility = joined
                default: break
                }
            }
            currentBlockKey = nil
            blockBuffer = []
        }

        func unquote(_ raw: String) -> String {
            var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if (s.hasPrefix("\"") && s.hasSuffix("\"")) || (s.hasPrefix("'") && s.hasSuffix("'")) {
                s = String(s.dropFirst().dropLast())
            }
            return s
        }

        for rawLine in fmLines {
            let trimmed = rawLine.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { continue }

            let isIndented = rawLine.hasPrefix(" ") || rawLine.hasPrefix("\t")
            if isIndented {
                if currentBlockKey != nil {
                    blockBuffer.append(trimmed)
                    continue
                }
                if trimmed.hasPrefix("version:") {
                    result.version = unquote(String(trimmed.dropFirst("version:".count)))
                } else if trimmed.hasPrefix("author:") {
                    result.author = unquote(String(trimmed.dropFirst("author:".count)))
                }
                continue
            }

            flushBlock()

            guard let colon = rawLine.firstIndex(of: ":") else { continue }
            let key = String(rawLine[..<colon]).trimmingCharacters(in: .whitespaces).lowercased()
            let val = String(rawLine[rawLine.index(after: colon)...]).trimmingCharacters(in: .whitespaces)

            if val == ">" || val == ">-" || val == "|" || val == "|-" {
                if key == "description" || key == "compatibility" {
                    currentBlockKey = key
                    blockBuffer = []
                }
                continue
            }

            switch key {
            case "name": result.name = unquote(val)
            case "description": result.description = unquote(val)
            case "compatibility": result.compatibility = unquote(val)
            case "version": result.version = unquote(val)
            case "author": result.author = unquote(val)
            default: break
            }
        }
        flushBlock()
        return result
    }
}

// MARK: - Local Skill Hub Management Sheet

private final class SkillHubUIState: ObservableObject {
    @Published var searchText: String = ""
}

struct LocalSkillHubSheet: View {
    @ObservedObject var registry: LocalSkillRegistry
    @StateObject private var ui = SkillHubUIState()
    @Environment(\.dismiss) private var dismiss

    private var filteredSkills: [DiscoveredSkill] {
        let q = ui.searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return registry.skills }
        return registry.skills.filter {
            $0.name.lowercased().contains(q)
                || $0.description.lowercased().contains(q)
                || $0.origin.rawValue.lowercased().contains(q)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("本機 AI Skills 整合管理")
                        .font(.title3.weight(.semibold))
                    Text("自動偵測本機 Codex / Agents / Claude Code / Antigravity 與 Klipora 已安裝的 Skills（動態路徑解析，跨 Mac 不錯接）。")
                        .font(.caption)
                        .foregroundStyle(StudioTheme.textSecondary)
                }
                Spacer()
                Button("匯入資料夾 / ZIP") {
                    chooseSkillToImport()
                }
                .buttonStyle(KliporaPillButtonStyle(variant: .secondary, compact: true))

                Button("重新掃描") {
                    registry.refresh()
                }
                .buttonStyle(KliporaPillButtonStyle(variant: .subtle, compact: true))
            }

            // Runtime environment quick status (Chrome / FFmpeg / Python)
            HStack(spacing: 12) {
                envBadge("Chrome", ok: registry.runtimeHealth.chromePath != nil)
                envBadge("FFmpeg", ok: registry.runtimeHealth.ffmpegPath != nil)
                envBadge("Python 3", ok: registry.runtimeHealth.pythonPath != nil)
                Spacer()
                Text("共偵測 \(registry.skills.count) 個 · 已啟用 \(registry.enabledSkills.count) 個")
                    .font(.caption2)
                    .foregroundStyle(StudioTheme.textMuted)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            if let banner = registry.statusBanner {
                Text(banner)
                    .font(.caption)
                    .foregroundStyle(StudioTheme.neutralAccent)
            }

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(StudioTheme.textMuted)
                TextField("搜尋 Skill 名稱、功能或來源（例如 papercraft、Codex）…", text: $ui.searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12.5))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            ScrollView {
                LazyVStack(spacing: 8) {
                    if filteredSkills.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "sparkles.rectangle.stack")
                                .font(.system(size: 26))
                                .foregroundStyle(StudioTheme.textMuted)
                            Text("找不到符合條件的本機 Skill")
                                .font(.callout)
                                .foregroundStyle(StudioTheme.textSecondary)
                            Text("你可以透過 Codex / Claude / Antigravity 安裝 Skill，或點右上角「匯入資料夾 / ZIP」。")
                                .font(.caption)
                                .foregroundStyle(StudioTheme.textMuted)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 36)
                    } else {
                        ForEach(filteredSkills) { skill in
                            skillCard(skill)
                        }
                    }
                }
            }
            .frame(maxHeight: 420)

            HStack {
                Text("提示：Skill 本體由各 Agent 管理；Klipora 僅記錄啟用狀態，不會修改原目錄。")
                    .font(.caption2)
                    .foregroundStyle(StudioTheme.textMuted)
                Spacer()
                Button("完成") { dismiss() }
                    .buttonStyle(KliporaPillButtonStyle(variant: .primary, compact: true))
            }
        }
        .padding(20)
        .frame(width: 680)
        .background(panel)
    }

    private func envBadge(_ label: String, ok: Bool) -> some View {
        HStack(spacing: 5) {
            Circle()
                .fill(ok ? StudioTheme.success : StudioTheme.warning)
                .frame(width: 6.5, height: 6.5)
            Text("\(label) \(ok ? "就緒" : "未偵測")")
                .font(.caption2.weight(.medium))
                .foregroundStyle(ok ? StudioTheme.textSecondary : StudioTheme.warning)
        }
    }

    private func skillCard(_ skill: DiscoveredSkill) -> some View {
        let enabled = registry.isEnabled(skill)
        let selected = registry.selectedSkillID == skill.id
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(skill.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(enabled ? StudioTheme.textPrimary : StudioTheme.textMuted)
                if let v = skill.version, !v.isEmpty {
                    Text("v\(v)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(StudioTheme.textMuted)
                }
                Text(skill.origin.rawValue)
                    .font(.system(size: 10, weight: .semibold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(skill.origin.badgeColor.opacity(0.18), in: Capsule())
                    .foregroundStyle(skill.origin.badgeColor)

                Text(skill.tier.rawValue)
                    .font(.system(size: 10, weight: .medium))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.08), in: Capsule())
                    .foregroundStyle(StudioTheme.textSecondary)

                Spacer()

                if enabled {
                    Button(selected ? "對話已選用" : "選用於對話") {
                        registry.selectedSkillID = selected ? nil : skill.id
                    }
                    .buttonStyle(KliporaPillButtonStyle(variant: selected ? .primary : .secondary, compact: true))
                }

                Toggle("", isOn: Binding(
                    get: { registry.isEnabled(skill) },
                    set: { registry.setEnabled($0, for: skill) }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.mini)
            }

            Text(skill.description)
                .font(.caption)
                .foregroundStyle(StudioTheme.textSecondary)
                .lineLimit(2)

            if let compat = skill.compatibility, !compat.isEmpty {
                Text("依賴需求：\(compat)")
                    .font(.system(size: 10.5))
                    .foregroundStyle(StudioTheme.textMuted)
                    .lineLimit(2)
            }

            HStack(spacing: 8) {
                Text(skill.displayPath)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(StudioTheme.textMuted)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer()
                Button("Finder") {
                    NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: skill.directoryPath)])
                }
                .buttonStyle(KliporaPillButtonStyle(variant: .subtle, compact: true))

                if skill.isKliporaManaged {
                    Button("移除") {
                        registry.removeKliporaManagedSkill(skill)
                    }
                    .buttonStyle(KliporaPillButtonStyle(variant: .subtle, compact: true))
                }
            }
        }
        .padding(11)
        .background(Color.white.opacity(enabled ? 0.05 : 0.025), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(selected ? StudioTheme.neutralAccent.opacity(0.55) : Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func chooseSkillToImport() {
        let dialog = NSOpenPanel()
        dialog.title = "選擇 Skill 資料夾或 .zip 壓縮包"
        dialog.canChooseFiles = true
        dialog.canChooseDirectories = true
        dialog.allowsMultipleSelection = false
        dialog.allowedContentTypes = [.folder, .zip]
        if dialog.runModal() == .OK, let url = dialog.url {
            registry.importSkill(from: url)
        }
    }
}
