extends RefCounted
## Real geometry on the same rail used for collisions. Every moving piece
## reads a photograph. There are no timers or animation players to rewind.
const Set=preload("res://gemini.gd")
const Clay=preload("res://cast_mesh.gd")
const INK=Color("17102a")
const IRON=Color("302742")
const AMBER=Color("cc773b")
const HONEY=Color("f4b552")
const CREAM=Color("ffdc88")
const LIGHT=Color("fff4beaf")
const PEARL=Color("fff1cf")
const BLUE=Color("183269")
const TURQ=Color("42effac1")
const RUBY=Color("b8274e")
const ROSE=Color("ff4862d4")
const STOP_END=11.38
var view
var rig
var sleds=[]
var coils=[]
var pads=[]
var wheels=[]
var brake=[]
var strings=[]
var crown
var lid
var tray
var clasp
var reflect
var contact
var chips=[]

func _rail(m):
    var p=Vector3(0.,.0,Set.TRACK)
    m.box(p+Vector3.UP*.02,Vector3(2.*STOP_END+.41,.044,1.51),INK,.035)
    m.box(p+Vector3.UP*.044,Vector3(2.*STOP_END+.33,.033,1.28),Color("433053"),.019)
    for i in range(-22,23):
        var q=p+Vector3(.512*i,.063,0.)
        m.box(q,Vector3(.154,.056,1.264),IRON,.014)
        for side in [-1.,1.]:
            m.box(q+Vector3(.0,.028,side*.594),Vector3(.101,.036,.11),AMBER,.011)
    for side in [-1.,1.]:
        var a=p+Vector3(.0,.06,side*.733)
        m.box(a,Vector3(2.*STOP_END+.3,.062,.044),AMBER,.016)
        var b=p+Vector3(.0,.091,side*.455)
        m.box(b,Vector3(2.*STOP_END+.33,.089,.143),INK,.023)
        m.box(b+Vector3.UP*.044,Vector3(2.*STOP_END+.34,.052,.086),HONEY,.012)
        m.box(b+Vector3.UP*.066,Vector3(2.*STOP_END+.3,.018,.053),CREAM)
        var end=p+Vector3((STOP_END+.141)*side,.0,.0)
        m.box(end+Vector3.UP*.104,Vector3(.644,.202,1.77),INK,.073)
        m.box(end+Vector3.UP*.217,Vector3(.554,.155,1.626),AMBER,.044)
        m.box(end+Vector3.UP*.406,Vector3(.471,.489,1.486),IRON,.06)
        m.box(end+Vector3.UP*.658,Vector3(.473,.062,1.415),HONEY,.026)
        for signum in [-1.,1.]:
            var stop=end+Vector3(.0,.412,signum*.56)
            m.box(stop,Vector3(.494,.604,.173),AMBER,.059)
            m.oval(stop+Vector3.UP*.293,Vector3(.126,.083,.126),CREAM)
        m.rod(end+Vector3.UP*.65,end+Vector3.UP*.77,.222,INK,.179,10)
        m.rod(end+Vector3.UP*.75,end+Vector3.UP*.86,.161,HONEY,.102,8)
        var line=end+Vector3(.0,.201,-.107)
        m.rod(line,line+Vector3.LEFT*side*(STOP_END+.15),.045,AMBER,.045,8)
    for side in [-1.,1.]:
        # The two track lengths meet at a fishplate, not at a target.
        var seam=p+Vector3(0.,.173,.456*side)
        m.box(seam,Vector3(.491,.052,.176),IRON,.013)
        for j in [-1.,1.]:m.rod(seam+Vector3(.161*j,.021,0.),seam+Vector3(.161*j,.047,0.),.051,AMBER,-1.,6)

func _star(m,p,r,h,base,tip):
    # Eight hand-cut facets over polished brass.
    for i in 16:
        var v=Vector3.RIGHT.rotated(Vector3.UP,i*PI/8.)
        var w=Vector3.RIGHT.rotated(Vector3.UP,(i+1)*PI/8.)
        var s=p+v*r*(.472 if i%2 else 1.)
        var t=p+w*r*(1. if i%2 else .472)
        var u=p+Vector3.UP*h
        var n=(u-s).cross(t-s).normalized()
        m.face([s,u,t],tip if i%2 else base,n if n.y>0. else -n)
        m.face([s,t,t-Vector3.UP*.061,s-Vector3.UP*.061],AMBER,(v+w).normalized())

