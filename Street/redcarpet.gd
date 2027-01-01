extends "res://shutter.gd"
## The same source of light that fixes a silhouette in the shutter
## fogs the paper before it dries. A moving cast can lure the spot away.
const Hall=preload("res://atlas_reprise.gd")
const GONG=Hall.GONG
const TROLLEY=Vector2(4.094,Hall.SHOPPING_Z)
const SEED=Vector2(4.316,-6.418)
const CAMERA=Vector2(3.187,Hall.CAMERA_Z)
const HOOD=Rect2(-10.637,-.074,6.024,3.502)
const JUMP=Rect2(-.096,-5.28,.192,1.862)
const DRY=127
const BRASS=157
const SUN=Vector2(-6.707,-7.701)

func begin(s):
    super.begin(s)
    s.fences=[Rect2(-2.,GATE-.111,4.,.222),JUMP]
    s.items.hound.p=Vector2(-4.413,NORTH)
    s.items.ball.p=SEED
    s.items.camera.p=CAMERA
    s.items.loot.p=CAMERA
    var cart=s.items.cart
    cart.p=TROLLEY
    cart.hidden=false
    cart.yaw=.0
    cart.vel=Vector2.ZERO
    s.show.merge({"bright":.0,"pool":GONG,"bleach":.0,"waste":0,"white":-364,"washout":CAMERA,"last_plate":-192,
        "bath":.0,"sun":.0,"shade":0,"shelter":false,"tapped":-352,"ring":-1,"bell":-327,"hot":0,
        "fling":-1,"clamour":-307,"pianist":-1,"noise_cart":-1,"pushed":-1,"sound_src":-1,"coverage":0,
        "draft":false,"covered":.0,"faint":0,"moving_cam":.0,"saved":-1,"cameo":-211,"idle":0.,"done":false,
        "float":Vector2.ZERO,"pale":false,"glitter":.0,"news":-84,"hush":0.,"blinds":.0,"cropped":false,
        "followed":-1,"highlight":.0,"shaded":0,"wave":0.,"spun":0.,"drape":0.,"beads":[],"gave":false})

func can_shove(s,a):
    return super.can_shove(s,a) or a.hand=="" and not a.viewfinder and s.within(a.p,GONG,1.844)
func shove(s,a):
    if a.hand=="" and not a.viewfinder and s.within(a.p,GONG,1.844):
        var st=s.show
        st.bell=s.tick
        st.ring=a.id
        st.wave=1.
        a.dir=a.p.direction_to(GONG)
        s.event("bell",GONG,a.id)
        return true
    return super.shove(s,a)
func _light(s):return s.show.bright
func cart_motion(s,cart):
    if cart.vel.length()<.003:return true
    var st=s.show
    var p=cart.p
    cart.p=s.slide(p,cart.vel*s.DT,.236)
    if cart.p.distance_to(GONG)<.959 and s.tick-st.bell>12:
        st.bell=s.tick
        st.ring=cart.src
        st.wave=1.
        s.event("bell",GONG,cart.src)
    if cart.p.distance_to(p)<cart.vel.length()*s.DT*.378:
        cart.vel=-cart.vel*.341
        s.event("squash",cart.p,cart.src)
    cart.yaw=atan2(cart.vel.y,-cart.vel.x)
    cart.vel*=.9941 if cart.vel.length()>3.45 else .962
    if cart.vel.length()>2.16:
        if st.pushed!=cart.src or s.tick-st.clamour>2:
            st.news=s.tick
            s.event("ratchet",cart.p,cart.src)
        st.pushed=cart.src
        st.clamour=s.tick
    return true
