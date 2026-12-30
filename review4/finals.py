"""Street finale reel. Preserve every video frame from each last round."""
import re
import sys
import movies as m

FILENAME="四案全员撤离.mp4"

def main():
    sys.stdout.reconfigure(encoding="utf8")
    m.TEMP.mkdir(parents=True,exist_ok=True)
    rows=[m.readj(m.receipt(n)) for n in range(13,17)]
    meta=[";FFMETADATA1","title=团伙作案 · 现场版 · 四案全员撤离"]
    concat=["ffconcat version 1.0"]
    streams=[]
    filters=[]
    reference=[]
    chapters=[]
    cursor=0
    for row in rows:
        n=row["id"]
        stats=row["summary"]
        m.require(stats["escaped"]==len(row["rounds"]) and stats["special"] and all(stats["stars"]),f"Not a full escape in {n}")
        start=row["rounds"][-1]["start"]
        frames=row["frames"]-start
        clip=m.CLIPS/row["file"]
        m.require(m.hash_file(clip)==row["checks"]["sha256"],f"Source changed: {clip}")
        title=row["file"][:-4]
        print(title,m.tc(cursor),m.tc(frames),flush=True)
        chapters.append({"id":n,"title":title,"start":cursor,"frames":frames,"source_frame":start})
        meta.extend(["[CHAPTER]","TIMEBASE=1/30",f"START={cursor}",f"END={cursor+frames}","title="+title])
        # The recorder forces a new closed GOP on the first frame of each round.
        # Demux to the corresponding keyframe without scaling or recompressing.
        segment=m.TEMP/f"last{n}.mp4"
        m.ff("-ss",f"{start/m.RATE:.9f}","-i",clip,"-map","0:v:0","-c:v","copy","-an",segment)
        concat.extend(["file '"+segment.name+"'",f"duration {frames/m.RATE:.9f}"])
        digest=m.TEMP/f"{n:02d}.checks"
        hashes=digest.read_text(encoding="ascii").splitlines() if digest.exists() else m.audit(clip,row["frames"])[1]
        reference+=hashes[start:row["frames"]]
        # Cut the game mix at exactly the same picture. Fade the first 80 ms
        # after each hard cut. The ending fade already lives in the source mix.
        mix=m.audio(n) if m.audio(n).exists() else clip
        streams.extend(["-i",mix])
        filters.append(f"[{n-12}:a]atrim=start_sample={start*1600}:end_sample={row['frames']*1600},asetpts=N/SR/TB,afade=t=in:d=0.08[a{n}]")
        cursor+=frames
    filters.append("[a13][a14][a15][a16]concat=n=4:v=0:a=1[a]")
    md=m.TEMP/"finals.ffmetadata"
    listing=m.TEMP/"finals.ffconcat"
    for path,lines in [(md,meta),(listing,concat)]:
        path.write_text("\n".join(lines)+"\n",encoding="utf8")
    target=m.TEMP/"finals.mp4"
    m.ff("-copyts","-f","concat","-safe",0,"-i",listing,*streams,"-f","ffmetadata","-i",md,
         "-filter_complex_threads",2,"-filter_complex",";".join(filters),
         "-map","0:v:0","-map","[a]","-map_metadata",5,"-map_chapters",5,
         "-c:v","copy","-c:a","aac","-b:a","192k","-movflags","+faststart",target)
    info,_,report=m.audit(target,cursor,reference)
    spans=re.findall(r"Chapter #0:(\d+): start ([0-9.]+), end ([0-9.]+)",report.split("Stream mapping:")[0])
    m.require(len(spans)==4,"Chapter count mismatch")
    for (i,a,b),c in zip(spans,chapters,strict=True):
        m.require(int(i)==c["id"]-13 and abs(float(a)*30-c["start"])<0.05 and abs(float(b)*30-c["start"]-c["frames"])<0.05,"Invalid excerpt timing")
    info["chapters"]=chapters
    info["source_frames_verified"]=True
    target.replace(m.OUT/FILENAME)
    m.writej(m.PROOF/"highlights.json",info)
    (m.PROOF/"highlights.log").write_text(report,encoding="utf8")
    print("Verified",cursor,"frames",m.tc(cursor),info["sha256"])
if __name__=="__main__":main()
