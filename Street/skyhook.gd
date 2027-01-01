extends "res://rules.gd"
## A single degree of freedom pendulum. In the moving frame of the trolley
## inertia always points opposite to the pull. The throat of the hook opens
## when the bed below takes the weight off it.
const TRACK= -.617
const ROPE=2.104
const GRIP= -2.333
const START=5.791
const BED= -8.23
const LENGTH=2.541
const DECK=.919
const BASE=.666
const MIN_X= -8.374
const MAX_X=8.141
const ATTACHED=0
const CRADLE=1
const POP=2
const CARRY=3
const FREE=4
const TOW=.085
static func point(st):return Vector2(st.truck,ROPE)
static func handlebar(st):return Vector2(st.bed,GRIP)
static func bed(st):return Vector2(st.bed,TRACK)
func begin(s):
    for post in [-9.429,9.429]:s.fences.append(Rect2(post-.51,-4.741,1.02,1.532))
    var o=s.items.loot
    o.p=Vector2(START,TRACK)
    o.height=BASE
    o.fixed=true
    var st=s.show
    st.merge({"truck":START,"bed":BED,"speed":.0,"flow":.0,"bar":-1,"cable":-1,"unload":-99,"lifter":-1,
        "roll":.0,"thrower":-1,"matched":-1,"theta":.0,"omega":.0,"sling":ATTACHED,"drop":-99,
        "bangs":0,"last_pad":-99,"dock":-99,"fall":-99,"dir":.0,"residual":.0,"skew":.0,
        "push":.0,"lift":.0,"toe":.0,"anchor":.0,"assist":false,"flight":-99,"vert":.0,
        "strike":-99,"exit":-99,"clink":-99,"band":0.,"spoil":0,"grain":.0,"rolls":.0,
        "catcher":-1,"saver":-1,"held":0,"hit":0,"fast":.0,"hook":-99,"buffer":[],"foot":.0,
        "max_swing":.0,"vibration":.0,"hoist":.0,"bounce":.0,"best":0.,"lifted":-1,"tow_ticks":0,"haul":0.,"porter":-1})
    for a in s.actors:
        a.cloth=-1
        a.haul=0.

func ready(s):return s.show.sling==FREE
func _type(st,a):
    if st.cable==a.id:return 0
    if st.bar==a.id:return 1
    if st.cable<0 and st.sling==ATTACHED and a.p.distance_to(point(st))<1.537:return 0
    if st.bar<0 and a.p.distance_to(handlebar(st))<1.567:return 1
    return -1

func handle(s,a):
    var st=s.show
    if a.hand!="" or s.at_van(a):return ""
    if _type(st,a)>=0:return "fringe"
    if st.sling==CARRY and a.p.distance_to(s.items.loot.p)<1.716:return "loot"
    return ""
func pickup(s,a,k):
    if k!="loot":return true
    var st=s.show
    if st.sling==CARRY:
        st.sling=FREE
        st.lifted=a.id
        s.items.loot.fixed=false
    return st.sling==FREE
func use(s,a,c):
    if not c.use:return false
    if c.target!="fringe":return false
    var st=s.show
    var pick=_type(st,a)
    if pick<0:return true
    a.cloth=s.tick
    if pick==0:
        st.cable=a.id
        st.thrower=a.id
    else:
        st.bar=a.id
        st.lifter=a.id
    s.event("spool",a.p,a.id)
    return true
func before(s,a,c):
    var st=s.show
    if st.cable!=a.id and st.bar!=a.id:return false
    var rear=st.bar==a.id
    var h=handlebar(st) if rear else point(st)
    if not c.hold or c.ram or h.distance_to(a.p)>2.266 or a.caught or a.escaped or a.fallen or a.hand!="":
        a.cloth=-1
        if rear:st.bar=-1
        else:st.cable=-1
        s.event("spool",a.p,a.id)
        return false
    c.d.y=0.
    return false
func speed(s,a,v):
    var st=s.show
    if a.id==st.cable:return v*.913
    if a.id==st.bar:return v*.863
    return v
func _kick(st,a):return a.p.distance_to(handlebar(st))<1.68 or a.p.distance_to(point(st))<1.68
func can_shove(s,a):
    var st=s.show
    return _kick(st,a) or st.sling==ATTACHED and s.items.loot.p.distance_to(a.p)<1.643 and s.items.loot.height<1.14
func shove(s,a):
    var st=s.show
    var o=s.items.loot
    if not can_shove(s,a):return false
    var hand=handlebar(st)
    if st.sling==ATTACHED and o.p.distance_to(a.p)<1.643 and o.height<1.14 and not _kick(st,a):
        st.omega+=1.812*signf(o.p.x-a.p.x+.001)
        st.thrower=a.id
    elif a.p.distance_to(hand)<=1.68:
        st.flow=8.317*(1. if a.p.x<st.bed else -1.)
        st.lifter=a.id
        st.strike=s.tick
    else:
        st.speed=9.227*(1. if a.p.x<st.truck else -1.)
        st.thrower=a.id
        st.clink=s.tick
    s.event("bump",a.p,a.id)
    return true