func _coil(k,side):
    var m=Clay.new()
    var last=Vector3.ZERO
    # Keep the number of turns constant as the spring winds in and out.
    for i in range(129):
        var a=i*TAU/12.8
        var q=Vector3(-side*4.*i/128.,sin(a)*.156,cos(a)*.156)
        if i>0:m.rod(last,q,.034,CREAM if cos(a)>.48 else HONEY,-1.,6)
        last=q
    var n=k._batch(rig,m)
    n.position=Vector3(side*STOP_END,.274,Set.TRACK-.107)
    coils.append(n)

func _platform(k,side):
    var base=k._node(rig)
    sleds.append(base)
    var m=Clay.new()
    var finish=RUBY if side<0 else BLUE
    m.box(Vector3.UP*.325,Vector3(1.652,.245,1.333),INK,.087)
    m.box(Vector3.UP*.43,Vector3(1.695,.119,1.381),AMBER,.066)
    m.box(Vector3.UP*.51,Vector3(1.628,.182,1.339),finish,.079)
    m.box(Vector3.UP*.607,Vector3(1.678,.083,1.386),HONEY,.042)
    m.box(Vector3.UP*.648,Vector3(1.549,.052,1.266),INK,.035)
    for d in [-1.,1.]:
        # The plunger is on the inside. A quilted handgrip is on the outside.
        var p=Vector3(side*.738,.513,d*.453)
        m.rod(p,p+Vector3(side*.209,.334,0.),.058,AMBER,.048,8)
        p+=Vector3(side*.209,.334,.0)
        m.oval(p,Vector3.ONE*.094,CREAM)
        var strut=Vector3(-side*.766,.468,.289*d)
        m.rod(strut,strut+Vector3.LEFT*side*.21,.087,AMBER,.059,8)
        m.box(Vector3(.0,.483,d*.69),Vector3(.575,.171,.053),IRON,.018)
        for z in [-1.,1.]:
            var rivet=Vector3(.203*z,.496,.724*d)
            m.oval(rivet,Vector3(.041,.041,.022),CREAM)
        m.box(Vector3(.0,.503,.729*d),Vector3(.141,.141,.043),HONEY,.012,Vector3(0.,0.,PI*.25))
    var grip=Vector3(.947*side,.847,0.)
    m.rod(grip-Vector3.BACK*.451,grip+Vector3.BACK*.451,.067,INK,-1.,10)
    for j in [-1.,1.]:
        m.rod(grip+Vector3.BACK*j*.046,grip+Vector3.BACK*j*.377,.077,ROSE if side<0. else TURQ,-1.,10)
    k._batch(base,m)
    var pad=Clay.new()
    pad.box(Vector3.ZERO,Vector3(.18,.401,1.112),INK,.059)
    pad.box(Vector3.LEFT*side*.075,Vector3(.064,.324,1.039),ROSE,.034)
    for z in [-.36,.36]:
        pad.box(Vector3(.0,.171,z),Vector3(.175,.091,.097),CREAM,.021)
    pads.append(k._batch(base,pad))
    var shoe=Clay.new()
    shoe.box(Vector3.ZERO,Vector3(.359,.19,1.21),HONEY,.032)
    shoe.box(Vector3.DOWN*.09,Vector3(.373,.113,1.23),RUBY,.028)
    brake.append(k._batch(base,shoe))
    for d in [-1.,1.]:
        var wheel=Clay.new()
        for signum in [-1.,1.]:
            var ax=Vector3.BACK*signum
            var hub=ax*.532
            wheel.rod(hub-ax*.096,hub+ax*.097,.188,INK,-1.,12)
            wheel.rod(hub+ax*.101,hub+ax*.141,.15,HONEY,.139,12)
            wheel.rod(hub+ax*.142,hub+ax*.15,.119,IRON,.112,12)
            wheel.rod(hub+ax*.146,hub+ax*.163,.054,CREAM,-1.,8)
            for j in 4:
                var dxy=Vector3.UP.rotated(Vector3.BACK,j*PI*.5)
                wheel.rod(hub+ax*.154+dxy*.026,hub+ax*.154+dxy*.131,.024,AMBER,.015,6)
        var n=k._batch(base,wheel)
        n.position=Vector3(d*.49,.328,.0)
        wheels.append(n)
    strings.append(k._box(rig,Vector3.ZERO,Vector3.ONE,HONEY))
    return base

