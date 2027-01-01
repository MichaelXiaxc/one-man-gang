extends "res://rules.gd"
## Three animals' interests cross here: the bird changes prizes, the cat
## stalks the reflected point, and a heavy button keeps its momentum.
## Heights are measured at the lower rim of the loose object.
const Map=preload("res://atlas_reprise.gd")
const COUNTER=Map.CAT_COUNTER
const TOP=Map.COUNTER_Y
const LINE=Map.CAT_Z
const CHUTE=Map.CURTAIN_X
const POST=Map.COIN_POST
const PLATE=Map.RECEIVING_PLATE
const MIRROR=Vector2(-5.48,3.77)
const LASER=Vector2(-7.28,1.037)
const BILL=Vector2(6.02,LINE)
const REST=Vector2(.62,LINE)
const TRAY=TOP+1.056
const HALF=1.089
const WEST=-5.616
const EAST=7.241
const VMAX=4.25
const ACCEL=3.6
const GRAVITY=18.47
const PLATE_Y=.286
const FRICTION=2.89
const SPRING=3.04
const SILK_TIME=23

static func post_y(p):
    var offset=(p-POST).abs()
    return 1.13*(1.-smoothstep(.563,1.46,offset.y))*(1.-smoothstep(.496,1.01,offset.x))

static func coin_rise(base,remaining):
    var u=remaining/32.
    return base*u+.342*sin(PI*u)

static func on_plate(p):
    var q=p-PLATE
    return q.x*q.x/1.297+q.y*q.y/.738<=1.

static func ground(p):
    if COUNTER.has_point(p):return TOP
    if on_plate(p):return PLATE_Y
    return post_y(p)

static func bill(b):
    return b.p+Vector2(sin(b.yaw),cos(b.yaw))*.689

func begin(s):
    # Replace the full-height occluder with a counter. It is impassable
    # on foot; a thrown coin and the bird can fly over its top.
    s.walls.erase(COUNTER)
    s.fences.append(COUNTER)
    s._item("mirror","glass",MIRROR)
    s._item("laser","laser",LASER)
    s._item("nickel","silvercoin",POST)
    s._item("magpie","magpie",BILL)
    s._item("tabby","cat",REST)
    var b=s.items.magpie
    b.fixed=true
    b.yaw=-PI*.5
    b.height=3.487
    b.vel=Vector2(-2.4,.0)
    var cat=s.items.tabby
    cat.fixed=true
    cat.height=TOP
    cat.vel.x=2.17
    cat.yaw=.27
    s.items.loot.fixed=true
    s.items.loot.p=bill(b)
    s.items.loot.height=b.height-.214
    s.items.nickel.fixed=false
    s.items.nickel.height=post_y(POST)
    s.items.laser.yaw=2.29
    s.items.mirror.yaw=-.816
    for a in s.actors:
        a.rise=0.
        a.mirror_metres=0.
        a.laser_metres=0.
    s.show.merge({
        "path":"beak","beak":"loot","swaps":0,"rob":0,"miss":0,
        "bank":0.,"dive":0.,"blink":-100,"peck":false,"locked_on":false,
        "lure":-1,"flight":-1,"guide":-1,"team":false,"post_lure":0,
        "earned":{},"reflected":0.,"following":-1,"flash":-100,
        "gleam":-200,"shoo":-200,"fall":-200,
        "challenge":-1,"warning":false,"clink":-100,"pop":-120,"roll":0,"silver_v":0.,"coin_up":0.,"missile":-200,"spark":-100,"shed":BILL,
        "visible":false,"red":REST,"old_red":REST,"laser_speed":0.,"aim":REST,
        "facing":cat.yaw,"nose":1.,"travel":0.,"stride":0.,"windup":0.,"stalk":0.,
        "drink":-40,"stop":-100,"grip":0.,"skid":REST,"skid_from":REST,
        "treat":REST+Vector2(.604,.0),"treat_v":Vector2(3.52,.35),"treat_h":TRAY,
        "treat_y":0.,"treat_bounce":-100,"treat_off":-1,
        "riding":0.,"haul":0.,"speed":0.,"saddle":-100,"seat":false,
        "roll_v":Vector2.ZERO,"transfer":Vector2.ZERO,
        "height":0.,"vertical":0.,"kick":-100,"escaped":false,
        "parcel":false,"plate":-100,"caught":-100,
        "drape":0.,"silk":-100,"cloth":0.,"through":false,"nick":-100},true)

