extends "res://rules.gd"
## Constant pressure nozzles. Water can clean, accelerate and deflect.
## A loose gun skids the other way until it burns through the residual water.
const GUNS=["jet","spout"]
const WEST=Vector2(-6.49,-5.32)
const EAST=Vector2(8.61,.49)
const FLOW=6.9
func begin(s):
    s._item("saloon","car",s.items.loot.p)
    var car=s.items.saloon
    car.fixed=true
    car.yaw=-PI*.5
    s.items.loot.fixed=true
    s.items.loot.height=1.15
    s.items.cart.hidden=false
    s.items.cart.p=Vector2(-6.91,3.79)
    s._item("jet","hose",EAST)
    s._item("spout","hose",WEST)
    for k in GUNS:
        var g=s.items[k]
        g.flow=0
        g.dir=Vector2.LEFT if k=="jet" else Vector2.DOWN
        g.yaw=atan2(g.dir.x,g.dir.y)
        g.hit=""
        g.end=g.p
        g.drop=-300
        g.wet=0
    s.show.merge({"soot":1.,"bump":-65,"wet":-40,"release":-99,"masters":[],"carted":false,
        "drift":0.,"slips":0,"turn":0.,"bank":Vector2.ZERO,"pop":Vector2.ZERO,
        "rubber":0,"caught_by":-1,"polish":-1,"twist":0.,"hops":-40,"tyres":[]})

func pickup(s,a,k):
    if k=="loot":
        if s.items.loot.fixed:return false
        if s.items.loot.air>0:s.show.caught_by=a.id
    if k in GUNS:
        var gun=s.items[k]
        gun.flow=1
        gun.drop=-250
        gun.src=a.id
        gun.vel=Vector2.ZERO
        s.event("splash",a.p,a.id)
    return true

func thrown(s,a,k,_forced):
    if k not in GUNS:return
    var g=s.items[k]
    g.dir=a.dir
    g.yaw=atan2(a.dir.x,a.dir.y)
    g.drop=s.tick
    g.flow=3 if g.air else 2
    if g.air==0:g.vel=-g.dir*1.05

func lands(s,k,o):
    if k not in GUNS:return false
    o.height=0.
    o.vel=-o.dir*3.62
    s.event("splash",o.p,o.src)
    return true

func can_catch(s,_a,o):
    return o.kind!="luckycat" or s.tick-s.show.release>=7

func before(s,a,_c):
    if a.hand in GUNS:
        var kick=1.12 if s.items[a.hand].hit!="" else .63
        a.p=s.slide(a.p,-a.dir*kick*s.DT)
    return false

func can_shove(s,a):
    return a.hand=="" and s.within(a.p,s.items.saloon.p,1.94)

func shove(s,a):
    if not can_shove(s,a) or s.near_cart(a):return false
    var car=s.items.saloon
    var n=a.p.direction_to(car.p)
    if n==Vector2.ZERO:n=a.dir
    car.vel+=(n*.6+a.dir*.4)*3.66
    s.show.twist+=n.cross(a.dir)*.78
    s.event("horn",car.p,a.id)
    return true

func _stream(s,g,car):
    var t=s.tick
    var st=s.show
    var nozzle=s.actors[g.owner] if g.owner>=0 else null
    if g.owner>=0:
        g.dir=nozzle.dir
        g.p=nozzle.p
        g.yaw=atan2(g.dir.x,g.dir.y)
    elif g.flow and g.air==0:
        if t-g.drop>249:g.flow=0
        g.p=s.slide(g.p,g.vel*s.DT,.165)
        g.vel=lerp(g.vel,-g.dir*(.63 if g.flow==2 else 2.2 if g.flow==3 else 0.),.065)
    var preview=g.flow==0 and g.src<0 and posmod(t,134)<24
    g.wet=1 if g.flow else (2 if preview else 0)
    g.hit=""
    if not g.wet:return
    var origin=g.p
    var d=g.dir
    var reach=2.07 if preview else FLOW
    var from=origin+d*(.94 if g.owner>=0 else .52)
    var target=from+d*reach
    for i in 24:
        var p=from.lerp(target,(i+1)/24.)
        if not s.can_move(p,.04):
            target=p
            g.hit="wall"
            break
    var len=from.distance_to(target)
    var other
    for key in ["saloon","cart"]:
        var a=s.items[key]
        var r=1.25 if key=="saloon" else .728
        var along=(a.p-from).dot(d)
        var across=absf((a.p-from).cross(d))
        if across>=r or along<-.51 or along>len+r:continue
        var near=maxf(.03,along-sqrt(r*r-across*across)*.632)
        if near>len:continue
        len=near
        g.hit=key
    for a in s.actors:
        if a.id==g.owner or a.escaped or a.fallen or a.caught:continue
        var delta=a.p-from
        if delta.dot(d)>.18 and delta.dot(d)<len and absf(delta.cross(d))<.617:
            other=a
            len=delta.dot(d)
            g.hit="actor"
    g.end=from+d*len
    if preview or g.air>0:return
    if g.hit=="actor":
        other.p=s.slide(other.p,d*3.8*s.DT)
        other.rest=0
        if other.hand!="":s.items[other.hand].p=other.p
    elif g.hit=="cart":
        s.items.cart.vel=(s.items.cart.vel+d*24.*s.DT).limit_length(8.1)
        s.items.cart.src=g.src
    elif g.hit=="saloon":
        if not st.masters.has(g.src):
            st.masters.append(g.src)
            s.event("splash",car.p,g.src)
        st.wet=t
        st.bank=g.end
        if st.soot>0.:
            st.soot=maxf(0.,st.soot-.029)
            if st.soot<=0.:
                st.polish=t
                s.event("prism",car.p,g.src)
        st.twist+=clampf((g.end-car.p).cross(d)*.13,-.153,.153)
        car.vel=(car.vel+d*17.5*s.DT).limit_length(7.53)
        if t%56==0:s.event("splash",car.p,g.src)

