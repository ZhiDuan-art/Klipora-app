# Klipora 2027 — Changelog / 更新紀錄

## 2027.01 — 2026-12-07 (UTC+8)
### Klipora 2027 Launch Edition: Adobe-Style Splash Screen, 33 Curated International Voices & Full 5-Language UI
- **全新 Adobe 風格 Klipora 2027 藝術啟動畫面**：
  - 採用現代主義水墨光浪藝術主視覺封面搭配極簡底端載入條，移除舊版逐項打勾體檢清單，所有硬體與環境自檢改於背景靜默完成。
- **33 位精選國際化語音角色庫（女聲 10 / 男聲 9 / 兒童 9 / 長輩 5）**：
  - 全面更名為國際化短名（`Luna / Clara / Vivian / Aria / Chloe / Maya / Iris / Elena / Sofia / Nora`、`Kai / Liam / Evan / Noah / Ryan / Ethan / Daniel / Leo / Marcus`、`Mia / Max / Momo / Zoe / Coco / Lily / Milo / Toby / Bibi`、`Grace / Helen / Owen / Arthur / Walter`），移除職業欄位、改以音色與年齡特質分類。
  - 全數 33 個角色皆已透過本機 Qwen3-TTS 重新合成專屬試聽檔（`previews/<id>.wav`），點擊試聽毫秒級即時播放，同時保留底層原始清晰參考音檔確保語音克隆品質不降級。
- **全介面 5 國語言（繁中 / 簡中 / EN / 日本語 / 한국어）完整補齊與排版升級**：
  - 統一升級至 **1,061 組 5 語系詞條**，涵蓋設定視窗、頂部列、編輯頁（時間軸／素材庫／屬性／輸出）、創作頁、生成頁與語音工作台，免重啟即時切換且不遺失焦點與捲動狀態。
  - 新增共用 `KliporaFlowLayout` 自動換列與可自然增高的設定側欄，解決多語系下的按鈕折行與文字截斷問題。
- **GPU 硬體加速預設輸出與時間軸流暢預覽全面優化**：
  - 新建專案與輸出面板預設改為 **`H.264（GPU 硬體加速）`**（並支援 `HEVC（GPU 硬體加速）` 8-bit / 10-bit），啟用 VideoToolbox 硬體解碼與 `nv12`/`p010le` 原生像素格式、`+faststart` 與精準硬體錯誤退回機制。
  - 播放引擎改採 host-clock 錨定時鐘、移除每秒 60 次磁碟可讀性 I/O、僅於結構變動時刷新 SwiftUI 狀態、優化 Alpha 去背疊層計時器，並於預覽列新增 **`⚡ 流暢代理`** 一鍵切換（預覽播輕量代理、匯出自動回原畫質）。
- **Apple Vision + GPU 非破壞性手持畫面穩定（防手震）**：
  - 內建兩階段 Apple Vision 鏡頭軌跡分析與 GPU 硬體寫出穩定快取，支援 **平滑跟拍（Smooth Follow）** 與 **腳架鎖定（Tripod Lock）**、可調穩定強度與最大裁切上限（避免黑邊），自動處理手機直拍旋轉與偶數寬高；預覽與輸出共用同一份穩定結果，隨時可關閉還原原片。
- **核心影音與雲端體驗強化**：
  - Google Colab 智慧搶卡與使用者可控「滿載備援」策略（`412`/`401`/配額即時中止、`503` 有限抖動退避、CU 安全門檻、`nvidia-smi` 實際顯卡回報），並於全介面補齊 `L4 (24GB) → A100 (40/80GB) → G4 (96GB 旗艦 Blackwell)` 顯卡規格說明。
  - 完整整合零閃黑影格網格 58 種 FFmpeg `xfade` 轉場、自動／手動音畫分離、非零起點音訊延遲修復（`asetpts=N/SR/TB`）、60 種原創視覺風格圖鑑、一鍵視覺看圖剪輯與 `-14 LUFS` 廣播級音訊母帶化。
