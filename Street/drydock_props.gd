extends "res://tank_props.gd"
## Brass travel lift, open timber cradle and a slack haul rope.
const Rig=preload("res://drydock.gd")
const TWINE=Color("eec683")
const WOOD=Color("d3813f")
const LEAD=Color("224359")
const RED=Color("f34531")
const TOP=Vector3(-5.476,4.256,-.52)
const MAST=Vector3(-8.326,4.256,-.52)
const POST=Vector3(-8.326,.329,5.66)
var sheaves=[]
var parts=[]
var lift
var chain=[]
var fork
var cross
var grip
var anchor
var brass=[]
var blades=[]
var bolts=[]
var latch=[]
var trim=[]
var vane
var apron
var rises=[]
var floats=[]
var forks=[]
var weights=[]
var foredeck
var curtain
var pin_roll=[]
var cheeks=[]
var posts=[]
var berth=[]
var clasp
var tongue
var hooks=[]
var eyes=[]
var ratchet_lamp
var link_lamps=[]

func _sheave(k,p):
    var m=Clay.new()
    m.rod(Vector3(0,0,-.101),Vector3(0,0,.092),.265,BLACK,.265,16)
    m.loop(Vector3(0,0,.109),.234,.059,GOLD,Vector3(PI*.5,0.,0.))
    m.loop(Vector3(0,0,-.112),.234,.046,BRASS,Vector3(PI*.5,0.,0.))
    m.rod(Vector3(0,0,-.173),Vector3(0,0,.176),.084,STRIPE)
    for a in 6:
        var ang=TAU*a/6.
        var t=Vector3(0,0,.113)
        m.rod(t,t+Vector3(sin(ang),cos(ang),0.)*.215,.033,IVORY)
    var wheel=k._batch(k,m)
    wheel.position=p
    sheaves.append(wheel)
func build(k,s):
    super.build(k,s)
    var m=Clay.new()
    var foot=MAST*Vector3(1,0,1)
    for i in 3:
        m.box(foot+Vector3.UP*(.127+i*.154),Vector3(.877-i*.169,.192,.85-i*.121),BLACK if i!=1 else GOLD,.047)
    m.box(foot+Vector3.UP*2.18,Vector3(.34,4.15,.321),LEAD,.04)
    m.rod(foot+Vector3.UP*2.92,TOP+Vector3(-.384,-.047,-.169),.126,BRASS)
    m.box(MAST.lerp(TOP,.5)+Vector3(0,-.104,-.193),Vector3(3.53,.344,.267),GOLD,.071)
    for i in 10:
        m.box(MAST+Vector3(.28*i+.105,-.086,-.043),Vector3(.084,.279,.038),RUST,.016,Vector3(0,0,-.312))
    for j in 7:
        m.box(foot+Vector3(.019,.71+j*.476,0),Vector3(.43,.177,.381),BRASS,.033)
    m.rod(MAST+Vector3.UP*.243,TOP+Vector3.UP*.243,.044,TWINE)
    m.rod(MAST+Vector3.LEFT*.227,POST+Vector3.LEFT*.227,.048,TWINE)
    m.rod(POST-Vector3.UP*.294,POST+Vector3.UP*.319,.145,LEAD)
    m.loop(POST-Vector3.UP*.223,.29,.076,BRASS)
    _sheave(k,TOP)
    _sheave(k,MAST)
    _sheave(k,POST)
    sheaves[2].rotation.x=-PI*.5
    for sign in [-1.,1.]:
        var end=Vector3(-4.32 if sign<0. else 7.95,.036,Rig.RAIL)
        m.box(end,Vector3(.085,.225,1.741),LEAD,.024)
        for j in 5:
            m.box(end+Vector3(0.,.14,.34*(j-2)),Vector3(.12,.066,.26),STRIPE if j%2==0 else TWINE)
        m.box(Vector3(1.815,.029,Rig.RAIL+sign*.677),Vector3(12.24,.057,.119),RUST,.023)
        m.box(Vector3(1.815,.06,Rig.RAIL+sign*.677),Vector3(12.24,.018,.054),GOLD)
    for j in 19:
        m.box(Vector3(-4.223+j*.674,.037,Rig.RAIL),Vector3(.179,.046,1.504),LEAD,.02)
    _sill(k,m)
    k._batch(k,m)
    for i in 11:
        chain.append(k._box(k,Vector3.ZERO,Vector3.ONE,TWINE))
    lift=k._box(k,Vector3.ZERO,Vector3.ONE,GOLD)
    var cap=Clay.new()
    for sign in [-1.,1.]:
        cap.rod(Vector3(.733*sign,-.31,-.09),Vector3.ZERO,.053,GOLD)
        cap.box(Vector3(.733*sign,-.362,-.09),Vector3(.087,.081,1.636),GOLD,.011)
    cap.loop(Vector3.ZERO,.116,.058,RED,Vector3(PI*.5,0,0))
    anchor=k._batch(k,cap)
    _cradle(k)
    _rigging(k)

