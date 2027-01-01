"""Record both official cuts from a private Street copy. Run 'make' with
display numbers or explicitly request --all. A second run resumes validated work.
All output, including temporary profiles, stays beside this script.
"""
from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
from contextlib import contextmanager
import csv
import hashlib
import io
import json
import os
from pathlib import Path
import queue
import re
import shutil
import subprocess
import sys
import threading
import time

import media as m

HOME, ROOT = m.HOME, m.ROOT
DEFAULT_GAME = ROOT / "playtest" / "builds" / "r05" / "Street"
GODOT = os.environ.get("GODOT") or str(
    Path(os.environ.get("LOCALAPPDATA", "")) / "Godot" / "4.7.2-stable-win64" /
    "Godot_v4.7.2-stable_win64_console.exe")
SCRIPT = HOME / "record.gd"
SUPPORTED = "AB"
INVALID_RECORD = (OSError, KeyError, ValueError, RuntimeError, TypeError, IndexError, AttributeError)


def log(*parts):
    print(*parts, flush=True)


def signature(data):
    return hashlib.sha256(json.dumps(data, sort_keys=True, ensure_ascii=False).encode("utf-8")).hexdigest()


def ignored(directory, names):
    return [name for name in names if name in {
        "editor", "exported", "shader_cache", "export_credentials.cfg", "__pycache__", ".git", ".svn"
    } or name.endswith((".tmp", ".log", ".bak"))]


def sources(game):
    m.require((game / "project.godot").is_file() and (game / "lineup.gd").is_file(), f"Missing project at {game}")
    files = {}
    for folder, dirs, names in os.walk(game):
        dirs[:] = sorted(set(dirs) - set(ignored(folder, dirs)))
        for filename in sorted(set(names) - set(ignored(folder, names))):
            path = Path(folder) / filename
            files[path.relative_to(game).as_posix()] = m.digest(path)
    return files


def configure(text, section, key, value):
    # Preserve the source project. Only the private copy gets capture settings.
    match = re.search(r"(?m)^\[" + re.escape(section) + r"\]\s*$", text)
    if not match:
        return text.rstrip() + f"\n\n[{section}]\n{key}={value}\n"
    another = re.search(r"(?m)^\[", text[match.end():])
    end = match.end()+another.start() if another else len(text)
    body = text[match.end():end]
    pattern = r"(?m)^" + re.escape(key) + r"\s*=.*$"
    if re.search(pattern, body):
        body = re.sub(pattern, key+"="+value, body)
    else:
        body = body.rstrip() + f"\n{key}={value}\n\n"
    return text[:match.end()] + body + text[end:]


def private_copy(source, dest, files):
    dest.mkdir(parents=True, exist_ok=True)
    for relative, wanted in files.items():
        original = source / relative
        target = dest / relative
        if not target.is_file() or m.digest(target) != wanted:
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(original, target)
            m.require(m.digest(target) == wanted, f"Source changed while staging {relative}")
    conf = dest / "project.godot"
    text = conf.read_text(encoding="utf-8-sig")
    for section, key, value in (
        ("application", "config/name", '"FilmRoom"'),
        ("application", "config/use_custom_user_dir", "false"),
        ("display", "window/size/window_width_override", str(m.WIDTH)),
        ("display", "window/size/window_height_override", str(m.HEIGHT)),
        ("threading", "worker_pool/max_threads", "1"),
        ("editor", "movie_writer/video_quality", str(m.QUALITY)),
        ("editor", "movie_writer/mix_rate", str(m.SAMPLE_RATE)),
        ("editor", "movie_writer/speaker_mode", "0"),
    ):
        text = configure(text, section, key, value)
    m.atomic(conf, text)


