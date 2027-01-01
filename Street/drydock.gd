extends "res://tanks.gd"
## The cable can go slack. The safe displaces water in the left well,
## the forks displace a wet hull only when it settles on both tines.
const Hall=preload("res://atlas_reprise.gd")
const REEF=Hall.REEF_X
const RAIL=Hall.HAUL_Z
const HOOK=Vector2(-5.476,-.52)
const START=Vector2(7.681,RAIL)
const FORK=Vector2(2.243,3.992)
const TILLER=Vector2(-1.884,3.992)
const H=-.603
const HINGE=2.644
const DRAFT=.132
const OUTSIDE=4.115
const STEP=.074
const LIMIT=Vector2(-4.238,7.816)

func begin(s):
    super.begin(s)
    for k in ["cart","port","starboard"]:
        s.items[k].hidden=true
        s.items[k].fixed=true
    var o=s.items.loot
    o.p=Vector2(6.814,-.541)
    o.height=BASE-.097
    s.truck=true
    s.car.p=START
    s.car.dir=Vector2.LEFT
    s._item("box","gold",HOOK)
    s.items.box.fixed=true
    s.items.box.height=1.667
    var st=s.show
    st.merge({"bottom":1.667,"fall":0.,"slack":.0,"slump":0.,"meal":0.,"hooked":-1,"driver":-1,"low":1.667,
        "dipped":-1,"lifted":-1,"west_load":0.,"raising":false,"shake":.0,"seat_y":3.992,
        "grip_id":-1,"coast":-1,"carried":0.,"unloaded":false,"arm":-1,"ferry":-1,"tow":.0,"turret":0.,"drag":0.,
        "slip":-1,"snap":-1,"nosed":-1,"saddle":false,"slot":Vector2.ZERO,"rake":0.,
        "fork":FORK,"grabber":-1,"touch":-1,"rumble":-54,"land":-1,"tread":.0,"pull":.0,"last_brake":-34,
        "bumped":0,"last_bump":-103,"roller":.0,"therm":0.,"previous":BASE,"crest":BASE,"rides":[],"swellers":[],
        "boom":-1,"banks":0,"started":-1,"crossed":-1,"backwash":-1,"brake":-1,"crew":[],"pressed":0,
        "shipper":-1,"last":-1,"ebb":false,"force":Vector2.ZERO,"joint":0.,"tiller":TILLER,"seated":false,
        "lean":Vector2.ZERO,"impact_p":Vector2.ZERO,"hull_h":BASE,"surged":-1,"spillway":Vector2.ZERO,"flip":-160,"overhang":false,"slot_y":.0,"lost":false})
    for a in s.actors:
        a.fork=false
        a.effort=.0
        a.wind=Vector2.ZERO
static func tine(y):
    return H+.916*smoothstep(HINGE,OUTSIDE,y)
static func handle_at(y):
    return Vector2(TILLER.x,y)
func handle(s,a):
    var st=s.show
    if a.fork:return "grip"
    if a.hand!="" or a.ride:return ""
    var o=s.items.loot
    if ready(s) and o.owner==-1 and s.within(a.p,o.p,1.508) and a.swim<0:return "loot"
    if st.grip_id<0 and a.swim<0 and (a.p.distance_to(st.tiller)<1.318 or a.p.distance_to(st.tiller+Vector2(.615,.0))<1.376):return "grip"
    return ""
func use(s,a,c):
    if not c.use:return false
    if c.target=="ride" and a.hand!="":return true
    if c.target!="grip":return false
    if a.fork:return true
    if handle(s,a)=="grip":
        s.show.grip_id=a.id
        s.show.coast=-1
        a.fork=true
        a.p=s.show.tiller
        a.dir=Vector2.RIGHT
        s.event("spool",a.p,a.id)
    return true

func before(s,a,c):
    if not a.fork:return false
    var st=s.show
    if not c.hold or a.escaped or a.fallen or a.ride:
        # The rollers tip down past the dock lip. Letting go this late
        # still seats the trolley against the spring at the end of its rail.
        if st.saddle and st.seat_y>=3.41 and st.drag>.047:st.coast=a.id
        a.fork=false
        st.grip_id=-1
        s.event("ratchet",a.p,a.id)
        return false
    var speed=3.773 if st.saddle else 5.39
    var d=c.d.y*speed*(1. if c.run else .653)*s.DT
    st.seat_y=clampf(st.seat_y+d,-4.129,OUTSIDE)
    st.tiller=handle_at(st.seat_y)
    st.fork=Vector2(FORK.x,st.seat_y)
    var diff=st.seat_y-a.p.y
    if absf(diff)>.002:
        st.arm=a.id
        st.tread+=absf(diff)
        if st.saddle:
            st.ferry=a.id
            st.tow+=diff
    st.drag=lerpf(st.drag,diff*11.,.379)
    a.p=st.tiller
    a.motion=Vector2.DOWN*diff*60.
    a.dir=Vector2.RIGHT
    a.pace=absf(diff)*13.
    a.step+=absf(diff)
    return true

