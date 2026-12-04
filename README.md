<div align="center">

<img src="docs/banners/klipora-banner-en.png" alt="Klipora v1.2.0 Hero Banner" width="100%" />

# Klipora

**All-in-One Local AI Agent Studio, Image/Video Generator, Neural Voice & Multitrack Video Editor for Apple Silicon**

*Clip (`Klip`) × Luminous Spatial Aura (`-ora`) — Direct AI Agents, Skills, Voices, Local/Colab Visuals & Multitrack Cuts Offline on macOS.*

**English** · [繁體中文](docs/README.zh-Hant.md) · [简体中文](docs/README.zh-Hans.md) · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md)

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-111113?style=flat-square)](#hardware-requirements)
[![Languages](https://img.shields.io/badge/Languages-繁中%20%7C%20简中%20%7C%20EN%20%7C%20日本語%20%7C%20한국어-4F8BFF?style=flat-square)](#5-language-localization)
[![Release](https://img.shields.io/badge/Release-v1.3.2%20DMG-F46B53?style=flat-square)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.3.2)
[![Sponsor](https://img.shields.io/badge/Sponsor-%E2%9D%A4%20Support%20Klipora-EA4AAA?style=flat-square)](https://portaly.cc/chihtuan)
[![Changelog](https://img.shields.io/badge/Changelog-%F0%9F%93%9D%20Debug%20Log-2B2B30?style=flat-square)](CHANGELOG.md)

</div>

---

> **Notice / 閉源發行公告（2026-12-05）：** Starting from **`v1.3.0`**, Klipora transitions to **closed-source binary distribution**. The public source tree in this repository remains frozen at `v1.2.7` for historical reference. All latest versions (`v1.3.2+`) remain freely downloadable and ready to install on Apple Silicon macOS via **[GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases)**!  
> **自 `v1.3.0` 起，Klipora 轉為閉源發行**（本倉庫內的公開原始碼停留在 `v1.2.7` 不再更新），所有最新功能與更新均持續透過 **[GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases)** 提供 `.dmg` 安裝檔免費下載使用。
>
> **Latest Release — `v1.3.2` (2026-12-05):** **60-Style Visual StyleBook**, **All 58 FFmpeg `xfade` Transitions (6 Category Tabs)**, **One-Click Visual Auto-Edit (Contact Sheet + Floating Bottom-Right AI Edit Assistant Drawer)**, **Broadcast Audio Mastering Toggle (`-14 LUFS` + Vocal Presence + Auto-Ducking)**, **Kokoro 82M Default English TTS**, **Unified Multi-Select Batch Editing & Cross-Track Drag**, and **Zero-Warning Core Reliability Hardening**. See **[Changelog](CHANGELOG.md)** · **[Download v1.3.2 DMG](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.3.2)**.

## Product Demo Video (`v1.2.0`)

*Official `v1.2.0` Fairytale Papercraft promo — produced end-to-end with Klipora: 3D pop-up paper dioramas via the `papercraft` Skill, Colab `10Eros-Max 8-step` cinema, live Create Agent & Multitrack UI walkthroughs, local neural narration & bespoke music-box score:*
**[▶ Download v1.2.0 English 1080p Master](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.2.0/Klipora-Promo-v1.2.0-en-1080p.mp4)** · **[▶ Download v1.2.0 繁體中文配音版 1080p 原檔](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.2.0/Klipora-Promo-v1.2.0-zh-Hant-1080p.mp4)**

https://github.com/user-attachments/assets/e8b7f079-5c4e-4485-b661-e9e10f96c248

<details>
<summary>▶ Watch Traditional Chinese Voiceover Version (繁體中文童話配音＋字幕版 · 48s)</summary>

https://github.com/user-attachments/assets/cc1d94fc-a790-42d0-917a-f2ca4bbc4517

</details>

---

## Interface Showcase (`v1.2.0` Live Captures)

<table>
  <tr>
    <th width="50%" align="center">"Create" AI Agent Home &amp; Cross-Mac Local Skills Hub</th>
    <th width="50%" align="center">AI Image &amp; Video Generation Workspace (9 Ratios · 1K–8K · FP8)</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/screenshots/01-startup-selfcheck.png" alt="Create AI Agent Home" width="100%" /></td>
    <td width="50%" align="center"><img src="docs/screenshots/02-generate-workspace.png" alt="Generate Workspace" width="100%" /></td>
  </tr>
  <tr>
    <th width="50%" align="center">Multitrack Editor — AI-Assembled Papercraft Fairytale Timeline</th>
    <th width="50%" align="center">Setup, 4-Step Onboarding &amp; 5-Language Connections</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="docs/screenshots/03-edit-workspace.png" alt="Edit Workspace" width="100%" /></td>
    <td width="50%" align="center"><img src="docs/screenshots/04-settings-connections.png" alt="Setup &amp; Connections" width="100%" /></td>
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
- **Local Neural Voice Studio (`VoiceDesign` + `BreezyVoice` + `Qwen3-TTS`)**:
  - **`Qwen3-TTS 1.7B VoiceDesign` (MLX 8-bit)**: Invent completely new voices from natural-language persona descriptions (age, gender, accent, emotion) with 4 quick presets and one-click **"Save as Profile"** into your 68-voice library.
  - **`MediaTek BreezyVoice` (Default Taiwanese Mandarin)**, **`Qwen3-TTS 1.7B Base`**, **`Chatterbox Turbo`**, plus offline **`Breeze-ASR-26`** automatic subtitles & vocal separation.
- **Local-First AI Image & Video Generation**: Native ComfyUI bridge with curated profiles (**`Z-Image Turbo FP8` 16GB Lite**, `Z-Image Turbo`, `RedCraft 1.5 AIO`, `MOSS-Image BF16`, `Krea-2 Turbo BF16`, plus local `Wan 2.2 14B MoE 4-step`, `Wan 2.2 5B`, and `LTX-Video 13B` with Apple Silicon MPS FP8→FP16 hook), hardware requirement badges, **9 common aspect ratios + Auto-Match Source Aspect + `1K / 2K / 4K / 8K` image output**, top-level **Img2Img Denoise slider**, and custom `.safetensors` / LoRA management.
- **Pro Multitrack Video Editor**: Native SwiftUI + CoreText + FFmpeg + HyperFrames timeline with **marquee drag multi-selection**, batch ripple delete across video/audio/text/shape tracks, **per-clip stutter-free audio playback**, 14 transitions, color filters, and 10-bit HEVC / H.264 MP4 export.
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
1. Download **`Klipora-1.2.7-arm64.dmg`** from [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.7).
2. Drag **Klipora.app** into **Applications**.
3. **First-launch macOS Gatekeeper approval** (open-source ad-hoc signed build, not Apple-notarized):
   - Try opening **Klipora.app** once; when macOS blocks it, click **Done** (do **not** move to Trash).
   - Open **System Settings → Privacy & Security**, scroll down to **Security**, and click **Open Anyway** next to Klipora, then authenticate with Touch ID or your password.
   - *(Optional Terminal shortcut if macOS says the app is "damaged":)*
     ```bash
     xattr -cr /Applications/Klipora.app
     ```
4. Follow the built-in 4-step Onboarding Wizard to check hardware, connect ComfyUI, and select starter models.

### Option 2 — Deploy Automatically with Your AI Coding Agent (Codex / Claude / Antigravity)
Give your AI coding agent `https://github.com/ZhiDuan-art/Klipora-app` and ask it to follow **[DEPLOY_WITH_AI.md](DEPLOY_WITH_AI.md)**.

### Option 3 — Build from Source
```bash
git clone https://github.com/ZhiDuan-art/Klipora-app.git
cd Klipora-app/work/studio
bash build-app.sh /tmp/Klipora.app
```

---

## Support Klipora

If Klipora saves you time or helps your creative workflow, consider supporting its ongoing development:

[![Support on Portaly](https://img.shields.io/badge/Support%20Klipora-%E2%9D%A4%20Portaly%20(Card%20%2F%20PayPal)-EA4AAA?style=for-the-badge)](https://portaly.cc/chihtuan)

- **Ongoing Maintenance:** Keeping ComfyUI workflows, new local image/video/TTS models, and 5-language updates running smoothly on Apple Silicon.
- **Future Aspiration (No Guarantee):** If sponsorship grows enough over time, we hope to eventually consider Apple Developer Program notarization to reduce macOS Gatekeeper prompts, though this is not guaranteed.

---

## Licenses & Third-Party Notices

Copyright © 2026 **Chih Tuan Chang** ([meteor199311@gmail.com](mailto:meteor199311@gmail.com)). All rights reserved.

See `work/studio/resources/THIRD_PARTY_NOTICES.md` and `work/studio/resources/LICENSE-Voicebox`. Large AI model weights are never bundled in this repository and remain subject to their respective upstream model licenses.