class Lane:
    def __init__(self, release, number):
        base = release.work / "lanes" / (release.source_key[:10] + str(number))
        self.game = base / "Street"
        self.profile = base / "user"
        self.profile.mkdir(parents=True, exist_ok=True)
        self.env = {**os.environ, **{k:str(self.profile) for k in ("APPDATA","LOCALAPPDATA","TEMP","TMP")}}
        self.base = base
        private_copy(release.game, self.game, release.files)
        self.script = base / "record.gd"
        shutil.copyfile(SCRIPT, self.script)
        m.require(m.digest(self.script) == release.script_key, "Recorder changed while staging")
        if not (self.game / ".godot/imported").exists():
            self.godot(base/"import.log", "--headless", "--import")

    def godot(self, logfile, *args, timeout=600):
        cmd = [GODOT, "--path", str(self.game), "--position", "3900,60", *args]
        with logfile.open("wb") as f:
            p = subprocess.run(list(map(str, cmd)), creationflags=m.NO_WINDOW, env=self.env,
                               stdin=subprocess.DEVNULL, stdout=f, stderr=subprocess.STDOUT,
                               cwd=self.base, timeout=timeout)
        output = logfile.read_text(encoding="utf-8", errors="replace")
        m.require(p.returncode == 0 and "ERROR:" not in output, f"Godot exited {p.returncode} · {logfile}\n{output[-1200:]}")
        return output

    def catalog(self):
        output = self.godot(self.base/"catalog.log", "--headless", "--script", self.script, "--", "catalog")
        lines = [s[11:] for s in output.splitlines() if s.startswith("FR_CATALOG ")]
        m.require(len(lines) == 1, "Missing running order")
        cases = json.loads(lines[0])
        m.require(cases and [c["id"] for c in cases] == list(range(1, len(cases)+1)), "Bad lineup")
        m.require(len({c["source_id"] for c in cases}) == len(cases), "Duplicate case in lineup")
        return cases


