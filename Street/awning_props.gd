extends RefCounted
const Bay=preload("res://awning.gd")
const Gale=preload("res://cast_gale.gd")
const Clay=preload("res://cast_mesh.gd")
const ICE=Color("bcfbff")
const SILVER=Color("93baca")
const NAVY=Color("16253b")
const ZINC=Color("465f72")
const LIGHT=Color("ffe6af")
const BLUE=Color("1d7e85")
const GOLD=Color("ffc13b")
const BRASS=Color("b45d19")
const RED=Color("f64948")
const RASPBERRY=Color("bc1a46")
var view
var mat
var tug
var lines=[]
var caps=[]
var beads=[]
var pearl=[]
var foam=[]
var tracks=[]
var jewels=[]
var hammer
var dome
var umbra
var pad

func build(k,_original):
    view=k.view
    var m=Clay.new()
    _stand(k,m)
    _roof(k,m)
    _water(k)
    _spring(k,m)
    k._batch(k,m)

func _stand(k,m):
    var z=-2.775
    for pair in [[-7.736,-3.365],[3.365,8.393]]:
        var start=pair[0]
        var far=pair[1]
        var length=far-start
        var x=(far+start)*.5
        var t=1.745+.084*x
        m.box(Vector3(x,t*.46,z),Vector3(length-.024,t*.904,4.082),NAVY,.096,Vector3(.024,0.,.084))
        for j in 5:
            var p=Vector3(lerpf(start+.19,far-.19,j*.25),.61,z)
            m.box(p,Vector3(.172,1.221,4.232),BRASS,.058)
            m.rod(p+Vector3(0.,.34,2.155),p+Vector3(0.,.34,2.187),.067,GOLD,-1.,6)
        for j in 13:
            var p=Vector3(x,t-.086-(j-6)*.00759,z+(j-6)*.312)
            m.box(p,Vector3(length+.028,.197,.314),ZINC if j%2 else Color("3f6574"),.039,Vector3(.024,0.,.084))
        for signum in [-1,1]:
            var p=Vector3(x,t,z+signum*1.998)
            if x>0. or signum<0:
                m.box(p,Vector3(length,.172,.165),BRASS,.057,Vector3(.0,.0,.084))
                m.box(p+Vector3.UP*.084,Vector3(length,.076,.095),GOLD,.026,Vector3(.0,.0,.084))
        if x<0:
            var p=Vector3(-7.34,1.16,-1.47)
            m.box(p,Vector3(1.412,.341,.412),RED,.124,Vector3(0.,PI*.276,.0))
            for side in [-1,1]:
                m.box(p+Vector3(.427*side,.014,-.51*side),Vector3(.208,.355,.422),LIGHT,.054,Vector3(0.,PI*.276,.0))
            for j in 5:
                var w=Vector3(-6.865,1.193,-.667+j*.189)
                m.box(w,Vector3(1.137,.121,.237),SILVER,.049,Vector3(-.26,0.,0.))
                m.box(w+Vector3(.557,.051,0.),Vector3(.103,.13,.226),RED,.036)
    var p=Vector3(7.474,2.426,-2.747)
    m.rod(p-Vector3.UP*.216,p-Vector3.UP*.084,.636,BRASS,.591,16)
    m.rod(p-Vector3.UP*.085,p-Vector3.UP*.039,.547,NAVY,.545,16)
    m.loop(p-Vector3.UP*.062,.52,.057,GOLD)
    for side in [-1,1]:
        var h=p+Vector3(.633,.039,.634*side)
        m.rod(h-Vector3.UP*.231,h+Vector3.UP*.429,.081,SILVER)
        m.rod(h+Vector3.UP*.43,h+Vector3.UP*.504,.096,GOLD)
        m.rod(h+Vector3.UP*.294,h+Vector3.UP*.294-Vector3.BACK*.617*side,.072,RASPBERRY)
    var tray=Clay.new()
    tray.rod(Vector3(0.,.09,.0),Vector3(0.,-.641,0.),.156,BRASS)
    tray.rod(Vector3(0.,-.514,.0),Vector3(0.,-.792,0.),.292,RED,.256)
    tray.loop(Vector3(0.,-.618,0.),.275,.031,LIGHT)
    hammer=k._batch(k,tray)
    hammer.position=p+Vector3(-.347,.034,0.)
    var cap=Clay.new()
    cap.box(Vector3(0.,.032,0.),Vector3(1.294,.46,.76),NAVY,.134)
    cap.box(Vector3(0.,.168,0.),Vector3(1.151,.421,.73),GOLD,.104)
    for signum in [-1,1]:
        cap.box(Vector3(.371*signum,.232,.0),Vector3(.181,.418,.748),NAVY,.06,Vector3(.0,0.,.18))
    pad=k._batch(k,cap)
    var h=Vector3(7.51,.724,-.986)
    for side in [-1,1]:
        for i in 4:
            var sp=h+Vector3(.398*side,.013+i*.098,-.287)
            m.loop(sp,.114,.034,SILVER,Vector3(PI*.5,0.,.14))
        m.box(h+Vector3(.436*side,.68,-.052),Vector3(.102,.926,.229),ZINC,.036)
    m.box(h+Vector3(.0,1.117,-.045),Vector3(1.527,.228,.23),RED,.054)

