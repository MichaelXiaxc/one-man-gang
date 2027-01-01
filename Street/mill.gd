extends "res://rules.gd"
## A trail belongs to the wood it was printed on. Both the toe and its
## direction live in the turntable's frame. Moving a duck is a separate
## question: it must reach each morsel on its own two feet.
const Map=preload("res://atlas_reprise.gd")
const ORIGIN=Map.MILL_CENTER
const R=Map.DISC_RADIUS
const HUB=Map.HUB_RADIUS
const NESTS=Map.NESTS
const BIRDS=["gold","peach","custard"]
const FEED=[Vector2(-8.77,-.4),Vector2(-3.62,-6.55),Vector2(8.77,-.4),Vector2(0.,5.56)]
const RAILS=["cart","north"]
const CARS=[Vector2(-2.38,5.54),Vector2(2.38,-5.77)]
const BASKET=Vector2(1.63,5.85)
const FRUIT=Vector2(3.80,4.84)
const DRIVE=.24
const BITE=1.54
const PITCH=.473
const LIMIT=102
const FLIGHT=19
const VERT=.088
const AXES=[Vector2.RIGHT,Vector2.RIGHT,Vector2.LEFT]

static func load_drag(filled):
    return 1.-.084*filled

static func board(p):
    var r=p.distance_squared_to(ORIGIN)
    return r<R*R and r>HUB*HUB

static func soft(i,p):
    # A duck waiting in deep straw pecks at the dry flour. To launch it
    # first needs both feet clear of the physical nest and the food pile.
    var d=(p-NESTS[i])/Vector2(.995,.862)
    return d.length_squared()<1. or p.distance_squared_to(FEED[i])<1.04

static func landing(p):
    for i in 3:
        if Map.LANDINGS[i].has_point(p):return i
    return -1

static func water(p):
    var r=p.distance_squared_to(ORIGIN)
    if r<=R*R or r>=Map.MILL_RADIUS*Map.MILL_RADIUS:return false
    return not Map.MILL_BRIDGE.has_point(p) and landing(p)<0

static func point(st,d):
    return ORIGIN+d.p.rotated(st.turn) if d.wood else d.p

static func toe(st,d):
    return d.dir.rotated(st.turn) if d.wood else d.dir

static func lip(s):
    var o=s.items.loot
    if o.owner<0:return o.p
    var a=s.actors[o.owner]
    return a.p+a.dir*.806

func begin(s):
    var st=s.show
    s.items.loot.p=BASKET
    s._item("north","cart",CARS[1])
    s._item("fruit","melon",FRUIT)
    st.merge({"turn":0.,"spin":DRIVE,"fast":DRIVE,"index":0,"tracks":[],"filled":0,"passengers":[],
        "boarded":0,"misses":0,"team":false,"shared":0,"cartwork":{},"guides":[],
        "dust":-100,"scatter":Vector2.ZERO,"spray":-100,"splash":Vector2.ZERO,
        "jump":-100,"packed":-1,"braked":0.,"pumps":0,
        "crumb":Vector2(-4.08,.17),"bowl":BASKET,"low":0.,"drift":Vector2.ZERO})
    for i in 2:
        var c=s.items[RAILS[i]]
        c.hidden=false
        c.fixed=true
        c.p=CARS[i]
        c.yaw=-PI*.5 if i==0 else PI*.5
        c.merge({"roll":0.,"stroke":0.,"speed":.0,"recoil":false,"hit_at":-901})
    for i in 3:
        var p=NESTS[i]
        s._item(BIRDS[i],"duckling",p)
        var o=s.items[BIRDS[i]]
        o.fixed=true
        o.hidden=false
        o.merge({"face":AXES[i],"last":AXES[i],"aim":-1,"nibbles":0,"bites":{},"pace":0.,
            "travel":0.,"hopping":-1,"from":p,"to":p,"watch":-100,"meal":-100,"pause":0,
            "aboard":false,"crossed":false,"foot":-1,"focus":0.,"glance":AXES[i],
            "peck":-120,"windup":0,"search":0,"resting":p,
            "missed":-1,"flap":p,"drop":0.,"stretch":0.})
        o.yaw=atan2(o.face.x,o.face.y)
    for a in s.actors:
        a.merge({"flour":0.,"next":0.,"wading":false,"previous":-1,
            "deck":false,"rim":false,"left":false,"glide":Vector2.ZERO,"tilt":0.})

