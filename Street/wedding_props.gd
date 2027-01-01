extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const Party=preload("res://wedding.gd")
const Cloth=preload("res://cloth_runner.gdshader")
const BONE=Color("fff1c4")
const BLUSH=Color("ffb994")
const INK=Color("33203a")
const BOOT=Color("702039")
const RED=Color("dc1d46")
const BAND=Color("ffab1f")
const GOLD=Color("ffcf59")
const IVY=Color("127877")
const MINT=Color("4de5ca")
const BERRY=Color("ff3766")
const WINE=Color("90252d")
const WICKER=Color("b16439")
const SYRUP=Color("ea4122")
const MELON=Color("ff8b26")
const PI2=PI*.5
var view
var kit
var fabric=[]
var cards=[]
var fringes=[]
var layer
var drops=[]
var spoons=[]
var twinkle=[]
var gravy=[]
var jewels=[]
var flecks=[]
var turn
func build(k,s):
    view=k.view
    kit=k
    var m=Clay.new()
    _table(m,Party.HORIZONTAL,false)
    _table(m,Party.VERTICAL,true)
    for i in Party.M+Party.N:_stand(i)
    for i in 3:
        var parent=k._node(k)
        var c=Clay.new()
        var hue=IVY if i==0 else RED
        c.box(Vector3(0.,-.09,0.),Vector3(1.03,.45,.143),hue,.048)
        c.box(Vector3(0.,-.241,.073),Vector3(1.03,.042,.028),BONE,.011)
        c.rod(Vector3(-.591,.106,.081),Vector3(.591,.106,.081),.059,WICKER)
        for j in 9:
            var u=(j-4.)*.12
            c.rod(Vector3(u,-.269,.01),Vector3(u,-.481,.081),.026,GOLD,.013)
            c.oval(Vector3(u,-.491,.089),Vector3(.04,.057,.04),BAND)
        for side in [-1.,1.]:c.oval(Vector3(side*.575,.115,.08),Vector3.ONE*.092,GOLD)
        k._batch(parent,c)
        fringes.append(parent)
    for i in 10:
        var x=-5.51+i*1.18
        if absf(x-Party.X)<.99 or absf(x-Party.WHIP.x)<1.:continue
        var p=Vector3(x,.938,Party.Y+.605)
        m.rod(p,p+Vector3.UP*.037,.162,GOLD)
        m.rod(p+Vector3.UP*.044,p+Vector3.UP*.229,.032,BOOT)
        m.rod(p+Vector3.UP*.194,p+Vector3.UP*.365,.064,BLUSH,.145)
        m.rod(p+Vector3.UP*.363,p+Vector3.UP*.414,.145,WINE,.13)
    var p=view.pos(Party.POT,.926)
    m.rod(p,p+Vector3.UP*.388,.43,WICKER,.616,24)
    m.rod(p+Vector3.UP*.309,p+Vector3.UP*.435,.613,BAND,.601,24)
    m.rod(p+Vector3.UP*.434,p+Vector3.UP*.443,.567,SYRUP,-1.,22)
    for i in 5:
        var q=p+Vector3(cos(i*2.334)*.347,.442,sin(i*2.334)*.318)
        m.oval(q,Vector3(.085,.081,.096),[IVY,BLUSH,BAND,Color("ffec63")][i%4])
    var handle=p+Vector3(-.373,.446,.007)
    m.rod(handle,handle+Vector3(-.331,.53,-.243),.05,BONE)
    k._batch(k,m)
    layer=k._node(k)
    var cake=Clay.new()
    for i in 2:
        var r=.338-i*.13
        var y=i*.295
        cake.rod(Vector3.UP*y,Vector3.UP*(y+.254),r,BONE,-1.,20)
        cake.rod(Vector3.UP*(y+.054),Vector3.UP*(y+.127),r+.012,BERRY,-1.,20)
        cake.rod(Vector3.UP*(y+.249),Vector3.UP*(y+.299),r+.006,Color("fff8dc"),-1.,20)
        for j in 8:
            var a=j*PI*.25
            cake.oval(Vector3(cos(a)*r,y+.253,sin(a)*r),Vector3.ONE*.075,Color("fff6db"))
    for x in [-.088,.088]:
        cake.oval(Vector3(x,.641,.0),Vector3(.104,.134,.096),RED,Vector3(.1,x,.319*signf(x)))
        cake.oval(Vector3(x,.764,-.043),Vector3(.053,.058,.092),IVY)
    k._batch(layer,cake)
    for i in 11:
        var q=Clay.new()
        q.oval(Vector3.ZERO,Vector3(.11,.126,.101),SYRUP if i%2 else MELON)
        drops.append(k._batch(k,q))
        gravy.append(k._batch(k,q))
        twinkle.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD,true))
    for i in 6:
        var m2=Clay.new()
        m2.oval(Vector3.ZERO,Vector3.ONE*.069,BONE)
        flecks.append(k._batch(k,m2))