func _roof(k,m):
    var plane=PlaneMesh.new()
    plane.size=Bay.CANVAS.size
    plane.center_offset=view.pos(Bay.CANVAS.get_center())
    plane.subdivide_width=54
    plane.subdivide_depth=30
    var rack=MeshInstance3D.new()
    rack.mesh=plane
    mat=ShaderMaterial.new()
    mat.shader=preload("res://oilskin.gdshader")
    rack.material_override=mat
    rack.extra_cull_margin=3.2
    k.add_child(rack)
    for x in [-3.298,3.298]:
        var a=Vector3(x,1.794+x*.084,-4.768)
        m.rod(Vector3(x,.022,-4.768),a+Vector3.UP*.467,.077,BRASS)
        m.oval(a+Vector3.UP*.453,Vector3.ONE*.117,GOLD)
    for j in 20:
        var fringe=Clay.new()
        fringe.oval(Vector3.ZERO,Vector3(.171,.203,.051),LIGHT if j%2 else GOLD)
        fringe.oval(Vector3(0.,.027,.016),Vector3(.153,.155,.055),BLUE)
        caps.append(k._batch(k,fringe))
    for i in 2:lines.append(k._box(k,Vector3.ZERO,Vector3.ONE,LIGHT))
    var grip=Clay.new()
    grip.rod(Vector3.LEFT*.643,Vector3.RIGHT*.643,.093,BRASS)
    grip.rod(Vector3.LEFT*.526,Vector3.RIGHT*.526,.099,GOLD)
    for j in 6:grip.loop(Vector3((j-2.5)*.094,0.,0.),.096,.021,RED,Vector3(0.,0.,PI*.5))
    for v in [Vector3.LEFT,Vector3.RIGHT]:grip.oval(v*.647,Vector3(.082,.141,.141),RED)
    tug=k._batch(k,grip)
    
func _water(k):
    var bead=Clay.new()
    bead.oval(Vector3.ZERO,Vector3(.147,.083,.094),Color("30bde7"))
    bead.oval(Vector3(.031,.058,.007),Vector3(.064,.039,.042),ICE)
    for j in 10:
        beads.append(k._batch(k,bead))
        pearl.append(k._box(k,Vector3.ZERO,Vector3.ONE,Color("86f8ff"),true))
    for j in 12:foam.append(k._batch(k,bead))
    for j in 11:tracks.append(k._box(k,Vector3.ZERO,Vector3.ONE,ICE,true))
    for j in 21:
        var frag=Clay.new()
        frag.rod(Vector3.DOWN*.091,Vector3.UP*.072,.087,[Gale.SKY,Gale.ROSE,ICE,Gale.IRIS][j%4],.013,4)
        jewels.append(k._batch(k,frag))

func _p(ang,r):
    return Vector3(cos(ang)*r,1.014-r*r*.323,sin(ang)*r)
func _spring(k,_m):
    var m=Clay.new()
    m.rod(Vector3(0.,.036,.0),Vector3.UP*1.105,.05,BRASS)
    for j in 12:
        var a=TAU*j/12.
        var b=TAU*(j+1)/12.
        for ring in 6:
            var r=.018+.212*ring
            var u=r+.212
            var points=[_p(a,r),_p(a,u),_p(b,u),_p(b,r)]
            var n=Vector3(cos(a)*r*.68,1.,sin(a)*r*.68).normalized()
            m.face(points,(RED if j%2==0 else RASPBERRY) if ring!=4 else Color("ff9583"),n)
            m.face(points,Color("84243c"),-n)
            m.rod(_p(a,r),_p(a,u),.012,Color("ffb18e"),.012,5)
        m.oval(_p(a,1.294),Vector3.ONE*.054,GOLD)
    m.oval(Vector3.UP*1.076,Vector3(.097,.087,.097),GOLD)
    dome=k._batch(k,m)
    umbra=k._cyl(k,Vector3.ZERO,.445,.017,Color("061a38"))

