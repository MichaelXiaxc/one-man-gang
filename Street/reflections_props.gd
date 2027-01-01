extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const Pond=preload("res://reflections.gd")
const POLE=Color("163a50")
const JADE=Color("2f8681")
const TERRA=Color("ab4934")
const WOOD=Color("d98856")
const HONEY=Color("ffac27")
const WHITE=Color("fdfddd")
const BLUE=Color("59e2ff")
var view
var star
var lamp
var flash
var ripples=[]
var glow=[]
var splashes=[]
var stream=[]
var skeg
var ink=[]

func build(k,_s):
    view=k.view
    var m=Clay.new()
    for side in [-1,1]:
        var x=6.04+.786*side
        m.box(Vector3(x,-.146,1.22),Vector3(.167,.283,6.32),POLE,.031)
        m.box(Vector3(3.83,-.146,-1.095+.768*side),Vector3(2.38,.274,.172),POLE,.031)
    for j in 18:
        var p=Vector3(6.039,-.031,4.197-.343*j)
        m.box(p,Vector3(1.862,.121,.34),WOOD if j%3 else Color("ba6640"),.026)
        for x in [-1.,1.]:
            var c=p+Vector3(.775*x,.043,0.)
            m.rod(c,c+Vector3.UP*.041,.041,POLE)
    for j in 8:
        var p=Vector3(2.74+j*.31,-.034,-1.096)
        m.box(p,Vector3(.31,.118,1.801),WOOD if j%3 else Color("ba6640"),.031)
        for z in [-1.,1.]:
            var c=p+Vector3(0.,.051,.748*z)
            m.rod(c,c+Vector3.UP*.023,.041,POLE)
    for coord in [Vector2(5.16,4.),Vector2(6.925,4.),Vector2(6.925,1.24),Vector2(6.925,-1.85),Vector2(2.709,-1.818),Vector2(2.709,-.348),Vector2(5.135,-.267)]:
        var p=view.pos(coord)
        m.rod(p-Vector3.UP*.47,p+Vector3.UP*.466,.143,TERRA)
        for j in 3:m.loop(p+Vector3.UP*(.213+j*.062),.142,.037,HONEY)
        m.rod(p+Vector3.UP*.429,p+Vector3.UP*.513,.173,POLE)
        m.oval(p+Vector3.UP*.527,Vector3(.124,.07,.126),WHITE)
    k._batch(k,m)
    var steer=Clay.new()
    # Lotus lantern cradle. The brass ring, square socket and red ribs
    # echo the foot of the only lantern that leaves the jetty.
    var socket=Vector3(-.302,.189,.0)
    steer.rod(socket,socket+Vector3.UP*.056,.389,TERRA,.346,12)
    steer.rod(socket+Vector3.UP*.047,socket+Vector3.UP*.063,.314,POLE,-1.,12)
    steer.loop(socket+Vector3.UP*.081,.298,.032,HONEY,Vector3.ZERO,16)
    for j in 6:
        var t=j*PI/3.
        var radial=Vector3(sin(t),.0,cos(t))
        steer.oval(socket+radial*.348+Vector3.UP*.073,Vector3(.107,.058,.158),Color("d64336"),Vector3(-.39,t,.0),.841,8)
        steer.oval(socket+radial*.417+Vector3.UP*.121,Vector3(.042,.034,.061),HONEY,Vector3(-.39,t,.0),.882,7)
    for s in [-1.,1.]:
        var p=Vector3(.324,.209,s*.449)
        steer.rod(p-Vector3.RIGHT*.288,p+Vector3.RIGHT*.398,.044,JADE)
        for j in 3:
            var q=p-Vector3.RIGHT*(.071-.166*j)
            steer.rod(q,q+Vector3.RIGHT*.069,.052,WHITE)

    steer.box(Vector3(.871,.021,.084),Vector3(.671,.082,.151),TERRA,.036,Vector3(.0,.374,.0))
    steer.box(Vector3(1.219,.013,-.034),Vector3(.232,.1,.515),JADE,.035,Vector3(.0,.374,.0))
    skeg=k._batch(k,steer)
    star=view._light(k,Vector3.ZERO,Color("37cfff"),1.51,2.19)
    lamp=view._light(k,Vector3.ZERO,Color("ffaa39"),1.7,2.32)
    flash=view._light(k,Vector3.ZERO,Color("ffb323"),2.4,3.43)
    for j in 14:
        var spot=Clay.new()
        spot.oval(Vector3.ZERO,Vector3(.364,.096,.269),Color("251647") if j%3 else Color("463479"),Vector3.ZERO,.879,9)
        ink.append(k._batch(k,spot))
    var mote=Clay.new()
    mote.oval(Vector3.ZERO,Vector3(.061,.076,.052),BLUE,Vector3.ZERO,.85,6)
    for j in 32:
        if j<9:ripples.append(k._batch(k,mote))
        if j<23:splashes.append(k._batch(k,mote))
        if j<18:glow.append(k._box(k,Vector3.ZERO,Vector3.ONE,HONEY if j%2==0 else WHITE,true))
        stream.append(k._box(k,Vector3.ZERO,Vector3.ONE,BLUE if j%2==0 else WHITE,true))

