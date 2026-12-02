# -*- coding: utf-8 -*-
"""Local side of the h3-multimodal-colab skill: sends one batch (images / videos / extensions / TTS) to a Colab GPU,
watches it, brings the files back and releases the GPU.

  python h3run.py check                          tools, login, compute units
  python h3run.py run job/manifest.json [--gpu L4] [--keep] [--session NAME] [--max-minutes 120]
  python h3run.py sessions                       runtimes still alive on your account (they cost units)
  python h3run.py stop --session NAME            release one runtime
  python h3run.py stop --all                     release every runtime this skill started

The batch is run in the background on the VM (start.py) and polled with short `colab exec` calls (status.py):
a long-lived exec can drop its websocket; short ones do not. Results land in <manifest folder>/out/.
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
SKILL = HERE.parent
REMOTE = SKILL / "remote"
GPUS = ("L4", "G4", "A100", "H100")   # colab-cli turns an unknown name into A100 without a word: only these pass
TYPES = ("image", "video", "tts")
PREFIX = "h3skill-"
ENV = dict(os.environ, PYTHONIOENCODING="utf-8", PYTHONUTF8="1")


def colab_exe():
    for c in (shutil.which("colab"), Path.home() / ".local" / "bin" / "colab.exe", Path.home() / ".local" / "bin" / "colab"):
        if c and Path(c).exists():
            return str(c)
    sys.exit("找不到 colab 指令：請先執行安裝（install/install.ps1 或 install/install.sh）")


def colab(*args, timeout=600, check=True):
    """check=False: a call that hangs (colab-cli's websocket sometimes stalls) returns "" instead of raising."""
    try:
        # stdin closed: a backgrounded `colab exec` that inherits an open stdin can sit waiting on it
        p = subprocess.run([colab_exe(), *map(str, args)], capture_output=True, text=True, encoding="utf-8",
                           errors="replace", env=ENV, timeout=timeout, stdin=subprocess.DEVNULL)
    except subprocess.TimeoutExpired:
        if check:
            raise RuntimeError(f"colab {' '.join(map(str, args))} 超過 {timeout} 秒沒有回應")
        return ""
    out = (p.stdout or "") + (p.stderr or "")
    if check and p.returncode != 0:
        raise RuntimeError(f"colab {' '.join(map(str, args))} 失敗（{p.returncode}）：\n{out[-2000:]}")
    return out


def token_ok():
    return (Path.home() / ".config" / "colab-cli" / "token.json").is_file()


def usage():
    out = colab("usage", timeout=120, check=False)
    m = re.search(r"([\d.]+)\s*(?:compute units|運算單元|units)", out, re.I)
    return (float(m.group(1)) if m else None), out.strip()


def sessions():
    out = colab("sessions", timeout=120, check=False)
    return re.findall(rf"({PREFIX}[\w-]+)", out), out.strip()


# ---------------------------------------------------------------- keep-alive (the GPU waits for the next batch)
KEEP = Path.home() / ".config" / "h3skill" / "keep"


def keep_file(session):
    return KEEP / f"{session}.json"


def set_keep(session, expires, pid=None):
    """expires = epoch seconds, or None while a batch is running (the watchdog never stops a busy GPU)."""
    KEEP.mkdir(parents=True, exist_ok=True)
    kf = keep_file(session)
    old = {}
    if kf.exists():
        try:
            old = json.loads(kf.read_text(encoding="utf-8"))
        except Exception:
            old = {}
    payload = json.dumps({"session": session, "expires": expires,
                          "watchdog_pid": pid or old.get("watchdog_pid")})
    tmp = kf.with_suffix(f".tmp.{os.getpid()}")
    tmp.write_text(payload, encoding="utf-8")
    os.replace(tmp, kf)


def drop_keep(session):
    keep_file(session).unlink(missing_ok=True)


def pid_alive(pid):
    if not pid:
        return False
    if os.name == "nt":
        out = subprocess.run(["tasklist", "/FI", f"PID eq {pid}", "/NH"], capture_output=True, text=True).stdout
        return str(pid) in out
    try:
        os.kill(pid, 0)
        return True
    except OSError:
        return False


def start_watchdog(session):
    """A detached local process that releases the GPU when the keep time runs out, even after the agent's turn
    (or the whole chat) has ended. One per session."""
    info = json.loads(keep_file(session).read_text(encoding="utf-8"))
    if pid_alive(info.get("watchdog_pid")):
        return
    kw = dict(stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, close_fds=True)
    if os.name == "nt":
        kw["creationflags"] = 0x00000008 | 0x00000200  # DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP
    else:
        kw["start_new_session"] = True
    p = subprocess.Popen([sys.executable, str(Path(__file__).resolve()), "_watchdog", "--session", session], env=ENV, **kw)
    set_keep(session, info.get("expires"), p.pid)


def watchdog(session):
    log = KEEP / f"{session}.log"

    def say(msg):
        with log.open("a", encoding="utf-8") as f:
            f.write(time.strftime("%m-%d %H:%M:%S ") + msg + "\n")

    say("watchdog started")
    while True:
        time.sleep(30)
        if not keep_file(session).exists():
            say("keep file removed (stopped by hand): exit")
            return
        info = json.loads(keep_file(session).read_text(encoding="utf-8"))
        if info.get("expires") is None or time.time() < info["expires"]:
            continue
        st = poll(session)
        if st and st.get("alive"):  # a batch started meanwhile: wait for it
            say("time is up but a batch is running: wait")
            continue
        say("time is up: releasing the GPU")
        colab("stop", "-s", session, timeout=300, check=False)
        drop_keep(session)
        say("released")
        return


# ---------------------------------------------------------------- manifest
def load_manifest(path):
    path = Path(path).resolve()
    m = json.loads(path.read_text(encoding="utf-8"))
    base = path.parent
    jobs, seen, problems = m.get("jobs") or [], set(), []
    if not jobs:
        problems.append("jobs 是空的")
    for j in jobs:
        jid = str(j.get("id", ""))
        if not re.fullmatch(r"[A-Za-z0-9_-]{1,60}", jid):
            problems.append(f"id 只能用英數、- 和 _：{jid!r}")
        if jid in seen:
            problems.append(f"id 重複：{jid}")
        if j.get("type") not in TYPES:
            problems.append(f"{jid}：type 要是 {TYPES}")
        if not str(j.get("prompt", "")).strip():
            problems.append(f"{jid}：沒有 prompt")
        files = list(j.get("inputs", [])) + list(j.get("voices", [])) + [j[k] for k in ("first", "last") if j.get(k)]
        if j.get("extend") and j["extend"] not in seen and not str(j["extend"]).startswith("@"):
            files.append(j["extend"])  # not an earlier job in this batch: a video file the user gave
        for f in files:
            if str(f).startswith("@"):  # an earlier job's output in this batch
                if f[1:] not in seen:
                    problems.append(f"{jid}：{f} 要指向排在它前面的 job")
                continue
            if not (base / f).is_file():
                problems.append(f"{jid}：找不到輸入檔 {f}（路徑相對於 manifest 所在資料夾）")
        if "video_model" in j:
            if j.get("type") != "video" or j["video_model"] not in ("prism", "upd5", "eros_max"):
                problems.append(f"{jid}：video_model 只適用於影片，接受 prism、upd5 或 eros_max")
            if j["video_model"] in ("upd5", "eros_max") and j.get("fast") is False:
                problems.append(f"{jid}：{j['video_model'].upper()} 固定使用 8 步，請省略 fast 或使用 true")
        if j.get("type") == "video" and j.get("extend") and j.get("mode", "ref") != "ref":
            problems.append(f"{jid}：延伸只能用 ref 模式")
        if j.get("type") == "image" and len(j.get("inputs", [])) > 8:
            problems.append(f"{jid}：圖片編輯最多 8 張")
        if j.get("type") == "tts" and len(j.get("voices", [])) > 3:
            problems.append(f"{jid}：TTS 最多 3 條參考聲音")
        if j.get("type") in ("video", "tts") and not 2 <= float(j.get("seconds", 10)) <= 15:
            problems.append(f"{jid}：seconds 要在 2–15 之間")
        seen.add(jid)
    if problems:
        sys.exit("manifest 有問題，沒有開機：\n- " + "\n- ".join(problems))
    return m, base


# ---------------------------------------------------------------- run
def remote_exec(session, code, timeout=20, tries=3):
    """A short `colab exec`; a stalled one is retried (the code is idempotent)."""
    with tempfile.NamedTemporaryFile("w", suffix=".py", delete=False, encoding="utf-8") as f:
        f.write(code.rstrip("\n") + "\nprint('H3EXEC_OK')\n")  # proof it ran: some code prints nothing
    try:
        for k in range(tries):
            out = colab("exec", "-s", session, "-f", f.name, "--timeout", timeout, timeout=timeout + 30, check=False)
            if "H3EXEC_OK" in out:
                return out.replace("H3EXEC_OK", "").strip()
            print(f"…exec 沒有回應，重試（{k + 1}/{tries}）", flush=True)
        raise RuntimeError("colab exec 連續沒有回應")
    finally:
        os.unlink(f.name)


def _download_json_status(session, timeout=15):
    """Fast non-blocking status read via Colab file API (never blocks on busy GPU kernel websocket)."""
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "status.json"
        colab("download", "-s", session, "/content/h3job/status.json", path, timeout=timeout, check=False)
        if path.is_file():
            try:
                data = json.loads(path.read_text(encoding="utf-8"))
                if isinstance(data, dict):
                    return data
            except (OSError, ValueError):
                pass
    return None


def _download_comfy_tail(session, timeout=12):
    """Best-effort fast read of last meaningful line from /content/comfyui.log."""
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "comfyui.log"
        colab("download", "-s", session, "/content/comfyui.log", path, timeout=timeout, check=False)
        if path.is_file():
            try:
                lines = [ln.strip() for ln in path.read_text(encoding="utf-8", errors="replace").splitlines() if ln.strip()]
                for ln in reversed(lines[-40:]):
                    if any(k in ln for k in ("Prompt executed", "got prompt", "it/s", "s/it", "100%", "ERROR", "Error")):
                        return ln[-180:]
                return lines[-1][-180:] if lines else None
            except OSError:
                pass
    return None


def poll(session, *, allow_exec_fallback=False):
    # 1. Prefer fast HTTP file download of status.json (~1s) instead of blocking on busy Jupyter exec websocket.
    data = _download_json_status(session, timeout=15)
    if data is not None:
        return data
    # 2. Only fall back to short colab exec when download failed or explicitly checking stalled remote worker.
    if allow_exec_fallback:
        out = colab("exec", "-s", session, "-f", REMOTE / "status.py", "--timeout", 20, timeout=35, check=False)
        m = re.search(r"H3STATUS (\{.*\})", out)
        if m:
            try:
                return json.loads(m.group(1))
            except ValueError:
                pass
    return None



def skip_finished(m, out_dir, force):
    """Resume: a job whose file is already in out_dir is not made again; later jobs that point at it with @id
    get that local file instead (it is uploaded like any other input)."""
    if force:
        return m
    done = {}
    for j in m["jobs"]:
        hit = sorted(out_dir.glob(f"{j['id']}.*"))
        hit = [h for h in hit if h.suffix in (".png", ".jpg", ".webp", ".mp4", ".wav", ".flac")]
        if hit:
            done[j["id"]] = str(hit[0].resolve())
    if not done:
        return m
    print(f"⏭️ 已經做好、這次跳過：{', '.join(done)}（要重做加 --force）", flush=True)
    swap = lambda v: done.get(v[1:], v) if isinstance(v, str) and v.startswith("@") else v
    jobs = []
    for j in m["jobs"]:
        if j["id"] in done:
            continue
        j = dict(j)
        for k in ("inputs", "voices"):
            if k in j:
                j[k] = [swap(v) for v in j[k]]
        for k in ("first", "last", "extend"):
            if k in j:
                j[k] = swap(j[k])
        jobs.append(j)
    if not jobs:
        sys.exit("這一批全部都做好了（out/ 裡都有檔案）。要重做加 --force")
    return dict(m, jobs=jobs)


DEFAULT_RES = {"L4": "480P", "G4": "720P", "A100": "720P", "H100": "720P"}  # the creator: G4 means 720P by default


def spec_summary(m, gpu):
    vids = [j for j in m["jobs"] if j["type"] == "video"]
    secs = sum(float(j.get("seconds", 10)) for j in vids)
    shapes = sorted({j.get("aspect", "auto") for j in vids})
    res = sorted({j.get("resolution") for j in vids})
    kinds = {t: sum(1 for j in m["jobs"] if j["type"] == t) for t in TYPES}
    est = ""
    if gpu == "L4":  # measured 2026-11-04: a 5 s 480P Ref2VA clip took 160 s on L4 (720P has 2.25x the pixels)
        per = {"480P": 32, "720P": 72}
        est = f"；L4 估計影片約 {sum(per.get(j.get('resolution'), 72) * float(j.get('seconds', 10)) for j in vids) / 60:.0f} 分鐘（不含開機與下載模型）"
    return (f"圖片 {kinds['image']}、影片 {kinds['video']}（共 {secs:g} 秒，解析度 {'/'.join(res) or '-'}，"
            f"比例 {'/'.join(shapes) or '-'}）、配音 {kinds['tts']}，GPU {gpu}{est}")


def colab_new_with_retry(session, gpu, max_attempts=4):
    """Create a Colab GPU runtime with automatic backoff retry on transient 503/502/504 capacity errors."""
    waits = (15, 25, 35)
    transient_markers = (
        "service unavailable",
        "503",
        "502",
        "bad gateway",
        "504",
        "gateway timeout",
        "too many requests",
        "429",
        "temporarily unavailable",
        "connection reset",
    )
    last_err = None
    for attempt in range(1, max_attempts + 1):
        try:
            colab("new", "-s", session, "--gpu", gpu, timeout=900)
            return
        except RuntimeError as exc:
            last_err = exc
            msg = str(exc)
            low = msg.lower()
            if "toomanyassignmentserror" in low or " 412" in low or "precondition failed" in low:
                raise RuntimeError(
                    f"Google Colab 帳號上已開啟過多執行中的 GPU 機器（HTTP 412），無法再開新的 {gpu}。"
                    "請先等待其他 Colab 任務結束，或關閉未使用的工作階段後再試。"
                ) from exc
            is_transient = any(marker in low for marker in transient_markers)
            if not is_transient:
                raise
            if attempt < max_attempts:
                wait_sec = waits[min(attempt - 1, len(waits) - 1)]
                print(
                    f"⏳ Google Colab 目前沒有空閒的 {gpu}（Service Unavailable），"
                    f"{wait_sec} 秒後自動重試（第 {attempt + 1}/{max_attempts} 次）…",
                    flush=True,
                )
                time.sleep(wait_sec)
            else:
                raise RuntimeError(
                    f"Google Colab 目前暫時沒有可用的 {gpu} 機器（已自動重試 {max_attempts} 次，皆回傳 Service Unavailable）。\n"
                    f"建議改選其他 GPU（L4 / G4 / A100）、確認帳號沒有其他閒置 Colab 機器佔用額度，或幾分鐘後再試。"
                ) from exc
    if last_err:
        raise last_err


def run(args):
    import hashlib
    m, base = load_manifest(args.manifest)
    explicit_out = getattr(args, "out_dir", None) or os.environ.get("H3_OUT_DIR") or os.environ.get("KLIPORA_OUTPUTS_DIR")
    if explicit_out:
        resolved_out = Path(explicit_out).expanduser().resolve()
        # Keep worker.py's per-job staging (<base>/out) intact; for shared daily folders
        # (e.g. Jobs/YYYY-MM-DD), isolate each manifest into a deterministic subfolder so
        # two requests reusing job IDs like "shot1" never collide or skip each other while
        # resuming the same manifest still works cleanly.
        if resolved_out == (base / "out").resolve():
            out_dir = resolved_out
        else:
            manifest_key = hashlib.sha1(str(Path(args.manifest).expanduser().resolve()).encode("utf-8")).hexdigest()[:8]
            out_dir = resolved_out / f"colab-{manifest_key}"
    else:
        out_dir = base / "out"
    out_dir.mkdir(parents=True, exist_ok=True)
    m = skip_finished(m, out_dir, args.force)
    gpu = (args.gpu or m.get("gpu") or "L4").upper()
    if gpu not in GPUS:
        sys.exit(f"GPU 只接受 {GPUS}（打錯字 colab 會默默開成 A100）")
    for j in m["jobs"]:  # resolution not given: the GPU's default (L4 480P, G4 720P)
        if j["type"] == "video" and not j.get("resolution"):
            j["resolution"] = DEFAULT_RES[gpu]
    if args.with_pictures:
        m["install_pictures"] = True
    if sum(1 for j in m["jobs"] if j["type"] == "video") >= 2 and not args.confirmed:
        print("📋 這批：" + spec_summary(m, gpu))
        sys.exit("兩支以上的影片要先跟使用者確認規格（解析度、直式或橫式、秒數），確認後再加 --confirmed 送出。")
    print("📋 這批：" + spec_summary(m, gpu), flush=True)
    if not token_ok():
        sys.exit("還沒登入 Colab：先跑 python colab_login.py url，照指示登入")
    units, _ = usage()
    print(f"💳 剩餘運算單元：{units if units is not None else '（讀不到，請看 colab usage）'}", flush=True)
    if units is not None and units < 5:
        sys.exit("運算單元不到 5，先不開機（G4 每小時約 11、L4 約 1.5）")
    session, created = args.session, False
    alive, raw_sessions = sessions()
    if not session and getattr(args, "reuse", False) and alive:
        matched = None
        for cand in alive:
            for line in raw_sessions.splitlines():
                if cand in line and f"Hardware: {gpu}" in line:
                    matched = cand
                    break
            if matched:
                break
        if matched is None and "Hardware:" not in raw_sessions:
            matched = alive[0]
        if matched:
            session = matched
    if not session or session not in alive:
        session = session or f"{PREFIX}{time.strftime('%m%d-%H%M%S')}"
        print(f"🚀 開一台 {gpu}：{session}", flush=True)
        colab_new_with_retry(session, gpu)
        created = True
    else:
        print(f"♻️ 沿用還開著的 {session}（模型已經在上面，可以省下安裝和下載）", flush=True)
    t0 = time.time()
    results = {"session": session, "gpu": gpu, "jobs": {}}
    set_keep(session, None)  # busy: an earlier batch's watchdog must not stop this one
    finished = False
    try:
        remote_exec(session, "import os\nos.makedirs('/content/h3job/inputs', exist_ok=True)\nprint('ok')")
        for f in ("remote_job.py",):
            colab("upload", "-s", session, REMOTE / f, f"/content/h3job/{f}")
        colab("upload", "-s", session, SKILL / "workflows" / "h3_tts32_api.json", "/content/h3job/h3_tts32_api.json")
        manifest_tmp = Path(tempfile.gettempdir()) / f"{session}_manifest.json"
        try:
            manifest_tmp.write_text(json.dumps(m, ensure_ascii=False, indent=1), encoding="utf-8")
            colab("upload", "-s", session, manifest_tmp, "/content/h3job/manifest.json")
        finally:
            manifest_tmp.unlink(missing_ok=True)
        files = {f for j in m["jobs"] for f in list(j.get("inputs", [])) + list(j.get("voices", []))
                 + [j[k] for k in ("first", "last", "extend") if j.get(k) and (base / j[k]).is_file()]}
        files = {f for f in files if not str(f).startswith("@")}
        dirs = sorted({str(Path(f).parent).replace("\\", "/") for f in files} - {"."})
        if dirs:
            remote_exec(session, "import os\n" + "".join(f"os.makedirs('/content/h3job/inputs/{d}', exist_ok=True)\n" for d in dirs))
        for f in sorted(files):
            print(f"⬆️ {f}", flush=True)
            colab("upload", "-s", session, base / f, "/content/h3job/inputs/" + f.replace("\\", "/"), timeout=900)
        print(remote_exec(session, (REMOTE / "start.py").read_text(encoding="utf-8")).strip()[-300:], flush=True)
        got, last_line, last_log_tail, last_comfy_line, misses = set(), "", "", "", 0
        last_progress_ts = time.time()
        while True:
            time.sleep(15)
            if time.time() - t0 > args.max_minutes * 60:
                raise RuntimeError(f"超過 {args.max_minutes} 分鐘上限，先停下來保護點數")
            stale_secs = time.time() - last_progress_ts
            st = poll(session, allow_exec_fallback=(misses >= 2 or stale_secs >= 180))
            if not st:
                misses += 1
                print(f"…（這次沒讀到進度，15 秒後重試；連續 {misses} 次）", flush=True)
                if misses >= 20:
                    raise RuntimeError("連續 20 次讀不到遠端進度，先停下來保護點數")
                continue
            misses = 0
            stable_state = f"{st.get('stage')} · " + " ".join(
                f"{k}:{v['status']}" for k, v in st.get("jobs", {}).items())
            line = f"[{(time.time() - t0) / 60:4.1f} 分] {stable_state}"
            log_lines = st.get("log", [])[-2:]
            log_tail = "\n".join(log_lines)
            if stable_state != last_line or log_tail != last_log_tail:
                print(line, flush=True)
                for l in log_lines:
                    print("    " + l, flush=True)
                last_line = stable_state
                last_log_tail = log_tail
                last_progress_ts = time.time()
            elif time.time() - last_progress_ts >= 45:
                # Heartbeat with fast non-blocking comfyui.log tail so UI never looks frozen during heavy GPU inference.
                comfy_tail = _download_comfy_tail(session, timeout=12)
                if comfy_tail and comfy_tail != last_comfy_line:
                    print(f"[{(time.time() - t0) / 60:4.1f} 分] {st.get('stage')} · {comfy_tail}", flush=True)
                    last_comfy_line = comfy_tail
                else:
                    print(f"[{(time.time() - t0) / 60:4.1f} 分] {st.get('stage')}（進行中）", flush=True)
                last_progress_ts = time.time()
            for jid, v in st.get("jobs", {}).items():
                if v.get("status") == "done" and jid not in got:
                    dst = out_dir / v["file"]
                    colab("download", "-s", session, f"/content/h3job/out/{v['file']}", dst, timeout=1200, check=False)
                    if dst.is_file() and dst.stat().st_size == v.get("bytes", dst.stat().st_size):
                        got.add(jid)
                        print(f"⬇️ {dst}", flush=True)
                    else:
                        print(f"…{jid} 下載沒成功，下一輪再抓", flush=True)
                results["jobs"][jid] = dict(v, local=str(out_dir / v["file"]) if v.get("file") else None)
            if st.get("done"):
                for _ in range(3):  # anything whose download failed during the run gets two more tries
                    missing = [k for k, v in st.get("jobs", {}).items() if v.get("status") == "done" and k not in got]
                    for jid in missing:
                        v = st["jobs"][jid]
                        f = v["file"]
                        dst = out_dir / f
                        colab("download", "-s", session, f"/content/h3job/out/{f}", dst, timeout=1200, check=False)
                        expected_bytes = v.get("bytes")
                        if dst.is_file() and dst.stat().st_size > 0 and (not expected_bytes or dst.stat().st_size == expected_bytes):
                            got.add(jid)
                            print(f"⬇️ {dst}", flush=True)
                    if not missing:
                        break
                for jid, v in st.get("jobs", {}).items():
                    if v.get("status") == "done" and jid not in got:
                        results["jobs"][jid] = dict(v, status="error", error="檔案下載未完成或大小不符")
                results.update(stage=st.get("stage"), error=st.get("error"))
                finished = True
                break
    finally:
        results["minutes"] = round((time.time() - t0) / 60, 1)
        try:
            (out_dir / "results.json").write_text(json.dumps(results, ensure_ascii=False, indent=1), encoding="utf-8")
        except Exception as write_exc:
            print(f"⚠️ 寫入 results.json 失敗：{write_exc}", flush=True)
        if args.stop_after or not finished or args.idle_minutes <= 0:
            # an interrupted run is never left running: nobody knows what state that GPU is in
            print(f"🛑 釋放 GPU：{session}", flush=True)
            colab("stop", "-s", session, timeout=300, check=False)
            drop_keep(session)
        else:
            set_keep(session, time.time() + args.idle_minutes * 60)
            start_watchdog(session)
            print(f"⏸️ GPU 先留著：{session}（模型都在上面，下一批不用重新下載）", flush=True)
            print(f"   👉 請問使用者要不要保留。沒有回答的話 {args.idle_minutes:g} 分鐘後自動關閉"
                  f"（L4 一小時約 1.5 點，G4 約 11 點）。", flush=True)
            print(f"   接著做：python h3run.py run <manifest> --session {session}", flush=True)
            print(f"   多留一下：python h3run.py keep --session {session} --minutes 60", flush=True)
            print(f"   現在關掉：python h3run.py stop --session {session}", flush=True)
        left = [n for n in sessions()[0] if not keep_file(n).exists()]
        if left:
            print(f"⚠️ 帳號上還有其他開著的 runtime：{left}（會持續扣點，不用就 python h3run.py stop --all）", flush=True)
    bad = {k: v for k, v in results["jobs"].items() if v.get("status") != "done"}
    print(f"✅ 完成 {len(results['jobs']) - len(bad)}/{len(m['jobs'])}，共 {results['minutes']} 分鐘 → {out_dir}", flush=True)
    if bad or results.get("error"):
        print("❌ " + json.dumps({k: v.get("error") for k, v in bad.items()} or results.get("error"), ensure_ascii=False)[:1500])
        sys.exit(2)


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("check")
    r = sub.add_parser("run")
    r.add_argument("manifest")
    r.add_argument("--gpu")
    r.add_argument("--session")
    r.add_argument("--idle-minutes", type=float, default=15,
                   help="做完先留著 GPU 等下一批，幾分鐘沒有新工作就自動關（預設 15；0＝做完馬上關）")
    r.add_argument("--stop-after", action="store_true", help="做完馬上釋放 GPU")
    r.add_argument("--reuse", action="store_true", help="若已有同款 GPU 的保留熱機，直接沿用")
    r.add_argument("--max-minutes", type=float, default=120)
    r.add_argument("--force", action="store_true", help="out/ 裡已經有的也重做")
    r.add_argument("--with-pictures", action="store_true", help="這次開機也下載生圖模型（約多 10 GB）")
    r.add_argument("--confirmed", action="store_true", help="使用者已經確認過規格（兩支以上影片必填）")
    r.add_argument("--out-dir", dest="out_dir", default=None, help="指定成品輸出目錄（未指定時優先讀 H3_OUT_DIR / KLIPORA_OUTPUTS_DIR，否則為 manifest 同層 out/）")
    sub.add_parser("sessions")
    k = sub.add_parser("keep")
    k.add_argument("--session", required=True)
    k.add_argument("--minutes", type=float, required=True)
    w = sub.add_parser("_watchdog")
    w.add_argument("--session", required=True)
    s = sub.add_parser("stop")
    s.add_argument("--session")
    s.add_argument("--all", action="store_true")
    a = ap.parse_args()
    if a.cmd == "check":
        print("colab：", colab_exe())
        print("登入：", "✅ 已登入" if token_ok() else "❌ 還沒登入（python colab_login.py url）")
        if token_ok():
            units, raw = usage()
            print("運算單元：", units if units is not None else raw[-400:])
            alive, _ = sessions()
            print("開著的 runtime：", alive or "沒有")
    elif a.cmd == "run":
        run(a)
    elif a.cmd == "sessions":
        print(sessions()[1])
        for f in sorted(KEEP.glob("*.json")) if KEEP.exists() else []:
            info = json.loads(f.read_text(encoding="utf-8"))
            left = "跑批次中" if info.get("expires") is None else f"{max(0, info['expires'] - time.time()) / 60:.0f} 分鐘後自動關閉"
            print(f"⏸️ {info['session']}：{left}")
    elif a.cmd == "keep":
        minutes = min(a.minutes, 240)  # at most 4 hours: a forgotten GPU still stops by itself
        set_keep(a.session, time.time() + minutes * 60)
        start_watchdog(a.session)
        print(f"⏸️ {a.session} 再留 {minutes:g} 分鐘，之後沒有新工作就自動關閉")
    elif a.cmd == "_watchdog":
        watchdog(a.session)
    elif a.cmd == "stop":
        names = sessions()[0] if a.all else [a.session]
        if a.all and not names:
            print("目前沒有執行中的 Klipora Colab 熱機。")
            return
        if not names or names == [None]:
            sys.exit("要指定 --session NAME 或 --all")
        for n in names:
            print(n, colab("stop", "-s", n, timeout=300, check=False).strip()[-200:])
            drop_keep(n)


if __name__ == "__main__":
    main()
