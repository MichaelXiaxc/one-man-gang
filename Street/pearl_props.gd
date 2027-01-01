extends "res://procession_props.gd"
## A red silk trough edged with gold cord, laid across five bamboo yokes.
## The same sampled height curve drives the folds, the ball and its shadow.
const Op=preload("res://pearl.gd")
const LINING=Color("852645")
const CORD=Color("ffe388")
const GREEN=Color("50bd92")
const CORAL=Color("ff6354")
const N=16
var segments=[]
var hems=[]
var ferrules=[]
var shafts=[]
var rims=[]
var seats=[]
var pennants=[]
var wheel
var rocker
var rail
var shine
var pool_light
var glints=[]
var shadows=[]
var pompoms=[]
var ribs=[]
var posts=[]
var studs=[]
var guides=[]

func build(k,_s):
    init(k)
    for p in Op.DRUMS:_drum(p)
    _rollway(k)
    _supply(k)
    _lyre(k)
    _brocade(k)
    _yokes(k)
    var spark=Clay.new()
    spark.oval(Vector3.ZERO,Vector3(.058,.056,.058),MILK,Vector3.ZERO,.53,5)
    for i in 13:glints.append(k._batch(k,spark))
    shine=view._light(k,Vector3.ZERO,Color("8deeff"),1.84,2.93)
    pool_light=view._light(k,Vector3.ZERO,Color("e7a649"),.813,2.55)
func _rollway(k):
    var m=Clay.new()
    var zone=Op.GLASS
    var p=view.pos(zone.get_center(),-.629)
    m.box(p,Vector3(zone.size.x,.137,1.587),INK,.058)
    for side in [-1.,1.]:
        var q=p+Vector3(0.,.067,side*.47)
        m.rod(q-Vector3.RIGHT*9.114,q+Vector3.RIGHT*9.114,.074,GOLD)
        m.box(p+Vector3(0.,.625,side*.78),Vector3(zone.size.x,.053,.08),TEAL,.014)
    for i in 25:
        var x=zone.position.x+.285+i*.757
        var y=p.z
        m.box(Vector3(x,-.487,y),Vector3(.093,.094,1.161),COCOA,.029)
        if i%3==0:
            m.box(Vector3(x,-.129,y),Vector3(.087,.232,1.574),STEEL,.017)
            for d in [-1.,1.]:m.oval(Vector3(x,.009,y+d*.713),Vector3(.067,.039,.064),GOLD)
        for j in 2:
            var a=Vector3(x-.174+.107*j,.019,y+.51)
            m.rod(a,a+Vector3(.163,0,-.205),.018,MILK)
    for side in [-1.,1.]:
        var q=p+Vector3(8.89*side,.217,.0)
        m.rod(q-Vector3.UP*.32,q+Vector3.UP*.067,.471,TEAL,.386,18)
        m.loop(q+Vector3.UP*.13,.366,.044,GOLD)
        for i in 5:
            var ang=i*TAU/5.
            m.rod(q,q+Vector3(cos(ang),0.,sin(ang))*.381,.043,STEEL)
    # Low sprung stop behind the van.
    for i in 6:
        var q=Vector3(-8.424+.381*i,.111,Op.Hall.STOP_Z+.158)
        m.box(q,Vector3(.375,.228,.327),INK,.037)
        m.box(q+Vector3.UP*.065,Vector3(.302,.232,.301),WOOD if i%2==0 else RED,.04)
        m.rod(q+Vector3.UP*.179,q+Vector3.UP*.193,.049,GOLD)
    k._batch(k,m)
    var cover=k._box(k,view.pos(zone.get_center(),-.059),Vector3(zone.size.x,.104,1.511),MARINE)
    var glass=StandardMaterial3D.new()
    glass.albedo_color=Color(.472,.928,.951,.233)
    glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    glass.roughness=.16
    cover.material_override=glass
    cover.cast_shadow=0
func _lyre(k):
    var m=Clay.new()
    var q=view.pos(Op.Hall.ORCHESTRA.get_center(),-.729)
    m.box(q,Vector3(2.433,.187,1.354),INK,.043)
    for j in 9:
        var p=q+Vector3((j-4)*.211,.156,0.)
        var far=Vector3.BACK*(.603-j*.037)
        m.rod(p-far,p+far,.097,BRASSLY if j%2 else GOLD,.091,12)
        for side in [-1.,1.]:
            m.rod(p+far*side,p+far*.86*side,.112,TEAL,.127)
            m.rod(p+far*side+Vector3.UP*.073,p+far*side+Vector3.UP*.139,.064,RED)
    k._batch(k,m)
