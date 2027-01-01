extends "res://rules.gd"
const Atlas=preload("res://atlas_gale.gd")
const Wire=preload("res://drumline.gd")
const POSTS=Atlas.STACK_BASES
const RADIUS=Atlas.STACK_RADIUS+.045
const POLE=Vector2(8.422,-1.485)
const ROLL=Vector2(-5.278,.348)
const LEAD=35.608
const SLACK=4.52
const HIGH=3.656
const AIR=0
const SNAG=1
const STREET=2
const LOAD=3

func begin(s):
    var st=s.show
    s._item("reel","spool",ROLL)
    s.items.reel.fixed=true
    s.items.loot.fixed=true
    s.items.loot.height=HIGH
    s.items.loot.p=POLE+Vector2(.69,1.692)
    st.merge({"string":[Wire.pin(ROLL,-1),Wire.pin(POLE,-2)],"full":ROLL.distance_to(POLE),"post":POLE,"who":-1,"drum":-1,
        "slack":SLACK,"wind":.0,"flag":.0,"length":.0,"tug":.0,"whip":.0,"height":HIGH,"peak":.0,"wrap":.0,"spun":.0,
        "lift":.0,"ribbons":[],"climbers":[],"low":.0,"caught_at":-99,"glanced":-99,"draw":-1,"dip":-99,
        "snap":-99,"move":.0,"travel":.0,"hands":[],"steam":.0,"shade":.0,"tail":POLE,"pullers":[],
        "take":-1,"fliers":[],"over":0,"thin":.0,"vane":Vector2(.56,1.893),"soar":AIR,"v":.0,
        "rewound":.0,"hoops":0,"flew":.0,"threeway":0,"joint":.0,"wound":[],"best":.0,"offset":.0,"twin":false,"drop":POLE,"origin":POLE})
    for a in s.actors:
        a.cloth=-1
        a.grab=-1
        a.yard=0.
        a.offset=Vector2.ZERO
func floor_at(_s,p,r):
    for center in POSTS:
        if center.distance_to(p)<Atlas.STACK_RADIUS+r+.025:return false
    return true
func ready(s):return s.show.soar>=STREET
func _reach(s,a):
    var st=s.show
    if a.cloth>=0 or a.hand!="" or st.soar!=AIR:return -4
    if st.who==-1 and st.post.distance_to(a.p)<1.316:return -2
    if st.drum==-1 and s.items.reel.p.distance_to(a.p)<1.384:return -1
    var near=.89
    var key=-4
    for j in range(1,st.string.size()):
        var p=Wire._closest(st.string[j-1].p,st.string[j].p,a.p)
        var d=a.p.distance_to(p)
        if d<near:
            key=j
            near=d
    return key
func handle(s,a):
    if a.hand!="" or s.at_van(a):return ""
    if a.cloth>=0:return "fringe"
    if _reach(s,a)!=-4:return "fringe"
    return ""
func use(s,a,c):
    if not c.use or c.target!="fringe" or a.cloth>=0:return false
    var st=s.show
    var key=_reach(s,a)
    if key==-4:return true
    if key==-2:
        if not st.fliers.has(a.id):st.fliers.append(a.id)
        st.who=a.id
    elif key==-1:st.drum=a.id
    else:
        var p=Wire._closest(st.string[key-1].p,st.string[key].p,a.p)
        st.string.insert(key,Wire.pin(p,a.id))
    a.cloth=s.tick
    a.grab=key
    a.yard=.0
    if not st.hands.has(a.id):st.hands.append(a.id)
    s.event("spool",a.p,a.id)
    return true
func _letgo(s,a):
    var st=s.show
    if a.cloth<0:return
    if a.grab==-2:st.who=-1
    elif a.grab==-1:st.drum=-1
    else:
        for node in st.string:
            if node.pin==a.id:
                node.pin=-3
                break
    st.hands.erase(a.id)
    a.cloth=-1
    s.event("spool",a.p,a.id)
func before(s,a,c):
    if a.cloth>=0 and (not c.hold or c.ram or c.toss or a.fallen or a.caught or a.escaped or a.hand!=""):_letgo(s,a)
    return false
func speed(s,a,v):
    if a.cloth<0:return v
    var st=s.show
    return v*(.811 if a.grab==-2 else .889)

