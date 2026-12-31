<div align="center">

# Klipora 2027 — First-Run Setup & 5-Step Getting Started Guide

**English** · [繁體中文](GETTING_STARTED.zh-Hant.md) · [简体中文](GETTING_STARTED.zh-Hans.md) · [日本語](GETTING_STARTED.ja.md) · [한국어](GETTING_STARTED.ko.md)

[← Back to README](../README.md) · [⬇ Download Klipora 2027.01.7 DMG](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)

</div>

---

> **System Requirement:** **macOS 14.0+ on Apple Silicon (M1 / M2 / M3 / M4)** only.  
> **Zero-stress setup:** You do **not** need to install everything up front. Every optional step can be skipped and revisited anytime via **Setup & Connections → General → Install Missing Components & Diagnostics**.

---

## 1. 30-Second Overview: 3 Ways to Use Klipora

| Setup Tier | Best For | What You Need |
| :--- | :--- | :--- |
| **1. Ready-to-Edit Studio** | Multitrack editing, subtitles, stabilization & GPU export right away | One-click **FFmpeg** install in Step 1 (no Homebrew required) |
| **2. Free Local AI Studio** | 24GB+ Apple Silicon Macs for free offline image/video/voice generation | Install **ComfyUI Desktop** + download local models in Step 3 |
| **3. Cloud AI Short-Film Pipeline** | One-sentence AI Director, storyboards, lip-synced video & long shots | Recommended: **Google Antigravity** + **Google Colab** (both covered by one Google AI Pro subscription) |

---

## 2. Dependency Checklist: What's Built-In vs. What to Install

### 1. Already Bundled Inside `Klipora.app` (Zero Install)
- Klipora multitrack timeline, 60fps smooth preview & Apple Vision video stabilization
- Native CoreText subtitle & title renderer
- Voicebox standalone local neural voice server
- Node.js + HyperFrames motion-title engine

### 2. Installed Automatically Inside Klipora's Onboarding Wizard
- **FFmpeg Media Engine (Required for editing & export):** One-click install in Step 1 (no Homebrew needed), or choose Homebrew / custom binary path.
- **Microphone Access (Optional):** One-click **Allow Microphone** in Step 1 for voiceover recording and voice cloning.
- **Local Audio AI Environment (Optional, ~600 MB):** Check the box in Step 1 for vocal separation & auto-subtitles.
- **Google Colab CLI (Optional):** One-click install in Step 1 or Step 4 for cloud GPU acceleration.
- **Local AI Model Weights (Optional):** Pick models by task & RAM in Step 3; shared weights are deduplicated automatically.

