#!/usr/bin/env python3
"""Klipora Creative Agent Bridge.

Runs a user-selected local AI Agent CLI (Claude Code / Codex CLI / Antigravity)
inside a dedicated Klipora session workspace, equips it with Klipora's local
image/video/Colab/TTS/motion/timeline tools, streams structured NDJSON events
back to the SwiftUI UI, and collects newly generated media deliverables.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import threading
import time
from pathlib import Path

RESOURCE = Path(__file__).resolve().parent
if str(RESOURCE) not in sys.path:
    sys.path.insert(0, str(RESOURCE))

try:
    import worker as klipora_worker
except Exception:
    klipora_worker = None

IMAGE_EXT = {".png", ".jpg", ".jpeg", ".webp", ".tif", ".tiff", ".heic", ".bmp"}
VIDEO_EXT = {".mp4", ".mov", ".m4v", ".webm", ".mkv"}
AUDIO_EXT = {".wav", ".mp3", ".flac", ".m4a", ".aac"}
MEDIA_EXT = IMAGE_EXT | VIDEO_EXT | AUDIO_EXT
DOC_EXT = {".pdf", ".docx", ".doc", ".xlsx", ".xls", ".csv", ".tsv", ".txt", ".md", ".markdown", ".json", ".yaml", ".yml", ".rtf"}


_emit_lock = threading.Lock()


def emit(event: str, **payload):
    obj = {"event": event, **payload}
    line = json.dumps(obj, ensure_ascii=False) + "\n"
    with _emit_lock:
        sys.stdout.write(line)
        sys.stdout.flush()


def extract_preview(path: Path, max_chars: int = 12000) -> str:
    if klipora_worker is not None and hasattr(klipora_worker, "_extract_office_preview"):
        try:
            return str(klipora_worker._extract_office_preview(path, max_chars=max_chars) or "")
        except Exception:
            pass
    if path.suffix.lower() in {".txt", ".md", ".markdown", ".json", ".csv", ".tsv", ".yaml", ".yml"}:
        try:
            return path.read_text(encoding="utf-8", errors="replace")[:max_chars]
        except Exception:
            return ""
    return ""


def write_tools_guide(session_dir: Path, outputs_dir: Path, config: dict) -> Path:
    outputs_dir.mkdir(parents=True, exist_ok=True)
    comfy_endpoint = str(config.get("comfyEndpoint") or "http://127.0.0.1:8188")
    voicebox_endpoint = str(config.get("voiceboxEndpoint") or "http://127.0.0.1:17495")
    colab_gpu = str(config.get("colabGPU") or "L4")
    worker_py = RESOURCE / "worker.py"
    timeline_py = RESOURCE / "timeline_render.py"
    audio_py = RESOURCE / "audio_ai.py"
    vd_py = RESOURCE / "qwen_voicedesign_tts.py"
    h3run_py = RESOURCE / "h3" / "scripts" / "h3run.py"

    guide = f"""# Klipora Local Tooling Reference

You are operating inside **Klipora Creative Studio** on macOS (Apple Silicon).
All final user-facing deliverables (generated images, Colab videos, voiceovers, or assembled final MP4 videos) MUST be saved or copied into Klipora's unified dated Jobs folder (NEVER into ~/Documents/Codex or any skill/code repo):

    {outputs_dir}

Klipora automatically scans `{outputs_dir}` and imports every new image / video / audio file into the chat preview cards and the user's media library. Use unique timestamped or job-prefixed filenames to avoid overwriting earlier assets on the same day.

## 1. Unified Generation Worker (`worker.py`)
Run (stage temporary `request.json` / `result.json` inside `{session_dir}`, and set `"outputFolder": "{outputs_dir}"` in `request.json`):
```bash
python3 "{worker_py}" "{session_dir}/request.json" "{session_dir}/result.json"
```
Supported `action` values in `request.json`:
- **Local ComfyUI Image**: `"zimage"`, `"zimage_fp8"`, `"redcraft"`, `"moss"`, `"krea2"`
  - Fields: `action`, `kind: "image"`, `prompt`, `aspect` (`16:9`/`9:16`/`1:1`/`4:5`/`3:4`/`4:3`), `seed` (int), `endpoint: "{comfy_endpoint}"`, `outputFolder: "{outputs_dir}"`, optional `reference` (path), `imageResolution` (`1K`/`2K`/`4K`).