func _shock(s,car,impact,hit_cart):
    var st=s.show
    var t=s.tick
    if t-st.bump<10 or impact.length()<1.06:return
    st.bump=t
    st.hops=t
    st.pop=car.p
    var o=s.items.loot
    if st.soot<=0. and impact.length()>=3.34 and o.fixed:
        o.air=31
        o.height=1.18
        o.p=car.p
        o.vel=(impact*.61+car.vel*.16).limit_length(7.2)
        o.src=-4
        o.fixed=false
        st.release=t
        st.carted=hit_cart
        s.event("spring",o.p)
    elif impact.length()>=4.:
        st.rubber+=1
        s.event("horn",car.p)
    else:s.event("squash",car.p)

func move(s,_orders):
    var st=s.show
    var car=s.items.saloon
    var cart=s.items.cart
    for k in GUNS:_stream(s,s.items[k],car)
    var old=car.p
    var impulse=Vector2.ZERO
    var v=car.vel
    for axis in [Vector2.RIGHT,Vector2.DOWN]:
        var off=axis*car.vel.dot(axis)
        var p=car.p+off*s.DT
        if s.can_move(p,.969):car.p=p
        else:
            impulse+=off
            car.vel-=off*1.443
    st.drift+=car.p.distance_to(old)
    var hit_cart=false
    if car.p.distance_to(cart.p)<1.739:
        var normal=car.p.direction_to(cart.p)
        var hit=(car.vel-cart.vel).dot(normal)
        if hit>.01:
            impulse+=normal*hit
            hit_cart=true
            car.vel-=normal*hit*.89
            cart.vel=(cart.vel+normal*hit*.69).limit_length(6.9)
            cart.hit=[]
            st.twist+=v.cross(normal)*.27
    _shock(s,car,impulse,hit_cart)
    if car.vel.length()>1.:
        car.yaw=lerp_angle(car.yaw,atan2(car.vel.x,car.vel.y),.101)
        if s.tick%6==0:
            st.tyres.append(Vector3(car.p.x,car.yaw,car.p.y))
            if st.tyres.size()>12:st.tyres.pop_front()
    st.twist*=.867
    st.turn=lerpf(st.turn,clampf(st.twist,-1.,1.),.11)
    car.yaw-=.053*st.turn
    car.vel=car.vel.move_toward(Vector2.ZERO,s.DT*1.42)
    var o=s.items.loot
    if o.fixed:o.p=car.p
    for a in s.actors:
        if a.caught or a.escaped or a.fallen>0:continue
        if a.p.distance_to(car.p)<1.03:
            var n=car.p.direction_to(a.p)
            a.p=s.slide(a.p,n*(1.031-car.p.distance_to(a.p)))
            if car.vel.dot(n)>4.5 and s.tick-st.release>42:
                s._fall(a,-1,n)
                st.slips+=1
            if a.hand!="":s.items[a.hand].p=a.p

func badge(s):return s.show.masters.size()>=2 and s.show.carted and s.show.caught_by>=0
func note(s):
    if s.show.carted:return "洗车卡的余额没有变。购物车的轮胎却抛了光。"
    return "车主对清洗效果十分满意。他还没数车里的摆件。"
