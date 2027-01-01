"""Publish a local film programme from verified capture receipts."""
from __future__ import annotations
import base64
from html import escape
import json
import re
from urllib.parse import quote

from media import HOME, LABEL, atomic, digest, require


def artwork(lane):
    directory = lane.base / "art"
    directory.mkdir(exist_ok=True)
    script = HOME / "art.gd"
    stamp = directory / "stamp.txt"
    names = ["title", *(f"mask{i}" for i in range(6))]
    files = [directory/(name+".png") for name in names]
    signature = digest(script)
    if not stamp.exists() or stamp.read_text(encoding="utf-8") != signature or not all(p.is_file() for p in files):
        lane.godot(directory / "press.log", "--audio-driver", "Dummy", "--script", script, "--", directory)
        atomic(stamp, signature)
    result = []
    for file in files:
        raw = file.read_bytes()
        require(raw[:8] == b"\x89PNG\r\n\x1a\n" and len(raw) > 1000, f"Missing art: {file.name}")
        result.append("data:image/png;base64," + base64.b64encode(raw).decode("ascii"))
    return result


# Use actual actors and event times. Early setup takes can deliberately fail,
# and the final handoff may be executed by a previous take's actor.
NAMES = {
    "cone": "路锥", "copy": "赝品", "screen": "肖像", "laser": "激光笔",
    "pillow": "枕头", "key": "钥匙", "stone": "石块", "camera": "相机", "fruit": "西瓜",
}
ACTIONS = {
    "exit": "撤离", "descend": "翻回", "help": "托琴", "ride": "上车", "leave": "下车",
    "load": "装车", "swap": "换画", "socket": "断电", "boost": "搭手", "park": "停车",
    "hem0": "被角", "hem1": "被角", "unpin": "松手", "spin": "转盘", "drop": "放下",
    "scoop": "捞取", "plank": "拉板", "table": "桌面",
}
BEATS = {
    "caught": ("被捕", 2), "save": ("解围", 1), "power": ("断电", 3),
    "pass": ("接力", 1), "exit": ("撤离", 7), "bell": ("铃响", 5),
    "mime": ("空抛", 2), "smash": ("撞破", 3), "car": ("上车", 4),
    "throw": ("抛出", 4), "camera": ("快门", 5), "alert": ("警报", 7),
    "take": ("取货", 4), "door": ("开门", 5), "till": ("收银机响", 4),
    "cat": ("猫", 4), "shatter": ("碎裂", 4), "shutter": ("快门", 4),
    "spring": ("弹起", 6), "splash": ("入水", 5), "horn": ("汽笛", 6),
    "diverge": ("走位偏移", 6), "crash": ("相撞", 6), "win": ("交货", 0),
}


def event_title(row, take, event):
    tag = event["tag"]
    msg = str(event["text"]).strip()
    native = bool(re.search(r"[\u3400-\u9fff]", msg))
    level = row["source_id"]
    if tag == "cart":
        return {1: ("推车", 3), 25: ("推车", 3), 31: ("推车", 3), 34: ("撞桶", 2)}.get(level, ("撞击", 4))
    if level == 25:
        # The clothesline and the falling rabbit share a sound. Require
        # a landing at the actual end of the 61-tick fall before labelling it.
        if tag == "spool":
            if event["id"] >= 0:
                return ("拉被角", 3)
            if any(e["t"]==event["t"]+61 and e["id"]<0 and e["tag"] in ("shatter","squash")
                   for e in take["events"]):
                return ("瓷兔落下", 4)
            return None
        if tag == "squash" and event["id"]<0 and any(
                e["tag"]=="spool" and e["id"]<0 and e["t"]+61==event["t"] for e in take["events"]):
            catch = dict(row["summary"]["facts"]).get("接住瓷兔","")
            return ((catch+"接住") if catch in ("枕头","被单") else "接住瓷兔",1)
        if tag == "drop" and msg == "pillow":
            return ("放枕头", 3)
    if level == 31:
        if tag == "spring":
            return ("海胆飞出", 2)
        if tag == "throw" and msg=="fruit":
            return ("抛西瓜", 2)
        if tag == "take" and msg=="loot" and any(
                b["t"]==event["t"] and b["target"]=="scoop" for b in take["buttons"]):
            return ("端走海胆", 2)
    if level == 34 and tag == "spring":
        return ("月球仪出水", 1)
    if tag in ("take", "throw") and level == 34 and msg in ("port", "starboard", "head"):
        return ("拿木桶" if tag == "take" else "抛木桶", 3)
    if level in (30, 34) and tag == "car":
        return ("登船", 4)
    if tag == "boost" and msg == "翻回":
        return ("翻回", 5)
    if tag == "take" and msg == "loot":
        return ("取货", 3)
    if tag in ("take", "throw") and msg in NAMES:
        return (("拿" if tag == "take" else "抛") + NAMES[msg], 4 if tag=="take" else 3)
    if tag == "pass" and msg == "借力翻墙":
        return ("翻墙", 4)
    if tag == "pass" and msg == "漂亮接力！":
        return ("接力", 1)
    if tag == "pass" and msg == "飞车装货":
        return ("飞车装货", 1)
    if tag == "door" and msg:
        return ("开闸", 5)
    if tag in ("save", "pass", "cat", "bell") and native and len(msg) < 8:
        return (msg.rstrip("！"), 2)
    return BEATS.get(tag)


