extends "res://rules.gd"
## A sprung stack of cakes follows the tray. Hard braking or a turn at
## speed can shear the cream. The released tier keeps its momentum.
const Fair=preload("res://cast_fair.gd")
const BOARD=Vector2(5.627,.141)
const HOME=Vector2(7.594,-4.487)
const CURBS=[Rect2(-4.269,-2.329,16.674,.661),Rect2(-12.44,1.936,16.455,.669)]
const FAST=9.481
const SLOW=4.585
const ROLL=.762
const FROST=0
const SKIP=1
const FREE=2
const TOP_Y=1.127
static func bed(car):
    return car.p+car.dir*Fair.TRAY.z+Vector2(car.dir.y,-car.dir.x)*Fair.TRAY.x
func begin(s):
    s.truck=true
    var car=s.car
    car.loaded=false
    car.p=HOME
    car.dir=Vector2.LEFT
    s._item("cream","caketop",BOARD)
    s.items.cream.fixed=false
    s.items.cream.hidden=false
    s.items.cream.height=.75
    s.items.loot.owner=-3
    s.items.loot.p=bed(car)
    s.items.loot.fixed=true
    s.show.merge({"cake":FREE,"staff":-1,"brought":-1,"loose":-79,"launches":0,"tilt":Vector2.ZERO,"cherry":Vector2.ZERO,
        "cradle":Vector2.ZERO,"twist":.0,"steer":.0,"catch_id":-1,"server":-1,"baker":-1,"runner_id":-1,
        "churn":.0,"splats":0,"restacked":-114,"bounce":-69,"tyres":[],"smears":[],"spot":HOME,"wob":.0,
        "carrying":.0,"arc_y":.0,"slip":Vector2.ZERO,"topspeed":.0,"slow":0,"gateau":0,"swirl":0.,"paired":.0,"drivers":{},
        "first":-1,"ski":.0,"lastbrake":-108,"glaze":.0,"joins":0,"bumps":0,"bars":0,"lead":-1,"drift":0.})
    for a in s.actors:
        a.sole=0.
        a.hop_kick=-132

func ready(s):return s.show.cake==FROST
func handle(s,a):
    if a.hand=="cream" and a.p.distance_to(bed(s.car))<1.843:return "glaze"
    if a.hand!="":return ""
    if s.car.loaded and s.car.driver<0 and s.within(a.p,s.car.p,1.842):return "ride"
    var q=s.items.cream
    if not q.hidden and not q.fixed and q.owner==-1 and not q.air and q.p.distance_to(a.p)<1.58:return "cream"
    if s.car.driver>=0 and a.p.distance_to(s.car.p)<2.131 and not s.at_van(a):return "caged"
    return ""
func seat(s,a):
    if a.id==s.car.driver and s.at_van(a) and not s.car.loaded:return "park"
    return "leave"
func can_shove(s,a):
    return not a.ride and s.show.cake==FROST and s.car.driver<0 and a.hand=="" and a.p.distance_to(bed(s.car))<1.614
func shove(s,a):
    if not can_shove(s,a):return false
    _fling(s,a.dir*3.866)
    return true
func use(s,a,c):
    if not c.use:return false
    if c.target=="caged":return true
    if c.target=="ride" and s.car.driver>=0:return true
    if c.target=="glaze":
        if handle(s,a)=="glaze":
            a.hand=""
            _stack(s,a.id,false)
        return true
    return false
func pickup(s,a,k):
    var st=s.show
    if k!="cream":return false
    if st.staff<0:st.staff=a.id
    if st.cake==SKIP:
        st.cake=FREE
        st.catch_id=a.id
        st.first=s.tick
        s.items.cream.fixed=false
    elif s.items.cream.air>0 and s.items.cream.src!=a.id:
        st.runner_id=a.id
        st.joins+=1
    return st.cake==FREE
func _stack(s,id,midair):
    var st=s.show
    var o=s.items.cream
    o.air=0
    o.height=.0
    o.owner=-1
    o.hidden=true
    o.fixed=true
    o.vel=Vector2.ZERO
    st.cake=FROST
    if st.launches==0:st.brought=id
    st.paired=0.
    st.server=id
    st.restacked=s.tick
    st.baker=s.car.driver
    st.glaze=s.car.vel.length() if midair else .0
    st.cradle=Vector2.ZERO
    st.slip=Vector2.ZERO
    st.tilt=Vector2.ZERO
    s.car.loaded=true
    s.event("bell",bed(s.car),id)
    s.event("power",bed(s.car),id)
func _fling(s,vel):
    var st=s.show
    var top=s.items.cream
    st.cake=SKIP
    st.loose=s.tick
    st.arc_y=4.143
    st.launches+=1
    st.lead=s.car.driver
    top.hidden=false
    top.p=bed(s.car)+st.tilt*.217
    top.height=TOP_Y
    top.vel=vel
    top.fixed=true
    top.owner=-1
    top.src=-4
    top.air=0
    s.car.loaded=false
    s.event("spring",top.p,s.car.driver)
func _fizz(s,p):
    var st=s.show
    st.bounce=s.tick
    st.splats+=1
    st.spot=p
    st.smears.append(p)
    s.event("squash",p)
func lands(s,key,o):
    if key=="cream":_fizz(s,o.p)
    return false
