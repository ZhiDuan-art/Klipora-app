# Klipora 2027 — Release Notes / 更新紀錄

## 2027.01.7 — Code Reels Workshop (60 Live Pure-Code Style Covers), Agent Picker & Natural Taiwanese TTS Polish (2026-12-30)

### Code Reels Workshop (`Create → Code Reels`)
- **60-Style Live Procedural Cover Engine (`code_reels_style_covers.js`)**: Every single style in Klipora's 60-Style Visual StyleBook now renders a bespoke, zero-CDN procedural animated preview in the Workshop `WKWebView` (English hero title + automatic 5-language subtitle synced with Klipora's active UI locale, seeded deterministic rendering, responsive across `9:16`, `16:9`, `1:1`, `4:5`, and custom dimensions).
- **Video Idea & AI Director Bar with Agent Picker**: Switch seamlessly between connected AI coding agents (**Claude Code**, **Codex**, **Antigravity**) and choose **AI Character Illustration + Code Hybrid** or **Pure Code Animation (No Image Gen)** right from the top bar.
- **Custom Canvas Resolution, FPS & Empty-by-Default Scene List**: Configure custom pixel width × height, `24 / 30 / 60 FPS`, and 4 quick aspect presets (`9:16`, `16:9`, `1:1`, `4:5`). Starts cleanly on the live 60-style cover until your AI Agent creates scenes or you click `+` manually, with interactive Cubic-Bezier speed curves and one-click **Render to Media Library** or **Render & Add to Multitrack Timeline**.
- **Bundled `code-reels` Engine & Skill (Schema `1.2.0`)**: Hardened clean-`PATH` Node / HyperFrames (`0.10.82`) / FFmpeg resolution, custom authored `--html` rendering with sibling asset staging, and bundled `code-reels` Skill for first-run zero-extra-setup use.

### Natural Taiwanese Mandarin & Multi-Engine TTS Polish
- **MediaTek BreezyVoice (Taiwanese Mandarin)**: Added Taiwanese spoken-number / year / percentage / currency normalization (`2027年`, `35%`, `120元`), outer dead-air trimming on reference audio, English/number-safe clause splitting, adaptive breath pauses with gentle RMS leveling, and strict binding to the selected character reference sample.
- **Qwen3-TTS 1.7B Base & VoiceDesign**: Restored single-pass VoiceDesign generation with `--seed` determinism (eliminating mid-paragraph multi-speaker drift) plus trailing cushion, surfaced explicit errors when a Base reference WAV is missing, and hid misleading no-op style-instruction controls on Base.
- **5-Language Localization (1,744 keys)**: Verified 0 missing keys, 0 duplicates, and 0 placeholder mismatches across Traditional Chinese, Simplified Chinese, English, Japanese, and Korean.

## 2027.01.6 — Klipora AI Director (Phases 1–3), H3-Base-Ref2VA & ZaoSeq Cloud GPU (2026-12-29)

### Klipora AI Director (Cross-Agent Shared Workflow)
- **Shared Core Engine & `ai-director` Skill**: Unified `director_engine.py`, 16 `klipora_director_*` local MCP tools, and bundled `ai-director` Skill so Codex, Claude Code, Antigravity, and Klipora's native GUI share the exact same `Director/project.json`, snapshots, and validation rules with cross-process locking (`fcntl.flock`), `allow_nan=False`, non-clobbering versioned saves (`os.link`), and cumulative source-path protection.
- **Six Visual Director Tabs (`Create → AI Director`, with one-click return from `Edit`)**:
  - **Project Bible**: Character/scene/prop final asset management (distinguishing `direct_model_input` vs. `start_frame_prep`), SHA-256 verification, and reference verification TSV search.
  - **Storyboard Editor**: Inspect/add panels with director beat metadata (goal, obstacle, action, consequence, next-shot state), dedicated start-frame flags, and direct queueing.
  - **Storyboard Audition**: Storyboard / Film / Top-Bottom Compare modes with zero-jump single-audio sync, animated title-layer overlays, A/B candidate preview, natural-language issue annotation with automatic neighboring-shot expansion, and non-destructive recut save/restore (full parity with Studio GUI string `start`/`end` clip encoding).
  - **Offline Generation Queue**: Organize planned shots and reshoots locally without ever renting GPUs or incurring charges automatically.
  - **Review Center**: Filter issues by verdict, jump straight to audition timecodes, and export versioned Markdown director reports.
  - **Autonomy & Delivery**: Three operation modes (**Director**, **Collaborative [Recommended Default]**, and **Autonomous** with per-project hard budget caps and shutdown reserves), offline `MockCloudProvider` fault verification, deterministic continuity audit, and per-platform anti-duplicate publish confirmation.

