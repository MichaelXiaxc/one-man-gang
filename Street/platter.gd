extends "res://rules.gd"
## A platter on a free spindle with a weak drive belt. Footfalls, rolling
## wheels and the reaction from a throw all act about the same axle.
const Atlas=preload("res://atlas_tide.gd")
const HUB=Atlas.SUSHI_CENTER
const DISK=4.242
const RING=2.699
const REST=.889
const GENTLE=.584
const FLY=1.36
const FIRST=-2.27
const MELON=Vector2(-6.72,2.02)
const PUSH=Vector2(1.22,4.86)

static func aboard(p):
    return p.distance_squared_to(HUB)<DISK*DISK
static func wet(p):
    var r=p-HUB
    return r.length()>DISK and r.length()<Atlas.SUSHI_RADIUS and not (absf(r.y)<1.31 or (r.y>0. and absf(r.x)<1.69))
static func rotating(st,radius=RING):return HUB+Vector2.from_angle(st.turn+FIRST)*radius

func begin(s):
    var o=s.items.loot
    o.fixed=true
    o.p=HUB+Vector2.from_angle(FIRST)*RING
    o.height=.449
    var c=s.items.cart
    c.p=PUSH
    c.hidden=false
    s._item("fruit","melon",MELON)
    s.show.merge({"spin":REST,"turn":0.,"radius":RING,"radial":.0,"flare":-90,"launch":-80,"origin":Vector2.ZERO,
        "captured":-1,"splash":-50,"brake":-1,"twist":-1,"fast":REST,"slow":REST,"pool":0,
        "carted":false,"held":false,"heavy":[],"hands":[],"knife":-120,"slice":Vector2.ZERO,
        "last_attack":-70,"jump":Vector2.ZERO,"away":false,"roll":0.,"spokes":[],
        "burst":Vector2.ZERO,"contact":-334,"rollover":0.,"squeeze":0.,"soggy":-203,"slid":0.})
    s.show.turn=0.
    for a in s.actors:
        a.drag_plate=0
        a.rim=false
        a.glide=Vector2.ZERO
        a.wheel=0.
        a.tilt=0.

func floor_at(_s,p,_r):return not wet(p)
func ready(s):return not s.items.loot.fixed
func speed(_s,a,v):return v*1.083 if a.rim else v

func _spin(s,imp,id):
    var st=s.show
    if absf(imp)<.0002:return
    st.spin=clampf(st.spin+imp,-2.76,2.76)
    if imp>.002:st.twist=id
    if imp<-.002:st.brake=id
    if id>=0 and absf(imp)>.006 and not st.hands.has(id):st.hands.append(id)
    st.fast=maxf(st.fast,absf(st.spin))
    st.slow=minf(st.slow,absf(st.spin))

func can_shove(s,a):return not s.near_cart(a) and not a.hand and a.p.distance_to(HUB)<DISK+.12
func shove(s,a):
    if not can_shove(s,a):return false
    var r=a.p-HUB
    var tang=r.cross(a.dir)
    _spin(s,-tang*.122,a.id)
    a.glide=a.dir*3.15
    s.show.contact=s.tick
    s.show.burst=a.p
    s.event("bump",a.p,a.id)
    return true

func handle(s,a):
    if a.hand!="":return ""
    var o=s.items.loot
    if not o.fixed or a.p.distance_to(o.p)>1.468:return ""
    return "scoop" if absf(s.show.spin)<GENTLE else "spin"
func use(s,a,c):
    if not c.use or c.target not in ["scoop","spin"]:return false
    if handle(s,a)=="scoop":s._take(a,"loot")
    else:
        a.reach=s.tick
        a.ready=16
        s.event("knock",s.items.loot.p,a.id)
    return true

func pickup(s,a,k):
    var st=s.show
    if k=="loot":
        var o=s.items.loot
        if o.fixed and absf(st.spin)>GENTLE:return false
        st.held=o.fixed
        if o.air>0:st.captured=a.id
        o.fixed=false
        st.slid=0.
        o.yaw=0.
    return true

func thrown(s,a,k,_forced):
    var o=s.items[k]
    if not o.air or not aboard(a.p):return
    var r=a.p-HUB
    if k=="fruit":
        _spin(s,-r.cross(o.vel)*.0159,a.id)
        s.show.knife=s.tick
        s.show.slice=a.p
        if not s.show.heavy.has(a.id):s.show.heavy.append(a.id)

func lands(s,k,o):
    if wet(o.p):
        var n=HUB.direction_to(o.p)
        o.p=HUB+n*(Atlas.SUSHI_RADIUS+.127)
        o.height=.03
        o.vel=Vector2.ZERO
        if k=="loot":s.show.pool+=1
        s.show.splash=s.tick
        s.show.jump=o.p
        s.event("splash",o.p,o.src)
        return true
    if k=="fruit" and aboard(o.p):
        _spin(s,(o.p-HUB).cross(o.vel)*.0121,o.src)
        s.show.contact=s.tick
        s.show.burst=o.p
    return false