const BRASSLY=Color("bf762b")
func _supply(k):
    var m=Clay.new()
    var p=view.pos(Op.WELL)
    m.rod(p-Vector3.UP*.94,p-Vector3.UP*.081,.747,INK,.726,18)
    m.loop(p,.708,.092,WOOD)
    for i in 6:
        var a=i*TAU/6.
        var b=p+Vector3(cos(a),0.,sin(a))*.607
        m.rod(b,b+Vector3.UP*1.234,.071,RED,.057)
        m.rod(b+Vector3.UP*.091,b+Vector3.UP*.181,.112,GOLD)
    m.loop(p+Vector3.UP*1.239,.593,.063,GOLD)
    m.rod(p+Vector3.BACK*.542,p+Vector3.BACK*1.647,.089,COCOA)
    m.box(Vector3(10.381,.062,Op.CART.y),Vector3(1.972,.119,.846),INK,.044)
    for side in [-1.,1.]:
        m.box(Vector3(10.611,.093,Op.CART.y+.32*side),Vector3(2.391,.138,.082),GOLD,.032)
    for j in 2:
        var q=Vector3(9.514+.22*j,.505,Op.CART.y)
        m.box(q,Vector3(.161,.823,1.016),RUST,.041)
        for side in [-1.,1.]:
            m.box(q+Vector3(0.,side*.333,0.),Vector3(.195,.063,1.098),GOLD,.018)
    var arm=Clay.new()
    arm.rod(Vector3.ZERO,Vector3(.0,.578,.0),.284,DARKIRON,.306,14)
    arm.rod(Vector3.UP*.57,Vector3.UP*.667,.673,RED,.706,20)
    arm.loop(Vector3.UP*.661,.674,.067,GOLD)
    arm.loop(Vector3.UP*.71,.394,.071,TEAL)
    rocker=k._batch(k,arm)
    var gear=Clay.new()
    gear.loop(Vector3.ZERO,.278,.119,RED)
    gear.loop(Vector3.UP*.067,.242,.051,GOLD)
    for j in 8:
        var a=j*PI*.25
        var q=Vector3(cos(a),0.,sin(a))
        gear.rod(q*.26,q*.462,.076,GOLD)
        gear.rod(Vector3.ZERO,q*.251,.042,INK)
    wheel=k._batch(k,gear)
    wheel.position=Vector3(10.333,.426,-.013)
    rail=k._box(k,Vector3.ZERO,Vector3.ONE,GOLD)
    k._batch(k,m)
const DARKIRON=Color("314364")

func _brocade(k):
    for i in 4:
        var m=Clay.new()
        m.box(Vector3(0.,-.118,0.),Vector3(.758,.204,1.105),RED if i!=2 else CORAL,.054)
        m.box(Vector3(0.,-.025,0.),Vector3(.567,.058,1.037),LINING,.02)
        for s in [-1.,1.]:
            var q=Vector3(s*.328,.061,0.)
            m.box(q,Vector3(.169,.19,1.17),RED if i%2 else CORAL,.042)
            m.rod(q+Vector3(0,.081,-.59),q+Vector3(0,.081,.591),.039,GOLD)
            m.rod(q+Vector3(s*.068,-.117,-.589),q+Vector3(s*.068,-.117,.589),.028,CORD)
            m.oval(q+Vector3(.069*s,.038,-.073),Vector3(.093,.068,.394),GOLD,Vector3.ZERO,1.,7)
            m.oval(q+Vector3(.08*s,.07,-.072),Vector3(.065,.052,.282),TEAL if i%2 else GREEN,Vector3.ZERO,1.,7)
            m.rod(Vector3(s*.29,.018,.337),Vector3(0.,.018,.128),.023,RUST)
            if i%2:
                m.rod(q+Vector3(s*.061,.0,0.),q+Vector3(s*.074,-.278,.033),.017,GOLD)
                m.rod(q+Vector3(s*.074,-.221,.033),q+Vector3(s*.074,-.299,.033),.049,RED)
        m.rod(Vector3(-.308,.009,-.459),Vector3(.308,.009,-.459),.015,RUST)
        var mesh=MultiMesh.new()
        mesh.transform_format=MultiMesh.TRANSFORM_3D
        mesh.mesh=m.bake()
        mesh.instance_count=N
        var loom=MultiMeshInstance3D.new()
        loom.material_override=view.cast._paint
        loom.multimesh=mesh
        k.add_child(loom)
        segments.append(mesh)
    for j in 4:
        var m=Clay.new()
        m.oval(Vector3.ZERO,Vector3(.118,.109,.118),GOLD,Vector3.ZERO,1.,9)
        m.loop(Vector3.ZERO,.108,.017,CORD)
        pompoms.append(k._batch(k,m))