### 3. Only 2 External Apps Need Manual Download (Both Optional)
1. **ComfyUI Desktop** (https://www.comfy.org/download)
   - **When needed:** Required if you want **free local image (Z-Image / Krea / SDXL) or video (Wan 2.2)** generation on your Mac. Skip if you only edit or use cloud generation.
2. **Desktop AI Agent CLI (Pick Any One)**
   - **When needed:** Required only for the **Create** workspace AI Director, Auto-Edit, and Mografy motion graphics (skip for manual editing/generation):
     - ⭐ **Recommended First: Google Antigravity (`agy`)** — https://antigravity.google/download  
       *Best value: A single **Google AI Pro** subscription covers both **Antigravity** (with built-in image generation) and **Google Colab Compute Units** for cloud H3 video — no need to pay for multiple AI subscriptions.*
     - **OpenAI Codex CLI (`codex`)** — https://developers.openai.com/codex/cli/ (great if you already have a ChatGPT / OpenAI subscription)
     - **Anthropic Claude Code (`claude`)** — https://code.claude.com/docs/en/setup (great if you already have a Claude subscription)

---

## 3. Download, Install & First Launch (macOS Gatekeeper)

1. Download `Klipora-2027.01.7-AppleSilicon.dmg` from **[GitHub Releases (`2027.01.7`)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)**.
2. Open the DMG and drag **`Klipora.app`** into **`Applications`**.
3. **If macOS warns "unidentified developer" on first launch:**
   - **Option A:** Right-click `Klipora.app` → **Open** → click **Open** again.
   - **Option B:** Open **System Settings → Privacy & Security**, scroll down, and click **Open Anyway**.
4. Klipora automatically opens the **5-Step Onboarding Wizard**.

---

## 4. Walkthrough: The 5-Step Onboarding Wizard

### Step 1 — Prepare Workspace (Essentials)
1. **Interface Language:** Switch live between English, Traditional Chinese, Simplified Chinese, Japanese, and Korean.
2. **Media Transcoding & Microphone Access:**
   - **FFmpeg (Required):** If marked *Not Installed*, click **Install FFmpeg (One-Click)** (no Homebrew required), or use **Install via Homebrew** / **Choose Path…**.
   - **Microphone (Optional):** Click **Allow Microphone** to grant macOS permission for voiceover recording & voice cloning. If previously denied, click **Open System Settings** — Klipora refreshes automatically when you return.
3. **ComfyUI Desktop & Optional Components:**
   - For local generation, install **ComfyUI Desktop** (https://www.comfy.org/download), launch it once, return to Step 1 and click **Re-detect**, then check **Share Klipora model directory with ComfyUI** (writes `extra_model_paths.yaml` so models are never duplicated).
   - Optionally check **Local Audio AI** and/or **Google Colab CLI**, then click **Apply Selected Setup** (runs in the background).

### Step 2 — Creative Agent (Pick One / Optional)
- Klipora auto-detects **Google Antigravity (recommended)**, **Codex CLI**, and **Claude Code**.
- If it's your first time using a detected CLI, click **Terminal Login** to authenticate.
- Click **Skip for now** if you prefer manual editing and generation.

### Step 3 — Choose Models (Optional)
- Pending models are grouped by **Image / Video / Voice & Subtitles** with recommended RAM (16GB / 24GB+ / 32GB+).
- Installed models are collapsed below. Check what you want and click **Start Background Download** — downloads continue safely even if you close the wizard.

### Step 4 — Cloud Acceleration via Google Colab (Optional)
> ⚠️ **Billing Note:** Cloud H3 video requires a **paid Google Colab plan (e.g., Google AI Pro) or Compute Units**. Local-only users can click **Skip (Local Only)**.

1. Install Colab CLI in one click if missing.
2. Click **Sign In via Browser…**, authorize your Google account, paste the `4/0A...` code, and submit.
3. Click **Check Sign-In & Balance** to verify your Compute Units.
4. Pick your default GPU (`L4` most economical, `A100` balanced speed/VRAM, `G4` 96GB flagship).
5. **Warm Runtime Notice:** Enabling **Keep Warm After Run** reuses the same GPU across consecutive batches to save boot/download time, **but continues billing until you manually click Release in the workspace**.

### Step 5 — Ready (Honest Status Summary)
- Shows exact status pills (**Ready Now**, **Installed · Stopped**, **Downloading**, **Token Saved · Unchecked**, **Optional · Skipped**) with one-click jumps back to any missing step.
- Click **Enter Klipora Workspace** to begin!

---

## 5. Your First 3-Minute Quick Wins

1. **Try Multitrack Editing:** Switch to **Edit**, drag clips from Finder onto the timeline, and click **Export MP4** for Apple Silicon GPU-accelerated export.
2. **Generate Your First Image:** Switch to **Generate**, start your local ComfyUI engine (or choose a cloud source), enter a prompt in **Scene & Motion**, and click **Generate Image**.
3. **Direct with AI:** Switch to **Create**, pick a quick starter or describe a short video idea in one sentence, review the storyboard, and produce.

---

## 6. Top 5 Beginner FAQs

1. **Why is the Generate button disabled?**  
   Check the exact reason shown directly above the button (e.g., *Enter a prompt to generate*, *Add both first and last frame images*, or *Offline*).
2. **It says "Engine Stopped" in Generate — what do I do?**  
   Click **Start** right next to the badge to launch Klipora's managed ComfyUI engine, or switch **Source** to Google Colab / Online API.
3. **Why do First/Last Frames and Multi-Keyframe say "Colab only"?**  
   Those multi-segment video modes run on cloud MiniMax H3; switch **Source** to **Online · Google Colab** to unlock them.
4. **How do I install skipped components later?**  
   Open **Setup & Connections → General → Install Missing Components & Diagnostics** anytime to jump straight to Steps 1–4.
5. **Will updating Klipora erase my models or projects?**  
   **No.** Models, voice profiles, and projects live in `~/Library/Application Support/Klipora/`. Simply drag the new `Klipora.app` over the old one in `Applications` (**never use third-party uninstallers like AppCleaner**, which may delete your model folders).