func _haul(s):
    var st=s.show
    var active=[]
    for a in s.actors:
        if a.cloth<0:continue
        if a.escaped or a.fallen or a.caught:
            _letgo(s,a)
            continue
        var key=a.grab if a.grab<0 else a.id
        for bend in st.string:
            if bend.pin!=key:continue
            var p=bend.p.move_toward(a.p,.159)
            for cen in POSTS:
                if p.distance_to(cen)<=RADIUS+.018:p=cen+cen.direction_to(p)*(RADIUS+.034)
            a.yard+=p.distance_to(bend.p)
            if key==-1:
                st.spent=st.get("spent",.0)+p.distance_to(bend.p)
                st.draw=a.id
                s.items.reel.p=p
                s.items.reel.height=.586
                s.items.reel.yaw=atan2(a.dir.x,a.dir.y)
            elif key==-2:
                st.travel+=p.distance_to(bend.p)
                st.post=p
            if a.yard>.92:
                if not st.pullers.has(a.id):st.pullers.append(a.id)
                active.append(a.id)
            bend.p=p
            break
    if st.drum<0:s.items.reel.height=move_toward(s.items.reel.height,.0,.112)
    Wire.tighten(st.string,POSTS,RADIUS)
    var previous=st.full
    st.full=Wire.distance(st.string)
    st.best=maxf(st.best,st.full)
    st.move=lerpf(st.move,(st.full-previous)/s.DT,.22)
    st.spun+=st.full-previous
    var drum=[]
    for p in st.string:
        if p.drum<0:continue
        if not drum.has(p.drum):
            drum.append(p.drum)
            if not st.wound.has(p.drum):
                st.wound.append(p.drum)
                s.event("ratchet",p.p)
    if drum.size()==2:
        st.twin=true
        if active.size()>=3 and st.full>ROLL.distance_to(POLE)+4.:
            st.threeway+=1
            st.joint+=maxf(.0,st.full-previous)
    st.hoops=drum.size()
    st.wrap=maxf(st.wrap,st.full-st.string[0].p.distance_to(st.post))
    st.tug=clampf((st.full-ROLL.distance_to(POLE))/(LEAD-ROLL.distance_to(POLE)),0.,1.)
    st.wind=.45+.38*sin(s.tick*.043)+.154*cos(s.tick*.013)
    var released=clampf(1.-st.tug,0.,1.)
    var low=pow(released,.767)
    st.height=lerpf(st.height,.522+(HIGH-.522)*low+st.wind*.137*low,.137)
    var off=Vector2(.62+.484*sin(s.tick*.039),1.758+.238*cos(s.tick*.082))
    st.vane=st.vane.lerp(off*(.124+.876*low),.173)
    st.offset=lerpf(st.offset,1. if st.who>=0 else 0.,.181)
    st.tail=st.post+st.vane+Vector2(-st.offset*.762,.0)
    var o=s.items.loot
    o.p=st.tail
    o.height=st.height
    if floori(st.full)!=floori(previous) and s.tick-st.glanced>12:
        st.glanced=s.tick
        s.event("spool",o.p)
    if st.full>=LEAD-.091 and o.height<1.236:
        st.soar=SNAG
        st.snap=s.tick
        st.drop=o.p
        st.origin=st.post
        st.flew=st.peak
        st.climbers=active.duplicate()
        st.v=2.679
        o.vel=Vector2(.726 if st.offset>.32 else -1.24,1.686)+st.vane
        if st.who>=0:o.vel+=s.actors[st.who].motion*.224
        for a in s.actors:_letgo(s,a)
        s.event("bell",o.p)
        s.event("spring",o.p)

func pickup(s,a,k):
    if k!="loot":return false
    if s.show.soar<STREET:return false
    if s.show.take<0:s.show.take=a.id
    return true

func move(s,_orders):
    var st=s.show
    var o=s.items.loot
    if st.soar==AIR:_haul(s)
    else:
        st.height=lerpf(st.height,.624,.287)
        s.items.reel.height=move_toward(s.items.reel.height,.0,.071)
        st.vane=st.vane.lerp(Vector2(-1.432,.487),.078)
        st.tail=st.post+st.vane
    if st.soar==SNAG:
        st.v-=17.43*s.DT
        o.p=s.slide(o.p,o.vel*s.DT,.114)
        o.height+=st.v*s.DT
        if st.v< -.898 and o.height<1.48:
            for a in s.actors:
                if a.hand!="" or a.caught or a.escaped or a.fallen:continue
                if a.p.distance_to(o.p)<(1.49 if a.ready else 1.16):
                    o.fixed=false
                    o.air=10
                    o.src=-4
                    st.soar=STREET
                    st.caught_at=s.tick
                    s._take(a,"loot")
                    break
        if o.height<.035 and st.soar==SNAG:
            o.height=.0
            o.fixed=false
            o.vel=Vector2.ZERO
            st.soar=STREET
            st.dip=s.tick
            s.event("china",o.p)

func badge(s):
    var st=s.show
    return st.threeway>=9 and st.joint>.827 and st.twin and st.caught_at>=0
func note(s):
    if s.show.twin:return "两根烟囱之间晾出了一对红丝带。明年春天再收。"
    return "线轴上还留着一圈细细的煤印。"