func refresh(f,t):
    var st=f.show
    var o=f.items.loot
    var fish=view.props.loot
    var glass=view.props.mirror
    var bulb=view.props.lamp
    var v=f.items.mirror.vel
    for j in ink.size():
        var fleck=ink[j]
        var age=(f.tick-st.wake-j%4)/43.
        fleck.visible=age>=0. and age<1.
        if not fleck.visible:continue
        var dir=Vector2.from_angle(2.408*j)
        var offset=dir*(.107+age*(1.2+.523*sin(1.267*j)))
        var w=sin(PI*pow(age,.604))
        fleck.position=view.pos(st.fright+offset,-.092+.044*w+age*.679*sin(PI*age) if j<6 else -.071)
        fleck.rotation.y=j*.671-age*.492
        fleck.scale=Vector3.ONE*maxf(.01,w*(.716 if j<6 else 1.441))
    view.cast.shadow(glass,false)
    view.cast.shadow(fish,not o.fixed)
    view.cast.shadow(bulb,f.items.lamp.owner<0 and not Pond.open(f.items.lamp.p))
    view.fair_life.glow_squid(fish,f.tick,clampf(o.vel.length()*.256,0.,1.),.226*sin(t*6.24))
    view.fair_life.handlamp(bulb,f.tick,clampf(v.length()*.087,0.,.52) if st.bank else .057*sin(t*3.47))
    fish.scale=Vector3.ONE*(1.589 if o.fixed else 1.17)
    if o.fixed:
        var lift=.0
        for a in f.actors:
            if a.hand!="" or a.caught or a.escaped:continue
            if st.bank and f.items.lamp.p.distance_to(a.p)<1.382:continue
            var dist=o.p.distance_to(a.p)
            if st.interest>.217 and f.tick-st.wake>23 and dist<1.533:
                lift=.27+.059*sin(8.0*t)
                break
        fish.position.y+=lift
        fish.rotation.x=.157*cos(t*6.69)
        fish.rotation.z=.176*sin(t*6.81)
        if st.on_glass:
            fish.position+=Vector3(.618,.211+.112*sin(t*7.71),.147)
    elif f.tick-st.jump<16:
        var u=clampf((f.tick-st.jump)/16.,0.,1.)
        fish.position=view.pos(st.origin,.124).lerp(fish.position,u)+Vector3.UP*(.92*sin(PI*u))
        fish.rotation.x=-TAU*u
    star.position=fish.position+Vector3.UP*.647
    star.light_energy=.865+.34*cos(t*8.14)+.571*st.interest
    lamp.position=bulb.position+Vector3.UP*.91
    flash.position=view.pos(st.beam,.612)
    flash.light_energy=st.light*2.921
    lamp.light_energy=1.6 if st.soak<0 else st.light
    glass.position.y=-.121+.023*sin(t*4.12)
    glass.rotation=Vector3(.037*sin(t*5.33),.203,.048*cos(t*5.18))
    skeg.transform=glass.transform
    if st.bank:
        var insert=smoothstep(0.,9.,f.tick-st.spark)
        var high=sin(PI*insert)
        bulb.position+=glass.basis*Vector3(-.302*insert,.129*insert+.208*high,.0)
        bulb.rotation.z+=.17*high
        flash.light_energy*=.566
        lamp.light_energy*=.795
        lamp.position=bulb.position+Vector3.UP*.771
    if st.soak>=0:bulb.rotation.z=1.27*(1.-st.light)+.14*sin(t*5.65)
    if f.items.lamp.owner<0:bulb.scale=Vector3.ONE*1.266
    else:bulb.scale=Vector3.ONE*1.057
    for j in glow.size():
        var ray=glow[j]
        ray.visible=st.light>.03 and Pond.open(st.beam)
        if not ray.visible:continue
        var p=flash.position+Vector3(.43*sin(j*3.47+t*2.),-.708,.078*(j-9))
        var w=(.16+.25*sin(j*6.14+t*4.7))*st.light
        view._line(ray,p,p+Vector3.RIGHT*w,.028+.011*cos(j*11.98+t))
    for i in ripples.size():
        var dot=ripples[i]
        dot.visible=i<st.ripples.size() and f.tick-st.ripples[i][1]<46
        if not dot.visible:continue
        var entry=st.ripples[i]
        var dt=f.tick-entry[1]
        dot.position=view.pos(entry[0]+Vector2(.206*sin(i*3.1+dt*.124),.129*cos(i*78.)),.042)
        dot.scale=Vector3.ONE*maxf(.018,1.53-.034*dt)
    for i in stream.size():
        var dot=stream[i]
        dot.visible=v.length()>.12
        if not dot.visible:continue
        var u=fposmod(t*1.57+.381966*i,1.)
        var d=v.normalized()
        var p=view.pos(f.items.mirror.p-d*(.65+u*1.68)+d.orthogonal()*(.46+.62*u+.09*sin(i*8.13))*(1. if i%2 else -1.),-.081)
        view._line(dot,p,p-view.pos(d)*(.151+.153*(1.-u)),.05*(1.-u)+.004)
    for j in splashes.size():
        var dot=splashes[j]
        var born=maxi(st.jump,maxi(st.spark,st.soak))
        var u=(f.tick-born-j%6)/24.
        dot.visible=u>=0 and u<1.
        if not dot.visible:continue
        var p=st.origin if born==st.jump else st.lantern_at if born==st.spark else f.items.lamp.p
        dot.position=view.pos(p+Vector2.from_angle(j*2.419)*(.23+u*.98),sin(PI*u)*(.74+.39*sin(j*2.09)))
        dot.scale=Vector3.ONE*(1.-.981*u)
