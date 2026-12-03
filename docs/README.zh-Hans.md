<div align="center">

<img src="banners/klipora-banner-zh-Hans.png" alt="Klipora v1.2.0 横幅 Banner" width="100%" />

# Klipora

**专为 Apple Silicon 打造的 AI Agent 创作工作站 × 本地图像生成 × 神经语音 × 多轨影音剪辑**

*取自 Clip（`Klip`）× 光晕与空间感（`-ora`）——在 macOS 上用一句话调度 AI Agent、本地 Skills、神经配音与多轨剪辑。*

[English](../README.md) · [繁體中文](README.zh-Hant.md) · **简体中文** · [日本語](README.ja.md) · [한국어](README.ko.md)

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-111113?style=flat-square)](#硬件需求建议)
[![Languages](https://img.shields.io/badge/支持语言-繁中%20%7C%20简中%20%7C%20EN%20%7C%20日本語%20%7C%20한국어-4F8BFF?style=flat-square)](#5-国语言本地化)
[![Release](https://img.shields.io/badge/下载-v1.2.7%20DMG-F46B53?style=flat-square)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.7)
[![赞助支持](https://img.shields.io/badge/%E8%B5%9E%E5%8A%A9%E6%94%AF%E6%8C%81-%E2%9D%A4%20Portaly-EA4AAA?style=flat-square)](https://portaly.cc/chihtuan)
[![更新与除错记录](https://img.shields.io/badge/%E6%9B%B4%E6%96%B0%E4%B8%8E%E9%99%A4%E9%94%99%E8%AE%B0%E5%BD%95-CHANGELOG-2B2B30?style=flat-square)](../CHANGELOG.md)

</div>

---

> **最新发布 — `v1.2.7`（2026-12-03）**：**内置原生本地 Streamable HTTP MCP 自动化服务器（`127.0.0.1:17499/mcp`）** — 基于 macOS 原生 `Network.framework` 零依赖实现 MCP `2025-03-26`／`2024-11-05` 服务器（强制本地回环、Bearer Token 鉴权、DNS Rebinding 防护与实时状态显示），开放 9 项工具让外部 **Claude Code**、**Codex**、**Antigravity** 实时读取项目、导入素材、多轨组轨与触发导出。查看完整 **[更新与除错记录（CHANGELOG.md）](../CHANGELOG.md)** · **[下载 v1.2.7 DMG](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.7)**。

## 实机操作宣传视频（`v1.2.0` 童话纸雕版）

*全新 `v1.2.0` 官方童话宣传片——全程由 Klipora 端到端实作：接入 Codex `papercraft` 技能渲染 3D 立体纸雕场景、Google Colab `10Eros-Max 8-step` 奇幻电影镜头、实机操作界面、本地神经语音旁白与八音盒配乐，并由 AI Agent 直接组轨进时间轴导出：*
**[▶ 下载 v1.2.0 中文 1080p 高画质原档](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.2.0/Klipora-Promo-v1.2.0-zh-Hant-1080p.mp4)** · **[▶ Download v1.2.0 English 1080p Master](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.2.0/Klipora-Promo-v1.2.0-en-1080p.mp4)**

https://github.com/user-attachments/assets/cc1d94fc-a790-42d0-917a-f2ca4bbc4517

<details>
<summary>▶ Watch English Voiceover Version (英文童话配音＋字幕版 · 48s)</summary>

https://github.com/user-attachments/assets/e8b7f079-5c4e-4485-b661-e9e10f96c248

</details>

---

## 界面展示（`v1.2.0` 实机截图）

<table>
  <tr>
    <th width="50%" align="center">“创作” AI Agent 首页与跨机本地 Skills 中心</th>
    <th width="50%" align="center">AI 图像生成工作区（9 种比例・1K–8K・FP8）</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/01-startup-selfcheck.png" alt="创作 AI Agent 首页" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/02-generate-workspace.png" alt="生成工作区" width="100%" /></td>
  </tr>
  <tr>
    <th width="50%" align="center">多轨专业剪辑工作区（AI Agent 自动组轨童话纸雕宣传片）</th>
    <th width="50%" align="center">设置页、四步快速补装与 5 国语言</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/03-edit-workspace.png" alt="剪辑工作区" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/04-settings-connections.png" alt="组件与连接设置" width="100%" /></td>
  </tr>
</table>

---

## 核心特色

- **“创作” AI Agent 首页与跨机本地 Skills 中心**：支持 `+` 多文件拖放、切换本地 **Antigravity** / **Claude Code** / **Codex CLI** 与 `Auto` / `先确认计划` 双模式；自动扫描 `~/.codex/skills`、`~/.agents/skills`、`~/.claude/skills`、`~/.gemini/antigravity/skills` 与自定义导入（零硬编码路径），原生桥接 `papercraft` 3D 纸雕场景，并允许 AI Agent 直接非破坏性操作多轨时间轴。
- **本地神经语音工作室（`VoiceDesign` + `BreezyVoice` + `Qwen3-TTS`）**：新增 **`Qwen3-TTS 1.7B VoiceDesign`**（MLX 8-bit）免参考音频以文字捏出全新声线并一键存为专属角色，共用 **`MediaTek BreezyVoice`** 68 声线、**`Qwen3-TTS 1.7B Base`**、**`Chatterbox Turbo`** 及离线 **`Breeze-ASR-26`** 自动字幕与人声分离。
- **本地优先 AI 图像与视频生成**：原生集成 ComfyUI（**`Z-Image Turbo FP8` 16GB 轻量版**、`Z-Image Turbo`、`RedCraft 1.5 AIO`、`MOSS-Image BF16`、`Krea-2 Turbo BF16` 与本地 `Wan 2.2 14B MoE 4-step` / `LTX-Video 13B`），标注硬件建议门槛，支持 **9 组常见比例＋`1K / 2K / 4K / 8K` 分辨率**与自定义 `.safetensors` / LoRA 管理。
- **原生多轨音视频剪辑**：支持**鼠标拖拽框选多素材**、跨轨批量波纹删除、**各音频片段独立播放器零卡顿同步**、14 种转场、滤镜与 10-bit HEVC / H.264 MP4 导出。
- **升级版 Google Colab 云端与可选 API**：支持**启动自动连接**、**L4 / G4 / A100** GPU、毛玻璃悬停菜单（**`UPD5` / `10Eros-Max 8-step` / `PRISM`**）、**60 秒自动分段无缝续接**、**15 分钟保留热机**与 `503` 自动重试，以及可选 OpenAI / Gemini 官方图像 API。
- **重制四步后台首次引导**：引擎建置与模型下载（含 16GB FP8 轻量 3 档包）全面后台化。

---

## 5 国语言本地化

可在“组件与连接设置”或“安装引导”中免重启即时切换：**繁體中文**、**简体中文**、**English**、**日本語**、**한국어**。

---

## 硬件需求建议

| 等级 | Mac 硬件 | 统一内存 | 可用磁盘 | 推荐使用方式 |
| :--- | :--- | :--- | :--- | :--- |
| **标准** | Apple Silicon (M1–M5) | 16 GB | 25 GB+ | AI Agent + Z-Image Turbo FP8 (16GB 轻量) + VoiceDesign / BreezyVoice + 多轨剪辑 |
| **旗舰** | Apple Silicon Pro / Max / Ultra | 24–64 GB+ | 80 GB+ | AI Agent + Z-Image / RedCraft / MOSS / Krea-2 + Wan 2.2 14B MoE + 多组 LoRA |
| **云端混合** | 任一 Apple Silicon Mac | 16 GB | 10 GB+ | AI Agent + 本地剪辑 + Google Colab (L4/G4/A100) / 官方网页或可选 API |

---

## 安装方式

1. 前往 [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.7) 下载 **`Klipora-1.2.7-arm64.dmg`**，将 **Klipora.app** 拖入 **Applications（应用程序）**。
2. **首次打开需在 macOS「隐私与安全性」中强制打开**（开源免费内测版尚未经 Apple 公证，macOS 15+ 已取消右键直接打开）：
   - 先双击打开一次 **Klipora.app**，弹出拦截提示时点“**完成**”（请勿移到废纸篓）。
   - 前往 **系统设置 → 隐私与安全性**，向下滚动至“**安全性**”，点击 Klipora 旁的“**仍要打开**”并验证密码／触控 ID 即可。
   - *（若提示“已损坏”，也可在终端运行：`xattr -cr /Applications/Klipora.app`）*
3. 也可直接将仓库链接 `https://github.com/ZhiDuan-art/Klipora-app` 交给你的 Codex／AI 工具，按 **[DEPLOY_WITH_AI.md](../DEPLOY_WITH_AI.md)** 自动部署。

---

## 赞助支持开发

如果 Klipora 对你的创作流程有帮助，欢迎请作者喝杯咖啡支持持续开发（支持信用卡与 PayPal）：

[![赞助 Klipora](https://img.shields.io/badge/%E8%B5%9E%E5%8A%A9%E6%94%AF%E6%8C%81%20Klipora-%E2%9D%A4%20Portaly-EA4AAA?style=for-the-badge)](https://portaly.cc/chihtuan)

---

## 版权与联系

Copyright © 2026 **Chih Tuan Chang**（[meteor199311@gmail.com](mailto:meteor199311@gmail.com)）. All rights reserved.
