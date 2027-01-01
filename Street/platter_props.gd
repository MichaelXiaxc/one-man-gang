extends RefCounted
const Pan=preload("res://platter.gd")
const Clay=preload("res://cast_mesh.gd")
const GOLD=Color("f8bc49")
const GOLD2=Color("ffeb89")
const SALMON=Color("ee7153")
const BEAN=Color("c43435")
const SOY=Color("430e26")
const INK=Color("15132d")
const LEAF=Color("48b667")
const SAND=Color("edd396")
const BAMBOO=Color("955534")
const WHITE=Color("fff1d6")
const MATCHA=Color("699432")
const SAKE=Color("176575")
const JADE=Color("ace4ae")
var kit
var view
var table
var mount
var claws=[]
var crown=[]
var trails=[]
var arc=[]
var lamp
var gush=[]
var plates=[]
var noise=[]

static func polar(a,r,y):
    return Vector3(cos(a)*r,y,sin(a)*r)

func build(k,_s):
    kit=k
    view=k.view
    var center=view.pos(Pan.HUB)
    table=k._node(k,center)
    var base=Clay.new()
    base.loft(Vector3.ZERO,[[-.223,4.122,4.122],[.076,4.245,4.245],[.102,4.187,4.187]],SOY,Vector3.ZERO,1.,84)
    base.loft(Vector3.ZERO,[[.102,4.171,4.171],[.118,4.151,4.151]],BEAN,Vector3.ZERO,1.,84)
    base.loft(Vector3.ZERO,[[.117,3.787,3.787],[.131,3.741,3.741]],Color("1b3752"),Vector3.ZERO,1.,80)
    base.loft(Vector3.ZERO,[[.134,3.277,3.277],[.144,3.268,3.268]],SAKE,Vector3.ZERO,1.,80)
    base.loft(Vector3.ZERO,[[.143,2.133,2.133],[.155,2.11,2.11]],Color("a5283b"),Vector3.ZERO,1.,72)
    base.loft(Vector3.ZERO,[[.156,1.384,1.384],[.169,1.362,1.362]],SAND,Vector3.ZERO,1.,64)
    for radius in [4.156,3.778,3.264,2.141,1.422,.93]:
        base.loop(Vector3(0.,.128 if radius>3.3 else .157,0.),radius,.031 if radius!=3.264 else .019,GOLD,Vector3.ZERO,68)
    for i in 27:
        var a=i*TAU/27.
        var axis=polar(a,1.,0.)
        var t=polar(a+PI*.5,1.,0.)
        var p=axis*3.97+Vector3.UP*.128
        base.rod(p-t*.222,p-t*.104+axis*.084,.029,GOLD)
        base.rod(p-t*.104+axis*.084,p+t*.101+axis*.084,.029,GOLD)
        base.rod(p+t*.101+axis*.084,p+t*.221,.029,GOLD)
        base.rod(p+t*.221,p+axis*.032,.028,GOLD)
        var d=polar(a,3.53,.144)
        base.rod(d-t*.118,d+t*.106,.048,Color("558496"),.014,5)
        if i%3==0:
            base.oval(p+Vector3.UP*.026,Vector3(.104,.062,.104),WHITE,Vector3.ZERO,.8,6)
            for s in [-1.,1.]:base.rod(p,p+t*s*.271,.055,BEAN,.018)
    # A pair of carp swim after one another around the central spindle.
    for j in 2:
        var fish=WHITE if j==0 else SALMON
        for i in 17:
            var a=PI*j+i*.123
            var p=polar(a,.698,.19)
            var q=polar(a+.135,.698,.19)
            var r=.037+.203*pow(i/16.,1.419)
            base.rod(p,q,r,fish,r*.99,9)
            if i==5 or i==14:base.rod(p,q,r*1.056,SOY if j else SALMON)
            if i==15:base.oval(q+Vector3.UP*.232,Vector3(.058,.027,.058),INK)
            if i==1:
                for side in [-1,1]:base.rod(p,polar(a-.407,.765+side*.142,.221),.087,fish,.019)
        base.oval(polar(PI*j,1.126,.187),Vector3(.061,.037,.068),WHITE)
        base.oval(polar(PI*j+.13,1.178,.188),Vector3(.039,.024,.04),WHITE)
    k._batch(table,base)
    for i in 9:
        var a=Pan.FIRST+TAU*i/9.
        var p=polar(a,Pan.RING,.171)
        var spoke=Clay.new()
        spoke.oval(p,Vector3(.57,.032,.57),Color("104759"),Vector3.ZERO,1.,18)
        spoke.loop(p+Vector3.UP*.019,.524,.024,Color("498590"))
        spoke.rod(p-p.normalized()*.213,p+p.normalized()*.146,.038,Color("54868b"))
        k._batch(table,spoke)
        if i==0:continue
        var tray=Clay.new()
        tray.loft(Vector3.ZERO,[[.012,.248,.248],[.089,.471,.471],[.114,.459,.459]],WHITE if i%2 else INK,Vector3.ZERO,1.,18)
        tray.loop(Vector3.UP*.114,.436,.022,GOLD)
        _bite(tray,i%4)
        var plate=k._batch(table,tray)
        plate.rotation.y=-a
        plates.append([plate,a])
    var deck=Clay.new()
    for i in 3:_bridge(deck,[0.,PI*.5,PI][i],1.66 if i==1 else 1.28)
    k._batch(k,deck).position=center
    mount=k._node(k)
    var baseplate=Clay.new()
    baseplate.loft(Vector3.ZERO,[[.0,.33,.33],[.083,.586,.586],[.147,.67,.67],[.193,.682,.682]],GOLD,Vector3.ZERO,1.,20)
    baseplate.oval(Vector3.UP*.204,Vector3(.67,.045,.67),SOY,Vector3.ZERO,1.,20)
    baseplate.loop(Vector3.UP*.24,.677,.033,GOLD2)
    baseplate.oval(Vector3.UP*.253,Vector3(.549,.067,.549),INK,Vector3.ZERO,1.,16)
    k._batch(mount,baseplate)
    for i in 6:
        var hinge=k._node(mount,polar(i*TAU/6.,.554,.228))
        hinge.rotation.y=PI*.5-i*TAU/6.
        var leaf=Clay.new()
        leaf.oval(Vector3(0,.14,.0),Vector3(.208,.284,.051),LEAF,Vector3.ZERO,.721,8)
        leaf.rod(Vector3(0.,-.043,.062),Vector3(0.,.4,.062),.019,JADE,.009)
        leaf.oval(Vector3(.0,.341,.0),Vector3(.103,.17,.037),MATCHA,Vector3.ZERO,.82,7)
        claws.append(k._batch(hinge,leaf))
    for i in 10:
        trails.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD if i%2 else WHITE,true))
        crown.append(k._box(k,Vector3.ZERO,Vector3.ONE,Color("ffe092"),true))
    lamp=view._light(k,Vector3.ZERO,Color("ffbc37"),.68,2.48)
    var touch=Clay.new()
    touch.oval(Vector3.ZERO,Vector3(.088,.116,.079),WHITE,Vector3(.261,0.,.015),.71,7)
    for i in 14:
        gush.append(k._batch(k,touch))
        noise.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD2 if i%2 else WHITE,true))

