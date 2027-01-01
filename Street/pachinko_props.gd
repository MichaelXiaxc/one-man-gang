extends RefCounted
## The lamp chaser and the track belong to the cabinet. The covers and the
## spring, including their travel, are driven by the playfield photograph.
const Game=preload("res://pachinko.gd")
const Clay=preload("res://cast_mesh.gd")
const Goods=preload("res://cast_expo.gd")
const TAR=Color("221b42")
const STEEL=Color("546690")
const STEEL2=Color("b9d3e0")
const IVORY=Color("fff6d4")
const BLUE=Color("323cdc")
const PINK=Color("ec1b65")
const RUBY=Color("9b175a")
const LEMON=Color("ffc12c")
const FIRE=Color("ffe693b0")
const RED=Color("ff3380c7")
const MINT=Color("55f7e7b7")
const RINGS=[RED,MINT,FIRE]
var kit
var view
var bumpers=[]
var shields=[]
var plunger
var spine
var coiled=[]
var buttons=[]
var cord=[]
var trails=[]
var light
var halves=[]
var pulses=[]
var spark=[]
var hub

func build(factory,s):
    kit=factory
    view=kit.view
    hub=view.pos(Game.HUB)
    var base=Clay.new()
    for radius in [2.68,2.712,3.15,3.183]:
        base.loop(hub+Vector3.UP*.042,radius,.023,STEEL if radius==2.68 or radius==3.183 else TAR,Vector3.ZERO,72)
    for i in 32:
        var a=TAU*i/32.
        var flat=Vector3(sin(a),0.,cos(a))
        var p=hub+flat*2.955+Vector3.UP*.043
        base.rod(p,p+Vector3.UP*.027,.072,STEEL if i%2==0 else TAR)
    for v in [[0.,.101,1.,TAR],[.109,.175,.926,STEEL],[.166,.33,.861,BLUE],[.317,.382,.878,LEMON],[.367,.397,.73,RUBY]]:
        base.rod(hub+Vector3.UP*v[0],hub+Vector3.UP*v[1],v[2],v[3],-1.,32)
    for i in 14:
        var p=hub+Vector3(sin(i*PI/7.),0,cos(i*PI/7.))*.833
        base.oval(p+Vector3.UP*.377,Vector3.ONE*.069,FIRE)
    light=view._light(kit,hub+Vector3.UP*1.36,Color("66eefe"),1.043,2.387)
    kit._batch(kit,base)
    for j in [-1.,1.]:
        var claw=Clay.new()
        var points=[]
        for k in 11:
            var a=(k-5)*.262
            var p=Vector3(cos(a)*.571*j,.69,sin(a)*.571)
            if k%2==0:
                claw.rod(p-Vector3.UP*.31,p+Vector3.UP*.15,.052,LEMON)
                claw.oval(p+Vector3.UP*.191,Vector3.ONE*.086,FIRE)
            points.append(p)
        claw.cord(points,.066,LEMON)
        halves.append(kit._batch(kit,claw))
    for j in 3:
        var lower=Clay.new()
        lower.rod(Vector3.UP*.043,Vector3.UP*.129,.676,TAR,-1.,20)
        lower.loop(Vector3.UP*.143,.512,.047,STEEL2,Vector3.ZERO,20)
        lower.rod(Vector3.UP*.131,Vector3.UP*.162,.472,STEEL,-1.,16)
        lower.loop(Vector3.UP*.161,.355,.046,RINGS[j])
        bumpers.append(kit._batch(kit,lower))
        var m=Clay.new()
        for i in 5:
            m.loop(Vector3.UP*(.18+i*.088),.291,.039,STEEL2,Vector3.ZERO,16)
        m.rod(Vector3.UP*.47,Vector3.UP*.576,.641,TAR,.693,24)
        m.rod(Vector3.UP*.574,Vector3.UP*.723,.68,[PINK,BLUE,RUBY][j],.627,24)
        m.loop(Vector3.UP*.698,.623,.061,RINGS[j],Vector3.ZERO,24)
        m.loop(Vector3.UP*.748,.514,.036,IVORY,Vector3.ZERO,24)
        Goods.star(m,Vector3.UP*.749,.44,RINGS[j])
        shields.append(kit._batch(kit,m))
    _launchpad()
    for j in 24:
        cord.append(kit._box(kit,Vector3.ZERO,Vector3.ONE,STEEL2 if j%2 else LEMON,true))
    for k in Game.BALLS:
        var trail=[]
        for i in 8:trail.append(kit._box(kit,Vector3.ZERO,Vector3.ONE,Color("fff09d") if k=="slug" else Color("69f5fa"),true))
        trails.append(trail)
    for i in 18:
        var point=Clay.new()
        point.rod(Vector3(0,-.139,0),Vector3(0,.139,0),.026,RINGS[i%3])
        point.rod(Vector3(-.104,0,0),Vector3(.104,0,0),.026,RINGS[i%3])
        spark.append(kit._batch(kit,point))

