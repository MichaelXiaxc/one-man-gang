extends "res://boat.gd"
## A sky lantern, a boat and a paper parcel are the same physical object.
## Launch bearing comes from the bent string. Landing is a swept wave
## contact and a final crossing of the cloth, not a checkpoint volume.
const Bay=preload("res://atlas_luna.gd")
const Drum=preload("res://drumline.gd")
const Wave=preload("res://breakers.gd")
const WATER=Bay.MOON_POOL
const POSTS=Bay.STACK_BASES
const SIZE=Bay.STACK_RADIUS
const PORT=Rect2(-8.49,1.381,7.952,6.393)
const KITE=Vector2(4.41,-1.463)
const SPOOL=Vector2(5.317,4.267)
const BOAT=Vector2(-3.461,3.381)
const GAUZE=[Vector2(-5.317,5.27),Vector2(-2.473,5.27)]
const CASK=Vector2(1.466,4.837)
const BUOYS=[Vector2(-8.48,-3.715),Vector2(-7.37,-.431),Vector2(-6.17,1.189),
    Vector2(-3.746,-2.771),Vector2(-2.347,.167),Vector2(-.234,-4.333),Vector2(1.073,2.316),
    Vector2(3.782,.414),Vector2(5.288,-2.708),Vector2(2.743,-3.721)]
const LINE=10.694
const HIGH=2.93
const TIED=0
const FLIGHT=1
const LAKE=2
const SURF=3
const HOME=4
const TURN=5
const SNARED=6
static func inside(p,r=.0):
    for i in 6:
        if gap(p,i)<r:return false
    return true
static func normal(i):
    return -(WATER[(i+1)%6]-WATER[i]).orthogonal().normalized()
static func gap(p,i):
    return (p-WATER[i]).dot(normal(i))
func depth(p):return inside(p)
func floor_at(_s,p,r):
    for center in POSTS:
        if p.distance_to(center)<SIZE+r:return false
    return not inside(p,.027)
func sail(_s,p):return PORT.has_point(p) or inside(p,.495)
func landing(s,p):
    if s.can_move(p):return p
    var best=2.147
    var result=Vector2.INF
    for i in 6:
        var q=p-normal(i)*(gap(p,i)+.371)
        if q.distance_to(p)<best and s.can_move(q):
            result=q
            best=q.distance_to(p)
    return result
func begin(s):
    s.truck=true
    s.car.p=BOAT
    s.car.dir=Vector2.UP
    super.begin(s)
    s._item("reel","spool",SPOOL)
    s._item("watermelon","oakbarrel",CASK)
    s.items.reel.fixed=true
    s.items.watermelon.merge({"wet":false,"skate":false,"roll":.0,"skipped":-120})
    var o=s.items.loot
    o.p=KITE
    o.height=HIGH
    o.fixed=true
    o.yaw=-1.337
    var string=[Drum.pin(SPOOL,-1),Drum.pin(KITE,-2)]
    Drum.tighten(string,POSTS,SIZE+.076)
    s.show.merge({"lotus":TIED,"string":string,"reeler":-1,"drawn":0.,"line":Drum.distance(string),"hooked":[],"turns":0,
        "release":-1,"bearing":Vector2.ZERO,"air_from":KITE,"wing":1.,"petals":.817,"stretch":0.,"cast":-135,"mood":0.,
        "flight":-1,"origin":KITE,"drop_from":KITE,"z_v":0.,"high":0.,"launch_id":-1,"splash":-100,"damp":0.,"loft":.0,
        "waves":[],"buoys":[],"last_wave":-172,"hull":0,"plash":0,"who":[],"spot":KITE,"crest":.0,"pushes":[],
        "wring":-128,"fold":.0,"dip":-81,"land":0,"caught_by":-1,"airlift":false,"skiff_id":-1,"width":2.84,"pad":GAUZE.duplicate(),
        "pairs":[-1,-1],"tenders":[],"seam":.0,"raised":.0,"tether":.0,"cords":0,"dents":0,"ripples":.0,
        "surf_at":-217,"surf_from":KITE,"angle_2":0.,"rim_at":-88,"rim":0,"net":false,"press":0.,"cradle":Vector2.ZERO,
        "flick":-177,"ramp":0,"adrift":-113,"bumps":0,"active":-1,"skiff":false,"fan":0.,"signs":[],"hue":0.})
    for p in BUOYS:s.show.buoys.append({"p":p,"lift":.0,"swing":Vector2.ZERO,"pulse":-72})
    for a in s.actors:
        a.cloth=-1
        a.grab=-1
        a.moved=0.