func _skim(s,orders):
    var top=s.items.cream
    var st=s.show
    var age=s.tick-st.loose
    var prev=top.p
    var next=s.slide(top.p,top.vel*s.DT,.232)
    for i in 2:
        if absf(next[i]-prev[i])<.0001:top.vel[i]*=-.571
    top.p=next
    st.arc_y-=24.18*s.DT
    top.height+=st.arc_y*s.DT
    if age>=8 and top.height<1.798:
        var who=-1
        var best=1.612
        for b in s.actors:
            if b.ride or b.hand!="" or b.escaped or b.fallen or b.caught:continue
            var d=b.p.distance_to(top.p)
            var r=1.544 if orders[b.id].hold or b.ready else 1.117
            if d<minf(r,best):
                who=b.id
                best=d
        if who>=0:
            top.air=13
            s._take(s.actors[who],"cream")
            return
    if top.height<=.052:
        _fizz(s,top.p)
        top.height=.0
        top.vel=Vector2.ZERO
        top.fixed=false
        st.cake=FREE
func _stabilize(s,before_v):
    var st=s.show
    var car=s.car
    var slow=before_v-car.vel
    var g=slow*60.
    var weight=clampf((before_v.length()-SLOW+.5)/4.7,.0,1.)
    st.cherry=st.cherry.lerp((g*.061).limit_length(1.),.214)
    var shift=g*.011
    if slow.dot(before_v)>0. or absf(slow.cross(before_v))>1.:
        shift+=g*.066*weight
    st.cradle=st.cradle.lerp(shift.limit_length(2.72),.119)
    st.tilt=st.tilt.lerp(st.cradle,.136).limit_length(1.119)
    st.wob=maxf(st.wob,st.tilt.length())
    if st.cake!=FROST or s.tick-st.restacked<50:return
    if slow.length()>3.289 and before_v.length()>6.371:
        st.slip=before_v
    if st.tilt.length()>.584 or st.slip.length()>.6:
        var impulse=st.slip if st.slip.length()>.6 else before_v+st.tilt*2.022
        st.slip=Vector2.ZERO
        _fling(s,impulse.limit_length(8.545))
    elif st.tilt.length()>.438 and s.tick-st.lastbrake>43:
        st.lastbrake=s.tick
        s.event("ratchet",car.p,car.driver)
func vehicle(s,orders):
    var st=s.show
    var car=s.car
    var old=car.p
    var v=car.vel
    var d=Vector2.ZERO
    if car.driver>=0 and s.deliverer!=car.driver:
        var c=orders[car.driver]
        d=c.d
        var top=FAST if c.run else SLOW
        var a=19.85 if d.length()<.01 or v.dot(d)<.36 else 15.282
        car.vel=car.vel.move_toward(d*top,s.DT*a)
    else:
        car.vel=car.vel.move_toward(Vector2.ZERO,s.DT*18.564)
    st.topspeed=maxf(st.topspeed,car.vel.length())
    var bumped=false
    for i in 2:
        var p=car.p
        p[i]+=car.vel[i]*s.DT
        if s.can_move(p,ROLL) and not CURBS.any(func(r):return r.grow(ROLL).has_point(p)):
            car.p=p
        else:
            if absf(car.vel[i])>2.71:bumped=true
            car.vel[i]*=-.219
    if bumped:
        st.bumps+=1
        s.event("squash",car.p,car.driver)
    car.dist+=old.distance_to(car.p)
    if car.driver>=0 and d.length_squared()>.01:
        st.drivers[car.driver]=st.drivers.get(car.driver,.0)+old.distance_to(car.p)
    if st.cake==FROST and car.driver>=0 and car.driver!=st.server and st.server>=0:
        st.paired+=old.distance_to(car.p)
    if car.vel.length()>1.882:
        var yaw=car.dir.angle()
        var turn=angle_difference(yaw,car.vel.angle())
        st.steer=lerpf(st.steer,clampf(turn*1.875,-1.,1.),.324)
        car.dir=Vector2.from_angle(lerp_angle(yaw,car.vel.angle(),.232))
    else:st.steer*=.893
    _stabilize(s,v)
    s.items.loot.p=bed(car)
    for a in s.actors:
        if a.ride:
            a.p=car.p
            a.dir=car.dir
    if car.vel.length_squared()>16. and s.tick%4==0:st.tyres.append([car.p,car.dir,s.tick])
    while not st.tyres.is_empty() and s.tick-st.tyres[0][2]>64:st.tyres.pop_front()
    return true
func move(s,orders):
    var st=s.show
    var t=s.items.cream
    if st.cake==SKIP:_skim(s,orders)
    if st.cake==FREE and t.owner==-1 and t.air>0 and t.air<=23 and t.air>=4 and t.p.distance_to(bed(s.car))<1.396:
        _stack(s,t.src,true)
    for a in s.actors:
        var stepping=not a.ride and CURBS.any(func(r):return r.grow(.174).has_point(a.p))
        a.sole=move_toward(a.sole,.348 if stepping else 0.,.076)
        if a.hand=="cream":st.carrying+=a.motion.length()*s.DT
func badge(s):
    var st=s.show
    return st.splats==0 and st.catch_id>=0 and st.runner_id>=0 and st.server==st.runner_id and st.glaze>1.87 and st.lead>=0 and st.baker>=0 and st.baker not in [st.catch_id,st.runner_id]
func note(s):
    if s.show.joins:return "奶油师傅的空中裱花，连最后一颗樱桃都没落下。"
    if s.show.launches==0:return "车轮压过十几粒彩糖。奶油上的字一笔也没歪。"
    return "切了七层，最后竟然又是一整块。"
