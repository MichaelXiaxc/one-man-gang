extends RefCounted
## Floes carry one sheet of blue manuscript. Five staff lines line up
## across both edges. The iron cart sinks, leaving four spinning wheels.
const Ice=preload("res://portage.gd")
const Clay=preload("res://cast_mesh.gd")
const SKY=Color("52d8ff")
const DARK=Color("0c2b57")
const INK=Color("166c8f")
const MINT=Color("88f4ff")
const SNOW=Color("f3ffff")
const HONEY=Color("f5ad31")
const BLUE=Color("005d93")
const AMBER=Color("f25a33")
const HALF=Ice.HALF
var view
var spout=preload("res://spout.gd").new()
var skin=ShaderMaterial.new()
var bodies=[]
var links=[]
var beads=[]
var saddles=[]
var valves=[]
var split=[]
var flakes=[]
var beams=[]
var keys=[]
var hinge=[]

func build(k,_s):
    view=k.view
    skin.shader=preload("res://fast_ice.gdshader")
    spout.build(k,Ice.GUNS)
    for i in 2:
        var body=k._node(k)
        bodies.append(body)
        _raft(k,body,i)
        _cracks(k,body,i)
        _pump(k,i)
    var shard=Clay.new()
    shard.oval(Vector3.ZERO,Vector3(.104,.11,.083),SKY,Vector3(.34,.83,.691),.547,6)
    shard.oval(Vector3(-.015,.055,.011),Vector3(.092,.083,.074),SNOW,Vector3(0.,.64,.15),.414,6)
    for i in 38:flakes.append(k._batch(k,shard))
    # Keys just in front of the piano soundboard. Each travels independently.
    for i in 21:
        var note=Clay.new()
        note.box(Vector3.ZERO,Vector3(.736,.133,.418),SNOW if i%3 else MINT,.025)
        note.box(Vector3(0.,-.049,.207),Vector3(.704,.096,.062),HONEY,.02)
        if i%7 not in [2,6]:
            note.box(Vector3(.387,.101,-.079),Vector3(.243,.128,.287),DARK,.027)
        var ivory=k._batch(k,note)
        ivory.position=Vector3(-7.579+i*.792,.29,-3.553)
        keys.append(ivory)

func _pump(k,i):
    var m=Clay.new()
    m.rod(Vector3.DOWN*.171,Vector3.UP*.112,.397,DARK,.304,12)
    m.loop(Vector3.UP*.113,.286,.054,HONEY)
    m.rod(Vector3.UP*.081,Vector3.UP*.396,.156,AMBER)
    m.rod(Vector3.UP*.308,Vector3.UP*.41,.231,DARK)
    for side in [-1.,1.]:
        var leg=Vector3(0.,.152,side*.259)
        m.rod(leg,leg+Vector3(.0,.353,.0),.054,HONEY)
        m.rod(leg,leg+Vector3(.0,.353,.0),.033,SNOW)
    saddles.append(k._batch(k,m))
    var wheel=Clay.new()
    for a in 5:
        var q=Vector3(sin(TAU*a/5.),0.,cos(TAU*a/5.))*.218
        wheel.rod(Vector3.ZERO,q,.035,DARK)
        wheel.oval(q,Vector3(.044,.053,.051),HONEY)
    wheel.loop(Vector3.ZERO,.208,.049,AMBER)
    valves.append(k._batch(k,wheel))

func _raft(k,root,i):
    var m=Clay.new()
    var sign_x=1.-2.*i
    m.box(Vector3(0.,-.191,0.),Vector3(4.577,.633,3.599),INK,.156)
    m.box(Vector3(0.,-.054,0.),Vector3(4.593,.329,3.555),MINT,.093)
    for side in [-1.,1.]:
        for j in 16:
            var p=Vector3((j-7.5)*.281,-.044,side*1.748)
            var wave=.051*sin(j*4.63+side)
            m.oval(p,Vector3(.134-wave,.123+wave,.099),SKY if j%3==0 else SNOW,Vector3(.025,j*.21,.11),.312,6)
        var apex=Vector3(sign_x*2.15,.093,side*1.363)
        m.box(apex,Vector3(.231,.181,.756),DARK,.033)
        for j in 3:
            var n=apex+Vector3(.0,.018,(j-1)*.218)
            m.box(n,Vector3(.248,.195,.116),HONEY,.054)
        var line=k._node(root)
        for j in 5:
            var offset=Vector3((j-2)*.389,-.042,0.)
            k._box(line,offset,Vector3(.241,.049,.166),MINT if j%2 else SNOW,true)
        links.append(line)
        var plug=Clay.new()
        plug.rod(Vector3.LEFT*.04,Vector3.RIGHT*.03,.191,DARK,.164,12)
        plug.loop(Vector3(0.,0.,0.),.134,.036,HONEY,Vector3(0.,0.,PI*.5))
        var b=k._batch(root,plug)
        b.position=Vector3(sign_x*2.246,.029,side*.857)
        hinge.append(b)
    for j in 5:
        var y=(j-2)*.28
        m.box(Vector3(0.,.141,y),Vector3(4.569,.018,.041),INK,.005)
        var fuse=k._box(root,Vector3(0.,.156,y),Vector3(4.552,.017,.043),Color("ffbd42"),true)
        beams.append(fuse)
    for j in 5:
        var x=-1.695+.814*j
        var z=(2.-((j*3+i*5)%6))*.186
        var p=Vector3(x,.161,z)
        m.oval(p,Vector3(.209,.037,.132),DARK,Vector3(0,.417,0.),.96,12)
        var n=p+Vector3(.162,0.,.0)
        m.rod(n,n-Vector3.BACK*.764,.038,DARK)
        if j in [0,2,4]:
            var tail=n-Vector3.BACK*.764
            m.cord([tail,tail+Vector3(.188,0.,.106),tail+Vector3(.321,0.,.296)],.041,DARK)
    for j in 7:
        var x=-2.095+.63*j
        var y=1.144+.211*sin(j*12.+i)
        var p=Vector3(x,.18,y)
        m.rod(p,p+Vector3(.119,.0,.12),.021,SNOW)
        m.rod(p-Vector3.BACK*.079,p+Vector3(.119,.0,.041),.017,MINT)
    k._batch(root,m)
    k._box(root,Vector3(0,.115,0),Vector3(4.532,.037,3.448),MINT).material_override=skin
