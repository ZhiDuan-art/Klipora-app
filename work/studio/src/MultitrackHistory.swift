import AppKit
import Foundation
import SwiftUI

// MARK: - Multitrack History Entry & Clipboard

struct TimelineHistoryEntry: Identifiable {
    let id = UUID()
    let label: String
    let timestamp: Date
    let snapshot: MultitrackTimeline
}

enum MultitrackClipboardPayload {
    case video(trackIndex: Int, offset: Double, clip: VideoClip)
    case audio(trackIndex: Int, offset: Double, clip: AudioClip)
    case text(trackIndex: Int, offset: Double, clip: TextClip)
    case shape(trackIndex: Int, offset: Double, clip: ShapeClip)
}

@MainActor
final class MultitrackHistoryManager: ObservableObject {
    static let shared = MultitrackHistoryManager()

    private let maxEntries = 60
    @Published var undoStack: [TimelineHistoryEntry] = []
    @Published var redoStack: [TimelineHistoryEntry] = []
    @Published var clipboard: [MultitrackClipboardPayload] = []
    @Published var liveEditToast: String? = nil
    @Published var showHistoryPopover: Bool = false

    var suppressRecording: Bool = false
    var onCancelLiveAssembly: (() -> Void)? = nil
    private var lastRecordAt: Date = .distantPast
    private var lastRecordLabel: String = ""
    private var boundProjectRevision: Int = -1
    private var toastClearTask: Task<Void, Never>? = nil