- **Google Colab Cloud (P-H3 Image or H3 Video)**: `"colab"`
  - Image: `action: "colab"`, `kind: "image"`, `prompt`, `aspect`, `seed`, `gpu: "{colab_gpu}"`, `outputFolder: "{outputs_dir}"`, `imageResolution: "2K"`, optional `referenceImages: [...]` (up to 8).
  - Video: `action: "colab"`, `kind: "video"`, `prompt`, `aspect`, `seed`, `gpu: "{colab_gpu}"`, `outputFolder: "{outputs_dir}"`, `model: "upd5"` (or `"eros_max"` / `"prism"`), `resolution: "480P"` or `"720P"`, `seconds: 5` (2–60s), `videoMethod: "text"` / `"reference"` / `"frames"`, optional `referenceImages: [...]`.
  - Set `"keepColabWarm": false` unless running multiple sequential Colab jobs.
- **Motion Graphics (HyperFrames)**:
  - Bundled Node + HyperFrames runtime is at `{RESOURCE / "runtime"}`.

## 2. Direct Colab Batch Runner (`h3run.py`)
Always pass `--out-dir "{outputs_dir}"` (and place `manifest.json` inside `{session_dir}`, NEVER inside Codex folders):
```bash
python3 "{h3run_py}" check
python3 "{h3run_py}" run "{session_dir}/manifest.json" --gpu {colab_gpu} --out-dir "{outputs_dir}" --stop-after
```

## 3. Local Voice & Audio
- **Voicebox server** (Qwen3-TTS 1.7B Base MLX): `{voicebox_endpoint}` (`GET /profiles`, `POST /generate`, poll `GET /history/{{id}}`, download `GET /audio/{{id}}`).
- **Qwen3-TTS VoiceDesign** (text-described voices): `python3 "{vd_py}" --help`
- **Audio AI utilities** (ASR / stem / SFX): `python3 "{audio_py}" --help`

## 4. Direct Multitrack Timeline Control (`timeline_actions.json`)
You can **directly edit Klipora's live multitrack editing timeline** (add/arrange video & image clips, replace audio tracks in-place, trim, set audio tracks/volume/fades, add native editable subtitles, set aspect ratio, and switch to the Edit workspace so the user watches Klipora assemble the timeline live)!
- **IMPORTANT**: Do NOT merely save a standalone `.studio.json` file on disk and stop. ALWAYS write `{session_dir / "timeline_actions.json"}` (with `"switchToEdit": true`) so Klipora visually imports the media and animates every track right in the Edit workspace!
- Read the current timeline & media library state from: `{session_dir / "project_snapshot.json"}`
- To modify or build the timeline, write a JSON file to:

    {session_dir / "timeline_actions.json"}

Schema example (supports adding clips/audio/subtitles AND in-place audio replacement via `replaceAudioClips`):
```json
{{
  "clearExisting": false,
  "preserveOffsets": true,
  "aspect": "16:9",
  "replaceAudioClips": [
    {{"trackIndex": 0, "clipIndex": 0, "newPath": "/abs/path/new_voice_01.wav"}},
    {{"oldPath": "/abs/path/old_voice_02.wav", "newPath": "/abs/path/new_voice_02.wav"}}
  ],
  "videoClips": [
    {{"path": "/abs/path/01.mp4", "start": 0.0, "trimStart": 0.0, "trimEnd": 4.0, "trackIndex": 0, "volume": 1.0, "speed": 1.0}},
    {{"path": "/abs/path/02.png", "start": 4.0, "duration": 3.5, "trackIndex": 0}}
  ],
  "audioClips": [
    {{"path": "/abs/path/voice.wav", "start": 0.3, "trackIndex": 0, "volume": 1.0}},
    {{"path": "/abs/path/bgm.wav", "start": 0.0, "trackIndex": 1, "volume": 0.25, "fadeIn": 0.5, "fadeOut": 1.5}}
  ],
  "subtitles": [
    {{"text": "一句話開始你的創作", "start": 0.3, "duration": 3.2, "fontSize": 44, "posY": 0.86}}
  ],
  "switchToEdit": true,
  "autoExport": false
}}
```
Klipora watches `{session_dir / "timeline_actions.json"}` in real time and immediately switches to the Edit workspace to visually assemble each clip & audio track!