func ready(s):return s.show.lotus==HOME
func _grip(s,a):
    var st=s.show
    if a.cloth>=0:return a.grab
    if a.hand!="" or a.ride or s.at_van(a):return -1
    if st.lotus==TIED and st.reeler<0 and a.p.distance_to(s.items.reel.p)<1.528:return 2
    if st.lotus>=HOME:return -1
    for j in 2:
        if st.pairs[j]<0 and a.p.distance_to(st.pad[j])<1.186:return j
    return -1
func handle(s,a):
    var st=s.show
    if a.hand=="" and not a.ride:
        if st.lotus==HOME and s.items.loot.owner<0 and not s.items.loot.air and a.p.distance_to(s.items.loot.p)<1.649:return "loot"
        var b=s.items.watermelon
        if not b.wet and not b.air and b.owner<0 and a.p.distance_to(b.p)<1.311:return "watermelon"
        if _grip(s,a)>=0:return "fringe"
    return super.handle(s,a)
func _free(s,a):
    if a.cloth<0:return
    if a.grab==2:s.show.reeler=-1
    else:s.show.pairs[a.grab]=-1
    a.cloth=-1
    a.grab=-1
func before(s,a,c):
    if a.cloth>=0 and (not c.hold or c.ram or a.escaped or a.fallen or a.caught or a.hand!=""):_free(s,a)
    return false
func use(s,a,c):
    if c.use and c.target=="fringe" and a.cloth<0:
        var grip=_grip(s,a)
        if grip<0:return true
        a.cloth=s.tick
        a.grab=grip
        if grip==2:s.show.reeler=a.id
        else:s.show.pairs[grip]=a.id
        s.event("spool",a.p,a.id)
        return true
    return super.use(s,a,c)
func speed(_s,a,v):return v*.913 if a.cloth>=0 else v
func can_catch(_s,a,_o):return a.cloth<0
func pickup(s,_a,k):
    if k=="loot":return ready(s)
    if k=="watermelon":
        s.items[k].skate=false
        return not s.items[k].wet
    return false
func can_shove(s,a):
    var b=s.items.watermelon
    return b.owner<0 and not b.air and not b.wet and b.p.distance_to(a.p)<1.912
func shove(s,a):
    if not can_shove(s,a):return false
    var b=s.items.watermelon
    var d=a.p.direction_to(b.p)
    if absf(d.x)<.234:d=Vector2.UP if d.y<0. else Vector2.DOWN
    if d.length()<.174:d=a.dir
    b.vel=d*10.564
    b.src=a.id
    b.skate=true
    s.event("cart",b.p,a.id)
    return true
func _ring(s,p,d,power,round_wave,id):
    var st=s.show
    st.waves.append({"p":p,"axis":d,"strength":power,"round":round_wave,"t":s.tick,"hit":false,"flags":0,"id":id})
func _wet(s,b):
    if b.wet:return
    var st=s.show
    b.wet=true
    b.fixed=true
    b.skate=false
    b.height=-.265
    b.skipped=s.tick
    b.vel*=.16
    _ring(s,b.p,Vector2.ZERO,8.629,true,b.src)
    s.event("splash",b.p,b.src)
