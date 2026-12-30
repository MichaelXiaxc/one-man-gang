"""Revalidate the Street export from source, without rendering a new movie.
    python3.13 -B review4/recheck.py
    node review4/viewer_check.cjs
--sim-only runs the game headless without comparing to an in-progress export.
"""
import json, subprocess, sys
import movies as m

def replay():
    cmd=[m.GODOT,"--headless","--path",m.GAME,"--script",m.SCRIPT/"receipt_check.gd"]
    job=subprocess.run([str(p) for p in cmd],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=150,creationflags=m.RUNFLAGS)
    output=job.stdout.decode("utf8",errors="replace")
    m.require(not job.returncode and "ERROR:" not in output,output[-1900:])
    rows=[json.loads(line[len("S4_VERIFY "):]) for line in output.splitlines() if line.startswith("S4_VERIFY ")]
    m.require([r["id"] for r in rows]==list(m.ALL),"Incomplete independent replay")
    return rows

def compare(expected,row,hashes):
    case=row["id"]
    for key in ["id","name","limit","notes","summary","winner","win_tick"]:
        m.require(expected[key]==row[key],f"{case} mismatching {key}")
    m.require(row["sources"]==hashes, f"{case} source digest mismatch: "+str([k for k in hashes if hashes[k]!=row["sources"].get(k)]))
    m.require(row["win_frame"]==row["rounds"][-1]["events"][-1]["frame"],"Missing final event frame")
    m.require(row["frames"]>=row["win_frame"]+60,"Too short final hold")
    for i,(a,b) in enumerate(zip(expected["rounds"],row["rounds"],strict=True),1):
        label=f"{case}.{i}"
        for key in ["id","mask","ticks","caught"]:
            m.require(a[key]==b[key],f"{label} mismatching {key}")
        m.require(a["buttons"]==[[x["t"],x["key"],x["target"]] for x in b["buttons"]],f"{label} button mismatch")
        m.require(a["events"]==[[x["t"],x["tag"],x["id"],x["text"]] for x in b["events"]],f"{label} event mismatch")
        end=b.get("rewind",row["win_frame"])
        for records in [b["buttons"],b["events"]]:
            m.require(all(b["first"]<=p["frame"]<=end for p in records),f"{label} bad frame")
            m.require(all(v["frame"]<=w["frame"] for v,w in zip(records,records[1:])),f"{label} bad order")
    if case==14:
        m.require(any(b["key"]=="E + S" for b in row["rounds"][2]["buttons"]),"Missing third mover E + S")
    return True

def main():
    sys.stdout.reconfigure(encoding="utf8")
    source=m.inputs()
    expected=replay()
    simonly="--sim-only" in sys.argv
    proof=None if simonly else m.readj(m.PROOF/"index.json")
    lines=[]
    rounds=events=buttons=0
    start=0
    for r in expected:
        n=r["id"]
        stat=r["summary"]
        if not simonly:
            row=m.readj(m.receipt(n))
            compare(r,row,source)
            m.require(dict(row,start=start)==proof[n-1],"Index or chapter start mismatch")
            start+=row["frames"]
        m.require(stat["special"],f"Missing special {n}")
        if n>=13:
            m.require(stat["escaped"]==stat["count"] and all(stat["stars"]),f"{n}: not everyone escaped")
        rounds+=len(r["rounds"])
        events+=sum(len(t["events"]) for t in r["rounds"])
        buttons+=sum(len(t["buttons"]) for t in r["rounds"])
        lines.append(f"{n:02d} {r['name']}  rounds={stat['count']}  escaped={stat['escaped']}  stars={sum(stat['stars'])}  special={stat['special']}  actor={r['winner']}  final E tick={r['win_tick']}")
    m.require(source==m.inputs(),"Source changed mid-replay")
    lines.append(f"Replayed all 16 cases, {rounds} rounds, {events} events and {buttons} key markers.")
    if not simonly:
        m.require(start==m.readj(m.PROOF/'compilation.json')['decoded_frames'],"Wrong compilation length")
        lines.append(f"PASS  All game ticks, interactions, events, chapter starts, scores and {len(source)} source file hashes agree with the exported {start} frames.")
        (m.PROOF/"receipt_check.log").write_text("\n".join(lines)+"\n",encoding="utf8")
    print("\n".join(lines))
if __name__=="__main__":main()
