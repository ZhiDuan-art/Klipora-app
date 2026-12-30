<div align="center">

<img src="banners/klipora-banner-zh-Hans.png" alt="Klipora 2027 横幅 Banner" width="100%" />

# Klipora 2027

**专为 Apple Silicon 打造的 AI Agent 创作工作站 × 本地图像生成 × 神经语音 × 多轨影音剪辑**

*取自 Clip（`Klip`）× 光晕与空间感（`-ora`）——在 macOS 上用一句话调度 AI Agent、本地 Skills、神经配音与多轨剪辑。*

[English](../README.md) · [繁體中文](README.zh-Hant.md) · **简体中文** · [日本語](README.ja.md) · [한국어](README.ko.md)

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-111113?style=flat-square)](#硬件需求建议)
[![Languages](https://img.shields.io/badge/支持语言-繁中%20%7C%20简中%20%7C%20EN%20%7C%20日本語%20%7C%20한국어-4F8BFF?style=flat-square)](#5-国语言本地化)
[![Release](https://img.shields.io/badge/下载-2027.01.7%20DMG-F46B53?style=flat-square)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)
[![初次安装引导](https://img.shields.io/badge/%E5%88%9D%E6%AC%A1%E5%AE%89%E8%A3%85-5%20%E6%AD%A5%E9%AA%A4%E4%B8%8A%E6%89%8B%E6%8C%87%E5%8D%97-2A364C?style=flat-square)](GETTING_STARTED.zh-Hans.md)
[![赞助支持](https://img.shields.io/badge/%E8%B5%9E%E5%8A%A9%E6%94%AF%E6%8C%81-%E2%9D%A4%20Portaly-EA4AAA?style=flat-square)](https://portaly.cc/chihtuan)
[![更新记录](https://img.shields.io/badge/%E6%9B%B4%E6%96%B0%E8%AE%B0%E5%BD%95-Release%20Notes-2B2B30?style=flat-square)](../CHANGELOG.md)
[![安全与隐私](https://img.shields.io/badge/%E5%AE%89%E5%85%A8%E4%B8%8E%E9%9A%90%E7%A7%81-SECURITY-26372F?style=flat-square)](../SECURITY.md)

</div>

---

> **Klipora 2027（`2027.01.7`）** — Apple Silicon macOS 免费发行版，请通过 **[GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)** 下载 `.dmg` 安装包 · 📖 **[初次安装与 5 步骤上手指南](GETTING_STARTED.zh-Hans.md)**。
>
> **核心亮点**：**全新动态短视频工作坊（`创作 → 动态短视频`：60 款风格图鉴实时纯代码动态封面、已连接 AI Agent 切换（Claude／Codex／Antigravity）、自定义画布分辨率与 FPS、互动贝塞尔速度曲线、一键渲染并导入多轨剪辑）**、**台湾国语与三引擎神经配音自然度升级（BreezyVoice 口语数字规范化、Qwen3-TTS VoiceDesign 单段稳定声线与 Seed 控制）**、**Klipora AI 导演（第一～三阶段＋`ai-director` Skill 与 16 个共用 MCP 工具）**、**MiniMax H3-Base-Ref2VA（INT8／BF16）**、**ZaoSeq 云端 GPU 与零弹窗私密存储（`0600`）**，以及**完整 5 国语言界面（1,744 词条）**。查看 **[更新记录（CHANGELOG.md）](../CHANGELOG.md)** · **[下载 Klipora 2027 (2027.01.7) DMG](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)**。

> [!TIP]
> ### 📖 初次安装与 5 步骤上手指南
> 第一次使用 Klipora？这里一次看懂内置组件与选装项目（**FFmpeg 一键安装**、**麦克风权限**、本机生图必备 **ComfyUI Desktop**，以及首推 **Google Antigravity** 一站整合 Google AI Pro＋Colab）：
>
> **[📖 阅读完整简体中文上手指南](GETTING_STARTED.zh-Hans.md)** · **[繁體中文](GETTING_STARTED.zh-Hant.md)** · **[English](GETTING_STARTED.md)** · **[日本語](GETTING_STARTED.ja.md)** · **[한국어](GETTING_STARTED.ko.md)**

---

## 全新功能：动态短视频工作坊（Code Reels · `2027.01.7`）

在 **创作 → 动态短视频** 直接以纯代码或“AI 角色插画＋Code 混合”制作动态短片，内置离线 **HyperFrames** 逐帧渲染引擎与 `code-reels` Skill，首次引导完成即可使用：

- **60 款风格图鉴实时纯代码动态封面**：从 **60 种视觉风格图鉴**任选一款，中央 `WKWebView` 立即呈现专属零外挂动态封面（英文主视觉标题＋自动跟随当前 5 国语言界面的副标题）。
- **已连接 AI Agent 切换与双创作模式**：顶部视频想法栏可直接选择 **Claude Code / Codex / Antigravity**，并切换“**AI 角色插画＋Code 混合**”或“**纯 Code 动画（免生图）**”。
- **自定义画布分辨率、贝塞尔曲线与一键导入多轨**：支持自定义宽 × 高像素、`24 / 30 / 60 FPS` 与 `9:16` / `16:9` / `1:1` / `4:5` 快捷预设，一键渲染 MP4 进入**素材库**或直接加入**多轨剪辑时间轴**。

---

## Klipora AI 导演（`2027.01.6`）

在 **创作 → AI 导演** 通过自然语言完成 MV、短片与多镜头项目的完整制作；界面、本机 MCP（16 个 `klipora_director_*` 工具）与内置 `ai-director` Skill 共用同一份 `Director/project.json` 与版本快照，**Codex / Claude / Antigravity 可无缝接续工作**：

- **项目设定库**：管理角色、场景、道具定稿图（区分“直接输入模型”与“制作起始图”）、SHA-256 校验与参考图校验表检索。
- **分镜编辑器与分镜试听**：编辑运镜与导演节拍，支持“漫画分镜／成片预览／上下对照”单音轨同步试听、片名图层叠加、A/B 候选预览与非破坏式换镜另存／一键恢复。
- **离线生成队列与审片中心**：本地整理待拍与补拍清单（绝不自动租机或扣费），支持判定筛选与导出 Markdown 导演验收报告。
- **自主与交付（三种操作模式）**：支持**导演模式**、**协作模式（默认推荐）**与**自主模式**（单片预算硬上限与自动停机规则），内置确定性连戏审片与分平台防重复发文确认。

---

## 实机宣传视频（`v1.3.2` 60 风格图鉴 × 多轨母带展示版）

*全新 `v1.3.2` 64 秒官方展示片——全程于 Klipora 内完成：采用 **60 种原创视觉风格图鉴**多风格画面、**MediaTek BreezyVoice** 与 **Kokoro 82M 英文**神经旁白、Suno 电影配乐、**`-14 LUFS` 广播级音频母带化**与 58 种 FFmpeg `xfade` 转场：*

**[⬇ 下载 v1.3.2 中文 1080p 高画质原档 (66 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-tw-1080p.mp4)** · **[⬇ Download v1.3.2 English 1080p Master (50 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-en-1080p.mp4)**

https://github.com/user-attachments/assets/09774bd1-9ddf-43b6-a7ec-a088f1055eeb

<details>
<summary>▶ Watch English Voiceover Version (英文 Kokoro 82M 配音＋字幕版 · 64s)</summary>

https://github.com/user-attachments/assets/29eb794a-1d13-460e-93de-09fdf6f1625c

</details>

---

## 界面展示（`2027` 实机截图）

<table>
  <tr>
    <th width="50%" align="center">“创作” AI Agent 首页与 60 种风格图鉴</th>
    <th width="50%" align="center">内置 60 种原创视觉风格图鉴（6 大分类・原创缩略图）</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/zh-Hans/01-create.png" alt="创作 AI Agent 首页" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/05-visual-stylebook-60.jpg" alt="60 种视觉风格图鉴" width="100%" /></td>
  </tr>
  <tr>
    <th width="50%" align="center">多轨专业剪辑（一键视觉剪辑＋AI 剪辑助理）</th>
    <th width="50%" align="center">AI 图像生成工作区（9 种比例・1K–8K・FP8）</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/zh-Hans/03-edit.png" alt="多轨剪辑工作区" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/zh-Hans/02-generate.png" alt="生成工作区" width="100%" /></td>
  </tr>
</table>

---

## 核心特色

- **“创作” AI Agent 首页与跨机本地 Skills 中心**：支持 `+` 多文件拖放、切换本地 **Antigravity** / **Claude Code** / **Codex CLI** 与 `Auto` / `先确认计划` 双模式；自动扫描 `~/.codex/skills`、`~/.agents/skills`、`~/.claude/skills`、`~/.gemini/antigravity/skills` 与自定义导入（零硬编码路径），原生桥接 `papercraft` 3D 纸雕场景，并允许 AI Agent 直接非破坏性操作多轨时间轴。
- **60 种原创视觉风格图鉴（`2027`）**：内置 6 大分类 × 60 张原创缩略图卡片，生成模式支持单选提示词注入，创作模式支持多选最多 3 种风格（1 主＋2 辅）以 Style Pills 带入 AI 对话。
- **一键视觉看图剪辑与右下角 AI 剪辑助理（`2027`）**：点击素材库“**一键剪辑**”自动生成带编号与秒数的视觉联络表（Contact Sheet），让多模态 AI Agent 看懂随机命名素材再自动排轨与配转场，并在右下角浮动“**AI 剪辑助理**”连续调整配乐、旁白与节奏。
- **原生多轨专业音视频剪辑（全 58 种 FFmpeg `xfade` 转场＋音画分离）**：结合 SwiftUI、CoreText 字幕渲染、FFmpeg 与 HyperFrames，支持 **6 大分类 58 种转场**与**零闪黑帧网格渲染**、**自动／手动音画分离（Detach Audio）**、框选与 `⌘/Shift` 多选批量调参、跨轨拖拽（`V1 ↔ V2` / `A1 ↔ A2`）、独立视频淡入淡出，以及可自由开关的**广播级音频母带化（`-14 LUFS`＋人声提亮＋配乐自动避让）**与 10-bit HEVC / H.264 MP4 导出。
- **本地神经语音工作室（`BreezyVoice` + `Kokoro 82M` + `Qwen3-TTS VoiceDesign`）**：内置 **`MediaTek BreezyVoice`**（MPS GPU 加速与 258 条发音频词典）、**`Kokoro 82M`（默认英文）**、**`Qwen3-TTS 1.7B VoiceDesign`**（MLX 8-bit，免参考音频以文字捏出全新声线）以及离线 **`Breeze-ASR-26`** 自动字幕与人声分离。
- **本地优先 AI 图像与视频生成**：原生集成 ComfyUI（**`Z-Image Turbo FP8` 16GB 轻量版**、`Z-Image Turbo`、`RedCraft 1.5 AIO`、`MOSS-Image BF16`、`Krea-2 Turbo BF16` 与本地 `Wan 2.2 14B MoE 4-step` / `Wan 2.2 5B` / `LTX-Video 13B`），标注硬件建议门槛，支持 **9 组常见比例＋`1K / 2K / 4K / 8K` 分辨率**与自定义 `.safetensors` / LoRA 管理。
- **升级版 Google Colab 云端与可选 API**：支持**启动自动连接**、**L4 / G4 / A100** GPU、毛玻璃悬停菜单（**`UPD5` / `10Eros-Max 8-step` / `PRISM`**）、**60 秒自动分段无缝续接**、**15 分钟保留热机**与 `503` 自动重试，以及可选 OpenAI / Gemini 官方图像 API（密钥仅存于 macOS 钥匙串）。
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

1. 前往 [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7) 下载 **`Klipora-2027.01.7-AppleSilicon.dmg`**，将 **Klipora.app** 拖入 **Applications（应用程序）**。
2. **首次打开需在 macOS「隐私与安全性」中强制打开**（免费发行版，采用本地 ad-hoc 签名、尚未经 Apple 公证，macOS 15+ 已取消右键直接打开）：
   - 先双击打开一次 **Klipora.app**，弹出拦截提示时点“**完成**”（请勿移到废纸篓）。
   - 前往 **系统设置 → 隐私与安全性**，向下滚动至“**安全性**”，点击 Klipora 旁的“**仍要打开**”并验证密码／触控 ID 即可。
   - *（若提示“已损坏”，也可在终端运行：`xattr -cr /Applications/Klipora.app`）*
3. 也可直接将仓库链接 `https://github.com/ZhiDuan-art/Klipora-app` 交给你的 Codex／Claude／Antigravity AI 工具，按 **[DEPLOY_WITH_AI.md](../DEPLOY_WITH_AI.md)** 自动部署。

---

## 赞助支持开发

如果 Klipora 对你的创作流程有帮助，欢迎请作者喝杯咖啡支持持续开发（支持信用卡与 PayPal）：

[![赞助 Klipora](https://img.shields.io/badge/%E8%B5%9E%E5%8A%A9%E6%94%AF%E6%8C%81%20Klipora-%E2%9D%A4%20Portaly-EA4AAA?style=for-the-badge)](https://portaly.cc/chihtuan)

---

## 版权与联系

Copyright © 2026 **Chih Tuan Chang**（[meteor199311@gmail.com](mailto:meteor199311@gmail.com)）. All rights reserved.
