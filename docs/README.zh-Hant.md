<div align="center">

<img src="banners/klipora-banner-zh-Hant.png" alt="Klipora 2027 橫幅 Banner" width="100%" />

# Klipora 2027

**專為 Apple Silicon 打造的 AI Agent 創作工作站 × 本機影像生成 × 神經語音 × 多軌影音剪輯**

*取自 Clip（`Klip`）× 光暈與空間感（`-ora`）——在 macOS 上用一句話調度 AI Agent、本機 Skills、神經配音與多軌剪輯。*

[English](../README.md) · **繁體中文** · [简体中文](README.zh-Hans.md) · [日本語](README.ja.md) · [한국어](README.ko.md)

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-111113?style=flat-square)](#硬體需求建議)
[![Languages](https://img.shields.io/badge/支援語言-繁中%20%7C%20简中%20%7C%20EN%20%7C%20日本語%20%7C%20한국어-4F8BFF?style=flat-square)](#5-國語言在地化)
[![Release](https://img.shields.io/badge/下載-2027.01.7%20DMG-F46B53?style=flat-square)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)
[![初次安裝引導](https://img.shields.io/badge/%E5%88%9D%E6%AC%A1%E5%AE%89%E8%A3%9D-5%20%E6%AD%A5%E9%A9%9F%E4%B8%8A%E6%89%8B%E6%8C%87%E5%8D%97-2A364C?style=flat-square)](GETTING_STARTED.zh-Hant.md)
[![贊助支持](https://img.shields.io/badge/%E8%B4%8A%E5%8A%A9%E6%94%AF%E6%8C%81-%E2%9D%A4%20Portaly-EA4AAA?style=flat-square)](https://portaly.cc/chihtuan)
[![更新紀錄](https://img.shields.io/badge/%E6%9B%B4%E6%96%B0%E7%B4%80%E9%8C%84-Release%20Notes-2B2B30?style=flat-square)](../CHANGELOG.md)
[![安全與隱私](https://img.shields.io/badge/%E5%AE%89%E5%85%A8%E8%88%87%E9%9A%B1%E7%A7%81-SECURITY-26372F?style=flat-square)](../SECURITY.md)

</div>

---

> **Klipora 2027（`2027.01.7`）** — Apple Silicon macOS 免費發行版，請透過 **[GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)** 下載 `.dmg` 安裝檔 · 📖 **[初次安裝與 5 步驟上手指南](GETTING_STARTED.zh-Hant.md)**。
>
> **核心亮點**：**全新動態短影音工作坊（`創作 → 動態短影音`：60 款風格圖鑑即時純程式動態封面、已連接 AI Agent 切換（Claude／Codex／Antigravity）、自訂畫布解析度與 FPS、互動貝茲速度曲線、一鍵算圖並匯入多軌剪輯）**、**台灣國語與三引擎神經配音自然度升級（BreezyVoice 數字口語化與參考音檔嚴格綁定、Qwen3-TTS VoiceDesign 單段穩定聲線與 Seed 控制）**、**Klipora AI 導演（第一～三階段＋`ai-director` Skill 與 16 個共用 MCP 工具）**、**MiniMax H3-Base-Ref2VA（INT8／BF16）**、**ZaoSeq 雲端 GPU 與零彈窗私密儲存（`0600`）**，以及**完整 5 國語言介面（1,744 詞條）**。檢視 **[更新紀錄（CHANGELOG.md）](../CHANGELOG.md)** · **[下載 Klipora 2027 (2027.01.7) DMG](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)**。

> [!TIP]
> ### 📖 初次安裝與 5 步驟上手指南
> 第一次使用 Klipora？這裡一次看懂哪些已內建、哪些可選裝（**FFmpeg 一鍵安裝**、**麥克風權限**、本機生圖必備 **ComfyUI Desktop**，以及首推 **Google Antigravity** 一站整合 Google AI Pro＋Colab）：
>
> **[📖 閱讀完整繁中上手指南](GETTING_STARTED.zh-Hant.md)** · **[English](GETTING_STARTED.md)** · **[简体中文](GETTING_STARTED.zh-Hans.md)** · **[日本語](GETTING_STARTED.ja.md)** · **[한국어](GETTING_STARTED.ko.md)**

---

## 全新功能：動態短影音工作坊（Code Reels · `2027.01.7`）

在 **創作 → 動態短影音** 直接以純程式碼或「AI 角色插畫＋Code 混合」製作動態短片，內建離線 **HyperFrames** 逐幀算圖引擎與 `code-reels` Skill，首次引導完成即可直接使用：

- **60 款風格圖鑑即時純程式動態封面**：從 **60 種視覺風格圖鑑**任選一款，中央 `WKWebView` 立即呈現該風格專屬的零外掛動態封面（英文主視覺標題＋自動跟隨目前 5 國語言介面的副標題）。
- **已連接 AI Agent 切換與雙創作模式**：頂部影片想法列可直接選擇偏好的 AI Agent（**Claude Code / Codex / Antigravity**），並切換「**AI 角色插畫＋Code 混合**」或「**純 Code 動畫（免生圖）**」。
- **自訂畫布解析度、貝茲曲線與一鍵匯入多軌**：支援自訂寬 × 高像素、`24 / 30 / 60 FPS` 與 `9:16` / `16:9` / `1:1` / `4:5` 快捷預設，搭配視覺化貝茲速度曲線，一鍵算圖 MP4 進入**素材庫**或直接加入**多軌剪輯時間軸**。

---

## Klipora AI 導演（`2027.01.6`）

在 **創作 → AI 導演** 透過自然語言完成 MV、短片與多鏡頭專案的完整製作；介面、本機 MCP（16 個 `klipora_director_*` 工具）與內建 `ai-director` Skill 共用同一份 `Director/project.json` 與版本快照，**Codex / Claude / Antigravity 可無縫接續工作**：

- **專案設定庫**：管理角色、場景、道具定稿圖（區分「直接輸入模型」與「製作起始圖」）、SHA-256 校驗與參考圖校驗表檢索；更換定稿僅標記受影響分鏡，保留已核准成片。
- **分鏡編輯器與分鏡試聽**：編輯運鏡與導演節拍（目標／阻礙／動作／後果／下一鏡狀態），支援「漫畫分鏡／成片預覽／上下對照」不跳時單一音軌同步試聽、片名圖層疊加、A/B 候選預覽、自然語言審片與非破壞式另存／一鍵回復（剪輯區可一鍵返回同一份分鏡）。
- **離線生成佇列與審片中心**：整理待拍攝與待補拍清單（絕不自動租機或產生費用），支援判定篩選、定位與匯出 Markdown 導演驗收報告。
- **自主與交付（三種操作模式）**：提供**導演模式**（逐階段確認）、**協作模式（預設推薦）**（Agent 自主執行，重要階段確認）與**自主模式**（設定單片預算硬上限與自動停機規則），並內建確定性連戲審片與分平台防重複發文確認。

---

## 實機宣傳影片（`v1.3.2` 60 風格圖鑑 × 多軌母帶展示版）

*全新 `v1.3.2` 64 秒官方展示片——全程於 Klipora 內完成：採用 **60 種原創視覺風格圖鑑**多風格畫面、**MediaTek BreezyVoice 台灣國語**與 **Kokoro 82M 英文**神經旁白、Suno 電影配樂、**`-14 LUFS` 廣播級音訊母帶化**與 58 種 FFmpeg `xfade` 轉場：*

**[⬇ 下載 v1.3.2 繁體中文 1080p 高畫質原檔 (66 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-tw-1080p.mp4)** · **[⬇ Download v1.3.2 English 1080p Master (50 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-en-1080p.mp4)**

https://github.com/user-attachments/assets/09774bd1-9ddf-43b6-a7ec-a088f1055eeb

<details>
<summary>▶ Watch English Voiceover Version (英文 Kokoro 82M 配音＋字幕版 · 64s)</summary>

https://github.com/user-attachments/assets/29eb794a-1d13-460e-93de-09fdf6f1625c

</details>

---

## 介面展示（`2027` 實機截圖）

<table>
  <tr>
    <th width="50%" align="center">「創作」AI Agent 首頁與 60 種風格圖鑑</th>
    <th width="50%" align="center">內建 60 種原創視覺風格圖鑑（6 大分類・原創縮圖）</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/zh-Hant/01-create.png" alt="創作 AI Agent 首頁" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/05-visual-stylebook-60.jpg" alt="60 種視覺風格圖鑑" width="100%" /></td>
  </tr>
  <tr>
    <th width="50%" align="center">2027 多軌專業剪輯（一鍵視覺剪輯＋AI 剪輯助理）</th>
    <th width="50%" align="center">AI 影像生成工作區（9 種比例・1K–8K・FP8）</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/zh-Hant/03-edit.png" alt="2027 多軌剪輯工作區" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/zh-Hant/02-generate.png" alt="生成工作區" width="100%" /></td>
  </tr>
</table>

---

## 核心特色

- **「創作」AI Agent 首頁與跨機本機 Skills 中心**：
  - 開啟即進入一句話創作台，支援 `+` 多檔拖放附件、切換本機 **Antigravity** / **Claude Code** / **Codex CLI** 與 `Auto` / `先確認計畫` 雙模式。
  - **跨機動態偵測本機 Skills**：自動掃描並整合 `~/.codex/skills`、`~/.agents/skills`、`~/.claude/skills`、`~/.gemini/antigravity/skills` 與 Klipora 自訂匯入（資料夾 / ZIP），零寫死個人路徑；原生橋接 `papercraft` 3D 紙雕場景與語音驅動分鏡。
  - **AI Agent 直接操作多軌時間軸**：Agent 可讀取專案軌道快照並安全非破壞性（`append`）將成片、紙雕場景、旁白、配樂與字幕直接放進剪輯時間軸。
- **60 種原創視覺風格圖鑑（`2027`）**：內建 6 大分類 × 60 張原創縮圖卡片，生成模式支援單選提示詞注入，創作模式支援多選最多 3 種風格（1 主＋2 輔）以 Style Pills 帶入 AI 對話。
- **一鍵視覺看圖剪輯與右下角 AI 剪輯助理（`2027`）**：點擊素材庫「**一鍵剪輯**」自動生成帶編號與秒數的視覺聯絡表（Contact Sheet），讓多模態 AI Agent 看懂隨機命名素材再自動排軌與配轉場，並於右下角浮動「**AI 剪輯助理**」連續調整配樂、旁白與節奏。
- **原生多軌專業影音剪輯（全 58 種 FFmpeg `xfade` 轉場＋音畫分離）**：結合 SwiftUI、CoreText 字幕渲染、FFmpeg 與 HyperFrames，支援 **6 大分類 58 種轉場**與**零閃黑影格網格渲染**、**自動／手動音畫分離（Detach Audio）**、框選與 `⌘/Shift` 多選批次調參、跨軌拖曳（`V1 ↔ V2` / `A1 ↔ A2`）、獨立影片淡入淡出，以及可自由開關的**廣播級音訊母帶化（`-14 LUFS`＋人聲提亮＋配樂自動避讓）**與 10-bit HEVC / H.264 MP4 匯出。
- **本機神經語音工作室（`BreezyVoice` + `Kokoro 82M` + `Qwen3-TTS VoiceDesign`）**：
  - **`MediaTek BreezyVoice`（預設台灣國語）** 支援 Apple Silicon MPS GPU 加速與內建 258 條台灣發音詞典、**`Kokoro 82M`（預設英文）**、**`Qwen3-TTS 1.7B VoiceDesign`（Apple Silicon MLX 8-bit）** 免參考音檔自然語言捏聲，以及離線 **`Breeze-ASR-26`** 台灣國語自動字幕與人聲分離。
- **本機優先 AI 圖片與影片生成**：原生整合 ComfyUI，內建精選生圖設定檔（**`Z-Image Turbo FP8` 16GB 輕量版**、`Z-Image Turbo`、`RedCraft 1.5 AIO`、`MOSS-Image BF16`、`Krea-2 Turbo BF16`）與本機 `Wan 2.2 14B MoE 4-step` / `Wan 2.2 5B` / `LTX-Video 13B` 影片（含 Apple Silicon MPS FP8→FP16 Hook），標註各模型硬體建議門檻，支援 **9 組常見比例＋自適應原圖比例＋`1K / 2K / 4K / 8K` 解析度**、外顯 **Denoise 滑桿**與自訂 `.safetensors` / LoRA 管理。
- **升級版 Google Colab 雲端與選用 API**：支援**啟動自動連線**、**L4 / G4 / A100** GPU、毛玻璃懸停說明選單（**`UPD5` / `10Eros-Max 8-step` / `PRISM`**）、**60 秒自動分段無縫續接**、**15 分鐘保留熱機開關**與 `503` 自動重試，並可選用 OpenAI / Gemini 官方圖片 API（金鑰僅存於 macOS Keychain）。
- **重製四步驟背景首次引導**：引擎建置與模型下載（含 16GB FP8 輕量 3 檔包）全面背景化，關閉視窗不中斷。

---

## 5 國語言在地化

可於「元件與連線設定」或「安裝引導」中免重啟即時切換：**繁體中文**、**简体中文**、**English**、**日本語**、**한국어**。

---

## 硬體需求建議

| 等級 | Mac 硬體 | 統一記憶體 | 可用磁碟 | 建議使用方式 |
| :--- | :--- | :--- | :--- | :--- |
| **標準** | Apple Silicon (M1–M5) | 16 GB | 25 GB+ | AI Agent + Z-Image Turbo FP8 (16GB 輕量) + VoiceDesign / BreezyVoice + 多軌剪輯 |
| **旗艦** | Apple Silicon Pro / Max / Ultra | 24–64 GB+ | 80 GB+ | AI Agent + Z-Image / RedCraft / MOSS / Krea-2 + Wan 2.2 14B MoE + 多組 LoRA |
| **雲端混合** | 任一 Apple Silicon Mac | 16 GB | 10 GB+ | AI Agent + 本機剪輯 + Google Colab (L4/G4/A100) / 官方網頁或選用 API |

---

## 安裝方式

### 方式一：直接下載 `.dmg` 安裝檔（推薦）
1. 前往 [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7) 下載 **`Klipora-2027.01.7-AppleSilicon.dmg`**。
2. 將 **Klipora.app** 拖曳至 **Applications（應用程式）** 資料夾。
3. **首次開啟需透過 macOS「隱私權與安全性」允許執行**（免費發行版，採本機 ad-hoc 簽章、尚未經 Apple 公證，macOS 15+ 已取消右鍵開啟）：
   - 先雙擊開啟一次 **Klipora.app**；跳出「無法打開／未驗證開發者」提示時點「**完成**」（請勿移至垃圾桶）。
   - 開啟 **系統設定 → 隱私權與安全性**，向下捲動至「**安全性**」區塊，點選 Klipora 旁的「**強制打開**」並輸入密碼／指紋即可啟動。
   - *（若系統顯示「已損毀」或想用指令一次解除隔離，也可於終端機執行：）*
     ```bash
     xattr -cr /Applications/Klipora.app
     ```
4. 跟著內建 4 步驟安裝引導即可完成硬體檢測、ComfyUI 連線與模型下載。

### 方式二：交給你的 AI 工具（Codex / Claude / Antigravity）自動部署
直接將本倉庫網址 `https://github.com/ZhiDuan-art/Klipora-app` 交給你的 AI 助手，請它依照 **[DEPLOY_WITH_AI.md](../DEPLOY_WITH_AI.md)** 幫你完成本機部署。

---

## 贊助支持開發

如果 Klipora 對你的創作流程有幫助，歡迎請作者喝杯咖啡支持持續開發（支援信用卡與 PayPal）：

[![贊助 Klipora](https://img.shields.io/badge/%E8%B4%8A%E5%8A%A9%E6%94%AF%E6%8C%81%20Klipora-%E2%9D%A4%20Portaly-EA4AAA?style=for-the-badge)](https://portaly.cc/chihtuan)

- **持續維護**：跟進最新 ComfyUI 工作流、本機生圖／影片／語音模型相容性與 5 國語言更新。
- **未來期許（不保證）**：若未來贊助累積充足，希望能視情況評估申請 Apple 官方公證（Notarization）以減少 macOS 安全提示，惟此項僅為未來期許，不作保證。

---

## 版權與聯繫

Copyright © 2026 **Chih Tuan Chang**（[meteor199311@gmail.com](mailto:meteor199311@gmail.com)）. All rights reserved.
