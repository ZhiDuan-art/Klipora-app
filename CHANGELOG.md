# Changelog & Debug Log / 更新與除錯紀錄

> **Closed-Source Binary Releases (`v1.3.0+`)**：自 `v1.3.0` 起 Klipora 轉為閉源發行，僅透過 [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases) 提供預編譯 `.dmg` 安裝包，不再推送新版原始碼至公開倉庫。

## v1.3.4 — 2026-12-07 (UTC+8)
### Smart Colab GPU Fallback Strategy, Clear L4 / A100 / G4 Tier Specs & Brand Notice Cleanup / Colab 智慧搶卡備援策略、L4 / A100 / G4 顯卡規格說明與授權文件品牌清理
- **Google Colab 智慧搶卡與使用者可控備援策略（`h3run.py`、`worker.py`、`Studio.swift`）**：
  - 細化錯誤分類：`HTTP 412`（執行中機器過多）、`401/403`（授權失效或條款未確認）、`quota`（額度不足）立即中止並給出明確指引；`503 / 502 / 504 / 429` 或滿載才採有限次數＋隨機抖動退避重試。
  - 新增「**滿載備援**」選單（預設不自動換卡）：支援 **僅限指定 GPU**、**滿載時僅降級省額度**（絕不自動升貴卡）、**滿載時自動改搶其他可用 GPU**（附帶 CU 安全門檻保護，剩餘 `< 10 CU` 自動跳過 `A100/G4`）。
  - 熱機沿用（`--reuse`）同步檢查允許的備援機型，開機後即時透過 `nvidia-smi` 回報實際分配的顯卡型號與 VRAM。
- **全介面補齊 `L4 / A100 / G4` 顯卡等級說明（`Studio.swift`、`KliporaStartupViews.swift`、`PortabilitySetupViews.swift`）**：
  - 依顯存階級統一排列為 **`L4 · 24GB 省額度`** → **`A100 · 40/80GB 均衡`** → **`G4 · 96GB 旗艦 Blackwell`**（消除過去誤認 G4 為低階卡的錯覺），並於選單下方即時顯示架構、VRAM、估算 CU/h 與適用場景。
- **授權與清單品牌清理（`THIRD_PARTY_NOTICES.md`、`dependency_manifest.json`）**：
  - 將公開授權說明與依賴清單中殘留的舊產品名 `MotionDesk` 統一更新為 `Klipora` / `Klipora.app`，同時依法保留第三方 MIT 開源元件 `Voicebox` 的原始著作權歸屬宣告與技術相容識別鍵。
- **修復非零起點音訊片段提前於 `00:00` 出聲（`timeline_render.py`）**：
  - 修正 FFmpeg `adelay` 在靜音延遲影格輸出 `AV_NOPTS_VALUE` 導致後續 `atrim=0:total_duration` 誤刪開頭靜音的問題：於全部 6 處 `adelay` 後緊接 `asetpts=N/SR/TB`，確保空白音軌區間 100% 保持靜音、音訊準時於指定 `timelineStart` 出聲。

---

## v1.3.3 — 2026-12-06 (UTC+8)
### Zero-Black-Flash Frame-Grid Transition Rendering & Auto/Manual Detach Video Audio / 轉場零閃黑影格網格修復與音畫分離（自動／手動）
- **徹底修復多軌轉場匯出閃黑與小數秒數交界 1 格黑畫面**：
  - 所有視訊鏈（含轉場鏈與單段無轉場片段）統一量化至共用 `1/fps` 影格網格，並將中段與尾段轉場鏈收斂為同一套建構邏輯，消除尾段截斷與多段累積影格漂移。
  - 補齊 `overlap <= transition` 雙向補幀與 `overlap > transition` 前緣裁切處理，並全面升級為 48kHz 取樣級 `adelay={samples}S:all=1`；統一 Swift UI 預覽與 Python 匯出端的相鄰轉場間距容差（`<= 0.15s`）。
  - 通過 FFmpeg `blackdetect=d=0.02:pix_th=0.10` 極端回歸實測（含 5 段 `1.02s` 小數秒數連環轉場＋硬切＋尾段轉場與重疊大於轉場），**全數 0 黑格、精準至單一影格**。
- **新增「音畫分離（Detach Video Audio）」與 PTS 精準同步**：
  - 工具列新增「自動分音」開關與「分離音訊」按鈕、影片片段右鍵支援單選／多選分離至獨立音軌，並整合至 AI Agent / MCP 自動排軌流程。
  - 具備冪等防重複分離、同時設定 `muted = true` 避免音量關鍵影格造成雙重出聲、略過倒放與變速曲線片段防呆、完整轉移 `voiceCleanup`／`audioEffect`、優先選用未靜音且增益為 1.0 之音軌。
  - 匯出端保留延遲音軌（`.mp4` 音訊 stream `start_time > 0`）的開頭靜音偏移；波形圖改採 `CMSampleBuffer` PTS 對齊容器時間軸；音軌探測快取升級為執行緒安全＋修改時間失效機制，絕不將逾時誤快取為無音軌。

---

## v1.3.2 — 2026-12-05 (UTC+8)
### Full 58 FFmpeg `xfade` Transitions, One-Click Visual Auto-Edit & Floating AI Edit Assistant Drawer / 全 58 種轉場分類分頁、一鍵視覺看圖剪輯與右下角 AI 剪輯助理
- **全 58 種 FFmpeg `xfade` 轉場＋6 大分類分頁**：
  - 完整收錄 FFmpeg 原生 58 種轉場（＋硬切共 59 選項），依 `基本`、`擦拭`、`推滑`、`覆蓋`、`幾何`、`特效` 分頁呈現（同時支援左側轉場庫與右側同軌轉場面板），並補齊上下滑入、上下柔邊、四向覆蓋／揭開、水平／垂直開合門、動態模糊等即時預覽遮罩。
- **剪輯頁「一鍵剪輯」＋視覺聯絡表（Visual Contact Sheet）看圖排軌**：
  - 按下素材庫上方「一鍵剪輯」，自動以原生 `AVAssetImageGenerator`＋`CoreGraphics` 產出帶編號與秒數的視覺聯絡表並交給多模態 AI Agent 看圖，即使面對隨機命名的手機影片／照片也能依視覺敘事邏輯自動排軌、裁切精華段、配轉場與音軌。
  - 右下角「工作紀錄」旁新增浮動 **AI 剪輯助理對話框**，即時顯示工作進度與軌道同步摘要，並支援直接補充配樂、旁白、節奏調整等連續指令（含防重複疊音保護）。

---

## v1.3.1 — 2026-12-05 (UTC+8)
### Core Reliability, Model Integrity & Zero-Warning Hardening / 核心穩定性、單一模型探測與零警告強化
- **Skill 匯入與 GitHub 一鍵安裝防護**：Skills 管理面板新增 GitHub 網址一鍵安裝；本機匯入與下載改採 `FileManager.replaceItemAt` 原子替換並保護外部目錄所有權。
- **可靠子行程執行器**：雙 pipe 並發排空防止大量輸出互等卡死、支援取消傳遞與逾時 `SIGTERM → SIGKILL` 升級。
- **單一模型完整性探測與下載鎖定**：統一 Kokoro / BreezyVoice / Qwen3-TTS（單一 snapshot 全 shard 驗證）/ Breeze-ASR-26 探測真相；HF 下載鎖定 commit SHA 並於驗證完成後原子更新 `refs/main`；封存解壓拒絕所有連結與特殊項目。
- **效能與品質**：新增單次匯出範圍的 `ffprobe` 快取、SHA-256 附件去重、Antigravity CLI 橋接 `stderr` 分離，並達成全專案 **0 編譯警告**。

---

## v1.3.0 — 2026-12-04 (UTC+8)
### 60-Style Visual StyleBook, Broadcast Audio Mastering & Unified Multi-Select Editing / 60 種視覺風格圖鑑、廣播級母帶化開關與多選批次編輯
- **60 種原創視覺風格圖鑑（Visual StyleBook）**：內建 6 大分類 × 60 張原創縮圖卡片，生成模式支援單選提示詞注入，創作模式支援多選最多 3 種風格（1 主＋2 輔）以 Style Pills 帶入對話與多輪上下文。
- **廣播級音訊母帶化開關（`-14 LUFS`＋人聲提亮＋配樂避讓）**：輸出面板可自由勾選是否開啟 256k AAC / 48kHz 母帶化鏈，並精簡移除右側重複的匯出按鈕。
- **獨立影片淡入／淡出與統一多選批次調整**：影片軌新增獨立 `fadeIn`/`fadeOut`（與匯出曲線一致）、統一框選與 `⌘/Shift` 點選支援影片與音訊批次調參、支援 `V1 ↔ V2` 與 `A1 ↔ A2` 跨軌拖曳。
- **Kokoro 82M 預設英文 TTS**：與 MediaTek BreezyVoice（台灣國語預設）並列，切換英文聲紋自動選用 Kokoro 82M。

---

