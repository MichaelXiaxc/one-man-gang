"""Street recording and offline publication.
From the workspace root on Windows with Godot 4.7.2 and FFmpeg:
    python3.13 review4/movies.py all
    python3.13 review4/movies.py record 1 2    # optional selective re-render
    python3.13 review4/movies.py join          # refresh compilation + viewer
    python3.13 review4/finals.py               # four final rounds, lossless video copy
GODOT and FFMPEG may point to executable paths. Import Street once first.
"""
from __future__ import annotations
from concurrent.futures import ThreadPoolExecutor, as_completed
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time
from pathlib import Path
import projector

SCRIPT=Path(__file__).resolve().parent
ROOT=SCRIPT.parent
GAME=ROOT/"Street"
OUT=ROOT/"现场版"
CLIPS=OUT/"官方解法"
PROOF=SCRIPT/"recordings"
TEMP=SCRIPT/".production"
ALL=tuple(range(1,17))
GODOT=os.environ.get("GODOT") or shutil.which("godot") or str(Path(os.environ.get("LOCALAPPDATA",""))/"Godot"/"4.7.2-stable-win64"/"Godot_v4.7.2-stable_win64_console.exe")
FF=os.environ.get("FFMPEG") or shutil.which("ffmpeg") or next((ROOT/"tools"/"sound"/"venv"/"imageio_ffmpeg"/"binaries").glob("ffmpeg*.exe"),"ffmpeg")
RUNFLAGS=getattr(subprocess,"CREATE_NO_WINDOW",0)
RATE=30

def require(condition,message):
    if not condition:raise RuntimeError(message)

def ff(*args,log="error",timeout=600):
    cmd=[FF,"-hide_banner","-nostats","-nostdin","-loglevel",log,"-y",*args]
    p=subprocess.run(list(map(str,cmd)),creationflags=RUNFLAGS,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=timeout)
    report=p.stdout.decode("utf-8",errors="replace")
    require(p.returncode==0,f"FFmpeg failed: {report[-2000:]}")
    return report

def readj(path):return json.loads(path.read_text(encoding="utf-8"))
def writej(path,data):path.write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
def hash_file(path):
    with path.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()

def inputs():
    sources=[p for p in sorted(GAME.iterdir()) if p.suffix in (".gd",".gdshader",".godot",".tscn")]
    sources.extend(p for p in sorted((GAME/"audio").iterdir()) if p.suffix in (".wav",".ogg",".import"))
    return {p.relative_to(ROOT).as_posix():hash_file(p) for p in sources+[SCRIPT/"record.gd"]}
def tc(frames):
    m,d=divmod(round(frames/RATE*10),600)
    return f"{m:02d}:{d//10:02d}.{d%10}"
def raw(n):return TEMP/f"case{n:02d}.avi"
def audio(n):return TEMP/f"case{n:02d}.flac"
def receipt(n):return PROOF/f"{n:02d}.json"

def capture(n):
    start=time.monotonic()
    tag=f"{n:02d}"
    print(f"Capturing {tag}",flush=True)
    before=inputs()
    log=TEMP/f"case{tag}.log"
    cmd=[str(GODOT),"--path",str(GAME),"--script",str(SCRIPT/"record.gd"),"--write-movie",str(raw(n)),
         "--fixed-fps",str(RATE),"--disable-vsync","--resolution","1280x720","--position","1900,90","--quit-after","7200","--",str(n)]
    with log.open("wb") as f:
        p=subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT,creationflags=RUNFLAGS,timeout=500)
    txt=log.read_text(encoding="utf-8",errors="replace")
    marker=re.findall(r"^S4_OK (\{.*\})\s*$",txt,re.M)
    require(p.returncode==0 and len(marker)==1 and "ERROR:" not in txt,
            f"Native capture {n} failed, see {log}.\n{txt[:1300]}\n{txt[-800:]}")
    row=json.loads(marker[0])
    require(row["id"]==n and row["fps"]==RATE and row["frames"]>60,"Invalid native capture receipt")
    require(row["rounds"][-1]["ticks"]-1==row["win_tick"],"Corrupted final tick")
    require(row["caption_size"]>=17,f"Caption too long in {n}")
    require(not re.search(r'[<>:"/\\|?*]',row["name"]),"Unsafe filename in title")
    row["file"]=f"{tag} {row['name']}.mp4"
    row["sources"]=before
    changes=[name for name,digest in inputs().items() if before.get(name)!=digest]
    if changes:print("Changed during capture",n,changes,flush=True)
    writej(TEMP/f"case{tag}.json",row)
    print(f"Validated {tag} {row['name']} {len(row['rounds'])} rounds, {tc(row['frames'])}, actor {row['winner']:02d}, {time.monotonic()-start:.1f}s capture",flush=True)
    return row

