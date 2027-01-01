extends "res://kiln_props.gd"
const Wash=preload("res://splice.gd")
const NICKEL=Color("456076")
const DEEP=Color("12565c")
const DUSK=Color("017997")
const SKY=Color("74d4e6")
const RED=Color("ef5244")
const WHITE=Color("fff6dd")
const LAMP=Color("ffbd32")
var pipe=preload("res://spout.gd").new()
var trim=[]
var belt=[]
var cap=[]
var drips=[]
var ting
var water
var stream=[]
var lips=[]
var jets=[]

func build(k,s):
    super.build(k,s)
    pipe.build(k,["jet"])
    var m=Clay.new()
    var top=view.pos(Wash.SLAB.get_center())
    m.box(top+Vector3.UP*.287,Vector3(3.933,.575,1.658),DEEP,.106)
    m.box(top+Vector3.UP*.647,Vector3(3.921,.201,1.661),DUSK,.106)
    m.box(top+Vector3.UP*.733,Vector3(3.826,.089,1.549),SKY,.055)
    for i in 10:
        var a=top+Vector3(.368*(i-4.5),.81,.0)
        m.rod(a-Vector3.BACK*.687,a+Vector3.BACK*.688,.163,FOAM if i%2 else NICKEL,-1.,10)
        m.rod(a+Vector3.BACK*.667,a+Vector3.BACK*.769,.096,BRASS)
        m.rod(a+Vector3.BACK*.752,a+Vector3.BACK*.79,.057,GOLD)
    for i in 5:
        var x=top.x+.672*(i-2.)
        var c=Clay.new()
        for j in 4:
            c.rod(Vector3.UP*j*.044,Vector3.UP*(j*.044+.065),.281,WHITE,.302,21)
            c.loop(Vector3.UP*(j*.044+.061),.282,.015,BLUE)
        c.loop(Vector3.UP*.185,.153,.021,JADE)
        c.oval(Vector3.UP*.193,Vector3(.113,.034,.113),BLUE)
        var dish=k._batch(k,c)
        dish.position=Vector3(x,1.116,top.z)
        trim.append(dish)
    var p=view.pos(Wash.STONE)
    m.rod(p,p+Vector3.UP*.151,.825,DUSK,.796,8)
    m.rod(p+Vector3.UP*.141,p+Vector3.UP*.186,.789,INK,.775,8)
    for i in 8:
        var v=Vector3(sin(TAU*i/8.),.0,cos(TAU*i/8.))
        m.oval(p+v*.703+Vector3.UP*.182,Vector3.ONE*.041,GOLD)
    var rack=view.pos(Wash.SOUTH.get_center())
    for side in [-1.,1.]:
        var base=rack+Vector3.RIGHT*side*.951
        m.box(base+Vector3.UP*.457,Vector3(.768,.984,.591),DEEP,.078)
        m.box(base+Vector3.UP*.922,Vector3(.801,.334,.624),DUSK,.073)
        m.box(base+Vector3(.0,.691,.301),Vector3(.57,.273,.04),NICKEL,.014)
        var l=base+Vector3(.0,.665,.334)
        m.oval(l,Vector3(.108,.108,.051),WHITE)
        var pole=rack+Vector3.RIGHT*.631*side
        m.rod(pole,pole+Vector3.UP*1.285,.104,SKY)
        for j in 6:m.rod(pole+Vector3.UP*(.052+j*.182),pole+Vector3.UP*(.147+j*.182),.122,WHITE)
    m.rod(rack+Vector3(-1.318,1.193,.0),rack+Vector3(1.318,1.193,.0),.112,NICKEL)
    for j in 10:
        var hanger=rack+Vector3(.249*(j-4.5),1.191,.0)
        var pin=Clay.new()
        pin.rod(Vector3.ZERO,Vector3.DOWN*.287,.087,WHITE if j%2 else MINT)
        pin.rod(Vector3.DOWN*.166,Vector3.DOWN*.227,.092,DUSK)
        var n=k._batch(k,pin)
        n.position=hanger
        cap.append(n)
    for rect in [Wash.Yard.SHORT_DIVIDER,Wash.Yard.LOW_BAR]:
        var mid=view.pos(rect.get_center())
        m.box(mid+Vector3.UP*.163,Vector3(rect.size.x,.326,.179),WOOD,.035)
        for side in [-1.,1.]:
            var pole=mid+Vector3.RIGHT*side*(rect.size.x*.5-.071)
            m.rod(pole,pole+Vector3.UP*.662,.096,WOOD)
            m.rod(pole+Vector3.UP*.543,pole+Vector3.UP*.689,.106,BRASS)
            m.oval(pole+Vector3.UP*.725,Vector3.ONE*.111,GOLD)
        for j in 16:
            var l=mid+Vector3((j-7.5)*rect.size.x/16.,.384,.0)
            m.box(l,Vector3(rect.size.x/16.,.214,.247),RED if j%2 else WHITE,.021)
    p=view.pos(Wash.BELT.get_center())
    m.box(p+Vector3.UP*.023,Vector3(2.347,.046,2.48),NICKEL,.021)
    for side in [-1.,1.]:
        var face=p+Vector3(.0,.078,1.182*side)
        m.box(face,Vector3(2.354,.126,.137),BRASS,.034)
        for j in 13:m.oval(face+Vector3((j-6)*.178,.054,.0),Vector3.ONE*.039,MILK)
    var link=Clay.new()
    link.rod(Vector3(0.,.0,-1.066),Vector3(0.,0.,1.066),.098,INK,-1.,9)
    for j in 7:
        var arc=Vector3(.0,.0,.298*(j-3))
        link.rod(arc-Vector3.BACK*.113,arc+Vector3.BACK*.113,.101,NICKEL,-1.,9)
        link.rod(arc+Vector3(.0,.102,-.113),arc+Vector3(.0,.102,.091),.016,GOLD)
    for j in 11:
        var piece=k._batch(k,link)
        piece.position=p+Vector3(.2032*(j-5),.061,.0)
        belt.append(piece)
    var mist=Clay.new()
    mist.oval(Vector3.ZERO,Vector3(.053,.107,.052),MINT,Vector3(.723,.2,.1))
    mist.oval(Vector3(.014,.041,.0),Vector3.ONE*.055,FOAM)
    for j in 32:drips.append(k._batch(k,mist))
    k._batch(k,m)
    ting=view._light(k,Vector3.ZERO,GOLD,.0,2.17)
    water=view._light(k,Vector3.ZERO,SKY,.0,2.613)

