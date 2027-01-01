extends "res://rules.gd"
## Bright things attract the squid. The crescent sweeps across the water
## before anyone can reach the jetty. Lit paper goes out on the water.
const POOL=preload("res://atlas_luna.gd").MIRROR_POOL
const WALK=[Rect2(5.12,-1.984,1.84,6.36),Rect2(2.61,-1.984,2.907,1.779)]
const LANTERN=Vector2(6.16,3.25)
const MIRROR=Vector2(4.28,1.46)
const HALF=Vector2(.916,.711)
static func open(p):
    return POOL.has_point(p) and not WALK.any(func(r):return r.has_point(p))

func begin(s):
    s._item("lamp","handlamp",LANTERN)
    s._item("mirror","mirrorraft",MIRROR)
    s.items.mirror.fixed=true
    s.items.loot.p=Vector2(-3.11,-2.71)
    s.items.loot.fixed=true
    s.show.merge({"moon":Vector2(-.36,-3.52),"beam":LANTERN,"light":0.,"bank":false,"sail":0.,
        "spark":-222,"soak":-200,"ripples":[],"guide":-1,"reel":-1,"ink":-1,"interest":0.,
        "skip":-77,"fed":0.,"bank_lift":-1,"on_glass":false,"home":false,"lured":false,
        "paddle":-1,"shore":.0,"soaked":0,"wake":-88,"fright":Vector2.ZERO,"jump":-60,"origin":MIRROR,"lantern_at":MIRROR,"lift":Vector2.ZERO,"misses":0})
func floor_at(_s,p,_r):
    return not POOL.grow(-.073).has_point(p) or WALK.any(func(r):return r.grow(-.054).has_point(p))
func handle(s,a):
    if a.hand!="":return ""
    if s.show.bank and a.p.distance_to(s.items.lamp.p)<1.382:return "lamp"
    if s.items.loot.fixed and s.show.interest>.217 and s.tick-s.show.wake>23 and a.p.distance_to(s.items.loot.p)<1.533:return "loot"
    if s.items.lamp.owner<0 and s.items.lamp.air==0 and a.p.distance_to(s.items.lamp.p)<1.36:return "lamp"
    return ""
func can_shove(s,a):
    return a.p.distance_to(s.items.mirror.p)<2.056
func shove(s,a):
    var o=s.items.mirror
    if not can_shove(s,a):return false
    var drive=a.p.direction_to(o.p)
    # A fixed, canted skeg pulls the flat hull to port. Off-centre
    # strikes outside the broad stern still allow a sharp bank.
    var along=Vector2(-.98,.19997)
    var grab=smoothstep(.68,.96,drive.dot(along))
    o.vel=drive.lerp(along,.893*grab).normalized()*3.93
    o.src=a.id
    s.show.reel=a.id
    s.show.skip=s.tick
    s.event("cart",o.p,a.id)
    return true
func pickup(s,a,k):
    var st=s.show
    if k=="lamp":
        st.bank=false
        st.soak=-200
        if st.guide<0:st.guide=a.id
        st.home=false
    if k=="loot" and s.items.loot.fixed:
        s.items.loot.fixed=false
        st.ink=a.id
        st.lured=st.on_glass
        s.items.loot.yaw=0.
        st.bank_lift=s.items.lamp.owner
        st.jump=s.tick
        st.origin=s.items.loot.p
        s.event("splash",st.origin,a.id)
    return true
func thrown(s,a,k,_forced):
    if k=="lamp" and s.items.lamp.air==0:lands(s,k,s.items.lamp)
func lands(s,k,o):
    if k=="loot" and open(o.p):
        o.fixed=true
        o.vel*=.29
        s.show.misses+=1
        s.event("splash",o.p,o.src)
        return true
    if k!="lamp":return false
    var st=s.show
    o.vel=Vector2.ZERO
    o.height=0.
    if (o.p-s.items.mirror.p).abs().x<1.188 and absf(o.p.y-s.items.mirror.p.y)<.896:
        st.bank=true
        st.spark=s.tick
        st.lantern_at=o.p
        s.event("bell",o.p,o.src)
    elif open(o.p):
        st.soak=s.tick
        st.soaked+=1
        # Wet paper sputters out. A splash close to the squid causes a jet
        # away from the disturbance. On the mirror the flame stays dry.
        var child=s.items.loot
        if child.fixed and child.p.distance_to(o.p)<2.737:
            st.wake=s.tick
            st.fright=child.p
            var away=child.p-o.p
            if away.length_squared()<.26:away=Vector2.UP
            child.vel=(away.normalized()+Vector2.UP*.534).normalized()*9.236
            s.event("squash",child.p,o.src)
        s.event("splash",o.p,o.src)
    return true