func _yokes(k):
    for j in 5:
        var m=Clay.new()
        m.rod(Vector3.DOWN*.049,Vector3.UP*.078,.372,INK,.492,16)
        m.rod(Vector3.UP*.071,Vector3.UP*.148,.47,RED,.419,16)
        m.loop(Vector3.UP*.151,.402,.056,GOLD)
        m.rod(Vector3.UP*.139,Vector3.UP*.155,.381,LINING,.381,16)
        for i in 8:
            var p=Vector3(cos(i*PI*.25)*.438,.119,sin(i*PI*.25)*.438)
            m.oval(p,Vector3.ONE*.046,CORD)
        ferrules.append(k._batch(k,m))
        var b=Clay.new()
        b.rod(Vector3.DOWN*.168,Vector3.UP*.062,.149,RED,.128)
        b.loop(Vector3(.0,-.099,.0),.138,.028,GOLD)
        b.loop(Vector3(.0,.042,.0),.124,.032,GOLD)
        b.rod(Vector3(-.316,-.042,0.),Vector3(.316,-.042,.0),.062,COCOA)
        for s in [-1.,1.]:
            var off=Vector3(.281*s,-.042,.0)
            b.rod(off,off+Vector3.UP*.122,.079,GOLD,.056)
        rims.append(k._batch(k,b))
        guides.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD))
        shafts.append(k._box(k,Vector3.ZERO,Vector3.ONE,WOOD))
        posts.append(k._box(k,Vector3.ZERO,Vector3.ONE,RED))
        var base=Clay.new()
        base.rod(Vector3.ZERO,Vector3.UP*.092,.245,INK,.211,13)
        base.rod(Vector3.UP*.074,Vector3.UP*.118,.184,GOLD,.133,12)
        seats.append(k._batch(k,base))
        var silk_pennant=Clay.new()
        var tip=Vector3(.267,.14,.0)
        for z in 3:
            var tail=tip+Vector3(sin(z*2.4)*.082,-.401+.053*z,cos(z*2.4)*.15)
            silk_pennant.rod(tip,tail,.024,RED,.047)
            silk_pennant.rod(tail,tail+Vector3.DOWN*.067,.047,GOLD)
        pennants.append(k._batch(k,silk_pennant))

func _sky(st,j,u):
    var h=Op.relief(st,j,u)
    var p=Op.point(st,j,u)
    if st.phase==Op.ROLL:
        var weight=(1.-smoothstep(.046,.249,absf(j+u-st.q)))
        h-=weight*.074
    return view.pos(p,h)
func _fabric(f):
    var st=f.show
    for j in 4:
        var p=_sky(st,j,.0)
        for l in N:
            var u=(l+1)/float(N)
            var q=_sky(st,j,u)
            var edge=q-p
            var z=edge.normalized()
            var x=Vector3.UP.cross(z)
            if x.length_squared()<.00001:x=Vector3.RIGHT
            x=x.normalized()
            if z.length_squared()<.01:z=Vector3.BACK
            var side=1.-smoothstep(4.8,5.7,st.strings[j])*.116
            var cnt=Basis(x*side,z.cross(x),z*maxf(.002,edge.length()))
            segments[l%4].set_instance_transform(j*(N/4)+(l/4),Transform3D(cnt,(p+q)*.5))
            p=q
        var pom=pompoms[j]
        var pos=.5+.301*clampf((st.rods[j].height-st.rods[j+1].height)*.497,-1.,1.)+.128*sin(f.tick*.059+j)
        pom.position=_sky(st,j,pos)+Vector3.UP*.119
        pom.visible=st.phase==Op.FEED and st.scoop==0