func _bite(m,i):
    if i==1:
        m.oval(Vector3.UP*.211,Vector3(.179,.11,.344),WHITE,Vector3.ZERO,.64,8)
        m.box(Vector3.UP*.364,Vector3(.334,.129,.645),GOLD,.057)
        m.box(Vector3.UP*.283,Vector3(.361,.332,.096),INK,.027)
    elif i==3:
        for k in 2:
            var y=Vector3(k*.346-.173,.251,0.)
            m.rod(y-Vector3.UP*.15,y+Vector3.UP*.142,.147,INK)
            m.rod(y+Vector3.UP*.137,y+Vector3.UP*.163,.126,WHITE)
            m.rod(y+Vector3.UP*.163,y+Vector3.UP*.17,.062,SALMON)
    else:
        m.oval(Vector3.UP*.227,Vector3(.193,.116,.297),WHITE,Vector3.ZERO,.69,8)
        m.oval(Vector3.UP*.348,Vector3(.215,.079,.346),BEAN if i==2 else SALMON,Vector3.ZERO,.57,8)
        for d in [.142,-.035,-.196]:
            m.rod(Vector3(-.146,.409,d+.078),Vector3(.15,.408,d-.039),.018,WHITE,.008)

func _bridge(m,a,width):
    var n=polar(a,1.,0.)
    var d=polar(a+PI*.5,1.,0.)
    for i in 7:
        var q=n*(4.13+i*.168)
        var y=.016+.063*sin(i*.503)
        m.box(q+Vector3.UP*y,Vector3(.154,.122,width*2.),BAMBOO if i%2 else Color("b37342"),.018,Vector3(0.,-a,0.))
        for side in [-1.,1.]:
            m.rod(q+d*(width-.118)*side,q+d*(width-.118)*side+Vector3.UP*(y+.086),.04,GOLD)
    for side in [-1.,1.]:
        var start=n*4.111+d*width*side
        var end=start+n*1.164
        for p in [start,end]:
            m.rod(p,p+Vector3.UP*.218,.104,SOY)
            m.rod(p+Vector3.UP*.181,p+Vector3.UP*.247,.126,GOLD)
        m.rod(start+Vector3.UP*.133,end+Vector3.UP*.133,.059,BEAN)

