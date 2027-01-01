extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const Game=preload("res://laundry.gd")
const SILK=preload("res://sling.gdshader")
const PALM=preload("res://cast_river_life.gd").PALM
const INK=Color("311d38")
const BAMBOO=Color("d98638")
const GOLD=Color("ffc74b")
const LEMON=Color("ffeea3")
const RED=Color("cd283d")
const GLAZE=Color("fff2e2")
const TEAL=Color("008d88")
const SKY=Color("4bd8d6")
var kit
var view
var linen
var fabric
var trolley
var tray
var handles=[]
var hinges=[]
var pieces=[]
var wisps=[]
var wheels=[]
var threads=[]
var shadow
func build(k,_s):
    kit=k
    view=k.view
    fabric=ShaderMaterial.new()
    fabric.shader=SILK
    linen=MeshInstance3D.new()
    k.add_child(linen)
    var plane=PlaneMesh.new()
    plane.size=Vector2.ONE
    plane.subdivide_width=35
    plane.subdivide_depth=21
    linen.mesh=plane
    linen.material_override=fabric
    linen.custom_aabb=AABB(Vector3(-5.,-.13,-1.9),Vector3(10.,1.83,3.8))
    var m=Clay.new()
    for i in 3:
        var x=-.81 if i==0 else 6.48 if i==1 else Game.BREAK
        var p=Vector3(x,0.,Game.RAIL-.72)
        if i==2:
            m.box(p+Vector3.UP*.184,Vector3(.154,.374,.46),RED,.039)
            m.box(p+Vector3.UP*.34,Vector3(.21,.12,.566),GOLD,.04)
        else:
            m.rod(p,p+Vector3.UP*.244,.167,BAMBOO)
            m.oval(p+Vector3.UP*.247,Vector3.ONE*.153,LEMON)
    for z in [-.536,.53]:
        var a=Vector3(-.81,.032,Game.RAIL+z)
        m.box(a+Vector3.RIGHT*3.65,Vector3(7.57,.086,.132),INK,.02)
        m.box(a+Vector3(.0,.048,0.)+Vector3.RIGHT*3.65,Vector3(7.57,.042,.077),BAMBOO,.016)
    for i in 17:
        var p=Vector3(-.66+i*.44,.032,Game.RAIL)
        m.box(p,Vector3(.133,.068,1.281),BAMBOO,.019)
    var rack_pos=view.pos(Game.BENCH.get_center())
    for signum in [-1.,1.]:
        for side in [-1.,1.]:
            var foot=rack_pos+Vector3(signum*1.937,.016,side*.25)
            m.rod(foot,foot+Vector3.UP*.646,.067,TEAL)
            m.rod(foot,foot+Vector3.UP*.113,.086,INK)
    m.box(rack_pos+Vector3.UP*.601,Vector3(4.13,.152,.714),BAMBOO,.05)
    m.box(rack_pos+Vector3.UP*.693,Vector3(4.17,.06,.718),GOLD,.023)
    for j in 4:
        var x=rack_pos+Vector3((j-1.5)*1.032,0.,0.)
        var col=[TEAL,RED,GLAZE,SKY][j]
        m.box(x+Vector3(0.,.738,.027),Vector3(.894,.091,.754),col,.034)
        m.box(x+Vector3(0.,.523,.371),Vector3(.894,.44,.078),col,.031)
        m.box(x+Vector3(0.,.365,.417),Vector3(.892,.044,.031),LEMON,.01)
        for side in [-1.,1.]:
            m.box(x+Vector3(side*.322,.793,0.),Vector3(.053,.013,.728),LEMON)
        if j in [0,3]:
            m.rod(x+Vector3(-.34,.903,.127),x+Vector3(.34,.903,.127),.137,GLAZE)
            m.rod(x+Vector3(-.041,.903,.127),x+Vector3(.041,.903,.127),.146,TEAL)
    k._batch(k,m)
    trolley=k._node(k)
    var rack=Clay.new()
    rack.box(Vector3(0.,.329,0.),Vector3(1.87,.229,1.31),INK,.055)
    rack.box(Vector3(0.,.437,0.),Vector3(1.9,.121,1.37),TEAL,.043)
    for i in [-1.,1.]:
        for j in [-1.,1.]:
            var p=Vector3(i*.712,.22,j*.544)
            var wheel=Clay.new()
            wheel.rod(Vector3.BACK*(-.101),Vector3.BACK*.112,.206,INK)
            wheel.rod(Vector3.BACK*.112,Vector3.BACK*.128,.143,GOLD)
            wheel.box(Vector3(.071,.013,.144),Vector3(.13,.042,.036),INK,.01)
            var w=k._batch(trolley,wheel)
            w.position=p
            wheels.append(w)
            p=Vector3(i*.827,.48,j*.581)
            rack.rod(p,p+Vector3.UP*1.073,.064,GOLD)
            rack.oval(p+Vector3.UP*1.069,Vector3.ONE*.084,LEMON)
        for j in 3:
            var p=Vector3(0.,.631+j*.33,i*.49)
            rack.box(p,Vector3(1.49,.25,.35),[GLAZE,RED,SKY][j],.056)
        var rail=Vector3(i*.923,.76,0.)
        rack.rod(rail,rail+Vector3(i*.16,.27,.472),.043,TEAL)
        rack.rod(rail+Vector3(i*.16,.27,.472),rail+Vector3(i*.16,.27,-.472),.061,TEAL)
    k._batch(trolley,rack)
    var rim=Clay.new()
    rim.box(Vector3(0.,-.063,0.),Vector3(1.83,.13,1.349),TEAL,.045)
    rim.box(Vector3(0.,.014,0.),Vector3(1.716,.069,1.25),GLAZE,.03)
    for x in [-.82,.82]:rim.box(Vector3(x,.064,0.),Vector3(.094,.101,1.31),RED,.016)
    tray=k._batch(trolley,rim)
    tray.position.y=1.589
    var rod=Clay.new()
    rod.rod(Vector3(0.,0.,-.882),Vector3(0.,0.,.882),.061,BAMBOO)
    for z in [-.86,-.61,-.31,.31,.61,.86]:
        rod.rod(Vector3(0,0,z-.028),Vector3(0,0,z+.028),.087,GOLD)
    rod.rod(Vector3.ZERO,Vector3(0.,.0,.216),.087,INK)
    rod.loop(Vector3.ZERO,.212,.061,GOLD,Vector3.ZERO,20)
    for i in 2:
        handles.append(k._batch(k,rod))
    var chip=Clay.new()
    chip.oval(Vector3.ZERO,Vector3(.141,.078,.103),GLAZE,Vector3.ZERO,.49,5)
    chip.oval(Vector3(.05,.056,.04),Vector3(.086,.041,.061),TEAL,Vector3.ZERO,.55,5)
    for i in 18:pieces.append(k._batch(k,chip))
    for i in 7:threads.append(k._box(k,Vector3.ZERO,Vector3.ONE,LEMON,true))
    shadow=k._cyl(k,Vector3.ZERO,.417,.009,Color("ac7352"))

