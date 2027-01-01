"""Ship only the viewer and its verified media. Works without the Godot project."""
from __future__ import annotations
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZIP_STORED, ZIP_DEFLATED

import media as m
from movies import exclusive, signature
from projector import safe_json, pack


TITLE = "团伙作案 · 逐案放映"


def content(edition):
    root = m.HOME / "editions" / edition
    proof = m.HOME / "receipts" / edition
    programme = m.readj(proof/"index.json")
    films, files = [], {}
    if "captures" in programme:
        m.require(signature(programme["captures"])==programme["capture"], "Bad release signatures")
        m.require(sorted(programme["captures"])==sorted(f"{item['id']:02d}"+item['variant'] for item in programme["movies"]), "Missing tag signature")
    for summary in programme["movies"]:
        tag = f"{summary['id']:02d}"+summary["variant"]
        m.require(re.fullmatch(r"\d+[AB]",tag), "Bad film identifier")
        row = m.readj(proof/(tag+".json"))
        m.validate_timing(row)
        m.require(row["capture_key"]==programme.get("captures",{}).get(tag,programme["capture"]) and all(row[k]==v for k,v in summary.items()),
                  "Changed film, regenerate the page first: "+tag)
        films.append(row)
        for key, name, check in (("影片",row["file"],"checks"),("剧照",tag+".jpg","poster")):
            m.require(Path(name).name==name, "Invalid movie filename")
            path = root/key/name
            m.require(path.resolve().is_relative_to(root.resolve()), "Movie outside release")
            m.require(m.digest(path)==row[check]["sha256"], f"File changed: {name}")
            files[f"{TITLE}/{key}/{name}"] = (path, row[check]["sha256"])
    page = root/"逐案放映.html"
    html = page.read_text(encoding="utf-8")
    m.require(films and "CASES="+safe_json(pack(films))+";" in html, "Programme and viewer differ")
    m.require(len(files)==len(films)*2, "Duplicate files")
    files[f"{TITLE}/{page.name}"] = (page,m.digest(page))
    return files, films, proof


def check(archive, files):
    with ZipFile(archive) as src:
        m.require(sorted(files)==sorted(src.namelist()), "Missing or unexpected files in archive")
        for key, (_,sha) in files.items():
            with src.open(key) as item:
                m.require(hashlib.file_digest(item,"sha256").hexdigest()==sha,
                          f"Archive checksum mismatch: {key}")


def build(archive, files):
    archive.parent.mkdir(exist_ok=True,parents=True)
    tmp = archive.with_suffix(".partial.zip")
    total = sum(path.stat().st_size for path,_ in files.values())
    m.require(shutil.disk_usage(archive.parent).free > total + 2**20, "Not enough space to package these films")
    with ZipFile(tmp,"w",allowZip64=True) as output:
        for key, (path,_) in sorted(files.items()):
            output.write(path, key, ZIP_DEFLATED if path.suffix==".html" else ZIP_STORED)
    check(tmp,files)
    os.replace(tmp,archive)


def relocate(archive, files, films):
    # The test directory includes Chinese, whitespace and URL punctuation.
    # It has an independent browser profile and no outside media.
    import check_viewer as browser
    tests = m.HOME/".test"
    tests.mkdir(exist_ok=True)
    checks = []
    with TemporaryDirectory(prefix="试映 #1 ",dir=tests) as scratch:
        root = Path(scratch).resolve()
        m.require(root.is_relative_to(tests.resolve()), "Unexpected test directory")
        with ZipFile(archive) as src:
            for key in files:
                dest = root/key
                m.require(dest.resolve().is_relative_to(root), "Archive entry outside test directory")
                dest.parent.mkdir(parents=True,exist_ok=True)
                with src.open(key) as item, dest.open("xb") as copy:
                    shutil.copyfileobj(item,copy)
        page = root/TITLE/"逐案放映.html"
        engine = browser.executable()
        checks.append(browser.run(engine,root/"test",page,1366,768,True))
        for variant in ("A","B"):
            candidates = [row for row in films if row["variant"]==variant]
            if candidates:
                row = max(candidates,key=lambda r:len(r["rounds"]))
                bookmark = f"{row['id']:02d}{variant}-{len(row['rounds'])}"
                checks.append(browser.run(engine,root/"test",page,390,844,False,bookmark=bookmark))
        for row in checks:
            print(row, flush=True)
    m.require(all(row["status"]=="ok" and not row["errors"] for row in checks),
              "Local playback verification failed after moving the archive")
    return checks


def run(edition, verify, play):
    archive = m.HOME/"packages"/f"团伙作案-逐案放映-{edition}.zip"
    files, films, proof = content(edition)
    if verify:
        check(archive, files)
    else:
        build(archive,files)
    record = {"file":archive.name,"sha256":m.digest(archive),"bytes":archive.stat().st_size,
              "movies":len(films),"contents":{key:sha for key,(_,sha) in files.items()}}
    if play:
        record["playback"] = relocate(archive,files,films)
    if not verify or play:
        m.writej(proof/"package.json",record)
    print(archive)
    print(f"{len(films)} cuts · {len(files)} files · {record['bytes']/1e6:.2f} MB · SHA-256 {record['sha256']}")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--edition",default="r05")
    parser.add_argument("--verify",action="store_true",help="Check the existing archive")
    parser.add_argument("--play",action="store_true",help="Also test playback from a new local folder")
    args = parser.parse_args()
    if not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9._-]{0,31}",args.edition) or args.edition.endswith("."):
        parser.error("Invalid edition name")
    with exclusive(args.edition):
        run(args.edition,args.verify,args.play)