func _rigging(k):
    # A pilot pennant lashed to the stopper remains above the front lip.
    var m=Clay.new()
    m.loop(Vector3.ZERO,.194,.028,GOLD,Vector3(0.,.0,PI*.5))
    m.rod(Vector3.ZERO,Vector3.UP*.916,.031,IVORY)
    m.rod(Vector3.UP*.864,Vector3.UP*.961,.049,BRASS)
    vane=k._batch(k,m)
    var flap=Clay.new()
    for j in 3:
        var height=.131-.032*j
        var p=Vector3(-.073-.132*j,-.103,.0)
        flap.box(p,Vector3(.134,height*2.,.037),RED if j!=1 else IVORY,.016)
    curtain=k._batch(vane,flap)
    curtain.position=Vector3(0,.857,0)
    # A yellow and black crank and two live ropes join the operator to
    # both prongs. Brass floats track the difference in elevation.
    for side in [-1.,1.]:
        var peg=Clay.new()
        peg.rod(Vector3.ZERO,Vector3.UP*.87,.043,BLACK)
        for j in 5:
            peg.rod(Vector3.UP*(.076+.155*j),Vector3.UP*(.159+.155*j),.059,RED if j%2==0 else IVORY)
        peg.rod(Vector3.UP*.833,Vector3.UP*.917,.086,GOLD)
        rises.append(k._batch(k,peg))
        var fl=Clay.new()
        fl.loop(Vector3.ZERO,.113,.063,STRIPE)
        fl.loop(Vector3.UP*.076,.113,.038,IVORY)
        floats.append(k._batch(k,fl))
        var tooth=Clay.new()
        tooth.rod(Vector3.ZERO,Vector3.UP*.38,.061,BRASS)
        tooth.box(Vector3(.0,.403,0.),Vector3(.223,.128,.159),RED,.039)
        tooth.box(Vector3(.0,.403,-.067),Vector3(.175,.112,.074),IVORY,.031)
        forks.append(k._batch(k,tooth))
        var axle=Clay.new()
        axle.rod(Vector3.FORWARD*.063,Vector3.BACK*.063,.347,BLACK)
        axle.rod(Vector3.FORWARD*.093,Vector3.BACK*.093,.289,BRASS)
        for j in 6:
            var r=Vector3(cos(j*PI/3.),sin(j*PI/3.),.0)
            axle.rod(Vector3.ZERO,r*.265,.037,IVORY)
        axle.rod(Vector3.FORWARD*.108,Vector3.BACK*.108,.102,RED)
        pin_roll.append(k._batch(k,axle))
    for j in 18:weights.append(k._box(k,Vector3.ZERO,Vector3.ONE,IVORY if j%2==0 else SURF,true))
    var handle=Clay.new()
    for side in [-1.,1.]:
        var start=Vector3(.508,.798,side*.458)
        var stop=Vector3(-.032,1.092,side*.508)
        handle.rod(start,stop,.092,LEAD)
        handle.rod(start.lerp(stop,.433),start.lerp(stop,.591),.075,IVORY)
    handle.rod(Vector3(-.032,1.092,-.562),Vector3(-.032,1.092,.562),.079,BLACK)
    handle.rod(Vector3(-.032,1.092,-.474),Vector3(-.032,1.092,.474),.143,Color("ff4859"))
    for side in [-1.,1.]:
        var p=Vector3(-.032,1.092,side*.527)
        handle.rod(p,p+Vector3(0,0,.115*side),.171,BLACK)
        handle.rod(p,p+Vector3(0,0,.133*side),.109,SURF)
        for j in 3:
            var stop=Vector3(-.032,1.092,side*(.194+.092*j))
            handle.rod(stop,stop+Vector3(0.,0.,.039*side),.143,LEAD)
    apron=k._batch(k,handle)
    var leather=k._cyl(apron,Vector3(-.032,1.092,0),.146,.302,IVORY,true)
    leather.rotation.x=PI*.5
    foredeck=view._light(k,Vector3.ZERO,Color("ffd66c"),1.01,1.773)

