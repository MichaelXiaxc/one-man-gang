"""Offline browser tests. Requires an already installed Chromium headless shell (no downloads)."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
from urllib.parse import unquote
from media import HOME, NO_WINDOW, require, writej


def executable():
    value = os.environ.get("CHROME_HEADLESS_SHELL")
    if value:
        return Path(value)
    local = Path(os.environ["LOCALAPPDATA"])
    paths = sorted((local / "ms-playwright").glob("chromium_headless_shell-*/chrome-headless-shell-*/chrome-headless-shell.exe"))
    require(paths, "Set CHROME_HEADLESS_SHELL to a local headless browser binary")
    return paths[-1]


def run(browser, profile, page, w, h, media, stress=False, bookmark=""):
    profile.mkdir(exist_ok=True, parents=True)
    env = {**os.environ, "APPDATA": str(profile), "LOCALAPPDATA": str(profile),
           "TEMP": str(profile), "TMP": str(profile)}
    probe = page.parent / (".filmroom-test-" + str(os.getpid()) + ".html")
    source = page.read_text(encoding="utf-8")
    if stress:
        # A disposable layout fixture only. It reuses the same sample movies,
        # never creates a new video or modifies the real programme.
        fixture = """
const realEntries=CASES.splice(0)
for(let n=1;n<=56;n++){
 const ref=realEntries[(n-1)%realEntries.length]
 CASES.push({...ref,id:n,group:Math.ceil(n/8)})
}
"""
        source = source.replace('const $ = id =>',fixture+'const $ = id =>',1)
    js = (HOME / "browser_test.js").read_text(encoding="utf-8")
    require(not bookmark or re.fullmatch(r"\d+[AB]-\d+", bookmark), "Unexpected bookmark")
    script = (f'<script>const TEST_MEDIA={str(media).lower()}, TEST_BOOKMARK={json.dumps(bookmark)};'
              f'\n{js}\n</script>')
    count = source.count('"movie":')
    command = [browser, "--no-first-run", "--no-default-browser-check", "--disable-background-networking",
               "--disable-sync", "--disable-extensions", "--disable-component-update", "--disable-default-apps",
               "--no-pings", "--host-resolver-rules=MAP * ~NOTFOUND", "--disable-gpu", "--mute-audio",
               "--user-data-dir="+str(profile/"chrome"), "--window-position=3900,60",
               f"--window-size={w},{h}", "--virtual-time-budget="+(str(6_000_000*count) if media else "300000" if bookmark else "18000"),
               "--dump-dom", probe.as_uri()+("#"+bookmark if bookmark else "")]
    handle = probe.open("x",encoding="utf-8")
    try:
        with handle:
            handle.write(source.replace("</body>", script+"</body>"))
        p = subprocess.run(command, capture_output=True, cwd=profile, env=env,
                           creationflags=NO_WINDOW, timeout=max(120,count*9))
    finally:
        probe.unlink(missing_ok=True)
    report = re.search(r'data-result="([^"]+)"', p.stdout.decode("utf-8","replace"))
    require(p.returncode == 0 and report, f"Browser failed: {p.stderr.decode('utf-8','replace')[-1200:]}")
    row = json.loads(unquote(report[1]))
    row["media"] = media
    row["stress"] = stress
    return row


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--edition", default="r05")
    p.add_argument("--only-layout", action="store_true")
    p.add_argument("--stress", action="store_true", help="Check a temporary 56-slot catalogue with the same sample files")
    p.add_argument("sizes", nargs="*", default=["1366x768", "390x844", "844x390", "320x700", "375x812",
                                                "768x1024", "1024x768", "1280x720", "1536x864", "1920x1080"])
    args = p.parse_args()
    require(re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9._-]{0,31}",args.edition) and
            not args.edition.endswith("."), "Bad edition name")
    page = HOME/"editions"/args.edition/"逐案放映.html"
    require(page.resolve().is_relative_to(HOME) and page.is_file(), f"Missing viewer: {page}")
    browser = executable()
    checks = []
    for index, size in enumerate(args.sizes):
        w, h = map(int, size.split("x"))
        result = run(browser, HOME/".test"/"checks", page, w, h, not args.only_layout and index==0)
        print(result, flush=True)
        checks.append(result)
        if args.stress and index<2:
            stress = run(browser, HOME/".test"/"checks", page, w, h, False, True)
            print(stress, flush=True)
            checks.append(stress)
    writej(HOME/"receipts"/args.edition/"viewer.json", checks)
    require(all(c["status"] == "ok" and not c["errors"] for c in checks), "Browser checks incomplete")


if __name__ == "__main__":
    main()