func _stands(f):
    var st=f.show
    for j in 5:
        var r=st.rods[j]
        var p=view.pos(r.p)
        var tip=p+Vector3.UP*r.height
        var holder=r.id>=0
        var foot=p+Vector3.UP*.024
        var direction=Vector2.DOWN
        if j==0:direction=r.p.direction_to(st.rods[1].p).rotated(PI)
        elif j==4:direction=st.rods[3].p.direction_to(r.p)
        var join=tip+Vector3.DOWN*.126
        var side=Op.arm(j,r.p)
        var base=p+view.pos(side*.981,.653+.039*sin(f.tick*.067+j))
        var spin=.124*sin(f.tick*.063+j)
        if holder:
            var a=f.actors[r.id]
            var node=view.burglars[r.id]
            var aim=side*(.846+.174*r.jump if side.y<=0. else 1.249+.183*r.jump)
            if j==4:aim.x+=.319
            node.position+=view.pos(aim*smoothstep(0.,8.,f.tick-r.pick))
            var turn=-side.normalized()
            node.pivot.rotation.y=atan2(turn.x,turn.y)
            node.trunk.rotation.x=-.211-.126*r.tired-.253*r.jump
            for arm in 2:
                node.arms[arm].rotation=Vector3(-1.181-r.jump*1.154-.28*arm,.078,.195*(1.-2.*arm))
            base=node.position+view.pos(turn*.466,.831+.344*r.jump)
            foot=base+(base-join).normalized()*.42
        elif r.pose>0.:
            foot.y=.101*r.pose
            base.y+=r.pose*.395
        var seat=seats[j]
        seat.visible=not holder
        seat.position=p
        var cap=ferrules[j]
        cap.position=tip+Vector3.DOWN*.155
        cap.rotation.y=spin+r.jump*.595
        var handle=rims[j]
        handle.position=base
        handle.rotation.y=spin+(atan2(direction.x,direction.y) if not holder else 1.57*j)
        pennants[j].position=base
        pennants[j].rotation=Vector3(.0,handle.rotation.y,.13+.197*sin(f.tick*.14+j)+.541*r.tired)
        var elbow=base.lerp(join,.60)
        var joint=elbow if holder else p+Vector3.UP*.513
        view._line(shafts[j],foot,joint,.106)
        view._line(posts[j],joint,join,.111)
        view._line(guides[j],base,joint,.121)
        if not holder:handle.rotation.y=atan2(side.x,side.y)
        if j in [0,4]:
            var key="face" if j==0 else "fin"
            var n=view.props[key]
            var unit=1.272 if j==0 else 1.17
            n.position=tip+view.pos(direction*(.29 if j==0 else .163),-.781*unit+.023*sin(f.tick*.093))
            n.rotation.y=atan2(direction.x,direction.y)+(PI if j==4 else .0)
            if j==4:
                n.position.y-=.324*smoothstep(3.42,3.98,st.q)
                performer.dragontail(n,f.tick,.0,spin-.23*r.jump)
            else:performer.dragonhead(n,f.tick,.0,spin-.261*r.jump)
            n.scale=Vector3.ONE*unit
            view.cast.shadow(n,false)

func refresh(f,t):
    var st=f.show
    _fabric(f)
    _stands(f)
    var age=f.tick-st.feed
    var stroke=sin(PI*clampf(age/22.,0.,1.))
    rocker.position=view.pos(Op.WELL,.655+.523*stroke)
    rocker.rotation.z=-.229*stroke
    wheel.rotation.y=(Op.CART.x-f.items.cart.p.x)*5.218
    view.props.cart.rotation.y=.0
    view.props.cart.position.y=.106
    view._line(rail,wheel.position,view.pos(f.items.cart.p,.279),.086)
    var pearl=view.props.loot
    var o=f.items.loot
    pearl.scale=Vector3.ONE*(.731 if o.owner<0 else .681)
    if o.owner<0:
        view.cast.shadow(pearl,false)
        if st.phase==Op.ROLL:
            pearl.position.y-=.047
            var dt=f.tick-st.poise
            var bob=sin(.421*dt)*exp(-dt*.089)
            pearl.position.y+=.197*bob
            pearl.scale.y*=1.-.279*bob
        if st.phase==Op.AIR:pearl.rotation.z=2.41*(f.tick-st.airborn)/30.
    var center=pearl.position+Vector3.UP*.394
    shine.position=center+Vector3(.166,.621,-.152)
    shine.light_energy=1.321+.376*sin(t*5.57)
    pool_light.position=rocker.position+Vector3.UP
    for j in 2:
        var drum=drums[j]
        var since=f.tick-st.hits[j]
        drum.scale.y=1.-.263*sin(since*.472)*exp(-since*.089)
        drum.rotation.y=.046*cos(t*5.7+j)
    for i in glints.size():
        var star=glints[i]
        var ph=fposmod(t*1.511+i*.38196,1.)
        var u=(t*2.86+i*2.4)
        var r=.49+.117*cos(t*2.6+i)
        var tail=Vector3.ZERO
        if st.phase==Op.ROLL:tail=-view.pos(st.song)*ph*12.
        elif st.phase==Op.AIR:tail=-view.pos(st.air_v)*ph*.191
        star.position=center+Vector3(sin(u)*r*(1.-ph),.821*ph-.239,cos(u)*r*(1.-ph))+tail
        star.scale=Vector3.ONE*(.117+sin(ph*PI)*.906)
    var a=f.tick-st.poise
    if a<23:tuft(center,a)
    elif f.tick-st.finish<25 and st.finish>=0:tuft(view.pos(st.catch_p,.913),f.tick-st.finish,1.667)
    elif f.tick-st.strum<23 and st.strum>=0:
        for j in 5:
            if st.rods[j].fling==st.strum:tuft(view.pos(st.rods[j].p,st.rods[j].height),f.tick-st.strum,.803)
    else:tuft(center,100)