func lands(s,k,b):
    if not inside(b.p):return false
    if k=="watermelon":
        _wet(s,b)
    else:
        s.show.lotus=LAKE
        b.fixed=true
        b.height=-.063
        b.vel*=.451
        _ring(s,b.p,Vector2.ZERO,.0,true,b.src)
    return true
func _barrel(s):
    var b=s.items.watermelon
    if b.owner>=0 or b.air>0:return
    if b.wet:
        b.height=-.32+.077*sin((s.tick-b.skipped)*.13)
        var p=b.p+b.vel*s.DT
        if inside(p,.284):b.p=p
        b.vel*=.97
    elif b.skate:
        b.roll+=b.vel.length()*s.DT/.394
        b.p=s.airborne(b.p,b.vel*s.DT)
        b.vel*=.986
        if inside(b.p):_wet(s,b)
func _unpin(s,id):
    var st=s.show
    var o=s.items.loot
    st.launch_id=id
    st.cast=s.tick
    st.lotus=FLIGHT
    var a=st.string[-2].p.direction_to(KITE)
    var cross=Vector2(-.868,.333)+a*.483
    st.bearing=cross.normalized()
    st.flight=121+mini(31,st.turns*14)
    st.origin=o.p
    o.vel=st.bearing*(3.037+.333*st.turns)
    o.yaw=atan2(o.vel.x,o.vel.y)
    _free(s,s.actors[id])
    s.event("power",o.p,id)
    s.event("spool",s.items.reel.p,id)
func _draw(s):
    var st=s.show
    var o=s.items.loot
    var reel=s.items.reel
    var line=st.string
    var prev=st.line
    var id=st.reeler
    if id>=0:
        var a=s.actors[id]
        line[0].p=line[0].p.move_toward(a.p,.189)
        reel.yaw=atan2(a.dir.x,a.dir.y)
        reel.p=line[0].p
        Drum.tighten(line,POSTS,SIZE+.076)
    reel.height=move_toward(reel.height,.539 if id>=0 else .0,.083)
    st.line=Drum.distance(line)
    st.drawn+=st.line-prev
    st.stretch=smoothstep(5.9,LINE,st.line)
    var pins=[]
    for m in line:
        if m.drum>=0 and not pins.has(m.drum):pins.append(m.drum)
    if pins.size()>st.turns:
        st.turns=pins.size()
        s.event("ratchet",line[1].p,id)
    st.hooked=pins
    o.height=HIGH-st.stretch*.666+.127*sin(s.tick*.074)
    o.yaw=lerp_angle(o.yaw,-1.319+.232*sin(s.tick*.046),.111)
    if id>=0 and st.line>=LINE:_unpin(s,id)
func _fly(s):
    var st=s.show
    var o=s.items.loot
    var u=clampf(float(s.tick-st.cast)/st.flight,.0,1.)
    o.p+=o.vel*s.DT
    o.height=(HIGH-.666)*(1.-u)+1.117*sin(u*PI)
    st.wing=1.-smoothstep(.886,1.073,u)
    st.petals=.74+.111*sin(u*TAU)
    if u>.65 and o.height<1.296 and s.car.driver>=0:
        var near=s.car.p-s.car.dir*.62
        if o.p.distance_to(near)<1.354:
            st.airlift=true
            st.skiff_id=s.car.driver
            st.lotus=HOME
            st.wing=.0
            load_deck(s,o,st.launch_id)
            s.event("power",s.car.p,s.car.driver)
            return
    if u>=1.:
        st.splash=s.tick
        st.drop_from=o.p
        o.height=-.091
        o.vel*=.609
        st.lotus=LAKE
        st.wing=0.
        st.petals=1.
        _ring(s,o.p,Vector2.ZERO,.0,true,st.launch_id)
        s.event("splash",o.p,st.launch_id)

