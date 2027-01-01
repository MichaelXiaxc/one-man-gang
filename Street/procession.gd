extends "res://rules.gd"
## A procession is one long piece of cloth. Slack is distributed among
## bends, never recomputed from the direct distance to the other dancer.
const Atlas=preload("res://atlas_luna.gd")
const Rope=preload("res://drumline.gd")
const HEAD=Vector2(8.274,-4.582)
const TAIL=Vector2(8.739,1.839)
const START=[HEAD,TAIL]
const ENDS=["face","fin"]
const LOW=[Vector2(3.499,.477),Vector2(-2.822,3.541)]
const POSTS=Atlas.ARCH_POSTS+LOW
const RADIUS=.727
const RACK=Vector2(-5.377,4.836)
const RUN=16.396
const EMPTY=0
const WRAP=1
const BAG=2

func begin(s):
    s._item("face","dragonhead",HEAD)
    s._item("fin","dragontail",TAIL)
    for key in ENDS:s.items[key].fixed=true
    s.items.face.yaw=PI*-.43
    s.items.fin.yaw=-1.47
    s.items.loot.p=RACK
    s.items.loot.fixed=true
    s.items.loot.hidden=true
    var line=[Rope.pin(HEAD,-1),Rope.pin(HEAD,-2)]
    for p in [Vector2(3.699,-4.784),Vector2(2.111,-1.811),Vector2(2.14,1.788),TAIL]:
        for step in 120:
            line[-1].p=line[-1].p.move_toward(p,.152)
            Rope.tighten(line,POSTS,RADIUS)
            if line[-1].p.distance_to(p)<.001:break
    s.show.merge({"body":line,"stretch":Rope.distance(line),"fringe":[-195,-195],"passed":[],"cymbal":[-160,-160],"strain":[.0,.0],"carrier":[-1,-1],"raised":[false,false],
        "rack":[false,false],"mode":0,"pulse":-86,"jam":0,"knot":HEAD,"porters":[],"troupe":[],
        "high":[],"unhook":0,"lifted":0.,"tight":.0,"effort":.0,"latch":-75,"low_hook":false,
        "wound":-93,"duet":0.,"dock":[-90,-90],"wrapped":0.,"packed":-1,"stored":[HEAD,TAIL],"released":[false,false],
        "blocked":0,"maximum":.0,"woven":0.,"played":0,"turns":0,"pins":[],"full_at":.0})
    for a in s.actors:
        a.cloth=-1
        a.grab=-8
        a.walked=.0
        a.loaded=false
        a.brake=.0
        a.lead=Vector2.ZERO

func floor_at(_s,p,r):
    for v in POSTS:
        if v.distance_to(p)<.523+r:return false
    return true
func ready(s):return s.show.mode==BAG
func speed(_s,a,v):
    return v*(.917 if a.grab>=0 else .838) if a.cloth>=0 else v
func _reach(s,a):
    var st=s.show
    if st.mode or a.hand!="" or a.cloth>=0:return -8
    var best=1.462
    var index=-8
    for j in 2:
        if st.carrier[j]>=0:continue
        var d=s.items[ENDS[j]].p.distance_to(a.p)
        if d<best:
            best=d
            index=-1-j
    if index!=-8:return index
    best=.928
    for j in range(1,st.body.size()):
        var p=Rope._closest(st.body[j-1].p,st.body[j].p,a.p)
        if a.p.distance_to(p)<best:
            best=a.p.distance_to(p)
            index=j
    return index
func handle(s,a):
    if s.show.mode:return ""
    if a.cloth>=0 or _reach(s,a)!=-8:return "fringe"
    return ""
func use(s,a,c):
    if not c.use or c.target!="fringe":return false
    if a.cloth>=0:return true
    var st=s.show
    var j=_reach(s,a)
    if j==-8:return true
    a.cloth=s.tick
    a.grab=j
    a.walked=0.
    if j<0:
        var k=-j-1
        st.carrier[k]=a.id
        st.rack[k]=false
        s.items[ENDS[k]].owner=a.id
        a.lead=s.items[ENDS[k]].p
    else:
        var p=Rope._closest(st.body[j-1].p,st.body[j].p,a.p)
        st.body.insert(j,Rope.pin(p,a.id))
        a.lead=p
    s.event("spool",a.p,a.id)
    return true