func cart_motion(s,c):
    if c.vel.length()<.08:
        c.vel=Vector2.ZERO
        return true
    var v=c.vel
    c.yaw=atan2(v.y,-v.x)
    var here=aboard(c.p)
    var p=c.p+v*s.DT
    if not s.can_move(p,.37):
        c.vel=Vector2.ZERO
        s.event("squash",c.p,c.src)
        return true
    if aboard(p) and not here:
        s.show.carted=true
        s.show.contact=s.tick
        s.show.burst=p
        s.event("cart",p,c.src)
        _spin(s,(p-HUB).cross(v)*.063,c.src)
    c.p=p
    c.vel=v.move_toward(Vector2.ZERO,(9.7 if aboard(p) else 2.7)*s.DT)
    return true

func _ride(s,_orders):
    var st=s.show
    for a in s.actors:
        a.rim=aboard(a.p) and not a.escaped and not a.caught
        if not a.rim:
            a.glide=Vector2.ZERO
            a.tilt=0.
            continue
        var r=a.p-HUB
        var amount=-r.cross(a.motion)*s.DT*(.084 if a.hand=="fruit" else .053)
        _spin(s,amount,a.id)
        a.tilt=lerpf(a.tilt,clampf(amount*12.,-.39,.39),.247)
    var before=st.spin
    st.spin=lerpf(st.spin,REST,.0124)
    if st.spin*before<0.:s.event("bell",HUB)
    var delta=st.spin*s.DT
    st.turn+=delta
    for a in s.actors:
        if not a.rim:continue
        a.p=HUB+(a.p-HUB).rotated(delta)
        if a.glide.length_squared()>.012:
            a.p=s.slide(a.p,a.glide*s.DT)
            a.glide*=.87
        if a.hand!="":s.items[a.hand].p=a.p
    for k in ["fruit","cart","loot"]:
        var o=s.items[k]
        if o.owner>=0 or o.air or o.get("fixed",false) or not aboard(o.p):continue
        o.p=HUB+(o.p-HUB).rotated(delta)
        o.yaw-=delta
        if k=="cart":o.vel=o.vel.rotated(delta*.46)
    if st.spin>1.15 and s.tick%4==0:
        st.spokes.append([st.turn,s.tick])
    while st.spokes.size()>5 or not st.spokes.is_empty() and s.tick-st.spokes.front()[1]>21:st.spokes.pop_front()

func _serve(s,orders):
    var st=s.show
    var o=s.items.loot
    if not o.fixed:return
    var slipping=st.radius>RING+.043
    # Before it slips, static friction holds the plate in a shallow rut.
    # The outer track is slick. A quick reversal can still pull it back.
    var excess=st.spin*st.spin*st.radius-(3.93 if slipping else 4.429)
    if excess>0. or st.radius>RING:
        st.radial=clampf(st.radial+excess*s.DT*2.096,-2.96,6.76)
        st.radius=maxf(RING,st.radius+st.radial*s.DT)
        if st.radius==RING:st.radial=0.
    o.p=rotating(st,st.radius)
    o.height=.438+.068*sin(s.tick*.243)*smoothstep(1.19,1.89,absf(st.spin))
    o.yaw=-st.turn
    if st.radius>=DISK-.294:
        var n=HUB.direction_to(o.p)
        o.fixed=false
        o.src=-4
        o.vel=n*st.radial*.78-n.orthogonal()*st.spin*st.radius
        o.air=32
        o.height=.83
        st.launch=s.tick
        st.origin=o.p
        st.away=true
        s.event("spring",o.p)
        return
    # Gripping the dish loads the slipping clutch. At high speed the
    # little leaf guards chatter back against their springs under the hand.
    for a in s.actors:
        if a.escaped or a.caught or a.fallen or a.hand!="" or not orders[a.id].hold or a.p.distance_to(o.p)>1.468:
            a.drag_plate=0
            continue
        a.drag_plate+=1
        if absf(st.spin)<GENTLE:break
        if a.drag_plate%17==3:
            st.contact=s.tick
            st.burst=o.p
            s.event("ratchet",o.p,a.id)
        a.reach=s.tick
        var grip=smoothstep(1.,15.,a.drag_plate)
        var slip=smoothstep(1.01,1.64,absf(st.spin))
        _spin(s,-signf(st.spin)*(.003+.0091*grip)*(1.-.79*slip),a.id)
    if absf(st.spin)<GENTLE:
        if s.tick-st.flare>45:s.event("bell",o.p)
        st.flare=s.tick
        for a in s.actors:
            if a.escaped or a.caught or a.fallen or a.hand!="":continue
            if (orders[a.id].hold or a.ready>0) and a.p.distance_to(o.p)<1.468:
                s._take(a,"loot")
                return

func move(s,orders):
    _ride(s,orders)
    _serve(s,orders)

func badge(s):
    var st=s.show
    return st.heavy.size()>0 and st.captured>=0 and not st.heavy.has(st.captured) and st.pool==0
func note(s):
    var st=s.show
    if st.held:return "龙宫申请暂停营业。师傅要先让地板停下来。"
    if st.captured>=0:return "海胆离桌后转了两圈，免收外送费。"
    return "厨房接到电话。有人说寿司超速了。"
