extends RefCounted
const Bay=preload("res://skyhook.gd")
const Gale=preload("res://cast_gale.gd")
const Clay=preload("res://cast_mesh.gd")
const OX=Color("83332d")
const INK=Color("1a263a")
const IRON=Color("435b76")
const SILVER=Color("abccdc")
const FOAM=Color("ffedba")
const BRASS=Color("be4c19")
const GOLD=Color("ffb522")
const YELLOW=Color("ffdb48")
const STRIPE=Color("ec5531")
const SEA=Color("157670")
const PILLOW=Color("82f2c6")
const RED=Color("c61f45")
const HIGH=Bay.LENGTH+Bay.BASE+1.243
var view
var trolley
var beam
var wagon
var cover
var link
var tether=[]
var grips=[]
var tires=[]
var rack
var ring
var tool
var post
var bucket
var shade
var pivot
var lamp
var dogear
var wire
var knot
func _bolt(m,p,c):
    m.rod(p,p+Vector3.UP*.058,.068,c,-1.,6)

func _tower(m,x):
    var p=Vector3(x,0.,-4.01)
    m.box(p+Vector3.UP*.127,Vector3(1.263,.264,1.862),INK,.077)
    m.box(p+Vector3.UP*.253,Vector3(1.111,.111,1.768),IRON,.05)
    for i in [-1,1]:
        var q=p+Vector3.BACK*.629*i
        for h in [-1,1]:_bolt(m,q+Vector3(.438*h,.323,0.),SILVER)
        m.box(q+Vector3.UP*2.214,Vector3(.584,4.147,.204),BRASS,.043)
        m.box(q+Vector3(.0,2.335,.074),Vector3(.386,3.913,.134),GOLD,.039)
        for j in 5:
            var a=q+Vector3(.328,.354+j*.73,0.)
            m.rod(a,a+Vector3(.0,.679,-i*1.284),.043,IRON)
    m.box(p+Vector3.UP*4.142,Vector3(1.194,.394,2.044),BRASS,.073)
    m.box(p+Vector3.UP*4.332,Vector3(1.094,.162,1.888),GOLD,.036)
    m.rod(p+Vector3.UP*4.374,p+Vector3.UP*4.518,.281,INK)
    m.oval(p+Vector3.UP*4.562,Vector3(.195,.243,.195),STRIPE)
    for j in 6:
        var q=p+Vector3(.471,.38+j*.566,.0)
        m.rod(q-Vector3.BACK*.51,q+Vector3.BACK*.51,.047,SILVER)
    var foot=view.pos(Vector2(x,Bay.TRACK),.221)
    m.box(foot,Vector3(.415,.448,1.863),INK,.081)
    for j in 3:m.box(foot+Vector3(.0,.19,(j-1)*.53),Vector3(.419,.11,.244),GOLD,.034)