func refresh(f,t):
    var st=f.show
    var tick=f.tick
    var v=st.ends[0].direction_to(st.ends[1])
    var angle=atan2(-v.y,v.x)
    var recoil=maxf(0.,float(tick-st.swish))
    var tension=sin(.344*recoil)*exp(-.089*recoil)
    var h=[.058,.058]
    var points=[]
    for i in 2:
        var id=st.pair[i]
        var side=1. if i==0 else -1.
        var p=view.pos(st.ends[i])
        if id>=0:
            var a=f.actors[id]
            var body=view.burglars[id]
            p=body.position+view.pos(v*side*.584)
            h[i]=.84+.056*cos(a.step*8.)-.12*tension-.166*st.stretch
            p.y=h[i]
            body.trunk.rotation.x=.117+st.sag*.352
            body.pivot.rotation.y=atan2(v.x*side,v.y*side)
            body.mask.rotation.x=.21 if st.stage!=Game.FALL else -.21
            body.mask.rotation.y=-side*.158
            for j in 2:
                var arm=body.arms[j]
                var to=p+view.pos(Vector2(v.y,-v.x)*side*(j*2.-1.)*.329)
                var delta=body.trunk.to_local(view.to_global(to))-arm.position
                if delta.length_squared()>.001:
                    arm.quaternion=Quaternion(PALM.normalized(),delta.normalized())
        else:p.y=h[i]
        var pole=handles[i]
        pole.position=p
        pole.rotation.y=angle
        points.append(p)
    linen.rotation.y=angle
    linen.position=view.pos(Vector2((points[0].x+points[1].x)*.5,(points[0].z+points[1].z)*.5))
    var width=(points[1]-points[0]).dot(view.pos(v))
    fabric.set_shader_parameter("reach",maxf(.112,width))
    fabric.set_shader_parameter("left",h[0])
    fabric.set_shader_parameter("right",h[1])
    fabric.set_shader_parameter("t",t)
    fabric.set_shader_parameter("dent",tension*.254)
    fabric.set_shader_parameter("sag",st.sag+.432 if st.tray==1 else st.sag)
    fabric.set_shader_parameter("loose",1. if st.tray==1 else .0)
    fabric.set_shader_parameter("flutter",clampf(st.into.length()*.014,0.,.081))
    fabric.set_shader_parameter("taut",st.stretch)
    var loot=view.props.loot
    var o=f.items.loot
    var p=view.props.pillow
    if st.pillow==0:p.rotation.z=sin(t*7.+.33)*.383
    trolley.position=Vector3(st.cabin,.011,Game.RAIL)
    var push=exp(-.088*(tick-st.kicked))*sin(.516*(tick-st.kicked))
    var contact=exp(-.088*maxf(0.,tick-st.fall))*sin(.516*(tick-st.fall))
    trolley.rotation.z=.11*push+.13*contact
    tray.rotation.x=smoothstep(-1.,19.,tick-st.fall)*.87 if st.stage!=Game.BASKET else st.v*1.71
    for wheel in wheels:wheel.rotation.z=-st.cabin*4.873
    if st.stage==Game.BASKET:
        view.cast.shadow(loot,false)
        loot.rotation.z=.087*push+.039*sin(t*5.84)*st.v*14.
        loot.position.y+=.035*sin(t*26.)*st.v*11.
    elif st.stage==Game.FALL:
        var u=(tick-st.fall)/float(Game.DROP)
        loot.rotation.z=-u*TAU
        loot.rotation.x=.271*sin(u*PI)
        view.cast.shadow(loot,false)
    elif st.stage==Game.SLING:
        loot.position.y+=.067
        loot.rotation.z=-.57*st.slide+.067*sin(15.*t)
        view.cast.shadow(loot,false)
    shadow.visible=st.stage==Game.FALL or o.air>0
    shadow.position=view.pos(o.p,.074)
    shadow.scale=Vector3.ONE*maxf(.51,1.-.16*o.height)
    for i in pieces.size():
        var q=pieces[i]
        var dt=tick-st.crash
        q.visible=dt<87
        if not q.visible:continue
        var u=clampf(dt/34.,0.,1.)
        var r=Vector2.from_angle(i*4.27)*(.58+.877*absf(sin(i*3.08)))
        q.position=view.pos(st.scatter+r*(1.-pow(1.-u,2.)),.11+absf(sin(PI*2.52*u))*(1.62-u*1.6))
        q.rotation=Vector3(i,u*i,2.*u)
        q.scale=Vector3.ONE*maxf(.016,1.-smoothstep(53.,86.,dt))
    var dt=tick-st.launch
    for i in threads.size():
        var node=threads[i]
        node.visible=dt>0. and dt<=16
        if node.visible:
            var angle2=i*2.396
            var u=dt/16.
            var centre=view.pos(st.middle,.642)
            var dir=Vector3(cos(angle2),.36*sin(angle2),sin(angle2))
            view._line(node,centre+dir*(.49+.79*u),centre+dir*(.91+.54*u),.051)