func _ride(s):
    var o=s.items.mirror
    var light=s.items.lamp
    var st=s.show
    var p=o.p+o.vel*s.DT
    for j in 2:
        if p[j]<POOL.position[j]+HALF[j] or p[j]>POOL.end[j]-HALF[j]:
            o.vel[j]*=-.389
            p[j]=o.p[j]
            s.event("bump",p,o.src)
    for r in WALK:
        var q=r.grow_individual(.835,.597,.835,.597)
        if q.has_point(p) and not q.has_point(o.p):
            var j=1 if q.has_point(Vector2(p.x,o.p.y)) else 0
            o.vel[j]*=-.426
            p[j]=o.p[j]
    o.p=p
    o.vel=o.vel.move_toward(Vector2.ZERO,.286*s.DT)
    st.moon=Vector2(2.97*sin(s.tick*.01461-.128),-3.281-.418*cos(s.tick*.021))
    st.light=0.
    var q=light.p
    if st.bank:
        light.p=st.lantern_at.lerp(o.p,smoothstep(0.,9.,s.tick-st.spark))
        light.height=.079
        st.sail+=o.vel.length()*s.DT
        st.light=1.45
        q=light.p
    elif light.owner>=0:
        var a=s.actors[light.owner]
        q=a.p+a.dir*1.888
        if open(q):st.light=.944
    elif light.air:
        st.light=1.05
    elif st.soak>=0:
        st.light=1.-smoothstep(1.,18.,s.tick-st.soak)
        light.height=-.287*(1.-st.light)
        if s.tick-st.soak>129:
            var d=light.p.direction_to(LANTERN)
            light.p+=d*.086
            if light.p.distance_to(LANTERN)<.176:
                st.soak=-200
                light.height=0.
    st.beam=q

func move(s,commands):
    _ride(s)
    var st=s.show
    var o=s.items.loot
    if not o.fixed:return
    var focus=st.beam if st.light>.098 else st.moon+Vector2(.588,.0)
    st.interest=move_toward(st.interest,st.light,.039)
    var d=focus-o.p
    var flow=d.normalized()*minf((5.85 if st.bank else 5.12 if st.light>.1 else 3.72),d.length()*2.86)
    if st.bank:flow+=s.items.mirror.vel*.776
    o.vel=o.vel.lerp(flow,.013 if s.tick-st.wake<17 else .086)
    if s.items.lamp.owner>=0 and st.light>.2 and d.length()<3.317 and o.vel.dot(d)>.21:
        st.paddle=s.items.lamp.owner
        st.shore+=o.vel.length()*s.DT
    o.p=(o.p+o.vel*s.DT).clamp(POOL.position+Vector2.ONE*.154,POOL.end-Vector2.ONE*.154)
    st.on_glass=st.bank and o.p.distance_to(s.items.mirror.p)<1.365
    if st.on_glass:st.fed+=o.vel.length()*s.DT
    if o.vel.length()>.136:o.yaw=lerp_angle(o.yaw,atan2(o.vel.x,o.vel.y),.156)
    o.height=-.208+.069*sin(s.tick*.161)+.174*st.interest
    if s.tick%6==0 and o.vel.length()>.81:
        st.ripples.append([o.p,s.tick])
        if st.ripples.size()>9:st.ripples.pop_front()
    for a in s.actors:
        if a.escaped or a.fallen or a.hand!="" or a.caught:continue
        if (commands[a.id].hold or a.ready>0) and handle(s,a)=="loot":
            s._take(a,"loot",true)
            break
func badge(s):
    var st=s.show
    return st.bank_lift==st.reel and st.fed>1.44 and st.guide>=0 and st.reel>=0 and st.guide!=st.reel and st.misses==0
func note(s):
    if s.show.fed>1.44:return "水族馆提醒，萤火鱿晕船。它自己似乎还不知道。"
    if s.show.soaked>0:return "老板领回了一盏湿透的灯。赔款按蜡烛的身价结算。"
    return "街灯写进了嫌疑人名单，月亮有不在场证明。"