func ready(s):
    return s.show.beak!="loot" and not s.items.loot.fixed

func speed(_s,a,v):
    if a.dash:return v
    if a.hand=="mirror":return v*1.21
    if a.hand=="laser":return v*(.649 if v<4. else 1.148)
    if a.hand in ["loot","nickel"]:return v/.785
    return v

func selectable(s,_a,k):
    if k=="loot" and s.items.loot.air>0:return false
    return true

func can_catch(s,a,o):
    if o.kind=="goldbutton":
        if s.show.beak=="loot" or s.show.path in ["ride","ledge","silk"]:return false
        if o.height>1.54+post_y(a.p):return false
        if s.tick-s.show.fall<10:return false
    if o.kind=="silvercoin":
        var h=o.height
        if o.air:h+=coin_rise(s.show.coin_up,o.air)
        if h>1.68+post_y(a.p):return false
    return true

func pickup(s,a,k):
    var st=s.show
    var o=s.items[k]
    if k=="loot":
        if o.fixed or st.beak=="loot" or not can_catch(s,a,o):return false
        if st.path=="out" and st.parcel and o.p.x<-5.97:st.escaped=true
        st.path="hand"
        st.caught=s.tick
        st.seat=false
    elif k=="nickel":
        if o.fixed or o.height>1.68+post_y(a.p):return false
        st.roll=0
        st.silver_v=0.
    return true

func thrown(s,a,k,_forced):
    var st=s.show
    var o=s.items[k]
    if k=="mirror":
        if o.air>0:
            st.flash=s.tick
            st.gleam=s.tick
            s.event("prism",o.p,a.id)
    elif k=="nickel":
        st.roll=0
        st.silver_v=0.
        if o.air>0:
            st.coin_up=post_y(a.p)
            st.missile=s.tick
            s.event("pinball",o.p,a.id)
    elif k=="loot":
        st.path="throw" if o.air>0 else "loose"
        st.parcel=false
    if o.air==0:o.height=ground(o.p)

func lands(s,k,o):
    var st=s.show
    if k=="nickel":
        st.roll=44
        o.height=ground(o.p)+.072
        o.vel*=.62
        st.silver_v=1.36
        s.event("ratchet",o.p,o.src)
        return true
    if k=="loot":
        if st.path in ["loose","hand","ledge","out","air"]:return true
        st.path="loose"
        if COUNTER.has_point(o.p):_ledge(s,o)
        elif on_plate(o.p):_plate(s,o)
        else:
            o.height=ground(o.p)
            o.vel=Vector2.ZERO
            s.event("drop",o.p,o.src,k)
        return true
    if k in ["mirror","laser"] and COUNTER.has_point(o.p):
        # A thrown prop on the dark leather falls off its nearest side.
        o.rollout=true
        o.height=TOP
        o.vel=Vector2(.0,2.91 if o.p.y>=LINE else -2.91)
        return true
    return false

func can_shove(s,a):
    return a.hand=="" and s.show.beak=="nickel" and a.p.distance_to(s.items.magpie.p)<2.88

func shove(s,a):
    if not can_shove(s,a):return false
    var b=s.items.magpie
    b.vel=a.p.direction_to(b.p)*11.89
    s.show.shoo=s.tick
    s.show.peck=false
    s.event("gust",b.p,a.id)
    return true