def audit(path,length,digest=None):
    # Decode the complete video, all the audio, and produce one frame checksum
    # per picture. The compilation must preserve the exact sequence of pictures.
    logfile=TEMP/(path.stem+".framemd5")
    report=ff("-threads",3,"-i",path,"-map","0:v:0","-c:v","rawvideo","-threads",2,"-f","framemd5",logfile,
              "-map","0:a:0","-af","volumedetect","-f","null","-",log="info")
    source=logfile.read_text(encoding="ascii")
    require("#tb 0: 1/30" in source and "#dimensions 0: 1280x720" in source,"Incorrect frame timing or dimensions")
    checks=[]
    for line in source.splitlines():
        if line.startswith("#") or not line.strip():continue
        idx,dts,pts,duration,size,frame=line.split(",")
        require(int(pts)==len(checks) and int(duration)==1,f"Timestamp error at frame {len(checks)}")
        checks.append(frame.strip())
    require(len(checks)==length,f"{path.name} has {len(checks)} frames, expected {length}")
    require(len(set(checks))>length*.3,"Too many repeated images")
    if digest is not None:require(checks==digest,"Compilation frames differ from the individual solutions")
    require("1280x720" in report and "30 fps" in report and "48000 Hz, stereo" in report,"Unexpected video format")
    require(not re.search("Error while decoding|Corrupt|Invalid data|non.mono",report,re.I),"Corrupt media detected")
    gain=float(re.search(r"max_volume:\s*([-0-9.]+)",report)[1])
    mean=float(re.search(r"mean_volume:\s*([-0-9.]+)",report)[1])
    require(-34.<gain<0. and -48.<mean<-8.,f"Audio level error: peak {gain} dB, average {mean} dB")
    samples=max(int(k) for k in re.findall(r"n_samples:\s*(\d+)",report))//2
    require(abs(samples-1600*length)<1024,"Audio does not end within one AAC frame of the video")
    return {"peak_db":gain,"mean_db":mean,"samples_per_channel":samples,"bytes":path.stat().st_size,"sha256":hash_file(path),
            "decoded_frames":length,"frame_checksum":hashlib.sha256("".join(checks).encode("ascii")).hexdigest()},checks,report

def sheet(path,row):
    # Exact first title, every round, each operative intervention and success.
    key=[8]
    for r in row["rounds"]:
        key.append(r["start"]+8)
        for e in r["events"]:
            if e["tag"] in ("take","pass","cart","caught","power","save","smash","throw","door","switch","mime","bell"):
                at=e["frame"]+5
                if abs(key[-1]-at)>27:key.append(at)
    key += [row["win_frame"]-4,row["win_frame"]+27]
    if len(key)>18:key=[key[round(i*(len(key)-1)/17)] for i in range(18)]
    key=sorted(set(key))
    selection="+".join(f"eq(n,{frame})" for frame in key)
    vf=f"select='{selection}',scale=440:-2,tile=3x{(len(key)+2)//3}"
    ff("-threads",2,"-i",path,"-vf",vf,"-frames:v",1,"-q:v",2,PROOF/f"{row['id']:02d}.jpg")

def encode(row):
    n=row["id"]
    secs=row["frames"]/RATE
    length=f"{secs:.9f}"
    mp4=TEMP/f"render{n:02d}.mp4"
    starts=",".join(f"{r['start']/RATE:.9f}" for r in row["rounds"])
    vf="scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709:flags=accurate_rnd+full_chroma_int,format=yuv420p"
    # The two overlapping gongs at the theatre need extra AAC peak headroom.
    attenuation = 3.5 if n==7 else 1.25
    af=f"atrim=end_sample={1600*row['frames']},asetpts=PTS-STARTPTS,volume=-{attenuation}dB,afade=t=in:d=0.045,afade=t=out:st={secs-.20:.9f}:d=0.20"
    ff("-threads",2,"-i",raw(n),"-filter_complex_threads",1,"-filter_complex",f"[0:a]{af},asplit=2[clip][lossless]",
       "-map","0:v:0","-map","[clip]","-t",length,"-vf",vf,"-c:v","libx264","-threads",5,"-preset","fast","-crf",16,
       "-force_key_frames",starts,"-forced-idr",1,"-x264-params","open-gop=0:colorprim=bt709:transfer=bt709:colormatrix=bt709",
       "-color_primaries","bt709","-colorspace","bt709","-color_trc","bt709","-c:a","aac","-b:a","192k","-movflags","+faststart",
       "-metadata","title=团伙作案 · 现场版 · "+row['file'][:-4],mp4,"-map","[lossless]","-c:a","flac","-sample_fmt","s16",audio(n))
    row["checks"],checks,_=audit(mp4,row["frames"])
    sheet(mp4,row)
    (TEMP/f"{n:02d}.checks").write_text("\n".join(checks),encoding="ascii")
    mp4.replace(CLIPS/row["file"])
    writej(receipt(n),row)
    print("Ready",row["file"],row["checks"]["bytes"],"bytes",flush=True)
    return row