func _rail(k,m):
    for side in [-1,1]:
        _tower(m,side*9.429)
        var p=Vector3(.0,4.219,-4.004+side*.473)
        m.box(p,Vector3(18.461,.223,.176),IRON,.029)
        m.box(p+Vector3.UP*.11,Vector3(18.464,.067,.168),SILVER,.024)
        var f=Vector3(.0,.024,Bay.TRACK+side*.531)
        m.box(f,Vector3(18.688,.077,.151),IRON,.026)
        m.box(f+Vector3.UP*.057,Vector3(18.688,.039,.093),SILVER,.011)
    for j in 24:
        var p=Vector3((j-11.5)*.761,4.19,-4.)
        m.box(p,Vector3(.108,.137,1.069),BRASS,.024,Vector3(0.,.558*(1. if j%2 else -1.),0.))
        var q=Vector3(p.x,.032,Bay.TRACK)
        m.box(q,Vector3(.178,.054,1.523),INK,.016)
        m.box(q,Vector3(.092,.061,1.377),IRON,.011)
    # The upper trolley and the counterweight are one rigid body.
    trolley=k._node(k)
    var cab=Clay.new()
    var n=Vector3(0.,4.459,-4.)
    cab.box(n,Vector3(1.887,.536,1.49),BRASS,.097)
    cab.box(n+Vector3.UP*.158,Vector3(1.723,.365,1.482),GOLD,.092)
    cab.box(n+Vector3(0.,.374,-.268),Vector3(1.422,.237,.641),INK,.053)
    for j in 5:cab.box(n+Vector3((j-2)*.236,.497,-.263),Vector3(.109,.037,.529),SILVER,.014)
    for side in [-1,1]:
        var a=n+Vector3(.326*side,.13,.136)
        var b=Vector3(.212*side,HIGH+.162,Bay.TRACK)
        cab.rod(a,b,.093,GOLD,.073)
        cab.rod(n+Vector3(.431*side,.35,-.009),b+Vector3.UP*.309,.039,SILVER)
        cab.rod(b,b+Vector3.UP*.313,.065,BRASS)
        for j in 9:
            var u=a.lerp(b,j/9.)
            var v=a.lerp(b,(j+1)/9.)
            v.x*=-1.
            cab.rod(u,v,.03,BRASS)
    var h=Vector3(.0,HIGH,Bay.TRACK)
    cab.box(h+Vector3.UP*.174,Vector3(.772,.388,.493),INK,.082)
    for j in 3:cab.box(h+Vector3((j-1)*.216,.221,.198),Vector3(.113,.377,.131),GOLD,.021,Vector3(.0,.0,.28))
    cab.rod(h-Vector3.RIGHT*.358,h+Vector3.RIGHT*.358,.148,RED,-1.,16)
    k._batch(trolley,cab)
    lamp=k._cyl(trolley,n+Vector3(.613,.537,.557),.122,.143,STRIPE,true)
    var spanner=Clay.new()
    spanner.rod(Vector3.ZERO,Vector3.DOWN*.674,.041,SILVER)
    spanner.rod(Vector3.DOWN*.452,Vector3.DOWN*.914,.056,STRIPE)
    spanner.loop(Vector3.DOWN*.945,.097,.037,SILVER,Vector3(PI*.5,0.,0.))
    tool=k._batch(trolley,spanner)
    tool.position=n+Vector3(-.799,-.15,.678)

func _mattress(k):
    wagon=k._node(k)
    var m=Clay.new()
    m.box(Vector3.UP*.277,Vector3(2.766,.212,1.679),INK,.056)
    m.box(Vector3.UP*.377,Vector3(2.722,.133,1.601),BRASS,.054)
    for i in [-1,1]:
        for j in [-1,1]:
            var wheel=Clay.new()
            var a=Vector3.BACK*j
            wheel.rod(-a*.131,a*.131,.236,IRON,.236,16)
            wheel.rod(a*.133,a*.18,.16,GOLD,.167,14)
            wheel.rod(a*.168,a*.219,.084,INK,-1.,6)
            wheel.box(Vector3(.092,.0,j*.191),Vector3(.113,.042,.023),FOAM)
            var w=k._batch(wagon,wheel)
            w.position=Vector3(i*1.03,.257,.553*j)
            tires.append(w)
            var p=Vector3(.883*i,.452,.477*j)
            for h in 4:m.loop(p+Vector3.UP*h*.066,.112,.027,SILVER,Vector3(.0,.0,.202))
        m.rod(Vector3(.576*i,.397,-.666),Vector3(.506*i,.708,-1.497),.055,IRON)
        m.rod(Vector3(.506*i,.708,-1.497),Vector3(.478*i,.728,-1.732),.051,GOLD)
    m.rod(Vector3(-.612,.728,-1.72),Vector3(.612,.728,-1.72),.089,STRIPE)
    m.rod(Vector3(-.324,.728,-1.72),Vector3(.324,.728,-1.72),.099,YELLOW)
    k._batch(wagon,m)
    var pillow=Clay.new()
    pillow.box(Vector3.UP*.114,Vector3(2.702,.331,1.598),SEA,.16)
    pillow.box(Vector3.UP*.201,Vector3(2.681,.286,1.594),PILLOW,.137)
    for i in [-1,1]:
        var p=Vector3(i*1.228,.285,.0)
        pillow.rod(p-Vector3.BACK*.742,p+Vector3.BACK*.742,.154,SEA,.154,16)
        for signum in [-1,1]:
            var q=p+Vector3.BACK*.637*signum
            pillow.loop(q,.162,.037,YELLOW,Vector3(PI*.5,.0,.0))
    for j in 5:
        for i in [-1,1]:pillow.oval(Vector3((j-2)*.428,.343,.43*i),Vector3(.047,.019,.042),SEA)
    cover=k._batch(wagon,pillow)
