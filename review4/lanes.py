"""Side-by-side gameplay from the two unassisted alley runs."""
import re,subprocess
import movies as m
from pathlib import Path
def make():
    work=m.SCRIPT/".lanes"
    work.mkdir(exist_ok=True)
    src=[]
    for side in [-1,1]:
        file=work/("side"+str(side)+".avi")
        cmd=[m.GODOT,"--path",m.GAME,"--script",m.SCRIPT/"two_lanes.gd","--write-movie",file,
             "--fixed-fps","30","--disable-vsync","--resolution","1280x720","--position","1900,90","--quit-after","520","--",side]
        job=subprocess.run([str(x) for x in cmd],creationflags=m.RUNFLAGS,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=150)
        result=job.stdout.decode("utf8","replace")
        print(result[-850:],flush=True)
        assert "MATCH "+str(side) in result and "ERROR" not in result and not job.returncode
        src.append(file)
    output=m.OUT/"猫巷的两种走法.mp4"
    graph=[]
    for n in range(2):
        graph.append(f"[{n}:v]trim=start_frame=4:end_frame=420,setpts=PTS-STARTPTS,scale=960:540:in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709:flags=lanczos,format=yuv420p[v{n}]")
    graph+=["[v0][v1]hstack=inputs=2,drawbox=x=959:y=0:w=2:h=ih:c=0x101628:t=fill[v]",
            "[1:a]atrim=start_sample=6400:end_sample=672000,asetpts=N/SR/TB,volume=-1.25dB,afade=t=in:d=0.06,afade=t=out:st=13.46:d=0.4[a]"]
    m.ff("-i",src[0],"-i",src[1],"-filter_complex",";".join(graph),"-map","[v]","-map","[a]","-c:v","libx264","-crf",15,"-threads",4,
        "-preset","fast","-color_primaries","bt709","-colorspace","bt709","-color_trc","bt709","-c:a","aac","-b:a","192k","-movflags","+faststart",output)
    log=m.ff("-i",output,"-af","volumedetect","-f","null","-",log="info")
    assert "1920x540" in log and re.search(r"frame=\s*416\b",log) and "max_volume" in log,log[-900:]
    m.ff("-ss",8.35,"-i",output,"-frames:v",1,"-q:v",2,m.SCRIPT/"alleys.jpg")
    print("PASS 416 frames, two matching runs, 1920x540 |",m.hash_file(output))
    for path in src:path.unlink()
if __name__=="__main__":make()

