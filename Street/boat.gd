extends "res://rules.gd"
## The duck has two seats and no magic parking brake. A passenger inherits
## the tiller when the driver steps ashore. Ballistic freight can also
## land in the empty stern, regardless of who threw it.
const Tide=preload("res://atlas_tide.gd")
const REACH=2.19
const RADIUS=.754

func begin(s):
    s.show.merge({"wake":[],"helm":[],"changes":0,"first":-1,"down":-1,"captain":-1,"guests":[],
        "deck":-1,"deck_t":-117,"spray":-89,"bump":Vector2.ZERO,"reach":Vector2.ZERO,
        "water":false,"angle":0.,"last_car":s.car.p,"board":-67,"float_dist":0.,
        "swash":Vector2.ZERO,"arrive":-99,"free":false,"banked":false,"airtime":0})
    s.car.driven=false
    s.car.drift=Vector2.ZERO
    for a in s.actors:
        a.cast_off=-230
        a.bank=Vector2.ZERO
        a.aboard=-230
        a.at_helm=false
        a.airseat=-210

func depth(_p):return false
func current(_s,_p):return Vector2.ZERO
func at_dock(_s,_p):return true
func landing(_s,_p):return Vector2.INF
func sail(_s,_p):return true
func seated(s):return s.actors.filter(func(a):return a.ride)

func handle(s,a):
    if a.hand not in ["","loot"] or s.at_van(a):return ""
    if a.p.distance_to(s.car.p)>REACH:return ""
    if seated(s).size()>=2:return ""
    if s.items.loot.owner==-1 and not s.items.loot.get("fixed",false) and a.hand=="" and not s.items.loot.air and s.within(a.p,s.items.loot.p,1.38):
        return "loot"
    return "ride"

func seat(s,a):
    if a.id==s.car.driver:
        if not s.car.loaded and s.at_van(a):return "park"
    return "leave" if landing(s,s.car.p)!=Vector2.INF else ""

func _helm(s,id):
    if id>=0:
        if not s.show.helm.is_empty() and s.show.helm[-1]!=id:
            s.show.changes+=1
            s.event("bell",s.car.p,id)
        if s.show.helm.is_empty() or s.show.helm[-1]!=id:s.show.helm.append(id)
        s.car.driven=true
        s.actors[id].at_helm=true
        s.show.captain=id
        s.show.board=s.tick
        if s.show.first<0:s.show.first=id
    s.car.driver=id

func _board(s,a):
    if a.hand=="loot":
        a.hand=""
        load_deck(s,s.items.loot,a.id)
    a.ride=true
    a.aboard=s.tick
    a.bank=a.p
    if s.car.driver<0:_helm(s,a.id)
    elif not s.show.guests.has(a.id):s.show.guests.append(a.id)
    s.event("car",a.p,a.id)
    a.p=s.car.p

func _leave(s,a,p):
    a.ride=false
    a.p=p
    a.cast_off=s.tick
    a.bank=s.car.p
    s.show.down=a.id
    if s.car.driver==a.id:
        a.at_helm=false
        var mates=seated(s)
        _helm(s,mates[0].id if mates.size() else -1)
    s.event("boost",p,a.id)

func use(s,a,c):
    if not c.use:return false
    if c.target=="ride":
        if a.ride or handle(s,a)!="ride":
            s.deviation(a,"")
            return true
        _board(s,a)
        return true
    if c.target=="leave":
        var p=landing(s,s.car.p)
        if a.ride and p!=Vector2.INF:_leave(s,a,p)
        else:s.deviation(a,"")
        return true
    if a.ride and c.target=="":
        s.event("knock",a.p,a.id)
        return true
    return false

func load_deck(s,o,source):
    var st=s.show
    var boat=s.car
    boat.loaded=true
    st.rolling=boat.vel.length()>1.
    st.catch_tick=s.tick
    st.deck=source
    st.deck_t=s.tick
    st.reach=o.p
    o.owner=-3
    o.air=0
    o.fixed=false
    o.p=boat.p
    o.vel=Vector2.ZERO
    o.height=0.
    s.event("pass",boat.p,source)
    s.event("take",boat.p,boat.driver,"loot")

func receive(s,o):
    if s.car.loaded or o.air>16:return false
    var stern=s.car.p-s.car.dir*.421
    if o.p.distance_to(stern)>1.61:return false
    load_deck(s,o,o.src)
    return true

func vehicle(s,orders):
    var boat=s.car
    var st=s.show
    var wet=depth(boat.p)
    st.water=wet
    var flow=current(s,boat.p) if wet else Vector2.ZERO
    var from=boat.p
    var d=Vector2.ZERO
    var sailing=boat.driver>=0
    if not boat.driven or s.deliverer==boat.driver and sailing:
        boat.vel=Vector2.ZERO
    elif sailing:
        var c=orders[boat.driver]
        d=c.d
        if d.length_squared()>.01:boat.dir=d.normalized()
        var speed=(7.848 if c.run else 5.56) if wet else (7.79 if c.run else 5.52)
        boat.vel=boat.vel.move_toward(d*speed+flow*.169,(17.27 if wet else 19.1)*s.DT)
    else:
        boat.vel=boat.vel.move_toward(flow,(7.32 if wet else 19.1)*s.DT)
        if boat.vel.length()>1.22:boat.dir=boat.dir.lerp(boat.vel.normalized(),.063).normalized()
    var stalled=false
    var before_v=boat.vel
    for axis in 2:
        var p=boat.p
        p[axis]+=boat.vel[axis]*s.DT
        if sail(s,p):
            boat.p=p
        else:
            if absf(boat.vel[axis])>3.5:stalled=true
            boat.vel[axis]*=-.164
    if stalled and s.tick-st.spray>=18:
        st.spray=s.tick
        st.bump=boat.p+before_v.normalized()*.72
        s.event("squash",st.bump,boat.driver)
    var travel=boat.p.distance_to(from)
    boat.dist+=travel
    if wet and travel>.021 and s.tick%3==0:
        st.wake.append([boat.p,boat.dir,s.tick])
    while not st.wake.is_empty() and (st.wake.size()>12 or s.tick-st.wake.front()[2]>35):
        st.wake.pop_front()
    if not sailing:st.float_dist+=travel
    if boat.loaded:s.items.loot.p=boat.p
    if sailing and d.length()>.3:
        st.angle=lerpf(st.angle,boat.vel.cross(d)*.125,.111)
    else:st.angle*=.914
    for a in s.actors:
        if not a.ride:continue
        a.p=boat.p
        a.dir=boat.dir
        if boat.driver!=a.id and orders[a.id].d.length_squared()>.08:a.airseat=s.tick
    return true