func _tools(s):
    var st=s.show
    for key in ["mirror","laser"]:
        var o=s.items[key]
        if o.owner>=0 or o.air:
            o.rollout=false
            continue
        if o.get("rollout",false):
            o.p+=o.vel*s.DT
            if not COUNTER.has_point(o.p):
                o.height=maxf(.0,o.height-.123)
                if o.height<.001:
                    o.rollout=false
                    o.vel=Vector2.ZERO
                    s.event("knock",o.p)
        else:o.height=ground(o.p)
    var c=s.items.nickel
    if c.owner>=0 or c.fixed:return
    if not c.air and not st.roll:
        # A thrown tool can knock a free coin off its edge. Which side
        # of the rim was clipped decides the take-off angle.
        for key in ["mirror","laser"]:
            var hammer=s.items[key]
            if hammer.owner>=0 or not hammer.air or hammer.vel.length()<3.57:continue
            var gap=c.p-hammer.p
            var along=hammer.vel.normalized()
            var height=hammer.height-c.height
            if height<-.706 or height>.671 or gap.length()>.786 or gap.dot(along)<-.12:continue
            var side=along.orthogonal()
            var bias=clampf(side.dot(gap)*2.19,-1.,1.)
            st.pop=s.tick
            st.missile=s.tick
            st.roll=63
            st.silver_v=5.98
            c.height+=.128
            c.vel=along*2.04+side*(1.52*bias)
            c.src=hammer.src
            hammer.vel=hammer.vel.bounce(gap.normalized())*.35
            hammer.height=maxf(ground(hammer.p),hammer.height)
            s.event("pinball",c.p,c.src)
            break
    if c.air>0:
        # The coin rises from the actual stair in front of the counter.
        c.height+=coin_rise(st.coin_up,c.air)
        return
    if st.roll>0:
        st.roll-=1
        var before=c.p
        var p=s.airborne(before,c.vel*s.DT)
        if p.distance_squared_to(before)<.00014:c.vel*=-.46
        c.p=p
        c.vel*=.971
        var y=ground(c.p)
        st.silver_v-=GRAVITY*s.DT
        c.height+=st.silver_v*s.DT
        if c.height<y+.059:
            if st.silver_v< -1.2:s.event("knock",c.p,c.src)
            c.height=y+.059
            st.silver_v=absf(st.silver_v)*.256
        if COUNTER.has_point(c.p):
            c.vel.y=move_toward(c.vel.y,2.71 if c.p.y>LINE else -2.71,.317)
            st.roll=maxi(st.roll,13)
        if st.roll==0 and c.height>y+.13:st.roll=1
        if st.roll==0:
            c.vel=Vector2.ZERO
            c.height=y
    else:c.height=ground(c.p)

func _start_drop(s,p,h,v,yv,path):
    var st=s.show
    var o=s.items.loot
    o.p=p
    o.vel=v
    o.fixed=false
    o.src=-4
    o.air=22
    o.height=h
    st.height=h
    st.vertical=yv
    st.path=path
    st.seat=false

func _swap(s,b,c):
    var st=s.show
    # The beak can reach over a railing. A prize released at the
    # contact cannot start its fall embedded in a solid wall.
    # On contact the beak turns to the coin. At nearly head-on
    # approaches it might have swung round either wing a tick ago.
    # Its final peck must not invert the trajectory of the button.
    var peck=c.p-b.p
    if peck.length()>.317:b.yaw=atan2(peck.x,peck.y)
    var p=s.airborne(c.p,bill(b)-c.p)
    var direction=c.vel.normalized()
    var crosswind=b.vel-direction*b.vel.dot(direction)
    var carry=(b.vel*.74+c.vel*.25-crosswind*.328).limit_length(8.75)
    _start_drop(s,p,b.height-.247,carry,2.53,"air")
    st.flight=c.src
    st.swaps+=1
    st.fall=s.tick
    st.blink=s.tick
    st.spark=s.tick
    st.shed=p
    st.beak="nickel"
    st.post_lure=0
    st.locked_on=false
    st.roll=0
    st.silver_v=0.
    st.parcel=false
    st.escaped=false
    st.haul=0.
    st.earned={}
    st.team=false
    st.guide=-1
    st.through=false
    c.fixed=true
    c.vel=Vector2.ZERO
    c.air=0
    s.event("spring",p,st.flight)

func _recover(s,b,c,o):
    var st=s.show
    if o.owner>=0:
        var a=s.actors[o.owner]
        a.hand=""
        a.dash=false
        a.ready=0
        a.reach=s.tick
    st.rob+=1
    st.beak="loot"
    st.challenge=-1
    st.warning=false
    st.path="beak"
    st.seat=false
    st.escaped=false
    st.team=false
    st.lure=-1
    st.following=-1
    st.reflected=0.
    st.blink=s.tick
    st.peck=false
    st.shed=bill(b)
    st.spark=s.tick
    st.roll=53
    st.silver_v=1.05
    c.fixed=false
    c.air=0
    c.p=s.airborne(o.p,st.shed-o.p)
    c.vel=Vector2(.81,3.83)
    c.height=maxf(.13,b.height-.147)
    o.fixed=true
    o.owner=-1
    o.vel=Vector2.ZERO
    o.air=0
    s.event("ratchet",o.p)

