extends "res://rules.gd"
## Two connected cisterns. Their mean waterline follows actual displaced
## volume. Local waves travel before they can lift anything over a sill.
const Tide=preload("res://atlas_tide.gd")
const BASINS=[Tide.WEST_TANK,Tide.EAST_TANK]
const PLUMBS=["port","starboard"]
const TROLLEY=Vector2(-5.43,3.93)
const ORIGIN=Vector2(4.31,-.616)
const BASE=-.881
const LIP=-.106
const CROSS=Vector2(-1.,-.54)
const LOW=Vector2(4.23,3.5)
const OUT=Vector2(-5.11,3.)
const WEIGHT=.197
const CART=.267
const BODY=.193
const WAVE=7.21
static func basin(p,margin=0.):
    for i in 2:
        if BASINS[i].grow(margin).has_point(p):return i
    return -1

func begin(s):
    s._item("port","ballast",Vector2(-7.21,-5.19))
    s._item("starboard","ballast",Vector2(8.96,2.37))
    for k in PLUMBS:s.items[k].sank=-1
    var c=s.items.cart
    c.p=TROLLEY
    c.hidden=false
    c.sank=-1
    var o=s.items.loot
    o.p=ORIGIN
    o.fixed=true
    o.height=BASE
    for a in s.actors:
        a.swim=-1
        a.depth=0.
        a.stroke=-300
        a.dive=-300
        a.wade=0.
    s.show.merge({"levels":[BASE,BASE],"velocities":[0.,0.],
        "volume":[0.,0.],"waves":[],"high":BASE,"people":[],"current":Vector2.ZERO,
        "mouth":-1,"ship":1,"wet":-99,"hull":-104,"spray":Vector2.ZERO,
        "impact":-40,"dives":0,"pilot":-1,"sunk":0,"slide":0.,
        "spilled":false,"leaps":0,"catcher":-1,
        "draw":-1,"loaders":[],"swell":0.,"nick":Vector2.ZERO})
func ready(s):return not s.items.loot.fixed
func speed(_s,a,v):
    if a.swim>=0:return v*.672
    return v
func selectable(_s,a,id):return id!="loot" or a.swim<0
func can_catch(_s,a,o):
    return o.kind!="shipbottle" or a.swim<0
func pickup(s,a,k):
    if k=="loot":
        if s.items.loot.fixed or a.swim>=0:return false
        if s.items.loot.air>0:s.show.catcher=a.id
    return true

func _wave(s,i,p,id,strength,d=Vector2.ZERO):
    if i<0:return
    var st=s.show
    st.waves.append({"p":p,"when":s.tick,"i":i,"force":strength,"dir":d,"src":id,"lift":false})
    if st.waves.size()>18:st.waves.pop_front()
    st.impact=s.tick
    st.spray=p
    s.event("splash",p,id)

func _sink(s,k,o,i):
    if o.sank>=0:return
    o.sank=s.tick
    o.fixed=true
    o.vel=Vector2.ZERO
    var st=s.show
    st.volume[i]+=CART if k=="cart" else WEIGHT
    if not st.loaders.has(o.src):st.loaders.append(o.src)
    st.sunk+=1
    _wave(s,i,o.p,o.src,.243 if k=="cart" else .183)

func lands(s,k,o):
    var i=basin(o.p)
    if i<0:return false
    if k in PLUMBS:
        _sink(s,k,o,i)
        return true
    if k=="loot":
        s.show.current=o.vel*.39
        o.fixed=true
        o.height=s.show.levels[i]
        s.show.ship=i
        s.show.spilled=true
        _wave(s,i,o.p,o.src,.093)
        return true
    return false

func thrown(s,a,k,_forced):
    if k in PLUMBS:
        var o=s.items[k]
        if o.air>0:
            o.vel*=.711
            return
    if s.items[k].air==0:lands(s,k,s.items[k])

func cart_motion(s,c):
    if c.sank>=0 or c.vel.length_squared()<.08:return true
    var v=c.vel
    c.p=s.slide(c.p,v*s.DT,.321)
    c.yaw=atan2(v.y,-v.x)
    c.vel=v.move_toward(Vector2.ZERO,s.DT*4.)
    var i=basin(c.p,-.321)
    if i>=0:
        c.p+=v.normalized()*.453
        _sink(s,"cart",c,i)
    return true

func can_shove(s,a):
    return a.swim>=0 and a.hand=="" and not s.near_cart(a)
func shove(s,a):
    if not can_shove(s,a):return false
    a.stroke=s.tick
    var q=a.p+a.dir*.44
    _wave(s,a.swim,q,a.id,.124,a.dir)
    return true