func ready(s):return s.show.filled==3

func speed(_s,a,v):
    if a.wading:return v*(.41 if a.hand=="loot" else .568)
    return v

func handle(s,a):
    if a.hand=="loot" and s.at_van(a) and not ready(s):return "ramp"
    return ""

func pickup(s,_a,k):
    if k=="loot":
        s.items.loot.yaw=0.
    return true

func _pushable(s,a):
    for i in 2:
        var c=s.items[RAILS[i]]
        var back=1. if i==0 else -1.
        var d=a.p-c.p
        if absf(d.x)<.90 and d.y*back>-.08 and d.length()<1.87 and not c.recoil and c.speed<.9:return i
    return -1

func can_shove(s,a):
    return a.hand=="" and (_pushable(s,a)>=0 or board(a.p))

func shove(s,a):
    if a.hand!="":return false
    var i=_pushable(s,a)
    if i>=0:
        var c=s.items[RAILS[i]]
        a.dir=Vector2.UP if i==0 else Vector2.DOWN
        c.src=a.id
        c.speed=9.85
        c.hit=[]
        s.event("cart",c.p,a.id)
        return true
    if not board(a.p):return false
    _spin(s,-(a.p-ORIGIN).cross(a.dir)*.074)
    a.glide=a.dir*2.65
    s.event("bump",a.p,a.id)
    return true

func _spin(s,amount):
    var st=s.show
    st.spin=clampf(st.spin+amount,-1.93,2.36)
    st.fast=maxf(st.fast,absf(st.spin))

func thrown(s,a,k,_forced):
    var o=s.items[k]
    if k=="loot" and o.air>0:o.vel*=load_drag(s.show.filled)
    if k!="fruit" or not o.air or not board(a.p):return
    var reaction=-(a.p-ORIGIN).cross(o.vel)*.0174
    _spin(s,reaction)
    if reaction<-.09:
        s.show.braked-=reaction
    s.event("gust",a.p,a.id)

func lands(s,k,o):
    if k=="fruit" and board(o.p):
        var strike=(o.p-ORIGIN).cross(o.vel)*.0125
        _spin(s,strike)
        if strike<-.09:
            s.show.braked-=strike
        s.event("knock",o.p,o.src)
    if k=="loot" and not water(o.p):s.event("knock",o.p,o.src)
    if water(o.p):
        _splash(s,o.p,o.src)
        o.vel=Vector2.ZERO
        o.height=0.
        return true
    return false

func _splash(s,p,id):
    var st=s.show
    st.spray=s.tick
    st.splash=p
    s.event("splash",p,id)

func cart_motion(s,_c):
    # The rails terminate in a spring-loaded roller. Tangential momentum
    # delivered at its off-centre contact turns the deck. The handles then
    # return under their own weight and may be pushed again.
    var st=s.show
    for i in 2:
        var c=s.items[RAILS[i]]
        var axis=Vector2.UP if i==0 else Vector2.DOWN
        var end=absf(CARS[i].y-ORIGIN.y)-sqrt(R*R-Map.WHEEL_OFFSET*Map.WHEEL_OFFSET)-.50
        if c.recoil:
            c.speed=move_toward(c.speed,-1.69,8.9*s.DT) if s.tick-c.hit_at>31 else c.speed*.883
        elif c.speed>0.:c.speed=move_toward(c.speed,0.,2.85*s.DT)
        else:continue
        var d=c.speed*s.DT
        c.roll+=d
        c.stroke=clampf(c.stroke+d,0.,end)
        c.p=CARS[i]+axis*c.stroke
        c.vel=axis*c.speed
        if c.speed>3.6:
            for a in s.actors:
                if a.id==c.src or a.escaped or a.id in c.hit:continue
                if a.p.distance_to(c.p)<.76:
                    s._fall(a,c.src,axis)
                    c.hit.append(a.id)
        if not c.recoil and c.stroke>=end-.0001:
            var impulse=(c.p-ORIGIN).cross(c.vel)*.063
            var old=st.spin
            _spin(s,impulse)
            var gain=st.spin-old
            if gain>.05:
                st.cartwork[c.src]={"speed":gain,"arc":0.,"time":s.tick}
                st.pumps+=1
            c.recoil=true
            c.hit_at=s.tick
            c.speed=-2.32
            s.event("ratchet",c.p,c.src)
        elif c.recoil and c.stroke<=.0001:
            c.speed=0.
            c.recoil=false
            c.vel=Vector2.ZERO
            s.event("switch",c.p,c.src)
    return true

