"""Deterministic frame boundaries, portable MP4 files and post-encode checks."""
from __future__ import annotations
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time


HOME = Path(__file__).resolve().parent
ROOT = HOME.parents[1]
FF = os.environ.get("FFMPEG") or next((ROOT / "tools/sound/venv/imageio_ffmpeg/binaries").glob("ffmpeg*.exe"), None) or shutil.which("ffmpeg")
NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)
FPS, HZ, SAMPLE_RATE = 30, 60, 48_000
SPF = SAMPLE_RATE // FPS
WIDTH, HEIGHT = 1600, 900
QUALITY = .92
CRF = 16
PRESET = "fast"
LABEL = {"A": "正片", "B": "加映"}


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def atomic(path, value):
    dest = path.with_suffix(path.suffix + ".partial")
    dest.write_text(value, encoding="utf-8", newline="\n")
    os.replace(dest, path)


def readj(path):
    return json.loads(path.read_text(encoding="utf-8"))


def writej(path, data):
    atomic(path, json.dumps(data, indent=2, ensure_ascii=False) + "\n")


def ff(*args, binary=False, info=False):
    require(FF, "FFmpeg missing. Set FFMPEG to the local executable.")
    cmd = [FF, "-nostdin", "-hide_banner", "-nostats", "-loglevel", "info" if info else "error",
           "-xerror", "-y", *args]
    p = subprocess.run(list(map(str, cmd)), stdin=subprocess.DEVNULL, capture_output=True,
                       creationflags=NO_WINDOW, timeout=900)
    log = p.stderr.decode("utf-8", "replace")
    require(p.returncode == 0, f"FFmpeg exited {p.returncode}\n{log[-2500:]}")
    return p.stdout if binary else log


def parse_receipt(log):
    text = log.read_text(encoding="utf-8", errors="replace")
    markers = re.findall(r"^FR_OK (\{.*\})\s*$", text, re.M)
    require(len(markers) == 1 and "ERROR:" not in text, f"Invalid capture, see {log}.\n{text[-1400:]}")
    row = json.loads(markers[0])
    row["file"] = f"{row['id']:02d}{row['variant']} {row['name']} · {LABEL[row['variant']]}.mp4"
    require(not re.search(r'[\x00-\x1f<>:"/\\|?*]', row["file"]), "Invalid case title")
    validate_timing(row)
    return row


def validate_timing(row):
    cuts = row["rounds"]
    require(cuts and len(cuts) == row["summary"]["count"], "Take count mismatch")
    require((row["fps"], row["hz"]) == (FPS, HZ), "Inconsistent tick or frame rate")
    require(row["source_id"] == row["summary"]["level"], "Internal id mismatch")
    require(row["winner"] == row["summary"]["winner"] + 1, "Incorrect delivery actor")
    require(row["win_tick"] == cuts[-1]["ticks"]-1 == row["summary"]["tick"]-1, "Final tick mismatch")
    for ix, r in enumerate(cuts):
        require(r["id"] == ix + 1, "Discontinuous take ID")
        require(0 < r["start"] < r["first"] <= r["last"] <= r["end_play"] < r["end"] <= row["frames"], "Bad take boundaries")
        if ix + 1 < len(cuts):
            require(r["end"] == cuts[ix+1]["start"] and r["rewind"] == r["end_play"], "Bad rewind")
        else:
            require(r["end"] == row["frames"] and r["end_play"] == row["win_frame"] == r["last"], "Bad ending")
        for sequence in ("events", "buttons"):
            at = r["first"]
            for item in r[sequence]:
                require(at <= item["frame"] <= r["end_play"], f"{sequence} out of sequence")
                require(0 <= item["t"] <= r["ticks"], "Tick out of bounds")
                at = item["frame"]
    last = cuts[-1]["events"][-2:]
    require([e["tag"] for e in last] == ["handoff", "win"], "Missing delivery")
    require(all(e["id"] + 1 == row["winner"] and e["frame"] == row["win_frame"] for e in last), "Wrong delivery")


def chapters(row):
    headers = [(0, "开场")]
    for r in row["rounds"]:
        headers.append((r["start"], f"第 {r['id']:02d} 轮 · {r['mask']}"))
    headers.append((row["win_frame"], "交货 · " + row["rounds"][row["winner"] - 1]["mask"]))
    ends = [f for f, _ in headers[1:]] + [row["frames"]]
    return [(start, end, label) for (start, label), end in zip(headers, ends, strict=True)]


