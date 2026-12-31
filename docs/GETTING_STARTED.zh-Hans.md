<div align="center">

# Klipora 2027 初次安装与 5 步骤上手指南

[English](GETTING_STARTED.md) · [繁體中文](GETTING_STARTED.zh-Hant.md) · **简体中文** · [日本語](GETTING_STARTED.ja.md) · [한국어](GETTING_STARTED.ko.md)

[← 返回主页 README](README.zh-Hans.md) · [⬇ 下载 Klipora 2027.01.7 DMG](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)

</div>

---

> **系统要求**：仅支持 **macOS 14.0+（Apple Silicon M1 / M2 / M3 / M4）**。  
> **安心提示**：无需一次装齐所有工具才能开始使用——每个选用步骤都可先跳过，随时可在右上角 **「组件与连接设置 → 常规 → 补装组件与诊断」** 跳回补装。

---

## 一、30 秒看懂：你可以如何使用 Klipora？

| 使用方式 | 适合人群 | 需要额外准备什么 |
| :--- | :--- | :--- |
| **1. 开箱多轨剪辑工作站** | 想马上剪片、加字幕、防抖与 GPU 导出 | 仅需在引导第 1 步一键安装 **FFmpeg**（免 Homebrew） |
| **2. 纯本机免费 AI 创作** | 拥有 24GB+ Apple Silicon Mac，想免费本机生图／生片／配音 | 安装 **ComfyUI Desktop** ＋ 在引导第 3 步下载本机模型 |
| **3. 云端高效 AI 短剧／长片** | 想用一句话交给 AI 导演做分镜、对口型视频与长镜头 | 推荐 **Google Antigravity** ＋ **Google Colab**（同一个 Google AI Pro 订阅一站搞定） |

---

## 二、安装前盘点：哪些已内置？哪些要自己装？

### 1. 已内置在 `Klipora.app` 中（完全不用装）
- Klipora 多轨剪辑、60fps 流畅预览、Apple Vision 画面防抖
- CoreText 原生中文／多语系字幕与标题渲染器
- Voicebox 本机语音服务器核心
- Node.js + HyperFrames 动态字卡引擎

### 2. Klipora 首次引导内「一键／勾选」即可自动完成
- **FFmpeg 音视频转码（剪辑与导出必备）**：第 1 步点击「一键安装 FFmpeg」（免 Homebrew），或选用 Homebrew／指定路径。
- **麦克风权限（选用）**：第 1 步点击「授权麦克风」（用于录制旁白与声音克隆）。
- **本机音频 AI 环境（选用，约 600 MB）**：第 1 步勾选后台建置（人声分离与自动字幕）。
- **Google Colab CLI（选用）**：第 1 步或第 4 步一键安装（连接云端 GPU）。
- **本机 AI 模型权重（选用）**：第 3 步按用途与内存勾选后台下载（自动去重共享文件）。

### 3. 只有这 2 类外部软件需自行到官网安装（均按需选装）
1. **ComfyUI Desktop**（https://www.comfy.org/download）
   - **何时需要**：想在 Mac 本机免费生图（Z-Image / Krea / SDXL）或生片（Wan 2.2）时**必须先安装**；仅做剪辑或全程云端可跳过。
2. **桌面 AI 代理 CLI（三选一即可）**
   - **何时需要**：想使用「创作」页 AI 一句话导演、自动剪辑与 Mografy 动态图形时，安装以下任一家即可：
     - ⭐ **首推：Google Antigravity (`agy`)** — https://antigravity.google/download  
       *最省订阅：同一个 **Google AI Pro** 订阅即可同时使用 Antigravity 桌面代理（含内置生图）与 Google Colab 云端 GPU 额度（Compute Units），无需多付几家费用。*
     - **OpenAI Codex CLI (`codex`)** — https://developers.openai.com/codex/cli/（已有 ChatGPT / OpenAI 账号可直接沿用）
     - **Anthropic Claude Code (`claude`)** — https://code.claude.com/docs/en/setup（已有 Claude 账号可直接沿用）

---

## 三、下载、安装与首次打开（macOS Gatekeeper）

1. 前往 **[GitHub Releases (`2027.01.7`)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)** 下载 `Klipora-2027.01.7-AppleSilicon.dmg`。
2. 双击挂载 DMG，将 **`Klipora.app`** 拖曳至 **`Applications`** 文件夹。
3. **首次打开若提示「无法验证开发者」**：
   - **方法 A**：右键点击 `Klipora.app` → 点击「打开」→ 在弹窗再次点击「打开」。
   - **方法 B**：打开「系统设置 → 隐私与安全性」，滚动到底部点击「仍要打开」。
4. 启动后自动进入 **5 步骤首次引导向导**。

---

## 四、5 步骤引导详解

1. **步骤 1｜准备工作台**：选择 5 语系界面 → 一键安装 **FFmpeg** → 按需点击 **「授权麦克风」**；如需本机生图，先安装 **ComfyUI Desktop** 后点击「重新检测」并勾选「让 ComfyUI 使用共享模型目录」。
2. **步骤 2｜创作代理**：自动检测本机 **Antigravity（首推）** / **Codex CLI** / **Claude Code**，首次使用点击「终端机登录」完成授权；不需 AI 导演可先跳过。
3. **步骤 3｜选择模型**：按 **图片 / 视频 / 语音与字幕** 及内存建议勾选待下载模型，点击「开始后台下载」（关闭窗口也会继续下载）。
4. **步骤 4｜Google Colab 云端加速（选用）**：需付费 Colab 方案或 Compute Units。一键安装 CLI → 浏览器登录粘贴 `4/0A...` 授权码 → 检查额度 → 选择 `L4 / A100 / G4`。（开启「跑完暂留热机」后任务完成仍会持续计费，请务必手动点击「释放热机」。）
5. **步骤 5｜开始使用**：清晰区分「立即可用」「已安装・未启动」「下载中」「选用跳过」，缺项可直接跳回对应步骤，点击 **「进入 Klipora 工作台」** 即可开始！

---

## 五、常见问题（FAQ）

1. **为什么「生成图片／视频」按钮无法点击？** 按钮正上方会直接显示具体原因（如 `请先输入提示词`、`请加入首帧和尾帧图片`）。
2. **显示「引擎未启动」怎么办？** 点击旁边的 **「启动」** 启动本机 ComfyUI 托管引擎，或将上方来源切换为 Google Colab／在线 API。
3. **「首尾影格／多影格」标示「需 Colab」？** 将来源切换至 `在线 · Google Colab` 即可解锁。
4. **以后怎么补装跳过的组件？** 右上角 **「组件与连接设置 → 常规 → 补装组件与诊断」** 随时直跳第 1–4 步。
5. **升级新版会丢失模型吗？** 不会，模型与项目存于 `~/Library/Application Support/Klipora/`。直接覆盖 `Klipora.app` 即可（**切勿使用 AppCleaner 等卸载工具删除旧版**）。