func _bird(s):
    var t=s.tick
    var st=s.show
    var b=s.items.magpie
    var m=s.items.mirror
    var c=s.items.nickel
    var o=s.items.loot
    var hand=m.owner
    var mirror=hand>=0 or t-st.flash<93
    var beam=m.p
    var moving=false
    if hand>=0:
        var a=s.actors[hand]
        beam+=a.dir*1.05
        if a.motion.length()>1.11:
            a.mirror_metres+=a.motion.length()*s.DT
            moving=true
            st.gleam=t
    elif mirror:
        hand=m.src
        moving=m.air>0
    var target=Vector2(2.28+3.87*cos(t*.022),LINE+.258*sin(t*.043))
    var speed=4.12
    var accel=24.34
    var height=3.487+.093*sin(.089*t)
    var shine=mirror and (t-st.gleam<31 or t-st.flash<93)
    var hunt=st.beak=="nickel" and t-st.fall>61 and t-st.shoo>105 and not shine
    # A magpie won't dive into a cat's whiskers at point blank range.
    # Flare away from the tray first. During the banking turn, the
    # mirror, a shooing hand or a swift change of course can intervene.
    if not hunt or not st.seat:st.challenge=-1
    elif st.challenge<0:
        st.challenge=t
        s.event("peck",b.p)
    st.warning=st.challenge>=0 and t-st.challenge<43
    if st.warning:hunt=false
    if st.beak=="nickel":
        if st.warning:
            var e=(t-st.challenge)/43.
            var side=1. if o.p.x<-.18 else -1.
            target=o.p+Vector2(side*(2.15+.682*sin(PI*e)),.596*sin(PI*e))
            speed=7.18
            accel=38.38
        elif hunt:
            if not st.peck:s.event("gust",b.p)
            target=o.p
            if st.seat:target+=st.roll_v*.104
            if o.owner>=0:target+=s.actors[o.owner].motion*.102
            speed=10.32
            accel=48.8
        elif shine:
            target=beam
            speed=6.94
            accel=26.95
            if hand==st.lure and hand>=0 and moving and b.vel.dot(o.p-b.p)<.0:
                st.post_lure+=1
        else:
            target=BILL
    elif mirror:
        target=beam
        speed=6.88
        accel=26.
    st.peck=hunt
    # Silver wins the bird's gaze only within sight. Before it turns,
    # remember which moving mirror actually led it into the exchange.
    var see=st.beak=="loot" and st.missile>st.blink and (c.air>0 or st.roll>0) and (st.locked_on or b.p.distance_to(c.p)<4.56)
    if see:
        if not st.locked_on:
            st.lure=hand if mirror and st.following==hand and hand>=0 and st.reflected>.89 and beam.distance_to(b.p)<2.67 else -1
            s.event("prism",b.p,c.src)
        target=c.p+c.vel*.082
        speed=11.95
        accel=78.
    st.locked_on=see
    var delta=target-b.p
    var distance=delta.length()
    var want=delta.limit_length(1.)*speed
    var change=want-b.vel
    st.bank=lerpf(st.bank,clampf(b.vel.normalized().cross(change)*.144,-.683,.683),.166)
    b.vel=b.vel.move_toward(want,accel*s.DT)
    var before=b.p
    b.p=(b.p+b.vel*s.DT).clamp(Vector2(-12.16,-6.97),Vector2(12.18,7.63))
    if not see and st.beak=="loot" and mirror and hand>=0:
        if st.following!=hand:
            st.following=hand
            st.reflected=0.
        if s.actors[hand].mirror_metres>.64:
            st.reflected+=maxf(0.,(b.p-before).dot(delta.normalized()))
    if b.vel.length_squared()>.14:b.yaw=lerp_angle(b.yaw,atan2(b.vel.x,b.vel.y),.46)
    if st.warning:
        var q=o.p-b.p
        b.yaw=lerp_angle(b.yaw,atan2(q.x,q.y),.83)
        height=maxf(TOP+2.202,o.height+1.08+.435*sin((t-st.challenge)*PI/43.))
    elif see:
        height=c.height+.537+minf(.63,distance*.128)
        if ground(c.p)>.49:height=maxf(3.03,height)
    elif hunt:
        height=o.height+.567+minf(1.65,distance*.18)
        if o.owner>=0:height=1.197+post_y(o.p)+minf(1.65,distance*.18)
    elif mirror:height=3.329+minf(.64,distance*.093)+.06*sin(.143*t)
    if COUNTER.grow(.17).has_point(b.p):height=maxf(height,TOP+.375)
    b.height=move_toward(b.height,height,.151)
    st.dive=move_toward(st.dive,1. if see or hunt else .0,.132)
    var beak=bill(b)
    if see and (beak.distance_to(c.p)<.827 and absf(b.height-.391-c.height)<.816):
        _swap(s,b,c)
    elif hunt and st.path!="silk" and beak.distance_to(o.p)<.719 and absf(b.height-.476-(o.height if o.owner<0 else .782+post_y(o.p)))<.78:
        _recover(s,b,c,o)
    var prize=s.items[st.beak]
    prize.p=bill(b)
    prize.height=b.height-.247

