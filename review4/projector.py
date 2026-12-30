"""Build a self-contained, file:// compatible projector beside the MP4s."""
from pathlib import Path
import html,json
BASE=Path(__file__).resolve().parent
DEST=BASE.parent/"现场版"
MOVIE="十六案官方解法.mp4"
# Give each clip a small lead-in when seeking to an instantaneous action.
# Names come from the real simulation events, never manual estimates.
EVENTS={
    "caught":("被捕",1),"save":("拦截",1),"pass":("接力",2),
    "power":("断电",1),"mime":("空手预录",1),"smash":("撞墙",2),
    "cart":("推车",4),"car":("上车",4),"throw":("抛出",3),
    "camera":("监控",3),"cat":("接猫",1),"alert":("警报",4),
    "take":("取货",5),"door":("开门",5),"switch":("开关",6),
}
def label(n,e):
    kind,msg=e["tag"],e["text"]
    if n in (13,15) and kind=="boost" and msg=="翻回":return ("翻回",2)
    if n==16 and kind=="exit":return ("同伙撤离",1)
    if kind=="switch" and msg:
        if msg=="出炉":return ("出炉",3)
        if msg=="预备":return ("同伙预告",7)
        return  # The two clock ticks preceding a chime are not switches.
    if kind=="take" and msg=="laser":return ("拿激光笔",2)
    if kind=="take" and msg=="copy":return ("拿赝品",2)
    if kind=="pass":
        if msg=="借力翻墙":return ("翻墙",2)
        if msg=="飞车装货":return ("飞车接货",1)
        if msg=="托琴":return (str(e["id"]+1)+" 号托琴",1)
        if n==16:return ("传给 "+str(e["id"]+1)+" 号",2)
    if n==13 and kind=="cat":
        return {"受惊":("惊猫",1),"转向街口":("转向街口",2),"接住":("接猫",1)}.get(msg)
    if n==14 and kind=="take" and msg=="loot":return ("搬琴",1)
    if kind=="bell":
        if not msg:return
        if "引开保安" in msg:return ("引开保安",1)
        return (msg,2 if "外闸" in msg or "锣" in msg else 3)
    if kind=="take":
        if msg!="loot":return
        if n==6:return ("换画",1)
        if n in (8,10):return ("装车",2)
    if kind=="door":
        if msg=="水冷换轨":return (msg,1)
        if msg=="光幕":return ("遮光",1)
        if msg=="客梯":return ("进电梯",2)
        if msg=="帷幕":return ("帷幕开启",1)
        if msg=="吊桥":return ("吊桥开启",2)
    if kind=="pass" and n in (2,9):return ("接鱼" if n==2 else "接金",1)
    if kind=="save" and "岗亭" in msg:return ("堵岗亭",1)
    if kind=="cat" and e["id"]<0:return
    return EVENTS.get(kind)
def markers(row):
    rounds=row["rounds"]
    times=[(r["start"],f"第 {r['id']} 轮") for r in rounds]
    begins={r["start"] for r in rounds}
    times.append((max(rounds[-1]['start'],row['win_frame']-30),"交货"))
    # Keep the review controls compact. Every round retains its own jump.
    candidates=[]
    for r in rounds:
        last=r is rounds[-1]
        for e in r["events"]:
            name=label(row["id"],e)
            if name is None:continue
            text,rank=name
            # An advance throw can ring the bell on the setup tape as well.
            # Jump to its causal effect on the actual escape instead.
            if row["id"] in (10,12,13,14,15,16) and not last and e["tag"]=="bell":continue
            if row["id"]>=13 and not last and e["tag"] in ("pass","cat","boost","exit"):continue
            if row["id"]==11 and e["tag"]=="pass":
                if not last:continue
                text="中层接钟" if e["id"]==0 else "底层接钟"
            if row["id"]==8 and e["tag"]=="car" and last and e["id"]==0:text,rank="搭车",1
            t=max(r["start"],e["frame"]-21)
            candidates.append((rank,t,text))
    used=set()
    for rank,t,title in sorted(candidates):
        cap={11:4,13:5,14:6,15:6,16:8}.get(row["id"],3)
        if len(times)>=max(6,len(rounds)+cap):break
        if title in used or any(abs(t-u)<(15 if rank<=2 and (u in begins or label=="交货" or row["id"]>=13) else 33) for u,label in times):continue
        used.add(title)
        times.append((t,title))
    return sorted(times)
def timing(row,r,cursor):
    # Frame in the cinema and tick on the clock differ after a rewind or hit stop.
    # Values on the chips always use the same remaining time as the live HUD.
    targets={"exit":"撤离","descend":"翻回","deliver":"确认交货","help":"托琴",
             "ride":"上车","loot":"取货","cone":"拿路锥","screen":"举画","laser":"拿激光笔",
             "load":"装车","swap":"换画","socket":"拔电源","boost":"搭手或借力"}
    return [[cursor+b["frame"],b["key"],f"{row['limit']-b['t']/row['hz']:.2f}",targets.get(b["target"],"")]
            for b in r["buttons"]]
def pack(rows):
    data=[]
    cursor=0
    for row in rows:
        assert row["id"]==len(data)+1
        data.append({
            "id":row["id"],"title":row["name"],"start":cursor,"frames":row["frames"],
            "file":"官方解法/"+row["file"],
            "rounds":[[cursor+r["start"],r["mask"],text,timing(row,r,cursor)] for r,text in zip(row["rounds"],row["notes"],strict=True)],
            "shots":[[cursor+t,text] for t,text in markers(row)],
        })
        cursor+=row["frames"]
    assert len(data)==16
    return data
def html_page(rows):
    data=pack(rows)
    values={
        "__SOURCE__":html.escape(MOVIE),
        "__SINGLE__":html.escape(data[0]["file"]),
        "__DATA__":json.dumps(data,ensure_ascii=False,separators=(",",":")).replace("</","<\\/"),
    }
    template=(BASE/"projector.template.html").read_text(encoding="utf-8-sig")
    for k,v in values.items():template=template.replace(k,v)
    return template
def build(rows):
    assert (DEST/MOVIE).is_file()
    for r in rows:assert (DEST/"官方解法"/r["file"]).is_file()
    file=DEST/"逐案放映.html"
    file.write_text(html_page(rows),encoding="utf-8")
    return file
if __name__=="__main__":
    rows=json.loads((BASE/"recordings"/"index.json").read_text(encoding="utf-8"))
    print(build(rows))