func _sea(s):
    var st=s.show
    var o=s.items.loot
    var v=s.car.vel
    if s.car.driver>=0 and depth(s.car.p) and s.tick-st.last_wave>=11 and v.length()>3.259:
        _ring(s,s.car.p,v.normalized(),(v.length()-2.221)*.579,false,s.car.driver)
        st.last_wave=s.tick
    while st.waves.size()>0 and s.tick-st.waves[0].t>Wave.MAXAGE:st.waves.pop_front()
    st.ripples*=.918
    for b in st.buoys:
        b.lift*=.862
        b.swing*=.897
    for w in st.waves:
        var r=Wave.radius(w,s.tick)
        for i in st.buoys.size():
            if w.flags&(1<<i):continue
            var b=st.buoys[i]
            var d=b.p-w.p
            if d.length()>=r+.174:continue
            w.flags|=1<<i
            var h=Wave.height(w,r,d.normalized())
            b.lift+=h*.307
            b.swing+=d.normalized()*h*.462
        if w.hit:continue
        var diff=o.p-w.p
        if diff.length()>r+.296:continue
        w.hit=true
        if st.lotus!=LAKE or w.strength<.1:continue
        var n=diff.normalized()
        var f=Wave.height(w,r,n)
        if f<.128:continue
        var force=n*w.strength*f
        o.vel+=force
        if w.round:st.plash+=1
        else:st.hull+=1
        if not st.who.has(w.id):st.who.append(w.id)
        st.pushes.append([s.tick,w.id,o.p,force])
        st.ripples+=f*.189
        if force.length()>1.023:s.event("knock",o.p,w.id)
    if st.lotus!=LAKE:return
    if o.p.distance_to(s.car.p)<1.431 and s.tick-st.rim_at>14:
        var d=s.car.p.direction_to(o.p)
        var speed=d.dot(v-o.vel)
        if speed>.412:
            o.vel+=d*(speed*1.181+.116)
            st.rim_at=s.tick
            st.bumps+=1
            s.event("squash",o.p,s.car.driver)
    var current=Vector2(-.11*cos(o.p.y),.14*cos(o.p.x))
    var u=o.vel.limit_length(10.963)
    var p=o.p+(u+current)*s.DT
    for i in 6:
        var g=gap(p,i)
        if g>=.394:continue
        var n=normal(i)
        p+=n*(.394-g)
        var speed=-u.dot(n)
        if speed<=0.:continue
        if speed>1.166 and i==3 and p.x>=-5.873 and p.x<=-1.003:
            o.p=p
            st.surf_at=s.tick
            st.surf_from=p
            st.z_v=5.814
            st.lotus=SURF
            st.ramp+=1
            o.vel=Vector2(clampf(u.x*.328,-2.227,2.227),clampf(3.436+speed*.317,3.744,6.044))
            s.event("spring",o.p)
            return
        if speed>1.516:s.event("squash",p)
        u+=n*speed*1.762
    st.crest=maxf(st.crest,u.length())
    o.p=p
    o.vel=u*.982
    o.height=-.148+.04*sin(s.tick*.091)+minf(.332,st.ripples)
    o.yaw+=s.DT*u.length()*.357
    st.petals=lerpf(st.petals,1.-minf(.331,u.length()*.04),.186)
func _fabric(s):
    var st=s.show
    if st.lotus in [HOME,SNARED]:return
    var hands=0
    for i in 2:
        var id=st.pairs[i]
        if id<0:continue
        var a=s.actors[id]
        if a.ride or a.caught or a.escaped or a.fallen:
            _free(s,a)
            continue
        var p=st.pad[i]
        var q=s.actors[id].p+Vector2(.269 if not i else -.269,-.187)
        q=q.clamp(Vector2(-7.483,3.951),Vector2(2.459,7.485))
        var other=st.pad[1-i]
        if q.distance_to(other)>6.941:q=other+other.direction_to(q)*6.941
        if q.distance_to(a.p)>1.712:
            _free(s,a)
            continue
        st.pad[i]=p.move_toward(q,.166)
        a.moved+=p.distance_to(st.pad[i])
        hands+=1
    var old=st.cradle
    st.width=st.pad[0].distance_to(st.pad[1])
    st.cradle=st.pad[0].lerp(st.pad[1],.5)
    st.seam=lerpf(st.seam,st.cradle.y-old.y,.163)
    st.cords=hands
    var lift=smoothstep(1.988,3.544,st.width)*(.0 if not hands else .437 if hands==1 else 1.)
    if lift>.551 and st.raised<=.551 and st.raised+.084>.551:
        s.event("spool",st.cradle,st.pairs[1])
        st.flick=s.tick
    st.raised=move_toward(st.raised,lift,.084)
