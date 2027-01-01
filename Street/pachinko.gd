extends "res://rules.gd"
## Two steel marbles, three moving bumpers and a prize on an elastic cord.
## The spring follows the player, the bumpers follow the clock. Each touch
## resolves using the collision normal and velocities of both participants.
const HUB=Vector2(.61,-.43)
const RAMP=Vector2(8.58,-4.43)
const BALLS=["slug","runner"]
const SPEED=16.9
const DIRECTION=Vector2(-.893753,.448554)
const Rolling=preload("res://rolling.gd")

static func bumper(t,i):
    var angle=t*.0207+i*TAU/3.+.717
    return HUB+Vector2.from_angle(angle)*2.88

func begin(s):
    s._item("slug","steel",RAMP)
    s._item("runner","steel",Vector2(-3.53,3.719))
    for key in BALLS:
        s.items[key].fixed=true
        s.items[key].shot=-99
        s.items[key].last_touch=-99
        s.items[key].trail=[]
        s.items[key].still=0
    s.show.merge({"charge":0.,"winch":-1,"fired":-99,"struck":-99,"gone":false,
        "contact":-99,"banks":0,"touches":[-99,-99,-99],"impact":HUB,
        "score":0,"combo":0,"lastscore":-99,"knocker":-1,"catcher":-1,
        "nope":-90,"bound":true,"spring_ready":true,"drops":[-99,-99,-99],"used":[-1,-1,-1],"cuts":0,"slots":0,
        "raised":0.,"onward":Vector2.ZERO,"draw":0.,"highest":0})
    for a in s.actors:
        a.spring=false
        a.bat=false

func can_shove(s,a):
    if a.hand!="" or a.spring:return false
    for k in BALLS:
        if s.within(a.p,s.items[k].p,1.79):return true
    return false

func handle(s,a):
    if a.hand!="":return ""
    if a.spring:return "draw"
    if s.show.bound and not s.show.gone and s.within(a.p,s.items.loot.p,1.68):return "caged"
    if s.show.spring_ready and s.show.winch==-1 and s.within(a.p,RAMP,1.96):return "draw"
    return ""

func before(s,a,c):
    a.bat=c.hold and not a.spring and a.hand==""
    if not a.spring:return false
    if not c.hold or c.toss or c.ram or s.show.charge>=1.:
        _shoot(s,a)
        return true
    s.show.charge=minf(1.,s.show.charge+1./72.)
    a.dir=DIRECTION
    a.rest=0
    if s.tick%14==0:s.event("ratchet",a.p,a.id)
    return true

func use(s,a,c):
    if not c.use:return false
    if c.target=="draw" and handle(s,a)=="draw":
        s.show.winch=a.id
        s.show.charge=.091
        a.spring=true
        a.dir=DIRECTION
        s.event("spring",RAMP,a.id)
        return true
    if c.target=="caged":
        s.show.nope=s.tick
        s.event("knock",HUB,a.id)
        a.ready=26
        return true
    return false

func _shoot(s,a):
    var st=s.show
    a.strike=14
    a.spring=false
    st.winch=-1
    if st.spring_ready:
        _fire(s,a,s.items.slug,DIRECTION*(12.3+st.charge*10.5))
        st.fired=s.tick
    st.charge=0.

func _fire(s,a,b,v):
    if b==s.items.slug:s.show.spring_ready=false
    b.src=a.id
    b.hit=[]
    b.vel=v
    b.shot=s.tick
    b.last_touch=s.tick
    b.still=0
    s.event("spring",b.p,a.id)

func shove(s,a):
    if a.hand!="":return false
    for key in BALLS:
        var b=s.items[key]
        if not s.within(a.p,b.p,1.79):continue
        a.dir=Rolling.heading(a,b)
        _fire(s,a,b,a.dir*SPEED+a.motion*.18)
        return true
    return false

func pickup(s,a,key):
    if key!="loot":return false
    var st=s.show
    if not st.bound:return true
    if not st.gone:return false
    st.bound=false
    st.catcher=a.id
    st.contact=s.tick
    st.score=mini(st.score+2000*maxi(st.combo,1),99999)
    if st.knocker!=a.id:
        s.passes+=1
        s.event("pass",a.p,a.id)
    s.event("star",a.p,a.id)
    return true

func _award(s,p,id,amount):
    var st=s.show
    st.combo=mini(9,st.combo+1)
    st.highest=maxi(st.highest,st.combo)
    st.score=mini(99999,st.score+amount*st.combo)
    st.lastscore=s.tick
    st.impact=p
    s.event("pinball",p,id)