func _tackle(k):
    var m=Clay.new()
    for side in [-1,1]:
        var p=Vector3(.569*side,0.,0.)
        m.rod(p,p-Vector3.UP*.174,.048,IRON)
        m.oval(p,Vector3.ONE*.091,BRASS)
    m.rod(Vector3(-.662,-.082,0.),Vector3(.662,-.082,0.),.081,STRIPE)
    m.rod(Vector3(-.308,-.082,0.),Vector3(.308,-.082,0.),.088,GOLD)
    link=k._batch(k,m)
    for j in 4:tether.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD if not j else SILVER))
    var metal=Clay.new()
    var tail=[]
    for j in 13:
        var a=lerpf(-.2,4.163,j/12.)
        tail.append(Vector3(.139*cos(a),.077-.13*sin(a),.0))
    metal.cord(tail,.042,GOLD)
    metal.rod(Vector3(-.072,.164,.0),Vector3(.0,.351,.0),.053,IRON)
    metal.box(Vector3(.0,.288,.0),Vector3(.217,.24,.18),BRASS,.054)
    ring=k._batch(k,metal)
    shade=k._cyl(k,Vector3.ZERO,.502,.012,INK)
    wire=k._box(k,Vector3.ZERO,Vector3.ONE,INK)
    knot=k._box(k,Vector3.ZERO,Vector3.ONE,SILVER)

func build(k,_s):
    view=k.view
    var m=Clay.new()
    _rail(k,m)
    _mattress(k)
    _tackle(k)
    k._batch(k,m)
func refresh(f,t):
    var st=f.show
    var o=f.items.loot
    var p=view.props.loot
    trolley.position.x=st.truck
    tool.rotation.z=st.grain*2.31+st.theta*.268
    wagon.position=view.pos(Bay.bed(st))
    var age=f.tick-st.hook
    cover.position.y=.572-st.lift
    cover.rotation.z=clampf(st.residual*.026,-.174,.174)
    for w in tires:w.rotation.z=-st.rolls*4.23
    lamp.visible=st.sling!=Bay.ATTACHED or sin(11.512*t)>.054
    var pulley=Vector3(st.truck,HIGH,Bay.TRACK)
    var eye=view.pos(Vector2(st.truck+Bay.LENGTH*sin(st.theta),Bay.TRACK),HIGH-Bay.LENGTH*cos(st.theta))
    var h=eye.lerp(pulley,st.hoist*.751)
    ring.position=h+Vector3(.0,.0,.038)
    ring.rotation.z=st.theta-.851*st.hoist
    var cord=ring.position+ring.basis*Vector3.UP*.344
    view._line(wire,pulley,cord,.07)
    view._line(knot,pulley+Vector3.BACK*.043,cord+Vector3.BACK*.043,.027)
    shade.visible=st.sling==Bay.ATTACHED
    shade.position=view.pos(o.p,.103)
    shade.scale=Vector3(1.,1.,.641)*(1.-.096*o.height)
    if st.sling==Bay.ATTACHED:
        view.cast.shadow(p,false)
        p.rotation=Vector3.ZERO
        p.position=eye-Vector3.UP*Gale.HART_EYE.y
        view.gale_life.hart(p,st.theta,.19*sin(t*1.75),.033*sin(t*4.327))
    else:
        var sway=st.residual*.035 if st.sling==Bay.CRADLE else .0
        view.gale_life.hart(p,sway)
        if st.sling!=Bay.FREE:view.cast.shadow(p,false)
    var grip=view.pos(Bay.point(st),.818+sin(3.7*t)*.04)
    if st.cable>=0:grip=view.pos(f.actors[st.cable].p,.816)-Vector3.BACK*.426
    link.position=grip
    for i in 2:
        var a=pulley+Vector3(.31*(2*i-1),.061,.247)
        var b=grip+Vector3(.569*(2*i-1),.0,.0)
        var elbow=a.lerp(b,.44)-Vector3.UP*(.293 if st.cable<0 else .047)
        view._line(tether[i*2],a,elbow,.033)
        view._line(tether[i*2+1],elbow,b,.033)