class Edition:
    def __init__(self, args):
        self.args = args
        self.game = args.source.resolve()
        self.work = HOME / ".work" / args.edition
        self.proof = HOME / "receipts" / args.edition
        self.output = HOME / "editions" / args.edition
        self.clips = self.output / "影片"
        self.posters = self.output / "剧照"
        for path in (self.work, self.proof, self.clips, self.posters):
            path.mkdir(exist_ok=True, parents=True)
        self.files = sources(self.game)
        self.source_key = signature(self.files)
        self.script_key = m.digest(SCRIPT)
        self.build_key = signature({
            "project": self.source_key, "script": self.script_key,
            "size": [m.WIDTH, m.HEIGHT], "fps": m.FPS, "hz": m.HZ,
            "quality": m.QUALITY, "crf": m.CRF, "preset": m.PRESET, "mix": m.SAMPLE_RATE, "profile": 1,
        })
        self.lane = Lane(self, 0)
        self.catalog = self.lane.catalog()
        self.expected = {}
        for case in self.catalog:
            for variant in SUPPORTED:
                if variant == "A" or case["alt"]:
                    self.expected[f"{case['id']:02d}{variant}"] = case

    def selected(self):
        args = self.args
        if args.cases:
            m.require(not args.all, "Use either display numbers or --all")
            m.require(len(set(args.cases)) == len(args.cases), "Repeated display number")
            ids = sorted(args.cases)
        else:
            m.require(args.all or args.action in ("catalog", "page", "audit"),
                      "Select display numbers or pass --all")
            ids = list(range(1, len(self.catalog)+1))
        tags = [f"{n:02d}{v}" for n in ids for v in args.variant]
        strict = args.action == "make" or args.all or args.cases
        if strict:
            missing = [t for t in tags if t not in self.expected]
            m.require(not missing, f"No official tape for {missing}")
        else:
            tags = [t for t in tags if t in self.expected and self.receipt(t).is_file()]
        return tags

    def receipt(self, tag):
        return self.proof / (tag+".json")

    def raw(self, tag):
        return self.work / (tag+".avi")

    def matches(self, tag, row):
        case = self.expected[tag]
        return row.get("capture_key") == self.build_key and row.get("variant") == tag[-1] and all(
            row.get(key) == value for key, value in case.items())

    def verified(self, tag, deep=False, repair_still=False):
        row = m.readj(self.receipt(tag))
        m.require(self.matches(tag, row), f"{tag} belongs to another build")
        m.validate_timing(row)
        path = self.clips / row["file"]
        still = self.posters / (tag+".jpg")
        m.require(path.parent == self.clips and m.digest(path) == row["checks"]["sha256"], f"{tag} movie changed")
        if repair_still and (not still.is_file() or m.digest(still) != row["poster"]["sha256"]):
            # The MP4 passed its own checksum. Recover only the missing print.
            print_file = self.work/(tag+".partial.jpg")
            row["poster"] = m.gallery(path,row,print_file)
            os.replace(print_file,still)
            m.writej(self.receipt(tag),row)
            log(tag,"recovered poster")
        m.require(m.digest(still) == row["poster"]["sha256"], f"{tag} poster changed")
        if deep:
            fresh = m.audit(path, row, self.lane.game)
            m.require(fresh["frame_digest"] == row["checks"]["frame_digest"], f"{tag} frames changed")
        return row

    def cached(self, tag, repair_still=False):
        try:
            return self.verified(tag,repair_still=repair_still)
        except INVALID_RECORD:
            return None

    def capture(self, lane, tag):
        raw = self.raw(tag)
        marker = raw.with_suffix(".json")
        if not self.args.force and marker.is_file() and raw.is_file():
            try:
                row = m.readj(marker)
                if self.matches(tag, row) and row.get("raw_sha256") == m.digest(raw):
                    m.validate_timing(row)
                    log(tag, "resume encode")
                    return row
            except INVALID_RECORD:
                pass
        number, variant = int(tag[:-1]), tag[-1]
        logfile = self.proof / (tag+".log")
        log(tag, self.expected[tag]["name"], "recording")
        start = time.monotonic()
        report = lane.godot(logfile, "--script", lane.script, "--write-movie", raw,
                            "--fixed-fps", m.FPS, "--disable-vsync", "--resolution", f"{m.WIDTH}x{m.HEIGHT}",
                            "--quit-after", "10800", "--", number, variant, timeout=900)
        row = m.parse_receipt(logfile)
        row["capture_key"] = self.build_key
        m.require(self.matches(tag, row), f"Unexpected case returned for {tag}")
        m.require(f"user={lane.profile.as_posix()}/" in report, "Unexpected profile location")
        m.require(f"{m.WIDTH}×{m.HEIGHT} @ {m.FPS} FPS" in report, "Godot produced a different capture size")
        row["capture_seconds"] = round(time.monotonic()-start, 2)
        row["raw_bytes"] = raw.stat().st_size
        row["raw_sha256"] = m.digest(raw)
        m.writej(marker, row)
        log(tag, f"{row['frames']/m.FPS:.2f}s · {len(row['rounds'])} takes · recorded in {row['capture_seconds']}s")
        return row

    def encode(self, tag, row):
        start = time.monotonic()
        raw = self.raw(tag)
        tmp = raw.with_suffix(".partial.mp4")
        jpg = raw.with_suffix(".partial.jpg")
        for gain in (-1.75, -3.75):
            m.encode(raw, row, tmp, gain)
            try:
                row["checks"] = m.audit(tmp, row, self.lane.game)
                row["gain_db"] = gain
                break
            except RuntimeError as exc:
                if "Mix outside limits" not in str(exc) or gain == -3.75:
                    raise
        row["poster"] = m.gallery(tmp, row, jpg)
        row["encode_seconds"] = round(time.monotonic()-start, 2)
        os.replace(tmp, self.clips/row["file"])
        os.replace(jpg, self.posters/(tag+".jpg"))
        m.writej(self.receipt(tag), row)
        self.verified(tag)
        for blob in (raw, raw.with_suffix(".json"), raw.with_suffix(".ffmetadata")):
            blob.unlink(missing_ok=True)
        log(tag, f"verified {row['checks']['bytes']/1e6:.2f} MB in {row['encode_seconds']}s")
        return row


    def make(self, tags):
        jobs = queue.Queue()
        for tag in tags:
            if self.args.force or self.cached(tag,repair_still=True) is None:
                jobs.put(tag)
            else:
                log(tag, "verified · skip")
        count = min(jobs.qsize(), self.args.jobs)
        if not count:
            return
        encoders = min(jobs.qsize(), self.args.encoders)
        if shutil.disk_usage(self.work).free < (2+count+encoders)*1024**3:
            log("Limited free space. Using one capture and one encoder.")
            count = encoders = 1
        lanes = [self.lane] + [Lane(self, n) for n in range(1, count)]
        failures = []
        limit = threading.BoundedSemaphore(count+encoders)
        pending = []
        lock = threading.Lock()
        stop = threading.Event()

        def failure(tag, exc):
            log(tag, "FAILED", str(exc))
            with lock:
                failures.append((tag, str(exc)))

        def finish(tag, row):
            try:
                self.encode(tag, row)
            except Exception as exc:
                failure(tag, exc)
            finally:
                limit.release()

        def spool(lane):
            while not stop.is_set():
                try:
                    tag = jobs.get_nowait()
                except queue.Empty:
                    return
                limit.acquire()
                if stop.is_set():
                    limit.release()
                    return
                try:
                    row = self.capture(lane, tag)
                    work = output.submit(finish, tag, row)
                    with lock:
                        pending.append(work)
                except Exception as exc:
                    failure(tag, exc)
                    limit.release()

        with ThreadPoolExecutor(max_workers=encoders) as output, ThreadPoolExecutor(max_workers=count) as input_pool:
            try:
                workers = [input_pool.submit(spool, lane) for lane in lanes]
                for result in as_completed(workers):
                    result.result()
                for result in as_completed(pending):
                    result.result()
            except KeyboardInterrupt:
                stop.set()
                log("Stopping after active jobs. Run the same command to resume.")
                raise
        m.require(not failures, "Retry failed cuts: " + ", ".join(t for t, _ in failures))

    def publish(self, tags):
        from projector import build
        rows = [self.verified(tag) for tag in tags]
        m.require(rows, "No verified films")
        file = build(self.output, rows, self.lane)
        self.cut_sheet(rows)
        return file

    def cut_sheet(self, rows):
        # Timecodes are measured from each individual MP4. All out points
        # are exclusive, so there is never a repeated frame at a splice.
        def timecode(n):
            seconds, frames = divmod(n,m.FPS)
            minutes, seconds = divmod(seconds,60)
            hours, minutes = divmod(minutes,60)
            return f"{hours:02}:{minutes:02}:{seconds:02}:{frames:02}"
        buffer = io.StringIO(newline="")
        sheet = csv.writer(buffer,lineterminator="\n")
        sheet.writerow(["影片","案号","内部编号","卷名","片别","轮次","面具",
                        "入点","出点（不含）","首帧","首个输入帧","最后输入帧",
                        "倒带或交货帧","出点帧（不含）","物理步数","转场声画差 ms"])
        index = []
        for row in rows:
            for r, point in zip(row["rounds"], row["checks"]["sync"], strict=True):
                sheet.writerow([row["file"],row["id"],row["source_id"],row["chapter_name"],
                                m.LABEL[row["variant"]],r["id"],r["mask"],timecode(r["start"]),
                                timecode(r["end"]),r["start"],r["first"],r["last"],r["end_play"],
                                r["end"],r["ticks"],point["lag_ms"]])
            index.append({k:row[k] for k in ("file","id","source_id","variant","frames","winner",
                                              "win_frame","checks","poster")})
        m.atomic(self.proof/"剪辑单.csv","\ufeff"+buffer.getvalue())
        m.writej(self.proof/"index.json",{
            "source": self.source_key, "capture": self.build_key, "fps": m.FPS,
            "frames": sum(r["frames"] for r in rows), "takes":sum(len(r["rounds"]) for r in rows),
            "movies": index})

    def estimate(self, tags):
        result = self.lane.godot(self.work/"estimate.log", "--headless", "--script",
                                 HOME/"estimate.gd", "--", *tags)
        records = json.loads(next(x.removeprefix("FR_ESTIMATE ") for x in result.splitlines()
                                  if x.startswith("FR_ESTIMATE ")))
        m.require([r["tag"] for r in records] == tags, "Dry run returned the wrong cases")
        jobs = []
        for item in records:
            tag = item["tag"]
            cached = self.cached(tag)
            if cached and not self.args.force:
                m.require(item["frames"]==cached["frames"] and
                          [r["start"] for r in item["takes"]]==[r["start"] for r in cached["rounds"]],
                          f"{tag} predicted frame boundaries differ from real capture")
            else:
                jobs.append(item)
            log(tag, self.expected[tag]["name"], f"{len(item['takes'])} takes · {item['frames']/m.FPS:.2f}s",
                "verified" if cached and not self.args.force else "pending")
        total=sum(r["frames"] for r in records)/m.FPS
        remaining=sum(r["frames"] for r in jobs)/m.FPS
        slots=self.args.jobs+self.args.encoders
        raw=sum(sorted((r["frames"] for r in jobs),reverse=True)[:slots])/m.FPS*.016
        # Observed on this workstation: 0.43–1.38 MB/s for H.264. The
        # aggregate interval uses a spread around the five-case mix.
        estimate=max((1.12*remaining+2.1*len(jobs))/self.args.jobs,.45*remaining/self.args.encoders)
        longest=max((r["frames"]/m.FPS for r in jobs),default=0)
        if remaining:
            estimate=max(estimate,1.45*longest)+8
        log(f"{len(records)} cuts · {total:.2f}s total · {remaining:.2f}s to record · "
            f"about {estimate/60:.1f} min work · {total*.00065:.2f}–{total*.0011:.2f} GB final · "
            f"~{raw:.2f} GB scratch")
        m.writej(self.proof/"estimate.json",records)

    def run(self):
        start = time.monotonic()
        action = self.args.action
        if action == "catalog":
            for c in self.catalog:
                log(f"{c['id']:02d} [{c['source_id']:02d}] {c['chapter_name']} · {c['name']} · {c['object']} {'AB' if c['alt'] else 'A'}")
            return
        tags = self.selected()
        m.require(tags, "No matching films")
        if action == "estimate":
            self.estimate(tags)
            return
        if action == "make":
            m.writej(self.proof / (self.build_key[:14]+".sources.json"), {
                "capture_key": self.build_key, "project_key": self.source_key,
                "sources": self.files, "script": self.script_key, "lineup": self.catalog})
            self.make(tags)
            if not self.args.only_video:
                # A selective repair should never hide other verified films.
                tags = [tag for tag in self.expected if self.cached(tag)]
                log(self.publish(tags))
        elif action == "page":
            log(self.publish(tags))
        elif action == "audit":
            with ThreadPoolExecutor(max_workers=self.args.encoders) as pool:
                jobs = {pool.submit(self.verified, tag, True): tag for tag in tags}
                for job in as_completed(jobs):
                    row = job.result()
                    log(jobs[job], "verified", row["frames"], "frames")
        rows = [self.verified(tag) for tag in tags]
        total = sum(r["checks"]["bytes"] for r in rows)
        frames = sum(r["frames"] for r in rows)
        takes = sum(len(r["rounds"]) for r in rows)
        delay = max(abs(event["lag_ms"]) for r in rows for event in r["checks"]["sync"])
        log(f"{len(rows)} cuts · {takes} takes · {frames} frames · {frames/m.FPS:.2f}s · {total/1e6:.2f} MB · max A/V lag {delay:.2f} ms · {time.monotonic()-start:.2f}s elapsed")