func _orb(s,b,orders):
    var st=s.show
    if not st.spring_ready and b==s.items.slug and (b.still>61 or s.tick-b.shot>348):
        b.vel=Vector2.ZERO
        b.p=RAMP
        b.trail.clear()
        st.spring_ready=true
        s.event("ratchet",RAMP)
    if b.vel.length_squared()<.091:
        if b.trail.size():b.trail.pop_front()
        b.still+=1
        b.vel=Vector2.ZERO
        return
    b.still=0
    b.trail.append(b.p)
    if b.trail.size()>9:b.trail.pop_front()
    b.yaw+=b.vel.length()/32.
    for axis in [Vector2.RIGHT,Vector2.DOWN]:
        var q=b.p+axis*b.vel.dot(axis)*s.DT
        if s.can_move(q,.329):b.p=q
        else:
            b.vel=b.vel.bounce(axis)*.818
            if b.vel.length()>2.61:
                _award(s,b.p,b.src,50)
                st.banks+=1
    if not st.gone and st.bound and b.p.distance_to(HUB)<1.04 and (b.p-HUB).dot(b.vel)<-.01:
        var n=b.p.direction_to(HUB)
        var energy=b.vel.dot(n)
        b.vel=b.vel.bounce(n)*.45
        st.nope=s.tick
        if energy>5.5:
            st.struck=s.tick
            st.gone=true
            st.onward=n
            st.knocker=b.src
            st.slots+=1
            s.items.loot.src=b.src
            s.items.loot.vel=n*clampf(.685*energy,7.34,14.6)
            _award(s,HUB,b.src,925)
            s.event("shatter",HUB,b.src)
        else:s.event("knock",HUB,b.src)
    for j in 3:
        var centre=bumper(s.tick,j)
        if st.drops[j]>s.tick:
            if st.used[j]!=b.src and b.p.distance_to(centre)<1.047 and b.p.distance_to(HUB)<2.85 and b.vel.dot(b.p-HUB)<0.:
                st.cuts+=1
            continue
        var n=centre.direction_to(b.p)
        var motion=(centre-bumper(s.tick-1,j))*60.
        if b.p.distance_to(centre)>1.063 or n.dot(b.vel-motion)>=0.:continue
        b.p=centre+n*1.073
        b.vel=((b.vel-motion).bounce(n)+motion+n*3.18).limit_length(19.7)
        _award(s,b.p,b.src,275)
        st.touches[j]=s.tick
        st.drops[j]=s.tick+253
        st.used[j]=b.src
        st.banks+=1
    for a in s.actors:
        if a.escaped or a.caught or a.fallen>0 or a.spring or a.hand=="loot":continue
        if a.id==b.src and s.tick-b.last_touch<17:continue
        if not s.within(b.p,a.p,1.17 if orders[a.id].hold else .719):continue
        var n=a.p.direction_to(b.p)
        if n.dot(b.vel)>.0:continue
        if orders[a.id].hold or a.ready>0:
            var aim=a.dir if a.dir.dot(n)>.4 else n
            b.vel=aim*maxf(b.vel.length(),13.3)
            b.src=a.id
            b.last_touch=s.tick
            a.strike=14
            _award(s,b.p,a.id,320)
        else:
            if b.vel.length()>10.7:s._fall(a,b.src,b.vel.normalized())
            b.vel=b.vel.bounce(n)*.54
            s.event("squash",a.p,a.id)
    b.vel=b.vel.move_toward(Vector2.ZERO,2.58*s.DT)

func move(s,orders):
    var st=s.show
    var o=s.items.loot
    if s.tick-st.lastscore>102:st.combo=0
    for key in BALLS:_orb(s,s.items[key],orders)
    var a=s.items.slug
    var b=s.items.runner
    if a.p.distance_to(b.p)<.831 and a.p.distance_to(b.p)>.001 and not st.spring_ready:
        var n=a.p.direction_to(b.p)
        var impulse=n.dot(a.vel-b.vel)
        if impulse>0.01:
            b.vel+=n*impulse*.95
            a.vel-=n*impulse*.95
            if b.src==-1:b.src=a.src
            if a.src==-1:a.src=b.src
            _award(s,a.p,a.src,500)
    if not st.bound or not st.gone:return
    var t=s.tick-st.struck
    var d=o.p-HUB
    var force=d*(-2.87 if t<38 else -6.32)
    o.vel+=force*s.DT
    o.p=s.slide(o.p,o.vel*s.DT,.252)
    o.yaw+=o.vel.length()*.024
    o.height=sin(PI*clampf(t/91.,0.,1.))*.961
    for g in s.actors:
        if g.escaped or g.caught or g.fallen or g.hand!="" or g.spring:continue
        var ready=orders[g.id].hold or g.ready>0
        if t<5 or not s.within(g.p,o.p,1.336 if ready else .834):continue
        var speed=o.vel
        s._take(g,"loot")
        g.give=speed.limit_length(13.)*.022
        return
    if t>97 or (t>48 and (o.p-HUB).dot(st.onward)<.34):
        st.gone=false
        st.bound=true
        o.height=0.
        o.vel=Vector2.ZERO
        o.p=HUB
        st.nope=s.tick
        s.event("magnet",HUB,o.src)

func badge(s):return s.show.knocker!=s.show.catcher and s.show.catcher>=0 and s.show.slots==1
func note(s):return "机台吐出 %d 张兑奖券。工作人员发现奖品已经被领走了。"%int(s.show.score/50)