func refresh(f,t):
    var st=f.show
    var o=f.items.loot
    var b=f.items.umbrella
    mat.set_shader_parameter("tip",st.tip)
    mat.set_shader_parameter("bend",st.bend)
    mat.set_shader_parameter("ball",o.p)
    mat.set_shader_parameter("load",1. if st.stage==Bay.RUN else 0.)
    for j in caps.size():
        var p=Vector2((j-9.5)*.3375,Bay.OUT)
        caps[j].position=view.pos(p,Bay.sheet(st,p)-.142)
    var v=Bay.prop(st)
    var handpos=view.pos(v,.683+.027*sin(5.8*t))
    if st.pull>=0:
        var a=f.actors[st.pull]
        handpos=view.pos(a.p+a.dir*.459,.716)
    tug.position=handpos
    var x=lerpf(Bay.BAR.x,st.tip.x,st.bend*.45)
    for j in 2:
        var p=Vector2(x+(j-.5)*1.237,Bay.OUT)
        var end=view.pos(p,Bay.sheet(st,p))
        view._line(lines[j],handpos+Vector3.RIGHT*((j-.5)*1.02),end,.046)
    var q=clampf((f.tick-st.kick)/10.,0.,1.)
    hammer.position.y=2.448-.56*smoothstep(.0,.7,q)
    pad.position=Vector3(7.51,1.072,-.868-.291*sin(PI*q))
    var l=clampf((f.tick-st.opened)/10.,0.,1.)
    var k=clampf((f.tick-st.bump)/18.,0.,1.)
    dome.visible=st.open
    if st.open:
        var size=maxf(.022,sin(l*PI*.54))
        dome.scale=Vector3(size,1.-.568*sin(k*PI),size)
        dome.position=view.pos(b.p)
        dome.rotation.z=.117*sin(2.*PI*k)
        view.props.umbrella.visible=false
    umbra.visible=st.stage==Bay.POP
    if umbra.visible:
        umbra.position=view.pos(o.p,.016)
        umbra.scale=Vector3.ONE*(.91-.13*o.height)
    if o.owner==-1 and st.stage in [Bay.CADDY,Bay.RUN,Bay.POP]:
        var n=view.props.loot
        n.rotation=st.turns
        var center=Gale.ORB_CENTER
        n.position=view.pos(o.p,o.height)+center-n.basis*center
        view.cast.shadow(n,false)
    for j in beads.size():
        var drop=st.beads[j]
        var p=view.pos(drop.p,drop.h+.072)
        beads[j].position=p
        beads[j].rotation.y=-drop.v.angle()
        view._line(pearl[j],p,p-view.pos(drop.v)*.079,.024)
    for j in foam.size():
        foam[j].visible=j<st.spills.size()
        if not foam[j].visible:continue
        var spl=st.spills[j]
        var age=(f.tick-spl[3])/60.
        var y=spl[2]-.133*age-12.*age*age
        foam[j].visible=y>0.
        if y>0.:foam[j].position=view.pos(spl[0]+spl[1]*age*.566,y)
    for j in tracks.size():
        tracks[j].visible=j<st.path.size()-1
        if not tracks[j].visible:continue
        var a=st.path[j]
        var c=st.path[j+1]
        var remaining=1.-(f.tick-a[2])/45.
        tracks[j].visible=remaining>.05
        if remaining>.05:view._line(tracks[j],view.pos(a[0],a[1]+.268),view.pos(c[0],c[1]+.268),remaining*.041)
    var age=(f.tick-st.shattered)/60.
    for j in jewels.size():
        var n=jewels[j]
        n.visible=age>=0. and age<1.23
        if not n.visible:continue
        var bounce=absf(sin(age*8.))*.7*maxf(.0,1.-age*2.)
        n.position=view.pos(st.spot+Vector2.from_angle(j*2.41)*(.49+j*.075)*(1.-exp(-age*7.)),.058+bounce)
        n.rotation=Vector3(j*.82,j*1.413,bounce*13.)
        n.scale=Vector3.ONE*minf(1.,(1.23-age)*3.8)