func vehicle(s,orders):
    var st=s.show
    var car=s.car
    var power=0.
    var id=car.driver
    if id>=0:
        var c=orders[id]
        power=c.d.x*(8.121 if c.run else 5.744)
        if absf(power)>1.:
            car.dir=Vector2.LEFT if power<0. else Vector2.RIGHT
            st.driver=id
    car.vel.x=move_toward(car.vel.x,power,(15.794 if id>=0 else 22.61)*s.DT)
    var dx=car.vel.x*s.DT
    var p=car.p.x+dx
    if p<LIMIT.x or p>LIMIT.y:
        if absf(car.vel.x)>4.2:
            st.shake=1.
            s.event("squash",car.p,id)
        car.vel.x=.0
    var prev=car.p.x
    car.p.x=clampf(p,LIMIT.x,LIMIT.y)
    car.dist+=absf(car.p.x-prev)
    st.roller+=(car.p.x-prev)*1.63
    for a in s.actors:
        if a.ride:
            a.p=car.p
            a.dir=car.dir
    return true

func _winch(s):
    var st=s.show
    var paid=(START.x-s.car.p.x)*.354
    var limit=1.667-paid
    var prev=st.bottom
    st.fall-=19.127*s.DT
    var y=st.bottom+st.fall*s.DT
    var bed=-1.347
    if y<bed or y<limit:
        y=maxf(limit,bed)
        st.fall=maxf(.0,(y-prev)*60.)
        if prev>bed+.006 and y<=bed+.006:
            st.shake=1.
            st.dipped=s.tick
            s.event("crashbox",HOOK,st.driver)
            _wave(s,0,HOOK,st.driver,.281)
    st.bottom=y
    st.slack=maxf(0.,y-limit)
    st.slump=maxf(st.slump,st.slack)
    var wet=smoothstep(-.243,-1.264,y)
    if st.low>-.786 and y<=-.786:
        st.hooked=st.driver
        _wave(s,0,HOOK,st.driver,.213)
    st.low=minf(st.low,y)
    if y>-.621 and prev<=-.621:
        st.lifted=s.tick
        st.raising=true
        _wave(s,0,HOOK,st.driver,.132)
    st.shake*=.934
    s.items.box.height=y
    st.volume[0]=.64*wet
func can_shove(s,a):return a.swim>=0 and a.hand=="" and not a.fork
func shove(s,a):
    if not can_shove(s,a):return false
    a.stroke=s.tick
    a.wind=a.dir
    _wave(s,a.swim,a.p+a.dir*.387,a.id,.182,a.dir)
    return true