def encode(raw, row, dest, gain=-1.75):
    cuts = chapters(row)
    meta = [";FFMETADATA1"]
    for start, end, name in cuts:
        meta.extend(["[CHAPTER]", f"TIMEBASE=1/{FPS}", f"START={start}", f"END={end}", "title=" + name])
    chapters_file = raw.with_suffix(".ffmetadata")
    atomic(chapters_file, "\n".join(meta) + "\n")
    length = row["frames"] / FPS
    # Godot writes full-range JPEG, BT.601 matrix, and stereo 16-bit PCM.
    vf = ("scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709:"
          "flags=accurate_rnd+full_chroma_int,format=yuv420p")
    af = (f"atrim=end_sample={row['frames']*SPF},asetpts=N/SR/TB,volume={gain:.2f}dB,"
          f"afade=t=in:d=0.04,afade=t=out:st={length-.18:.9f}:d=0.18")
    ff("-threads", 3, "-i", raw, "-f", "ffmetadata", "-i", chapters_file,
       "-map", "0:v:0", "-map", "0:a:0", "-map_chapters", 1, "-map_metadata", 1, "-t", f"{length:.9f}",
       "-vf", vf, "-af", af, "-c:v", "libx264", "-threads", 5, "-preset", PRESET,
       "-crf", CRF, "-g", FPS * 2, "-force_key_frames", ",".join(f"{a/FPS:.9f}" for a, _, _ in cuts),
       "-forced-idr", 1, "-x264-params", "open-gop=0:colorprim=bt709:transfer=bt709:colormatrix=bt709",
       "-color_primaries", "bt709", "-colorspace", "bt709", "-color_trc", "bt709",
       "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart",
       "-metadata", "title=团伙作案 · " + Path(row["file"]).stem, dest)


def still(path, frame, target, width=WIDTH):
    args = [] if width == WIDTH else ["-vf", f"scale={width}:-2:flags=lanczos"]
    if target.suffix == ".jpg":
        args += ["-q:v", 2]
    ff("-threads", 2, "-ss", f"{frame/FPS:.9f}", "-i", path, *args, "-frames:v", 1,
       "-an", "-threads", 2, "-update", 1, target)


def sync_points(path, row, source):
    """Match the recorded PCM shapes to the game's own rewind / win one-shots."""
    from array import array
    from math import sqrt, sumprod
    rate = 6000
    margin_samples = 900

    def signal(file, t, length):
        buf = ff("-ss", f"{t:.9f}", "-i", file, "-t", f"{length:.9f}", "-vn",
                 "-map", "0:a:0", "-ac", 1, "-ar", rate, "-f", "f32le", "pipe:1", binary=True)
        return array("f", buf).tolist()

    markers = [("rewind", r["rewind"]) for r in row["rounds"][:-1]] + [("win", row["win_frame"])]
    samples = {}
    result = []
    for name, frame in markers:
        if name not in samples:
            samples[name] = signal(source / "audio" / (name + ".wav"), 0, .26)
        wave = samples[name]
        buf = signal(path, frame/FPS - margin_samples/rate, .56)
        norm = sqrt(sumprod(wave, wave))
        require(len(buf) >= len(wave) + margin_samples and norm > 0, "Missing audio at a cut")

        def correlation(offset):
            part = buf[offset:offset+len(wave)]
            return sumprod(wave, part) / max(.00001, norm * sqrt(sumprod(part, part)))

        best = max(range(len(buf)-len(wave)+1), key=correlation)
        lag = (best-margin_samples) * 1000 / rate
        corr = correlation(best)
        require(abs(lag) < 1000/FPS and corr > .55,
                f"{name} at {frame} did not match the soundtrack ({lag:.1f} ms, r={corr:.3f})")
        result.append({"event": name, "frame": frame, "lag_ms": round(lag, 2), "correlation": round(corr, 4)})
    return result


