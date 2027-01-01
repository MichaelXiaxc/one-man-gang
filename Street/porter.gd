extends "res://rules.gd"
## Low luggage shuttle. The end stops run under two matching nets.
## A shove sets it moving. A hinged floor kicks the load sideways
## when the buffer is compressed. Neither landing point checks a clock.
const WEST=-4.48
const EAST=5.51
const Z=-.284
const REACH=1.95
static func point(st):return Vector2(st.shuttle,Z)

func begin(s):
    s.show.merge({"shuttle":EAST,"momentum":-5.52,"coupler":-1,"platform":false,
        "dispatched":-146,"tipped":-142,"grind":0.,"odometer":0.,"chit":-1,"station":0.,"boarded":-95,"crosshaul":0.,
        "passengers":[],"tip_count":0,"loader":-1})
static func step_on(st,p):
    return absf(st.shuttle-p.x)<.796 and absf(Z-p.y)<.484
func can_shove(s,a):
    if a.ride or a.brace or a.vault>0.:return false
    if a.hand!="":return step_on(s.show,a.p)
    return s.within(a.p,point(s.show),REACH)
func shove(s,a):
    if not can_shove(s,a):return false
    var st=s.show
    var side=signf(st.shuttle-a.p.x)
    if absf(st.shuttle-a.p.x)<.492:side=signf(a.dir.x)
    if is_zero_approx(side):side=1. if st.shuttle<.51 else -1.
    if st.shuttle<WEST+.16:side=1.
    if st.shuttle>EAST-.16:side=-1.
    st.momentum=clampf(st.momentum*.38+side*5.46+a.motion.x*.147,-8.72,8.72)
    st.coupler=a.id
    a.dir=Vector2(side,0.)
    st.dispatched=s.tick
    s.event("cart",point(st),a.id)
    return true

func handle(s,a):
    if s.show.platform and a.hand=="" and s.within(a.p,point(s.show),1.335):return "loot"
    return ""

func pickup(s,_a,k):
    if k=="loot" and s.show.platform:
        s.show.platform=false
        s.items.loot.fixed=false
    return true

func _on(s,o):
    var d=(o.p-point(s.show)).abs()
    return d.x<1.223 and d.y<.899

func _load(s,o):
    var st=s.show
    st.platform=true
    st.boarded=s.tick
    st.loader=o.src
    o.p=point(st)
    o.air=0
    o.height=.578
    o.vel=Vector2.ZERO
    o.fixed=true
    s.event("squash",o.p,o.src)

func receive(s,o):
    if o.air>10 or o.air<1 or s.tick-s.show.tipped<26 or not _on(s,o):return false
    # A waiting glove reaches above the low tray. The trolley can
    # instead collect a miss, even on a second or third return trip.
    for a in s.actors:
        if a.id!=o.src and not a.escaped and not a.ride and not a.fallen and a.hand=="" and a.p.distance_to(o.p)<1.378:return false
    _load(s,o)
    return true

func lands(s,k,o):
    if k!="loot" or s.tick-s.show.tipped<25 or not _on(s,o):return false
    _load(s,o)
    return true
func thrown(s,_a,k,_forced):
    if k=="loot" and not s.items.loot.air and _on(s,s.items.loot):_load(s,s.items.loot)

func move(s,_orders):
    var st=s.show
    var o=s.items.loot
    var v=st.momentum
    var prior=st.shuttle
    st.shuttle=clampf(prior+v*s.DT,WEST,EAST)
    var length=absf(st.shuttle-prior)
    st.grind+=length
    st.odometer+=st.shuttle-prior
    st.momentum=move_toward(v,0.,.554*s.DT)
    if st.platform:
        if o.owner!=-1:
            st.platform=false
            o.fixed=false
        else:
            o.p=point(st)
            st.crosshaul+=length
    var stop=(v>0. and st.shuttle>=EAST) or (v<0. and st.shuttle<=WEST)
    # A rider standing on the footboard keeps their relative footing.
    # Walking away is enough to dismount. Both low fences lie directly
    # in front of a spring buffer, whose impulse flips the rider as well.
    for a in s.actors:
        if a.escaped or a.caught or a.ride or a.fallen:continue
        if a.vault>0.:
            if a.hand!="":s.items[a.hand].p=a.p
            continue
        if a.brace or absf(prior-a.p.x)>=.796 or absf(a.p.y-Z)>=.484:continue
        if a.motion.length()<1.2 or a.strike==14:
            a.p.x+=st.shuttle-prior
            if a.hand!="":s.items[a.hand].p=a.p
        if not stop or not step_on(st,a.p):continue
        a.start=a.p
        a.land=Vector2(a.p.x,clampf(2.64+absf(v)*.102,2.9,3.39))
        a.launch=s.tick
        a.vault=.001
        a.dir=Vector2.DOWN
        a.rest_hold=1
        a.springboard=-1
        st.passengers.append(a.id)
        s.event("boost",a.p,a.id)
        s.event("spring",a.p,a.id)
    if not stop:return
    st.momentum=0.
    st.tipped=s.tick
    # A vacant floor dislodges the station's two claim checks. Show
    # the arc again on an empty return trip, when the landing is clear.
    var riding=not st.passengers.is_empty() and s.actors[st.passengers.back()].launch==s.tick
    if st.chit<0 or not st.platform and not riding:
        st.chit=s.tick
        st.station=st.shuttle
    s.event("ratchet",point(st),st.coupler)
    if not st.platform:return
    # The cam turns the bed on its long axis. A faster strike buys a
    # little more travel downstage. No auto-load on a braking truck.
    st.platform=false
    o.fixed=false
    o.src=st.coupler
    o.height=.76
    o.air=32
    o.vel=Vector2.DOWN*clampf(9.84+absf(v)*.503,9.9,13.42)
    st.tip_count+=1
    s.event("spring",o.p,st.coupler)
    s.event("throw",o.p,st.coupler,"loot")
func badge(s):
    return s.show.vaults>=2 and s.passes>=3 and s.show.rolling and s.actors.size()>=6 and s.actors.all(func(a):return not a.caught and (a.escaped or a.ride and s.car.loaded or a.id==s.winner and a.p.distance_to(s.VAN)<1.06))
func note(s):
    if not s.show.passengers.is_empty():return "末班车票根被发现夹在行李里。乘务员说，今晚的乘客都坐在行李架上。"
    if s.show.tip_count>0:return "列车员坚持说，行李还在站里。站外的司机说，刚才有件东西自己上了车。"
    return ""