func refresh(f,t):
    var st=f.show
    var ctr=view.pos(Pan.HUB)
    var o=f.items.loot
    var jewel=view.props.loot
    var speed=absf(st.spin)
    table.rotation.y=-st.turn
    for row in plates:
        var p=row[0]
        var a=row[1]
        p.position=polar(a,Pan.RING+smoothstep(1.16,2.76,speed)*.248,.204)
        p.rotation.z=.028*sin(t*3.7+a)+.039*speed
    var straining=0.
    for a in f.actors:
        if a.escaped:continue
        var body=view.burglars[a.id]
        if a.rim:
            body.position.y+=.177
            body.trunk.rotation.z+=a.tilt
        if o.fixed and a.drag_plate:
            var d=a.p.direction_to(o.p)
            straining=maxf(straining,smoothstep(0.,12.,a.drag_plate))
            body.pivot.rotation.y=atan2(d.x,d.y)
            body.trunk.rotation.x=.42+.066*cos(t*28.)
            body.trunk.rotation.z+=.09*sin(t*18.)
            for arm in body.arms:arm.rotation.x= -1.24+.147*sin(t*19.)
    for k in ["loot","cart","fruit"]:
        var it=f.items[k]
        if it.owner<0 and not it.air and Pan.aboard(it.p) and not it.get("fixed",false):view.props[k].position.y+=.191
    var attached=o.fixed
    mount.position=ctr+polar(st.turn+Pan.FIRST,st.radius,.151)
    mount.rotation.y=-st.turn
    mount.rotation.z=.034*sin(15.*t)*smoothstep(1.15,1.81,speed)
    var guard=smoothstep(.337,.753,speed) if attached else 0.
    for i in claws.size():
        claws[i].rotation.x=.853*(1.-guard)-.226*guard+straining*(.426+.19*sin(t*23.+i))
    if attached:
        view.cast.shadow(jewel,false)
        jewel.rotation.y=-st.turn*2.5
        jewel.scale=Vector3.ONE*(1.136+.04*sin(t*6.37))
        jewel.position.y+=.227*straining
        jewel.rotation.z+=.274*straining*sin(t*29.)
    else:jewel.scale=Vector3.ONE
    lamp.position=jewel.position+Vector3.UP*.921
    lamp.light_energy=.596+.201*cos(4.44*t) if attached else 1.631*(1.-smoothstep(0.,32.,f.tick-st.launch))
    for i in trails.size():
        var streak=trails[i]
        streak.visible=attached and speed>.666
        if streak.visible:
            var a=st.turn+Pan.FIRST-(.128+.043*i)*signf(st.spin)
            var r=st.radius+.327*sin(7.33*i)
            var y=.358+.061*(i%4)
            var p=ctr+polar(a,r,y)
            var q=ctr+polar(a-.087*st.spin,r,y)
            view._line(streak,p,q,maxf(.006,(1.-i*.089)*.036*speed))
        var ray=crown[i]
        var u=(f.tick-st.launch)/21.
        ray.visible=u>=0. and u<1.
        if ray.visible:
            var d=polar(i*TAU/10.,1.,.21)
            var p=view.pos(st.origin,.471)+d*(.46+u*.99)
            view._line(ray,p,p+d*(.439-.41*u),.082*(1.-u))
    var time=maxi(st.knife,st.contact)
    for i in 14:
        var u=(f.tick-time)/18.
        var streak=noise[i]
        streak.visible=u>=0. and u<1.
        if streak.visible:
            var dir=polar(i*2.399,1.,sin(PI*u)*.32)
            var p=view.pos(st.slice if st.knife>st.contact else st.burst,.171)+dir*(.27+u*.633)
            view._line(streak,p,p+dir*(.19-.15*u),.063*(1.-u))
        u=(f.tick-st.splash)/22.
        gush[i].visible=u>=0. and u<1.
        if gush[i].visible:
            gush[i].position=view.pos(st.jump,.015)+polar(i*1.623,.116+u*.716,sin(PI*u)*(.533+.26*cos(i)))
            gush[i].scale=Vector3.ONE*(1.-.972*u)
