# Install Klipora with an AI Agent (Antigravity / Codex / Claude Code)

> **Klipora is distributed as a prebuilt macOS Apple Silicon app via [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases).**
> **AI agents must install only the official prebuilt `.dmg` and verify its `SHA256SUMS` checksum.**
> See [SECURITY.md](SECURITY.md) for Klipora's local-first privacy, provider-specific credential handling, and release integrity policy.

This guide lets any user hand this repository URL to an AI coding assistant and have it install the latest **Klipora** on macOS (Apple Silicon).

## 1. Prerequisites Check

```bash
uname -m                 # must print: arm64
sw_vers -productVersion  # must be 14.0 or newer
df -h ~                  # need at least ~2 GB free for the app (models are optional, downloaded later in-app)
```

If the Mac is Intel (`x86_64`) or older than macOS 14, stop and tell the user Klipora is not supported.

## 2. Download the Latest Release

```bash
mkdir -p ~/Downloads/klipora-install && cd ~/Downloads/klipora-install

# Resolve the latest release asset URLs from the GitHub API
API="https://api.github.com/repos/ZhiDuan-art/Klipora-app/releases/latest"
curl -fsSL "$API" -o latest.json
DMG_URL=$(python3 -c "import json;d=json.load(open('latest.json'));print(next(a['browser_download_url'] for a in d['assets'] if a['name'].endswith('.dmg')))")
SUM_URL=$(python3 -c "import json;d=json.load(open('latest.json'));print(next((a['browser_download_url'] for a in d['assets'] if a['name'].startswith('SHA256SUMS')),''))")

curl -fL -o "$(basename "$DMG_URL")" "$DMG_URL"
[ -n "$SUM_URL" ] && curl -fsSL -o SHA256SUMS.txt "$SUM_URL"
```

(If the GitHub CLI is installed and logged in, `gh release download --repo ZhiDuan-art/Klipora-app --pattern '*.dmg' --pattern 'SHA256SUMS*'` also works.)

## 3. Verify the Checksum

```bash
shasum -a 256 -c SHA256SUMS.txt
```

It must print `OK`. If it fails, delete the download and stop — do not install.

## 4. Install to /Applications

```bash
DMG=$(ls *.dmg | head -n 1)
MNT=$(hdiutil attach "$DMG" -nobrowse -readonly | awk -F'\t' '/\/Volumes\//{print $NF}' | tail -n 1)

# If an older Klipora is running, ask the user to quit it first.
ditto "$MNT/Klipora.app" /Applications/Klipora.app
hdiutil detach "$MNT"
```

If `/Applications/Klipora.app` already exists, ask the user before replacing it. User projects, models, and settings live in `~/Library/Application Support/Klipora` and are not touched by reinstalling.

## 5. First Launch

```bash
open /Applications/Klipora.app
```

If macOS says the developer cannot be verified, tell the user to **right-click `Klipora.app` → Open → Open**, or go to **System Settings → Privacy & Security → Open Anyway**. Do not disable Gatekeeper or run quarantine-stripping commands on the user's behalf.

On first launch Klipora opens a **5-step onboarding wizard** (Traditional Chinese / Simplified Chinese / English / Japanese / Korean). Optional components such as FFmpeg, Microphone access, ComfyUI Desktop integration, local models, and Google Colab are configured from inside the app only after the user chooses them. See [First-Run 5-Step Setup Guide](docs/GETTING_STARTED.md).

## Safety Rules for AI Agents

- Install only from the official Releases of `ZhiDuan-art/Klipora-app`, and always verify `SHA256SUMS`.
- Never disable Gatekeeper or alter system security settings on the user's behalf.
- Never auto-download multi-GB models without explicit user selection and a free-disk check.
- Never store API keys in JSON/env files; use Klipora’s settings for the selected provider. See [credential handling](SECURITY.md#2-credential--secret-handling).
- Never move `.app` bundles to Trash on Macs with AppCleaner SmartDelete enabled (replace directly via `ditto`).