func _sill(k,m):
    var center=Vector3(Rig.REEF,-.911,-.75)
    m.box(center,Vector3(.496,1.433,8.51),LEAD,.043)
    for d in [-1.,1.]:
        m.box(center+Vector3(.208*d,.739,0),Vector3(.053,.076,8.42),GOLD,.023)
    for j in 21:
        var q=Vector3(Rig.REEF,-.178,-4.754+.401*j)
        m.box(q,Vector3(.393,.081,.376),TWINE if j%3==1 else WOOD,.021)
        m.rod(q,q+Vector3.UP*.064,.064,LEAD)
        if j%3==1:
            brass.append(k._box(k,q+Vector3.UP*.058,Vector3(.386,.028,.182),SURF,true))
            # Seven striped feelers. Their weighted tips are set to the
            # same draft as the glass, not just the top of the sill.
            var fin=Clay.new()
            fin.box(Vector3(0,.036,0),Vector3(.437,.114,.724),LEAD,.016)
            for i in 3:fin.box(Vector3(.0,.103,(i-1)*.213),Vector3(.371,.039,.117),GOLD,.012,Vector3(0.,.23,0.))
            fin.rod(Vector3(-.207,.077,0),Vector3(-.207,.077,.279),.031,RED)
            fin.rod(Vector3(.207,.077,0),Vector3(.207,.077,.279),.031,RED)
            blades.append(k._batch(k,fin))

