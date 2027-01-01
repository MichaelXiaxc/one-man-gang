extends "res://rules.gd"
## A spring demonstration rail on the east end of a trampoline. The
## drink trolley can coast under the pennants; the glider has to go over.
const PIT=Rect2(-5.616,-3.726,13.703,6.863)
const RAIL=Vector2(8.163,-1.238)
const KETTLE=Vector2(-6.875,1.476)
const TAPE=1.462
const FLAG=Vector2(3.767,-3.333)
const VENT=Vector2(1.426,-3.749)
const R=2.377
const LIMIT=Rect2(-10.118,-6.984,21.283,13.047)
func begin(s):
    var o=s.items.loot
    o.fixed=true
    o.p=RAIL
    o.height=1.882
    o.yaw= -PI/2.
    s._item("brew","brewcart",KETTLE)
    s.items.brew.fixed=true
    s.items.brew.yaw=PI
    s.show.merge({"point":Vector2.LEFT,"plane":0,"fly":-1,"tea":-1,"climb":.0,"ceiling":.0,
        "lift":0.,"steam":0.,"vertical":.0,"hang":0.,"bank":0.,"glint":0.,"curl":0.,
        "bumped":-83,"launch":-123,"angle":.0,"turn":-85,"side":false,"touched":-1,
        "travel":.0,"distance":.0,"turns":0,"retrieval":-1,"snap":RAIL,"outside":false,
        "dents":0,"wake":[],"brew_at":KETTLE,"served":-121,"brush":-333,"smack":FLAG})
    for a in s.actors:
        a.steer=false
        a.bar=Vector2.ZERO
func floor_at(_s,p,_r):return not PIT.grow(.106).has_point(p)
func handle(s,a):
    if a.hand!="":return ""
    if s.show.plane==0 and a.p.distance_to(RAIL)<1.855:return "catapult"
    if a.steer or a.p.distance_to(s.items.brew.p)<1.431:return "kettle"
    return ""
func speed(_s,a,v):return v*.803 if a.steer else v
func use(s,a,c):
    if not c.hold:a.steer=false
    if not c.use:return false
    if c.target=="catapult":
        if handle(s,a)=="catapult":_fire(s,a)
        return true
    if c.target=="kettle":
        if handle(s,a)=="kettle":
            a.steer=true
            a.bar=(s.items.brew.p-a.p).limit_length(1.12)
            s.show.tea=a.id
        return true
    return false
func can_shove(s,a):
    return s.show.plane==0 and a.p.distance_to(RAIL)<1.89 or a.p.distance_to(s.items.brew.p)<1.977
func shove(s,a):
    if not can_shove(s,a):return false
    if s.show.plane==0 and a.p.distance_to(RAIL)<1.89:
        _fire(s,a)
        return true
    var b=s.items.brew
    var d=a.p.direction_to(b.p)
    if absf(d.x)<.24:d=Vector2(0.,signf(d.y))
    elif absf(d.y)<.24:d=Vector2(signf(d.x),.0)
    b.vel=d*7.887
    s.show.tea=a.id
    s.show.served=s.tick
    s.show.brew_at=b.p
    a.steer=false
    s.event("cart",b.p,a.id)
    return true
func pickup(s,a,k):
    if k=="loot":
        s.show.touched=a.id
        s.show.plane=4
        a.steer=false
        s.items.loot.fixed=false
        s.items.loot.yaw=0.
    return true
func _fire(s,a):
    var st=s.show
    st.plane=1
    st.launch=s.tick
    st.fly=a.id
    st.point=Vector2.LEFT.rotated(st.angle)
    st.outside=false
    st.side=false
    st.vertical=.443
    s.items.loot.vel=st.point*5.85
    s.event("spring",RAIL,a.id)
func _cart(s):
    var b=s.items.brew
    var st=s.show
    var drive=false
    for a in s.actors:
        if not a.steer:continue
        if a.p.distance_to(b.p)>1.726 or a.escaped or a.fallen>0 or a.hand!="":
            a.steer=false
            continue
        b.vel=((a.p+a.bar-b.p)*16.6+a.motion).limit_length(5.674)
        drive=true
    var was=b.p
    var q=was+b.vel*s.DT
    # The padded face has a slight camber. The test rig rolls back
    # down if a gentle nudge leaves it beyond the handle's reach.
    if not drive and PIT.has_point(q) and b.vel.length()<.719:
        b.vel=b.vel.move_toward(Vector2.DOWN*.677,.174)
    if q.distance_to(FLAG)<.863:
        var normal=FLAG.direction_to(q)
        q=FLAG+normal*.866
        if b.vel.dot(normal)<-.03:
            b.vel=b.vel.bounce(normal)*.59
            s.event("bump",FLAG,st.tea)
            st.turn=s.tick
    var cap=q.clamp(LIMIT.position,LIMIT.end)
    if q!=cap:
        b.vel=(cap-q).normalized()*b.vel.length()*.34
        s.event("bump",cap,st.tea)
    b.p=cap
    var v=b.vel.length()
    if v>.136:b.yaw=lerp_angle(b.yaw,atan2(b.vel.x,b.vel.y),.154)
    st.travel+=cap.distance_to(was)
    st.steam=lerpf(st.steam,.193+.807*smoothstep(.14,4.14,v),.085)
    if not drive:b.vel=b.vel.move_toward(Vector2.ZERO,3.46*s.DT)