### H3-Base-Ref2VA (INT8 & BF16) & All-Mode Model Hover Cards
- **MiniMax H3-Base-Ref2VA**: Added both Pruned INT8 and BF16 workflows, unlocked the cloud multi-image/video/audio fusion workspace with one-click `<Picture 1>` / `<Video 1>` / `<Audio 1>` prompt chips, and bundled the official `h3-prompt-writing` Skill.
- **Hover Model Preview Cards**: Added translucent hover cards explaining model strengths and GPU/VRAM recommendations across Local ComfyUI (Image & Video), Google Colab (Video), and ZaoSeq (Image & Video).

### ZaoSeq Cloud GPU & Zero-Popup Local Secret Storage
- **ZaoSeq Cloud GPU Integration**: Added progressive GUI setup wizard, one-click Ed25519 SSH key generation, and model-aware GPU selection with streamlined Generation and Settings panels.
- **Zero-Popup Credential Storage**: Added `0600` local private secret storage with smooth Keychain migration so ad-hoc macOS builds stop prompting repeatedly for Login Keychain passwords on launch.
- **5-Language Localization (1,648 keys)**: Verified 0 missing keys, 0 duplicates, and 0 placeholder mismatches across Traditional Chinese, Simplified Chinese, English, Japanese, and Korean.

## 2027.01.4 — Reliable Transition Drag-Drop, Auth Guard & Audio Clarity (2026-12-17)

### Multitrack Editing & Audio Quality
- **Fixed Left-Panel Transition Drag-and-Drop**: Wired `md-transition:...` payload detection directly into `TimelineMarqueeNSView` (AppKit drag receiver), preventing the marquee overlay from rejecting non-file string drags. Dropping a transition card now highlights the timeline, respects locked tracks, clamps overlap safely to adjacent clip durations, and snaps accurately to the nearest video seam.
- **Preserved Detached Video Audio Quality**: Detached video audio clips (`.mp4/.mov/.mkv/...`) placed on `A1 旁白/音效` are no longer mistakenly treated as spoken narration for 85Hz high-pass / vocal EQ, and broadcast `loudnorm` LRA was widened to `11` for more natural ambient soundscapes.

### Creative Agent & Colab Video Models (Codex-Reviewed)
- **Eliminated False-Positive Mid-Turn `auth_required` Kills**: Added an `agent_authenticated` state guard and restricted plain-text login scanning to non-JSON startup prompts, while properly detecting structured Claude `is_error` / Codex `turn.failed` 401 errors and Codex `mcp_tool_call` events.
- **Colab H3 Video Model Choice (`prism` / `upd5` / `eros_max`)**: Creative Agent now asks which built-in Colab H3 video model to use during planning (before storyboard approval), and `production_plan.py` smart routing now preserves `eros_max` alongside `prism` and `upd5`.

## 2027.01.3 — Colab Keepalive Heartbeat, Explicit Fallback Consent & Codex-Verified Fixes (2026-12-16)

### Google Colab Reliability & Explicit User Control
- **8-Minute Keepalive Heartbeat for Held GPUs**: `--keep-until-manual` now runs a detached keepalive watchdog (`colab exec -f status.py` every 8 minutes) so warm Colab GPUs stay alive during 20–30 minute storyboard/keyframe discussions without Google Colab idle-reclaiming them, guarded by `runtime_lock`, a 3-hour safety cap, and remote-reclaim lease pruning.
- **Explicit Consent Before Local Fallback**: When an approved Colab GPU video job encounters temporary full capacity (`L4 / G4 / A100` unavailable), the Creative Agent now pauses and asks the user before switching to local ComfyUI or motion graphics instead of falling back silently.