func _cast(s):
    var st=s.show
    var o=s.items.loot
    if st.coast>=0 and st.saddle:
        var length=minf(OUTSIDE-st.seat_y,.069)
        st.seat_y+=length
        st.tiller=handle_at(st.seat_y)
        st.fork=Vector2(FORK.x,st.seat_y)
        st.tow+=length
    var top=tine(st.seat_y)
    if st.saddle:
        if st.levels[1]-.12>top+.121 and st.seat_y<2.769:
            st.saddle=false
            st.current=Vector2(.231,-.272)
            st.slip=s.tick
            s.event("ratchet",o.p)
        else:
            var center=st.fork+st.slot
            o.p=o.p.lerp(center,.266)
            o.height=top+.063
            st.current=Vector2.ZERO
            st.hull_h=o.height
            if st.seat_y>3.866:
                st.saddle=false
                o.fixed=false
                st.ship=-1
                o.height=.319
                st.unloaded=true
                st.land=s.tick
                st.shipper=st.grip_id if st.grip_id>=0 else st.coast
                st.coast=-1
                s.event("bell",o.p,st.shipper)
            return
    var old=st.current
    var h=_crest(s,o,1)-DRAFT
    st.crest=maxf(st.crest,h)
    var diff=st.current-old
    # An oncoming wave loses energy breaking against the bow.
    var opposing=diff.dot(old)<-.21
    var dv=diff*(.413 if opposing else .559)
    st.current=old+dv
    if dv.length()>.539:
        if st.pilot>=0 and not st.crew.has(st.pilot):st.crew.append(st.pilot)
        if dv.x<-.79 and st.started<0:st.started=st.pilot
        if old.x<-.631 and dv.x>.61 and st.crossed>=0:
            st.brake=st.pilot
            st.last_brake=s.tick
            st.force=dv
            st.impact_p=o.p
    var v=st.current.limit_length(7.63)
    var p=o.p+v*s.DT
    # The two tines interrupt the low corner of the south lip. A second
    # crest, square on from the north, can pitch a boat over the trough.
    st.overhang=p.x>.08 and p.x<REEF-.495 and p.y>2.12
    if st.overhang and p.y>=2.933 and v.y>1.774 and h>-.083 and st.crossed>=0:
        if _overflow(s,o,1,Vector2.DOWN,1,h):
            st.surged=s.tick
            st.spillway=p
            return
    for j in 2:
        var min_x=BASINS[1].position[j]+.474
        var max_x=BASINS[1].end[j]-.477
        if p[j]<min_x or p[j]>max_x:
            if absf(v[j])>1.431:
                st.banks+=1
                s.event("squash",p)
            p[j]=clampf(p[j],min_x,max_x)
            v[j]*=-.67
    # Both sides of the sill are solid at low tide. Ride over the
    # shallow brass ridge or catch its leading edge with a wave.
    var sign_before=signf(o.p.x-REEF)
    var near=REEF+sign_before*.491
    if (p.x-near)*sign_before<.0 and (o.p.x-near)*sign_before>=-.06 and h<Hall.FORK_LINE:
        p.x=near
        if absf(v.x)>.65:
            st.rumble=s.tick
            st.sill_hit=p
            s.event("knock",p)
            st.bumped+=1
        v.x*=-.394
    if o.p.x>REEF and p.x<=REEF:
        st.crossed=s.tick
        st.backwash=st.levels[1]
        s.event("power",p,st.pilot)
    # Two floating cork cheeks protect the glass. A moving cheek can
    # shepherd a drifter a short distance while the tide is going out.
    # A fast (> 1.96 m/s) or airborne bottle clears them completely.
    if st.crossed>=0 and st.grip_id>=0 and st.seat_y<2.66 and absf(st.drag)>.13 and v.length()<1.96 and h>top+.063 and h<top+.347:
        var gap=p-st.fork
        if absf(gap.x)<.936 and gap.y*st.drag<0. and absf(gap.y)>.326 and absf(gap.y)<.9:
            var nudge=signf(st.drag)*minf(absf(st.drag)*.076,absf(gap.y)-.326)
            p.y=clampf(p.y+nudge,BASINS[1].position.y+.474,BASINS[1].end.y-.477)
            st.carried+=absf(nudge)
            v.y=lerpf(v.y,.15*signf(st.drag),.33)
    st.current=v*.9906
    st.hull_h=h
    o.height=h+.027*sin(s.tick*.128)
    o.p=p
    var offset=p-st.fork
    if absf(offset.x)<1.052 and absf(offset.y)<.927 and absf(v.length())<4.1 and h<=top+.063 and st.previous>top-.184 and st.seat_y<2.694:
        st.saddle=true
        st.seated=true
        st.touch=s.tick
        st.grabber=st.grip_id
        st.slot=offset*Vector2(.609,.273)
        st.ebb=st.velocities[1]<0.
        st.current=Vector2.ZERO
        s.event("squash",p)
        s.event("ratchet",p,st.arm)
    elif absf(offset.x)<1.066 and absf(offset.y)<.947 and st.seat_y<2.694:
        if s.tick-st.flip>38 and st.arm>=0:
            st.flip=s.tick
            s.event("knock",o.p,st.arm)
    st.previous=h
func move(s,_orders):
    _winch(s)
    _crew(s)
    if s.items.loot.fixed:
        if s.show.ship==0:_ship(s)
        else:_cast(s)
    if not s.show.saddle:s.show.drag*=.963
    if s.items.loot.owner>=0:s.show.last=s.items.loot.owner
func badge(s):
    var st=s.show
    return st.shipper>=0 and st.started>=0 and st.brake==st.started and st.driver>=0 and st.shipper not in [st.driver,st.brake] and st.driver!=st.started and st.slump>.16 and st.ebb and st.banks==0
func note(s):
    if s.show.surged>=0:return "打捞队还在等退潮。海关说，船已经飞过了码头。"
    if s.show.ebb:return "金库把多出来的水收走了，玻璃船留在两柄木叉上。"
    if s.show.banks:return "验船师在瓶子外边发现了几道浪花。"
    return "保管员说两座池子相通。没人告诉他另一端拴着一辆车。"