func _mainspring(k,node):
    var m=Clay.new()
    m.rod(Vector3.UP*.667,Vector3.UP*.79,.581,AMBER,.509,20)
    m.rod(Vector3.UP*.785,Vector3.UP*.817,.516,RUBY,.502,20)
    m.rod(Vector3.UP*.817,Vector3.UP*.965,.207,HONEY,.184,12)
    for side in [-1.,1.]:
        m.rod(Vector3(.051,.733,side*.476),Vector3(.064,1.025,side*.314),.049,HONEY)
    k._batch(node,m)
    var rotor=Clay.new()
    rotor.rod(Vector3.DOWN*.114,Vector3.UP*.012,.572,INK,.553,24)
    rotor.rod(Vector3.DOWN*.036,Vector3.UP*.014,.547,RUBY,.521,24)
    rotor.loop(Vector3.UP*.009,.558,.042,CREAM,Vector3.ZERO,24)
    for j in 16:
        var p=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/16.)*.581
        rotor.box(p+Vector3.DOWN*.052,Vector3(.119,.092,.094),HONEY,.019,Vector3(0.,j*TAU/16.,0.))
    _star(rotor,Vector3.UP*.037,.496,.146,HONEY,LIGHT)
    rotor.rod(Vector3.UP*.158,Vector3.UP*.214,.129,AMBER,.116,10)
    rotor.rod(Vector3.UP*.216,Vector3.UP*.252,.108,ROSE,.082,8)
    var fan=k._node(node,Vector3.UP*1.072)
    fan.rotation.x=.493
    crown=k._batch(fan,rotor)

func _cabinet(k,node):
    var plate=Clay.new()
    plate.rod(Vector3.UP*.673,Vector3.UP*.731,.563,AMBER,.518,22)
    plate.rod(Vector3.UP*.729,Vector3.UP*.77,.52,BLUE,.509,22)
    plate.loop(Vector3.UP*.761,.491,.027,TURQ)
    tray=k._batch(node,plate)
    lid=k._node(node,Vector3(0.,.681,-.597))
    var m=Clay.new()
    for side in [-1.,1.]:
        for d in [0.,1.198]:
            var p=Vector3(.637*side,.017,d)
            m.rod(p,p+Vector3.UP*.993,.025,AMBER)
            m.oval(p+Vector3.UP*.999,Vector3.ONE*.057,CREAM)
        m.box(Vector3(.637*side,1.017,.599),Vector3(.043,.066,1.197),CREAM,.015)
        m.rod(Vector3(.43*side,.0,.0),Vector3(.604*side,.0,.0),.078,AMBER)
    for z in [0.,1.198]:
        m.box(Vector3(.0,1.024,z),Vector3(1.289,.064,.049),HONEY,.021)
    m.rod(Vector3(-.487,.159,1.209),Vector3(-.251,.512,1.209),.014,PEARL)
    m.rod(Vector3(-.357,.169,1.209),Vector3(-.227,.362,1.209),.009,PEARL)
    k._batch(lid,m)
    var glass=k._box(lid,Vector3(.0,.521,.597),Vector3(1.26,1.033,1.184),TURQ)
    var sheet=StandardMaterial3D.new()
    sheet.albedo_color=Color("80e4ff20")
    sheet.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    sheet.roughness=.11
    sheet.metallic=.22
    glass.material_override=sheet
    glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var fold=Clay.new()
    fold.box(Vector3(0.,.122,0.),Vector3(.229,.263,.076),AMBER,.035)
    fold.box(Vector3(0.,.139,.042),Vector3(.115,.115,.031),ROSE,.01,Vector3(0.,.0,PI*.25))
    clasp=k._batch(node,fold)
    clasp.position=Vector3(0.,.533,.699)
    reflect=view._light(node,Vector3(.0,1.29,.143),Color("69daff"),.41,1.97)

func build(k,_s):
    view=k.view
    rig=k._node(k)
    contact=k._node(rig)
    view.cast._shadow(contact,Vector2(1.13,.83))
    for tint in [TURQ,PEARL,Color("42a5ffe5"),TURQ,Color("4d63ffcd")]:
        var shard=Clay.new()
        shard.rod(Vector3.DOWN*.114,Vector3.UP*.077,.003,tint,.068,4)
        shard.rod(Vector3.UP*.077,Vector3.UP*.108,.068,PEARL,.036,4)
        chips.append(k._batch(rig,shard))
    var line=Clay.new()
    _rail(line)
    k._batch(rig,line)
    for side in [-1.,1.]:
        _coil(k,side)
        var base=_platform(k,side)
        if side<0:_mainspring(k,base)
        else:_cabinet(k,base)