## v1.2.7 — 2026-12-03 21:10 (UTC+8)
### Built-In Local Streamable HTTP MCP Automation Server (`127.0.0.1:17499/mcp`) / 內建原生本機 Streamable HTTP MCP 自動化伺服器
- **原生 Swift 本機 MCP 伺服器（`KliporaMCPServer.swift`、`Studio.swift`、`CreativeAgentViews.swift`、`PortabilitySetupViews.swift`、`build-app.sh`）**：
  - 使用 macOS 原生 `Network.framework`（零外部套件）實作 Streamable HTTP MCP 伺服器（相容 `2025-03-26` 與 `2024-11-05`），強制僅綁定 `127.0.0.1` 本機迴路，支援外部 **Claude Code**、**Codex**、**Antigravity** 即時連接操控 Klipora。
  - 完整安全防護：常數時間 Bearer Token 驗證（`401`）、`Host`／`Origin` DNS Rebinding 防護（`403`）、獨立 `Mcp-Session-Id` 追蹤與 `DELETE /mcp` 銷毀後回 `404`、15 秒連線逾時與停用開關立即中斷既有連線。
  - 開放 9 項即時工具：`klipora_get_status`、`klipora_get_project_snapshot`、`klipora_switch_workspace`、`klipora_import_media`、`klipora_assemble_timeline`（等待組軌完成再回傳）、`klipora_export_timeline`（完整前置驗證並開啟原生匯出視窗）、`klipora_open_project`、`klipora_list_skills`、`klipora_get_output_directory`。
  - 「設定 → AI 代理與自動化」即時顯示伺服器 **`運行中`** 綠燈狀態、監聽埠號、已開放工具數與已處理請求數，並優化 Codex 複製指令順序（先 `export KLIPORA_MCP_TOKEN` 再 `codex mcp add`）。