func _crew(s):
    var st=s.show
    var volume=st.volume.duplicate()
    for a in s.actors:
        var i=basin(a.p)
        if a.escaped or a.caught:i=-1
        if i>=0:
            if a.hand=="loot":
                s._release(a,false,true)
                a.dash=false
            if i!=a.swim:
                a.dive=s.tick
                st.dives+=1
                if not st.people.has(a.id):st.people.append(a.id)
                _wave(s,i,a.p,a.id,.131+.012*a.motion.length(),a.dir*.5)
            a.wade+=a.motion.length()*s.DT
            volume[i]+=BODY+(WEIGHT if a.hand in PLUMBS else 0.)
        elif a.swim>=0:
            _wave(s,a.swim,a.p,a.id,.089)
        a.swim=i
        a.depth=move_toward(a.depth,0. if i<0 else st.levels[i]-.446,.146)
        if a.hand!="":s.items[a.hand].p=a.p
    # Water flows from the loaded side to the shallow one with a little
    # lag. Overshoot allows a good plunge to replace a missing weight.
    var level=BASE+volume[0]+volume[1]
    for i in 2:
        var diff=volume[i]-volume[1-i]
        var local=level+diff*.033
        var v=st.velocities[i]
        var h=st.levels[i]
        v+=(local-h)*.023
        v*=.862
        h+=v
        if h>.251:h=.251;v=minf(0.,v)
        st.levels[i]=h
        st.velocities[i]=v
        st.high=maxf(st.high,h)
    for k in PLUMBS+["cart"]:
        var o=s.items[k]
        if o.sank<0:continue
        o.height=lerpf(.01,-1.362,smoothstep(0.,23.,s.tick-o.sank))
        if k=="cart":o.yaw=-PI*.5+.321*smoothstep(0.,22.,s.tick-o.sank)
    for i in range(st.waves.size()-1,-1,-1):
        if s.tick-st.waves[i].when>115:st.waves.remove_at(i)

func _crest(s,o,i):
    var st=s.show
    var h=st.levels[i]
    for wave in st.waves:
        if wave.i!=i:continue
        var front=WAVE*(s.tick-wave.when)*s.DT
        var dist=o.p.distance_to(wave.p)
        var diff=front-dist
        if absf(diff)>1.31:continue
        var n=wave.p.direction_to(o.p)
        var strength=wave.force*maxf(.16,1.+wave.dir.dot(n)*.916)/(1.+dist*.053)
        h+=strength*(1.-smoothstep(.0,1.31,absf(diff)))
        if not wave.lift and diff>=-.28:
            wave.lift=true
            st.current+=(n+wave.dir*.51)*strength*8.37
            if wave.src>=0:st.pilot=wave.src
    return h

func _overflow(s,o,i,normal,mouth,h):
    var st=s.show
    var v=st.current.dot(normal)
    if h<LIP or v<.15:return false
    o.src=-4
    o.fixed=false
    o.air=32
    o.height=.64
    o.vel=normal*clampf(4.128+.513*v+(h-LIP)*3.,4.2,9.3)+(st.current-normal*v)*.43
    st.ship=-1
    st.mouth=mouth
    st.hull=s.tick
    st.nick=o.p
    st.leaps+=1
    st.draw=i
    st.swell=h
    s.event("spring",o.p)
    _wave(s,i,o.p,-1,.183)
    return true

func _ship(s):
    var st=s.show
    var o=s.items.loot
    if not o.fixed:return
    var i=st.ship
    var h=_crest(s,o,i)
    var bath=BASINS[i]
    for a in s.actors:
        if a.swim!=i:continue
        var d=a.p.distance_to(o.p)
        var n=a.p.direction_to(o.p)
        if d<1.04 and a.motion.dot(n)>0.:
            var impulse=a.motion.dot(n)
            st.current=st.current.lerp(n*impulse*1.294,.369)
            st.pilot=a.id
            if d<.68:o.p+=n*(.68-d)*.85
    st.current=st.current.limit_length(8.3)
    o.p+=st.current*s.DT
    st.slide+=st.current.length()*s.DT
    st.current*=.986
    o.height=h+.045*sin(s.tick*.109)
    o.yaw+=clampf(st.current.x*.0041,-.03,.03)
    var low=LOW if i==1 else OUT
    var border=bath.grow(-.409)
    var q=o.p.clamp(border.position,border.end)
    if o.p.distance_to(q)>.0001:
        var d=q.direction_to(o.p)
        if d.y>.91 and absf(q.x-low.x)<1.68:
            if _overflow(s,o,i,Vector2.DOWN,1 if i==1 else 2,h):return
        if i==1 and d.x<-.91 and absf(q.y-CROSS.y)<1.41:
            if _overflow(s,o,i,Vector2.LEFT,0,h):return
        if st.current.dot(d)>0.:
            if st.current.length()>2.:
                s.event("squash",q)
                st.wet=s.tick
            st.current=st.current.bounce(d)*.439
        o.p=q

func move(s,_orders):
    _crew(s)
    _ship(s)

func badge(s):
    var st=s.show
    return st.sunk>0 and st.pilot>=0 and st.catcher>=0 and st.catcher!=st.pilot and not st.spilled
func note(s):
    if s.show.spilled:return "瓶中船的航海日志上记了两次下水。"
    if s.items.cart.sank>=0:return "水族馆少了一条船，倒是多了一辆购物车。"
    return "一艘从来没有出过瓶口的船，今天靠了岸。"