func _spin_wood(s):
    var st=s.show
    for a in s.actors:
        a.deck=board(a.p) and not a.escaped and not a.caught
        if not a.deck:
            a.glide=Vector2.ZERO
            a.tilt=0.
            continue
        # Equal and opposite impulse from a running shoe on the turntable.
        var force=-(a.p-ORIGIN).cross(a.motion)*s.DT*(.033 if a.hand=="fruit" else .019)
        _spin(s,force)
        a.tilt=lerpf(a.tilt,clampf(force*18.,-.29,.29),.24)
    st.spin=lerpf(st.spin,DRIVE,.0124)
    var theta=st.spin*s.DT
    st.turn+=theta
    for id in st.cartwork:
        var work=st.cartwork[id]
        work.speed*=.9876
        work.arc+=minf(maxf(st.spin,0.),work.speed)*s.DT
    for a in s.actors:
        if not a.deck:continue
        a.p=ORIGIN+(a.p-ORIGIN).rotated(theta)
        if a.glide.length_squared()>.002:
            a.p=s.slide(a.p,a.glide*s.DT)
            a.glide*=.83
        if a.hand!="":s.items[a.hand].p=a.p
    for key in ["loot","fruit"]:
        var o=s.items[key]
        if o.owner>=0 or o.air:continue
        if board(o.p):
            o.p=ORIGIN+(o.p-ORIGIN).rotated(theta)
            o.yaw-=theta
        elif water(o.p):
            # Cork gradually drifts to the outer quay. An errant drop
            # can be retrieved from either side of the narrow channel.
            var r=o.p-ORIGIN
            o.p=ORIGIN+r.rotated(.16*theta)+r.normalized()*.012
    var basket=s.items.loot
    st.drift=Vector2.ZERO
    if basket.owner>=0:
        st.drift=(lip(s)-st.bowl).limit_length(.13)
        var a=s.actors[basket.owner]
        var still=a.motion.length()<3.77 and not water(a.p)
        st.low=move_toward(st.low,1. if still else 0.,.138)
    else:st.low=0.
    if basket.owner<0 and not basket.air and board(basket.p):
        st.drift=(basket.p-ORIGIN)-(basket.p-ORIGIN).rotated(-theta)
    st.bowl=lip(s)
    for name in BIRDS:
        var bird=s.items[name]
        if not bird.aboard or bird.hidden or bird.hopping>=0:continue
        bird.p=ORIGIN+(bird.p-ORIGIN).rotated(theta)
        bird.face=bird.face.rotated(theta)
        bird.last=bird.last.rotated(theta)
        bird.yaw-=theta

func _mark(s,a,p,d):
    var st=s.show
    var wood=board(p)
    var q=(p-ORIGIN).rotated(-st.turn) if wood else p
    var dir=d.rotated(-st.turn) if wood else d
    a.left=not a.left
    st.tracks.append({"p":q,"dir":dir,"wood":wood,"by":a.id,"t":s.tick,
        "idx":st.index,"prev":a.previous,"left":a.left,"eaten":0,"mask":0})
    a.previous=st.index
    st.index+=1
    if st.tracks.size()>LIMIT:st.tracks.pop_front()
    a.next=PITCH

func _shoe(s,a):
    if a.escaped or a.caught or a.fallen>0:return
    var st=s.show
    var wet=water(a.p)
    var plate=board(a.p)
    var hat=a.p.distance_squared_to(ORIGIN)<=HUB*HUB
    if wet or hat:
        if a.flour>.01 or wet and not a.wading:
            _splash(s,a.p,a.id)
        a.flour=0.
        a.previous=-1
        a.next=0.
        a.wading=wet
        a.rim=false
        return
    a.wading=false
    var step=a.motion.length()*s.DT
    if step<.0001:return
    for pile in FEED:
        if a.p.distance_squared_to(pile)>.724*.724:continue
        if a.flour<=.01:
            a.previous=-1
            st.dust=s.tick
            st.scatter=a.p
            s.event("bell",a.p,a.id)
        a.flour=6.16
    if a.flour<=.01:return
    a.flour=maxf(0.,a.flour-step)
    a.next-=step
    var dir=a.motion.normalized()
    # Material changes, and the last narrow board on each barge, catch
    # the toe of a shoe even if its heel fell on the previous plank.
    var on_lip=landing(a.p)>=0
    if plate and not a.rim:
        _mark(s,a,a.p,dir)
    elif on_lip and (water(a.p+a.motion*s.DT) or not a.rim and a.next<=.077):
        _mark(s,a,a.p,dir)
    elif a.next<=0.:_mark(s,a,a.p,dir)
    a.rim=plate or on_lip

