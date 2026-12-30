<div align="center">

<img src="docs/banners/klipora-banner-en.png" alt="Klipora 2027 Hero Banner" width="100%" />

# Klipora 2027

**All-in-One Local AI Agent Studio, Image/Video Generator, Neural Voice & Multitrack Video Editor for Apple Silicon**

*Clip (`Klip`) × Luminous Spatial Aura (`-ora`) — Direct AI Agents, Skills, Voices, Local/Colab Visuals & Multitrack Cuts Offline on macOS.*

**English** · [繁體中文](docs/README.zh-Hant.md) · [简体中文](docs/README.zh-Hans.md) · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md)

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-111113?style=flat-square)](#hardware-requirements)
[![Languages](https://img.shields.io/badge/Languages-繁中%20%7C%20简中%20%7C%20EN%20%7C%20日本語%20%7C%20한국어-4F8BFF?style=flat-square)](#5-language-localization)
[![Release](https://img.shields.io/badge/Release-2027.01.7%20DMG-F46B53?style=flat-square)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)
[![Getting Started](https://img.shields.io/badge/Guide-First--Run%20Setup-2A364C?style=flat-square)](docs/GETTING_STARTED.md)
[![Sponsor](https://img.shields.io/badge/Sponsor-%E2%9D%A4%20Support%20Klipora-EA4AAA?style=flat-square)](https://portaly.cc/chihtuan)
[![Changelog](https://img.shields.io/badge/Release%20Notes-CHANGELOG-2B2B30?style=flat-square)](CHANGELOG.md)
[![Security](https://img.shields.io/badge/Security-Local--First%20%26%20Keychain-26372F?style=flat-square)](SECURITY.md)

</div>

---

> **Klipora 2027 (`2027.01.7`)** — Free Apple Silicon macOS release via **[GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)** · 📖 **[First-Run 5-Step Setup Guide](docs/GETTING_STARTED.md)**.
>
> **Highlights:** **Code Reels Workshop (`Create → Code Reels` with 60-Style Live Procedural Covers, Connected AI Agent Picker for Claude / Codex / Antigravity, Custom Canvas Resolution/FPS, Interactive Bezier Curves & One-Click Multitrack Timeline Import)**, **Natural Taiwanese Mandarin & Multi-Engine TTS Polish (BreezyVoice Spoken-Number Normalizer & Qwen3-TTS VoiceDesign Seed/Single-Pass Fix)**, **Klipora AI Director (Phases 1–3 + `ai-director` Skill & 16 MCP Tools)**, **MiniMax H3-Base-Ref2VA (INT8 & BF16)**, **ZaoSeq Cloud GPU & Zero-Popup Secret Storage (`0600`)**, and **Complete 5-Language UI (1,744 keys)**. See **[Changelog](CHANGELOG.md)** · **[Download Klipora 2027 (2027.01.7) DMG](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)**.

> [!TIP]
> ### 📖 First-Run 5-Step Setup Guide · 初次安裝與 5 步驟上手指南
> New to Klipora? Start here — see what's already bundled vs. optional installs (**FFmpeg** one-click, **Microphone**, **ComfyUI Desktop** for free local generation, and **Google Antigravity** recommended first for all-in-one Google AI Pro + Colab):
>
> **[📖 Read Full Guide (English)](docs/GETTING_STARTED.md)** · **[繁體中文指南](docs/GETTING_STARTED.zh-Hant.md)** · **[简体中文指南](docs/GETTING_STARTED.zh-Hans.md)** · **[日本語ガイド](docs/GETTING_STARTED.ja.md)** · **[한국어 가이드](docs/GETTING_STARTED.ko.md)**

---

## Code Reels Workshop (`2027.01.7` New)

Create pure-code motion graphics and hybrid illustrated reels right inside **Create → Code Reels**, powered by Klipora's bundled offline **HyperFrames** renderer and `code-reels` Skill — ready out of the box after first-run setup:

- **60-Style Live Procedural Covers**: Pick any style from the **60-Style Visual StyleBook** and immediately preview a bespoke, zero-CDN animated cover inside the Workshop `WKWebView` (English hero title + localized subtitle following your active UI language).
- **Connected AI Agent Picker & Dual Modes**: Choose your active agent (**Claude Code**, **Codex**, or **Antigravity**) and switch between **AI Character Illustration + Code Hybrid** and **Pure Code Animation (No Image Gen)** directly from the top Video Idea bar.
- **Custom Canvas, Interactive Bezier Curves & Multitrack Import**: Set custom pixel resolution (`Width × Height`), `24 / 30 / 60 FPS`, and aspect presets (`9:16`, `16:9`, `1:1`, `4:5`), tune scene motion with the visual Cubic-Bezier editor, and render offline MP4s straight into your **Media Library** or **Multitrack Timeline**.

---

## Klipora AI Director (`2027.01.6`)

Direct full MVs, short films, and multi-shot projects in natural language inside **Create → AI Director**, sharing one single source of truth (`Director/project.json`, snapshots, `ai-director` Skill, and 16 `klipora_director_*` local MCP tools) across **Codex, Claude Code, Antigravity, and Klipora's native GUI**:

- **Project Bible**: Pin final character, scene, and prop references (`direct_model_input` vs. `start_frame_prep`) with SHA-256 verification and reference-log search.
- **Storyboard Editor & Storyboard Audition**: Edit shot beats (goal, obstacle, action, consequence, next-shot state), audition **Storyboard / Film / Top-Bottom Compare** with zero-jump single-audio sync, animated title overlays, A/B candidate preview, and non-destructive recut save & one-click restore.
- **Offline Generation Queue & Review Center**: Queue shots/reshoots offline without auto-renting GPUs, log natural-language review notes with automatic neighboring-shot expansion, and export Markdown director reports.
- **Autonomy & Delivery (3 Operation Modes)**: Choose **Director Mode**, **Collaborative Mode (Recommended Default)**, or **Autonomous Mode** (per-project hard budget cap & auto-teardown rules), plus deterministic continuity audits and per-platform anti-duplicate publish confirmation.

---

## Product Showcase Film (`v1.3.2` — 60-Style Visual StyleBook & Multitrack Master)

*Official `v1.3.2` 64-second showcase film — produced end-to-end inside Klipora with 20+ curated styles from the **60-Style Visual StyleBook**, **MediaTek BreezyVoice** (Taiwan Mandarin) & **Kokoro 82M** (English) neural narration, Suno cinema score, broadcast **`-14 LUFS`** vocal-clarity audio mastering, and 58 FFmpeg `xfade` transitions:*

**[⬇ Download v1.3.2 English 1080p Master (50 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-en-1080p.mp4)** · **[⬇ 下載 v1.3.2 繁體中文配音版 1080p 原檔 (66 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-tw-1080p.mp4)**

https://github.com/user-attachments/assets/29eb794a-1d13-460e-93de-09fdf6f1625c

<details>
<summary>▶ Watch Traditional Chinese Voiceover Version (繁體中文 BreezyVoice 台灣國語配音＋字幕版 · 64s)</summary>

https://github.com/user-attachments/assets/09774bd1-9ddf-43b6-a7ec-a088f1055eeb

</details>

---

## Interface Showcase (`2027` Live Captures)

<table>
  <tr>
    <th width="50%" align="center">"Create" AI Agent Home &amp; 60-Style Visual StyleBook</th>
    <th width="50%" align="center">Built-In 60-Style Visual StyleBook (6 Categories · Original Thumbnails)</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/screenshots/en/01-create.png" alt="Create AI Agent Home" width="100%" /></td>
    <td width="50%" align="center"><img src="docs/screenshots/05-visual-stylebook-60.jpg" alt="60-Style Visual StyleBook" width="100%" /></td>
  </tr>
  <tr>
    <th width="50%" align="center">2027 Multitrack Editor — One-Click Visual Auto-Edit &amp; AI Edit Assistant</th>
    <th width="50%" align="center">AI Image &amp; Video Generation Workspace (9 Ratios · 1K–8K · FP8)</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/screenshots/en/03-edit.png" alt="2027 Multitrack Edit Workspace" width="100%" /></td>
    <td width="50%" align="center"><img src="docs/screenshots/en/02-generate.png" alt="Generate Workspace" width="100%" /></td>
  </tr>
</table>

---

## Why Klipora?

Most AI creators bounce between 5 disconnected tools: one web tab for generating images, another script for LoRAs, a terminal for AI agents and local TTS voiceovers, a browser for cloud video, and a heavy NLE just to cut and add subtitles.

**Klipora unifies the entire creative pipeline into a single native macOS darkroom workstation:**

- **"Create" AI Agent Home & Local Skills Hub**:
  - Start any project with a single prompt and drag-and-drop attachments using your local **Antigravity**, **Claude Code**, or **Codex CLI** agent in **Auto** or **Confirm Plan** mode.
  - **Cross-Mac Dynamic Skill Discovery**: Automatically discovers and deduplicates installed skills across `~/.codex/skills`, `~/.agents/skills`, `~/.claude/skills`, `~/.gemini/antigravity/skills`, and Klipora's own folder/ZIP imports (zero hardcoded paths) — including 3D pop-up scenes via `papercraft`.
  - **Direct Multitrack Timeline Control**: Agents inspect live project snapshots and non-destructively append video clips, voiceovers, music, and subtitles straight onto your timeline.
- **60-Style Visual StyleBook (`2027`)**: Built-in 6-category × 60 original thumbnail visual style browser — single-select prompt injection in **Generate** mode, and multi-select up to 3 styles (1 Primary + 2 Supporting Style Pills) in **Create** Agent mode.
- **One-Click Visual Auto-Edit & Floating AI Edit Assistant (`2027`)**: Click **"一鍵剪輯" (One-Click Auto-Edit)** in the Edit Media Library to generate a numbered **Visual Contact Sheet** so multimodal AI Agents visually understand even randomly named clips, auto-arrange narrative cuts & transitions onto the timeline, and continue refining music/voiceover/pacing in the bottom-right floating **AI Edit Assistant** drawer.
- **Pro Multitrack Video Editor (All 58 FFmpeg `xfade` Transitions)**: Native SwiftUI + CoreText + FFmpeg + HyperFrames timeline with **6-category 58-transition picker**, unified marquee & `⌘/Shift` **multi-select batch editing** across video & audio tracks, **cross-track vertical drag (`V1 ↔ V2` / `A1 ↔ A2`)**, independent video fade-in/fade-out, and optional **Broadcast Audio Mastering (`-14 LUFS` + vocal clarity + BGM auto-ducking)** in 10-bit HEVC / H.264 MP4 export.
- **Local Neural Voice Studio (`BreezyVoice` + `Kokoro 82M` + `Qwen3-TTS VoiceDesign`)**:
  - **`MediaTek BreezyVoice` (Default Taiwanese Mandarin)** with Apple Silicon MPS acceleration & 258-entry Taiwan pronunciation dictionary, **`Kokoro 82M` (Default English)**, **`Qwen3-TTS 1.7B VoiceDesign` (MLX 8-bit)**, plus offline **`Breeze-ASR-26`** automatic subtitles & vocal separation.
- **Upgraded Google Colab Cloud Studio & Optional APIs**: Auto-reconnecting Google Colab OAuth bridge with **L4 / G4 / A100** GPUs, translucent hover-info picker for **`UPD5` / `10Eros-Max 8-step` / `PRISM`** H3 video models, **60s seamless multi-segment auto-extend**, **15-min Keep-Warm GPU toggle** with hardened watchdog shutdown, and `503` backoff retry — alongside opt-in OpenAI and Gemini image APIs (Keychain-only storage).
- **Rebuilt 4-Step Onboarding Wizard**: Background engine setup & starter model downloads (including the 16GB FP8 3-file starter pack) that continue even if you close the wizard.

---

## 5-Language Localization

Switch languages anytime inside **Setup & Connections** or the **Onboarding Wizard** — no restart required:

- [繁體中文](docs/README.zh-Hant.md) (`zh-Hant`)
- [简体中文](docs/README.zh-Hans.md) (`zh-Hans`)
- **English** (`en`)
- [日本語](docs/README.ja.md) (`ja`)
- [한국어](docs/README.ko.md) (`ko`)

---

## Hardware Requirements

| Tier | Mac Hardware | Unified Memory | Free Disk | Recommended Workflow |
| :--- | :--- | :--- | :--- | :--- |
| **Standard** | Apple Silicon (M1/M2/M3/M4/M5) | 16 GB | 25 GB+ | AI Agent + Z-Image Turbo FP8 (16GB Lite) + VoiceDesign / BreezyVoice + Multitrack Edit |
| **Pro / Flagship** | Apple Silicon Pro / Max / Ultra | 24–64 GB+ | 80 GB+ | AI Agent + Z-Image / RedCraft / MOSS / Krea-2 + Wan 2.2 14B MoE + Multiple LoRAs |
| **Cloud Hybrid** | Any Apple Silicon Mac | 16 GB | 10 GB+ | AI Agent + Local Editing + Google Colab (L4/G4/A100) / Official Web or Opt-in APIs |

---

## Installation

### Option 1 — Download `.dmg` (Recommended)
1. Download **`Klipora-2027.01.7-AppleSilicon.dmg`** from [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7).
2. Drag **Klipora.app** into **Applications**.
3. **First-launch macOS Gatekeeper approval** (ad-hoc signed build, not Apple-notarized):
   - Right-click **Klipora.app** → **Open** → **Open** (or go to **System Settings → Privacy & Security → Open Anyway**).
4. Follow the built-in 4-step Onboarding Wizard to check hardware, connect ComfyUI, and select starter models.

### Option 2 — Install Automatically with Your AI Coding Agent (Codex / Claude / Antigravity)
Give your AI coding agent `https://github.com/ZhiDuan-art/Klipora-app` and ask it to follow **[DEPLOY_WITH_AI.md](DEPLOY_WITH_AI.md)** — it automatically downloads the latest verified `.dmg` from Releases and installs it to `/Applications`.

---

## Support Klipora

If Klipora saves you time or helps your creative workflow, consider supporting its ongoing development:

[![Support on Portaly](https://img.shields.io/badge/Support%20Klipora-%E2%9D%A4%20Portaly%20(Card%20%2F%20PayPal)-EA4AAA?style=for-the-badge)](https://portaly.cc/chihtuan)

- **Ongoing Maintenance:** Keeping ComfyUI workflows, new local image/video/TTS models, and 5-language updates running smoothly on Apple Silicon.
- **Future Aspiration (No Guarantee):** If sponsorship grows enough over time, we hope to eventually consider Apple Developer Program notarization to reduce macOS Gatekeeper prompts, though this is not guaranteed.

---

## Licenses & Third-Party Notices

Copyright © 2026 **Chih Tuan Chang** ([meteor199311@gmail.com](mailto:meteor199311@gmail.com)). All rights reserved.

See `THIRD_PARTY_NOTICES.md` and `LICENSE-Voicebox` bundled inside `Klipora.app/Contents/Resources/`. Large AI model weights are never bundled in this repository and remain subject to their respective upstream model licenses.
