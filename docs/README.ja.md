<div align="center">

<img src="banners/klipora-banner-ja.png" alt="Klipora v1.2.0 ヒーローバナー" width="100%" />

# Klipora

**Apple Silicon 向け AI Agent クリエイティブスタジオ × ローカル画像生成 × 音声合成 × マルチトラック動画編集**

*Clip（`Klip`）× 光のオーラと空間感（`-ora`）— macOS で AI エージェント・ローカル Skills・音声・マルチトラック編集をひとまとめに。*

[English](../README.md) · [繁體中文](README.zh-Hant.md) · [简体中文](README.zh-Hans.md) · **日本語** · [한국어](README.ko.md)

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-111113?style=flat-square)](#推奨動作環境)
[![Languages](https://img.shields.io/badge/対応言語-繁中%20%7C%20简中%20%7C%20EN%20%7C%20日本語%20%7C%20한국어-4F8BFF?style=flat-square)](#5ヶ国語ローカライズ)
[![Release](https://img.shields.io/badge/ダウンロード-v1.2.7%20DMG-F46B53?style=flat-square)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.7)
[![Sponsor](https://img.shields.io/badge/Sponsor-%E2%9D%A4%20Support%20Klipora-EA4AAA?style=flat-square)](https://portaly.cc/chihtuan)
[![更新・デバッグ履歴](https://img.shields.io/badge/Changelog-Debug%20Log-2B2B30?style=flat-square)](../CHANGELOG.md)

</div>

---

> **最新リリース — `v1.2.7`（2026-12-03）**：**ネイティブ ローカル Streamable HTTP MCP サーバー内蔵（`127.0.0.1:17499/mcp`）** — macOS ネイティブ `Network.framework` による依存ゼロの MCP サーバー（`127.0.0.1` ループバック限定・Bearer トークン認証・DNS リバインディング対策・リアルタイム稼働表示）を実装し、外部の **Claude Code**・**Codex**・**Antigravity** から Klipora を直接操作できる 9 種のツールを公開しました。詳細は **[CHANGELOG.md](../CHANGELOG.md)** · **[v1.2.7 DMG をダウンロード](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.7)**。

## 実機デモ動画（`v1.2.0` 童話ペーパークラフト版）

*最新 `v1.2.0` 公式プロモ — `papercraft` スキルによる 3D ペーパークラフト立体ジオラマ、Colab `10Eros-Max 8-step` 映像、実機 AI Agent＆マルチトラック編集 UI、ローカル音声ナレーション＆オルゴール BGM まで全工程を Klipora で制作：*
**[▶ v1.2.0 英語版 1080p 原本をダウンロード](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.2.0/Klipora-Promo-v1.2.0-en-1080p.mp4)** · **[▶ v1.2.0 繁體中文版 1080p](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.2.0/Klipora-Promo-v1.2.0-zh-Hant-1080p.mp4)**

https://github.com/user-attachments/assets/e8b7f079-5c4e-4485-b661-e9e10f96c248

<details>
<summary>▶ 繁體中文ナレーション＆字幕版を見る（48s）</summary>

https://github.com/user-attachments/assets/cc1d94fc-a790-42d0-917a-f2ca4bbc4517

</details>

---

## インターフェース紹介（`v1.2.0` 実機スクリーンショット）

<table>
  <tr>
    <th width="50%" align="center">「作成」AI Agent ホーム＆ローカル Skills ハブ</th>
    <th width="50%" align="center">AI 画像・動画生成ワークスペース（9 比率・1K–8K・FP8）</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/01-startup-selfcheck.png" alt="作成 AI Agent ホーム" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/02-generate-workspace.png" alt="画像生成ワークスペース" width="100%" /></td>
  </tr>
  <tr>
    <th width="50%" align="center">マルチトラック編集（AI 自動組込・童話ペーパークラフト）</th>
    <th width="50%" align="center">環境設定・4 ステップ導入・5 言語切替</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/03-edit-workspace.png" alt="動画編集ワークスペース" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/04-settings-connections.png" alt="環境・接続設定" width="100%" /></td>
  </tr>
</table>

---

## 主な特徴

- **「作成」AI Agent ホーム＆クロス Mac ローカル Skills ハブ**：`+` マルチファイル添付・**Antigravity / Claude Code / Codex CLI** 切替・`Auto` / 計画確認モードに対応。`~/.codex/skills`・`~/.agents/skills`・`~/.claude/skills`・`~/.gemini/antigravity/skills` を動的スキャンし、`papercraft` などのスキル成果物をタイムラインへ直接非破壊で配置可能。
- **ローカル音声スタジオ（`VoiceDesign` + `BreezyVoice` + `Qwen3-TTS`）**：**`Qwen3-TTS 1.7B VoiceDesign`**（MLX 8-bit）で参照音声なしにテキストから声質をデザインし、ワンクリックで 68 ボイス庫へ保存。**`MediaTek BreezyVoice`**、**`Qwen3-TTS 1.7B Base`**、**`Chatterbox Turbo`**、オフライン **`Breeze-ASR-26`** 自動字幕・ボーカル分離を統合。
- **ローカル完結の AI 画像・動画生成**：ComfyUI ネイティブ連携（**`Z-Image Turbo FP8` 16GB 軽量版**・`Z-Image Turbo`・`RedCraft 1.5 AIO`・`MOSS-Image BF16`・`Krea-2 Turbo BF16`・`Wan 2.2 14B MoE 4-step`・`LTX-Video 13B`）、推奨メモリ表示、**9 種類の定番比率＋`1K / 2K / 4K / 8K` 解像度**、カスタム `.safetensors` / LoRA 管理。
- **ネイティブ・マルチトラック動画編集**：**マーキー複数選択**、全トラック一括リップル削除、**クリップ別独立音声再生**、14 種トランジション、10-bit HEVC / H.264 MP4 書き出し。
- **Google Colab A100＆公式 API 連携**：起動時自動再接続、**L4 / G4 / A100**、ホバー解説付きモデルピッカー（**`UPD5` / `10Eros-Max 8-step` / `PRISM`**）、**60 秒自動延長**、**15 分ウォーム GPU 保持**、`503` リトライ、任意 OpenAI / Gemini API 対応。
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

1. [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.7) から **`Klipora-1.2.7-arm64.dmg`** をダウンロードし、**Klipora.app** を **Applications** へドラッグします。
2. **初回起動時は macOS の「プライバシーとセキュリティ」から許可してください**（オープンソース未公証ビルドのため）：
   - まず **Klipora.app** を一度開き、警告ダイアログが出たら「**完了**」をクリックします（ゴミ箱に入れないでください）。
   - **システム設定 → プライバシーとセキュリティ** を開き、下部の「**セキュリティ**」欄にある Klipora 横の「**このまま開く**」をクリックして認証します。
   - *（「壊れているため開けません」と表示される場合は、ターミナルで `xattr -cr /Applications/Klipora.app` を実行してください。）*
3. Codex や各種 AI エージェントに `https://github.com/ZhiDuan-art/Klipora-app` を渡し、**[DEPLOY_WITH_AI.md](../DEPLOY_WITH_AI.md)** に従って自動セットアップすることも可能です。

---

## 開発を支援する

[![Support Klipora](https://img.shields.io/badge/Support%20Klipora-%E2%9D%A4%20Portaly-EA4AAA?style=for-the-badge)](https://portaly.cc/chihtuan)

---

## ライセンス・お問い合わせ

Copyright © 2026 **Chih Tuan Chang**（[meteor199311@gmail.com](mailto:meteor199311@gmail.com)）. All rights reserved.
