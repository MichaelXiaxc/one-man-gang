extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const Game=preload("res://shutter.gd")
const River=preload("res://cast_river.gd")
const INK=Color("181932")
const RED=Color("ed243a")
const PAPER=Color("fff7cb")
const CANARY=Color("fada52")
const SAGE=Color("a7baad")
const BROWN=Color("714127")
const WOOD=Color("cb8154")
const BLOOD=Color("841c35")
const SKY=Color("3bddfc")
const AQUA=Color("5dffcc")
const GLASS=Color("305c88")
class Ball:
    static func build(m:Clay,_k):
        var p=Vector3.UP*.243
        m.oval(p,Vector3.ONE*.244,Color("bcf12b"),Vector3.ZERO,1.,18)
        for signum in [-1.,1.]:
            var stripe=[]
            for i in 21:
                var a=i*TAU/20.
                var q=Vector3(.881*cos(a),.62*sin(a),signum*(.571+.22*cos(a*2.)))
                stripe.append(p+q.normalized()*.246)
            m.cord(stripe,.024,PAPER)
        m.oval(p+Vector3(.091,.225,0.),Vector3.ONE*.039,PAPER)
var kit
var view
var light
var cone
var flash
var rays=[]
var paws=[]
var strip=[]
var trash
var slur=[]
var specks=[]
var glow
var bar
var developed
func build(k,s):
    kit=k
    view=k.view
    var m=Clay.new()
    _bar(m,Vector2(0.,Game.GATE),Vector2(1.,0.),3.91,.6)
    for x in ([.0] if s.level==52 else Game.POSTS):_bar(m,Vector2(x,Game.NORTH),Vector2(0.,1.),1.887 if s.level==52 else 3.03,.672)
    var rail=1.1 if s.level==52 else Game.RAIL
    var a=Vector3(Game.MIN_X-.34,.068,rail)
    var b=Vector3(Game.MAX_X+.34,.068,rail)
    var amount=int(ceil((b.x-a.x)/.511))
    for i in amount:
        var p=a.lerp(b,(float(i)+.5)/amount)
        m.box(p,Vector3(.168,.087,1.067),BROWN,.019)
        m.box(p+Vector3.UP*.049,Vector3(.16,.016,.884),WOOD)
    for j in [-1.,1.]:
        var shift=Vector3(0.,.107,j*.417)
        m.rod(a+shift,b+shift,.076,INK)
        m.rod(a+shift+Vector3.UP*.068,b+shift+Vector3.UP*.068,.032,SAGE)
        var p=a if j<0. else b
        m.box(p+Vector3.UP*.151,Vector3(.19,.316,1.213),BLOOD,.039)
        m.box(p+Vector3.UP*.303,Vector3(.234,.044,1.224),RED,.024)
    k._batch(k,m)
    for i in 9:
        var paw=Clay.new()
        paw.oval(Vector3.ZERO,Vector3(.104,.018,.089),WOOD)
        for j in 3:
            var u=Vector3(.077*(j-1),.0,.12-.033*absf(j-1.))
            paw.oval(u,Vector3(.034,.016,.044),BROWN)
        paws.append(k._batch(k,paw))
    glow=k._node(k)
    var hood=Clay.new()
    hood.box(Vector3(0.,.0,.0),Vector3(1.126,.163,.281),INK,.023)
    for i in 5:
        var lamp=Vector3((i-2.)*.213,.093,.04)
        strip.append(k._box(glow,lamp,Vector3(.16,.068,.172),CANARY,true))
    k._batch(glow,hood)
    flash=view._light(k,Vector3.ZERO,PAPER,.0,5.)
    cone=ShaderMaterial.new()
    cone.shader=preload("res://negative.gdshader")
    light=MeshInstance3D.new()
    var plane=PlaneMesh.new()
    plane.size=Vector2(3.97,9.3)
    light.mesh=plane
    light.material_override=cone
    light.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    k.add_child(light)
    for i in 11:rays.append(k._box(k,Vector3.ZERO,Vector3.ONE,PAPER,true))
    for j in 14:
        var mote=Clay.new()
        mote.oval(Vector3.ZERO,Vector3.ONE*.054,PAPER,Vector3.ZERO,.81,6)
        specks.append(k._batch(k,mote))
    var black=Clay.new()
    black.box(Vector3.ZERO,Vector3(1.078,.044,.695),INK,.014)
    black.box(Vector3(0.,.023,0.),Vector3(.989,.022,.424),Color("744438"))
    for x in [-.411,-.218,-.016,.185,.39]:
        for z in [-.285,.285]:black.box(Vector3(x,.041,z),Vector3(.071,.022,.061),PAPER)
    for i in 6:
        black.box(Vector3(0.,.043,(i-3)*.062),Vector3(.58+.3*cos(i*6.13),.029,.041),WOOD if i%2 else CANARY)
    trash=k._batch(k,black)
    for i in 3:slur.append(k._box(k,Vector3.ZERO,Vector3.ONE,PAPER,true))