func _pointer(s):
    var st=s.show
    var pen=s.items.laser
    var previous=st.visible
    st.visible=pen.owner>=0 or pen.air>0 or s.tick<pen.get("stable",-5)
    st.old_red=st.red
    if not st.visible:
        st.laser_speed=0.
        return
    st.red=Vector2(clampf(-pen.p.x,WEST,EAST),LINE+clampf((pen.p.y-Map.LASER_Z)*.146,-.32,.32))
    st.aim=st.red
    if not previous:
        st.drink=s.tick
        st.old_red=st.red
        s.event("cat",st.red,pen.owner)
    st.laser_speed=(st.red.x-st.old_red.x)*60.
    if pen.owner>=0:
        var a=s.actors[pen.owner]
        a.laser_metres+=absf(a.motion.x)*s.DT

func _cat(s):
    var st=s.show
    var c=s.items.tabby
    var dt=s.DT
    var t=s.tick
    var dx=st.red.x-c.p.x
    var before=c.p.x
    var prior=c.vel.x
    if st.visible:
        var goal=signf(dx)*VMAX
        var moving=absf(st.laser_speed)>.01
        if moving and absf(st.laser_speed)<3.17 and absf(dx)<1.67:
            goal=clampf(st.laser_speed+dx*1.83,-VMAX,VMAX)
        if absf(dx)<.058:goal=clampf(st.laser_speed,-VMAX,VMAX) if moving else 0.
        if absf(goal)>1. and absf(prior)<.09 and t-st.windup>18:st.windup=t
        var rate=ACCEL
        if prior*goal<0.:rate=16.7
        elif absf(goal)+.038<absf(prior):rate=14.82
        c.vel.x=move_toward(prior,goal,dt*rate)
        if absf(dx)<=absf(c.vel.x*dt)+.018 and c.vel.x*dx>=0.:
            c.vel.x=clampf(dx/dt,-VMAX,VMAX)
            if absf(dx)<.041 and not moving:c.vel.x=0.
    else:
        c.vel.x=move_toward(prior,.0,dt*9.36)
        st.aim=st.treat if st.treat_off<0 else c.p+Vector2(.46*cos(.024*t),1.)
    c.p.x=clampf(c.p.x+c.vel.x*dt,WEST,EAST)
    if st.visible and absf(c.p.x-st.red.x)<.084 and absf(st.laser_speed)<.01:
        if absf(prior)>2.65:
            st.stop=t
            st.grip=absf(prior)
            st.skid_from=c.p-Vector2(signf(prior)*.736,.0)
            st.skid=c.p
            s.event("squash",c.p)
        c.vel.x=.0
    var dist=absf(c.p.x-before)
    st.travel+=dist
    st.stride=lerpf(st.stride,minf(1.,absf(c.vel.x)/VMAX),.39)
    st.stalk=lerpf(st.stalk,1. if st.visible and absf(dx)<.72 else .0,.121)
    if absf(c.vel.x)>.378:st.nose=signf(c.vel.x)
    # Sit back on the far cushion. The forepaws remain clear of the
    # guest climbing the last step to offer a coin.
    var perch=st.stalk*smoothstep(6.05,7.21,c.p.x)*(1.-st.stride)
    var facing=st.nose*(1.193+.259*st.stride-1.525*perch)
    if not st.visible:
        # After the pastry rolls away, peer over the near lip of the desk.
        var curious=1.-st.stride
        var idle=.213*cos(.046*t)+.131*sin(.093*t)
        var head=lerpf(.653,idle,smoothstep(20.,71.,t))
        facing=lerpf(facing,head,curious)
    st.facing=lerp_angle(st.facing,facing,.207)
    c.yaw=st.facing
    # The valuer's silk lifts in the wake of a running cat. A slow cat
    # can walk beneath it, but the higher button touches the fringe.
    var pressure=smoothstep(2.69,3.93,absf(c.vel.x))*(1.-smoothstep(.98,2.18,absf(c.p.x-CHUTE)))
    st.drape=move_toward(st.drape,pressure,.147 if pressure>st.drape else .0189)
    if st.seat:
        st.riding+=dist
        st.haul+=dist
        var hand=s.items.laser.owner
        if hand>=0 and s.actors[hand].laser_metres>.86 and st.visible and (st.red.x-before)*(c.p.x-before)>0.:
            st.earned[hand]=st.earned.get(hand,.0)+dist
            if st.earned[hand]>3.:st.guide=hand
    if st.lure>=0 and st.flight>=0 and st.guide>=0 and st.post_lure>=15:
        if st.lure!=st.flight and st.lure!=st.guide and st.guide!=st.flight:st.team=true