func _cradle(k):
    var m=Clay.new()
    for d in [-1.,1.]:
        var q=Vector3(0,-.032,.492*d)
        m.box(q,Vector3(2.008,.186,.267),RUST,.042)
        m.box(q+Vector3.UP*.084,Vector3(1.964,.112,.241),WOOD,.038)
        for j in 4:
            var p=q+Vector3(-.805+.543*j,.073,0.)
            m.box(p,Vector3(.103,.15,.269),GOLD,.023)
        m.box(q+Vector3(.886,.181,0.),Vector3(.163,.283,.26),RED,.061)
    for i in 2:
        var x=-.409 if i==0 else .409
        m.box(Vector3(x,-.135,0.),Vector3(.145,.122,1.489),WOOD,.028)
    m.box(Vector3(-1.062,-.045,0.),Vector3(.202,.287,1.68),LEAD,.031)
    for d in [-1.,1.]:
        m.rod(Vector3(-1.057,.069,.68*d),Vector3(-1.032,.45,.68*d),.072,RED)
        m.oval(Vector3(-1.032,.45,.68*d),Vector3.ONE*.089,IVORY)
    fork=k._batch(k,m)
    for j in 2:
        parts.append(k._box(k,Vector3.ZERO,Vector3.ONE,LEAD))
        trim.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD))
    var h=Clay.new()
    var pivot=Vector3(.711,.321,0.)
    h.box(pivot,Vector3(.324,.523,1.213),LEAD,.069)
    h.box(pivot+Vector3.UP*.192,Vector3(.359,.192,1.191),GOLD,.044)
    for sign in [-1.,1.]:
        var p=pivot+Vector3(-.207,.477,.423*sign)
        h.rod(pivot+Vector3(0,.012,.427*sign),p,.079,BRASS)
        h.rod(p,p+Vector3(0,0,.207*sign),.092,STRIPE)
        h.rod(p,p-Vector3(0,0,.475*sign),.088,BLACK)
        h.rod(pivot+Vector3(.034,-.186,.489*sign),pivot+Vector3(-.216,-.186,.489*sign),.173,BLACK)
    grip=k._batch(k,h)
    ratchet_lamp=k._box(grip,Vector3(.72,.67,0.),Vector3(.208,.082,.774),GOLD,true)
    for j in 6:
        link_lamps.append(k._box(k,Vector3.ZERO,Vector3(.176,.058,.138),SURF,true))
    # Two red-tipped brass hooks roll upright and close over the fore
    # and aft rails. Their raised ends remain visible above the waves.
    for side in [-1.,1.]:
        var hook=Clay.new()
        hook.rod(Vector3.ZERO,Vector3.UP*.507,.073,LEAD,-1.,12)
        hook.rod(Vector3.UP*.247,Vector3.UP*.534,.094,GOLD,-1.,12)
        hook.rod(Vector3(0,.517,.046*side),Vector3(0,.517,-.247*side),.084,BRASS,-1.,10)
        hook.oval(Vector3(.0,.531,.0),Vector3.ONE*.115,RED)
        var clamp_arm=k._batch(k,hook)
        hooks.append(clamp_arm)
        eyes.append(k._box(clamp_arm,Vector3(.0,.613,-.228*side),Vector3(.233,.078,.167),SURF,true))
    # A sliding grip on a notched rail, with an over-centre pawl at the
    # landing. The floating cheeks belong to the fork and move with it.
    var rail=Clay.new()
    rail.box(Vector3(-1.30,.051,-.02),Vector3(.21,.116,9.11),BLACK,.032)
    rail.box(Vector3(-1.30,.109,-.02),Vector3(.124,.047,9.05),BRASS,.015)
    for j in 23:
        rail.box(Vector3(-1.301,.142,-4.37+j*.394),Vector3(.155,.031,.116),GOLD,.009)
    for j in [-1.,1.]:
        var end=Vector3(-1.296,.127,j*4.61)
        rail.box(end,Vector3(.533,.284,.286),LEAD,.062)
        rail.box(end+Vector3.UP*.135,Vector3(.437,.102,.193),RED,.027)
        var landing=Vector3(Rig.FORK.x+j*.853,.079,4.556)
        rail.box(landing,Vector3(.298,.161,.424),RUST,.036)
        rail.box(landing+Vector3.UP*.082,Vector3(.272,.112,.295),LEAD,.031)
        berth.append(k._box(k,landing+Vector3.UP*.173,Vector3(.232,.052,.244),GOLD,true))
        var boom=Clay.new()
        boom.rod(Vector3.LEFT*.865,Vector3.RIGHT*.884,.094,BLACK)
        for i in 5:
            var from=Vector3.LEFT*(.841-i*.343)
            boom.rod(from,from+Vector3.RIGHT*.317,.115,RED if i%2==0 else IVORY)
        cheeks.append(k._batch(k,boom))
        var bolt=Clay.new()
        bolt.rod(Vector3.ZERO,Vector3.UP*.465,.093,LEAD)
        bolt.box(Vector3(.031,.416,0),Vector3(.32,.172,.284),GOLD,.036)
        var snap=k._batch(k,bolt)
        bolts.append(snap)
        latch.append(k._box(snap,Vector3(.046,.517,0),Vector3(.193,.055,.232),SURF,true))
        posts.append(k._box(k,Vector3.ZERO,Vector3.ONE,BRASS))
    k._batch(k,rail)
    var shoe=Clay.new()
    shoe.box(Vector3(.0,-.025,0.),Vector3(.314,.211,.446),BLACK,.062)
    shoe.box(Vector3(.0,.076,0.),Vector3(.292,.096,.393),BRASS,.025)
    tongue=k._batch(k,shoe)
    clasp=k._box(k,Vector3.ZERO,Vector3(.201,.104,.248),RED,true)