- **品質驗收**：通過 Codex CLI 兩輪深度審查、零警告編譯簽章，以及本機 9 項端對端實機連線與安全性測試全數通過。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/resources/dependency_manifest.json`, `work/studio/build-app.sh`, `work/studio/src/KliporaMCPServer.swift`, `work/studio/src/Studio.swift`, `work/studio/src/CreativeAgentViews.swift`, `work/studio/src/PortabilitySetupViews.swift`

---

## v1.2.6 — 2026-12-03 20:15 (UTC+8)
### Taiwan Mandarin Pronunciation Layer, BreezyVoice MPS GPU Acceleration & Qwen3-TTS Long-Text Cutoff Fix / 雙引擎台灣國語發音修正、BreezyVoice Apple Silicon MPS GPU 加速與 Qwen3-TTS 長文尾字截斷修復
- **雙引擎本機台灣國語發音修正層（`taiwan_pronunciation_tw.json`、`VoiceboxIntegration.swift`、`breezyvoice_tts.py`、`build-app.sh`、`THIRD_PARTY_NOTICES.md`）**：
  - 隨 `Klipora.app` 內建 258 條高頻台灣國語讀音詞典（424 組繁／簡變體，獨立 CC BY-SA 4.0 授權，完全離線、載入 <1 ms），免手動設定即可修正兩岸常見異讀詞（如 `垃圾`、`研究`、`企業`、`微軟`、`蝸牛` 等）。
  - `VoiceboxIntegration.swift` 採用單趟最長優先比對引擎，支援合併使用者自訂覆寫檔 `~/Library/Application Support/Klipora/tts_pronunciation_tw.json`（支援 `""` 恆等停用規則阻擋短詞誤套用、自動排除 `zh-cn`/`zh-hans`、過濾 BreezyVoice `[:` 標記不外洩至 Qwen、且絕不改寫 `instruct` 語氣指令），並透過 `--pronunciation-dict` 傳遞給 BreezyVoice。
- **BreezyVoice Apple Silicon MPS GPU 加速、音質與長句斷句全面升級（`breezyvoice_tts.py`）**：
  - 將 `llm / flow / hift` 推論由 CPU 移至 Apple Silicon **MPS GPU**（回退 CPU 執行緒限制於 4 執行緒），消除 8 核心滿載造成的電腦發燙與風扇狂轉。
  - 鎖定 `G2PW_DIR` 至 `~/Library/Application Support/Klipora/breezyvoice-models/G2PWModel`，消除相對路徑靜默失敗。
  - 新增純文字正規化與強制 `[:注音]` 標記插入（完整保留使用者自寫的 `char[:...]` 注音、絕不改寫 `prompt_text`），並實作 `_split_breezy_clauses(max_visible_chars=48)` 標點優先＋原子斷句切分，搭配分段靜音修剪、5 ms 淡入淡出與 90 ms 句間停頓。
- **修復 Qwen3-TTS 長文本最後一字發音被截斷（`backend-patches/mlx_backend.py`）**：
  - 對超過 80 字的長段落依句號／逗號邊界自動分段，動態提供 `max_tokens=min(2048, max(1024, len(chunk)*14))` 餘裕，段間套用 5 ms 淡入淡出與 110 ms 停頓，並在結尾補上 **120 ms 尾端靜音緩衝**，徹底解決接近預設上限時最後一個字被截斷的問題。
- **品質驗收**：通過 Codex CLI 兩輪深度審查（`VERIFIED CLEAN`，含 2,000 組隨機斷句壓測）、Apple Silicon MPS GPU 實機推論驗證（`nan=False`）與 Python 語法檢查。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/resources/dependency_manifest.json`, `work/studio/build-app.sh`, `work/studio/resources/THIRD_PARTY_NOTICES.md`, `work/studio/resources/taiwan_pronunciation_tw.json`, `work/studio/src/VoiceboxIntegration.swift`, `work/studio/resources/breezyvoice_tts.py`, `work/studio/resources/backend-patches/mlx_backend.py`

---

## v1.2.5 — 2026-12-03 14:45 (UTC+8)
### Local Video Custom LoRA Support (`Wan 2.2 5B` / `Wan 2.2 14B MoE` / `LTX-Video 13B`) / 本機影片模型新增自訂 LoRA 掛載支援
- **本機影片模型開放手動匯入與套用自訂 LoRA（`model_profiles.json`、`comfy_workflows.py`、`worker.py`、`ManualLoRA.swift`、`ModelProfileViews.swift`、`Studio.swift`）**：
  - 支援 **Wan 2.2 TI2V-5B（`wan22`）**、**Wan 2.2 14B MoE（`wan22_14b`）** 與 **LTX-Video 13B（`ltxv13b`）** 掛載 `.safetensors` 自訂 LoRA 與強度調整（`0.0–2.0`）。
  - `comfy_workflows.py` 新增動態節點 ID 分配避免覆蓋影片工作流的 `SaveVideo` 節點（`"11"`），並於 `wan22_14b` 完整保留內建 High / Low Noise `LightX2V 4-step` 加速 LoRA，將自訂 LoRA 串接於雙支路後方；放寬 `user_loras.json` 載入同時支援 `image` 與 `video` 基底模型。
  - `worker.py` 的 `check_preset` 於啟用 LoRA 時補齊 `LoraLoaderModelOnly` 前置節點檢查；「匯入 LoRA…」選單分組顯示本機圖片與本機影片模型，並於模型切換時自動清除不相容 LoRA。
  - 通過 Codex CLI 兩輪深度審查（`VERIFIED CLEAN`）與全 24 組影片 LoRA 工作流／畫布匯出往返測試。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/resources/dependency_manifest.json`, `work/studio/resources/model_profiles.json`, `work/studio/resources/comfy_workflows.py`, `work/studio/resources/worker.py`, `work/studio/src/ManualLoRA.swift`, `work/studio/src/ModelProfileViews.swift`, `work/studio/src/Studio.swift`

---

## v1.2.4 — 2026-12-03 10:15 (UTC+8)
### Voicebox Startup Crash Hotfix (`dispatch_once` Deadlock) & 120fps Native GPU Marquee Selection / 修復語音模組啟動閃退（`dispatch_once` 遞迴鎖死）與 120fps 原生 GPU 時間軸框選優化
- **修復開啟剪輯頁／語音工作台時重複閃退（`VoiceboxIntegration.swift`）**：
  - 根因：`VoiceboxServiceController.init()` 在主執行緒初始化 `shared` 單例時，同步執行 `migrateKnownSampleTranscriptFixes`（呼叫 `sqlite3` 並 `Process.waitUntilExit()`），導致 `CFRunLoop` 重入 SwiftUI 視圖並再次存取 `VoiceboxServiceController.shared`，觸發 `libdispatch` 遞迴鎖死（`EXC_BREAKPOINT` / `SIGTRAP`）。
  - 修正：將 `seedDefaultVoiceLibraryIfNeeded` 與 `migrateKnownSampleTranscriptFixes` 改為 `nonisolated`，移至背景 `Task.detached(priority: .userInitiated)` 非同步執行，僅於真正啟動 `voicebox-server` 前 `await` 完成，並加入 `UserDefaults` 完成標記避免每次啟動重複呼叫 `sqlite3`。
- **時間軸滑鼠框選升級為 120fps 原生 GPU 繪製（`MultitrackViews.swift`）**：
  - 將時間軸虛線選取框改由 `TimelineMarqueeNSView` 內的原生 `CAShapeLayer`（搭配 `CATransaction.setDisableActions(true)`）直接繪製，拖曳過程零 SwiftUI 全頁重繪；並僅在選中片段集合實際變化時才更新 `effectiveSelectionSet`，徹底消除拖曳框選時的卡頓感。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/resources/dependency_manifest.json`, `work/studio/src/VoiceboxIntegration.swift`, `work/studio/src/MultitrackViews.swift`

---

## v1.2.3 — 2026-12-02 22:30 (UTC+8)
### Zero-Black-Flash Timeline Playback, Native AppKit Marquee Multi-Select, Reliable Keyboard Delete & Unified `Jobs/YYYY-MM-DD` Output Folder / 時間軸片段無黑幕無縫預覽、原生 AppKit 滑鼠框選多素材、鍵盤 Delete 穩定刪除與統一 `Jobs/YYYY-MM-DD` 素材輸出目錄
- **消除時間軸片段與片段間的黑幕閃爍（`Studio.swift`、`MultitrackModels.swift`、`MultitrackViews.swift`）**：
  - 將 `TimelinePlayerLayerView` 重構為持有雙常駐 `AVPlayerLayer` 的 `DualVideoPlayerLayerHostView`，搭配 `isReadyForDisplay` KVO 在下一段首幀解碼完成前保留前段最後一幀，避免切點清空畫面出現黑幕。
  - `MultitrackViews.swift` 的 `ForEach(playback.activeVideoLayers, id: \.trackID)` 改以軌道 ID 作為穩定鍵值，避免跨切點時 SwiftUI 銷毀並重建原生影片視圖。
  - `MultitrackModels.swift` 新增每條視訊軌專屬的 `standbyVideoSlots` 與 2 秒前瞻預載（`preloadUpcomingVideoSegment`），並於 `promoteStandbySlotIfPrimed` 驗證就緒狀態、非 seek 中與 `sourceStart` 對齊（容差 `< 0.02s`），同時加上 `itemGeneration` 防過期回呼與完整生命週期清理。
- **修復時間軸滑鼠框選多個素材（`MultitrackViews.swift`）**：
  - 以窄範圍 AppKit 覆寫層（`TimelineMarqueeNSView` / `TimelineMarqueeMouseView`）接管時間軸空白處的 `mouseDown / mouseDragged / mouseUp`，精準避開時間尺、片段拖曳／裁切手柄（含形狀片段最小寬度）與轉場膠囊，不干擾原生滾輪縮放與片段拖放，並支援 `Esc` 鍵與視窗失焦即時取消框選。
- **修復鍵盤 `Delete` / `Backspace` 無法直接刪除選取素材（`MultitrackViews.swift`、`Studio.swift`）**：
  - 新增 `focusTimelineCanvas()`，在點擊影片／音訊／文字／形狀片段、拖動時間尺或開始框選時自動釋放殘留的文字輸入框焦點（`firstResponder`），讓 `Delete` / `Forward Delete` 立即生效。
  - 統一 `effectiveSelectionSet` 刪除與熱鍵判斷邏輯，解決單選與框選狀態不同步時按 `Delete` 無反應的問題。
- **統一 Colab 與創作 Agent 素材輸出至 `~/Library/Application Support/Klipora/Jobs/YYYY-MM-DD`（`h3run.py`、`worker.py`、`creative_agent.py`、`CreativeAgentViews.swift`、`Studio.swift`）**：
  - `h3run.py` 新增 `--out-dir` 參數與 `H3_OUT_DIR` / `KLIPORA_OUTPUTS_DIR` 環境變數回退，在共用每日目錄中以 `colab-<sha1[:8]>` 子資料夾隔離不同 manifest 避免檔名衝突，並維持 `@id` 斷點續跑相容。
  - `worker.py` 明確傳遞 `--out-dir`，`CreativeAgentViews.swift` 與 `creative_agent.py` 統一以當日 `Jobs/YYYY-MM-DD` 作為輸出目錄並通知 Agent 禁止寫入 `~/Documents/Codex`，`Studio.swift` 同步加入 `sanitizedOutputFolder` 防護舊專案殘留路徑。
- **品質驗收**：完成與 Codex CLI 三輪雙向程式碼審查與邊界條件修補，最終獲得 `VERIFIED CLEAN`，並通過 Swift 建置簽章與 Python 語法檢查。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/resources/dependency_manifest.json`, `work/studio/src/Studio.swift`, `work/studio/src/MultitrackModels.swift`, `work/studio/src/MultitrackViews.swift`, `work/studio/src/CreativeAgentViews.swift`, `work/studio/resources/h3/scripts/h3run.py`, `work/studio/resources/worker.py`, `work/studio/resources/creative_agent.py`

---

## v1.2.2 — 2026-12-01 23:30 (UTC+8)
### First-Run Onboarding & Settings Deep Audit Fixes (Colab OAuth & Auto-uv, Clean-Mac Python, ComfyUI Shared Model Path, Download & Keychain Safety) / 首次安裝引導與設定頁深度健檢修復（Colab 授權碼與自動補裝 `uv`、無 Xcode 環境相容、ComfyUI 共用模型目錄對接、下載與金鑰保護）
- **Qwen3-TTS 台灣中文發音正規化與「筱西」聲線逐字稿修正（`VoiceboxIntegration.swift` & `default-voicebox-data.zip`）**：
  - 送往 Qwen3-TTS（`qwen` / `qwen_custom_voice` / `VoiceDesign`）的中文推論文字新增 `normalizeTaiwanTextForQwenTTS`，先套用內建台灣異讀詞典（`紅檜`、`檜木`、`垃圾`、`蝸牛`、`液體`、`法國`、`俄羅斯`、`微軟`、`品質`、`企業`、`研究` 等）與可自訂的外部詞典 `~/Library/Application Support/Klipora/tts_pronunciation_tw.json`，再以 macOS 原生 `StringTransform("Traditional-Simplified")` 繁轉簡並保留自然全形標點；UI、字幕與最近生成歷史紀錄維持 100% 原始繁體中文，且不影響 BreezyVoice 與英文語系。
  - 修正打包語音庫與既有使用者 `voicebox.db` 中「筱西」的 `reference_text` 錯字與標點，改善零樣本聲紋對齊穩定度。
- **首次安裝引導與設定頁 Google Colab 連線修復（`KliporaStartupViews.swift`、`PortabilitySetupViews.swift`、`colab_login.py`）**：
  - 首次安裝引導第 3 步補齊 **Google OAuth 授權碼貼上欄位與「送出授權碼」按鈕**、「取消登入流程」與「重開授權頁」按鈕，並補上 CLI 安裝進度與錯誤回饋顯示；設定頁帳號與雲端卡片同步新增「**一鍵安裝 Colab CLI**」按鈕。
  - 一鍵安裝 `google-colab-cli` 新增 **自動補裝 `uv`**、自動關閉 `colab-cli` 背景更新檢查（`enable_update_check: false`），並改用已安裝的託管／Homebrew Python 執行 `colab_login.py`、語音模型下載與 `audio_ai.py`，避免全新 Mac 未裝 Xcode Command Line Tools 時 `/usr/bin/python3` 報錯。
  - 修正 Colab OAuth 取消按鈕未中止進行中工作與過期回呼覆蓋狀態的問題。
- **ComfyUI 共用模型目錄與下載穩定性修復（`Studio.swift`、`KliporaStartupViews.swift`、`PortabilitySetupViews.swift`）**：
  - 將首次引導下載模型所使用的中央目錄（`CentralComfyModelStorage.defaultRoot`）正式寫入 ComfyUI 啟動 YAML，確保先下載模型、後安裝 ComfyUI 也能直接讀取。
  - 修正 Step 1 音訊環境建置與 Step 2 `Breeze-ASR-26` 同時執行互清 `venv` 的競態，並為模型下載加入 Run ID 保護防止取消後重試互蓋狀態。
  - 修復 Qwen3-TTS 1.7B Base 下載失敗仍誤判「已安裝」及首次引導列表尚未載入時略過下載的問題（改為嚴格驗證 Base 身分、`config.json`、`speech_tokenizer` 與 >500MB 權重）；補齊設定頁 BreezyVoice 安裝失敗錯誤顯示、修正 API 金鑰編輯後切換隱藏時意外清空草稿的 Bug，並移除舊版自動彈出的首次設定頁避免與四步驟引導重複彈窗、修正 ASR 取消可立即中止子行程及設定頁側欄版本號改為動態讀取。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/resources/dependency_manifest.json`, `work/studio/src/KliporaStartupViews.swift`, `work/studio/src/PortabilitySetupViews.swift`, `work/studio/src/Studio.swift`, `work/studio/resources/h3/scripts/colab_login.py`

---

## v1.2.1 — 2026-11-30 18:30 (UTC+8)
### Live Animated AI Timeline Assembly, 60-Step History & Shortcuts, Pitch-Preserving Audio Speed, VideoToolbox / AV1 Export Fix, BreezyVoice Official G2PW & In-App Model Downloader Audit / 即時視覺化 AI 自動組軌、60 步步驟記錄器與完整快捷鍵、音訊變速不變調、硬體加速／AV1 匯出修復、BreezyVoice 官方注音前處理與 App 內模型下載全健檢
- **硬體編碼器與 AV1 匯出修復（`timeline_render.py` & `MultitrackViews.swift`）**：
  - 補齊 `H.264 硬體`（`h264_videotoolbox`）、`HEVC 硬體`（`hevc_videotoolbox` 8-bit / 10-bit）與 `AV1 (SVT-AV1)`（`libsvtav1` 8-bit / 10-bit）編碼器對應，並修正切換 `10-bit` 時覆蓋 `AV1` 選擇的問題，全部 8 組編碼／位元深度組合皆已實測正常輸出。
- **即時視覺化 AI 自動組軌與原位替換配音（`CreativeAgentViews.swift` & `creative_agent.py`）**：
  - 即時監聽 `timeline_actions.json`（含 `replaceAudioClips` 原位替換配音），AI 剪輯時自動切至剪輯頁、素材同步入庫並逐段動畫組裝時間軸軌道，且整段自動組軌合併為單一 Undo 步驟（具專案版本與序列防呆保護）。
- **步驟記錄器（60 步 Undo/Redo）與完整剪輯快捷鍵（`MultitrackHistory.swift` & `Studio.swift`）**：
  - 時間軸工具列新增 `↩` / `↪` / `步驟` 歷史記錄彈窗；支援 `⌘Z` / `⇧⌘Z` / `⌘Y` / `⌘C` / `⌘X` / `⌘V` / `⌘D` / `⌘A` / `⌘B` / `⌘+` / `⌘-` / `⌘0` / `⌘1`–`⌘3` / `Esc`（含文字輸入框焦點保護）。
  - 刪除預設改為「保留空位、不自動移動後方素材」（`自動接合` 預設關閉）。
- **音訊片段調速（`0.25x–4.0x` 變速不變調）（`MultitrackModels.swift` & `MultitrackViews.swift` & `timeline_render.py`）**：
  - `AudioClip` 新增 `speed` 屬性，右側 Inspector 提供調速滑桿與 `0.75x / 1x / 1.15x / 1.25x / 1.5x / 2x` 快速預設；預覽採用原生 `.timeDomain` 保持原音高，匯出自動串接 `atempo` 濾鏡。
- **創作畫面即時工具進度與中文 IME 輸入修復（`CreativeAgentViews.swift`）**：
  - 創作對話即時顯示工具執行步驟與耗時心跳（自動辨識 BreezyVoice / Colab / Papercraft / FFmpeg）。
  - 改用原生 `NSTextView`（`IMEAwarePlaceholderTextEditor`）精準偵測中文組字狀態，輸入注音／漢字當下立刻隱藏提示文字不再重疊，並支援原生草稿 Undo 與組字中 `⌘+Return` 提交。
- **BreezyVoice 台灣國語官方注音前處理與 Apple Silicon 環境修復（`breezyvoice_tts.py`）**：
  - 改用 `uv` 建立 CPython 3.11 隔離環境並自動重建舊版 Python 3.9 壞環境；接上聯發科官方 `text_normalize_new` + `G2PWConverter`（台灣破音字注音標註）+ 純 Python 數字正規化（免 `pynini`），補齊 `lightning` / `gdown` / `wget` 並鎖定 `diffusers<0.33` 與 `matplotlib<3.10`（避免 macOS 27 字型掃描報錯）。
- **App 內全模型下載健檢與斷點續傳（`KliporaStartupViews.swift` & `PortabilitySetupViews.swift` & `VoiceboxIntegration.swift`）**：
  - 修復 `Krea-2 Turbo BF16` 3 個 404 HuggingFace 連結；大檔下載改用 `/usr/bin/curl -fSL -C -` 搭配 `.part` 暫存檔，支援斷點續傳、即時 `GB / %` 進度、一鍵取消與自動帶入 `HF_TOKEN`，並補齊設定頁與語音工作室錯誤內嵌回顯。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/resources/dependency_manifest.json`, `work/studio/resources/timeline_render.py`, `work/studio/resources/creative_agent.py`, `work/studio/resources/breezyvoice_tts.py`, `work/studio/resources/qwen_voicedesign_tts.py`, `work/studio/src/Studio.swift`, `work/studio/src/MultitrackModels.swift`, `work/studio/src/MultitrackHistory.swift`, `work/studio/src/MultitrackViews.swift`, `work/studio/src/CreativeAgentViews.swift`, `work/studio/src/KliporaStartupViews.swift`, `work/studio/src/PortabilitySetupViews.swift`, `work/studio/src/VoiceboxIntegration.swift`

---

## v1.2.0 — 2026-11-30 12:00 (UTC+8)
### AI Agent Create Home, Cross-Mac Dynamic Local Skills Hub (Papercraft & Agent Skills), Direct Multitrack Timeline Editing & Fairytale Papercraft Promo / 全新「創作」AI Agent 首頁、跨機動態本機 Skills 中心（原生支援 Codex `papercraft` 與多平台 Agent Skills）、AI Agent 直接操作多軌時間軸與 1.2 童話紙雕宣傳片
- **全新「創作」AI Agent 首頁（`CreativeAgentViews.swift` & `creative_agent.py`）**：
  - 頂部分頁升級為置中三段式 **`[ 創作 | 生成 | 剪輯 ]`**（採獨立三欄平衡置中布局，任何視窗寬度皆與創作輸入框嚴格對齊），開啟 Klipora 預設進入「創作」工作台。
  - 提供逐字淡入標語「一句話開始你的創作」、`+` 多檔拖放／附件、本機 AI Agent 切換（**Antigravity** / **Claude Code** / **Codex CLI**）與首次接入引導（`AgentOnboardingSheet`）、`Auto` / `先確認計畫` 雙模式，以及基於行程群組（`killpg`）的即時取消機制。
- **跨機動態本機 Skills 中心（`LocalSkillRegistry.swift`）**：
  - 全程以動態 `~` 路徑探索本機已安裝的 Agent Skills（`~/.codex/skills`、`~/.agents/skills`、`~/.claude/skills`、`~/.gemini/antigravity/skills`、`~/Library/Application Support/Klipora/skills`），**零寫死個人使用者路徑**，確保不同台 Mac 皆能正確偵測與去重。
  - 自動解析 `SKILL.md` YAML frontmatter（名稱、描述、版本、相容性），支援於介面中啟用／停用、重新掃描，以及從資料夾或 ZIP 匯入自訂 Skill；原生橋接 `papercraft` 3D 紙雕場景與語音驅動分鏡流程。
- **AI Agent 直接操作多軌時間軸與自動回流剪輯（`project_snapshot.json` + `timeline_actions.json`）**：
  - Agent 可即時讀取目前專案的軌道快照，並透過 `timeline_actions.json` 直接將生成的影片、紙雕場景、旁白音軌、配樂與字幕批次寫入 Klipora 多軌時間軸（預設採安全非破壞性 `append` 策略，完整保留使用者既有剪輯）。
- **整合 `v1.1.8` 更新**：包含 `Z-Image Turbo FP8（16GB 輕量版）`、本機模型硬體建議標註、Colab 影片模型毛玻璃懸停選單與設定頁晶片資訊修復。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/build-app.sh`, `work/studio/src/Studio.swift`, `work/studio/src/CreativeAgentViews.swift`, `work/studio/src/LocalSkillRegistry.swift`, `work/studio/src/MultitrackModels.swift`, `work/studio/resources/creative_agent.py`

---

## v1.1.8 — 2026-11-30 00:30 (UTC+8)
### Z-Image Turbo FP8 (16GB Lite Edition), Hardware Requirement Badges, Translucent Colab Model Hover Picker & Device Info Display Fix / 新增 Z-Image Turbo FP8（16GB 輕量版）、本機模型硬體建議標註、Colab 影片模型毛玻璃懸停說明浮窗與設備資訊截斷修復
- **新增 `Z-Image Turbo FP8（16GB 輕量版）`（`zimage_fp8`）**：
  - 專為 Apple Silicon M1 16GB 打造的 FP8 輕量工作流（`z_image_turbo_fp8_e4m3fn.safetensors` ~6.15 GB + `qwen_3_4b_fp8_mixed.safetensors` ~4.20 GB + `ae.safetensors` ~0.33 GB），全程使用 ComfyUI 原生節點（免裝額外 GGUF 外掛），支援 9 步出圖、圖生圖與 Z-Image LoRA（含手動匯入 LoRA 與模型管理器隱藏／覆寫）。
  - 同步於啟動設定精靈加入 16GB 輕量 3 檔包下載引導（已驗證 Hugging Face 連結）。
- **本機模型選單標註硬體建議門檻**：
  - 於本機圖片與影片模型選單清楚標示各模型的建議記憶體與晶片門檻（如 `16GB / M1+`、`24GB+ / M1 Pro+`、`32GB+ / M1 Max+`、`36–48GB+ / M Max+`），避免 16GB 機型誤選超規格模型。
- **Colab 影片模型毛玻璃懸停說明選單（`ColabVideoModelPicker`）**：
  - 將 Colab 影片模型（`UPD5` / `10Eros-Max 8-step` / `PRISM`）改為自訂半透明毛玻璃浮窗選單，滑鼠移至選項即可即時浮出說明視窗比較差異。
- **修復設定頁左側欄設備資訊截斷 Bug & 清理退役模型殘留**：
  - 透過 `sysctlbyname("machdep.cpu.brand_string")` 顯示真實晶片名稱（如 `Apple M...`）與精簡版號（`macOS X.Y.Z · arm64`），並修正左側欄 3 行完整顯示，不再被 `...` 截斷。
  - 移除 `LocalModelManager`、`ModelProfileViews` 與 `build-app.sh` 中已退役模型（`SDXL 1.0` / `Iniverse FLUX`）殘留打包檔（保留舊專案退役提示相容）。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/build-app.sh`, `work/studio/resources/model_profiles.json`, `work/studio/resources/zimage_fp8.json`, `work/studio/src/GenerationDockViews.swift`, `work/studio/src/Studio.swift`, `work/studio/src/PortabilitySetupViews.swift`, `work/studio/src/KliporaStartupViews.swift`, `work/studio/src/LocalModelManager.swift`, `work/studio/src/ModelProfileViews.swift`, `work/studio/src/ManualLoRA.swift`

---

## v1.1.7 — 2026-11-27 08:26 (UTC+8)
### Qwen3-TTS 1.7B VoiceDesign (Text-to-Voice Studio), Rebuilt 4-Step Onboarding Wizard, Timeline Audio/Export Stability Fixes & Full-Codebase Audit Hardening / 新增 Qwen3-TTS 1.7B VoiceDesign 文字自創聲線、重製四步驟新手引導、時間軸音訊防頓與預覽匯出對齊，及全專案深度健檢修補
- **新增 `Qwen3-TTS-12Hz-1.7B-VoiceDesign`（MLX 8-bit 文字自創聲線）**：
  - 免參考音檔，直接用自然語言描述性別、年齡、個性與口音即可捏出全新聲線，內建 4 組快速角色範本，並支援一鍵「**存成專屬角色**」加入 68 聲線角色庫（含 2～30 秒驗證與失敗自動回滾），之後可直接交給 **MediaTek BreezyVoice** 或 **Qwen3-TTS 1.7B Base** 永久沿用。
  - 選用 VoiceDesign 後語音工作室自動切換專屬紫色人物描述介面；設定頁語音卡片與模型管理器亦同步加入 BreezyVoice 與 VoiceDesign 狀態列及一鍵安裝／取消控制。
  - 修復 macOS 系統 Python 3.9 語法相容（`from __future__ import annotations`）、venv symlink 切換判斷（改比對 `sys.prefix`）與子程序取消／退出清理。
- **MediaTek BreezyVoice 與音訊 AI 引擎修補**：
  - 移出 `huggingface_hub` 1.x 已淘汰的 `local_dir_use_symlinks=False` 參數；適配 `mtkresearch/BreezyVoice` 上游 `CustomCosyVoice` 與回傳格式；修正 BreezyVoice 參考逐字稿套用、防撞名檔名與結果卡片更新；`audio_ai.py` 支援設定頁自訂 FFmpeg、Breeze-ASR 自動辨識參考音與先裁切 15 秒再辨識。
- **重製四步驟首次安裝引導與跨機路徑清理**：
  - 清除所有殘留開發者本機絕對路徑；四步驟引導改由單例背景 ViewModel 驅動（關閉視窗不中斷安裝，預設勾選 BreezyVoice 與 Breeze-ASR-26）；修復 `audio_ai.py` 缺少 `--module` 參數、Pipe 滿溢 Deadlock 與 Breeze-ASR 偵測路徑。
- **時間軸音訊防頓、預覽／匯出一致與剪輯器修補**：
  - 修復時間軸播放音檔「一頓一頓」問題：`automaticallyWaitsToMinimizeStalling = false`、`audioSlots` 改以片段實例獨立配置避免重疊音軌互搶播放器、加入 `itemGeneration` 防止舊 Seek Callback 污染新片段，並為轉場／特效預覽加上失敗重試阻斷。
  - 對齊預覽與匯出的 `posX`/`posY` 全畫布座標基準、移除轉場快取預覽的重複變形、修復片尾定格誤判超長與音量關鍵幀蓋掉軌道音量的問題；修正圖片／定格左側拉邊、鎖定軌道防刪、形狀防誤切、批次波紋刪除涵蓋文字／形狀軌，以及切換素材預覽時自動暫停時間軸音訊。
- **本機生圖 9 比例驗證、Colab 關機保護與介面細節**：
  - 補齊 `comfy_workflows.py` 對全部 9 種長寬比（含 `4:5`、`3:4`、`4:3`、`2:3`、`3:2`、`5:4`）的原生尺寸推算與孤兒 LoRA 隔離容錯；將 `ltxv13b` 補回 `modelOrder` 並修正其 16:9 尺寸；強化 `h3run.py` 原子寫入 keep 檔、獨立 `finally` GPU 關機保護、位元組下載驗證與 `remote_job.py` 續生 `join_error` 偵測；修正素材庫 `···` 選單按鈕排版與語音選單初始閃爍問題。
- **Affected Files**：`work/studio/build-app.sh`, `work/studio/resources/qwen_voicedesign_tts.py`, `work/studio/resources/breezyvoice_tts.py`, `work/studio/resources/audio_ai.py`, `work/studio/resources/comfy_workflows.py`, `work/studio/resources/model_profiles.json`, `work/studio/resources/worker.py`, `work/studio/resources/timeline_render.py`, `work/studio/resources/h3/scripts/h3run.py`, `work/studio/resources/h3/remote/remote_job.py`, `work/studio/src/*.swift`

---

## v1.1.6 — 2026-11-26 00:55 (UTC+8)
### Upgraded Colab Cloud Studio (A100, 10Eros-Max 8-step, 60s Seamless Auto-Extend, Keep-Warm GPU & 503 Retry), 9 Aspect Ratios + 1K–8K Image Output, Top-Level Denoise Guide & Window Overflow Fix / Colab 雲端全面升級（A100、10Eros-Max 8-step、60 秒自動無縫續接、保留熱機與 503 自動重試）、9 組比例＋1K–8K 解析度、外顯 Denoise 說明與視窗跑版修復
- **Google Colab 雲端生成全面升級**：
  - **啟動自動連線**：程式開啟時若已設定過 Colab OAuth，自動於背景檢查連線與點數餘額，無須手動點進設定頁重連。
  - **新增 `A100` GPU 與 `10Eros-Max 8-step`（`hybrid-int8_HQ`）影片模型**：與 `L4 / G4` 及 `UPD5 / PRISM` 並列，支援 8 步 Baked Turbo 參數並略過多餘權重下載以節省開機時間與點數。
  - **突破 15 秒上限（最長 60 秒自動分段無縫續接）**：Colab 文字／參考影片模式支援 2–60 秒；超過 15 秒自動於同一台 Colab 拆成均衡段落以 `extend` 無縫接續並回傳完整拼接成片。
  - **跑完保留機器（沿用熱機）開關＋一鍵「釋放熱機」**：開啟後任務結束保留 GPU 15 分鐘（背景 watchdog 到期自動關機防空燒），下一次任務自動沿用同台熱機免重載 20 GB 模型。
  - **`503 Service Unavailable` 自動重試防呆**：於 `h3run.py` 加入退避重試（15s → 25s → 35s，最多 4 次）與清楚的中文錯誤提示（含 `HTTP 412` 過多執行個體即時提醒）。
- **本機生圖體驗與輸出規格升級**：
  - **9 組常見比例＋`1K / 2K / 4K / 8K` 圖片解析度**：新增 `3:4`、`4:3`、`2:3`、`3:2`、`4:5`、`5:4`；圖片模式支援 `1K / 2K / 4K / 8K`（4K/8K 自動先依精準比例於安全原生上限生成再高畫質放大，防爆記憶體、不裁切）。
  - **外顯「參考圖重繪強度 (Denoise)」滑桿與動態中文效果說明**：放入參考圖時直接於右側面板外層顯示，即時說明不同數值對原圖姿勢、服裝與臉部的影響。
  - **精簡本機生圖模型陣容**：移出 `SDXL 1.0 Base` 與 `Iniverse FLUX (FP8)`，聚焦 `Z-Image Turbo`、`RedCraft 1.5 AIO`、`MOSS-Image (BF16)`、`Krea-2 Turbo (BF16)`。
- **品牌檔名統一與視窗防跑版修復**：
  - 輸出檔名由舊版 `MotionDesk-Image-01-...` 全面統一為 **`Klipora-Image-HHMMSS-...`** / **`Klipora-Video-HHMMSS-...`**（含配音、字幕、人聲分離與工作流匯出，並向下相容舊檔生成紀錄）。
  - 修復 macOS SwiftUI `NSViewRepresentable`（`PosterBackedVideoContainerView`、`PassThroughAVPlayerView`）載入高解析度影片時撐破視窗上下邊界的跑版問題。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/src/Studio.swift`, `work/studio/src/ModelProfileViews.swift`, `work/studio/src/GenerationDockViews.swift`, `work/studio/src/ProStudioPanels.swift`, `work/studio/resources/worker.py`, `work/studio/resources/comfy_workflows.py`, `work/studio/resources/model_profiles.json`, `work/studio/resources/h3/scripts/h3run.py`, `work/studio/resources/h3/remote/remote_job.py`

---

## v1.1.5 — 2026-11-25 13:53 (UTC+8)
### BreezyVoice Default + Curated 3-Engine Voice Menu, Timeline Marquee Multi-Select, Full-Capsule Hit Testing, Auto-Match Source Aspect & Apple Silicon MPS FP8 Fix for Wan 2.2 14B MoE / BreezyVoice 設為預設、軌道滑鼠拖曳框選、整顆膠囊點擊、自適應原圖比例與 Wan 2.2 14B MoE Apple Silicon MPS 完整支援
- **語音模型精簡 + `MediaTek BreezyVoice` 設為預設**：
  - 修復 `cloningEngineNames` 相容性判斷並將 68 聲線主選單精簡為 3 個核心引擎：**`MediaTek BreezyVoice（台灣國語 · 68 聲線）`**（設為預設）、**`Qwen3-TTS 1.7B Base（多語／中文）`**、**`Chatterbox Turbo（英文快速）`**，點擊未下載模型皆支援一鍵下載，並強化 4 檔核心權重完整度驗證。
- **多軌時間軸支援滑鼠拖曳框選多個素材（Marquee Multi-Selection）**：
  - 於空白軌道區拖曳超過 `4px` 即可拉出青色選取框，跨軌同時框選影片／音訊／文字／形狀片段（支援 `Shift` 疊加框選），並新增單一 Undo 批次刪除（Ripple 模式採各軌時間區間聯集計算，不重複扣除重疊區段）。
- **全站按鈕改為整顆膠囊可點擊**：
  - 於 `StudioTheme.swift`（`KliporaPillButtonStyle`、`KliporaSegmentedControl`、`KliporaPillMenuPicker`）及剪輯／生成工作台全部 `.buttonStyle(.plain)` 膠囊按鈕加上 `.contentShape(.interaction, Capsule())`，並將原本寫在 `Button` 外層的尺寸與背景收進 `label:` 內，消除僅文字區可點的死角。
- **本機影片生成重大升級與 Apple Silicon MPS 完整相容**：
  - 新增「**自適應原圖比例**」輸出尺寸模式：自動讀取首幀／參考圖解析度，等比對齊至 16 倍數安全像素尺寸（不拉扯、不硬裁切）。
  - 本機影片模型選單改為**僅顯示本機已下載模型**（移出 `LTX-Video 13B Distilled`）；`Wan 2.2 TI2V-5B` 預設步數提升至 `25 steps`（上限 `35`）；`Wan 2.2 14B MoE + 4-step` 輸出後自動套用 **16fps → 24fps 光流補幀**消除 24fps 時間軸卡頓感。
  - 於 `engine.py` 加入 **Apple Silicon MPS 低記憶體逐層 FP8 → FP16 反量化 Hook**（攔截 `TensorCoreFP8Layout`、`comfy.quant_ops` 與 `stochastic_rounding`，搭配 `--fp16-unet --lowvram`），在不改動使用者 ComfyUI venv 的前提下徹底解決 `Float8_e4m3fn` MPS 報錯與 48 GB 統一記憶體爆量問題，實測雙 14B 專家 + 4-step LoRA 端對端 100% 通過。
- **Affected Files**：`work/studio/Info.plist`, `work/studio/src/StudioTheme.swift`, `work/studio/src/Studio.swift`, `work/studio/src/MultitrackModels.swift`, `work/studio/src/MultitrackViews.swift`, `work/studio/src/ProStudioPanels.swift`, `work/studio/src/VoiceboxIntegration.swift`, `work/studio/src/PortabilitySetupViews.swift`, `work/studio/resources/engine.py`, `work/studio/resources/worker.py`, `work/studio/resources/model_profiles.json`, `work/studio/resources/wan22_14b.json`

---

## v1.1.2 — 2026-11-25 02:14 (UTC+8)
### MediaTek BreezyVoice (Taiwanese Mandarin · 68 Shared Voices), Edit Mode Capsule UI & Focus Fix / 聯發創新基地 BreezyVoice（台灣國語 · 68 聲線共用）、剪輯模式全站膠囊 R 角統一與專案命名焦點修復
- **接入 MediaTek `BreezyVoice`（台灣國語 Zero-Shot TTS · 共用 68 聲線）**：
  - 新增獨立本機執行腳本 `breezyvoice_tts.py`（隔離於 `breezyvoice-venv`，按需一鍵安裝，不膨脹 DMG 體積），支援 `MediaTek-Research/BreezyVoice`（Apache-2.0）自然台灣國語合成與注音多音字標註（如 `[:ㄏㄠ3]`）。
  - 直接共用 Klipora 現有 **68 種聲音角色**的參考 `.wav` 與逐字稿，無須重新錄音或重建角色；合成前自動卸載 MLX 語音模型以保護 Apple Silicon 統一記憶體。
  - 於「本機神經語音工作室」引擎選單與設定頁「管理語音模型」彈窗加入一鍵下載、即時進度條與移除釋放空間功能（並預留 `BreezyVoice-26` 台語權重接入介面）。
- **剪輯模式全站 R 角統一（Capsule & `StudioTheme.Radius`）**：
  - 全面升級 `MultitrackViews.swift`、`ProStudioPanels.swift`、`VoiceboxIntegration.swift`：將預覽上方 `時間軸 / 素材原檔` 切換鈕、右側 Inspector 頁籤與輸出面板（`720p / 1080p / 4K / 直式 9:16 / 方形 1:1`、`影格率`、`編碼器`、`位元深度`、`預覽成片 / 匯出 MP4`）、空狀態按鈕、左側搜尋欄、AI 工具卡片與所有功能按鈕統一為圓潤 `Capsule()` 與 `12pt` 連續圓角卡片。
- **修復剪輯頁輸入焦點卡在「專案名稱」的問題**：
  - 將頂部專案名稱改為**點擊才進入編輯模式**（預設顯示靜態文字＋鉛筆圖示），並於按下 Enter / Esc、失焦或切換「生成／剪輯」工作區時自動釋放 First Responder，確保剪輯頁空白鍵播放與快速鍵不再被專案名稱欄攔截。
- **Affected Files**：`work/studio/resources/breezyvoice_tts.py`, `work/studio/build-app.sh`, `work/studio/src/VoiceboxIntegration.swift`, `work/studio/src/PortabilitySetupViews.swift`, `work/studio/src/MultitrackViews.swift`, `work/studio/src/ProStudioPanels.swift`, `work/studio/src/Studio.swift`, `work/studio/Info.plist`

---

## v1.1.1 — 2026-11-24 19:36 (UTC+8)
### Edits-Style 6-Tab Settings, Unified Capsule UI, Antigravity No-API Image Gen & Taiwan Breeze-ASR-26 Subtitles / 極簡雙欄設定頁、全站膠囊 R 角統一、Antigravity 免 API 生圖與台灣 Breeze-ASR-26 自動字幕
- **全新 6 分頁雙欄極簡設定頁（比照 Edits 設計語言）**：
  - 取消頂部佔位狀態卡與長捲動，改為左側 6 分頁導覽列（`一般` / `本機引擎` / `雲端與 API` / `AI 代理與自動化` / `模型與快取` / `元件與關於`，帶精巧狀態圓點）＋ 右側低噪 `14pt` 分組卡片與低調深灰 `儲存` 膠囊按鈕。
  - **「AI 代理與自動化」分頁**：內建漸進顯示的 `Enable Automation Server`（MCP）預留設定卡片（開啟後展開 `Port` / `Endpoint` / `Access token` 與 `Claude Code` / `Codex` / `Antigravity` 一鍵複製設定）。
- **全站 R 角統一（`Capsule()` 圓潤膠囊按鈕、下拉選單與分段開關）**：
  - 於 `StudioTheme.swift` 建立統一設計規範 `StudioTheme.Radius`（卡片 `14pt`、輸入框／內嵌槽 `10pt`）與自訂 **`KliporaPillButtonStyle`、`KliporaSegmentedControl`、`KliporaPillMenuPicker`**，將主工作台與設定頁全面統一為圓潤膠囊風格。
- **本機模型管理升級（圖片＋語音對稱體驗）**：
  - 設定頁 **ComfyUI 卡片**與「模型與快取」分頁新增 **`管理圖片模型`** 直達入口。
  - 設定頁 **本機語音引擎** 支援直接點擊 **`未下載`** 的 Qwen3-TTS 模型從 HuggingFace 背景下載（含即時進度條），並新增對稱的 **`本機語音模型管理`（`LocalVoiceModelManagerSheet`）** 視窗（支援一鍵下載與移除釋放空間）。
- **免 API 直連生圖（Antigravity `agy`）＋ 來源選單淨化 ＋ 風格預設修正**：
  - 偵測到本機 `Gemini.app` 內建 `agy` CLI 時，自動解鎖 **`桌面 Agent · Antigravity（免 API）`** 圖片來源（免 API Key、支援多圖參考、生成完自動入庫）。
  - 未設定 OpenAI / Gemini API Key 時，這兩項自動從 `來源` 選單退場；來源未就緒時自動隱藏下方無效提示詞與參數區。
  - 左側素材庫新增 **`貼上圖片`** 膠囊按鈕（一鍵從剪貼簿匯入 ChatGPT / Gemini 複製的圖片）與外部桌面 AI 快捷選單。
  - 「風格」選單預設改為 **`不套用風格`**，不再自動附加紀實風格英文詞干擾提示詞。
- **接入台灣語音自動字幕引擎 `MediaTek-Research/Breeze-ASR-26`（INT8 / Apache-2.0）**：
  - 於 `audio_ai.py` 與剪輯工作區 **AI 工具** 接入聯發創新基地開源的 **`Breeze-ASR-26`**（專為台灣台語與國／台／英夾雜日常對話優化，直接輸出繁體漢字字幕並匯入多軌 T 軌與 `.srt`），支援一鍵安裝、移除與與 Faster-Whisper Base 並存切換。
- **Affected Files**：`work/studio/src/StudioTheme.swift`, `work/studio/src/Studio.swift`, `work/studio/src/PortabilitySetupViews.swift`, `work/studio/src/OnlineImageService.swift`, `work/studio/src/GenerationDockViews.swift`, `work/studio/src/LocalModelManager.swift`, `work/studio/src/CustomWorkflow.swift`, `work/studio/src/MografySkillIntegration.swift`, `work/studio/src/ModelProfileViews.swift`, `work/studio/src/ProStudioPanels.swift`, `work/studio/resources/worker.py`, `work/studio/resources/audio_ai.py`, `work/studio/Info.plist`

---

## v1.1.0 — 2026-11-23 22:32 (UTC+8)
### UI Layout Polish, Online Controls Cleanup & Desktop App Quick-Launch / 介面排版優化、線上設定欄淨化與桌面程式快捷啟動
- **「元件與連線設定」上方 1~4 狀態卡改為單排 4 欄顯示**：
  - 修正 `PortabilitySetupViews.swift` 中「1. 執行環境 / 2. 雲端登入與 API / 3. 模型快取 / 4. 服務連線」原本第 4 張卡片會折行落到第二排的問題，改為固定 4 欄等寬橫排，畫面更緊湊對齊。
- **切換至線上來源時自動隱藏「本機 ComfyUI 參數」面板**：
  - 修正 `Studio.swift` 判斷條件（由 `app.source != "colab"` 修正為 `app.source == "zimage"`），切換為 **線上 OpenAI / Gemini / Colab** 時右側不再誤顯示本機 ComfyUI 步數／CFG／Sampler 設定欄。
- **線上圖片設定面板（`OnlineImageService.swift`）文案與排版優化 ＋ 桌面版快捷啟動**：
  - 更新過時提示文案，同步反映 `v1.0.9` 已支援的多參考圖（最多 8 張）功能。
  - 修正「品質 / 解析度」標籤斷行擠壓問題（改為單行不換行標籤＋清爽分段控制）。
  - 自動偵測本機是否已安裝 **`ChatGPT.app`** 或 **`Gemini.app`**，於官方入口卡片直接顯示「**開啟 ChatGPT 桌面版** / **開啟 Gemini 桌面版**」一鍵啟動按鈕（不讀取或竊取任何第三方登入狀態）。
- **Affected Files**：`work/studio/src/PortabilitySetupViews.swift`, `work/studio/src/Studio.swift`, `work/studio/src/OnlineImageService.swift`, `work/studio/Info.plist`

---

## v1.0.9 — 2026-11-23 21:15 (UTC+8)
### Unified Multi-Reference Board UI & Online Multi-Image API Support / 統一中央下方參考素材板與線上多圖原生支援
- **解鎖線上圖片（OpenAI & Gemini）原生多參考圖輸入（最多 8 張）**：
  - `online_image.py` 升級 OpenAI 圖片 API 於附帶參考圖時自動走官方 `/v1/images/edits`（`multipart/form-data` 多張 `image[]`），Gemini Interactions API 自動送出多模態 `input` 圖文陣列，並自動附上 `@圖片1（角色）／@圖片2（場景）` 對照說明。
  - 維持原本所有安全與計費防線（固定官方 HTTPS 主機、阻擋重導向、金鑰遮蔽、離線停用）。
- **全新統一中央下方「參考素材板（`GenerationImageReferenceDock`）」＋ 右側欄瘦身優化**：
  - 將原本擠在右側窄欄的圖片參考素材統一移至中央預覽區下方橫向 Dock（與影片序列 Dock 視覺一致），徹底清爽右側參數欄。
  - 支援從左側素材庫或 Finder 一次拖放多張圖片（如多位角色三視圖、場景、物品），每張卡片可自由切換用途標籤（**`角色` / `場景` / `物品` / `風格`**），點一下卡片上的 **`@圖片N`** 膠囊即可直接插入提示詞框！
- **Affected Files**：`work/studio/resources/online_image.py`, `work/studio/resources/worker.py`, `work/studio/src/GenerationDockViews.swift`, `work/studio/src/Studio.swift`, `work/studio/Info.plist`

---

## v1.0.8 — 2026-11-23 20:46 (UTC+8)
### Multi-File Reference Upload for Motion Graphics / 動態圖形支援多檔案參考素材與文件上傳
- **動態圖形（Mografy Skill）分頁新增「參考素材與資料檔案」多檔案上傳與拖放區**：
  - 支援點擊「上傳多檔…」或直接從 Finder 拖放**多個檔案**（圖片／PNG／SVG Logo、Word `.docx`、Excel `.xlsx`、`.csv`、`.pdf`、`.md`、`.txt`、`.json`），附類型標籤、檔案計數與單筆／清空移除按鈕。
  - **自動分類佈署與零相依 Office 內容預先擷取**（`worker.py`）：
    - 圖片與 SVG Logo 自動複製到 `projects/<slug>/assets/`，讓 Mografy 場景以原圖像素級精準繪製不變形；
    - Word / Excel / CSV / PDF 等資料檔自動複製到 `projects/<slug>/brief-files/`，並以 Python 標準庫自動擷取 `.docx` 段落與 `.xlsx` 工作表數據至 `_extracted_summary.txt` 供 Agent 直接讀取，確保數據圖表與文案 100% 精準。
- **Affected Files**：`work/studio/src/MografySkillIntegration.swift`, `work/studio/src/Studio.swift`, `work/studio/resources/worker.py`, `work/studio/Info.plist`

---

## v1.0.7 — 2026-11-23 20:25 (UTC+8)
### Accurate ETA & Antigravity Live Streaming / 預估剩餘時間精準化與 Antigravity 即時串流日誌
- **修正底部狀態列「預估剩餘時間（ETA）」失真問題**：
  - **Root Cause (原因)**：AI Agent 撰寫動畫腳本期間進度條停在固定的起始里程碑（如 `12%`），原本的 ETA 公式拿 `已耗時 ÷ 12%` 硬推算，導致畫面顯示「預估剩餘 ~46 分 / ~1 小時 18 分」等失真數字。
  - **Fix (修復內容)**：`formattedJobETA` 改為僅在具備**真實線性步數／影格數**（如 ComfyUI 的 `step/max` 或 Mografy 渲染的 `Capturing frames X/Y`，且至少完成 2 步）時才顯示預估剩餘時間；Agent 撰寫與思考階段只顯示即時經過時間（`已耗時 MM:SS`），不再出現誤導數字。
- **Antigravity (`agy`) 即時串流輸出**：
  - `worker.py` 呼叫 `agy -p` 時加上 `--output-format stream-json` 並解析 NDJSON 事件，讓「工作紀錄」與目前執行階段在 Antigravity 製作動畫期間能即時更新。
- **Affected Files**：`work/studio/src/Studio.swift`, `work/studio/resources/worker.py`, `work/studio/Info.plist`

---

## v1.0.6 — 2026-11-23 19:26 (UTC+8)
### Independent ComfyUI Mode Switcher & Mografy Motion Graphics Skill Integration / ComfyUI 雙模式獨立切換與 Mografy 動態圖形整合
- **本機 ComfyUI 雙模式改為同層獨立切換（不再互相巢狀隱藏）**：
  - 將原本藏在「本機 ComfyUI 連線」折疊選單底下的「由 Klipora 啟動本機 ComfyUI」抽離為同層級二選一切換：**`Klipora 託管引擎`**（預設推薦，顯示狀態燈／自動埠號／一鍵啟停，並自動套用 `--fp32-vae`）與 **`外部 ComfyUI Desktop`**（獨立位址欄／開啟 Comfy Desktop／外部連線檢查）。
- **新增 Mografy 動態圖形（Motion Graphics Skill）條件式擴充整合**：
  - 新增 [MografySkillIntegration.swift](work/studio/src/MografySkillIntegration.swift)，並在「元件與連線設定」加入 **AI Agent 技能擴充（Mografy Skill）** 引導卡片：可一鍵複製安裝指令給 **Claude Code / Codex CLI / Antigravity**、自動偵測本機 Agent CLI 與 `SKILL.md` 安裝狀態，並支援自訂 Mografy 工作區目錄。
  - **條件解鎖「動態圖形」分頁**：未安裝時輸出列維持極簡 `[圖片 | 影片]`；偵測到已安裝 Mografy Skill 且至少一款 Agent CLI 可用時，生成頁輸出列自動出現第三個分頁 **`動態圖形`**。
  - **Klipora 頁內直接下指令 → 自動入庫**：在「動態圖形」分頁可選擇 Agent 引擎、比例（16:9 / 9:16 / 1:1）與片長（3–30 秒），透過 `worker.py`（`mografy_motion`）於 Mografy 工作區背景呼叫 Agent 撰寫與渲染 MP4，完成後自動匯入素材庫並同步顯示即時進度與經過時間。
- **Affected Files**：`work/studio/src/MografySkillIntegration.swift`, `work/studio/src/PortabilitySetupViews.swift`, `work/studio/src/Studio.swift`, `work/studio/resources/worker.py`, `work/studio/build-app.sh`, `work/studio/Info.plist`

---

## v1.0.5 — 2026-11-23 18:55 (UTC+8)
### New Local Video Models & Optional Downloader / 新增本機高階影片預設與可選下載清單
- **新增 2 款 ComfyUI 原生免外掛本機影片一鍵預設工作流**：
  1. **`Wan 2.2 14B MoE + 4-step 加速 (FP8)`（`wan22_14b`）**：
     - 採用 ComfyUI 原生 High-Noise / Low-Noise 雙專家 FP8 模型 + `LightX2V 4-step LoRA` + `Wan 2.1 VAE`（免裝第三方 GGUF 外掛），僅需 **4–8 步（CFG 1.0、16fps）** 即可完成，手部物理與人物互動品質遠勝 5B（需 5 個檔案、合計約 31.3 GB，建議 36GB+ RAM）。
  2. **`LTX-Video 13B Distilled (FP8)`（`ltxv13b`）**：
     - 採用 Lightricks 官方 8 步蒸餾 FP8 Checkpoint（內建 VAE，共用既有 T5-XXL），支援文生影（`EmptyLTXVLatentVideo`）與圖生影（`LTXVImgToVideo`）自動切換，Apple Silicon 速度最快（5 秒約 1–3 分鐘、約 15.7 GB，建議 32GB+ RAM）。
- **可選模型下載清單升級（`KliporaStartupViews.swift`）**：
  - 升級 `StarterModelOption` 支援多檔案套件下載（`StarterModelFile`），可一鍵下載 **LTX-Video 13B Distilled (15.70 GB)** 與 **Wan 2.2 14B MoE + 4-step 加速 (31.30 GB，5 檔自動分目錄存放)**，並附中文說明、速度／畫質建議與建議記憶體門檻；所有 6 條 HuggingFace 官方連結均實測 `HTTP 200`。
- **完整驗證**：全部 9 款內建工作流（含 `wan22_14b_i2v`、`ltxv13b_t2v`、`ltxv13b_i2v`）通過 `comfy_workflows.py --self-test`（`0 roundtrip diffs`）與 Build 38 隔離測試。
- **Affected Files**：`work/studio/resources/wan22_14b.json`, `work/studio/resources/ltxv13b.json`, `work/studio/resources/model_profiles.json`, `work/studio/resources/comfy_workflows.py`, `work/studio/resources/worker.py`, `work/studio/src/KliporaStartupViews.swift`, `work/studio/src/ModelProfileViews.swift`, `work/studio/src/Studio.swift`, `work/studio/src/GenerationDockViews.swift`, `work/studio/build-app.sh`, `work/studio/Info.plist`

---

## v1.0.4 — 2026-11-23 12:30 (UTC+8)
### Video Quality Fix, Live Progress Bar & Long-Video Timeout Fix / 本機影片畫質修復、即時進度條與長片逾時修復
- **修復本機 Wan 2.2 影片在 Apple Silicon (MPS) 上出現螢光綠網格／馬賽克顆粒（`--fp32-vae`）**：
  - **Root Cause (原因)**：ComfyUI 在 macOS MPS 上預設以 `torch.bfloat16` 載入並解碼 `wan2.2_vae.safetensors`，導致 3D VAE 解碼階段產生嚴重的綠色網格與點陣雜訊。
  - **Fix (修復內容)**：由 Klipora 啟動本機 ComfyUI 時自動帶入 `--fp32-vae`，以全精度 `torch.float32` 進行 VAE 解碼；經同提示詞與同種子碼實機對照驗證，綠色網格徹底消除、毛髮與森林細節恢復銳利自然。
  - 同步修正模型參數摘要列將 `Wan 2.2 TI2V-5B (FP16)` 誤標為 `FP8` 的顯示問題（改為優先判定模型名稱精度）。
- **新增即時進度條、完成度 %、執行階段、步數、經過時間與預估剩餘時間（ETA）**：
  - `worker.py` 新增零相依標準庫 RFC 6455 WebSocket 監聽器（`_ComfyProgressMonitor`），連線至本機 ComfyUI `/ws?clientId=...` 即時回報目前節點階段（載入模型／編碼條件／採樣生成中／VAE 解碼中／儲存影片中）與採樣步數（`step/max`）。
  - 底部狀態列在生成或匯出時即時顯示進度條、粗體完成度 `%`、步數 `(step/max)`、動態計時器（`已耗時 MM:SS`）與 `預估剩餘 ~X 分`。
- **修復本機長秒數影片在 30 分鐘強制中斷問題**：
  - **Root Cause (原因)**：`worker.py` 原先對所有本機 ComfyUI 工作寫死 `1800` 秒（30 分鐘）逾時並自動送出 `/interrupt`，導致 6–15 秒 Wan 2.2 影片在 MPS 上尚未跑完即被強制中斷。
  - **Fix (修復內容)**：本機影片逾時上限放寬至 **2 小時（7200 秒）**，且只要 WebSocket 監聽到 ComfyUI 仍在持續推進步數，將自動延長上限至最高 4 小時，不再誤殺長片生成工作。
- **Affected Files**：`work/studio/resources/worker.py`, `work/studio/src/Studio.swift`, `work/studio/src/ModelProfileViews.swift`, `work/studio/Info.plist`

---

## v1.0.3 — 2026-11-23 11:10 (UTC+8)
### Bug Fixed & Video Duration Upgrade / 本機影片生成修復與片長擴充
- **修復 Wan 2.2 本機影片生成出現「ComfyUI 畫布工作流反解驗證失敗（SaveVideo 遺失 format / codec）」**：
  - **Root Cause (原因)**：新版 ComfyUI 將 `SaveVideo` 節點的 `format` 與 `codec` 升級為 V3 動態下拉類型 `COMFY_DYNAMICCOMBO_V3`，`comfy_workflows.py` 的 `PRIMITIVE_WIDGET_TYPES` 原未包含該類型，導致比對本機 ComfyUI `/object_info` 時漏填 widget 並觸發反解驗證失敗。
  - **Fix (修復內容)**：將 `COMFY_DYNAMICCOMBO_V3` 加入 `PRIMITIVE_WIDGET_TYPES`，完整相容新版 ComfyUI V3 節點（全部 7 款內建工作流皆已通過即時 `/object_info` 反解驗證 `0 diffs`）。
- **本機 Wan 2.2 影片片長上限由 5 秒擴充至 15 秒（2–15 秒）**：
  - 同步放寬 `Studio.swift`、`ModelProfileViews.swift`、`GenerationDockViews.swift` 與 `model_profiles.json` 的本機影片片長範圍至 `2–15` 秒（24×秒+1 幀，實測通過 2s=49 幀、5s=121 幀、15s=361 幀工作流驗證與實機生成驗收）。
- **Affected Files**：`work/studio/resources/comfy_workflows.py`, `work/studio/resources/model_profiles.json`, `work/studio/src/Studio.swift`, `work/studio/src/ModelProfileViews.swift`, `work/studio/src/GenerationDockViews.swift`, `work/studio/Info.plist`

---

## v1.0.2 — 2026-11-23 08:16 (UTC+8)
### New UX Improvements / 素材庫操作體驗升級
- **素材庫支援直接拖曳匯入（Finder Drag-and-Drop Import）**：
  - 在「生成」與「剪輯」兩個工作區的素材庫中，現在可以直接從 Finder 拖曳單個／多個影片、圖片、音檔或資料夾直接放進素材庫匯入，並顯示藍色虛線與「放開滑鼠以匯入素材」提示框。
  - 自動遞迴掃描資料夾內支援格式、去重並背景載入音訊／影片時長。
- **素材庫支援滑鼠框選多選（Marquee Box Selection）與 ⌘+點擊**：
  - 在素材庫空白處／邊緣按住滑鼠左鍵拖拉，即可拉出藍色半透明框選矩形，即時多選所碰觸的素材項目（按住 `Shift` 或 `⌘` 框選可累加選取），不必先按「多選」按鈕。
  - 支援 `⌘ + 點擊` 單項切換多選，點擊空白處立即取消多選；剪輯頁多選列亦新增「**加入軌道**」按鈕，可一次將框選的多個素材依序加入作用中軌道。
- **Affected Files**：`work/studio/src/Studio.swift`, `work/studio/src/MultitrackViews.swift`, `work/studio/Info.plist`

---

## v1.0.1 — 2026-11-23 00:58 (UTC+8)
### Bug Fixed / 問題修復
- **新建音訊軌／影片軌／文字軌無法拖放素材（A2 / V2 / T2 等多軌拖曳失效）**：
  - **Root Cause (原因)**：
    1. 在 macOS SwiftUI 中，`audioTrackLane` 與 `videoTrackLane` 同時串接了兩層 `.dropDestination(for: URL.self)` 與 `.dropDestination(for: String.self)`，外層 `String` 接收器會遮蔽內層 `URL` 接收器，導致從素材庫或 Finder 拖曳檔案到新軌道時被拒絕。
    2. 空白新軌道（`segments.isEmpty`）的 `.frame(width:height:)` 原本套在 `.dropDestination` 外部，使空白軌道的可拖放熱區縮成單行文字高度。
  - **Fix (修復內容)**：
    1. 新增統一的 `MultitrackDropItem: Transferable`（同時以 `ProxyRepresentation` 支援 `URL` 與 `String` 跨軌／轉場 payload），徹底消除雙層 `.dropDestination` 遮蔽問題。
    2. 為所有三種多軌軌道（`audioTrackLane`、`videoTrackLane`、`textTrackLane`）在 `.contentShape(Rectangle())` 與 `.dropDestination(...)` **之前**補上完整的 `.frame(width: contentWidth, height: ..., alignment: .leading)`，並同步加上拖放高亮與自動切換目前作用中軌道（`selectActiveTrack`）。
  - **Version Sync**：`Info.plist` 與啟動畫面／關於視窗版本同步升級為 `1.0.1`（動態讀取 `CFBundleShortVersionString`）。
  - **Affected Files**：`work/studio/src/MultitrackViews.swift`, `work/studio/src/KliporaStartupViews.swift`, `work/studio/Info.plist`

---

## v1.0.0 — 2026-11-22 23:02 (UTC+8)
- 首次公開釋出 Klipora 1.0（macOS Apple Silicon）。
- 內建乾淨的 68 組預設聲音角色庫（`default-voicebox-data.zip`，首次啟動自動部署至 `~/Library/Application Support/Klipora/voicebox-data/`，不覆蓋既有資料）。
- 預設資料路徑統一為 `~/Library/Application Support/Klipora/`，支援 5 國語言即時切換與 4 步驟新手引導。
