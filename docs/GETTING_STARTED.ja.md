<div align="center">

# Klipora 2027 初回インストール＆5 ステップ導入ガイド

[English](GETTING_STARTED.md) · [繁體中文](GETTING_STARTED.zh-Hant.md) · [简体中文](GETTING_STARTED.zh-Hans.md) · **日本語** · [한국어](GETTING_STARTED.ko.md)

[← README に戻る](README.ja.md) · [⬇ Klipora 2027.01.7 DMG をダウンロード](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)

</div>

---

> **動作環境**：**macOS 14.0 以降（Apple Silicon M1 / M2 / M3 / M4 専用）**  
> **安心ポイント**：最初からすべてを導入する必要はありません。任意ステップはスキップでき、いつでも **「コンポーネントと接続設定 → 一般 → 不足コンポーネントの補完と診断」** からやり直せます。

---

## 1. 30 秒でわかる 3 つの使い方

| スタイル | おすすめの対象 | 追加で必要なもの |
| :--- | :--- | :--- |
| **1. すぐ使えるマルチトラック編集** | 編集・字幕・手ブレ補正・GPU 書き出しをすぐ始めたい方 | ステップ 1 で **FFmpeg** をワンクリック導入（Homebrew 不要） |
| **2. 完全ローカル無料 AI 制作** | 24GB 以上の Apple Silicon Mac でローカル画像・動画・音声生成したい方 | **ComfyUI Desktop** を導入 ＋ ステップ 3 でローカルモデルを取得 |
| **3. クラウド AI 短編映画ワークフロー** | AI 監督による絵コンテ・リップシンク動画・長尺ショットを作りたい方 | **Google Antigravity** ＋ **Google Colab**（Google AI Pro 1 つで両方完結） |

---

## 2. 同梱済み・自動導入・外部アプリの整理

### 1. `Klipora.app` に同梱済み（導入不要）
- マルチトラック編集・60fps プレビュー・Apple Vision 手ブレ補正
- CoreText ネイティブ字幕＆タイトルレンダラー
- Voicebox ローカル音声サーバーコア
- Node.js + HyperFrames モーションタイトルエンジン

### 2. 初回ガイド内でワンクリック／チェックだけで自動導入
- **FFmpeg 映像変換（編集・書き出しに必須）**：ステップ 1 でワンクリック導入（Homebrew 版やパス指定も可）
- **マイクアクセス権限（任意）**：ステップ 1 で「マイクを許可」（ナレーション録音・音声クローン用）
- **ローカル音声 AI 環境（任意・約 600 MB）**：ステップ 1 でチェック（ボーカル分離・自動字幕用）
- **Google Colab CLI（任意）**：ステップ 1 または 4 でワンクリック導入
- **ローカル AI モデル（任意）**：ステップ 3 で用途・メモリ別にバックグラウンド取得（共通ファイル自動重複排除）

### 3. 公式サイトから別途インストールが必要な外部アプリ（この 2 種類のみ・任意）
1. **ComfyUI Desktop**（https://www.comfy.org/download）
   - Mac ローカルで無料の画像（Z-Image / Krea / SDXL）・動画（Wan 2.2）生成を行う場合に**必要**。編集のみ・クラウド中心の方はスキップ可能。
2. **デスクトップ AI エージェント CLI（いずれか 1 つ）**
   - 「作成」ワークスペースの AI 監督・自動編集・Mografy モーショングラフィックスに利用：
     - ⭐ **第一推奨：Google Antigravity (`agy`)** — https://antigravity.google/download  
       *最もお得：**Google AI Pro** 1 つの契約で Antigravity（内蔵画像生成付き）と Google Colab のクラウド GPU（Compute Units）の両方をまとめて使えます。*
     - **OpenAI Codex CLI (`codex`)** — https://developers.openai.com/codex/cli/
     - **Anthropic Claude Code (`claude`)** — https://code.claude.com/docs/en/setup

---

## 3. インストールと初回起動（macOS Gatekeeper 対処）

1. **[GitHub Releases (`2027.01.7`)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)** から `Klipora-2027.01.7-AppleSilicon.dmg` をダウンロード。
2. DMG を開き **`Klipora.app`** を **`Applications`** へドラッグ。
3. **「開発元を確認できないため開けません」と表示された場合**：
   - **方法 A**：`Klipora.app` を右クリック →「開く」→ ダイアログで再度「開く」。
   - **方法 B**：「システム設定 → プライバシーとセキュリティ」下部から「このまま開く」。
4. 起動すると **5 ステップ初回ガイド** が開きます。

---

## 4. 5 ステップ初回ガイドの手順

1. **ステップ 1｜ワークスペース準備**：表示言語を選択 → **FFmpeg** をワンクリック導入 → 必要に応じ **「マイクを許可」**。ローカル生成を使う場合は **ComfyUI Desktop** 導入後に「再検出」を押し、「ComfyUI とモデルディレクトリを共有」にチェック。
2. **ステップ 2｜制作エージェント**：検出された **Antigravity（推奨）** / **Codex CLI** / **Claude Code** を確認し、初回は「ターミナルでログイン」で認証。不要ならスキップ可。
3. **ステップ 3｜モデル選択**：画像・動画・音声別に推奨メモリを確認してチェックし、バックグラウンドダウンロードを開始。
4. **ステップ 4｜クラウド（Google Colab・任意）**：有料 Colab プランまたは Compute Units が必要。CLI 導入 → ブラウザログインで `4/0A...` コードを貼り付け → 残高確認 → GPU（`L4 / A100 / G4`）を選択。（※「完了後も GPU を温存」ON の間は手動解放まで課金が続きます。）
5. **ステップ 5｜開始**：準備状況を正直に表示（利用可能・未起動・ダウンロード中・スキップ済み）。**「Klipora ワークスペースへ入る」** で開始！

---

## 5. よくある質問（FAQ）

1. **「画像を生成」ボタンが押せない理由は？** ボタン直上に具体的な不足条件（プロンプト未入力、フレーム不足など）が表示されます。
2. **「エンジン未起動」と出たら？** 横の **「起動」** ボタンで管理 ComfyUI を起動するか、ソースを Google Colab／オンライン API に切り替えてください。
3. **「Colab 必須」と表示される動画モードは？** ソースを `オンライン · Google Colab` に切り替えると利用できます。
4. **スキップした項目を後から追加するには？** 右上の **「コンポーネントと接続設定 → 一般 → 不足コンポーネントの補完と診断」** からいつでも移動できます。
5. **アップデートでモデルやプロジェクトは消えますか？** **消えません。** `~/Library/Application Support/Klipora/` に保存されます。新しい DMG で上書きコピーしてください（**AppCleaner 等の削除ツールは使用しないでください**）。