func _cracks(k,root,i):
    var sign_x=2.*i-1.
    var prev=Vector3(sign_x*2.112,.176,-1.772)
    for j in 9:
        var p=Vector3(sign_x*(2.144+.091*cos(j*2.897)),.176,-1.755+(j+1)*.39)
        var notch=prev.lerp(p,.44)-Vector3.RIGHT*sign_x*.173
        var tooth=Clay.new()
        tooth.cord([prev,notch,p],.036,BLUE)
        tooth.cord([prev+Vector3.RIGHT*.054,notch+Vector3.RIGHT*.054,p+Vector3.RIGHT*.054],.026,SNOW)
        tooth.rod(notch,notch-Vector3(sign_x*.349,.0,.165),.044,BLUE,.006)
        split.append(k._batch(root,tooth))
        prev=p

func refresh(f,t):
    var st=f.show
    var age=f.tick-st.last_hit
    var join=smoothstep(.53,.07,st.seam)
    var drift=sin(t*4.22)
    for i in 2:
        var b=st.isles[i]
        var body=bodies[i]
        var wobble=sin(.521*(f.tick-b.hit))*b.jolt
        body.position=view.pos(b.p,.016*sin(t*3.27+i)+.066*wobble)
        body.rotation=Vector3(.016*b.wash*drift,-b.yaw,wobble*.039*(1.-i*2.))
        for j in 9:split[i*9+j].visible=b.chip>(j+.01)/9.
        for j in 5:beams[i*5+j].visible=join>.76 and ((age+10-j*4)<38 or b.jolt>.45)
        for j in 2:
            var wake=links[2*i+j]
            var side=2.*j-1.
            wake.visible=b.wash>.079
            wake.position=Vector3(-signf(b.v.x)*1.156-.452*sin(3.*t),-.129,side*(1.84+.044*drift))
            wake.scale=Vector3(1.+.223*drift,1.,b.wash+.122)
            hinge[i*2+j].scale.x=1.-b.jolt*.288
        var key=Ice.GUNS[i]
        var jet=f.items[key]
        var seat=saddles[i]
        var node=view.props[key]
        seat.position=view.pos(jet.p,.123 if i else .181)
        node.rotation.x=-.031+.041*sin(24.*t) if jet.wet else .12
        view.cast.shadow(node,false)
        valves[i].position=seat.position+Vector3(0.,.412,.409)
        valves[i].rotation=Vector3(.968,0.,t*6.53 if jet.wet else .0)
        if jet.holder>=0:
            var a=view.burglars[jet.holder]
            a.trunk.rotation.x=.193+.043*sin(t*19.)
            for j in 2:a.arms[j].rotation=Vector3(-1.34,.07,(1-j*2)*.141)
        spout.flow(jet,key,t)
    var cart=f.items.cart
    if cart.src<0:view.props.cart.rotation.y=.0
    if cart.sunk>=0:
        var v=(f.tick-cart.sunk)/22.
        view.props.cart.rotation.z=.982*smoothstep(0.,1.,v)
        view.props.cart.visible=v<1.22
    for a in f.actors:
        if a.escaped:continue
        var j=Ice.deck(st,a.p,.264)
        if j>=0:
            view.burglars[a.id].position.y+=.168+bodies[j].position.y
            if a.hand=="loot":view.props.loot.position.y+=.168+bodies[j].position.y
    var data=f.items.loot
    if data.owner>=0:
        var d=f.tick-st.rattle
        var n=view.props.loot
        n.rotation.x+=.133*sin(d*.56)*exp(-.139*d) if d>=0 and d<27 else .0
        if age>=0 and age<28:
            n.rotation.z+=(.104 if st.stood else .314)*sin(.484*age)*exp(-age*.104)
    for i in keys.size():
        var node=keys[i]
        var dx=node.position.x-view.props.loot.position.x
        var u=sin(PI*clampf((age-absf(node.position.x-st.joint.x)*2.1)/13.,0.,1.))
        var play=1.-smoothstep(.0,.685,absf(dx)) if data.owner>=0 else .0
        node.position.y=.286+.14*u-.112*play
        node.rotation.x=-.094*u+.246*play
    for j in flakes.size():
        var bit=flakes[j]
        var q=st.joint
        var time=age
        if j%3==0:
            q=cart.p
            time=f.tick-cart.sunk if cart.sunk>=0 else -1
        elif j%3==1:
            var i=(j/3)%2
            var b=st.isles[i]
            q=b.p+Vector2((2.*i-1.)*2.255,1.6*sin(j*6.887))
            time=f.tick-b.released if b.released>=0 else -1
        bit.visible=time>=0 and time<25
        if not bit.visible:continue
        var x=time/25.
        bit.position=view.pos(q+Vector2(cos(j*2.43)*.81,sin(j*2.427)*1.429)*x,.039+sin(x*PI)*(.831+.245*sin(j)))
        bit.scale=Vector3.ONE*(.231+.78*sin(x*PI))