func refresh(f,t):
    super.refresh(f,t)
    view.tide_life.carry(f,view.burglars,view.props)
    var st=f.show
    var safe=view.props.box
    safe.scale=Vector3.ONE*1.807
    safe.rotation.z=st.shake*sin(t*32.7)*.041
    safe.rotation.y=-.068
    view.cast.shadow(safe,false)
    var hook=safe.position+Vector3(0.,2.19,0.)
    anchor.position=hook
    view._line(lift,TOP,hook,.066)
    var end=view.pos(f.car.p,.436)+Vector3.LEFT*.796
    var last=POST
    for j in chain.size():
        var u=float(j+1)/chain.size()
        var p=POST.lerp(end,u)
        p.z+=sin(PI*u)*st.slack*.947
        p.y-=.274*sin(u*PI)*minf(st.slack,1.)
        view._line(chain[j],last,p,.103)
        last=p
    for j in 3:sheaves[j].rotation.z=st.roller*(1. if j<2 else -1.)
    for i in brass.size():
        var marker=brass[i]
        var p=Vector2(Rig.REEF,marker.position.z)
        var water=st.levels[1]
        for wave in st.waves:
            if wave.i!=1:continue
            var dist=wave.p.distance_to(p)
            var diff=absf((f.tick-wave.when)*Tank.WAVE/60.-dist)
            if diff<1.31:water+=wave.force*maxf(.16,1.+wave.dir.dot(wave.p.direction_to(p))*.916)*(1.-smoothstep(0.,1.31,diff))/(1.+dist*.053)
        var here=f.items.loot.p
        if f.items.loot.fixed and not st.saddle and absf(here.y-p.y)<.632 and absf(here.x-p.x)<1.039:
            water=st.hull_h+Rig.DRAFT
        var passable=water-Rig.DRAFT>=Rig.Hall.FORK_LINE
        var wet=water>Rig.Hall.FORK_LINE-.026
        var jolt=(1.-smoothstep(0.,20.,f.tick-st.rumble))*(1.-smoothstep(.385,1.933,absf(st.get("sill_hit",here).y-p.y)))
        marker.visible=wet or jolt>0.
        marker.position.y=maxf(-.111,water+.042)+.146*jolt
        marker.scale=Vector3(1. if passable else 1.22,1.,.573 if passable else 2.137)
        var blade=blades[i]
        blade.visible=not passable or jolt>.05
        blade.position=view.pos(p,maxf(-.149,water+.018)+.113*jolt)
        blade.rotation.z=.36*jolt*sin((f.tick-st.rumble)*1.147)
        set._tint(marker,IVORY if jolt>.01 else (SURF if passable else RED))
    var q=view.pos(st.fork,Rig.tine(st.seat_y))
    fork.position=q
    grip.position=view.pos(st.tiller)
    for j in 2:
        var d=.39 if j==1 else -.39
        var from=grip.position+Vector3(.706,.367,d)
        var to=q+Vector3(-1.09,-.036,d)
        view._line(parts[j],from,to,.126)
        view._line(trim[j],from+Vector3.UP*.081,to+Vector3.UP*.081,.054)
    var ship=f.items.loot
    var cargo=view.props.loot
    var aboard=ship.owner<0 and (ship.fixed or ship.air>0)
    if ship.fixed:
        cargo.scale=Vector3.ONE*1.216
        cargo.position.y=maxf(cargo.position.y,st.levels[1]-.112 if not st.saddle else q.y+.041)
    vane.visible=aboard
    if aboard:
        vane.position=cargo.to_global(Vector3(.553,.421,.0))
        vane.rotation=cargo.rotation
        curtain.rotation.y=.127*sin(8.73*t)-.161*st.current.y
        curtain.rotation.z=.117*sin(13.98*t)-.024*st.current.x
    var is_heavy=st.saddle or (st.unloaded and ship.owner<0 and ship.p.distance_to(st.fork)<1.4)
    foredeck.visible=is_heavy
    foredeck.position=q+Vector3.UP*.736
    var flex=sin((f.tick-st.flip)*.548)*exp(-.129*(f.tick-st.flip))
    var touching=st.saddle and f.tick-st.touch<15
    var pressed=sin(clampf((f.tick-st.touch)/15.,.0,1.)*PI) if touching else .0
    var seated=st.unloaded and st.seat_y>=3.852
    var gripping=st.grip_id>=0
    var close=smoothstep(0.,10.,f.tick-st.touch) if st.saddle else .0
    var echo=f.tick-st.touch
    set._tint(ratchet_lamp,SURF if st.saddle else (GOLD if gripping else STRIPE),gripping or st.saddle)
    for i in 6:
        var u=(i+.193)/5.566
        var pin=link_lamps[i]
        var from=grip.position+Vector3(.733,.47,.0)
        pin.position=from.lerp(q+Vector3(-1.09,.03,.0),u)
        pin.visible=st.saddle and echo>=10-i*2
        pin.scale=Vector3.ONE*(1.+.718*(1.-smoothstep(.0,10.,echo-10+i*2)))
    var angle=(f.tick-st.land)*.272
    var locked=sin(minf(PI,angle)) if seated else 0.
    tongue.position=Vector3(-1.296,.277+locked*.213,4.592-locked*.173)
    clasp.position=tongue.position+Vector3.UP*.155
    set._tint(clasp,SURF if seated else RED,gripping or seated)
    for j in 2:
        var d=1. if j else -1.
        var bank=berth[j]
        set._tint(bank,SURF if seated else GOLD,seated or (st.saddle and st.seat_y>2.708))
        bank.position.y=.248+locked*.177
        var floating=st.seat_y<3.13
        var cheek=q+Vector3(0.,.184,d*.674)
        if floating:cheek.y=maxf(cheek.y,minf(q.y+.673,st.levels[1]+.074+.029*sin(t*6.7+j)))
        if is_heavy:
            cheek.y+=.136*pressed
            cheek.z-=d*.118
        if seated:cheek.z+=d*(.158+.123*locked)
        cheeks[j].position=cheek
        cheeks[j].rotation.x=-.174*st.drag
        var clamp_phase=smoothstep(0.,8.,f.tick-st.touch) if st.saddle else .0
        hooks[j].position=cheek+Vector3(.213,.0,.056*d)
        hooks[j].rotation.x=d*lerpf(1.691,-.188-.227*pressed,close)
        eyes[j].scale=Vector3.ONE*(1.+.582*pressed)
        set._tint(eyes[j],SURF if st.saddle else RED,st.saddle)
        bolts[j].position=cheek+Vector3(-.879,.046,.03*d)
        bolts[j].rotation.z=1.375*(1.-clamp_phase)-.492*clamp_phase-.361*pressed
        set._tint(latch[j],SURF if st.saddle else RED,st.saddle or gripping)
        pin_roll[j].scale=Vector3.ONE*(1.+.43*pressed)
        view._line(posts[j],q+Vector3(.734,.054,d*.497),cheek+Vector3.RIGHT*.734,.049)
        var base=q+Vector3(.916,.121,.541*d)
        rises[j].position=base
        var gap=st.levels[1]-base.y
        floats[j].position=base+Vector3.UP*clampf(gap+.052,.052,.772)
        forks[j].position=q+Vector3(-.522,.0,d*.681)
        forks[j].rotation.x=(-.861+1.267*float(is_heavy)+flex*.419+.308*pressed)*d
        pin_roll[j].position=grip.position+Vector3(.612,.291,d*.61)
        pin_roll[j].rotation.z=-st.seat_y*2.881
    apron.position=grip.position
    apron.rotation.z=.146*st.drag-.182*pressed
    if st.grip_id>=0:
        apron.position.x+=.297
        apron.position.z+=.193*st.drag
    else:
        apron.rotation.y=.021*sin(4.1*t)
        var release=1.-smoothstep(0.,34.,f.tick-st.get("coast",-100)) if st.coast>=0 else .0
        apron.rotation.x=.053*sin(3.4*t)+release*.169*sin(17.*t)
    grip.position.y=-.129*pressed
    var spray=maxi(st.rumble,maxi(st.surged,maxi(st.touch,st.slip)))
    if spray<0:spray=-188
    var center=st.get("sill_hit",st.fork) if st.rumble==spray else (st.spillway if st.surged==spray else st.fork)
    for j in weights.size():
        var u=(f.tick-spray-j%4)/22.
        var ray=weights[j]
        ray.visible=u>=0. and u<1.
        if not ray.visible:continue
        var d=Vector2.from_angle(j*2.466)
        var p=view.pos(center+d*(.317+.879*u),.157+sin(PI*u)*(.685+.278*sin(j*.589)))
        var coast=st.rumble==spray
        var hooked=spray==st.touch and st.saddle
        set._tint(ray,IVORY if coast or j%2==0 else (GOLD if hooked else SURF))
        view._line(ray,p,p+Vector3.UP*(.212 if coast else .096)+view.pos(d)*.156,(.114 if coast or hooked else .068)*(1.-u))
    if st.grip_id>=0:
        var doll=view.burglars[st.grip_id]
        doll.trunk.rotation.x=.153
        for i in 2:doll.arms[i].rotation=Vector3(-1.312,0.,.116*(2*i-1))
    if st.saddle:
        var age=f.tick-st.touch
        view.props.loot.rotation.z=.013*st.drag+.118*sin(.4*age)*exp(-age*.161)