func refresh(f,t):
    super.refresh(f,t)
    var st=f.show
    var g=f.items.jet
    pipe.flow(g,"jet",t)
    water.position=view.pos(g.end,.816)
    water.light_energy=.642 if g.wet else .0
    for i in belt.size():belt[i].rotation.z=-f.tick*.421+i*.281
    for j in trim.size():
        var x=fposmod(.734*j+t*.751,3.67)/3.67
        trim[j].position.x=Wash.SLAB.get_center().x+(x-.5)*3.67
        trim[j].position.y=.971+.031*sin(x*68.2)
        trim[j].rotation.y=x*TAU
        trim[j].scale=Vector3.ONE*maxf(.012,smoothstep(0.,.071,x)*(1.-smoothstep(.929,1.,x)))
    var age=f.tick-st.racks[1]
    for i in cap.size():
        cap[i].rotation.x=sin(PI*clampf(age/28.,.0,1.))*(1.+.25*sin(age*.31+i*.77))
    for a in f.actors:
        var b=view.burglars[a.id]
        b.trunk.rotation.z-=a.jet.x*a.wet*.34
        b.mask.rotation.y-=.215*a.wet
        if a.tail>.015 and a.duck<=.0:b.trunk.rotation.x+=a.tail*.361
    for i in drips.size():
        var n=drips[i]
        var j=i%f.actors.size()
        var a=f.actors[j]
        var u=fposmod(t*2.166+i*.282,1.)
        n.visible=a.wet>.141 and not a.escaped
        if n.visible:
            n.position=view.pos(a.p+a.jet*u*.57+Vector2.from_angle(i*3.45)*.341,.282+.721*sin(u*PI)+.312*cos(i))
            n.scale=Vector3.ONE*a.wet*(1.23-u)
    ting.position=view.pos(st.gold,.922)
    ting.light_energy=2.18*(1.-smoothstep(.0,35.,f.tick-st.mended))