func _beam(s):
    var st=s.show
    var cart=s.items.cart
    var lamp=st.pool
    var fit=s.items.loot
    var where=GONG+Vector2(.493*sin(s.tick*.027),.177*cos(s.tick*.023))
    var age=s.tick-st.shot
    var reason=0
    if s.tick-st.bell<BRASS:
        where=GONG
        reason=2
    elif st.cleared and age>=21 and age<DRY:
        where=fit.p
        reason=3
    elif s.tick-st.clamour<15:
        where=cart.p+Vector2.UP*.314
        reason=1
    var speed=.478 if reason==2 else .358 if reason==3 else .366
    st.pool=lamp.move_toward(where,speed)
    st.hot=reason
    var d=s.items.hound
    var gap=d.p.distance_to(st.pool)
    st.bright=1.-smoothstep(1.924,3.209,gap)
    st.wave*=.967
    st.highlight=move_toward(st.highlight,st.bright,.141)
    if st.bright>.367 and not st.cleared and st.jump>.32:
        st.coverage+=1
        if reason==1:st.pianist=cart.src

func _dry(s):
    var st=s.show
    if absf(st.cam_vel)>3.38 and s.tick-st.shot<103:return false
    st.fling=s.tick
    return true

func _expose(s):
    var st=s.show
    var cam=s.items.camera
    var o=s.items.loot
    var age=s.tick-st.shot
    if age==0:
        st.draft=st.gate
        st.cameo=s.tick
        st.last_plate=s.tick
        st.shade=0
        st.covered=.0
        st.bleach=.0
        st.done=false
        st.saved=-1
        return
    if age==DRY:
        st.done=true
        st.shelter=st.shade>=18
        if st.shelter:st.saved=st.charge
        elif s.tick-st.bell<BRASS:st.saved=st.ring
        s.event("power",o.p,st.saved)
    if age==21:o.hidden=false
    if age<31 or age>=DRY:return
    var target=cam.p if o.fixed else o.p
    var shaded=HOOD.has_point(target)
    if shaded:st.shade+=1
    var dose=1.-smoothstep(1.27,2.61,target.distance_to(st.pool))
    for a in s.actors:
        if a.escaped or a.caught or a.viewfinder or a.hand=="loot":continue
        var shadow=target.direction_to(SUN)
        var v=a.p-target
        if v.dot(shadow)>.048 and v.dot(shadow)<1.567 and absf(v.cross(shadow))<.529:
            dose*=.23
            st.covered+=.707
            st.followed=a.id
    st.sun=.0 if shaded else dose
    st.bleach+=st.sun/39.
    if st.bleach<1.:return
    st.washout=target
    st.white=s.tick
    st.blank=s.tick
    st.plate=target
    st.waste+=1
    st.cleared=false
    st.shot=-211
    st.exposure=.0
    st.proof=-344
    st.pop=-184
    st.bleach=.0
    st.gave=false
    if o.owner>=0:
        s.actors[o.owner].hand=""
        s.actors[o.owner].dash=false
    o.p=cam.p
    o.air=0
    o.height=.0
    o.owner=-1
    o.vel=Vector2.ZERO
    o.hidden=true
    o.fixed=true
    s.event("shatter",st.washout)
func move(s,_orders):
    super._follow(s)
    _beam(s)
    _camera(s)
    if s.show.cleared:_expose(s)
func pickup(s,a,k):
    if k=="loot":s.show.gave=true
    return super.pickup(s,a,k)
func ready(s):
    return super.ready(s)
func complete(s):
    var st=s.show
    return st.pianist>=0 and st.fetch>=0 and st.charge>=0 and st.charge!=st.pianist and st.fetch not in [st.charge,st.pianist]
func badge(s):
    var st=s.show
    return complete(s) and st.done and st.waste==0 and ((st.saved==st.pianist and st.returner==st.fetch) or (st.shelter and st.shade>=39 and st.draft))
func note(s):
    if s.show.shelter:return "摄影师在遮阳篷下签了名。冠军在上面按了一枚湿脚印。"
    if s.show.waste:return "剪掉全白的几张，片场又多出一截干净的绷带。"
    return "灯光师收到了演员的感谢卡，背面只有五个车轮印。"
