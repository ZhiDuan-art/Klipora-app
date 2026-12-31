# Security, Privacy & Release Policy

Klipora is an independent macOS desktop application built for Apple Silicon (`arm64`). This document explains Klipora's local-first security architecture, credential handling, network boundaries, and release integrity practices.

---

## 1. Local-First & Zero Telemetry

- **No analytics, no tracking, no background phone-home:** Klipora does not collect usage telemetry, crash uploads, or user media metadata.
- **Projects stay on your Mac:** All timelines, media imports, voice profiles, and model weights live locally under `~/Library/Application Support/Klipora/` (or your chosen Jobs output folder).
- **Offline capable:** Multitrack editing, GPU export, video stabilization, subtitles, and local ComfyUI / Voicebox generation work completely offline once components/models are installed.

---

## 2. Credential & Secret Handling

- **macOS Keychain for image APIs and Hugging Face:** Optional API keys (OpenAI Image API, Gemini Image API, HuggingFace token) are stored exclusively in the system **macOS Keychain**. They are never written to project files, JSON configs, or shell history.
- **ZaoSeq:** The ad-hoc build saves new ZaoSeq keys in a user-private local file (file mode `0600`, directory mode `0700`). Existing Keychain entries can be migrated from the app. File permissions restrict access but are not encryption.
- **Google Colab OAuth:** Managed via official `google-colab-cli` user OAuth only when explicitly initiated by the user; Klipora never asks for your Google password.
- **Explicit paid-compute consent:** Cloud GPU jobs (Colab and ZaoSeq) and paid image APIs require explicit user selection/confirmation; Klipora never silently upgrades GPU tiers or invokes paid APIs without user action.

---

## 3. Local Automation Server (MCP) Security

- **Disabled by default:** The built-in Model Context Protocol (MCP) server is **off** until explicitly enabled in **Setup & Connections → AI Agents & Automation**.
- **Loopback-only binding:** When enabled, the server listens strictly on `127.0.0.1` (never exposed to LAN or the public internet).
- **Mandatory Bearer Token:** Every MCP request requires a locally generated random access token, which can be regenerated anytime from Settings.

---

## 4. Distribution, Code Signing & Integrity Verification

- **Closed-source prebuilt app:** Starting from `v1.3.0`, Klipora is distributed as a prebuilt macOS `.dmg` via [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases).
- **Ad-hoc signing & macOS Gatekeeper:** Because Klipora is currently distributed free of charge by an independent developer without a paid Apple Developer Notarization certificate, macOS Gatekeeper will prompt on first launch.
  - Use macOS's standard per-app approval (**Right-click `Klipora.app` → Open**, or **System Settings → Privacy & Security → Open Anyway**).
  - **Never** disable System Integrity Protection (SIP) or global Gatekeeper (`spctl --master-disable`).
- **SHA-256 verification:** Download the DMG and [SHA256SUMS](https://github.com/ZhiDuan-art/Klipora-app/releases/download/2027.01.7/SHA256SUMS) from the same [2027.01.7 release](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7). In the folder containing both files, run the following command and check for `OK` before installing.
  ```bash
  shasum -a 256 -c SHA256SUMS
  ```

---

## 5. Release & Versioning Policy

- **Immutable release binaries:** Going forward, each published stable release tag (e.g., `2027.01`, `2027.01.1`, `2027.02`) maps to a single immutable `.dmg` and matching `SHA256SUMS` file. Bug fixes and refinements ship under a new incremental patch/minor tag with corresponding `CHANGELOG.md` entries rather than overwriting prior release assets.
- **Third-party component transparency:** Klipora clearly distinguishes bundled runtimes (CoreText renderer, Voicebox server, Node.js/HyperFrames) from user-installed external tools (FFmpeg, ComfyUI Desktop, optional desktop AI CLIs). Full component paths and licenses are inspectable in-app under **Setup & Connections → About & Licenses**.

---

## 6. Reporting a Security Issue

If you discover a security concern or suspicious behavior, please open an issue on [GitHub Issues](https://github.com/ZhiDuan-art/Klipora-app/issues) or contact the maintainer directly via GitHub.