### Editing, Comfy Desktop & Stability Polish (Codex-Reviewed)
- **Cleaner Create Workspace**: Removed the floating AI cursor overlay from the Create chat canvas while keeping full Media Library scanning and 4-specialist Swarm multi-cursor drag-and-drop on the Edit workspace (fixed lead cursor slot contention and one-click Edit stop-cancellation guard).
- **Complete Comfy Desktop Model Mapping**: Preserved full `checkpoints / diffusion_models / unet / text_encoders / clip / vae / loras` model paths from both the standalone Comfy Desktop core and extra model directories, and enabled manual picker recovery for custom standalone installs outside `~/ComfyUI-Installs`.

## 2027.01.2 — Zero-Prompt Comfy Desktop Auto-Discovery & Swarm Multi-Cursor Editing (2026-12-16)

### Local ComfyUI Desktop Auto-Discovery
- **Automatic Comfy Desktop Detection**: Automatically reads `~/Library/Application Support/Comfy Desktop/installations.json` and `settings.json` (plus `~/ComfyUI-Installs/*` and legacy `~/Library/Application Support/ComfyUI/config.json`) so clicking **Start Managed Engine** launches immediately on fresh installs without forcing a manual `~/Documents/ComfyUI` folder picker.
- **Clear Missing-Runtime Guidance**: If no initialized Comfy Desktop / ComfyUI Python runtime is found, displays a clear dialog with Download / Manual Folder / Cancel actions and adds visible `NSOpenPanel` instructions.

### Multi-Agent Swarm Cursor Choreography & Colab Reliability
- **Full-Workspace Edit Overlay & Media Library Scanning**: Lifted the non-interactive AI cursor overlay to the entire Edit workspace. During visual analysis and contact-sheet generation, the lead cursor inspects thumbnails inside the left Media Library with gentle hover-safe auto-scrolling and live background step updates.
- **Multi-Cursor Split & Translucent Ghost Clip Drag-Drop**: When timeline assembly begins, the lead cursor pulses and splits into up to 4 specialist cursors (**AI Editor**, **AI Transitions**, **AI Subtitles**, **AI Voice**) carrying translucent clip/badge cards with real thumbnails from the left panels onto `V1`, `T1`, and `A1` tracks.
- **Automatic Colab Stale Lease Reconciliation**: `h3run.py sessions` and Klipora's held-GPU banner now reconcile against the live Google Colab server and automatically prune stale local lease files once a runtime has been reclaimed remotely.
- **5-Language UI (1,395 keys)**: Verified 0 missing keys, 0 duplicates, and 0 placeholder mismatches across Traditional Chinese, Simplified Chinese, English, Japanese, and Korean.

## 2027.01.1 — Creative History, Live Agent Presence & Bundled Skills (2026-12-14)

### Creative Workspace & Multi-Agent Presence
- **Persistent Conversation History Sidebar**: Added a collapsible left-hand **Conversation History** sidebar in the Create workspace with `Active` / `Archived` tabs, New Chat, Rename, Archive/Unarchive, and safe Delete (never deletes generated media in `Jobs/`).
- **Legacy History Migration & In-Chat Media Thumbnails**: Automatically migrates prior `AgentSessions` conversations, preserves original conversation start timestamps (`yyyy/MM/dd HH:mm`) without modifying dates on view-only open, and renders clickable image and video thumbnails directly inside chat bubbles (including automatic session-folder fallback discovery).
- **Multi-Agent Cursor Presence Overlay**: Built an original, non-interactive SwiftUI multi-agent cursor overlay across the Create workspace and Multitrack Editor canvas so users can follow active AI editing and generation steps in real time, with macOS Reduce Motion / video-playback throttling and a one-click toggle.

