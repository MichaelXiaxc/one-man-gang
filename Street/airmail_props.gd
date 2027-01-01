extends RefCounted
const Ride=preload("res://airmail.gd")
const Clay=preload("res://cast_mesh.gd")
const INK=Color("17263a")
const NAVY=Color("274469")
const EDGE=Color("94b6bf")
const BLUE=Color("2abff6")
const WHITE=Color("e9ecd2")
const BRICK=Color("d24636")
const RUBBER=Color("365478")
const APRICOT=Color("feb33a")
const Q=94
const WIDTH=.773
var track
var mail=[]
var sweeps=[]
var ring=[]
var view
var link
var rail
var deck_height=.097

func _edge(d,side,y):
    var p=Ride.point(d)
    return view.pos(p+Ride.normal(p).normalized()*side,y)

func _panel(k,g,i,depth,size,paint,h):
    var a=i*Ride.LAP/Q
    var b=(i+1.)*Ride.LAP/Q
    g.face([_edge(a,depth-size,h),_edge(a,depth+size,h),_edge(b,depth+size,h),_edge(b,depth-size,h)],paint,Vector3.UP)

func build(k,_world):
    view=k.view
    var g=Clay.new()
    var width=Ride.LAP/Q
    for i in Q:
        _panel(k,g,i,0.,WIDTH+.047,INK,.033)
        for t in [-1.,1.]:
            _panel(k,g,i,t*(WIDTH-.022),.055,EDGE if i%5!=4 else NAVY,.1)
            _panel(k,g,i,t*(WIDTH-.087),.025,BLUE if i%10<=7 else WHITE,.11)
            var a=_edge(i*width,t*(WIDTH+.013),.061)
            var b=_edge((i+1.)*width,t*(WIDTH+.013),.061)
            g.rod(a,b,.047,INK,-1.,6)
    k._batch(k,g)
    var tread=Clay.new()
    tread.box(Vector3(0,.062,0),Vector3(width*.94,.045,1.34),RUBBER)
    tread.box(Vector3(0,.090,.0),Vector3(width*.021,.011,1.29),NAVY)
    for t in [-1.,1.]:
        tread.box(Vector3(0,.092,.557*t),Vector3(.113,.016,.074),Color("82b2c2"),.005)
    var meshes=MultiMesh.new()
    meshes.transform_format=MultiMesh.TRANSFORM_3D
    meshes.mesh=tread.bake()
    meshes.instance_count=Q
    track=meshes
    var inst=MultiMeshInstance3D.new()
    inst.multimesh=meshes
    inst.material_override=view.cast._paint
    k.add_child(inst)
    # Thin, crossed airmail covers sit flush on the slats.
    for parcel in 5:
        var pile=Clay.new()
        var color=[WHITE,Color("afc4da"),Color("d9bd81")][parcel%3]
        pile.box(Vector3.ZERO,Vector3(.774,.043,.479),color,.018)
        for signum in [-1.,1.]:
            pile.rod(Vector3(.382*signum,.022,-.219),Vector3(0,.022,.028),.022,Color("7a6854"))
            for j in 5:
                pile.box(Vector3(-.337+j*.16,.027,.198*signum),Vector3(.061,.018,.055),BLUE if j%2 else BRICK,0.,Vector3(0.,-.33,.0))
        pile.box(Vector3(-.246,.031,.087),Vector3(.146,.022,.121),BRICK)
        mail.append(k._batch(k,pile))
    # A satin-wrapped handrail on a pair of spring hinges dips under weight.
    var base=k._node(k,Vector3(-3.75,0,0))
    for signum in [-1.,1.]:
        var foot=Clay.new()
        foot.rod(Vector3(2.123*signum,.28,0),Vector3(2.123*signum,.83,.0),.112,NAVY)
        foot.rod(Vector3(2.123*signum,.77,0),Vector3(2.123*signum,.88,.0),.126,APRICOT)
        for j in 4:foot.loop(Vector3(2.123*signum,.257+.079*j,.137),.116,.027,EDGE)
        k._batch(base,foot)
        var cord=Clay.new()
        var a=Vector3(-1.05,.0,0)
        for j in 14:
            var b=Vector3(-1.05+.15*(j+1),0.,0.)
            cord.rod(a,b,.078,WHITE if j%2 else BRICK,-1.,8)
            a=b
        ring.append(k._batch(base,cord))
    rail=k._node(base)
    var clip=Clay.new()
    clip.rod(Vector3(-.247,0,.0),Vector3(.247,0,.0),.118,NAVY)
    clip.rod(Vector3(-.181,0,.0),Vector3(.181,0,.0),.128,APRICOT)
    k._batch(rail,clip)

func refresh(f,_time):
    var u=f.tick*Ride.STEP
    for i in Q:
        var d=Ride.LAP*i/Q+u
        var p=Ride.point(d)
        var yaw=-Ride.normal(p).angle()+PI*.5
        track.set_instance_transform(i,Transform3D(Basis(Vector3.UP,yaw),view.pos(p)))
    for j in mail.size():
        var env=mail[j]
        var d=u+Ride.ENTRY+(j+1.)*Ride.LAP/6.
        var p=Ride.point(d)
        var off=Ride.normal(p).normalized()*(.096 if j%2==1 else -.195)
        env.position=view.pos(p+off,.13)
        env.rotation.y=-Ride.normal(p).angle()+PI*.5+j*.08-.21
    var sag=-.033
    var mid=.0
    var bounce=.0
    for a in f.actors:
        if a.brace and not a.caught:
            sag=-.218
            mid=clampf(a.p.x+3.75,-1.76,1.76)
        if a.vault>0.:
            mid=clampf(lerpf(a.start.x,a.land.x,a.vault)+3.75,-1.76,1.76)
            bounce=-.257*sin(2.45*PI*a.vault)*sin(PI*a.vault)
    var pivot=Vector3(mid,.818+sag+bounce,0)
    rail.position=pivot
    for j in 2:
        var a=Vector3(-2.117 if j==0 else 2.117,.833,0)
        var side=ring[j]
        side.position=(a+pivot)*.5
        side.scale.x=a.distance_to(pivot)/2.1
        side.rotation.z=atan2(pivot.y-a.y,pivot.x-a.x)
