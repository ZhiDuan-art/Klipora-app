<div align="center">

# Klipora 2027 처음 설치 및 5단계 시작 가이드

[English](GETTING_STARTED.md) · [繁體中文](GETTING_STARTED.zh-Hant.md) · [简体中文](GETTING_STARTED.zh-Hans.md) · [日本語](GETTING_STARTED.ja.md) · **한국어**

[← README로 돌아가기](README.ko.md) · [⬇ Klipora 2027.01.7 DMG 다운로드](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)

</div>

---

> **시스템 요구 사항**: **macOS 14.0+ (Apple Silicon M1 / M2 / M3 / M4 전용)**  
> **부담 없는 시작**: 모든 도구를 한 번에 설치할 필요가 없습니다. 선택 항목은 건너뛰고 언제든지 **「구성 요소 및 연결 설정 → 일반 → 누락된 구성 요소 설치 및 진단」**에서 다시 설정할 수 있습니다.

---

## 1. 30초 요약: Klipora 활용 3가지 방식

| 사용 방식 | 추천 대상 | 추가 준비 사항 |
| :--- | :--- | :--- |
| **1. 바로 쓰는 멀티트랙 편집기** | 편집, 자막, 손떨림 보정, GPU 내보내기를 바로 시작하려는 경우 | 1단계에서 **FFmpeg** 원클릭 설치 (Homebrew 불필요) |
| **2. 완전 로컬 무료 AI 스튜디오** | 24GB+ Apple Silicon Mac에서 무료 로컬 이미지/동영상/음성 생성 | **ComfyUI Desktop** 설치 + 3단계에서 로컬 모델 다운로드 |
| **3. 클라우드 AI 단편 영화 파이프라인** | 한 문장으로 AI 감독 스토리보드·립싱크 동영상 제작 | 추천: **Google Antigravity** + **Google Colab** (Google AI Pro 구독 하나로 통합 해결) |

---

## 2. 내장 항목 vs 자동 설치 vs 별도 설치 정리

### 1. `Klipora.app`에 이미 내장됨 (설치 불필요)
- Klipora 멀티트랙 편집, 60fps 미리보기, Apple Vision 손떨림 보정
- CoreText 네이티브 자막 및 타이틀 렌더러
- Voicebox 로컬 음성 서버 코어
- Node.js + HyperFrames 모션 타이틀 엔진

### 2. Klipora 처음 설정 마법사에서 원클릭/체크로 자동 설치
- **FFmpeg 미디어 엔진 (편집·내보내기 필수)**: 1단계에서 원클릭 설치 (Homebrew 또는 경로 지정도 지원)
- **마이크 접근 권한 (선택)**: 1단계에서 **「마이크 허용」** 클릭 (내레이션 녹음 및 음성 복제용)
- **로컬 오디오 AI 환경 (선택, 약 600 MB)**: 1단계에서 체크 (보컬 분리·자동 자막용)
- **Google Colab CLI (선택)**: 1단계 또는 4단계에서 원클릭 설치
- **로컬 AI 모델 가중치 (선택)**: 3단계에서 용도 및 메모리별로 백그라운드 다운로드 (공용 파일 자동 중복 제거)