func _ride(s,o):
    var st=s.show
    var c=s.items.tabby
    var dt=s.DT
    var last=o.p
    # Integrate the button in the world frame before applying friction.
    # A standing cat never teleports the cargo into a programmed launch.
    o.p+=st.roll_v*dt
    var u=o.p-c.p
    st.roll_v.x=move_toward(st.roll_v.x-SPRING*u.x*dt,c.vel.x,FRICTION*dt)
    st.roll_v.y=move_toward(st.roll_v.y-7.6*u.y*dt,.0,5.83*dt)
    o.height=TRAY+.061*u.x*u.x+.071*u.y*u.y
    if last.x>CHUTE+.103 and o.p.x<=CHUTE+.103:
        st.nick=s.tick
        if st.drape<.37 and absf(st.roll_v.x)<3.38:
            st.path="silk"
            st.seat=false
            st.silk=s.tick
            st.transfer=o.p
            st.speed=absf(st.roll_v.x)
            st.through=true
            s.event("prism",o.p)
            return
    if absf(u.x)<=HALF and absf(u.y)<.529:return
    var slip=st.roll_v-c.vel
    if absf(u.y)>=.529 and absf(slip.y)<1.37:
        st.roll_v.y*=-.34
        o.p.y=c.p.y+signf(u.y)*.508
        return
    if absf(u.x)>HALF and absf(slip.x)<1.08:
        st.roll_v.x=c.vel.x-slip.x*.36
        o.p.x=c.p.x+signf(u.x)*(HALF-.026)
        return
    st.kick=s.tick
    st.speed=st.roll_v.length()
    st.parcel=st.haul>6.52 and s.tick-st.stop<37 and st.grip>3.25 and st.roll_v.x< -1.83
    _start_drop(s,o.p,o.height,st.roll_v,.468,"out")
    s.event("spring",o.p,st.guide)

func _silk(s,o):
    var st=s.show
    var u=clampf((s.tick-st.silk)/float(SILK_TIME),0.,1.)
    # The weighted edge runs west on the guide wire under the parcel.
    # When the fabric runs out, gravity takes over again.
    st.cloth=u
    o.p=st.transfer+Vector2(-1.27*u,.136*sin(PI*u))
    o.height=TRAY+.053-.86*u*u
    if u>=1.:
        st.kick=s.tick
        st.parcel=false
        _start_drop(s,o.p,o.height,Vector2(-2.36,-.39),-3.11,"out")
        s.event("knock",o.p,st.guide)

func _ledge(s,o):
    var st=s.show
    o.height=TOP
    o.air=0
    o.fixed=true
    o.vel*=.63
    st.path="ledge"
    st.seat=false
    st.miss+=1
    s.event("knock",o.p,o.src)

func _plate(s,o):
    var st=s.show
    st.plate=s.tick
    if st.parcel:st.escaped=true
    st.path="loose"
    o.fixed=false
    o.height=PLATE_Y
    o.vel=Vector2.ZERO
    o.air=0
    s.event("bell",o.p)

