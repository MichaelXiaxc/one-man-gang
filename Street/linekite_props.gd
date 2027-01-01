extends RefCounted
const Bay=preload("res://linekite.gd")
const Gale=preload("res://cast_gale.gd")
const Clay=preload("res://cast_mesh.gd")
const ICE=Color("b5f1ef")
const IRON=Color("485977")
const NAVY=Color("1b2335")
const COIL=Color("804324")
const SEA=Color("167171")
const AQUA=Color("26eac8")
const SILK=Color("ffe7ae")
const GOLD=Color("f79927")
const FIRE=Color("ffde58")
const RED=Color("ef3243")
const PUNCH=Color("c91846")
const HIGH=.888
var view
var line
var marks=[]
var casting
var hanger
var yarn=[]
var wing
var shade
var tail
var clamps=[]
var wheels=[]
var steel
var fringe=[]
var sail
var mult
var wire_pieces=0

func _pile(k,m):
    for post in Bay.POSTS:
        var p=view.pos(post,HIGH)
        for d in [-1,1]:
            var rim=p+Vector3.UP*.339*d
            m.loop(rim,1.071,.057,COIL,Vector3.ZERO,28)
            m.loop(rim+Vector3.UP*.054,1.089,.031,GOLD,Vector3.ZERO,28)
        for j in 16:
            var h=Vector3(cos(TAU*j/16.),.0,sin(TAU*j/16.))
            m.rod(p+h*1.032-Vector3.UP*.267,p+h*1.032+Vector3.UP*.255,.054,IRON if j%2 else SEA)
            m.rod(p+h*1.032-Vector3.UP*.224,p+h*1.032-Vector3.UP*.157,.056,ICE)
        var c=Clay.new()
        for j in 4:
            var a=Vector3(cos(TAU*j/4.),.0,sin(TAU*j/4.))
            c.oval(a*1.048,Vector3(.102,.048,.102),FIRE)
        var wheel=k._batch(k,c)
        wheel.position=p+Vector3.UP*.311
        wheels.append(wheel)
func _post(k):
    casting=k._node(k)
    var m=Clay.new()
    for side in [-1,1]:
        var h=Vector3(.361*side,.169,.0)
        m.rod(h-Vector3.BACK*.373,h+Vector3.BACK*.373,.137,NAVY,.137,12)
        for j in [-1,1]:m.rod(h+Vector3(.0,.0,j*.184),h+Vector3(.0,.0,j*.247),.148,IRON,.148,12)
    m.box(Vector3.UP*.241,Vector3(1.11,.132,.713),SEA,.043)
    m.rod(Vector3.UP*.272,Vector3.UP*.809,.124,COIL,.111)
    m.loop(Vector3.UP*.394,.133,.046,AQUA)
    m.loop(Vector3.UP*.729,.133,.046,GOLD)
    m.rod(Vector3(-.588,.64,.112),Vector3(.588,.64,.112),.063,GOLD)
    m.rod(Vector3(-.287,.64,.112),Vector3(.287,.64,.112),.077,RED)
    for j in [-1,1]:
        var q=Vector3(.141*j,.859,.0)
        m.loop(q,.199,.044,GOLD,Vector3(.0,.0,PI*.5))
        m.rod(q,q+Vector3(.086*j,.0,.0),.055,SEA)
    m.rod(Vector3(-.133,.879,.0),Vector3(.133,.879,.0),.161,IRON)
    k._batch(casting,m)
    var knot=Clay.new()
    knot.rod(Vector3.DOWN*.099,Vector3.UP*.088,.152,RED,.13,12)
    knot.loop(Vector3.ZERO,.133,.035,FIRE)
    for j in 2:
        var a=Vector3(.121*(j*2-1),.016,.0)
        knot.rod(a,a+Vector3(.248*(j*2-1),-.43,-.216),.063,PUNCH,.117)
    tail=k._batch(k,knot)

func _thread(k):
    mult=MultiMesh.new()
    mult.transform_format=MultiMesh.TRANSFORM_3D
    mult.use_colors=true
    mult.mesh=BoxMesh.new()
    mult.instance_count=608
    var ins=MultiMeshInstance3D.new()
    ins.multimesh=mult
    ins.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo=true
    mat.vertex_color_is_srgb=true
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    ins.material_override=mat
    k.add_child(ins)
    var cloth=Clay.new()
    cloth.loop(Vector3.ZERO,.054,.023,RED,Vector3(0.,0.,PI*.5),9)
    var a=Vector3(-.147,-.209,.233)
    var b=Vector3(.142,-.157,.21)
    cloth.face([Vector3.ZERO,a,b],RED,Vector3.UP)
    cloth.face([Vector3.ZERO,b,a],PUNCH,Vector3.DOWN)
    cloth.rod(Vector3.LEFT*.071,Vector3.RIGHT*.071,.061,FIRE)
    for j in 15:fringe.append(k._batch(k,cloth))

func _part(a,b,size,c):
    if wire_pieces>=mult.instance_count:return
    var x=b-a
    var z=x.cross(Vector3.UP).normalized()
    if z.length()<.4:z=Vector3.RIGHT
    var y=z.cross(x).normalized()
    mult.set_instance_transform(wire_pieces,Transform3D(Basis(x,y*size,z*size),(a+b)*.5))
    mult.set_instance_color(wire_pieces,c)
    wire_pieces+=1

func _draw(a,b,color):
    _part(a-Vector3(0.,.036,.0),b-Vector3(0.,.036,.0),.084,NAVY)
    _part(a,b,.051,color)