### 3. 공식 사이트에서 직접 설치해야 하는 외부 앱 (딱 2종류·모두 선택)
1. **ComfyUI Desktop** (https://www.comfy.org/download)
   - Mac 로컬에서 무료 이미지(Z-Image / Krea / SDXL) 또는 동영상(Wan 2.2) 생성을 원할 때 **필요**합니다. 편집만 하거나 클라우드 전용이면 건너뛰어도 됩니다.
2. **데스크톱 AI 에이전트 CLI (3곳 중 하나만 선택)**
   - 「제작」 워크스페이스의 AI 감독·자동 편집·Mografy 모션 그래픽에 사용:
     - ⭐ **1순위 추천: Google Antigravity (`agy`)** — https://antigravity.google/download  
       *가장 경제적: **Google AI Pro** 구독 하나로 Antigravity(내장 이미지 생성 포함)와 Google Colab 클라우드 GPU(Compute Units)를 함께 사용할 수 있습니다.*
     - **OpenAI Codex CLI (`codex`)** — https://developers.openai.com/codex/cli/
     - **Anthropic Claude Code (`claude`)** — https://code.claude.com/docs/en/setup

---

## 3. 다운로드, 설치 및 첫 실행 (macOS Gatekeeper)

1. **[GitHub Releases (`2027.01.7`)](https://github.com/ZhiDuan-art/Klipora-app/releases/tag/2027.01.7)**에서 `Klipora-2027.01.7-AppleSilicon.dmg`를 다운로드합니다.
2. DMG를 열고 **`Klipora.app`**을 **`Applications`** 폴더로 드래그합니다.
3. **첫 실행 시「확인되지 않은 개발자」경고가 뜨면**:
   - **방법 A**: `Klipora.app` 우클릭 →「열기」→ 팝업에서 다시「열기」클릭.
   - **방법 B**:「시스템 설정 → 개인정보 보호 및 보안」하단에서「확인 없이 열기」클릭.
4. 실행하면 **5단계 처음 설정 마법사**가 자동으로 열립니다.

---

## 4. 5단계 처음 설정 안내

1. **1단계｜작업 공간 준비**: 5개 언어 선택 → **FFmpeg** 원클릭 설치 → 필요 시 **「마이크 허용」**. 로컬 생성을 쓰려면 **ComfyUI Desktop** 설치 후「다시 감지」→「ComfyUI와 공용 모델 디렉터리 공유」체크.
2. **2단계｜크리에이티브 에이전트**: 감지된 **Antigravity(추천)** / **Codex CLI** / **Claude Code** 중 하나를 선택하고, 처음이라면「터미널 로그인」으로 인증.
3. **3단계｜모델 선택**: 이미지·동영상·음성별 권장 메모리를 확인해 체크하고 백그라운드 다운로드 시작.
4. **4단계｜클라우드 (Google Colab·선택)**: 유료 Colab 요금제 또는 Compute Units 필요. CLI 설치 → 브라우저 로그인 후 `4/0A...` 코드 붙여넣기 → 잔액 확인 → GPU(`L4 / A100 / G4`) 선택. (*「완료 후 GPU 유지」를 켜면 수동 해제 전까지 과금이 계속됩니다.*)
5. **5단계｜시작하기**: 준비 상태를 정직하게 구분 표시(바로 사용 가능 / 미실행 / 다운로드 중 / 건너뜀). **「Klipora 작업 공간 들어가기」**로 바로 시작하세요!

---

## 5. 자주 묻는 질문 (FAQ)

1. **「이미지 생성」버튼이 비활성화된 이유는?** 버튼 바로 위에 정확한 이유(프롬프트 미입력, 프레임 부족 등)가 표시됩니다.
2. **「엔진 미실행」이라고 뜨면?** 옆의 **「시작」** 버튼으로 관리형 ComfyUI를 켜거나 소스를 Google Colab/온라인 API로 전환하세요.
3. **동영상 모드에「Colab 필요」가 뜨는 이유는?** 소스를 `온라인 · Google Colab`으로 변경하면 잠금 해제됩니다.
4. **건너뛴 항목은 나중에 어디서 설치하나요?** 우측 상단 **「구성 요소 및 연결 설정 → 일반 → 누락된 구성 요소 설치 및 진단」**에서 언제든 1~4단계로 바로 이동할 수 있습니다.
5. **업데이트하면 기존 모델과 프로젝트가 사라지나요?** **아니요.** 모든 데이터는 `~/Library/Application Support/Klipora/`에 보존됩니다. 새 DMG로 덮어쓰기만 하세요 (**AppCleaner 같은 제거 앱은 사용하지 마세요**).