func _team(s,o):
    # Actual assistance only. The guide has already led this bird; a
    # DIFFERENT recorded push must still be driving the landing beneath it.
    var st=s.show
    for id in st.cartwork:
        var w=st.cartwork[id]
        if w.arc<.19 or w.speed<.050 or st.spin<DRIVE+.035:continue
        for leader in o.bites:
            if leader!=id and o.bites[leader]>=2 and o.travel>.66:st.team=true

func _aim(st,o,i):
    var best=-INF
    var target=null
    var near_dist=3.2
    var neck=o.last
    for food in st.tracks:
        if food.mask&(1<<i):continue
        if food.wood==false and o.aboard and o.p.distance_to(ORIGIN)<R-.29:continue
        var q=point(st,food)
        var d=o.p.distance_to(q)
        if food.idx==o.aim and d<1.97:return food
        if d<near_dist:
            neck=o.p.direction_to(q)
            near_dist=d
        if d>BITE:continue
        var dir=toe(st,food)
        var forward=o.last.dot(o.p.direction_to(q))
        var score=-d+forward*.246+o.last.dot(dir)*.071
        # Prefer the next footprint in this trail over a newer one that
        # merely crosses it. New routes remain available once it runs out.
        if food.prev==o.foot and o.foot>=0:score+=.64
        if food.wood and not o.aboard:score+=.18
        if d<.54 or forward>-.63 or o.search>28:
            if score>best:
                best=score
                target=food
    o.glance=neck
    o.focus=1.-smoothstep(.93,3.2,near_dist)
    o.aim=target.idx if target!=null else -1
    return target

func _seat(s,o,i):
    var st=s.show
    var basket=s.items.loot
    var rim=lip(s)
    if o.missed>=0:
        # A startled duck flaps back and lands on its bottom. Its return
        # has a finite duration even when someone snatches away the basket.
        var u=clampf((s.tick-o.missed)/14.,0.,1.)
        o.p=o.flap.lerp(o.from,smoothstep(0.,1.,u))
        o.height=lerpf(o.drop,VERT if board(o.from) else .0,u)+.321*sin(PI*u)
        if u>=1.:
            o.missed=-1
            o.watch=s.tick
            o.aboard=board(o.p)
            s.event("squash",o.p)
        return true
    if o.hopping>=0:
        var u=clampf((s.tick-o.hopping)/float(FLIGHT),0.,1.)
        # Leap with the velocity of the rim at takeoff. A snatched
        # basket or a sharp change in speed can still leave it behind.
        var reach=.97+.286*smoothstep(.49,.91,u)
        var miss=basket.air>0 or rim.distance_to(o.to)>reach or rim.distance_to(o.from)>2.23 or water(rim)
        if miss and u>.25:
            o.hopping=-1
            o.missed=s.tick
            o.flap=o.p
            o.drop=o.height
            o.stretch=u
            o.aboard=false
            o.pace=0.
            st.misses+=1
            return true
        var end=o.to.lerp(rim,smoothstep(.24,.91,u))
        o.p=o.from.lerp(end,u)
        o.height=.073+.97*sin(u*PI)+u*(.728-.154*st.low if basket.owner>=0 else .336)
        o.yaw=atan2(end.x-o.from.x,end.y-o.from.y)
        if u>=1.:
            o.hidden=true
            o.hopping=-1
            if board(rim):_team(s,o)
            st.filled+=1
            st.passengers.append(i)
            st.jump=s.tick
            s.event("pass",rim)
            if st.filled==3:
                st.packed=s.tick
                s.event("bell",rim)
        return true
    if basket.air or water(rim) or s.tick-o.watch<28 or o.nibbles<2:return false
    if water(o.p) or soft(i,o.p):return false
    if o.p.distance_to(rim)>1.46:return false
    # Wait one beat through a wrist turn before judging the moving rim.
    if basket.owner>=0 and (st.low<.36 or s.actors[basket.owner].motion.length()>3.77 or st.drift.length()>.077):return false
    o.hopping=s.tick
    o.from=o.p
    o.to=rim+st.drift*11.
    o.aim=-1
    o.pace=0.
    s.event("spring",o.p)
    return true

