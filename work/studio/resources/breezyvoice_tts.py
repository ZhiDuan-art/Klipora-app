#!/usr/bin/env python3
"""
Klipora Local BreezyVoice Runner (MediaTek-Research/BreezyVoice)
Zero-shot Taiwanese Mandarin TTS sharing Klipora's 68-voice profile library.
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Optional

APP_SUPPORT = Path.home() / "Library" / "Application Support" / "Klipora"
VENV_DIR = APP_SUPPORT / "breezyvoice-venv"
REPO_DIR = APP_SUPPORT / "breezyvoice-repo"
MODEL_DIR = APP_SUPPORT / "breezyvoice-models" / "BreezyVoice"
G2PW_DIR = APP_SUPPORT / "breezyvoice-models" / "G2PWModel"
USER_PRONUNCIATION_DICT = APP_SUPPORT / "tts_pronunciation_tw.json"
HF_REPO_ID = "MediaTek-Research/BreezyVoice"
GIT_REPO_URL = "https://github.com/mtkresearch/BreezyVoice.git"


def _load_bopomofo_overrides(bundled_dict_path: Optional[str]) -> dict[str, str]:
    """Load bundled Taiwanese Bopomofo overrides + user disable/custom overrides."""
    overrides: dict[str, str] = {}
    candidates = []
    if bundled_dict_path:
        candidates.append(Path(bundled_dict_path))
    candidates.append(Path(__file__).resolve().parent / "taiwan_pronunciation_tw.json")
    for p in candidates:
        if p.is_file():
            try:
                data = json.loads(p.read_text(encoding="utf-8"))
                for entry in data.get("entries", []):
                    bopo = (entry.get("bopomofo") or "").strip()
                    if not bopo:
                        continue
                    for raw_term in entry.get("terms", []):
                        term = (raw_term or "").strip()
                        if len(term) >= 2:
                            overrides[term] = bopo
                break
            except Exception as exc:
                print(f"[breezyvoice] warning: failed to load {p}: {exc}", file=sys.stderr)
    if USER_PRONUNCIATION_DICT.is_file():
        try:
            user_map = json.loads(USER_PRONUNCIATION_DICT.read_text(encoding="utf-8"))
            if isinstance(user_map, dict):
                for raw_k, raw_v in user_map.items():
                    k = str(raw_k).strip()
                    if not k:
                        continue
                    v = str(raw_v).strip()
                    if v == "":
                        # Identity rule protects the disabled span from shorter sub-rule matches
                        overrides[k] = k
                    elif "[:" in v:
                        overrides[k] = v
        except Exception as exc:
            print(f"[breezyvoice] warning: failed to load user overrides: {exc}", file=sys.stderr)
    return overrides


def _apply_bopomofo_overrides_and_g2pw(
    text: str,
    overrides: dict[str, str],
    get_bopomofo_rare,
    g2pw_conv,
) -> str:
    """Single-pass longest-match: matched override spans get forced [:注音], unmatched spans use G2PW."""
    if not text:
        return text
    buckets: dict[str, list[tuple[str, str]]] = {}
    for k, v in overrides.items():
        if k:
            buckets.setdefault(k[0], []).append((k, v))
    for ch in buckets:
        buckets[ch].sort(key=lambda item: (-len(item[0]), item[0]))

    def _annotate_plain(segment: str) -> str:
        if not segment:
            return ""
        if get_bopomofo_rare is not None and g2pw_conv is not None:
            try:
                return get_bopomofo_rare(segment, g2pw_conv)
            except Exception:
                return segment
        return segment

    out: list[str] = []
    plain_buf: list[str] = []
    i = 0
    n = len(text)
    while i < n:
        # Preserve any existing user-supplied [:...] bracket annotations verbatim
        if text[i] == "[" and i + 1 < n and text[i + 1] == ":":
            end_idx = text.find("]", i + 2)
            if end_idx != -1:
                if plain_buf:
                    out.append(_annotate_plain("".join(plain_buf)))
                    plain_buf.clear()
                out.append(text[i : end_idx + 1])
                i = end_idx + 1
                continue
        matched = False
        cands = buckets.get(text[i])
        if cands:
            for term, bopo in cands:
                if text.startswith(term, i):
                    # Do not override if the term already has an explicit user [:...] annotation attached
                    if text.startswith("[:", i + len(term)):
                        continue
                    if plain_buf:
                        out.append(_annotate_plain("".join(plain_buf)))
                        plain_buf.clear()
                    out.append(bopo)
                    i += len(term)
                    matched = True
                    break
        if not matched:
            # If the next char has an attached [:...] annotation, flush plain_buf and copy char+annotation verbatim
            if i + 1 < n and text.startswith("[:", i + 1):
                end_idx = text.find("]", i + 3)
                if end_idx != -1:
                    if plain_buf:
                        out.append(_annotate_plain("".join(plain_buf)))
                        plain_buf.clear()
                    out.append(text[i : end_idx + 1])
                    i = end_idx + 1
                    continue
            plain_buf.append(text[i])
            i += 1
    if plain_buf:
        out.append(_annotate_plain("".join(plain_buf)))
    return "".join(out)


def _visible_len(text: str) -> int:
    import re
    return len(re.sub(r"\[:[^\]]*\]", "", text))


def _split_breezy_clauses(text: str, max_visible_chars: int = 48) -> list[str]:
    """Split long paragraphs into natural clauses (never splitting inside [:...]) to avoid CosyVoice drift."""
    import re
    raw_sentences = [s.strip() for s in re.split(r"(?<=[。！？?!\n])\s*", text) if s.strip()]
    clauses: list[str] = []

    def _tokenize_atomic(seg: str) -> list[str]:
        """Group each character with its optional attached [:...] annotation as an indivisible unit."""
        units: list[str] = []
        i, n = 0, len(seg)
        while i < n:
            if i + 1 < n and seg.startswith("[:", i + 1):
                end_idx = seg.find("]", i + 3)
                if end_idx != -1:
                    units.append(seg[i : end_idx + 1])
                    i = end_idx + 1
                    continue
            units.append(seg[i])
            i += 1
        return units

    def _split_long(seg: str):
        if _visible_len(seg) <= max_visible_chars:
            clauses.append(seg)
            return
        # Find safe interior punctuation split positions outside [:...]
        in_bracket = False
        split_pts: list[int] = []
        for idx, ch in enumerate(seg):
            if ch == "[":
                in_bracket = True
            elif ch == "]":
                in_bracket = False
            elif not in_bracket and ch in "；;，,、：:":
                pos = idx + 1
                if seg[:pos].strip() and seg[pos:].strip():
                    split_pts.append(pos)
        if split_pts:
            target_vis = _visible_len(seg) / 2.0
            best_pos = min(split_pts, key=lambda pos: abs(_visible_len(seg[:pos]) - target_vis))
            left = seg[:best_pos].strip()
            right = seg[best_pos:].strip()
            if left and right:
                _split_long(left)
                _split_long(right)
                return
        # Fallback: hard-cut by atomic char[:...] units so max_visible_chars is always respected
        units = _tokenize_atomic(seg)
        for start in range(0, len(units), max_visible_chars):
            piece = "".join(units[start : start + max_visible_chars]).strip()
            if piece:
                clauses.append(piece)

    for sent in raw_sentences:
        _split_long(sent)
    return clauses or [text]


def emit(obj):
    print(json.dumps(obj, ensure_ascii=False), flush=True)


def dir_size_bytes(path: Path) -> int:
    if not path.exists():
        return 0
    total = 0
    for root, _, files in os.walk(path):
        for fn in files:
            try:
                total += (Path(root) / fn).stat().st_size
            except OSError:
                pass
    return total


def venv_python() -> Path:
    return VENV_DIR / "bin" / "python3"


def is_model_ready() -> bool:
    return (
        (MODEL_DIR / "llm.pt").is_file()
        and (MODEL_DIR / "flow.pt").is_file()
        and (MODEL_DIR / "hift.pt").is_file()
        and (MODEL_DIR / "cosyvoice.yaml").is_file()
    )


def is_repo_ready() -> bool:
    return (REPO_DIR / "single_inference.py").is_file() and (REPO_DIR / "cosyvoice").is_dir()


def is_venv_ready() -> bool:
    return venv_python().is_file()


def cmd_status(_args):
    venv_ok = is_venv_ready()
    repo_ok = is_repo_ready()
    model_ok = is_model_ready()
    disk = dir_size_bytes(MODEL_DIR) + dir_size_bytes(REPO_DIR) + dir_size_bytes(VENV_DIR)
    emit(
        {
            "installed": venv_ok and repo_ok and model_ok,
            "venv_ready": venv_ok,
            "repo_ready": repo_ok,
            "model_ready": model_ok,
            "disk_bytes": disk,
            "repo_id": HF_REPO_ID,
            "model_dir": str(MODEL_DIR),
        }
    )


def find_uv() -> Optional[str]:
    for c in (
        shutil.which("uv"),
        str(Path.home() / ".local" / "bin" / "uv"),
        "/opt/homebrew/bin/uv",
        "/usr/local/bin/uv",
    ):
        if c and os.path.isfile(c) and os.access(c, os.X_OK):
            return c
    return None


def is_venv_python_supported() -> bool:
    vpy = venv_python()
    if not vpy.is_file():
        return False
    try:
        out = subprocess.check_output(
            [str(vpy), "-c", "import sys; print(sys.version_info.major, sys.version_info.minor)"],
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=5,
        ).strip()
        maj, minor = map(int, out.split())
        return maj == 3 and 10 <= minor <= 12
    except Exception:
        return False


def find_suitable_python() -> str:
    candidates = [
        "/opt/homebrew/bin/python3.11",
        "/opt/homebrew/bin/python3.10",
        "/opt/homebrew/bin/python3.12",
        "/opt/homebrew/bin/python3",
        "/usr/local/bin/python3.11",
        "/usr/local/bin/python3.10",
        "/usr/local/bin/python3",
        sys.executable,
    ]
    for c in candidates:
        if c and Path(c).is_file():
            try:
                out = subprocess.check_output(
                    [c, "-c", "import sys; print(sys.version_info.major, sys.version_info.minor)"],
                    stderr=subprocess.DEVNULL,
                ).decode().strip()
                maj, minor = map(int, out.split())
                if maj == 3 and 10 <= minor <= 12:
                    return c
            except Exception:
                continue
    raise RuntimeError("找不到 Python 3.10–3.12（請先安裝 uv 或 Homebrew python@3.11）。")


def cmd_install(_args):
    APP_SUPPORT.mkdir(parents=True, exist_ok=True)
    uv = find_uv()

    # 1. Python venv (auto-rebuild if an old Python 3.9 venv exists)
    if VENV_DIR.exists() and not is_venv_python_supported():
        emit({"stage": "偵測到舊版 Python 3.9 環境，正在重建 Python 3.11 隔離環境…", "progress": 0.06})
        shutil.rmtree(VENV_DIR, ignore_errors=True)

    if not is_venv_ready():
        if uv:
            emit({"stage": "正在透過 uv 建立 BreezyVoice Python 3.11 隔離環境…", "progress": 0.08})
            subprocess.run([uv, "venv", "--python", "3.11", "--seed", str(VENV_DIR)], check=True)
        else:
            py = find_suitable_python()
            emit({"stage": f"正在建立 BreezyVoice 獨立環境 ({Path(py).name})…", "progress": 0.08})
            subprocess.run([py, "-m", "venv", str(VENV_DIR)], check=True)

    vpy = str(venv_python())
    emit({"stage": "正在安裝 PyTorch / ONNX / BreezyVoice 依賴套件…", "progress": 0.18})

    # Apple Silicon compatible dependency set (no CUDA/deepspeed/Linux-only ttsfrd wheel)
    core_pkgs = [
        "torch>=2.3.0,<2.7.0",
        "torchaudio>=2.3.0,<2.7.0",
        "onnxruntime",
        "huggingface_hub",
        "HyperPyYAML",
        "lightning",
        "gdown",
        "matplotlib<3.10",
        "wget",
        "conformer==0.3.2",
        "diffusers>=0.29.0,<0.33.0",
        "hydra-core",
        "omegaconf",
        "inflect",
        "librosa",
        "soundfile",
        "scipy",
        "opencc-python-reimplemented",
        "g2pw",
        "pyarrow",
        "pydantic",
        "rich",
        "openai-whisper",
    ]
    if uv:
        subprocess.run([uv, "pip", "install", "--python", vpy, *core_pkgs], check=True)
        # WeTextProcessing depends on pynini which may lack arm64 wheels; install best-effort
        subprocess.run([uv, "pip", "install", "--python", vpy, "WeTextProcessing"], check=False)
    else:
        subprocess.run([vpy, "-m", "pip", "install", "--upgrade", "pip", "wheel"], check=True)
        subprocess.run([vpy, "-m", "pip", "install", "--prefer-binary", *core_pkgs], check=True)
        subprocess.run([vpy, "-m", "pip", "install", "--prefer-binary", "WeTextProcessing"], check=False)

    # 2. Clone mtkresearch/BreezyVoice
    if not is_repo_ready():
        emit({"stage": "正在下載聯發創新基地 BreezyVoice 推論框架…", "progress": 0.45})
        if REPO_DIR.exists():
            shutil.rmtree(REPO_DIR)
        subprocess.run(
            ["git", "clone", "--depth", "1", "--recursive", GIT_REPO_URL, str(REPO_DIR)],
            check=True,
        )

    # 3. Download HuggingFace weights (MediaTek-Research/BreezyVoice)
    emit({"stage": "正在從 HuggingFace 下載 MediaTek-Research/BreezyVoice 權重 (~2.8 GB)…", "progress": 0.58})
    MODEL_DIR.parent.mkdir(parents=True, exist_ok=True)
    dl_code = f"""