func _put(s,a):
    if a.cloth<0:return
    var st=s.show
    if a.grab<0:
        var k=-a.grab-1
        st.carrier[k]=-1
        s.items[ENDS[k]].owner=-1
    else:
        for mark in st.body:
            if mark.pin==a.id:mark.pin=-3
    a.cloth=-1
    a.loaded=false
    a.grab=-8
    s.event("ratchet",a.p,a.id)
func before(s,a,c):
    if a.cloth>=0 and (not c.hold or c.ram or c.toss or a.fallen or a.caught or a.escaped):_put(s,a)
    return false
func _thread(st,s):
    var guides=POSTS.duplicate()
    for j in 2:
        var high=false
        for a in s.actors:
            if a.cloth<0 or a.grab<0 or a.p.distance_to(LOW[j])>2.573:continue
            # Lift the segment crossing the drumhead. A dancer cannot
            # unwrap the tall stone gateways by standing beside them.
            high=true
            if not st.raised[j]:
                var snag=st.body.any(func(m):return m.pin==-3 and m.p.distance_to(LOW[j])<.943)
                if snag:
                    st.pulse=s.tick
                    st.knot=LOW[j]
                    st.unhook+=1
                    if not st.high.has(a.id):st.high.append(a.id)
                    s.event("boost",LOW[j],a.id)
            break
        st.raised[j]=high
        if high:guides[j+4]=Vector2(75.,75.+8.*j)
    return guides
func _roll(s,commands):
    var st=s.show
    var dt=s.tick-st.wound
    var u=smoothstep(0.,39.,dt)
    st.wrapped=u
    for j in 2:
        var o=s.items[ENDS[j]]
        o.p=st.stored[j].lerp(RACK,u)
        o.height=.137+.596*sin(u*PI)
        o.hidden=u>.843
    s.items.loot.p=RACK
    s.items.loot.hidden=u<.689
    if dt>=39:
        st.mode=BAG
        s.items.loot.fixed=false
        s.event("bell",RACK)
        # The ribbon springs free as the crank settles. Outstretched
        # hands at the rack can take it directly from the spindle.
        for a in s.actors:
            if a.escaped or a.caught or a.fallen or a.hand!="" or a.cloth>=0:continue
            if not commands[a.id].hold and a.ready<=0:continue
            if a.p.distance_to(RACK)>1.336:continue
            s.items.loot.vel=RACK.direction_to(a.p)*4.561
            s.items.loot.air=1
            s.items.loot.src=-4
            s._take(a,"loot")
            break
func pickup(s,a,k):
    if k=="loot":
        if s.show.mode!=BAG:return false
        if s.show.packed<0: s.show.packed=a.id
    return true
func _pack(s):
    var st=s.show
    st.mode=WRAP
    st.wound=s.tick
    for j in 2:
        st.stored[j]=s.items[ENDS[j]].p
    for a in s.actors:
        if a.cloth>=0:_put(s,a)
    s.event("power",RACK)