func receive(s,o):
    var st=s.show
    if st.path not in ["air","out"]:return false
    # Horizontal wall tests, reaching hands and the van's rubber bumper
    # are shared with regular throws. This contact also has a height test.
    var previous=st.height
    st.vertical-=GRAVITY*s.DT
    st.height+=st.vertical*s.DT
    o.height=st.height
    o.air=22
    var c=s.items.tabby
    var gap=o.p-c.p
    if st.path=="air" and previous>=TRAY and st.height<=TRAY and st.vertical<0.:
        if absf(gap.x)<=HALF+.101 and absf(gap.y)<=.727:
            # The rolled edge catches the rim of a button. A piece
            # already heading out at speed still skips over that lip.
            if absf(gap.y)>.521:
                if o.vel.y*signf(gap.y)>2.693:return false
                o.p.y=c.p.y+signf(gap.y)*.493
                o.vel.y=-signf(gap.y)*clampf(absf(o.vel.y)*.46,.56,1.38)
                st.clink=s.tick
                s.event("knock",o.p)
            st.path="ride"
            st.saddle=s.tick
            st.seat=true
            # Leather absorbs the normal impact. Sliding along the silk
            # remains visible for several strides, even on a good catch.
            st.roll_v=c.vel+(o.vel-c.vel)*.86
            o.fixed=true
            o.air=0
            o.height=TRAY
            o.vel=Vector2.ZERO
            s.event("cat",c.p)
            return true
    if st.height>ground(o.p) or st.vertical>0.:return false
    if COUNTER.has_point(o.p):
        _ledge(s,o)
        return true
    if on_plate(o.p):
        _plate(s,o)
        return true
    st.path="loose"
    o.fixed=false
    o.air=0
    o.height=ground(o.p)
    o.vel=Vector2.ZERO
    s.event("drop",o.p,-4,"loot")
    return false

func _loose(s):
    var st=s.show
    var o=s.items.loot
    if st.path=="ride":_ride(s,o)
    elif st.path=="silk":_silk(s,o)
    elif st.path=="ledge":
        o.p+=o.vel*s.DT
        o.vel=o.vel.move_toward(Vector2.ZERO,.136)
        if not COUNTER.has_point(o.p):
            _start_drop(s,o.p,TOP,o.vel,.0,"out")
    if st.path=="silk":st.cloth=clampf((s.tick-st.silk)/float(SILK_TIME),.0,1.)
    else:st.cloth=move_toward(st.cloth,.0,.063)

func _treat(s):
    var st=s.show
    if st.treat_off>=0:return
    var c=s.items.tabby
    var dt=s.DT
    st.treat+=st.treat_v*dt
    if st.treat_bounce<0 and st.treat.distance_to(c.p)<HALF:
        var u=st.treat-c.p
        st.treat_h=TRAY+.058*u.x*u.x
        st.treat_v.x=move_toward(st.treat_v.x-SPRING*u.x*dt,c.vel.x,FRICTION*dt)
        return
    st.treat_y-=GRAVITY*dt
    st.treat_h+=st.treat_y*dt
    if st.treat_h<=ground(st.treat):
        st.treat_h=ground(st.treat)
        st.treat_y=absf(st.treat_y)*.36
        st.treat_v*=.73
        if st.treat_bounce<0:
            st.treat_bounce=s.tick
            st.treat_v.y=2.24
            s.event("knock",st.treat)
        if st.treat_h<.13:
            st.treat_off=s.tick
            s.event("switch",st.treat)

func move(s,_orders):
    for a in s.actors:a.rise=post_y(a.p)
    _tools(s)
    _pointer(s)
    _cat(s)
    _treat(s)
    _loose(s)
    _bird(s)

func badge(s):return s.show.escaped

func note(s):
    if s.show.escaped:return "猫拒绝签收罚单。它坚持说自己刹住了。"
    if s.show.through:return "估价师只拉了一下帘子，快递就自己下了轿。"
    if s.show.pop>0:return "估价师说，银币是被撞飞的。喜鹊说，这是它捡到的。"
    if s.show.riding<.1:return "快递员睡得很熟。它的签收单上只有一根羽毛。"
    return "喜鹊改了三回口供。猫只肯按一个爪印。"