func _bar(m,p,d,span,h):
    var cross=Vector2(d.y,-d.x)
    for j in [-1.,1.]:
        var pt=view.pos(p+d*span*.49*j)
        m.box(pt,Vector3(.241,.136,.231),INK,.032)
        m.rod(pt,pt+Vector3.UP*(h+.28),.069,RED)
        m.oval(pt+Vector3.UP*(h+.281),Vector3.ONE*.089,CANARY)
        var side=view.pos(cross)
        m.rod(pt-side*.365+Vector3.UP*.098,pt+side*.365+Vector3.UP*.098,.064,RED)
    for i in 11:
        var pt=view.pos(p+d*span*(i/11.-.5),h)
        m.rod(pt,pt+view.pos(d)*span*.092,.077,PAPER if i%2==0 else RED,-1.,10)
    for i in 4:
        var p0=view.pos(p+d*span*(i*.239-.423),h-.066)
        var p1=p0+view.pos(d)*.378
        var p2=(p0+p1)*.5-Vector3.UP*.294
        var normal=view.pos(cross)
        m.face([p0,p1,p2],CANARY if i%2 else INK,normal)
        m.face([p0,p1,p2],CANARY if i%2 else INK,-normal)

func refresh(f,t):
    var st=f.show
    var dog=view.props.hound
    var cam=view.props.camera
    var q=f.items.hound
    var lens=cam.transform*River.LENS
    var age=f.tick-st.shot
    var bad=f.tick-st.blank
    var sample=1.-smoothstep(1.,13.,minf(bad,age))
    view.river_life.hound(dog,f.tick,clampf(st.vel.length()/6.3,0.,1.),st.jump,st.look,st.runs)
    if st.mouth:
        view.cast.shadow(view.props.ball,false)
        view.props.ball.position=dog.transform*River.TONGUE+Vector3.DOWN*.266
        view.props.ball.scale=Vector3.ONE*.793
    else:view.props.ball.scale=Vector3.ONE
    view.river_life.camera_cart(cam,f.tick)
    cam.rotation.x=sin(.547*float(mini(bad,age)))*sample*.139
    cam.position.y=.156
    var head=st.viewer
    if head>=0:
        var body=view.burglars[head]
        body.trunk.rotation.x=-.213
        body.pivot.rotation.y=PI
        for j in 2:
            body.arms[j].rotation.x=-1.592
            body.arms[j].rotation.z=(1.-2.*j)*.22
    glow.position=cam.position+Vector3(0.,1.711,.33)
    for i in 5:
        var up=st.exposure*5.>=i+.48
        kit._tint(strip[i],AQUA if up else RED if bad<27 else BROWN,up or bad<27)
    flash.light_energy=7.*sample
    flash.position=dog.position+Vector3.UP*1.84
    light.position=Vector3(lens.x,.044,lens.z-4.65)
    cone.set_shader_parameter("exposed",st.exposure)
    cone.set_shader_parameter("flash",sample)
    cone.set_shader_parameter("end",smoothstep(5.,34.,age) if st.cleared else 0.)
    cone.set_shader_parameter("t",t)
    cone.set_shader_parameter("error",1.-smoothstep(.0,34.,bad))
    var before=st.snap if age<bad else st.plate
    for i in rays.size():
        var ray=rays[i]
        ray.visible=sample>.005
        if not ray.visible:continue
        var a=2.39*i
        var dir=Vector3(cos(a),sin(a)*.737,-sin(a)*.61)
        var p=view.pos(before,st.over+.77 if age<bad else 1.12)
        view._line(ray,p+dir*(1.47-.36*sample),p+dir*(2.08-.594*sample),.058*sample)
    for i in paws.size():
        var obj=paws[i]
        obj.visible=i<st.mud.size()
        if not obj.visible:continue
        var pt=st.mud[i]
        obj.position=Vector3(pt.x,.051,pt.z)+Vector3(cos(pt.y),0.,-sin(pt.y))*(1.-2.*(i%2))*.137
        obj.rotation.y=pt.y
        obj.scale=Vector3.ONE*(.458+.057*i)
    for i in specks.size():
        var item=specks[i]
        var v=fposmod(i*.783+t*1.563,1.)
        var amount=sin(PI*v)
        item.visible=st.jump<.245 and st.vel.length()>.75
        item.position=view.pos(q.p-q.vel*.244*v,.092+.41*amount)+Vector3(.227*sin(i*4.52),.0,.361*cos(i*3.67))
        item.scale=Vector3.ONE*(.16+amount*.76)
    trash.visible=bad<75
    if trash.visible:
        var u=clampf(bad/29.,0.,1.)
        trash.position=cam.position+Vector3(1.81*u,.793+sin(PI*u)*.73-.87*u,.705*u)
        trash.rotation=Vector3(.37*sin(u*PI),u*2.99,TAU*u)
        trash.scale=Vector3.ONE*maxf(.005,1.-smoothstep(47.,74.,bad))
    if f.items.loot.air>0:
        view.props.loot.rotation.z=.067*sin(.33*f.tick)
        view.props.loot.rotation.y=.339*sin(.145*f.tick)
    if f.items.loot.fixed and not f.items.loot.hidden:
        var u=smoothstep(54.,77.,age)
        view.props.loot.position=cam.position+Vector3(-.17-.77*u,.739,.17+.32*u)
        view.props.loot.rotation.x=.397
        view.cast.shadow(view.props.loot,false)
    for i in 3:
        var striplet=slur[i]
        striplet.visible=bad<17
        if striplet.visible:
            var v=bad/17.
            var p=view.pos(st.plate,1.317+.183*i)+Vector3(-.46*v,.0,.0)
            view._line(striplet,p,p+Vector3(.71+(1.-v)*1.92,0.,0.),.093*(1.-v))