func _duck(s,o,i):
    if o.hidden:return
    var st=s.show
    if _seat(s,o,i):return
    o.height=VERT if o.aboard else 0.
    if o.pause>0:
        o.pause-=1
        o.pace=0.
        return
    var food=_aim(st,o,i)
    if food==null:
        o.search+=1
        o.pace=0.
        var look=o.last.rotated(.418*sin(.055*o.search+i))
        if o.focus>.01:look=o.glance
        elif o.nibbles>=2 and lip(s).distance_to(o.p)<2.94:
            look=o.p.direction_to(lip(s))
            o.focus=1.-smoothstep(1.54,2.94,lip(s).distance_to(o.p))
        elif not o.aboard:
            var grain=ORIGIN+st.crumb.rotated(st.turn)
            var gap=grain.distance_to(o.p)
            if gap<4.2:
                look=o.p.direction_to(grain)
                o.focus=1.-smoothstep(2.66,4.2,gap)
        o.face=o.face.lerp(look,.12).normalized()
        o.yaw=atan2(o.face.x,o.face.y)
        o.windup=0
        if water(o.p):
            o.p=o.p.move_toward(o.resting,4.31*s.DT)
            o.height=.09
        return
    var p=point(st,food)
    var dist=o.p.distance_to(p)
    var heading=o.p.direction_to(p)
    o.search=0
    o.focus=1.
    o.face=o.face.lerp(heading if dist>.087 else toe(st,food),.49).normalized()
    o.yaw=atan2(o.face.x,o.face.y)
    if food.wood and not o.aboard and o.windup<4:
        o.windup+=1
        o.pace=0.
        return
    if dist<=.118:
        food.mask|=1<<i
        food.eaten+=1
        if food.wood:st.shared=maxi(st.shared,food.eaten)
        o.nibbles+=1
        o.bites[food.by]=o.bites.get(food.by,0)+1
        if o.bites[food.by]>=2 and not st.guides.has(food.by):st.guides.append(food.by)
        o.foot=food.idx
        o.aim=-1
        o.last=toe(st,food)
        o.peck=s.tick
        o.pace=0.
        if o.nibbles%3==1:
            o.pause=3
            o.meal=s.tick
            s.event("switch",o.p)
        return
    var q=o.p.move_toward(p,(4.24-.184*i)*s.DT)
    o.pace=1.
    o.travel+=o.p.distance_to(q)
    o.p=q
    if water(q):
        var extension=clampf((Map.BILL_REACH-q.distance_to(ORIGIN))/(Map.BILL_REACH-R),0.,1.)
        o.height=.18*sin(extension*PI)+VERT*extension
    elif not o.aboard:o.resting=q
    if not o.aboard and board(q):
        if not o.crossed:
            o.crossed=true
            st.boarded+=1
            _team(s,o)
            s.event("ratchet",q,food.by)
        o.aboard=true
        o.windup=0
    elif o.aboard and not board(q):o.aboard=false

func move(s,_orders):
    _spin_wood(s)
    for j in range(s.show.tracks.size()-1,-1,-1):
        var mark=s.show.tracks[j]
        var age=s.tick-mark.t
        if not mark.wood and age>(149 if mark.eaten>0 else 452) or mark.eaten==3 and age>90:
            s.show.tracks.remove_at(j)
    for a in s.actors:_shoe(s,a)
    for i in 3:_duck(s,s.items[BIRDS[i]],i)

func badge(s):
    return s.show.shared==3 and s.show.boarded==3

func note(s):
    if s.show.shared==3:return "码头只查到一串脚印。三只鸭都说那是自己的午饭。"
    if not s.show.boarded:return "三只鸭都没买船票。篮子自己靠了岸。"
    return "水车转到天亮。鸭子已经换了三趟船。"