func _table(m,r,vertical):
    var p=view.pos(r.get_center())
    var size=Vector3(r.size.x,.093,r.size.y)
    if not vertical:
        m.box(p+Vector3.UP*.811,size,BOOT,.051)
        m.box(p+Vector3.UP*.854,size*.993,BONE,.036)
    else:
        for side in [-1.,1.]:
            var top=Party.Y+.804 if side>0 else r.position.y
            var bottom=r.end.y if side>0 else Party.Y-.811
            var v=Vector3(Party.X,.818,(top+bottom)*.5)
            m.box(v,Vector3(1.665,.093,bottom-top),BOOT,.025)
            m.box(v+Vector3.UP*.042,Vector3(1.645,.093,bottom-top),BONE,.024)
    var length=r.size.y if vertical else r.size.x
    var count=roundi(length/.636)
    for i in count:
        var along=(i+.5)*length/count-length*.5
        var delta=Vector3(0.,0.,along) if vertical else Vector3(along,0.,0.)
        for signum in [-1.,1.]:
            var c=p+delta+(Vector3(signum*.719,0.,0.) if vertical else Vector3(0.,0.,signum*.715))
            if vertical and absf(Party.Y-c.z)<.688 or not vertical and absf(Party.X-c.x)<.769:continue
            if i%3==0:m.rod(c+Vector3.UP*.02,c+Vector3.UP*.796,.092,BOOT)
            var roll=Vector3(.143,.48,.398) if vertical else Vector3(.387,.47,.136)
            m.oval(c+Vector3.UP*.68,roll,BONE,Vector3.ZERO,.63,10)
            m.oval(c+Vector3.UP*.51,roll*Vector3(1.02,.786,1.02),RED if i%2 else BLUSH,Vector3.ZERO,.732,10)
    var runner=MeshInstance3D.new()
    var surface=PlaneMesh.new()
    surface.size=Vector2(1.073,length)
    surface.subdivide_depth=59
    surface.subdivide_width=7
    runner.mesh=surface
    var mat=ShaderMaterial.new()
    mat.shader=Cloth
    mat.set_shader_parameter("ink",IVY if vertical else RED)
    mat.set_shader_parameter("cream",BONE)
    mat.set_shader_parameter("length_m",length)
    runner.material_override=mat
    kit.add_child(runner)
    runner.position=p+Vector3.UP*(.953 if vertical else .927)
    runner.rotation.y=0. if vertical else PI2
    fabric.append(mat)

func _stand(i):
    var vertical=i>=Party.M
    var m=Clay.new()
    var red=IVY if vertical else BOOT
    var color=MINT if vertical else GOLD
    m.box(Vector3(0.,.398,.0),Vector3(.143,.791,.409),red,.033)
    m.box(Vector3(0.,.423,.0),Vector3(.159,.671,.357),BONE,.02)
    m.box(Vector3(0.,.422,.0),Vector3(.173,.591,.314),color,.02)
    for s in [-1.,1.]:
        m.box(Vector3(s*.055,.441,.0),Vector3(.091,.431,.248),red,.015)
        m.oval(Vector3(s*.103,.447,-.009),Vector3(.009,.102,.085),BONE)
        m.box(Vector3(0.,.082,s*.214),Vector3(.148,.122,.025),GOLD)
    m.rod(Vector3(0.,.046,-.242),Vector3(0.,.046,.242),.057,BAND)
    m.oval(Vector3(.0,.789,.0),Vector3(.091,.042,.196),GOLD)
    var root=kit._node(kit,view.pos(Party.place(i),.958 if vertical else .929))
    var piece=kit._batch(root,m)
    root.rotation.y=PI2 if vertical else 0.
    cards.append(piece)

