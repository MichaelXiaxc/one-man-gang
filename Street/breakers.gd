extends "res://boat.gd"
## The same travelling front touches the buoys and the lost globe. A
## pressure front can overtake a drifting object once, never continuously.
const SHORE=Tide.MOON_POOL
const SLIP=Rect2(-7.817,2.063,5.035,5.322)
const START=Vector2(-3.638,3.776)
const ORB=Vector2(.596,-1.591)
const LEFT=Vector2(-2.213,4.34)
const RIGHT=Vector2(4.603,3.737)
const BARRELS=["port","starboard","head"]
const FROM=[Vector2(1.238,5.255),Vector2(6.078,5.112),Vector2(-5.937,-6.318)]
const PERIOD=12
const SWELL=.147
const CIRCLE=.178
const CURB=.406
const MAXAGE=70
const EDGE=Vector2(-4.962,4.38)
const BUOYS=[Vector2(-7.6,-2.1),Vector2(-5.86,-.56),Vector2(-4.13,1.171),Vector2(-2.69,-2.26),
    Vector2(-1.89,-.024),Vector2(-.43,1.423),Vector2(2.93,-1.642),Vector2(4.02,-.414),Vector2(5.324,-3.34),
    Vector2(7.38,-2.435),Vector2(.871,-3.787),Vector2(-4.851,-3.971)]
static func normal(i):return (SHORE[(i+1)%6]-SHORE[i]).orthogonal().normalized()*-1.
static func gap(p,i):return (p-SHORE[i]).dot(normal(i))
static func within(p,r=.0):
    for i in 6:
        if gap(p,i)<r:return false
    return true
static func radius(w,tick):return maxf(0.,float(tick-w.t))*(CIRCLE if w.round else SWELL)
static func height(w,r,unit):
    var force=1.-smoothstep(1.379,9.476 if w.round else 6.998,r)
    if w.round:return force
    return force*(1.-smoothstep(.227,.823,absf(w.axis.dot(unit)-.075)))
static func read(w,tick,p):
    var d=p-w.p
    var r=radius(w,tick)
    var z=d.length()
    if absf(z-r)>1.024:return 0.
    return height(w,r,d.normalized())*(1.-smoothstep(.0,1.024,absf(z-r)))

func begin(s):
    s.car.p=START
    s.car.dir=Vector2.UP
    super.begin(s)
    var o=s.items.loot
    o.p=ORB
    o.height=-.137
    o.fixed=true
    var st=s.show
    st.merge({"waves":[],"impacts":[],"sources":[],"count":0,"craft":0,"shot":0,"crest":0.,
        "stopped":0,"climb":0,"last_wake":-74,"swing":Vector2.ZERO,"shoved":-57,"joined":false,
        "release":-100,"ramp":-1,"bash":-89,"buoys":[],"tide":.0,"kicked":0,"travels":.0,
        "fetch":-1,"chord":0,"collide":-82,"barrel":-93,"tumble":-80,"orb":o.p,"tapped":0,
        "wall":-99,"splash_p":Vector2.ZERO,"surfers":[],"drop":false,"lit":-1,"spin":Vector3.ZERO})
    for i in BARRELS.size():
        var k=BARRELS[i]
        s._item(k,"oakbarrel",FROM[i])
        s.items[k].merge({"fixed":false,"floated":-1,"skating":false,"wet":false,"pole":-1,"roll":.0})
    for p in BUOYS:st.buoys.append({"p":p,"v":Vector2.ZERO,"u":.0,"time":-90})

func depth(p):return within(p)
func floor_at(_s,p,_r):return not within(p,.033)
func current(_s,p):return Vector2(.167*cos(p.y*.69),.224*sin(.94*p.x))
func sail(_s,p):
    if SLIP.has_point(p):return true
    return within(p,.514)
func landing(s,p):
    var result=Vector2.INF
    var dist=2.145
    for i in 6:
        var q=p-normal(i)*(gap(p,i)+.381)
        if p.distance_to(q)<dist and s.can_move(q):
            dist=p.distance_to(q)
            result=q
    if s.can_move(p):return p
    return result

func handle(s,a):
    if a.hand=="":
        var o=s.items.loot
        if not o.fixed and o.owner==-1 and s.within(a.p,o.p,1.446):return "loot"
        for key in BARRELS:
            var b=s.items[key]
            if not b.air and b.owner==-1 and not b.fixed and a.p.distance_to(b.p)<1.221:return key
    return super.handle(s,a)

func _match(s,a):
    var key=""
    var best=1.834
    for k in BARRELS:
        var b=s.items[k]
        if b.owner!=-1 or b.air>0 or b.wet:continue
        var near=a.p.distance_to(b.p)
        if near<best:key=k;best=near
    return key
func can_shove(s,a):return _match(s,a)!=""
func shove(s,a):
    var k=_match(s,a)
    if k=="":return false
    var b=s.items[k]
    var d=a.p.direction_to(b.p)
    if a.p.distance_to(b.p)<.532 or d.length()<.16:d=a.dir
    b.vel=d*9.787
    b.src=a.id
    b.skating=true
    s.event("cart",b.p,a.id)
    return true

func pickup(s,a,k):
    if k=="loot":
        if s.items.loot.fixed:return false
        if s.show.fetch<0:s.show.fetch=a.id
    else:s.items[k].skating=false
    return true
func lands(s,k,o):
    if not within(o.p):return false
    if k=="loot":
        s.show.drop=true
        o.fixed=true
        o.height=-.116
        o.vel*=.34
        s.event("splash",o.p,o.src)
        return true
    _plop(s,o)
    return true

func _new(s,p,dir,force,id,round):
    var st=s.show
    st.waves.append({"p":p,"axis":dir,"t":s.tick,"round":round,"strength":force,"id":id,
        "hit":false,"done":0,"last":s.items.loot.p.distance_to(p)})