def compare_hud(scan, row):
    # Real ticket stock and the R key, sampled after decoding. No watermark.
    require(len(scan) == row["frames"] * 800 * 3, "HUD scan length mismatch")

    def rgb(frame, x):
        offset = (frame*800+x//2)*3
        return scan[offset:offset+3]

    def matches(frame, color):
        return max(abs(a-b) for a, b in zip(rgb(frame, 32), color, strict=True)) <= 22

    fallback = ["ff85a0", "ff9247", "62bee9", "b6a4ee", "ff9d95", "aeda71"]
    for i, r in enumerate(row["rounds"]):
        tint = bytes.fromhex(r.get("tint", fallback[i%6]))
        require(not matches(r["start"]-1, tint), f"Ticket for take {i+1} appears early")
        end = min(r["end"], row["win_frame"])
        for frame in range(r["start"], end):
            require(matches(frame, tint), f"Wrong visible actor at frame {frame}")
            red, green, _ = rgb(frame, 1552)
            require((red > 175 and green > 145) == (frame >= r["end_play"]), f"Wrong R key at frame {frame}")
        require(not matches(end, tint), f"Ticket for take {i+1} ends late")


def audit(path, row, source):
    """Decode every frame and PCM sample. Check the visible splice points as well as container timestamps."""
    validate_timing(row)
    cmd = [FF, "-hide_banner", "-nostdin", "-nostats", "-xerror", "-loglevel", "info", "-threads", 3,
           "-i", path, "-filter_threads", 2, "-map", "0:v:0", "-vf",
           "showinfo,crop=1600:4:0:846,scale=800:1:flags=area,format=rgb24", "-fps_mode", "passthrough",
           "-an", "-c:v", "rawvideo", "-threads", 1, "-f", "rawvideo", "pipe:1",
           "-map", "0:a:0", "-af", "volumedetect", "-f", "null", "-"]
    proc = subprocess.run(list(map(str, cmd)), capture_output=True, stdin=subprocess.DEVNULL,
                          creationflags=NO_WINDOW, timeout=900)
    report = proc.stderr.decode("utf-8", "replace")
    require(proc.returncode == 0, f"Decode failed for {path}\n{report[-1800:]}")
    require(not re.search("Error while decoding|Corrupt|Invalid data|non.mono|chapter track not found", report, re.I),
            "Corrupt media or chapters")
    header = report.split("Stream mapping:", 1)[0]
    require(all(token in header for token in (
        f"{WIDTH}x{HEIGHT}", f"{FPS} fps", "Video: h264", "yuv420p(tv, bt709",
        "Audio: aac", "48000 Hz, stereo", "start: 0.000000")), "Incorrect streams or timestamp origin")
    times = re.findall(r"Chapter #0:\d+: start ([\d.]+), end ([\d.]+)\s*Metadata:\s*title\s*:\s*([^\r\n]+)", header)
    require(len(times) == len(chapters(row)), "Chapter count mismatch")
    for (start, end, label), (a, b, title) in zip(times, chapters(row), strict=True):
        require(abs(float(start)-a/FPS)<.0011 and abs(float(end)-b/FPS)<.0011 and label.strip()==title,
                f"Incorrect chapter for {title}")
    tb = re.search(r"config in time_base: 1/(\d+), frame_rate: 30/1", report)
    require(tb and int(tb[1]) % FPS == 0, "Non-integral frame timescale")
    step = int(tb[1]) // FPS
    frames = re.findall(r"\] n:\s*(\d+)\s+pts:\s*(\d+).*? duration:\s*(\d+).*? iskey:(\d).*? checksum:([0-9A-F]+)", report)
    require(len(frames) == row["frames"], f"Expected {row['frames']} pictures, got {len(frames)}")
    checks = []
    keys = set()
    for index, (number, pts, duration, key, checksum) in enumerate(frames):
        require((int(number), int(pts), int(duration)) == (index, index * step, step), f"Bad PTS at picture {index}")
        if key == "1":
            keys.add(index)
        checks.append(checksum)
    require({start for start, _, _ in chapters(row)} <= keys, "Chapter does not start on a keyframe")
    require(len(set(checks)) > len(frames) * .65, "Frozen video")
    compare_hud(proc.stdout, row)
    samples = max(map(int, re.findall(r"n_samples:\s*(\d+)", report))) // 2
    require(abs(samples-row["frames"]*SPF) < 1024, "AAC duration mismatch")
    peak = float(re.search(r"max_volume:\s*([-0-9.]+)", report)[1])
    rms = float(re.search(r"mean_volume:\s*([-0-9.]+)", report)[1])
    require(-34. < peak < 0. and -48. < rms < -8., f"Mix outside limits ({peak} dB peak, {rms} dB RMS)")
    return {
        "sha256": digest(path), "bytes": path.stat().st_size, "decoded_frames": len(frames),
        "frame_digest": hashlib.sha256("".join(checks).encode("ascii")).hexdigest(),
        "samples_per_channel": samples, "peak_db": peak, "rms_db": rms,
        "sync": sync_points(path, row, source), "chapter_keyframes": [a for a, _, _ in chapters(row)],
        "visible_cuts_verified": True,
    }


def poster_frame(row):
    """Choose a crowded moment from the final take, clear of the victory card."""
    r = row["rounds"][-1]
    if row["source_id"] == 1 and row["variant"] == "A":
        block = next((event for event in r["events"] if event["tag"] == "save"), None)
        if block:
            return block["frame"]
    interesting = {"save": 8, "pass": 9, "boost": 6, "smash": 5, "cat": 6, "cart": 4, "till": 5,
                   "take": 6, "throw": 7, "door": 3, "bell": 3, "spring": 5, "splash": 6, "power": 4,
                   "icehit": 4, "china": 5, "gust": 6, "pinball": 5, "shutter": 6, "prism": 6}
    events = [e for e in r["events"] if e["tag"] in interesting and r["first"]+18 < e["frame"] < r["last"]-20]
    if events:
        best = max(events, key=lambda e: (interesting[e["tag"]], e["frame"]))
        return best["frame"] + 4
    return (r["first"] + r["last"]) // 2


def gallery(path, row, target):
    frame = poster_frame(row)
    still(path, frame, target)
    require(target.stat().st_size > 12000, "Unexpectedly small poster frame")
    return {"frame": frame, "sha256": digest(target), "bytes": target.stat().st_size}