### Bundled Creative Skills & Localization
- **Bundled Read-Only Skills**: Added built-in `banana3-25d-parallax` (2.5D depth-parallax animation workflow, MIT) and `logo-design` (logo design skill with 1,432 reference brand SVGs, MIT + full `TRADEMARKS.md` notice in **Settings → About & Licenses**), auto-discovered from `Contents/Resources/skills/`.
- **5-Language UI (1,375 keys)**: Expanded and verified 0 missing keys, 0 duplicates, and 0 placeholder mismatches across Traditional Chinese, Simplified Chinese, English, Japanese, and Korean.

## 2027.01 — Klipora 2027 Launch Edition (2026-12-11)

### Interface Redesign & First-Run Onboarding (Wave 1)
- **Darkroom Palette Refinement**: Replaced high-saturation blue fills with a calm slate-blue selection system across workspace tabs, segmented controls, sidebar navigation, and onboarding steps, keeping coral strictly for primary CTAs while preserving Klipora's unified capsule & continuous corner radius language.
- **Redesigned 5-Step First-Run Onboarding**:
  - **Step 1 (Prepare Workspace)**: Capability-first overview, dedicated **FFmpeg & Microphone Access** card (one-click FFmpeg install without Homebrew, Homebrew option, verification, native macOS microphone permission prompt with automatic foreground refresh), and explicit ComfyUI shared model directory opt-in.
  - **Step 2–5**: Clearer Creative Agent selection (Antigravity / Codex / Claude), collapsible installed models list with live disk-space summary, clearer Colab billing & warm-runtime guidance, and honest per-capability status summary.
- **Redesigned 6-Tab Settings Center**:
  - Reorganized **General**, **Local Engines** (unified ComfyUI & Voicebox advanced endpoints + relocated FFmpeg), **Cloud & API** (Colab surfaced first with structured Compute Units & rate panel), **AI Agents & Automation** (clear separation between Creative Agent and external MCP server), **Models & Storage** (includes HuggingFace token), and **About & Licenses** (clean expandable component manifest).
- **Streamlined Generation Inspector**:
  - Collapsed low-frequency engine/workflow settings so the **Scene & Motion** prompt box appears immediately above the fold, added inline engine status + quick Start/Stop, surfaced exact disabled reasons right above the Generate CTA, removed duplicate video mode selector, and styled optional reference counts neutrally (`0 / 1 · Optional`).
- **Complete 5-Language UI (1,340 keys)**: Verified 0 missing keys, 0 duplicates, and 0 placeholder mismatches across Traditional Chinese, Simplified Chinese, English, Japanese, and Korean.

### Core Creative, Voice, Cloud & Editing Engine
- **Adobe-Style Klipora 2027 Splash Screen**: Clean key-art launch cover with silent background self-checks.
- **33 Curated International Voices**: Female (10), Male (9), Kids (9), and Elders (5) with instant local Qwen3-TTS 1.7B previews and lossless voice-cloning reference preservation.
- **GPU Hardware Export & Smooth 60fps Preview**: Default `H.264 / HEVC (VideoToolbox GPU)` export with `nv12`/`p010le` pixel formats, host-clock-anchored playback, and one-click **Smooth Proxy** preview toggle.
- **Non-Destructive Handheld Stabilization (Apple Vision + GPU)**: Two-pass Apple Vision motion analysis (`Smooth Follow` & `Tripod Lock`) with shared preview/export stabilization cache.
- **Google Colab Cloud Reliability & Storyboard Approval Workflow**:
  - Smart GPU fallback (`L4 24GB → A100 40/80GB → G4 96GB Flagship`), 1080P hardware lock, warm-runtime session reuse with explicit manual release, fast dead-session recovery, and turn-based Storyboard Approval & QC Contact Sheet verification.
- **Multitrack Editing**: 58 zero-black-flash FFmpeg `xfade` transitions, multi-clip cross-track dragging, native Finder drag-and-drop import, auto/manual audio detach, 60-Style Visual StyleBook, one-click Visual Auto-Edit, and `-14 LUFS` audio mastering.
