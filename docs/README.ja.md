<div align="center">

<img src="banners/klipora-banner-ja.png" alt="Klipora 2027 ヒーローバナー" width="100%" />

# Klipora 2027

**Apple Silicon 向け AI Agent クリエイティブスタジオ × ローカル画像生成 × 音声合成 × マルチトラック動画編集**

*Clip（`Klip`）× 光のオーラと空間感（`-ora`）— macOS で AI エージェント・ローカル Skills・音声・マルチトラック編集をひとまとめに。*

[English](../README.md) · [繁體中文](README.zh-Hant.md) · [简体中文](README.zh-Hans.md) · **日本語** · [한국어](README.ko.md)

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-111113?style=flat-square)](#推奨動作環境)
[![Languages](https://img.shields.io/badge/対応言語-繁中%20%7C%20简中%20%7C%20EN%20%7C%20日本語%20%7C%20한국어-4F8BFF?style=flat-square)](#5ヶ国語ローカライズ)
[![Release](https://img.shields.io/badge/ダウンロード-2027.01.7%20DMG-F46B53?style=flat-square)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)
[![初回導入ガイド](https://img.shields.io/badge/%E5%88%9D%E5%9B%9E%E5%B0%8E%E5%85%A5-5%20%E3%82%B9%E3%83%86%E3%83%83%E3%83%97%E3%82%AC%E3%82%A4%E3%83%89-2A364C?style=flat-square)](GETTING_STARTED.ja.md)
[![Sponsor](https://img.shields.io/badge/Sponsor-%E2%9D%A4%20Support%20Klipora-EA4AAA?style=flat-square)](https://portaly.cc/chihtuan)
[![リリースノート](https://img.shields.io/badge/Release%20Notes-CHANGELOG-2B2B30?style=flat-square)](../CHANGELOG.md)
[![セキュリティ](https://img.shields.io/badge/Security-Local--First-26372F?style=flat-square)](../SECURITY.md)

</div>

---

> **Klipora 2027（`2027.01.7`）** — Apple Silicon macOS 向け無料リリース版です。**[GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)** より `.dmg` をダウンロードしてご利用ください · 📖 **[初回インストール＆5 ステップ導入ガイド](GETTING_STARTED.ja.md)**。
>
> **主なハイライト**：**新機能 Code Reels ワークショップ（`創作 → Code Reels`：60 種スタイル図鑑リアルタイム純コード表紙・接続済み AI Agent 切替（Claude／Codex／Antigravity）・カスタム解像度＆FPS・ベジェ速度曲線・ワンクリックマルチトラック追加）**、**音声合成（BreezyVoice／Qwen3-TTS Base＆VoiceDesign）の自然さ・話者安定性向上**、**Klipora AI 監督（フェーズ1〜3＋`ai-director` Skill & 16 MCPツール）**、**MiniMax H3-Base-Ref2VA（INT8／BF16）**、**ZaoSeq クラウド GPU ＆ポップアップ不要のローカル暗号管理（`0600`）**、および **全 UI 5 ヶ国語リアルタイム切替（1,744 語彙）**。詳細は **[CHANGELOG.md](../CHANGELOG.md)** · **[Klipora 2027 (2027.01.7) DMG をダウンロード](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)**。

> [!TIP]
> ### 📖 初回インストール＆5 ステップ導入ガイド
> 初めての方はまずこちらへ。同梱済みツールと任意導入（**FFmpeg ワンクリック導入**・**マイク権限**・ローカル生成向け **ComfyUI Desktop**・Google AI Pro＋Colab 一括対応の **Google Antigravity** 推奨）をまとめて解説：
>
> **[📖 日本語ガイドを読む](GETTING_STARTED.ja.md)** · **[English](GETTING_STARTED.md)** · **[繁體中文](GETTING_STARTED.zh-Hant.md)** · **[简体中文](GETTING_STARTED.zh-Hans.md)** · **[한국어](GETTING_STARTED.ko.md)**

---

## 新機能：Code Reels ワークショップ（`2027.01.7`）

**創作 → Code Reels** にて純コード動画や「AI イラスト＋コード混合」ショート動画をオフライン制作。同梱 **HyperFrames** レンダラーと `code-reels` Skill により初回導入後すぐ利用できます：

- **60 種スタイル図鑑リアルタイム純コード表紙**：**60 種 Visual StyleBook** から選ぶだけで、`WKWebView` に各スタイル専用の動的カバーを即時表示（英語メインタイトル＋現在の UI 言語に連動した多言語サブタイトル）。
- **接続済み AI Agent 切替＆2 モード**：上部アイデアバーから **Claude Code / Codex / Antigravity** を選択し、「AI イラスト＋コード混合」または「純コードアニメーション」を切り替え可能。
- **カスタム解像度・ベジェ曲線・マルチトラック連携**：自由な幅×高さ、`24 / 30 / 60 FPS`、`9:16` / `16:9` / `1:1` / `4:5` プリセット、ベジェ速度曲線に対応し、ワンクリックで MP4 を**メディアライブラリ**または**マルチトラックタイムライン**へ直接追加します。

---

## Klipora AI 監督（AI Director · `2027.01.6`）

**創作 → AI 監督** にて自然言語で MV や短編の企画・絵コンテ試聴・非破壊差し替え・納品確認までを一貫制作。UI・ローカル MCP（16 個の `klipora_director_*` ツール）・同梱 `ai-director` Skill が同一の `Director/project.json` を共有し、**Codex / Claude / Antigravity 間でシームレスに引き継ぎ可能**です：

- **プロジェクト設定庫**：キャラ・背景・小道具の確定画像を SHA-256 付きで管理（モデル直接入力／開始フレーム作成用を区別）。
- **絵コンテエディタ＆試聴**：漫画／完成映像／上下比較を単一音声で同期試聴、タイトル重ね表示、A/B 候補プレビュー、非破壊保存＆ワンクリック復元。
- **オフライン生成キュー＆レビューセンター**：自動課金なしで撮影・再撮影予定を整理し、Markdown 検収レポートを出力。
- **自律と納品（3つの操作モード）**：**監督モード**・**コラボモード（推奨既定）**・**自律モード**（作品別予算上限＆自動終了ルール）、連続性ルール検査、プラットフォーム別重複投稿防止。

---

## 実機デモ動画（`v1.3.2` 60 スタイル図鑑 × マルチトラック・マスター版）

*公式 `v1.3.2` 64 秒ショーケース映像 — **60 種 Visual StyleBook** の多彩なビジュアル、**MediaTek BreezyVoice**・**Kokoro 82M（英語）**のニューラルナレーション、Suno シネマ音楽、**`-14 LUFS` 放送基準オーディオマスタリング**、58 種 FFmpeg `xfade` トランジションまで全工程を Klipora 内で制作：*

**[⬇ v1.3.2 英語版 1080p マスターをダウンロード (50 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-en-1080p.mp4)** · **[⬇ v1.3.2 繁體中文版 1080p 原本 (66 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-tw-1080p.mp4)**

https://github.com/user-attachments/assets/29eb794a-1d13-460e-93de-09fdf6f1625c

<details>
<summary>▶ 繁體中文ナレーション＆字幕版を見る（BreezyVoice · 64s）</summary>

https://github.com/user-attachments/assets/09774bd1-9ddf-43b6-a7ec-a088f1055eeb

</details>

---

## インターフェース紹介（`2027` 実機スクリーンショット）

<table>
  <tr>
    <th width="50%" align="center">「作成」AI Agent ホーム＆60 スタイル図鑑</th>
    <th width="50%" align="center">内蔵 60 種 Visual StyleBook（6 カテゴリ・オリジナルサムネイル）</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/ja/01-create.png" alt="作成 AI Agent ホーム" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/05-visual-stylebook-60.jpg" alt="60 種 Visual StyleBook" width="100%" /></td>
  </tr>
  <tr>
    <th width="50%" align="center">マルチトラック編集（ワンクリック自動編集＋AI 編集アシスタント）</th>
    <th width="50%" align="center">AI 画像・動画生成ワークスペース（9 比率・1K–8K・FP8）</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/ja/03-edit.png" alt="動画編集ワークスペース" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/ja/02-generate.png" alt="画像生成ワークスペース" width="100%" /></td>
  </tr>
</table>

---

## 主な特徴

- **「作成」AI Agent ホーム＆クロス Mac ローカル Skills ハブ**：`+` マルチファイル添付・**Antigravity / Claude Code / Codex CLI** 切替・`Auto` / 計画確認モードに対応。`~/.codex/skills`・`~/.agents/skills`・`~/.claude/skills`・`~/.gemini/antigravity/skills` を動的スキャンし、`papercraft` などのスキル成果物をタイムラインへ直接非破壊で配置可能。
- **60 種オリジナル Visual StyleBook（`2027`）**：6 カテゴリ × 60 枚のオリジナルサムネイルを内蔵。生成モードでは単一選択でプロンプト注入、作成モードでは最大 3 スタイル（メイン 1＋サブ 2）を Style Pills として AI 会話へ渡せます。
- **ワンクリック視覚自動編集＆フローティング AI 編集アシスタント（`2027`）**：メディアライブラリの「ワンクリック編集」から番号・秒数付き**ビジュアルコンタクトシート**を自動生成し、ランダムファイル名の素材でもマルチモーダル AI が内容を視覚理解して自動配置。右下のフローティング **AI 編集アシスタント**で BGM・ナレーション・テンポを続けて調整できます。
- **ネイティブ・マルチトラック動画編集（全 58 種 FFmpeg `xfade`＋オーディオ分離）**：**6 カテゴリ 58 種トランジション**と**黒フレームゼロのフレームグリッド描画**、**自動／手動オーディオ分離（Detach Audio）**、マーキー＆`⌘/Shift` 複数選択の一括パラメータ調整、トラック間ドラッグ（`V1 ↔ V2` / `A1 ↔ A2`）、独立フェードイン／アウト、オン／オフ可能な**放送基準オーディオマスタリング（`-14 LUFS`＋ボーカル明瞭化＋BGM 自動ダッキング）**、10-bit HEVC / H.264 MP4 書き出しに対応。
- **ローカル音声スタジオ（`BreezyVoice` + `Kokoro 82M` + `Qwen3-TTS VoiceDesign`）**：Apple Silicon MPS GPU 加速の **`MediaTek BreezyVoice`**、デフォルト英語 TTS **`Kokoro 82M`**、参照音声不要の **`Qwen3-TTS 1.7B VoiceDesign`**（MLX 8-bit）、オフライン **`Breeze-ASR-26`** 自動字幕・ボーカル分離を統合。
- **ローカル完結の AI 画像・動画生成**：ComfyUI ネイティブ連携（**`Z-Image Turbo FP8` 16GB 軽量版**・`Z-Image Turbo`・`RedCraft 1.5 AIO`・`MOSS-Image BF16`・`Krea-2 Turbo BF16`・`Wan 2.2 14B MoE 4-step`・`Wan 2.2 5B`・`LTX-Video 13B`）、推奨メモリ表示、**9 種類の定番比率＋`1K / 2K / 4K / 8K` 解像度**、カスタム `.safetensors` / LoRA 管理。
- **Google Colab A100＆公式 API 連携**：起動時自動再接続、**L4 / G4 / A100**、ホバー解説付きモデルピッカー（**`UPD5` / `10Eros-Max 8-step` / `PRISM`**）、**60 秒自動延長**、**15 分ウォーム GPU 保持**、`503` リトライ、任意 OpenAI / Gemini API 対応（キーは macOS キーチェーンのみに保存）。
- **刷新された 4 ステップ初期セットアップ**：ウィンドウを閉じてもバックグラウンドでエンジン構築・モデルダウンロード（16GB FP8 軽量パック含む）が継続。

---

## 5ヶ国語ローカライズ

「環境・接続設定」または「初期セットアップ」から再起動なしで即座に切り替え可能：**繁體中文 / 简体中文 / English / 日本語 / 한국어**。

---

## 推奨動作環境

| 構成 | Mac ハードウェア | ユニファイドメモリ | 空き容量 | 推奨ワークフロー |
| :--- | :--- | :--- | :--- | :--- |
| **標準** | Apple Silicon (M1–M5) | 16 GB | 25 GB 以上 | AI Agent + Z-Image Turbo FP8 (16GB 軽量) + VoiceDesign / BreezyVoice + マルチトラック編集 |
| **プロ / 上位** | Apple Silicon Pro / Max / Ultra | 24–64 GB 以上 | 80 GB 以上 | AI Agent + Z-Image / RedCraft / MOSS / Krea-2 + Wan 2.2 14B MoE + 複数 LoRA |
| **クラウド併用** | 任意の Apple Silicon Mac | 16 GB | 10 GB 以上 | AI Agent + ローカル編集 + Google Colab (L4/G4/A100) / 公式 Web・API |

---

## インストール方法

1. [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7) から **`Klipora-2027.01.7-AppleSilicon.dmg`** をダウンロードし、**Klipora.app** を **Applications** へドラッグします。
2. **初回起動時は macOS の「プライバシーとセキュリティ」から許可してください**（Apple Silicon 無料リリース版・ad-hoc 署名・Apple 未公証のため）：
   - まず **Klipora.app** を一度開き、警告ダイアログが出たら「**完了**」をクリックします（ゴミ箱に入れないでください）。
   - **システム設定 → プライバシーとセキュリティ** を開き、下部の「**セキュリティ**」欄にある Klipora 横の「**このまま開く**」をクリックして認証します。
   - *（「壊れているため開けません」と表示される場合は、ターミナルで `xattr -cr /Applications/Klipora.app` を実行してください。）*
3. Codex・Claude Code・Antigravity などの AI エージェントに `https://github.com/ZhiDuan-art/Klipora-app` を渡し、**[DEPLOY_WITH_AI.md](../DEPLOY_WITH_AI.md)** に従って自動セットアップすることも可能です。

---

## 開発を支援する

[![Support Klipora](https://img.shields.io/badge/Support%20Klipora-%E2%9D%A4%20Portaly-EA4AAA?style=for-the-badge)](https://portaly.cc/chihtuan)

---

## ライセンス・お問い合わせ

Copyright © 2026 **Chih Tuan Chang**（[meteor199311@gmail.com](mailto:meteor199311@gmail.com)）. All rights reserved.
