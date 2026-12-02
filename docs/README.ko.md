<div align="center">

<img src="banners/klipora-banner-ko.png" alt="Klipora v1.2.0 히어로 배너" width="100%" />

# Klipora

**Apple Silicon용 AI Agent 크리에이티브 스튜디오 × 로컬 이미지 생성 × 뉴럴 보이스 × 멀티트랙 영상 편집**

*Clip(`Klip`) × 빛의 아우라와 공간감(`-ora`) — macOS에서 AI 에이전트, 로컬 Skills, 음성 합성, 멀티트랙 편집까지 한 번에.*

[English](../README.md) · [繁體中文](README.zh-Hant.md) · [简体中文](README.zh-Hans.md) · [日本語](README.ja.md) · **한국어**

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-111113?style=flat-square)](#권장-사양)
[![Languages](https://img.shields.io/badge/지원언어-繁中%20%7C%20简中%20%7C%20EN%20%7C%20日本語%20%7C%20한국어-4F8BFF?style=flat-square)](#5개국어-현지화)
[![Release](https://img.shields.io/badge/다운로드-v1.2.3%20DMG-F46B53?style=flat-square)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.3)
[![Sponsor](https://img.shields.io/badge/Sponsor-%E2%9D%A4%20Support%20Klipora-EA4AAA?style=flat-square)](https://portaly.cc/chihtuan)
[![변경 및 디버그 로그](https://img.shields.io/badge/Changelog-Debug%20Log-2B2B30?style=flat-square)](../CHANGELOG.md)

</div>

---

> **최신 릴리스 — `v1.2.3` (2026-12-02)**: **타임라인 무흑막 미리보기·마우스 박스 다중 선택·Delete 삭제·출력 폴더 통합 수정** — 상주 듀얼 `AVPlayerLayer` 전환과 2초 선행 프리로드로 클립 전환 시 검은 화면 깜빡임을 제거하고, 네이티브 AppKit 히트 테스트 레이어로 마우스 드래그 다중 선택을 복구했으며, 트랙 클릭 시 포커스 복원으로 `Delete` 키 삭제를 안정화하고 Colab·Create Agent 출력을 `~/Library/Application Support/Klipora/Jobs/YYYY-MM-DD`로 통합했습니다. **[CHANGELOG.md](../CHANGELOG.md)** · **[v1.2.3 DMG 다운로드](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.3)**.

## 실기 데모 영상 (`v1.2.0` 동화 페이퍼크래프트 프로모)

*공식 `v1.2.0` 동화 프로모 — `papercraft` 스킬 3D 팝업 페이퍼 디오라마, Colab `10Eros-Max 8-step` 시네마, 실기 AI Agent·멀티트랙 UI 워크스루, 로컬 뉴럴 내레이션 및 오르골 사운드트랙까지 Klipora로 전 과정 제작:*
**[▶ v1.2.0 영문판 1080p 원본 다운로드](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.2.0/Klipora-Promo-v1.2.0-en-1080p.mp4)** · **[▶ v1.2.0 번체중문판 1080p](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.2.0/Klipora-Promo-v1.2.0-zh-Hant-1080p.mp4)**

https://github.com/user-attachments/assets/e8b7f079-5c4e-4485-b661-e9e10f96c248

<details>
<summary>▶ 繁體中文 내레이션 및 자막 버전 보기 (48s)</summary>

https://github.com/user-attachments/assets/cc1d94fc-a790-42d0-917a-f2ca4bbc4517

</details>

---

## 인터페이스 미리보기 (`v1.2.0` 실기 캡처)

<table>
  <tr>
    <th width="50%" align="center">"창작" AI Agent 홈 &amp; 로컬 Skills 허브</th>
    <th width="50%" align="center">AI 이미지·영상 생성 작업 공간 (9 비율·1K–8K·FP8)</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/01-startup-selfcheck.png" alt="창작 AI Agent 홈" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/02-generate-workspace.png" alt="이미지 생성 작업 공간" width="100%" /></td>
  </tr>
  <tr>
    <th width="50%" align="center">멀티트랙 편집기 (AI 자동 조립 동화 페이퍼크래프트 타임라인)</th>
    <th width="50%" align="center">구성요소·4단계 설정·5개국어</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/03-edit-workspace.png" alt="영상 편집기" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/04-settings-connections.png" alt="구성요소 및 연결 설정" width="100%" /></td>
  </tr>
</table>

---

## 주요 기능

- **"창작" AI Agent 홈 & 크로스 Mac 로컬 Skills 허브**: `+` 다중 파일 첨부, **Antigravity / Claude Code / Codex CLI** 전환 및 `Auto` / 계획 확인 모드 지원. `~/.codex/skills`, `~/.agents/skills`, `~/.claude/skills`, `~/.gemini/antigravity/skills`를 동적으로 스캔하고 `papercraft` 결과물을 타임라인에 비파괴로 직접 추가합니다.
- **로컬 뉴럴 보이스 스튜디오 (`VoiceDesign` + `BreezyVoice` + `Qwen3-TTS`)**: **`Qwen3-TTS 1.7B VoiceDesign`** (MLX 8-bit)으로 텍스트 설명만으로 새 음성을 생성하고 원클릭으로 68 보이스 라이브러리에 저장. **`MediaTek BreezyVoice`**, **`Qwen3-TTS 1.7B Base`**, **`Chatterbox Turbo`** 및 오프라인 **`Breeze-ASR-26`** 자동 자막·보컬 분리 지원.
- **로컬 우선 AI 이미지·영상 생성**: ComfyUI 네이티브 연동(**`Z-Image Turbo FP8` 16GB 라이트**, `Z-Image Turbo`, `RedCraft 1.5 AIO`, `MOSS-Image BF16`, `Krea-2 Turbo BF16`, `Wan 2.2 14B MoE 4-step`, `LTX-Video 13B`), 하드웨어 권장 사양 배지, **9가지 주요 비율 + `1K / 2K / 4K / 8K` 해상도**, 사용자 정의 `.safetensors` / LoRA 관리.
- **네이티브 멀티트랙 영상 편집**: **마키 드래그 다중 선택**, 전체 트랙 일괄 리플 삭제, **클립별 독립 오디오 재생**, 14종 전환 효과, 10-bit HEVC / H.264 MP4 내보내기.
- **Google Colab A100 및 공식 API**: 실행 시 자동 재연결, **L4 / G4 / A100**, 반투명 호버 모델 피커(**`UPD5` / `10Eros-Max 8-step` / `PRISM`**), **60초 자동 연속 연장**, **15분 웜 GPU 유지**, `503` 자동 재시도 및 선택적 OpenAI / Gemini API 지원.
- **개편된 4단계 초기 설정**: 창을 닫아도 백그라운드에서 엔진 설치 및 모델 다운로드(16GB FP8 스타터 팩 포함)가 계속 진행됩니다.

---

## 5개국어 현지화

「구성요소 및 연결 설정」 또는 「초기 설정 가이드」에서 재시작 없이 즉시 전환: **繁體中文 / 简体中文 / English / 日本語 / 한국어**.

---

## 권장 사양

| 등급 | Mac 하드웨어 | 통합 메모리 | 여유 공간 | 권장 워크플로우 |
| :--- | :--- | :--- | :--- | :--- |
| **표준** | Apple Silicon (M1–M5) | 16 GB | 25 GB+ | AI Agent + Z-Image Turbo FP8 (16GB 라이트) + VoiceDesign / BreezyVoice + 멀티트랙 편집 |
| **프로 / 플래그십** | Apple Silicon Pro / Max / Ultra | 24–64 GB+ | 80 GB+ | AI Agent + Z-Image / RedCraft / MOSS / Krea-2 + Wan 2.2 14B MoE + 다중 LoRA |
| **클라우드 하이브리드** | 모든 Apple Silicon Mac | 16 GB | 10 GB+ | AI Agent + 로컬 편집 + Google Colab (L4/G4/A100) / 공식 웹·API |

---

## 설치 방법

1. [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/v1.2.3)에서 **`Klipora-1.2.3-arm64.dmg`**를 다운로드하고 **Klipora.app**을 **Applications** 폴더로 드래그합니다.
2. **첫 실행 시 macOS「개인정보 보호 및 보안」에서 허용해 주세요** (오픈소스 미공증 빌드):
   - 먼저 **Klipora.app**을 한 번 실행하고 보안 경고가 뜨면 **완료**를 누릅니다 (휴지통으로 이동하지 마세요).
   - **시스템 설정 → 개인정보 보호 및 보안**으로 이동해 아래 **보안** 섹션에서 Klipora 옆의 **확인 없이 열기**를 클릭한 뒤 암호/Touch ID로 인증합니다.
   - *("손상되어 열 수 없음"이 표시되면 터미널에서 `xattr -cr /Applications/Klipora.app`을 실행하세요.)*
3. Codex 등 AI 코딩 에이전트에 `https://github.com/ZhiDuan-art/Klipora-app`을 전달하고 **[DEPLOY_WITH_AI.md](../DEPLOY_WITH_AI.md)**에 따라 자동 배포할 수도 있습니다.

---

## 개발 후원하기

[![Support Klipora](https://img.shields.io/badge/Support%20Klipora-%E2%9D%A4%20Portaly-EA4AAA?style=for-the-badge)](https://portaly.cc/chihtuan)

---

## 저작권 및 문의

Copyright © 2026 **Chih Tuan Chang** ([meteor199311@gmail.com](mailto:meteor199311@gmail.com)). All rights reserved.
