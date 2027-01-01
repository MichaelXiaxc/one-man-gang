extends RefCounted
## One piece of metal, a short run of hot rollers, a shallow trough.
## Heat belongs to the object. Burns and recovery belong to each pair of paws.
const QUENCH=Rect2(-5.78,2.85,3.48,1.79)
const ROLLS=Rect2(-9.95,-5.9,20.36,2.13)
const START=Vector2(9.35,-4.85)

static func begin(s):
    var st=s.show
    st.merge({"heat":1.,"water_at":-200,"splash_pt":QUENCH.get_center(),
        "wet":false,"on_belt":true,"tempered":-1,"burnt":0,"returning":0,
        "glow":0.,"touched":[],"air_chill":0,"belt_at":29,"first_hand":-1})
    for a in s.actors:
        a["hot"]=0.
        a["soaked"]=false
        a["scald"]=-200
    st.glow=1.
    s.conveyor=1

static func cold(s):
    return s.show.heat<=.035

static func pickup(s,a):
    s.show.on_belt=false
    s.conveyor=4
    if s.show.first_hand<0:s.show.first_hand=a.id
    if not s.show.touched.has(a.id):s.show.touched.append(a.id)
    if not cold(s):s.event("sizzle",a.p,a.id)

static func _temper(s,p,actor,water):
    var st=s.show
    st.heat=0.
    if st.tempered>=0:return
    st.wet=water
    st.water_at=s.tick
    st.splash_pt=p
    st.tempered=s.tick
    if water:s.event("splash",p,actor)
    s.event("sizzle" if water else "icehit",p,actor)
    s.event("pass",p,actor,"淬火")

static func _rollers(s,o):
    var st=s.show
    if st.returning>0:
        st.returning-=1
        o.hidden=st.returning>0
        if st.returning==0:
            o.p=START
            o.yaw=0.
            st.belt_at=s.tick+9
            s.event("sizzle",o.p)
        return
    if s.tick>=st.belt_at:
        o.p.x-=.05
        o.yaw=.065*sin(s.tick*.24)
        if o.p.x< -9.7:
            o.hidden=true
            st.returning=45
            s.event("bump",o.p)
    if s.tick==st.belt_at:s.event("sizzle",o.p)

static func handle(s):
    var st=s.show
    var o=s.items.loot
    if st.on_belt:_rollers(s,o)
    var burn=o.owner
    # A throw loses heat on every frame in the air, not on every transfer.
    if not cold(s) and not st.on_belt:
        if o.air>0:
            st.heat=maxf(0.,st.heat-.0145)
            st.air_chill+=1
            if cold(s):_temper(s,o.p,o.src,false)
        elif QUENCH.has_point(o.p):
            _temper(s,o.p,burn if burn>=0 else o.src,true)
        elif o.owner<0:
            st.heat=maxf(0.,st.heat-.0018)
            if cold(s):_temper(s,o.p,o.src,false)
    st.glow=move_toward(st.glow,st.heat,.081)
    for a in s.actors:
        var wet=QUENCH.has_point(a.p)
        if wet and not a.soaked:s.event("splash",a.p,a.id)
        a.soaked=wet
        if a.id!=burn or cold(s):
            a.hot=maxf(0.,a.hot-(.056 if wet else .009))
            continue
        var prev=a.hot
        a.hot=minf(1.01,a.hot+st.heat*.0154)
        if prev<.65 and a.hot>=.65:
            s.event("sizzle",a.p,a.id)
            a.reach=s.tick
        if a.hot>=1.:
            st.burnt+=1
            a.scald=s.tick
            s.event("sizzle",a.p,a.id)
            s._fall(a,-1,-a.dir*.49)
            a.fallen=36
            s.flash=5

static func roller_drift(s,a):
    if ROLLS.has_point(a.p) and s.tick>=s.show.belt_at:
        a.p=s.slide(a.p,Vector2(-.05,0.))