def join():
    rows=[readj(receipt(n)) for n in ALL]
    meta=[";FFMETADATA1","title=团伙作案 · 现场版 · 十六案官方解法"]
    concat=["ffconcat version 1.0"]
    aud=["ffconcat version 1.0"]
    at=0
    checks=[]
    now=inputs()
    for row in rows:
        n=row["id"]
        changed=sorted(k for k in now if row["sources"].get(k)!=now[k])
        if changed:print(f"{n:02d} source changes since capture",", ".join(changed))
        path=CLIPS/row["file"]
        require(path.is_file() and hash_file(path)==row["checks"]["sha256"],f"Unverified video {path}")
        checks+=(TEMP/f"{n:02d}.checks").read_text(encoding="ascii").splitlines()
        length=row["frames"]
        meta.extend(["[CHAPTER]","TIMEBASE=1/30",f"START={at}",f"END={at+length}","title="+row["file"][:-4]])
        concat.extend(["file '"+path.as_posix().replace("'","'\\''")+"'",f"duration {length/RATE:.9f}"])
        aud.append("file '"+audio(n).name+"'")
        row["start"]=at
        at+=length
    for file,lines in [("chapters.ffmetadata",meta),("clips.ffconcat",concat),("audio.ffconcat",aud)]:
        (TEMP/file).write_text("\n".join(lines)+"\n",encoding="utf-8")
    dest=TEMP/"combined.mp4"
    # AAC priming on the discarded per-clip audio starts before frame 0.
    # Keep absolute video PTS so the demuxer cannot shift the image by 21 ms.
    ff("-copyts","-f","concat","-safe",0,"-i",TEMP/"clips.ffconcat","-f","concat","-safe",0,"-i",TEMP/"audio.ffconcat",
       "-f","ffmetadata","-i",TEMP/"chapters.ffmetadata","-map","0:v:0","-map","1:a:0","-map_chapters",2,"-map_metadata",2,
       "-af","asetpts=N/SR/TB","-c:v","copy","-c:a","aac","-b:a","192k","-movflags","+faststart",dest)
    summary,_,report=audit(dest,at,checks)
    boundaries=re.findall(r"Chapter #0:(\d+): start ([0-9.]+), end ([0-9.]+)",report)
    require(len(boundaries)>=len(ALL),"Missing chapters")
    for i,start,end in boundaries[:len(ALL)]:
        r=rows[int(i)]
        require(abs(float(start)-r["start"]/RATE)<.002 and abs(float(end)-(r["start"]+r["frames"])/RATE)<.002,"Wrong chapter timestamps")
    (PROOF/"compilation.log").write_text("\n".join(x for x in report.splitlines() if any(k in x for k in ["Duration:","Chapter #","title           :","Volume:","mean_volume","max_volume","Video: h264","Audio: aac","frame="]))+"\n",encoding="utf-8")
    dest.replace(OUT/projector.MOVIE)
    writej(PROOF/"compilation.json",summary)
    writej(PROOF/"index.json",rows)
    projector.build(rows)
    print(f"All {len(ALL)} chapters verified, {tc(at)}, {at} frames, {summary['bytes']} bytes")
    for r in rows:print(tc(r["start"]),r["file"],"delivery",tc(r["start"]+r["win_frame"]))

def process(records,jobs,encoder_jobs):
    # Render and encode on independent queues, keeping the GPU and CPU busy.
    failures=[]
    with ThreadPoolExecutor(max_workers=jobs) as render, ThreadPoolExecutor(max_workers=encoder_jobs) as transcode:
        work={render.submit(capture,n):n for n in records}
        pending={}
        for job in as_completed(work):
            try:
                row=job.result()
                pending[transcode.submit(encode,row)]=work[job]
            except Exception as exc:
                failures.append((work[job],str(exc)))
                print("Capture error",work[job],str(exc),flush=True)
        for job in as_completed(pending):
            try:job.result()
            except Exception as exc:
                failures.append((pending[job],str(exc)))
                print("Encoding error",pending[job],str(exc),flush=True)
    require(not failures,repr(failures))
def main():
    sys.stdout.reconfigure(encoding="utf-8")
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("action",choices=["all","record","encode","join","viewer"])
    p.add_argument("cases",type=int,nargs="*")
    p.add_argument("--render-jobs",type=int,default=3)
    p.add_argument("--encode-jobs",type=int,default=2)
    args=p.parse_args()
    n=args.cases or ALL
    require(set(n).issubset(ALL) and len(n)==len(set(n)),"Supply unique case numbers 1 through 16")
    for folder in (TEMP,PROOF,CLIPS):folder.mkdir(parents=True,exist_ok=True)
    if args.action in ["record","all"]:process(n,args.render_jobs,args.encode_jobs)
    if args.action=="encode":
        for i in n:encode(readj(TEMP/f"case{i:02d}.json"))
    if args.action in ["join","all"]:join()
    if args.action=="viewer":projector.build(readj(PROOF/"index.json"))
if __name__=="__main__":main()