func refresh(f,t):
    var st=f.show
    var tick=f.tick
    var o=f.items.loot
    var dish=view.props.loot
    for j in 2:
        var mat=fabric[j]
        var v=st.runners[0] if j else st.runners[2]-st.runners[1]
        if j and st.crest>=0 and tick>st.crest:v+=clampf(float(tick-st.crest)/40.,.0,1.)*st.run_dir*2.68
        mat.set_shader_parameter("roll",v)
        mat.set_shader_parameter("speed",st.roller[0] if j else maxf(st.roller[1],st.roller[2]))
        mat.set_shader_parameter("exchange",o.p.y if j and absf(o.p.x-Party.X)<1. and st.stage==1 else o.p.x if not j and absf(o.p.y-Party.Y)<.6 and st.stage==1 else 22.)
        mat.set_shader_parameter("phase",t)
    var touch=Party.tilt(f,f.actors.back())
    for i in cards.size():
        var age=tick-st.time[i]
        var fall=smoothstep(.0,8.,age)*(1.-smoothstep(186.,199.,age) if st.stage<2 else 1.)
        cards[i].rotation.z=st.falling[i]*(1.49*fall+.067*sin(age*.691)*exp(-maxf(0.,age-8.)*.125))
        if i==touch[0]:cards[i].rotation.z=touch[1]*(.241+.046*sin(13.*t))
        cards[i].rotation.y=-.227+.23*fall
    for i in 3:
        var node=fringes[i]
        var axis=Party.AXES[i]
        var pos=view.pos(Party.CORNERS[i],.684)
        var id=st.holding[i]
        node.rotation.y=atan2(axis.x,axis.y)
        if id>=0:
            var hand=view.burglars[id]
            hand.trunk.rotation.x-=.24
            hand.pivot.rotation.y=node.rotation.y+PI
            for arm in hand.arms:arm.rotation.x=-1.472
            pos=hand.position-view.pos(axis*.437)+Vector3.UP*.741
        node.position=pos
        node.rotation.x=st.roller[i]*.466+.019*sin(t*10.+i)
    var roll=tick-st.free
    var lift=sin(.391*roll)*exp(-.099*roll)
    layer.position=view.pos(Party.WHIP,1.247-smoothstep(.0,7.,roll)*.298+lift*.339)
    layer.rotation.z=.298*lift
    var smear=st.stage==1 or o.air and tick-st.edge<34
    if st.stage<2:
        view.cast.shadow(dish,false)
        dish.position.y=.962+(.14 if st.stage==1 else .0)
    if smear:
        dish.rotation.z=.166*sin(t*24.)
        dish.rotation.x=.238*cos(t*17.)
        dish.rotation.y=st.spin+(tick-st.edge)*.25 if st.stage==2 else st.spin
    if Party.flat(f.items.napkin.p) and f.items.napkin.owner<0:view.cast.shadow(view.props.napkin,false)
    for i in drops.size():
        var q=drops[i]
        var age=tick-st.sauce
        q.visible=age<42
        var u=clampf(age/42.,0.,1.)
        var d=Vector3(sin(i*4.71),0.,cos(i*4.71))
        if q.visible:
            q.position=view.pos(st.spark,1.426)+d*u*(1.25+.347*cos(i)) + Vector3.UP*(sin(PI*u)*1.168-u*1.45)
            q.scale=Vector3.ONE*maxf(.001,1.-u)
        var g=gravy[i]
        g.visible=st.goo
        if g.visible:
            g.position=dish.transform*(d*.413+Vector3.UP*.225)
            g.scale=Vector3(.99,1.14+.32*cos(18.*t+i),.73)
        var k=twinkle[i]
        var since=tick-maxi(st.washed,st.edge)
        k.visible=since<19
        if k.visible:
            var p=dish.position+d*(.4+since*.039)+Vector3.UP*.311
            view._line(k,p,p+d*.271,.071*(1.-since/20.))
    for i in flecks.size():
        var v=fposmod(i*.372+t*.88,1.)
        var p=view.pos(Party.POT,1.241+.824*v)
        flecks[i].position=p+Vector3(.367*sin(i*2.348),0.,.237*cos(t*4.37+i))
        flecks[i].scale=Vector3.ONE*maxf(.001,.808*sin(v*PI))