func _input(s,bar):
    var st=s.show
    var idx=st.bar if bar else st.cable
    var p=st.bed if bar else st.truck
    var v=st.flow if bar else st.speed
    if idx>=0:
        var a=s.actors[idx]
        var target=clampf((a.p.x-p)*17.,-7.108,7.108)
        v=move_toward(v,target,s.DT*(35.74 if bar else 32.228))
        a.dir=Vector2.DOWN if bar else Vector2.UP
    else:v=move_toward(v,.0,s.DT*(5.974 if bar else 4.152))
    if (p+v*s.DT<MIN_X and v<0.) or (p+v*s.DT>MAX_X and v>0.):
        if absf(v)>2.8:s.event("squash",Vector2(p,TRACK),idx)
        v*=-.298
    if bar:
        st.flow=v
        st.bed=clampf(p+v*s.DT,MIN_X,MAX_X)
        st.rolls+=v*s.DT
        if idx>=0 and st.sling in [ATTACHED,CRADLE,CARRY]:
            var amount=absf(st.bed-p)
            st.haul+=amount
            var a=s.actors[idx]
            a.haul+=amount
            if a.haul>.625 and (st.porter<0 or idx!=st.thrower):st.porter=idx
    else:
        st.speed=v
        st.truck=clampf(p+v*s.DT,MIN_X,MAX_X)
        st.roll+=v*s.DT

func _release(s):
    var st=s.show
    st.sling=CRADLE
    st.hook=s.tick
    st.toe=clampf(s.items.loot.p.x-st.bed,-.791,.791)
    st.residual=s.items.loot.vel.x-st.flow
    st.lift=clampf(absf(st.residual)*.067+.087,.112,.327)
    st.flow+=st.residual*.142
    st.matched=st.bar
    st.skew=absf(st.residual)
    st.best=absf(st.flow)
    st.vert=.0
    if st.cable>=0:s.actors[st.cable].cloth=-1
    st.cable=-1
    s.event("ratchet",s.items.loot.p,st.matched)
    s.event("squash",s.items.loot.p,st.lifter)

func move(s,_orders):
    var st=s.show
    var o=s.items.loot
    var initial=st.speed
    var prev=o.height
    _input(s,true)
    _input(s,false)
    var accel=(st.speed-initial)/s.DT
    st.grain=lerpf(st.grain,accel*.003,.167)
    st.lift=lerpf(st.lift,.0,.173)
    var w=st.theta
    st.omega+=(-24.923*sin(w)-accel*cos(w))*s.DT/LENGTH
    st.omega*=.9952 if st.sling==ATTACHED else .961
    st.theta+=st.omega*s.DT
    if absf(st.theta)>1.391:
        st.theta=signf(st.theta)*1.391
        st.omega*=-.347
    if st.sling==ATTACHED:
        st.max_swing=maxf(st.max_swing,absf(st.theta))
        o.p=Vector2(st.truck+LENGTH*sin(st.theta),TRACK)
        o.vel=Vector2(st.speed+st.omega*LENGTH*cos(st.theta),0.)
        st.fast=maxf(st.fast,o.vel.length())
        o.height=BASE+LENGTH*(1.-cos(st.theta))
        var offset=o.p.x-st.bed
        var relative=o.vel.x-st.flow
        var contact=absf(offset)<1.334 and o.height<=DECK+.119
        if contact and s.tick-st.last_pad>=6:
            var down=prev>o.height
            if absf(relative)<4.282 or (absf(relative)<5.64 and down and st.bar>=0):
                _release(s)
            else:
                # The upholstered end rocks the statue back on its hook.
                st.hit+=1
                st.last_pad=s.tick
                st.lift=.26
                st.omega-=relative*.503/LENGTH
                st.flow+=relative*.367
                st.dir=signf(relative)
                s.event("squash",o.p,st.lifter)
        if absf(st.theta)>.226 and signf(st.omega)!=signf(st.band) and s.tick-st.unload>41:
            s.event("spool",o.p,st.thrower)
            st.unload=s.tick
        st.band=st.omega
    if st.sling==CRADLE:
        var age=s.tick-st.hook
        st.held+=1
        st.toe=clampf(st.toe+st.residual*s.DT,-.903,.903)
        st.residual*=.823
        if age>=17:
            st.sling=CARRY
            st.dock=s.tick
            o.fixed=false
            s.event("bell",o.p,st.lifter)
    if st.sling in [CRADLE,CARRY]:
        st.toe=lerpf(st.toe,.0,.055)
        o.p=Vector2(st.bed+st.toe,TRACK)
        o.height=DECK-st.lift
        o.vel=Vector2.ZERO
        if st.bar>=0:
            st.assist=true
            st.tow_ticks+=1
            st.saver=st.bar
    if st.sling!=ATTACHED:st.hoist=lerpf(st.hoist,1.,.071)
func badge(s):
    var st=s.show
    return st.haul>.625 and st.porter>=0 and st.saver>=0 and st.saver!=st.thrower and st.thrower>=0 and st.max_swing>.476 and st.hit<=1 and st.tow_ticks>=23
func note(s):
    if s.show.hit>2:return "撞钟的响动从屋顶一直传到门卫室。今天明明没挂钟。"
    if s.show.max_swing>1.:return "铜鹿在半空，低头向整座城市行过一次礼。"
    return "一双蹄子落在软垫上，一声都没响。"