from huggingface_hub import snapshot_download
snapshot_download(
    repo_id={HF_REPO_ID!r},
    local_dir={str(MODEL_DIR)!r},
)
"""
    subprocess.run([vpy, "-c", dl_code], check=True)
    emit({"stage": "BreezyVoice 台灣國語引擎安裝完成！", "progress": 1.0, "ok": True})


def cmd_uninstall(args):
    removed = []
    if MODEL_DIR.exists():
        shutil.rmtree(MODEL_DIR, ignore_errors=True)
        removed.append(str(MODEL_DIR))
    if args.all:
        for d in (REPO_DIR, VENV_DIR):
            if d.exists():
                shutil.rmtree(d, ignore_errors=True)
                removed.append(str(d))
    emit({"ok": True, "removed": removed})


def cmd_synthesize(args):
    if not (is_venv_ready() and is_repo_ready() and is_model_ready()):
        emit({"ok": False, "error": "BreezyVoice 尚未安裝完成，請先於語音工作室或語音模型管理頁下載安裝。"})
        sys.exit(2)

    ref_audio = Path(args.ref_audio).expanduser().resolve()
    if not ref_audio.is_file():
        emit({"ok": False, "error": f"找不到聲音角色參考音檔：{ref_audio}"})
        sys.exit(2)

    out_path = Path(args.output).expanduser().resolve()
    out_path.parent.mkdir(parents=True, exist_ok=True)

    # Re-exec inside breezyvoice-venv so all torch/cosyvoice imports resolve cleanly
    if Path(sys.prefix).resolve() != VENV_DIR.resolve():
        env = os.environ.copy()
        env["PYTORCH_ENABLE_MPS_FALLBACK"] = "1"
        env["HF_HUB_DISABLE_TELEMETRY"] = "1"
        cmd = [
            str(venv_python()),
            str(Path(__file__).resolve()),
            "synthesize",
            "--ref-audio",
            str(ref_audio),
            "--ref-text",
            args.ref_text or "",
            "--text",
            args.text,
            "--output",
            str(out_path),
        ]
        if args.pronunciation_dict:
            cmd += ["--pronunciation-dict", str(args.pronunciation_dict)]
        if args.seed is not None:
            cmd += ["--seed", str(args.seed)]
        os.execve(str(venv_python()), cmd, env)

    # Running inside breezyvoice-venv
    os.environ["PYTORCH_ENABLE_MPS_FALLBACK"] = "1"
    sys.path.insert(0, str(REPO_DIR))
    matcha_dir = REPO_DIR / "third_party" / "Matcha-TTS"
    if matcha_dir.is_dir():
        sys.path.insert(0, str(matcha_dir))

    os.environ["MPLBACKEND"] = "Agg"

    # Install lightweight pure-Python `tn` shim when WeTextProcessing/pynini is unavailable on Apple Silicon
    try:
        import tn.chinese.normalizer  # type: ignore  # noqa: F401
    except Exception:
        import re
        import types

        _DIGITS = {"0": "零", "1": "一", "2": "二", "3": "三", "4": "四", "5": "五", "6": "六", "7": "七", "8": "八", "9": "九"}

        def _zh_num_str(raw: str) -> str:
            if "." in raw:
                int_part, frac_part = raw.split(".", 1)
                return _zh_num_str(int_part) + "點" + "".join(_DIGITS.get(c, c) for c in frac_part)
            if len(raw) == 2 and raw.isdigit():
                a, b = raw[0], raw[1]
                tens = "十" if a == "1" else (_DIGITS[a] + "十")
                return tens + ("" if b == "0" else _DIGITS[b])
            return "".join(_DIGITS.get(c, c) for c in raw)

        class _ZhNormalizer:
            def __init__(self, *a, **kw):
                pass

            def normalize(self, text: str) -> str:
                s = re.sub(r"(\d+(?:\.\d+)?)%", lambda m: "百分之" + _zh_num_str(m.group(1)), text)
                s = re.sub(r"\d+(?:\.\d+)?", lambda m: _zh_num_str(m.group(0)), s)
                return s

        class _EnNormalizer:
            def __init__(self, *a, **kw):
                pass

            def normalize(self, text: str) -> str:
                return text

        tn_mod = types.ModuleType("tn")
        tn_zh = types.ModuleType("tn.chinese")
        tn_zh_norm = types.ModuleType("tn.chinese.normalizer")
        tn_en = types.ModuleType("tn.english")
        tn_en_norm = types.ModuleType("tn.english.normalizer")
        tn_zh_norm.Normalizer = _ZhNormalizer
        tn_en_norm.Normalizer = _EnNormalizer
        sys.modules["tn"] = tn_mod
        sys.modules["tn.chinese"] = tn_zh
        sys.modules["tn.chinese.normalizer"] = tn_zh_norm
        sys.modules["tn.english"] = tn_en
        sys.modules["tn.english.normalizer"] = tn_en_norm

    import inspect
    import torch
    import torchaudio
    from cosyvoice.utils.file_utils import load_wav

    if args.seed is not None:
        torch.manual_seed(int(args.seed))

    emit({"stage": "正在載入 MediaTek BreezyVoice 模型與台灣國語注音引擎…", "progress": 0.25})
    # mtkresearch/BreezyVoice defines CustomCosyVoice + get_bopomofo_rare in single_inference.py
    get_bopomofo_rare = None
    g2pw_conv = None
    try:
        from single_inference import CustomCosyVoice, get_bopomofo_rare as _gbr
        # Keep CPU fallback threads moderate (4) so MacBook stays cool while MPS GPU handles heavy inference
        torch.set_num_threads(min(4, max(2, (os.cpu_count() or 4) // 2)))
        cosyvoice = CustomCosyVoice(str(MODEL_DIR))
        # Prefer Apple Silicon MPS GPU over CPU for llm / flow / hift
        if torch.backends.mps.is_available() and hasattr(cosyvoice, "model"):
            try:
                mps_dev = torch.device("mps")
                cosyvoice.model.device = mps_dev
                cosyvoice.model.llm.to(mps_dev)
                cosyvoice.model.flow.to(mps_dev)
                cosyvoice.model.hift.to(mps_dev)
            except Exception as mps_exc:
                print(f"[breezyvoice] warning: MPS GPU move failed ({mps_exc}); staying on CPU", file=sys.stderr)
        get_bopomofo_rare = _gbr
        if G2PW_DIR.is_dir():
            try:
                from g2pw import G2PWConverter
                g2pw_conv = G2PWConverter(model_dir=str(G2PW_DIR), use_cuda=False)
            except Exception as g2pw_exc:
                print(f"[breezyvoice] warning: G2PW init failed ({g2pw_exc}); using curated dictionary only", file=sys.stderr)
                g2pw_conv = None
        else:
            print(f"[breezyvoice] info: G2PWModel not installed at {G2PW_DIR}; using curated Taiwanese bopomofo overrides", file=sys.stderr)
    except Exception:
        from cosyvoice.cli.cosyvoice import CosyVoice
        cosyvoice = CosyVoice(str(MODEL_DIR))

    # Load full reference audio at 16 kHz mono so it matches ref_text 1:1 (truncating audio without truncating ref_text causes LLM hallucination/stretching)
    prompt_speech_16k = load_wav(str(ref_audio), 16000)
    prompt_text = (args.ref_text or "").strip()

    # If reference transcript is empty, transcribe quickly with bundled whisper so zero-shot aligns cleanly
    if not prompt_text:
        try:
            import whisper
            emit({"stage": "正在辨識參考音檔逐字稿…", "progress": 0.40})
            wmodel = whisper.load_model("base")
            wres = wmodel.transcribe(str(ref_audio), language="zh")
            prompt_text = (wres.get("text") or "").strip()
        except Exception:
            prompt_text = ""

    emit({"stage": "正在以台灣國語注音標註與聲紋合成語音…", "progress": 0.55})
    target_text = args.text.strip()
    bopo_overrides = _load_bopomofo_overrides(getattr(args, "pronunciation_dict", None))

    # Apply normalization on plain text first (avoiding upstream bracket-splitting truncation),
    # then apply forced Taiwanese bopomofo overrides + G2PW only on target_text (keeping prompt_text faithful to ref_audio).
    use_no_normalize = False
    if prompt_text and hasattr(cosyvoice, "inference_zero_shot_no_normalize"):
        try:
            if hasattr(cosyvoice.frontend, "text_normalize_new"):
                norm_prompt = cosyvoice.frontend.text_normalize_new(prompt_text, split=False)
                # Normalize target plain text only when it has no pre-existing [:...] brackets
                if "[:" not in target_text:
                    norm_target = cosyvoice.frontend.text_normalize_new(target_text, split=False)
                else:
                    norm_target = target_text
            else:
                norm_prompt = prompt_text
                norm_target = target_text
            if get_bopomofo_rare is not None and g2pw_conv is not None:
                norm_prompt = get_bopomofo_rare(norm_prompt, g2pw_conv)
            norm_target = _apply_bopomofo_overrides_and_g2pw(norm_target, bopo_overrides, get_bopomofo_rare, g2pw_conv)
            prompt_text = norm_prompt
            target_text = norm_target
            use_no_normalize = True
        except Exception as norm_exc:
            print(f"[breezyvoice] warning: normalize/override failed ({norm_exc}); falling back", file=sys.stderr)
            use_no_normalize = False

    sr = getattr(cosyvoice, "sample_rate", 22050)
    clauses = _split_breezy_clauses(target_text, max_visible_chars=48)
    clause_wavs = []

    def _trim_and_fade(w: torch.Tensor, sample_rate: int) -> torch.Tensor:
        abs_w = w.abs().max(dim=0).values
        nz = torch.nonzero(abs_w > 0.008, as_tuple=False).flatten()
        if nz.numel() > 0:
            pad = int(sample_rate * 0.03)
            s0 = max(0, int(nz[0].item()) - pad)
            s1 = min(int(w.shape[1]), int(nz[-1].item()) + pad)
            if s1 - s0 > int(sample_rate * 0.12):
                w = w[:, s0:s1]
        fade_len = min(int(sample_rate * 0.005), w.shape[1] // 4)
        if fade_len > 1:
            ramp = torch.linspace(0.0, 1.0, fade_len, dtype=w.dtype, device=w.device)
            w = w.clone()
            w[:, :fade_len] *= ramp
            w[:, -fade_len:] *= ramp.flip(0)
        return w

    for idx, clause in enumerate(clauses):
        if len(clauses) > 1:
            prog = 0.55 + 0.40 * (idx / max(1, len(clauses)))
            emit({"stage": f"正在合成第 {idx + 1}/{len(clauses)} 句台灣國語語音…", "progress": round(prog, 2)})
        sub_chunks = []
        if prompt_text:
            fn = cosyvoice.inference_zero_shot_no_normalize if use_no_normalize else cosyvoice.inference_zero_shot
            sig = inspect.signature(fn)
            if "stream" in sig.parameters:
                res = fn(clause, prompt_text, prompt_speech_16k, stream=False)
            else:
                res = fn(clause, prompt_text, prompt_speech_16k)
        else:
            fn = cosyvoice.inference_cross_lingual
            sig = inspect.signature(fn)
            if "stream" in sig.parameters:
                res = fn(clause, prompt_speech_16k, stream=False)
            else:
                res = fn(clause, prompt_speech_16k)

        if isinstance(res, dict):
            if "tts_speech" in res:
                sub_chunks.append(res["tts_speech"])
        else:
            for item in res:
                if isinstance(item, dict) and "tts_speech" in item:
                    sub_chunks.append(item["tts_speech"])

        if sub_chunks:
            cw = torch.cat(sub_chunks, dim=1) if len(sub_chunks) > 1 else sub_chunks[0]
            clause_wavs.append(_trim_and_fade(cw.cpu(), sr))

    if not clause_wavs:
        emit({"ok": False, "error": "BreezyVoice 未產生音訊輸出。"})
        sys.exit(1)

    if len(clause_wavs) == 1:
        wav = clause_wavs[0]
    else:
        gap = torch.zeros((clause_wavs[0].shape[0], int(sr * 0.09)), dtype=clause_wavs[0].dtype)
        joined = []
        for i, cw in enumerate(clause_wavs):
            if i > 0:
                joined.append(gap)
            joined.append(cw)
        wav = torch.cat(joined, dim=1)

    torchaudio.save(str(out_path), wav.cpu(), sr)
    duration = float(wav.shape[1]) / float(sr)
    emit({"ok": True, "output": str(out_path), "duration": round(duration, 3), "sample_rate": sr})


def main():
    parser = argparse.ArgumentParser(description="Klipora BreezyVoice Local TTS Runner")
    sub = parser.add_subparsers(dest="cmd", required=True)

    sub.add_parser("status")
    sub.add_parser("install")
    p_un = sub.add_parser("uninstall")
    p_un.add_argument("--all", action="store_true")

    p_syn = sub.add_parser("synthesize")
    p_syn.add_argument("--ref-audio", required=True)
    p_syn.add_argument("--ref-text", default="")
    p_syn.add_argument("--text", required=True)
    p_syn.add_argument("--output", required=True)
    p_syn.add_argument("--pronunciation-dict", default=None)
    p_syn.add_argument("--seed", type=int, default=None)

    args = parser.parse_args()
    try:
        if args.cmd == "status":
            cmd_status(args)
        elif args.cmd == "install":
            cmd_install(args)
        elif args.cmd == "uninstall":
            cmd_uninstall(args)
        elif args.cmd == "synthesize":
            cmd_synthesize(args)
    except Exception as exc:
        emit({"ok": False, "error": str(exc)})
        sys.exit(1)


if __name__ == "__main__":
    main()