def beats(row, take):
    current = take["id"] - 1
    final = take is row["rounds"][-1]
    buttons = {}
    for b in take["buttons"]:
        if b["key"] in ("E","空格","F"):
            buttons.setdefault(b["frame"],[]).append(b["key"])
    candidates = []
    for event in take["events"]:
        result = event_title(row, take, event)
        if not result:
            continue
        text, score = result
        actor = event["id"]
        actor = actor if 0 <= actor < len(row["rounds"]) else -1
        if actor >= 0 and actor != current and not final:
            score += 6
        if actor == current:
            score -= 1
        frame = event["frame"]
        key = "+".join(buttons.get(frame,())) if actor == current and event["tag"] not in ("caught", "crash") else ""
        if event["tag"] == "win":
            key = "E"
            score = -100
        candidates.append((score, frame, actor, text, key))
    for b in take["buttons"]:
        key, target = b["key"], b["target"]
        if key.endswith("R"):
            continue
        name = ACTIONS.get(target, {"F": "抛出", "空格": "冲撞", "松开 E": "松手"}.get(key))
        if row["source_id"] in (30, 34) and target in ("ride", "leave"):
            name = "登船" if target == "ride" else "离船"
        if name and target == "boost" and any(
            e["tag"] == "pass" and e["t"] == b["t"] and e["id"] == current for e in take["events"]):
            continue
        if name:
            candidates.append((5, b["frame"], current, name, "" if key == "松开 E" else key))
    result = []
    used = set()
    for _, frame, actor, title, key in sorted(candidates):
        if len(result) >= 5:
            break
        if (actor, title) in used or any(abs(frame-x[0]) < 9 for x in result):
            continue
        used.add((actor, title))
        result.append([frame, actor, title, key])
    # A relay can end on somebody else's E. Leave the current actor on the
    # strip as well, alongside the preceding takes and the actual winner.
    if final and not any(c[1]==current for c in result):
        for _, frame, actor, title, key in sorted(candidates):
            if actor==current and not any(abs(frame-x[0])<9 for x in result):
                result.append([frame,actor,title,key])
                break
    if not result or (len(result) <= 2 and "rewind" in take):
        if "rewind" in take:
            result.append([take["rewind"], current, "倒带", "R"])
    return sorted(result)


def pack(rows):
    cases = {}
    for row in sorted(rows, key=lambda r: (r["id"], r["variant"])):
        num, variant = row["id"], row["variant"]
        case = cases.setdefault(num, {
            "id": num, "name": row["name"], "object": row["object"],
            "group": row["chapter"], "chapter": row["chapter_name"], "cuts": {},
        })
        require(variant not in case["cuts"] and case["name"] == row["name"], "Mixed or duplicate editions")
        case["cuts"][variant] = {
            "name": LABEL[variant], "movie": quote("影片/" + row["file"]),
            "poster": quote(f"剧照/{num:02d}{variant}.jpg"),
            "frames": row["frames"], "fps": row["fps"],
            "win": row["win_frame"], "winner": row["winner"] - 1,
            "note": row["summary"].get("note", ""),
            "facts": row["summary"].get("facts", []),
            "rounds": [{
                "mask": r["mask"], "color": "#" + r["tint"],
                "start": r["start"], "first": r["first"], "end": r["end"],
                "stop": r["end_play"], "events": beats(row, r),
            } for r in row["rounds"]],
        }
    return list(cases.values())


def safe_json(data):
    return json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")


def build(output, rows, lane):
    require(rows, "Empty programme")
    for row in rows:
        require((output/"影片"/row["file"]).is_file(), f"Movie missing: {row['file']}")
    films = pack(rows)
    art = artwork(lane)
    first = next(iter(films[0]["cuts"].values()))
    fallback_links = "".join(
        f'<a href="{clip["movie"]}">{case["id"]:02d}　{escape(case["name"])}　{clip["name"]}</a>'
        for case in films for clip in case["cuts"].values())
    template = (HOME/"projector.html").read_text(encoding="utf-8")
    parts = {
        "__STYLES__": (HOME/"projector.css").read_text(encoding="utf-8"),
        "__SCRIPT__": (HOME/"projector.js").read_text(encoding="utf-8"),
        "__TITLE__": art[0], "__MASKS__": safe_json(art[1:]), "__FILMS__": safe_json(films),
        "__FIRST__": first["movie"], "__POSTER__": first["poster"], "__FALLBACK__": fallback_links,
    }
    for key, value in parts.items():
        template = template.replace(key, value)
    require(not re.search(r"__[A-Z]+__", template), "Unreplaced template variable")
    file = output / "逐案放映.html"
    atomic(file, template)
    return file