func _effort(f,j,b):
    var link=strings[j]
    link.visible=false
    var grip=b.hold>=0
    var index=b.hold if grip else b.src
    if index<0 or (not grip and f.tick-b.tap>5):return
    var a=f.actors[index]
    if a.escaped or a.caught or a.fallen or a.hand!="" or a.strike>0:return
    var p=Set.cab_pos(b)
    if not grip and a.p.distance_to(p)>2.4:return
    var node=view.burglars[index]
    var facing=a.p.direction_to(p)
    var pull=grip and a.motion.dot(facing)<.23
    node.pivot.rotation.y=atan2(facing.x,facing.y)
    node.trunk.rotation=Vector3(-.173 if pull else .37,0.,.022*cos(a.step*5.))
    node.mask.rotation.x=.038 if pull else -.31
    for i in 2:
        var side=i*2.-1.
        node.arms[i].rotation=Vector3(-1.431 if pull else -1.66,0.,-.047*side)
        if a.pace<.1:
            node.legs[i].rotation.x=side*.386
            node.pivot.position.y-=.018
    if grip:
        var hand=node.position+view.pos(facing*.448,.864)
        var reach=sleds[j].position-view.pos(facing,.0)*.792+Vector3.UP*.826
        if hand.distance_to(reach)>.172:
            link.visible=true
            view._line(link,hand,reach,.049)

func _chips(f,st):
    var hit=st.get("chip",-1)
    var t=(f.tick-1-hit)/60.
    for i in chips.size():
        var m=chips[i]
        m.visible=hit>=0 and t>=.0 and t<.78
        if not m.visible:continue
        var v=Vector2.from_angle(2.4*i+.18)*(1.91+.24*i)
        var a=.35+.038*i
        var h=7.28*t*(a-t)
        if t>a:h=maxf(0.,7.28*(t-a)*(1.302*a-t))
        m.position=view.pos(st.chip_at+v*(1.-exp(-2.78*t))*.573,h+.073)
        m.rotation=Vector3(t*18.7+i,i*1.98,t*10.63-i*1.9)
        m.scale=Vector3.ONE*maxf(.015,1.-smoothstep(.48,.78,t))

func refresh(f,_t):
    var st=f.show
    # An old archive may predate the spring rail.
    rig.visible=st.has("cabs") and f.items.loot.has("fixed")
    if not rig.visible:return
    _chips(f,st)
    var age=f.tick-1-st.up
    var popped=st.up>=0
    var lift=1.-exp(-age*.213)*cos(age*.294) if popped else .0
    var since=f.tick-1-st.clash
    var shake=sin(clampf(since/22.,.0,1.)*PI)*pow(st.get("compression",0.),2) if not popped else .0
    for a in f.actors:
        if a.escaped or a.caught:continue
        var on_rail=1.-smoothstep(.49,.992,absf(a.p.y-Set.TRACK))
        if on_rail<=0. or absf(a.p.x)>STOP_END+.64:continue
        var platform=smoothstep(STOP_END-.48,STOP_END+.04,absf(a.p.x))
        var height=on_rail*(.151+.492*platform)
        var actor=view.burglars[a.id]
        actor.position.y+=height
        view.cast.shadow(actor,true,-height)
        if a.hand=="loot":view.props.loot.position.y+=height
    for j in 2:
        var b=st.cabs[j]
        var n=sleds[j]
        n.position=view.pos(Set.cab_pos(b))
        var dt=f.tick-b.hit
        var ring=sin(dt*.43)*exp(-dt*.109)
        var bump=sin(clampf(dt/12.,.0,1.)*PI)
        var release=f.tick-b.kick
        var jab=sin(clampf(release/11.,.0,1.)*PI)
        n.rotation.z=b.k*(ring*.087+jab*.037)
        pads[j].position=Vector3(-b.k*(.932-.103*bump),.466,0.)
        wheels[2*j].rotation.z=-b.x/.19
        wheels[2*j+1].rotation.z=-b.x/.19
        brake[j].position.y=.352-.109*lift
        coils[j].scale.x=(STOP_END-b.k*b.x-.741)*.25
        _effort(f,j,b)
    crown.rotation.y=st.cabs[0].x*.86
    lid.rotation.x=-1.721*lift-.451*shake
    clasp.rotation.x=1.966*lift+1.112*shake
    tray.position.y=.224*sin(clampf(age/14.,.0,1.)*PI) if popped else .103*shake
    tray.rotation.x=-tray.position.y*1.35
    reflect.light_energy=.069+2.09*exp(-age*.131) if popped else .49
    var o=f.items.loot
    var diamond=view.props.loot
    contact.visible=o.air>0
    if o.air:
        # The diamond's modelling origin is its tip. Spin about its middle
        # so it doesn't dip below the trajectory when turned upside down.
        diamond.position+=(Vector3.UP-diamond.basis.y)*.389
        view.cast.shadow(diamond,false)
        contact.position=view.pos(o.p)
        contact.scale=Vector3.ONE*(1.-.209*o.height)
    if o.get("fixed",false):
        diamond.position=sleds[1].position+sleds[1].basis*Vector3.UP*(Set.PLATE+.181*shake)
        view.cast.shadow(diamond,false)
