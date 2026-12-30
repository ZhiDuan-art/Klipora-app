<div align="center">

<img src="banners/klipora-banner-ko.png" alt="Klipora 2027 히어로 배너" width="100%" />

# Klipora 2027

**Apple Silicon용 AI Agent 크리에이티브 스튜디오 × 로컬 이미지 생성 × 뉴럴 보이스 × 멀티트랙 영상 편집**

*Clip(`Klip`) × 빛의 아우라와 공간감(`-ora`) — macOS에서 AI 에이전트, 로컬 Skills, 음성 합성, 멀티트랙 편집까지 한 번에.*

[English](../README.md) · [繁體中文](README.zh-Hant.md) · [简体中文](README.zh-Hans.md) · [日本語](README.ja.md) · **한국어**

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-111113?style=flat-square)](#권장-사양)
[![Languages](https://img.shields.io/badge/지원언어-繁中%20%7C%20简中%20%7C%20EN%20%7C%20日本語%20%7C%20한국어-4F8BFF?style=flat-square)](#5개국어-현지화)
[![Release](https://img.shields.io/badge/다운로드-2027.01.7%20DMG-F46B53?style=flat-square)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)
[![처음 설치 가이드](https://img.shields.io/badge/%EC%B2%98%EC%9D%8C%20%EC%84%A4%EC%B9%98-5%EB%8B%A8%EA%B3%84%20%EA%B0%80%EC%9D%B4%EB%93%9C-2A364C?style=flat-square)](GETTING_STARTED.ko.md)
[![Sponsor](https://img.shields.io/badge/Sponsor-%E2%9D%A4%20Support%20Klipora-EA4AAA?style=flat-square)](https://portaly.cc/chihtuan)
[![릴리스 노트](https://img.shields.io/badge/Release%20Notes-CHANGELOG-2B2B30?style=flat-square)](../CHANGELOG.md)
[![보안 정책](https://img.shields.io/badge/Security-Local--First-26372F?style=flat-square)](../SECURITY.md)

</div>

---

> **Klipora 2027 (`2027.01.7`)** — Apple Silicon macOS 무료 릴리스입니다. **[GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)**에서 `.dmg` 설치 파일을 다운로드하세요 · 📖 **[처음 설치 및 5단계 시작 가이드](GETTING_STARTED.ko.md)**。
>
> **핵심 하이라이트**: **신규 Code Reels 워크숍（`창작 → Code Reels`：60종 스타일북 실시간 순수 코드 커버·연결된 AI Agent 전환（Claude／Codex／Antigravity）·사용자 지정 해상도 및 FPS·베지어 속도 곡선·원클릭 멀티트랙 타임라인 가져오기）**, **뉴럴 TTS 자연스러움 및 화자 일관성 개선（BreezyVoice／Qwen3-TTS Base & VoiceDesign）**, **Klipora AI 디렉터（1~3단계＋`ai-director` Skill 및 16개 MCP 도구）**, **MiniMax H3-Base-Ref2VA（INT8／BF16）**, **ZaoSeq 클라우드 GPU 및 키체인 팝업 없는 로컬 보안 저장소（`0600`）**, 및 **전 UI 5개국어 실시간 전환（1,744 키）**. **[CHANGELOG.md](../CHANGELOG.md)** · **[Klipora 2027 (2027.01.7) DMG 다운로드](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)**.

> [!TIP]
> ### 📖 처음 설치 및 5단계 시작 가이드
> Klipora가 처음이신가요? 내장 구성 요소와 선택 설치 항목(**FFmpeg 원클릭 설치**, **마이크 권한**, 로컬 생성용 **ComfyUI Desktop**, Google AI Pro+Colab 통합 추천 **Google Antigravity**)을 한눈에 정리했습니다:
>
> **[📖 한국어 시작 가이드 읽기](GETTING_STARTED.ko.md)** · **[English](GETTING_STARTED.md)** · **[繁體中文](GETTING_STARTED.zh-Hant.md)** · **[简体中文](GETTING_STARTED.zh-Hans.md)** · **[日本語](GETTING_STARTED.ja.md)**

---

## 신규 기능: Code Reels 워크숍 (`2027.01.7`)

**창작 → Code Reels**에서 순수 코드 모션 그래픽이나 "AI 일러스트 + 코드 하이브리드" 숏폼을 오프라인으로 제작합니다. 내장 **HyperFrames** 렌더러와 `code-reels` Skill이 포함되어 초기 설정 후 바로 사용할 수 있습니다:

- **60종 스타일북 실시간 순수 코드 커버**: **60종 Visual StyleBook**에서 스타일을 고르면 중앙 `WKWebView`에 전용 무외부 CDN 애니메이션 커버가 즉시 표시됩니다(영문 히어로 타이틀 + 현재 UI 언어에 맞춘 다국어 서브타이틀).
- **연결된 AI Agent 선택 및 듀얼 모드**: 상단 아이디어 바에서 **Claude Code / Codex / Antigravity**를 전환하고 "AI 일러스트 + 코드 하이브리드" 또는 "순수 코드 애니메이션"을 선택할 수 있습니다.
- **사용자 지정 해상도·베지어 곡선·원클릭 멀티트랙 가져오기**: 원하는 픽셀 해상도, `24 / 30 / 60 FPS`, `9:16` / `16:9` / `1:1` / `4:5` 프리셋, 시각적 베지어 곡선을 지원하며 원클릭으로 MP4를 **미디어 라이브러리** 또는 **멀티트랙 타임라인**에 추가합니다.

---

## Klipora AI 디렉터 (`2027.01.6`)

**창작 → AI 디렉터**에서 자연어로 MV·단편 제작부터 스토리보드 시청, 비파괴 컷 교체, 배포 확인까지 한 번에 진행합니다. UI·로컬 MCP(16개 `klipora_director_*` 도구)·내장 `ai-director` Skill이 동일한 `Director/project.json`을 공유해 **Codex / Claude / Antigravity 간 끊김 없는 인수인계**가 가능합니다:

- **프로젝트 설정 라이브러리**: 캐릭터·배경·소품 확정 이미지(모델 직접 입력 / 시작 프레임 제작용 구분)와 SHA-256 검증 관리.
- **스토리보드 편집기 및 시청**: 만화/완성 영상/상하 비교 단일 오디오 동기 시청, 타이틀 오버레이, A/B 후보 미리보기 및 비파괴 저장/복원.
- **오프라인 생성 대기열 및 리뷰 센터**: 자동 GPU 과금 없이 촬영·재촬영 목록 관리 및 Markdown 검수 리포트 내보내기.
- **자율 및 배포 (3가지 모드)**: **디렉터 모드**, **협업 모드(기본 권장)**, **자율 모드**(프로젝트별 예산 상한 및 자동 종료 규칙), 연속성 규칙 검사 및 플랫폼별 중복 게시 방지.

---

## 실기 쇼케이스 영상 (`v1.3.2` 60 스타일북 × 멀티트랙 마스터)

*공식 `v1.3.2` 64초 쇼케이스 필름 — **60종 Visual StyleBook**의 다채로운 비주얼, **MediaTek BreezyVoice** 및 **Kokoro 82M(영어)** 뉴럴 내레이션, Suno 시네마 스코어, **`-14 LUFS` 방송급 오디오 마스터링**, 58종 FFmpeg `xfade` 전환까지 Klipora 내부에서 전 과정 제작:*

**[⬇ v1.3.2 영문판 1080p 마스터 다운로드 (50 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-en-1080p.mp4)** · **[⬇ v1.3.2 번체중문판 1080p 원본 (66 MB)](https://github.com/ZhiDuan-art/Klipora-app/releases/download/v1.3.2/Klipora-Showcase-v1.3.2-tw-1080p.mp4)**

https://github.com/user-attachments/assets/29eb794a-1d13-460e-93de-09fdf6f1625c

<details>
<summary>▶ 繁體中文 내레이션 및 자막 버전 보기 (BreezyVoice · 64s)</summary>

https://github.com/user-attachments/assets/09774bd1-9ddf-43b6-a7ec-a088f1055eeb

</details>

---

## 인터페이스 미리보기 (`2027` 실기 캡처)

<table>
  <tr>
    <th width="50%" align="center">"창작" AI Agent 홈 &amp; 60종 스타일북</th>
    <th width="50%" align="center">내장 60종 Visual StyleBook (6개 카테고리·오리지널 썸네일)</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/ko/01-create.png" alt="창작 AI Agent 홈" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/05-visual-stylebook-60.jpg" alt="60종 Visual StyleBook" width="100%" /></td>
  </tr>
  <tr>
    <th width="50%" align="center">멀티트랙 편집기 (원클릭 시각 자동 편집 + AI 편집 어시스턴트)</th>
    <th width="50%" align="center">AI 이미지·영상 생성 작업 공간 (9 비율·1K–8K·FP8)</th>
  </tr>
  <tr>
    <td width="50%" align="center"><img src="screenshots/ko/03-edit.png" alt="영상 편집기" width="100%" /></td>
    <td width="50%" align="center"><img src="screenshots/ko/02-generate.png" alt="이미지 생성 작업 공간" width="100%" /></td>
  </tr>
</table>

---

## 주요 기능

- **"창작" AI Agent 홈 & 크로스 Mac 로컬 Skills 허브**: `+` 다중 파일 첨부, **Antigravity / Claude Code / Codex CLI** 전환 및 `Auto` / 계획 확인 모드 지원. `~/.codex/skills`, `~/.agents/skills`, `~/.claude/skills`, `~/.gemini/antigravity/skills`를 동적으로 스캔하고 `papercraft` 결과물을 타임라인에 비파괴로 직접 추가합니다.
- **60종 오리지널 Visual StyleBook (`2027`)**: 6개 카테고리 × 60장 오리지널 썸네일 내장. 생성 모드에서는 단일 선택 프롬프트 주입, 창작 모드에서는 최대 3개 스타일(메인 1 + 보조 2)을 Style Pills로 AI 대화에 전달할 수 있습니다.
- **원클릭 시각 자동 편집 & 플로팅 AI 편집 어시스턴트 (`2027`)**: 미디어 라이브러리의 **원클릭 편집** 버튼으로 번호·초 단위가 표시된 **비주얼 컨택트 시트**를 자동 생성하여 무작위 파일명 클립도 멀티모달 AI가 시각적으로 이해하고 자동 배치합니다. 우측 하단 플로팅 **AI 편집 어시스턴트**로 BGM, 내레이션, 템포를 이어서 조정할 수 있습니다.
- **네이티브 멀티트랙 영상 편집 (전체 58종 FFmpeg `xfade` + 오디오 분리)**: **6개 카테고리 58종 전환**과 **블랙 프레임 없는 프레임 그리드 렌더링**, **자동/수동 오디오 분리(Detach Audio)**, 마키 및 `⌘/Shift` 다중 선택 일괄 조정, 트랙 간 드래그(`V1 ↔ V2` / `A1 ↔ A2`), 독립 영상 페이드 인/아웃, 켜고 끌 수 있는 **방송급 오디오 마스터링(`-14 LUFS` + 보컬 선명화 + BGM 자동 더킹)** 및 10-bit HEVC / H.264 MP4 내보내기를 지원합니다.
- **로컬 뉴럴 보이스 스튜디오 (`BreezyVoice` + `Kokoro 82M` + `Qwen3-TTS VoiceDesign`)**: Apple Silicon MPS GPU 가속 **`MediaTek BreezyVoice`**, 기본 영어 TTS **`Kokoro 82M`**, 참조 오디오 없이 텍스트로 음성을 설계하는 **`Qwen3-TTS 1.7B VoiceDesign`** (MLX 8-bit), 오프라인 **`Breeze-ASR-26`** 자동 자막·보컬 분리 지원.
- **로컬 우선 AI 이미지·영상 생성**: ComfyUI 네이티브 연동(**`Z-Image Turbo FP8` 16GB 라이트**, `Z-Image Turbo`, `RedCraft 1.5 AIO`, `MOSS-Image BF16`, `Krea-2 Turbo BF16`, `Wan 2.2 14B MoE 4-step`, `Wan 2.2 5B`, `LTX-Video 13B`), 하드웨어 권장 사양 배지, **9가지 주요 비율 + `1K / 2K / 4K / 8K` 해상도**, 사용자 정의 `.safetensors` / LoRA 관리.
- **Google Colab A100 및 공식 API**: 실행 시 자동 재연결, **L4 / G4 / A100**, 반투명 호버 모델 피커(**`UPD5` / `10Eros-Max 8-step` / `PRISM`**), **60초 자동 연속 연장**, **15분 웜 GPU 유지**, `503` 자동 재시도 및 선택적 OpenAI / Gemini API 지원(키는 macOS 키체인에만 저장).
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

1. [GitHub Releases](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)에서 **`Klipora-2027.01.7-AppleSilicon.dmg`**를 다운로드하고 **Klipora.app**을 **Applications** 폴더로 드래그합니다.
2. **첫 실행 시 macOS「개인정보 보호 및 보안」에서 허용해 주세요** (Apple Silicon 무료 배포 빌드, 로컬 ad-hoc 서명·Apple 미공증):
   - 먼저 **Klipora.app**을 한 번 실행하고 보안 경고가 뜨면 **완료**를 누릅니다 (휴지통으로 이동하지 마세요).
   - **시스템 설정 → 개인정보 보호 및 보안**으로 이동해 아래 **보안** 섹션에서 Klipora 옆의 **확인 없이 열기**를 클릭한 뒤 암호/Touch ID로 인증합니다.
   - *("손상되어 열 수 없음"이 표시되면 터미널에서 `xattr -cr /Applications/Klipora.app`을 실행하세요.)*
3. Codex, Claude Code, Antigravity 등 AI 코딩 에이전트에 `https://github.com/ZhiDuan-art/Klipora-app`을 전달하고 **[DEPLOY_WITH_AI.md](../DEPLOY_WITH_AI.md)**에 따라 자동 배포할 수도 있습니다.

---

## 개발 후원하기

[![Support Klipora](https://img.shields.io/badge/Support%20Klipora-%E2%9D%A4%20Portaly-EA4AAA?style=for-the-badge)](https://portaly.cc/chihtuan)

---

## 저작권 및 문의

Copyright © 2026 **Chih Tuan Chang** ([meteor199311@gmail.com](mailto:meteor199311@gmail.com)). All rights reserved.
