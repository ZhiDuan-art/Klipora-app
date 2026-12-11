# Klipora 2027 — Release Notes / 更新紀錄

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