func _fly(s):
    var o=s.items.loot
    var b=s.items.brew
    var st=s.show
    var dt=s.DT
    if s.tick-st.launch<16:return
    var heat=(1.-smoothstep(.559,R,o.p.distance_to(b.p)))*st.steam
    st.lift=heat
    if heat>.21 and s.tick-st.brush>41:
        s.event("boost",o.p,st.tea)
        st.brush=s.tick
    var curl=-.113-heat*.783
    st.bank=lerpf(st.bank,curl,.097)
    o.vel=o.vel.rotated(curl*dt)
    var p=o.p+o.vel*dt
    st.vertical=lerpf(st.vertical,-.574,.068)+heat*.184
    o.height=minf(o.height+st.vertical*dt,3.11)
    st.ceiling=maxf(st.ceiling,o.height)
    st.climb+=heat*.184*dt/.068
    st.distance+=o.p.distance_to(p)
    if s.tick%3==0:
        st.wake.append([o.p,o.height,s.tick])
        if st.wake.size()>16:st.wake.pop_front()
    # A diagonally stretched windsock yields, then deflects the wing
    # back into play. Momentum, including the lateral bank, is retained.
    if p.distance_to(FLAG)<.765 and s.tick-st.turn>23 and o.height<2.662:
        var n=Vector2(.238,.971).normalized()
        o.vel=o.vel.bounce(n)*1.179
        st.turn=s.tick
        st.side=true
        st.turns+=1
        st.vertical=1.926
        st.bank=1.12
        s.event("bump",p,st.fly)
    if not st.outside and p.x<PIT.end.x-.118 and not PIT.has_point(p):
        if o.height<TAPE:
            st.smack=p
            st.dents+=1
            st.bumped=s.tick
            st.plane=2
            o.p=p
            s.event("squash",p)
            return
        st.outside=true
        st.retrieval=s.tick
        s.event("bell",p)
    if p!=p.clamp(LIMIT.position,LIMIT.end):
        if p.x<LIMIT.position.x or p.x>LIMIT.end.x:o.vel.x*=-.815
        if p.y<LIMIT.position.y or p.y>LIMIT.end.y:o.vel.y*=-.815
        p=p.clamp(LIMIT.position,LIMIT.end)
        st.bank=1.103
        st.vertical-=.236
        s.event("knock",p)
    o.p=p
    o.yaw=atan2(o.vel.x,o.vel.y)
    if o.height<=.091:
        if st.outside:
            st.plane=3
            o.height=.031
            o.fixed=false
            o.vel=Vector2.ZERO
            s.event("drop",p)
        else:
            st.smack=p
            st.bumped=s.tick
            st.plane=2
            st.dents+=1
            s.event("squash",p)

func move(s,orders):
    var st=s.show
    _cart(s)
    var o=s.items.loot
    match st.plane:
        0:
            for a in s.actors:
                if not a.escaped and a.p.distance_to(RAIL)<1.95:
                    st.angle=clampf((a.p.y-RAIL.y)*.418,-.507,.587)
                    o.yaw= -PI/2.-st.angle
        1:
            _fly(s)
            if st.outside and o.height<=1.857 and st.plane==1:
                for a in s.actors:
                    if a.hand!="" or a.escaped or a.fallen>0:continue
                    if a.p.distance_to(o.p)<(1.38 if orders[a.id].hold or a.ready>0 else .851):
                        st.snap=o.p
                        s._take(a,"loot")
                        s.event("pass",a.p,a.id)
                        break
        2:
            var u=clampf((s.tick-st.bumped)/99.,.0,1.)
            o.height=.044+1.838*smoothstep(.82,1.,u)
            o.p=st.smack.lerp(RAIL,smoothstep(.087,.981,u))
            o.yaw=lerp_angle(o.yaw,-PI*.5,.12)
            if u==1.:
                st.plane=0
                st.angle=0.
                st.lift=.0
                o.vel=Vector2.ZERO
                s.event("ratchet",RAIL)
func badge(s):
    var st=s.show
    return st.climb>.481 and st.fly!=st.tea and st.tea>=0 and st.dents==0 and st.touched>=0 and st.snap!=RAIL
func note(s):
    if s.show.turns:return "那面旗子今天刚洗过，背面还带一点金粉。"
    if s.show.climb>.52:return "螺旋桨靠茶叶驱动。航空协会只问了茶的产地。"
    return "纸飞机没有航班号，飞行记录却一项不少。"