## 5. Video Assembly & FFmpeg
- `ffmpeg` and `ffprobe` are available on PATH (`/opt/homebrew/bin` or bundled runtime).
- Klipora's multitrack renderer is at `{timeline_py}`.

## Rules
- Respond in the user's language (default Traditional Chinese / 繁體中文 if the user writes Chinese).
- Keep explanations concise and actionable.
- Always save final deliverables into `{outputs_dir}` and list the filenames you created at the end of your reply.
- Whenever the user asks to edit, assemble a video, add subtitles/BGM/voiceover to the timeline, or build a multi-clip cut, write `{session_dir / "timeline_actions.json"}` so the edits appear directly in Klipora's Edit workspace!
"""
    guide_path = session_dir / "KLIPORA_TOOLS.md"
    guide_path.write_text(guide, encoding="utf-8")
    return guide_path


def stage_attachments(session_dir: Path, attachments: list[str]) -> tuple[list[str], list[str], Path | None]:
    inputs_dir = session_dir / "inputs"
    inputs_dir.mkdir(parents=True, exist_ok=True)
    staged_media: list[str] = []
    staged_docs: list[str] = []
    extracted_blocks: list[str] = []

    for raw in attachments:
        src = Path(str(raw)).expanduser()
        if not src.is_file():
            continue
        dest = inputs_dir / src.name
        idx = 2
        while dest.exists() and dest.stat().st_size != src.stat().st_size:
            dest = inputs_dir / f"{src.stem}-{idx}{src.suffix}"
            idx += 1
        if not dest.exists():
            shutil.copy2(src, dest)
        ext = dest.suffix.lower()
        if ext in MEDIA_EXT:
            staged_media.append(str(dest))
        else:
            staged_docs.append(str(dest))
            if ext in DOC_EXT:
                preview = extract_preview(dest)
                if preview.strip():
                    extracted_blocks.append(f"=== {dest.name} ===\n{preview.strip()}")

    summary_path: Path | None = None
    if extracted_blocks:
        summary_path = inputs_dir / "_extracted_context.txt"
        summary_path.write_text("\n\n".join(extracted_blocks), encoding="utf-8")
    return staged_media, staged_docs, summary_path


def build_prompt(req: dict, session_dir: Path, guide_path: Path,
                 staged_media: list[str], staged_docs: list[str],
                 summary_path: Path | None) -> str:
    user_msg = str(req.get("message") or "").strip()
    mode = str(req.get("mode") or "auto").strip().lower()
    history = req.get("history") or []
    outputs_dir = session_dir / "outputs"

    lines: list[str] = [
        "You are Klipora's built-in Creative Director AI Agent.",
        f"Session workspace: {session_dir}",
        f"Deliverables output directory: {outputs_dir}",
        f"Tooling reference file (read when you need to generate media): {guide_path}",
    ]

    if mode == "plan":
        lines.append(
            "Execution Mode: PLAN-FIRST. For complex multi-step video/Colab productions, present a crisp, "
            "structured production plan (shots, assets, tools/GPU to use) and ask the user to confirm before "
            "running heavy generation—unless the user explicitly tells you to start/execute now or only asks "
            "a simple question / quick single-step task."
        )
    else:
        lines.append(
            "Execution Mode: AUTO. When the user asks to create an image, clip, voiceover, motion graphic, or "
            "full video, execute the workflow end-to-end using the Klipora tools in KLIPORA_TOOLS.md and save "
            "every final file into the deliverables output directory."
        )

    if history:
        lines.append("\n--- Recent Conversation Context ---")
        for turn in history[-8:]:
            role = "User" if turn.get("role") == "user" else "Assistant"
            text = str(turn.get("text") or "").strip()
            if text:
                lines.append(f"{role}: {text[:1200]}")

    selected_skill = req.get("selectedSkill")
    available_skills = req.get("availableSkills") or []
    if isinstance(selected_skill, dict) and selected_skill.get("skillFilePath"):
        sname = str(selected_skill.get("name") or selected_skill.get("id") or "skill")
        spath = str(selected_skill.get("skillFilePath"))
        sdir = str(selected_skill.get("directoryPath") or "")
        lines.append("\n--- Selected Local Skill (MUST USE) ---")
        lines.append(f"- Skill: {sname} (origin: {selected_skill.get('origin', 'local')})")
        lines.append(f"- Read instructions from: {spath}")
        if sdir:
            lines.append(f"- Skill root directory: {sdir}")
        if sname.lower() == "papercraft":
            lines.append(
                "- Papercraft × Klipora Workflow: "
                "(1) Read SKILL.md and its references/assets/scripts carefully. "
                "(2) If narration/voiceover is requested, FIRST synthesize voiceover via Klipora Voicebox "
                "(http://127.0.0.1:17495) or qwen_voicedesign_tts.py and measure exact durations with ffprobe. "
                "(3) Build & render the papercraft scene(s) timed to match those narration durations, plus paper foley/sound WAV when appropriate. "
                "(4) Copy final MP4/WAV outputs into the deliverables output directory and write timeline_actions.json "
                "(with clearExisting: false by default to preserve any existing user edits) containing videoClips, audioClips (voiceover + paper audio/BGM), and editable subtitles."
            )
    elif available_skills:
        lines.append("\n--- Available Local Skills on This Mac (use if relevant to the user's request) ---")
        for sk in available_skills[:25]:
            if not isinstance(sk, dict):
                continue
            sid = str(sk.get("name") or sk.get("id") or "")
            sfile = str(sk.get("skillFilePath") or "")
            sdesc = str(sk.get("description") or "")[:160]
            if sid and sfile:
                lines.append(f"- {sid} ({sk.get('origin', 'local')}): {sdesc} | SKILL.md: {sfile}")

    if staged_media or staged_docs:
        lines.append("\n--- Attached Reference Files ---")
        for p in staged_media:
            lines.append(f"- Media: {p}")
        for p in staged_docs:
            lines.append(f"- Document/File: {p}")
        if summary_path is not None:
            lines.append(f"- Pre-extracted document text summary: {summary_path}")

    lines.append("\n--- Current User Request ---")
    lines.append(user_msg)
    return "\n".join(lines)


def snapshot_outputs(outputs_dir: Path) -> dict[str, tuple[int, int]]:
    snap: dict[str, tuple[int, int]] = {}
    if not outputs_dir.is_dir():
        return snap
    for p in outputs_dir.rglob("*"):
        if p.is_file() and p.suffix.lower() in MEDIA_EXT and not p.name.startswith("."):
            try:
                st = p.stat()
                snap[str(p.resolve())] = (st.st_size, int(st.st_mtime_ns))
            except OSError:
                pass
    return snap


def build_agent_cmd(agent: str, agent_bin: str, instruction: str, session_dir: Path) -> list[str]:
    if agent == "claude":
        return [
            agent_bin, "-p", instruction,
            "--dangerously-skip-permissions",
            "--output-format", "stream-json",
            "--verbose",
        ]
    if agent == "codex":
        return [
            agent_bin, "exec",
            "--sandbox", "danger-full-access",
            "--skip-git-repo-check",
            "--json",
            "-C", str(session_dir),
            instruction,
        ]
    if agent == "antigravity":
        return [
            agent_bin, "-p", instruction,
            "--dangerously-skip-permissions",
            "--output-format", "stream-json",
        ]
    return [agent_bin, "-p", instruction]


def _format_tool_label(name: str, args_obj: object = None) -> str:
    short_name = name.split(":")[-1].strip() if name else "tool"
    detail = ""
    if isinstance(args_obj, dict):
        for k in ("toolSummary", "command", "CommandLine", "path", "Path", "file_path", "query"):
            val = args_obj.get(k)
            if isinstance(val, str) and val.strip():
                detail = val.strip().splitlines()[0][:64]
                break
    if detail:
        return f"執行工具：{short_name} · {detail}"
    return f"執行工具：{short_name}"


def parse_stream_line(agent: str, raw_line: str) -> tuple[str | None, str | None]:
    """Return (assistant_text_chunk, tool_status_label)."""
    line = raw_line.strip()
    if not line:
        return None, None
    if not line.startswith("{"):
        return line + "\n", None
    try:
        obj = json.loads(line)
    except Exception:
        return None, None
    if not isinstance(obj, dict):
        return None, None

    ev_type = str(obj.get("type") or "")

    # Claude Code & Antigravity stream-json format
    if ev_type == "assistant":
        msg = obj.get("message") or {}
        parts = []
        tool_label = None
        for part in (msg.get("content") or []):
            if not isinstance(part, dict):
                continue
            ptype = part.get("type")
            if ptype == "text":
                t = str(part.get("text") or "")
                if t:
                    parts.append(t)
            elif ptype in {"tool_use", "tool_call", "function_call"}:
                name = str(part.get("name") or part.get("tool_name") or "tool")
                tool_label = _format_tool_label(name, part.get("input") or part.get("args"))
            elif ptype == "thinking":
                tool_label = tool_label or "思考與規劃中…"
        return ("".join(parts) if parts else None), tool_label

    if ev_type == "result":
        res = str(obj.get("result") or "").strip()
        return (res if res else None), None

    if ev_type in {"tool_use", "tool_call", "function_call"}:
        name = str(obj.get("tool_name") or obj.get("tool") or obj.get("name") or "")
        return None, _format_tool_label(name, obj.get("input") or obj.get("args") or obj)

    if ev_type == "tool_result":
        name = str(obj.get("tool_name") or obj.get("tool") or obj.get("name") or "")
        return None, (f"工具完成：{name}" if name else "工具步驟完成，整理結果中…")

    if ev_type == "content_block_start":
        cb = obj.get("content_block") or {}
        if isinstance(cb, dict) and cb.get("type") == "tool_use":
            return None, _format_tool_label(str(cb.get("name") or "tool"), cb.get("input"))

    # Codex CLI --json format
    if ev_type in {"item.completed", "item.started"}:
        item = obj.get("item") or {}
        itype = str(item.get("type") or "")
        if itype == "agent_message" and ev_type == "item.completed":
            txt = str(item.get("text") or "")
            return (txt if txt else None), None
        if itype == "command_execution":
            cmd = str(item.get("command") or "").strip()
            return None, (f"執行指令：{cmd[:80]}" if cmd else "執行指令中…")
        if itype == "reasoning":
            return None, "思考規劃中…"

    # Generic fallback
    if ev_type == "message" and obj.get("text"):
        return str(obj["text"]), None

    return None, None


def main() -> int:
    if len(sys.argv) < 2:
        emit("error", message="缺少請求設定檔路徑。")
        return 1

    req_path = Path(sys.argv[1]).resolve()
    try:
        req = json.loads(req_path.read_text(encoding="utf-8"))
    except Exception as exc:
        emit("error", message=f"無法讀取請求設定：{exc}")
        return 1

    agent = str(req.get("agent") or "antigravity").strip().lower()
    agent_bin = str(req.get("agentBinary") or "").strip()
    if not agent_bin or not Path(agent_bin).is_file():
        emit("error", message=f"找不到已選擇的 AI Agent 執行檔（{agent}）。請先開啟「接入引導」完成設定。")
        return 1

    session_dir = Path(str(req.get("sessionDir") or req_path.parent)).expanduser().resolve()
    session_dir.mkdir(parents=True, exist_ok=True)
    outputs_dir = Path(str(req.get("outputsDir") or (session_dir / "outputs"))).expanduser().resolve()
    outputs_dir.mkdir(parents=True, exist_ok=True)

    emit("status", text="準備工作區與素材上下文…")
    guide_path = write_tools_guide(session_dir, outputs_dir, req)
    staged_media, staged_docs, summary_path = stage_attachments(session_dir, req.get("attachments") or [])
    instruction = build_prompt(req, session_dir, guide_path, staged_media, staged_docs, summary_path)

    before_outputs = snapshot_outputs(outputs_dir)
    actions_path = session_dir / "timeline_actions.json"
    before_actions_mtime = actions_path.stat().st_mtime_ns if actions_path.is_file() else 0
    cmd = build_agent_cmd(agent, agent_bin, instruction, session_dir)

    env = dict(os.environ)
    extra_bins = [
        str(RESOURCE / "runtime" / "bin"),
        "/opt/homebrew/bin",
        "/usr/local/bin",
        str(Path.home() / ".local" / "bin"),
        str(Path.home() / "Library" / "pnpm"),
        str(Path.home() / ".bun" / "bin"),
        str(Path(agent_bin).parent),
    ]
    env["PATH"] = os.pathsep.join(extra_bins + [env.get("PATH", "")])
    env.setdefault("PYTHONUTF8", "1")
    env.setdefault("PYTHONIOENCODING", "utf-8")
    env["KLIPORA_RESOURCE_DIR"] = str(RESOURCE)
    env["KLIPORA_SESSION_DIR"] = str(session_dir)
    env["KLIPORA_OUTPUTS_DIR"] = str(outputs_dir)
    env["H3_OUT_DIR"] = str(outputs_dir)
    if req.get("chromePath"):
        env["KLIPORA_CHROME"] = str(req["chromePath"])
    if req.get("ffmpegPath"):
        env["KLIPORA_FFMPEG"] = str(req["ffmpegPath"])

    emit("status", text=f"已連線 {agent}，正在思考與處理中…")

    proc = subprocess.Popen(
        cmd,
        cwd=str(session_dir),
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1,
        start_new_session=True,
    )

    last_result_text = ""
    accumulated_chunks: list[str] = []
    raw_tail: list[str] = []
    applied_actions_mtime = before_actions_mtime
    stop_watcher = threading.Event()
    started_monotonic = time.monotonic()

    def _detect_active_subtool() -> str:
        try:
            out = subprocess.check_output(
                ["ps", "-eo", "ppid,comm,args"],
                text=True,
                stderr=subprocess.DEVNULL,
                timeout=1.5,
            )
            for ln in out.splitlines():
                low = ln.lower()
                if "breezyvoice" in low:
                    return "本機 BreezyVoice 台灣國語語音合成運算中"
                if "qwen_voicedesign" in low or "mlx_audio" in low:
                    return "本機 Qwen3-TTS VoiceDesign 語音運算中"
                if "h3run.py" in low or "colab" in low:
                    return "Google Colab 雲端 GPU 運算中"
                if "papercraft" in low or "playwright" in low:
                    return "Papercraft 3D 紙雕場景渲染中"
                if "hyperframes" in low:
                    return "HyperFrames 動態視覺渲染中"
                if "ffmpeg" in low:
                    return "FFmpeg 影音處理與轉碼中"
                if "worker.py" in low:
                    return "Klipora 本機影像生成引擎執行中"
        except Exception:
            pass
        return ""

    def _watcher_loop():
        nonlocal applied_actions_mtime
        while not stop_watcher.wait(2.0):
            elapsed = int(time.monotonic() - started_monotonic)
            # Live-apply timeline_actions.json as soon as the agent writes it mid-turn
            if actions_path.is_file():
                try:
                    cur_mtime = actions_path.stat().st_mtime_ns
                    if cur_mtime != applied_actions_mtime:
                        actions_obj = json.loads(actions_path.read_text(encoding="utf-8"))
                        if isinstance(actions_obj, dict):
                            applied_actions_mtime = cur_mtime
                            emit("tool", text="偵測到剪輯指令，正在即時同步至剪輯時間軸…")
                            emit("timeline_actions", actions=actions_obj)
                except Exception:
                    pass
            # Emit live heartbeat + active subtool hint every 4s
            if elapsed >= 4 and elapsed % 4 < 2:
                hint = _detect_active_subtool()
                emit("heartbeat", elapsed=elapsed, hint=hint)

    watcher_thread = threading.Thread(target=_watcher_loop, daemon=True)
    watcher_thread.start()

    try:
        assert proc.stdout is not None
        for raw_line in proc.stdout:
            raw_tail.append(raw_line.rstrip("\r\n"))
            if len(raw_tail) > 40:
                raw_tail.pop(0)
            text_chunk, tool_label = parse_stream_line(agent, raw_line)
            if tool_label:
                emit("tool", text=tool_label)
            if text_chunk:
                stripped = text_chunk.strip()
                if stripped and stripped != last_result_text:
                    # Avoid duplicating identical final result block if already streamed
                    if not (accumulated_chunks and stripped == "".join(accumulated_chunks).strip()):
                        accumulated_chunks.append(text_chunk)
                        last_result_text = stripped
                        emit("delta", text=text_chunk)
        rc = proc.wait()
    except KeyboardInterrupt:
        stop_watcher.set()
        proc.terminate()
        emit("error", message="已手動停止本次 AI Agent 任務。")
        return 130
    except Exception as exc:
        stop_watcher.set()
        proc.kill()
        emit("error", message=f"執行 AI Agent 時發生錯誤：{exc}")
        return 1
    finally:
        stop_watcher.set()
        watcher_thread.join(timeout=3.0)

    after_outputs = snapshot_outputs(outputs_dir)
    new_files = sorted(
        p for p, sig in after_outputs.items()
        if p not in before_outputs or before_outputs[p] != sig
    )

    # Also detect any absolute media paths referenced in the reply if they live inside session_dir
    full_reply = "".join(accumulated_chunks).strip()
    if full_reply:
        for cand in re.findall(r"(/[^\s\"'<>|]+?\.(?:png|jpg|jpeg|webp|mp4|mov|wav|mp3))", full_reply, flags=re.IGNORECASE):
            cp = Path(cand)
            if cp.is_file() and str(cp.resolve()) not in new_files:
                try:
                    cp.resolve().relative_to(session_dir)
                    new_files.append(str(cp.resolve()))
                except ValueError:
                    pass

    if new_files:
        emit("deliverables", paths=new_files)

    if actions_path.is_file():
        try:
            after_mtime = actions_path.stat().st_mtime_ns
            if after_mtime != applied_actions_mtime:
                actions_obj = json.loads(actions_path.read_text(encoding="utf-8"))
                if isinstance(actions_obj, dict):
                    applied_actions_mtime = after_mtime
                    emit("timeline_actions", actions=actions_obj)
        except Exception as exc:
            emit("status", text=f"讀取時間軸指令失敗：{exc}")

    if rc != 0 and not full_reply:
        tail_msg = "\n".join(raw_tail[-8:]).strip()
        emit("error", message=f"AI Agent 結束異常（exit={rc}）：\n{tail_msg}" if tail_msg else f"AI Agent 結束異常（exit={rc}）。")
        return rc

    if not full_reply and new_files:
        emit("delta", text=f"已完成創作，共產出 {len(new_files)} 個素材檔案。")
    elif not full_reply:
        emit("delta", text="任務已結束，但 Agent 未回傳文字內容。")

    emit("done", exitCode=rc, deliverables=new_files)
    return 0


if __name__ == "__main__":
    sys.exit(main())