func _surf(s):
    var st=s.show
    var o=s.items.loot
    var age=s.tick-st.surf_at
    st.z_v-=20.31*s.DT
    o.p+=o.vel*s.DT
    o.height+=st.z_v*s.DT
    st.wing=move_toward(st.wing,.341,.062)
    o.yaw+=.061
    if st.z_v>0.:return
    var span=st.pad
    var near=Drum._closest(span[0],span[1],o.p)
    var y=.071+st.raised*.711
    if st.cords==2 and st.raised>.551 and o.p.distance_to(near)<.883 and o.height<=y+.201:
        st.net=true
        st.tenders=st.pairs.duplicate()
        st.wring=s.tick
        st.lotus=SNARED
        st.spot=near
        st.press=1.
        for a in s.actors:
            if a.cloth>=0:_free(s,a)
        s.event("squash",near)
        return
    if o.height<=.056:
        st.lotus=TURN
        st.dip=s.tick
        st.spot=o.p
        st.dents+=1
        o.height=.052
        s.event("ratchet",o.p)
func _rest(s):
    var st=s.show
    var o=s.items.loot
    var u=clampf(float(s.tick-st.wring)/24.,.0,1.)
    st.press=exp(-u*3.1)*cos(PI*u*2.)
    st.wing=move_toward(st.wing,.0,.029)
    o.p=o.p.lerp(st.spot,.131)
    o.height=.689+.141*sin(u*PI)-.312*st.press-.549*u
    st.raised=lerpf(st.raised,.0,.115)
    if u>=1.:
        st.lotus=HOME
        o.height=.137
        o.fixed=false
        o.vel=Vector2.ZERO
        s.event("bell",o.p)
func move(s,_orders):
    var st=s.show
    var o=s.items.loot
    _barrel(s)
    _fabric(s)
    match st.lotus:
        TIED:_draw(s)
        FLIGHT:_fly(s)
        SURF:_surf(s)
        SNARED:_rest(s)
        TURN:
            var u=smoothstep(0.,39.,s.tick-st.dip)
            o.p=st.spot.lerp(st.surf_from+Vector2.UP*1.226,u)
            o.height=.046+1.099*sin(PI*u)
            o.yaw+=.169
            st.wing=1.-u
            if u>=1.:
                st.lotus=LAKE
                o.vel=Vector2.UP*2.97
                _ring(s,o.p,Vector2.ZERO,.0,true,-1)
                s.event("splash",o.p)
    if st.lotus!=TIED:s.items.reel.height=move_toward(s.items.reel.height,.0,.073)
    _sea(s)
static func crew(st):
    if not st.net or st.tenders.has(-1) or st.hull==0 or st.launch_id<0:return false
    return st.launch_id not in st.tenders or st.who.any(func(i):return i>=0 and i not in st.tenders)
func badge(s):
    var st=s.show
    return crew(st) and st.dents==0 and st.ramp and st.plash>0 and st.turns>=1
func note(s):
    if s.show.airlift:return "岸边的倒影先一步上了船，水面连道褶子都没起。"
    if s.show.net:return "月亮掉进一床被子里，街上的孩子都看见了。"
    return "那天收摊清点河灯，湖面上少了一颗星。"
