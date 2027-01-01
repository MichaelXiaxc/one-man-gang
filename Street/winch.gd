extends RefCounted
## The pickup shears the mortar by stretching a single steel cable round a
## bollard. When the retaining ring comes off, the safe rides its own bearings.
const POST=Vector2(-4.5,3.87)
const TRUCK=Vector2(-.82,3.87)
const ORIGIN=Vector2(-4.5,-5.74)
const SHOULDER=2.08
const LIMIT=7.46
const GRAVITY=1./60.

static func start(s):
    s.show.merge({"strain":0.,"draw":0.,"puller":-1,"release":-1,"snag":-1,
        "braked":-1,"brake_pos":Vector2.ZERO,"carted":false,"carted_tick":-1,
        "chipped":false,"jerk":0.,"recoil":Vector2.ZERO,
        "skidding":0.,"tyre_start":Vector2.ZERO,"tyre_end":Vector2.ZERO,"buckle":-100})
    s.items.loot.kind="gold"

static func unhitched(s):
    return s.show.release>=0

static func catchable(s):
    return unhitched(s) and s.items.loot.owner==-1

static func load(s):
    if not catchable(s):return false
    var load_pos=s.items.loot.p
    return s.within(s.car.p,load_pos,2.18)

static func picked_up(s,a):
    var st=s.show
    var o=s.items.loot
    if st.braked<0:
        st.brake_pos=o.p
        st.braked=s.tick
        if o.vel.length()>1.2 or st.carted:
            s.assist=s.assist or (st.puller>=0 and st.puller!=a.id)
            s.event("pass",o.p,a.id,"刹车")
            s.event("ratchet",o.p,a.id)
            if not st.carted or st.snag<0:st.snag=a.id
            if not a.ride and not st.carted and o.vel.y>2.96:
                st.skidding=o.vel.y*.701
                st.tyre_start=a.p
                st.tyre_end=a.p
                s.event("squash",a.p,a.id)
    if st.carted:
        s.items.cart.hidden=true
        s.items.cart.vel=Vector2.ZERO
    o.yaw=PI if st.skidding>0. else 0.
    if st.skidding>0.:a.dir=Vector2.UP

static func buckle(s,p):
    var st=s.show
    st.buckle=s.tick
    st.buckle_from=p
    st.chipped=true
    s.damage+=3300
    s.flash=7
    s.event("smash",p,st.puller,"车轴")

static func brake(s,a,direction):
    var st=s.show
    if st.skidding<=.0 or a.hand!="loot" or a.id!=st.snag:return
    # Momentum survives contact with a soft target. An earlier intercept
    # buys more road. Digging in against the rollers shortens the slide.
    var v=st.skidding
    var friction=12.42+10.8*maxf(.0,-direction.y)+1.95*absf(direction.x)
    var old=a.p
    a.p=s.slide(old,Vector2.DOWN*v*GRAVITY)
    st.skidding=move_toward(v,.0,friction*GRAVITY)
    if a.p.y>=LIMIT or a.p.y-old.y<.00001:
        a.p.y=minf(a.p.y,LIMIT)
        if v>2.83 and not st.chipped:buckle(s,a.p)
        else:s.event("bump",a.p,a.id)
        st.skidding=.0
    st.tyre_end=a.p
    a.motion+=(a.p-old)/GRAVITY
    a.give=Vector2.DOWN*v*.031
    if direction.length_squared()<.01:a.dir=Vector2.UP
    if v>2.58:s.items.loot.yaw=lerp_angle(s.items.loot.yaw,PI,.45)
    s.items.loot.p=a.p

static func pull(s):
    var st=s.show
    var truck=s.car
    var o=s.items.loot
    # Only the radial component winds out cable. Steering in an arc around the
    # bollard, letting go or reversing pays out slack in exactly the same way.
    var span=truck.p-POST
    if span.x<.3 or span.y< -2.75:
        span=span.clamp(Vector2(0.,-2.75),Vector2(25.,5.))
    var extension=maxf(0.,span.length()-TRUCK.distance_to(POST)-.44)
    var tension=maxf(0.,extension-(o.p.y-ORIGIN.y))
    st.draw=extension
    st.strain=clampf(tension/1.46,0.,1.)
    if st.strain>=.05 and st.puller<0 and truck.driver>=0:
        st.puller=truck.driver
        s.event("ratchet",POST,truck.driver)
    if not s.broken:
        var advanced=minf(extension*.34,.98)
        var old=o.p.y
        o.p.y=move_toward(o.p.y,ORIGIN.y+advanced,.045)
        st.jerk=(o.p.y-old)*60.
        if tension<1.46:return
        s._break_wall(s.gates[0].rect.get_center(),truck.driver)
        s.struck=true
        o.vel=Vector2.DOWN*3.75
        truck.vel*=.76
        s.event("spring",POST,truck.driver)
    var force=clampf(tension*35.,0.,78.)
    var speed=clampf(o.vel.y+(force-8.8)*GRAVITY,0.,11.7)
    o.vel=Vector2(0.,speed)
    st.jerk=speed
    o.p+=o.vel*GRAVITY
    o.p.y=minf(o.p.y,ORIGIN.y+extension+.9)
    # The open hook slips off the end of the rack. There is no hidden timer.
    if o.p.y>=SHOULDER:
        st.release=s.tick
        st.recoil=truck.p
        o.src=st.puller
        o.vel=Vector2.DOWN*maxf(speed,3.68)
        s.event("ratchet",o.p,st.puller)
        s.event("bump",POST,st.puller)

static func move(s,commands):
    var o=s.items.loot
    if o.owner!=-1:return
    var st=s.show
    if not unhitched(s):
        pull(s)
        return
    var c=s.items.cart
    if st.carted and not c.hidden:
        o.p=c.p
        o.height=.49
        o.vel=c.vel
    elif o.vel.length_squared()>.001:
        var next=o.p+o.vel*GRAVITY
        if not c.hidden and o.p.distance_to(c.p)<1.04:
            st.carted=true
            st.carted_tick=s.tick
            st.snag=c.src
            s.assist=c.src>=0 and c.src!=st.puller
            c.vel=Vector2.LEFT*clampf(absf(c.vel.x)+3.6,4.1,5.3)
            c.hit=[]
            o.vel=c.vel
            o.p=c.p
            o.height=.5
            s.event("pass",c.p,c.src,"上车")
            s.event("squash",c.p,c.src)
            return
        if next.y>=LIMIT:
            next.y=LIMIT
            var impact=o.vel.y
            o.vel.y*=-.28
            if impact>4.2 and not st.chipped:
                buckle(s,next)
            else:s.event("bump",next,st.puller)
        o.p=next
        o.vel=o.vel.move_toward(Vector2.ZERO,1.12*GRAVITY)
    for a in s.actors:
        if a.fallen>0 or a.caught or a.ride or a.escaped or a.hand!="":continue
        var distance=a.p.distance_to(o.p)
        if distance<1.39 and (commands[a.id].hold or a.ready>0):
            s._take(a,"loot")
            return
        if not st.carted and distance<.86 and o.vel.y>4.85:
            s._fall(a,st.puller,Vector2.DOWN)
            o.vel*=.82

static func steer(s,a,prev):
    var push=a.p-prev
    if push.length_squared()>.000001:
        var o=s.items.loot
        var heading=atan2(push.x,push.y)
        o.yaw=lerp_angle(o.yaw,heading,.25)
        o.vel=push*60.
    else:s.items.loot.vel*=.75
