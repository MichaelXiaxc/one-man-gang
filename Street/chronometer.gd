extends "res://rules.gd"
## A stolen second. On every stroke the pendulum arrests the object
## it belongs to and anything firmly holding it. A free glove can pluck
## a watch from a brass figure or straight out of the air.
const BEAT=170
const SILENCE=101
const CHIME=Vector2(-6.05,-.03)
const FACE=Vector2(10.04,-5.18)
const EMPTY=-300
func begin(s):
    s.show.merge({"chime":EMPTY,"arrest":-1,"air_stop":false,"struck_at":Vector2.ZERO,
        "held_at":Vector2.ZERO,"fall_time":0,"lifted":0,"minutes":0,"takers":[],
        "shards_at":EMPTY,"resumed":Vector2.ZERO,"snatched":0,"air_pick":0,
        "silences":0,"frozen_ticks":0,"rush":0,"started":-1,"rescuers":[]})
    for a in s.actors:
        a["stopped_at"]=EMPTY
        a["paused"]=false
        a["stiff"]=0.

func before(s,a,c):
    if not a.paused:return false
    # Opening the hands slips the frozen winding stem out of the grip.
    # It stays there, still in the air. A second pair of hands is free
    # to take over before the spring resumes.
    if (c.use or c.toss) and s.tick-a.stopped_at>=9:
        var st=s.show
        var o=s.items.loot
        _free(s)
        st.air_stop=true
        st.fall_time=6
        o.owner=-1
        o.fixed=true
        o.src=a.id
        o.vel=Vector2.ZERO
        o.p=s.slide(a.p,a.dir*.48,.19)
        o.height=.869
        a.release=s.tick
        a.hand=""
        s.event("drop",o.p,a.id,"悬停")
        return true
    a.pace=0.
    a.dash=false
    a.aiming=false
    a.rest=0
    a.stiff=minf(1.,a.stiff+.124)
    return true

func reachable(s,a):
    var st=s.show
    if a.paused or a.hand!="" or a.ride:return false
    if not st.air_stop and st.arrest<0:return false
    if st.air_stop and s.items.loot.src==a.id and a.stopped_at==st.chime:return false
    var p=s.items.loot.p if st.air_stop else s.actors[st.arrest].p
    return s.within(a.p,p,1.79) or (s.items.loot.height>.46 and s.can_catch(a.p,s.items.loot,1.55))

func handle(s,a):
    if a.paused:return "steady" if s.tick-a.stopped_at<9 else "unpin"
    if reachable(s,a):return "unwind"
    return ""

func ready(s):
    return s.show.arrest<0 and not s.show.air_stop

func _free(s):
    var st=s.show
    var o=s.items.loot
    if st.arrest>=0:
        var who=s.actors[st.arrest]
        who.paused=false
        who.stiff=0.
        st.resumed=who.p
        st.arrest=-1
    elif st.air_stop:
        o.air=st.fall_time
        o.fixed=false
        st.air_stop=false
        st.resumed=o.p
    else:return
    st.shards_at=s.tick
    s.event("spring",st.resumed)

func use(s,a,c):
    # An unpin already performed by a second pair of hands still counts.
    if c.use and c.target=="unpin" and s.tick-a.stopped_at<SILENCE and not a.paused:return true
    if (not c.hold and not c.use) or not reachable(s,a):return false
    var st=s.show
    var o=s.items.loot
    var source=st.arrest if st.arrest>=0 else o.src
    if st.arrest>=0:
        var old=s.actors[st.arrest]
        old.hand=""
        old.dash=false
        old.release=s.tick
        o.owner=-1
        o.src=old.id
        st.snatched+=1
        s.passes+=1
        s.event("pass",a.p,a.id,"借一秒")
    else:st.air_pick+=1
    if source!=a.id and a.id not in st.rescuers:st.rescuers.append(a.id)
    _free(s)
    s._take(a,"loot",true)
    return true

func pickup(s,a,key):
    if key!="loot":return true
    var st=s.show
    if st.started<0:st.started=s.tick
    if st.air_stop or st.arrest>=0:return false
    if a.id not in st.takers:st.takers.append(a.id)
    return true

func move(s,_orders):
    var st=s.show
    var o=s.items.loot
    if st.arrest>=0:
        var who=s.actors[st.arrest]
        # The escapement seizes the thief, never the conveyor underneath.
        for belt in s.belts:
            if belt.rect.has_point(who.p):
                who.p=s.slide(who.p,belt.d*8.3*s.DT)
                o.p=who.p
        st.frozen_ticks+=1
        if not who.paused or who.hand!="loot" or who.fallen>0:_free(s)
    if s.tick-st.chime>=SILENCE:_free(s)
    var q=posmod(s.tick,BEAT)
    if q==BEAT-60 or q==BEAT-30:s.event("switch",o.p)
    if q!=0 or not s.tick:return
    st.chime=s.tick
    st.struck_at=o.p
    s.event("bell",o.p,o.owner,"整点")
    st.minutes+=1
    if o.owner>=0:
        var a=s.actors[o.owner]
        if s.deliverer==a.id:return
        st.arrest=a.id
        a.paused=true
        a.stopped_at=s.tick
        a.dash=false
        st.silences+=1
        s.event("ratchet",a.p,a.id,"定格")
    elif o.air>0:
        st.air_stop=true
        o.fixed=true
        st.fall_time=o.air
        o.air=0
        st.silences+=1
        s.event("ratchet",o.p,o.src,"悬停")

func badge(s):
    return s.show.rescuers.size()>0 and s.passes>=2

func note(s):
    if s.show.snatched>1:return "馆长反复核对了摆钟。失窃时，有两秒钟被不同的人领走。"
    if s.show.air_pick>0:return "案发时，天文钟在半空停留了一秒。监控部门坚称没有剪接。"
    if s.show.snatched>0:return "档案显示，嫌疑人曾作为本馆藏品短暂展出。"
    return "墙上的挂钟还在走。没走的那只已经上车。"