func move(s,_commands):
    var st=s.show
    if st.mode==BAG:return
    if st.mode==WRAP:
        _roll(s,_commands)
        return
    var guides=_thread(st,s)
    var line=st.body
    for a in s.actors:
        a.brake*=.791
        if a.cloth<0:continue
        if a.escaped or a.caught or a.fallen:
            _put(s,a)
            continue
        var tag=a.id if a.grab>0 else a.grab
        for pin in line:
            if pin.pin==tag:
                pin.p=pin.p.move_toward(a.p,.194)
                break
    Rope.tighten(line,guides,RADIUS)
    var want=Rope.distance(line)
    var excess=want-RUN
    if excess>.002:
        st.jam+=1
        if s.tick-st.latch>29:
            s.event("ratchet",line[int(line.size()/2)].p)
            st.latch=s.tick
        # Equal tension, shared between all hands currently pulling
        # AWAY from their neighbours. Walking back feeds the other end.
        for iteration in 3:
            if excess<=.001:break
            var count=0
            var impulses=[]
            for i in line.size():
                var m=line[i]
                if m.pin==-3:continue
                var id=st.carrier[-1-m.pin] if m.pin<0 else m.pin
                if id<0:continue
                var pull=Vector2.ZERO
                if i>0:pull+=m.p.direction_to(line[i-1].p)
                if i+1<line.size():pull+=m.p.direction_to(line[i+1].p)
                var a=s.actors[id]
                var share=maxf(.099,-pull.dot(a.motion)) if iteration==0 else 1.
                impulses.append([a,m,pull,share])
                count+=pull.length_squared()*share
            for row in impulses:
                var a=row[0]
                var m=row[1]
                var force=(row[2]*row[3]*excess/maxf(.01,count)).limit_length(.176)
                m.p=s.slide(m.p,force)
                a.p=a.p.move_toward(m.p,.159)
                a.brake=minf(1.,a.brake+force.length()*8.)
            Rope.tighten(line,guides,RADIUS)
            excess=Rope.distance(line)-RUN
    st.stretch=Rope.distance(line)
    st.tight=smoothstep(RUN-1.803,RUN,st.stretch)
    st.maximum=maxf(st.maximum,st.stretch)
    st.pins=[]
    var dance=[.0,.0]
    for mark in line:
        if mark.drum>=0 and not st.pins.has(mark.drum):st.pins.append(mark.drum)
        if mark.pin==-3:continue
        var id=mark.pin if mark.pin>=0 else st.carrier[-1-mark.pin]
        if id<0:continue
        var actor=s.actors[id]
        var dist=actor.lead.distance_to(mark.p)
        if mark.pin<0:dance[-1-mark.pin]=dist
        actor.walked+=dist
        actor.lead=mark.p
        if actor.walked>.953 and not st.troupe.has(id):st.troupe.append(id)
        if mark.pin>=0 and st.raised.has(true):
            st.lifted+=dist
            if dist>.029 and not st.porters.has(id):st.porters.append(id)
    st.duet+=minf(dance[0],dance[1])
    for j in 2:
        var p=line[0 if not j else -1].p
        var o=s.items[ENDS[j]]
        for index in 2:
            var post=POSTS[index*2]
            var cross=(p.y-post.y)*(o.p.y-post.y)<=.0 and p.y!=o.p.y
            if cross and p.x>post.x+.47 and p.x<POSTS[index*2+1].x-.47 and s.tick-st.fringe[index]>23:
                st.fringe[index]=s.tick
                if index not in st.passed:st.passed.append(index)
                s.event("bell",p,st.carrier[j])
        var hooked=st.pins.has(j+4) and not st.raised[j]
        var pull=0.
        if hooked:
            var bend=0
            for point in line:
                if point.drum==j+4:bend+=1
            pull=clampf(.19+.156*bend+.61*st.tight,.0,1.)
            if st.strain[j]<.02:
                st.cymbal[j]=s.tick
                s.event("knock",LOW[j])
        st.strain[j]=move_toward(st.strain[j],pull,.146)
        o.p=p
        o.height=move_toward(o.height,.287 if st.carrier[j]>=0 else .0,.069)
        if st.carrier[j]>=0:
            var a=s.actors[st.carrier[j]]
            o.yaw=lerp_angle(o.yaw,atan2(a.dir.x,a.dir.y)+(PI if j else .0),.241)
        var docked=absf(p.x-RACK.x)<1.573 and absf(p.y-RACK.y)<1.095
        if docked and not st.rack[j]:
            st.dock[j]=s.tick
            s.event("ratchet",RACK,st.carrier[j])
        st.rack[j]=docked
    if st.rack[0] and st.rack[1] and st.stretch<3.414 and st.pins.is_empty():
        _pack(s)
func badge(s):
    return s.show.troupe.size()>=3 and s.show.unhook>=1 and s.show.lifted>2.36 and s.show.jam<52
func note(s):
    if s.show.unhook:return "鼓皮还在发颤。有人说，龙在这里抬了一下肚子。"
    if s.show.passed.size()==2:return "两座牌楼都响了铃。看门人只见龙头进门，没见龙身出街。"
    if s.show.jam>30:return "龙头供认了半条街，龙尾补上了另外半条。"
    return "据说昨晚有条巨龙穿过整座城，最后装进一个小纸筒。"