@contextmanager
def exclusive(edition):
    # Windows releases this lock even after a power cut. A leftover file alone
    # never blocks a resume or forces the operator to remove a stale lock.
    folder = HOME / ".work"
    folder.mkdir(exist_ok=True)
    with (folder/(edition+".lock")).open("a+b") as f:
        if f.tell() == 0:
            f.write(b"0")
            f.flush()
        f.seek(0)
        if os.name == "nt":
            import msvcrt
            msvcrt.locking(f.fileno(), msvcrt.LK_NBLCK, 1)
        else:
            import fcntl
            fcntl.flock(f.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
        yield


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("action", choices=["catalog", "estimate", "make", "page", "audit"])
    p.add_argument("cases", nargs="*", type=int, help="Display numbers, not source ids")
    p.add_argument("--edition", default="r05", help="Local output folder name")
    p.add_argument("--source", type=Path, default=DEFAULT_GAME)
    p.add_argument("--all", action="store_true")
    p.add_argument("--variant", choices=["A", "B", "AB"], default="AB")
    p.add_argument("--jobs", type=int, default=2, choices=range(1, 5))
    p.add_argument("--encoders", type=int, default=1, choices=range(1, 4))
    p.add_argument("--force", action="store_true", help="Re-render selected clips")
    p.add_argument("--only-video", action="store_true", help="Leave the current HTML untouched")
    args = p.parse_intermixed_args()
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{0,31}", args.edition) or args.edition.endswith("."):
        p.error("Choose a short edition folder such as r05")
    m.require(shutil.which(GODOT), "Set GODOT to the local console executable")
    m.require(m.FF and shutil.which(m.FF), "Set FFMPEG to the local executable")
    with exclusive(args.edition):
        Edition(args).run()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        raise SystemExit(130)