func build(k,_s):
    view=k.view
    var m=Clay.new()
    _pile(k,m)
    k._batch(k,m)
    _post(k)
    _thread(k)
    wing=view.cast.prop("kite")
    k.add_child(wing)
    view.cast.shadow(wing,false)
    shade=k._cyl(k,Vector3.ZERO,.716,.019,Color("2d344f"))
    sail=k._node(k)
    var flag=Clay.new()
    for side in [-1.,1.]:
        flag.rod(Vector3.ZERO,Vector3(.027*side,.0,.44),.047,PUNCH,.034)
        flag.rod(Vector3(.027*side,.0,.41),Vector3(.296*side,.0,.834),.031,GOLD,.077)
    for j in 5:yarn.append(k._batch(sail,flag))

func _tether(f,t):
    var st=f.show
    var points=st.string
    var run=.0
    var pass_id=0
    var first=f.items.reel.height+Gale.GUIDE.y
    var slack=smoothstep(.0,16.,f.tick-st.snap) if st.soar!=Bay.AIR else .0
    var shift=fposmod(st.spun,2.47)
    var prev=view.pos(points[0].p,first)
    var almost=smoothstep(.634,.965,st.tug)*(1.-slack)
    var tint=SILK.lerp(FIRE,clampf(st.tug*.667+st.wind*.27,.0,1.)).lerp(GOLD,almost*.91)
    for j in range(1,points.size()):
        var p=points[j]
        var d=p.p.distance_to(points[j-1].p)
        var h=.851 if p.pin!=-2 else 1.021
        var start=prev
        var end=view.pos(p.p,h)
        end.y=lerpf(h,.081,slack)
        var count=maxi(1,ceili(d/1.244))
        for index in count:
            var u=(index+1.)/count
            var q=start.lerp(end,u)
            q.y-=sin(PI*u)*minf(.407,d*.072)*(1.-st.tug*.917)*(1.-slack)
            _draw(prev,q,tint)
            prev=q
        while shift<run+d and pass_id<fringe.size():
            var flag=fringe[pass_id]
            var u=(shift-run)/maxf(.001,d)
            flag.position=start.lerp(end,u)
            flag.position.y-=sin(PI*u)*minf(.407,d*.072)*(1.-st.tug*.917)*(1.-slack)
            var fraction=shift/maxf(.02,st.full)
            var flap=smoothstep(.0,.131,st.tug-fraction*.829)*(1.-slack)
            var flick=sin(t*7.132+pass_id)*(.246-.16*flap)
            flag.rotation=Vector3(flick+.687*flap,-points[j-1].p.direction_to(p.p).angle(),-.081+.267*almost)
            flag.scale=Vector3(1.24+.46*almost,1.84-.872*flap,1.16+1.205*flap)
            if almost>.01:
                var v=points[j-1].p.direction_to(p.p)
                var side=Vector3(-v.y,.0,v.x)*.119
                var origin=flag.position+Vector3.UP*.109
                var w=.711+.289*cos(t*14.+fraction*6.)
                _part(origin-side*almost*w,origin+side*almost*w,.087,GOLD)
            flag.visible=slack<.9
            shift+=2.47
            pass_id+=1
        run+=d
    for j in range(pass_id,fringe.size()):fringe[j].visible=false
    var lead=casting.position+Vector3.UP*1.019
    if st.offset>.03:_draw(prev,lead,FIRE)
    var apex=wing.position+wing.basis*Vector3(0.,.43,.36)
    var drop=lead.lerp(apex,.524)
    drop.x+=.11*(1.-st.tug)*sin(t*6.174)
    _draw(lead,drop,FIRE)
    _draw(drop,apex,SILK)
    if st.soar==Bay.AIR:
        var q=view.pos(f.items.loot.p,st.height)+Gale.CICADA_LOOP
        _draw(apex,q,RED)
    tail.position=lead.lerp(apex,.239)

func refresh(f,t):
    var st=f.show
    var o=f.items.loot
    casting.position=view.pos(st.post+Vector2(.741,.076)*st.offset)
    casting.rotation.z=.037*st.wind
    var reel=view.props.reel
    view.gale_life.spool(reel,st.spun)
    if st.drum>=0:
        var a=f.actors[st.drum]
        reel.position+=view.pos(a.dir)*.413
    for i in wheels.size():
        wheels[i].rotation.y=st.spun*.934*(1. if i==0 else -1.)
    wing.position=view.pos(st.tail+Vector2(.177-st.offset*.703,-.995),st.height+.253)
    wing.rotation=Vector3(.25+.065*sin(t*3.5),.262*st.wind,.157*sin(t*4.113))
    wing.scale=Vector3.ONE*1.134
    shade.position=view.pos(st.tail+Vector2(.16-st.offset*.703,-1.152),.023)
    shade.rotation.y=wing.rotation.y+.81
    shade.scale=Vector3(1.,1.,.761)*(1.-.105*st.height)
    sail.position=wing.position+wing.basis*Vector3(0.,.496,-.72)
    var q=Vector3.ZERO
    for j in yarn.size():
        var n=yarn[j]
        n.position=q
        n.rotation=Vector3(.055*j-.036,1.27+sin(t*4.731-j*.714)*.64,-.08)
        n.scale=Vector3.ONE*(.51-j*.034)
        q+=n.basis*Vector3.BACK*.824
    if st.soar==Bay.AIR:
        var c=view.props.loot
        c.scale=Vector3.ONE*1.19
        c.rotation=Vector3(.147,.314*sin(t*2.74),.13*st.wind)
        view.cast.shadow(c,false)
    view.gale_life.cicada(view.props.loot,f.tick,st.wind)
    wire_pieces=0
    _tether(f,t)
    mult.visible_instance_count=wire_pieces