    private init() {}

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }

    func bindProjectIfNeeded(revision: Int) {
        if boundProjectRevision != revision {
            onCancelLiveAssembly?()
            boundProjectRevision = revision
            undoStack.removeAll()
            redoStack.removeAll()
            lastRecordAt = .distantPast
            lastRecordLabel = ""
        }
    }

    func showToast(_ message: String, duration: Double = 2.4) {
        toastClearTask?.cancel()
        liveEditToast = message
        toastClearTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(max(0.4, duration) * 1_000_000_000))
            guard !Task.isCancelled else { return }
            if self?.liveEditToast == message {
                self?.liveEditToast = nil
            }
        }
    }

    func setPersistentBanner(_ message: String?) {
        toastClearTask?.cancel()
        liveEditToast = message
    }

    func recordBeforeMutation(current: MultitrackTimeline, label: String, coalesceWindow: TimeInterval = 0.35) {
        guard !suppressRecording else { return }
        let now = Date()
        if label == lastRecordLabel && now.timeIntervalSince(lastRecordAt) < coalesceWindow && !undoStack.isEmpty {
            // Coalesce rapid drag/slider mutations into a single Undo step
            lastRecordAt = now
            return
        }
        undoStack.append(TimelineHistoryEntry(label: label, timestamp: now, snapshot: current))
        if undoStack.count > maxEntries {
            undoStack.removeFirst(undoStack.count - maxEntries)
        }
        redoStack.removeAll()
        lastRecordAt = now
        lastRecordLabel = label
    }

    func undo(app: Studio, state: MultitrackEditState? = nil, playback: MultitrackPlaybackController? = nil) {
        bindProjectIfNeeded(revision: app.projectRevision)
        onCancelLiveAssembly?()
        guard let entry = undoStack.popLast() else {
            showToast("已回到最早步驟")
            return
        }
        lastRecordAt = .distantPast
        lastRecordLabel = ""
        let current = app.activeMultitrack
        redoStack.append(TimelineHistoryEntry(label: entry.label, timestamp: Date(), snapshot: current))
        applySnapshot(entry.snapshot, app: app, state: state, playback: playback)
        showToast("已還原：\(entry.label)")
    }

    func redo(app: Studio, state: MultitrackEditState? = nil, playback: MultitrackPlaybackController? = nil) {
        bindProjectIfNeeded(revision: app.projectRevision)
        onCancelLiveAssembly?()
        guard let entry = redoStack.popLast() else {
            showToast("沒有可重做的步驟")
            return
        }
        lastRecordAt = .distantPast
        lastRecordLabel = ""
        let current = app.activeMultitrack
        undoStack.append(TimelineHistoryEntry(label: entry.label, timestamp: Date(), snapshot: current))
        applySnapshot(entry.snapshot, app: app, state: state, playback: playback)
        showToast("已重做：\(entry.label)")
    }

    func jumpToUndoIndex(_ targetIdx: Int, app: Studio, state: MultitrackEditState? = nil, playback: MultitrackPlaybackController? = nil) {
        bindProjectIfNeeded(revision: app.projectRevision)
        onCancelLiveAssembly?()
        guard targetIdx >= 0 && targetIdx < undoStack.count else { return }
        lastRecordAt = .distantPast
        lastRecordLabel = ""
        let steps = undoStack.count - targetIdx
        for _ in 0..<steps {
            guard let entry = undoStack.popLast() else { break }
            let current = app.activeMultitrack
            redoStack.append(TimelineHistoryEntry(label: entry.label, timestamp: Date(), snapshot: current))
            applySnapshot(entry.snapshot, app: app, state: state, playback: playback)
        }
        showToast("已跳回步驟 #\(targetIdx + 1)")
    }

    func jumpToRedoIndex(_ targetIdx: Int, app: Studio, state: MultitrackEditState? = nil, playback: MultitrackPlaybackController? = nil) {
        bindProjectIfNeeded(revision: app.projectRevision)
        onCancelLiveAssembly?()
        guard targetIdx >= 0 && targetIdx < redoStack.count else { return }
        lastRecordAt = .distantPast
        lastRecordLabel = ""
        let steps = redoStack.count - targetIdx
        for _ in 0..<steps {
            guard let entry = redoStack.popLast() else { break }
            let current = app.activeMultitrack
            undoStack.append(TimelineHistoryEntry(label: entry.label, timestamp: Date(), snapshot: current))
            applySnapshot(entry.snapshot, app: app, state: state, playback: playback)
        }
        showToast("已前進至重做步驟")
    }

    func clearHistory() {
        undoStack.removeAll()
        redoStack.removeAll()
        showToast("已清空步驟記錄")
    }

    private func applySnapshot(
        _ snapshot: MultitrackTimeline,
        app: Studio,
        state: MultitrackEditState?,
        playback: MultitrackPlaybackController?
    ) {
        suppressRecording = true
        defer { suppressRecording = false }
        var mt = snapshot
        mt.syncActiveSequenceFromTopLevel()
        app.project.multitrack = mt
        app.syncLegacyMirrorFromMultitrack()
        state?.clearMultiSelection()
        if let playback {
            playback.syncLayout(app.currentMultitrackLayout())
        }
    }

    // MARK: - Copy / Cut / Paste / Select All / Duplicate

    func copySelected(app: Studio, state: MultitrackEditState) {
        let targets = resolvedSelectionSet(state: state)
        guard !targets.isEmpty else {
            showToast("請先選取至少一個片段")
            return
        }
        let mt = app.activeMultitrack
        var rawItems: [(start: Double, kind: MultitrackClipboardPayload)] = []

        for sel in targets {
            switch sel {
            case .videoClip(let trackID, let clipID):
                if let tIdx = mt.videoTracks.firstIndex(where: { $0.id == trackID }),
                   let clip = mt.videoTracks[tIdx].clips.first(where: { $0.id == clipID }) {
                    rawItems.append((clip.timelineStart, .video(trackIndex: tIdx, offset: clip.timelineStart, clip: clip)))
                }
            case .audioClip(let trackID, let clipID):
                if let tIdx = mt.audioTracks.firstIndex(where: { $0.id == trackID }),
                   let clip = mt.audioTracks[tIdx].clips.first(where: { $0.id == clipID }) {
                    rawItems.append((clip.timelineStart, .audio(trackIndex: tIdx, offset: clip.timelineStart, clip: clip)))
                }
            case .textClip(let trackID, let clipID):
                if let tIdx = mt.textTracks.firstIndex(where: { $0.id == trackID }),
                   let clip = mt.textTracks[tIdx].clips.first(where: { $0.id == clipID }) {
                    rawItems.append((clip.timelineStart, .text(trackIndex: tIdx, offset: clip.timelineStart, clip: clip)))
                }
            case .shapeClip(let trackID, let clipID):
                if let tIdx = mt.shapeTracks.firstIndex(where: { $0.id == trackID }),
                   let clip = mt.shapeTracks[tIdx].clips.first(where: { $0.id == clipID }) {
                    rawItems.append((clip.timelineStart, .shape(trackIndex: tIdx, offset: clip.timelineStart, clip: clip)))
                }
            case .transition:
                break
            }
        }

        guard !rawItems.isEmpty else { return }
        let minStart = rawItems.map(\.start).min() ?? 0.0
        clipboard = rawItems.map { item in
            switch item.kind {
            case .video(let tIdx, let s, let c): return .video(trackIndex: tIdx, offset: max(0, s - minStart), clip: c)
            case .audio(let tIdx, let s, let c): return .audio(trackIndex: tIdx, offset: max(0, s - minStart), clip: c)
            case .text(let tIdx, let s, let c): return .text(trackIndex: tIdx, offset: max(0, s - minStart), clip: c)
            case .shape(let tIdx, let s, let c): return .shape(trackIndex: tIdx, offset: max(0, s - minStart), clip: c)
            }
        }
        showToast("已複製 \(clipboard.count) 個片段（⌘V 可貼到播放頭）")
    }

    func cutSelected(app: Studio, state: MultitrackEditState, playback: MultitrackPlaybackController) {
        copySelected(app: app, state: state)
        guard !clipboard.isEmpty else { return }
        state.deleteSelected(app: app, playback: playback)
        showToast("已剪下 \(clipboard.count) 個片段")
    }

    func pasteAtPlayhead(app: Studio, state: MultitrackEditState, playback: MultitrackPlaybackController) {
        guard !clipboard.isEmpty else {
            showToast("剪貼簿尚無複製的片段")
            return
        }
        let anchor = max(0, MultitrackLayout.roundTime(playback.playhead))
        var pastedSelections: Set<TimelineSelection> = []

        app.mutateMultitrack(actionName: "貼上 \(clipboard.count) 個片段") { mt in
            for item in clipboard {
                switch item {
                case .video(let tIdx, let offset, var clip):
                    let idx = min(max(0, tIdx), max(0, mt.videoTracks.count - 1))
                    if mt.videoTracks.isEmpty { mt.videoTracks.append(VideoTrack(name: "V1 主軌")) }
                    clip.id = UUID()
                    clip.timelineStart = MultitrackLayout.roundTime(anchor + offset)
                    mt.videoTracks[idx].clips.append(clip)
                    pastedSelections.insert(.videoClip(trackID: mt.videoTracks[idx].id, clipID: clip.id))
                case .audio(let tIdx, let offset, var clip):
                    let idx = min(max(0, tIdx), max(0, mt.audioTracks.count - 1))
                    if mt.audioTracks.isEmpty { mt.audioTracks.append(AudioTrack(name: "A1 音訊")) }
                    clip.id = UUID()
                    clip.timelineStart = MultitrackLayout.roundTime(anchor + offset)
                    mt.audioTracks[idx].clips.append(clip)
                    pastedSelections.insert(.audioClip(trackID: mt.audioTracks[idx].id, clipID: clip.id))
                case .text(let tIdx, let offset, var clip):
                    let idx = min(max(0, tIdx), max(0, mt.textTracks.count - 1))
                    if mt.textTracks.isEmpty { mt.textTracks.append(TextTrack(name: "T1 字幕")) }
                    clip.id = UUID()
                    clip.timelineStart = MultitrackLayout.roundTime(anchor + offset)
                    mt.textTracks[idx].clips.append(clip)
                    pastedSelections.insert(.textClip(trackID: mt.textTracks[idx].id, clipID: clip.id))
                case .shape(let tIdx, let offset, var clip):
                    let idx = min(max(0, tIdx), max(0, mt.shapeTracks.count - 1))
                    if mt.shapeTracks.isEmpty { mt.shapeTracks.append(ShapeTrack(name: "S1 圖形")) }
                    clip.id = UUID()
                    clip.timelineStart = MultitrackLayout.roundTime(anchor + offset)
                    mt.shapeTracks[idx].clips.append(clip)
                    pastedSelections.insert(.shapeClip(trackID: mt.shapeTracks[idx].id, clipID: clip.id))
                }
            }
        }
        state.applySelectionSet(pastedSelections, primary: pastedSelections.first)
        playback.syncLayout(app.currentMultitrackLayout())
        showToast("已貼上 \(pastedSelections.count) 個片段")
    }

    func selectAllClips(app: Studio, state: MultitrackEditState) {
        let mt = app.activeMultitrack
        var all: Set<TimelineSelection> = []
        for t in mt.videoTracks {
            for c in t.clips { all.insert(.videoClip(trackID: t.id, clipID: c.id)) }
        }
        for t in mt.audioTracks {
            for c in t.clips { all.insert(.audioClip(trackID: t.id, clipID: c.id)) }
        }
        for t in mt.textTracks {
            for c in t.clips { all.insert(.textClip(trackID: t.id, clipID: c.id)) }
        }
        for t in mt.shapeTracks {
            for c in t.clips { all.insert(.shapeClip(trackID: t.id, clipID: c.id)) }
        }
        guard !all.isEmpty else {
            showToast("時間軸尚無可選取的片段")
            return
        }
        state.applySelectionSet(all, primary: all.first)
        showToast("已全選 \(all.count) 個片段")
    }

    func duplicateSelectedClips(app: Studio, state: MultitrackEditState, playback: MultitrackPlaybackController) {
        guard let sel = state.selection else {
            showToast("請先選取要複製的片段")
            return
        }
        if let dup = app.duplicateSelection(sel) {
            state.selection = dup
            playback.syncLayout(app.currentMultitrackLayout())
            showToast("已原地複製片段")
        }
    }

    private func resolvedSelectionSet(state: MultitrackEditState) -> Set<TimelineSelection> {
        if !state.selectedItems.isEmpty { return state.selectedItems }
        if let s = state.selection { return [s] }
        return []
    }
}