func _launchpad():
    var plate=kit._node(kit,view.pos(Game.RAMP))
    plate.rotation.y=atan2(-Game.DIRECTION.x,-Game.DIRECTION.y)
    var m=Clay.new()
    m.box(Vector3(0,.041,.85),Vector3(1.17,.135,2.63),TAR,.063)
    for k in [-1.,1.]:
        m.box(Vector3(.497*k,.155,.85),Vector3(.184,.261,2.597),RUBY,.052)
        m.box(Vector3(.497*k,.287,.85),Vector3(.125,.055,2.597),PINK,.016)
        m.rod(Vector3(.34*k,.143,-.47),Vector3(.34*k,.143,2.064),.038,STEEL2)
    m.box(Vector3(0,.36,2.09),Vector3(1.28,.621,.24),LEMON,.065)
    m.box(Vector3(0,.39,2.211),Vector3(.859,.297,.12),TAR,.054)
    kit._batch(plate,m)
    for j in 9:
        var bulb=kit._box(plate,Vector3(.509 if j%2==0 else -.509,.331,.11+.216*j),Vector3(.102,.034,.117),IVORY)
        buttons.append(bulb)
    plunger=kit._node(plate)
    var cork=Clay.new()
    cork.rod(Vector3(0,.45,.404),Vector3(0,.45,.597),.343,RED,-1.,18)
    cork.rod(Vector3(0,.45,.59),Vector3(0,.45,.763),.319,TAR,.241,16)
    cork.rod(Vector3(0,.45,.727),Vector3(0,.45,2.39),.093,STEEL2)
    cork.rod(Vector3(0,.45,2.38),Vector3(0,.45,2.612),.271,PINK,-1.,16)
    kit._batch(plunger,cork)
    for j in 9:
        var spring=Clay.new()
        spring.loop(Vector3.ZERO,.197,.037,STEEL2,Vector3(PI*.5+.133,0,0),14)
        coiled.append(kit._batch(plate,spring))

func refresh(f,t):
    var st=f.show
    var o=f.items.loot
    for j in 3:
        var at=view.pos(Game.bumper(f.tick,j))
        var age=f.tick-st.touches[j]
        var squash=(1.-smoothstep(1.,14.,age))*.542
        var up=smoothstep(0.,9.,f.tick-st.drops[j]) if f.tick>=st.drops[j] else 1.-smoothstep(1.,9.,age)
        bumpers[j].position=at
        shields[j].visible=up>.001
        shields[j].position=at
        shields[j].rotation.y=t*.55+j*1.73
        shields[j].scale=Vector3(1.+squash,clampf(up*(1.-squash),.05,1.2),1.+squash)
    var release=maxi(0,f.tick-st.fired)
    var shift=st.charge*.773-.12*exp(-release*.17)*sin(release*.736)
    plunger.position.z=shift
    for j in 9:
        coiled[j].position=Vector3(0.,.45,lerpf(.785+shift,2.019,j/8.))
        kit._tint(buttons[j],IVORY if j<st.charge*10. else RUBY,j<st.charge*10.)
    if st.spring_ready:
        view.props.slug.position+=view.pos(-Game.DIRECTION*shift,.126)
    for j in 2:
        var b=f.items[Game.BALLS[j]]
        var spots=b.trail
        var info=trails[j]
        for i in info.size():
            var seg=info[i]
            seg.visible=spots.size()>i+1 and b.vel.length_squared()>6.
            if not seg.visible:continue
            view._line(seg,view.pos(spots[i],.16),view.pos(spots[i+1],.16),.041+i*.019)
    var fail=f.tick-st.nope
    var wobble=exp(-.072*fail)*sin(.533*fail) if fail>=0 else 0.
    var loose=smoothstep(.0,5.,f.tick-st.struck) if st.gone else 0.
    for j in 2:
        halves[j].position=hub+Vector3.RIGHT*(j*2.-1.)*(.463*loose+.259*wobble)
        halves[j].rotation.z=(j*2.-1.)*(loose*1.29+wobble*.224)
    if st.bound and not st.gone:
        view.props.loot.position.y=.422+.042*sin(t*3.697)+wobble*.181
        view.props.loot.rotation.y=t*.83
    if st.bound:view.cast.shadow(view.props.loot,false)
    light.light_color=Color("fa3141") if fail<22 and not st.gone else Color("ffba38")
    light.light_energy=1.13+absf(wobble)*3.62+(1.-smoothstep(0.,23.,f.tick-st.struck))*3.75
    var v=hub+Vector3.UP*.471
    var k=1.-smoothstep(0.,13.,f.tick-st.contact) if not st.bound else 1.
    var tip=v.lerp(view.props.loot.position+Vector3.UP*.244,k)
    var prev=v
    for i in cord.size():
        var line=cord[i]
        line.visible=st.gone and k>.01
        if not line.visible:continue
        var fwd=(i+1)/float(cord.size())
        var q=v.lerp(tip,fwd)
        q.y+=sin(PI*fwd)*(.179+.104*sin(i*2.39+t*26.))
        view._line(line,prev,q,.051)
        prev=q
    for i in spark.size():
        var u=(f.tick-st.lastscore)/(13.+i*.54)
        spark[i].visible=u>0. and u<1.
        if not spark[i].visible:continue
        var n=Vector2.from_angle(i*2.4+st.lastscore)
        spark[i].position=view.pos(st.impact+n*u*(1.35+.49*(i%3)),.34+.84*sin(u*PI))
        spark[i].rotation.z=u*4.73+.34*i
        spark[i].scale=Vector3.ONE*maxf(.063,1.31*sin(u*PI))
    for a in f.actors:
        if a.escaped or a.fallen or a.caught:continue
        var body=view.burglars[a.id]
        if a.spring:
            body.trunk.rotation.x-=.39*st.charge
            body.mask.rotation.x+=.27*st.charge
            for arm in body.arms:arm.rotation.x=-1.237-.28*st.charge
        if a.bat and a.hand=="" and not a.spring and not a.strike:
            body.trunk.rotation.x+=.193
            for arm in body.arms:arm.rotation.x=-.939