func _plop(s,b):
    if b.wet:return
    b.skating=false
    b.pole=b.src
    b.fixed=true
    b.wet=true
    b.height=-.273
    b.floated=s.tick
    b.vel*=.123
    _new(s,b.p,Vector2.ZERO,8.79,b.src,true)
    s.show.barrel=s.tick
    s.show.splash_p=b.p
    s.event("splash",b.p,b.src)

func _casks(s):
    for k in BARRELS:
        var b=s.items[k]
        if b.air or b.owner>=0:continue
        if b.wet:
            var t=s.tick-b.floated
            b.height=-.399-.027*sin(t*.094)+.167*sin(t*.27)*exp(-t*.036)
            var p=b.p+b.vel*s.DT
            if within(p):b.p=p
            b.vel*=.969
        elif b.skating:
            b.p=s.airborne(b.p,b.vel*s.DT)
            b.roll+=b.vel.length()*.035
            b.yaw=atan2(b.vel.x,b.vel.y)
            b.vel*=.977
            if b.vel.length()<.22:b.skating=false
        if within(b.p) and not b.wet:_plop(s,b)

func _front(s,w,o):
    var st=s.show
    var r=radius(w,s.tick)
    for i in st.buoys.size():
        if w.done & (1<<i):continue
        var b=st.buoys[i]
        var delta=b.p-w.p
        if delta.length()>r+.137:continue
        w.done|=1<<i
        var d=delta.normalized()
        var scale=height(w,r,d)*(.33+w.strength*.112)
        b.v+=d*scale*.58
        b.u+=scale*.21
        if scale>.3:b.time=s.tick
    if w.hit or not o.fixed:return
    var offset=o.p-w.p
    var distance=offset.length()
    if distance>r+.322:
        w.last=distance-r
        return
    w.hit=true
    var dir=offset.normalized()
    var g=height(w,r,dir)
    if g<.103:return
    var force=dir*g*w.strength
    if force.dot(o.vel)<-1.7:st.stopped+=1
    if force.dot(o.vel)>3.6:st.climb+=1
    if w.round:st.shot+=1
    else:st.craft+=1
    if w.id>=0 and not st.sources.has(w.id):st.sources.append(w.id)
    if s.tick-st.shoved<17 and w.id!=st.lit:st.chord+=1
    st.lit=w.id
    st.count+=1
    st.impacts.append([s.tick,force,w.id,o.p])
    st.shoved=s.tick
    st.swing=force
    o.vel+=force
    st.tide+=.224*g
    if force.length()>1.34:s.event("knock",o.p,w.id)

func _sea(s):
    var st=s.show
    var boat=s.car
    var o=s.items.loot
    var speed=boat.vel.length()
    if depth(boat.p) and speed>3.417 and boat.driver>=0 and s.tick-st.last_wake>=PERIOD:
        st.last_wake=s.tick
        _new(s,boat.p,boat.vel.normalized(),(speed-2.575)*.623,boat.driver,false)
    for b in st.buoys:
        b.v*=.883
        b.u*=.816
    while st.waves.size() and s.tick-st.waves.front().t>MAXAGE:st.waves.pop_front()
    st.tide*=.831
    for w in st.waves:_front(s,w,o)
    if o.fixed and depth(boat.p) and o.p.distance_to(boat.p)<1.347 and s.tick-st.collide>14:
        var n=boat.p.direction_to(o.p)
        var d=boat.vel.dot(n)-o.vel.dot(n)
        if d>.392:
            o.vel+=n*(d*1.319+.114)
            st.collide=s.tick
            st.kicked+=1
            s.event("squash",o.p,boat.driver)

static func low(p):return p.distance_to(LEFT)<1.569 or p.distance_to(RIGHT)<1.823

func _cast(s,o,i,p,n):
    var st=s.show
    o.fixed=false
    st.release=s.tick
    st.orb=p
    st.ramp=i
    o.air=32
    o.height=.72
    o.src=-4
    var along=o.vel-n*o.vel.dot(n)
    o.vel=-n*4.86+along*.377
    s.event("splash",p)
    s.event("spring",p)

func _orb(s):
    var st=s.show
    var o=s.items.loot
    if not o.fixed:return
    var u=o.vel.limit_length(10.554)
    var p=o.p+u*s.DT
    for i in 6:
        var f=gap(p,i)
        if f>=CURB:continue
        var n=normal(i)
        p+=n*(CURB-f)
        var speed=-u.dot(n)
        if speed<=.0:continue
        if speed>(1.274 if low(p) else 6.164):
            o.p=p
            _cast(s,o,i,p,n)
            return
        if speed>1.07:
            st.bash=s.tick
            st.splash_p=p
            st.tapped+=1
            s.event("squash",p)
        u+=n*speed*1.716
    st.travels+=o.p.distance_to(p)
    o.p=p
    o.vel=u*.9889
    st.crest=maxf(st.crest,u.length())
    st.spin+=Vector3(u.y,0.,-u.x)*.026
    o.height=-.296+.023*sin(s.tick*.081)+clampf(st.tide,.0,.317)
func move(s,_commands):
    _casks(s)
    _sea(s)
    _orb(s)
func badge(s):
    var st=s.show
    return st.shot>0 and st.craft>0 and st.sources.size()>=2 and st.release>=0 and (st.stopped>0 or st.climb>0)
func note(s):
    if s.show.stopped>0 and s.show.shot>0:return "海事处找到了那道逆流。它原来装在一只橡木桶里。"
    if s.show.kicked:return "天文馆要求把月球从碰撞试验中除名。"
    return "直到退潮，水里依然有第二个月亮。"