// MARK: - 步驟記錄器 Popover UI

struct MultitrackHistoryPopoverView: View {
    @ObservedObject var history: MultitrackHistoryManager
    @ObservedObject var app: Studio
    @ObservedObject var state: MultitrackEditState
    @ObservedObject var playback: MultitrackPlaybackController

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("步驟記錄器", systemImage: "clock.arrow.circlepath")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(StudioTheme.textPrimary)
                Spacer()
                Text("\(history.undoStack.count) 步可還原")
                    .font(.system(size: 11))
                    .foregroundStyle(StudioTheme.textMuted)
                if !history.undoStack.isEmpty || !history.redoStack.isEmpty {
                    Button("清空") {
                        history.clearHistory()
                    }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11))
                    .foregroundStyle(StudioTheme.textSecondary)
                }
            }

            Divider()

            if history.undoStack.isEmpty && history.redoStack.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "arrow.uturn.backward.circle")
                        .font(.system(size: 24))
                        .foregroundStyle(StudioTheme.textMuted)
                    Text("尚無操作紀錄")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(StudioTheme.textSecondary)
                    Text("編輯片段、調整音軌、新增字幕或 AI 自動剪輯後，都會記錄於此並支援 ⌘Z / ⇧⌘Z 多步驟還原。")
                        .font(.system(size: 11))
                        .foregroundStyle(StudioTheme.textMuted)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 3) {
                        ForEach(Array(history.undoStack.enumerated()), id: \.element.id) { idx, entry in
                            Button {
                                history.jumpToUndoIndex(idx, app: app, state: state, playback: playback)
                            } label: {
                                HStack(spacing: 8) {
                                    Text("#\(idx + 1)")
                                        .font(.system(size: 10.5, design: .monospaced))
                                        .foregroundStyle(StudioTheme.textMuted)
                                        .frame(width: 24, alignment: .leading)
                                    Text(entry.label)
                                        .font(.system(size: 12))
                                        .foregroundStyle(StudioTheme.textPrimary)
                                        .lineLimit(1)
                                    Spacer()
                                    Text(Self.timeFormatter.string(from: entry.timestamp))
                                        .font(.system(size: 10.5, design: .monospaced))
                                        .foregroundStyle(StudioTheme.textMuted)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }

                        // Current live state marker
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(red: 0.25, green: 0.78, blue: 0.96))
                                .frame(width: 7, height: 7)
                            Text("目前時間軸狀態")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Color(red: 0.25, green: 0.78, blue: 0.96))
                            Spacer()
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(Color(red: 0.25, green: 0.78, blue: 0.96).opacity(0.12), in: RoundedRectangle(cornerRadius: 6, style: .continuous))

                        // Redo future steps (reversed so nearest redo is right below current)
                        ForEach(Array(history.redoStack.enumerated().reversed()), id: \.element.id) { idx, entry in
                            Button {
                                history.jumpToRedoIndex(idx, app: app, state: state, playback: playback)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "arrow.uturn.forward")
                                        .font(.system(size: 10))
                                        .foregroundStyle(StudioTheme.textMuted)
                                        .frame(width: 24, alignment: .leading)
                                    Text(entry.label)
                                        .font(.system(size: 12))
                                        .foregroundStyle(StudioTheme.textMuted)
                                        .lineLimit(1)
                                    Spacer()
                                    Text(Self.timeFormatter.string(from: entry.timestamp))
                                        .font(.system(size: 10.5, design: .monospaced))
                                        .foregroundStyle(StudioTheme.textMuted.opacity(0.7))
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxHeight: 240)
            }

            Divider()

            Text("快捷鍵：⌘Z 還原 · ⇧⌘Z 重做 · ⌘C/X/V 複製剪下貼上 · ⌘A 全選 · ⌘D 原地複製 · ⌘B/S 分割")
                .font(.system(size: 10.5))
                .foregroundStyle(StudioTheme.textMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(width: 340)
    }
}
