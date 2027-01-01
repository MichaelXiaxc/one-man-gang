extends RefCounted
## Travelling lost-property counter. The red cam under the floor only
## lifts when the car touches the coiled buffer. Its first delivery
## (two luggage claim checks) shows the reach of the side throw.
const P=preload("res://porter.gd")
const Clay=preload("res://cast_mesh.gd")
const IRON=Color("152a3a")
const INK=Color("091629")
const OIL=Color("704029")
const OAK=Color("935338")
const SLATE=Color("3d6570")
const BRASS=Color("cd8734")
const SHINE=Color("ffe097")
const SAND=Color("ffeeb6")
const SILVER=Color("a7d6d2")
const WINE=Color("7a2030")
const LEATHER=Color("c43829")
const TURQ=Color("177571")
const MILK=Color("fff2cd")
const FIRE=Color("ff6933")
const MINT=Color("63ffbc")
var k
var view
var whole
var truck
var table
var wheels=[]
var springs=[]
var chits=[]
var tell=[]
var lever
var sparks=[]
func build(factory,_s):
    k=factory
    view=k.view
    whole=k._node(k)
    var ties=Clay.new()
    var mid=(P.WEST+P.EAST)*.5
    var len=P.EAST-P.WEST+2.56
    ties.box(Vector3(mid,.023,P.Z),Vector3(len,.05,1.303),IRON,.024)
    ties.box(Vector3(mid,.052,P.Z),Vector3(len-.1,.028,1.18),TURQ)
    for i in 22:
        var x=mid+(i-10.5)*.557
        ties.box(Vector3(x,.075,P.Z),Vector3(.169,.069,1.19),SLATE,.014)
        for j in [-1,1]:
            ties.box(Vector3(x,.107,P.Z+j*.53),Vector3(.117,.042,.105),BRASS,.009)
    for j in [-1.,1.]:
        var z=P.Z+j*.383
        ties.box(Vector3(mid,.121,z),Vector3(len,.072,.126),INK)
        ties.box(Vector3(mid,.165,z),Vector3(len-.09,.039,.085),SILVER)
        ties.box(Vector3(mid,.061,P.Z+j*.654),Vector3(len,.062,.04),BRASS)
        var stop=P.EAST if j>0 else P.WEST
        var edge=stop+j*1.402
        ties.box(Vector3(edge,.346,P.Z),Vector3(.237,.662,1.38),INK,.042)
        ties.box(Vector3(edge,.656,P.Z),Vector3(.263,.12,1.404),LEATHER,.026)
        for h in 3:ties.box(Vector3(edge,.719,P.Z+(h-1)*.428),Vector3(.201,.018,.191),SAND,.006,Vector3(0,.32,0))
        var coil=Clay.new()
        for t in [-1.,1.]:
            var zh=t*.34
            coil.rod(Vector3(0,0,zh),Vector3(-.426*j,0,zh),.085,BRASS)
            for a in 3:coil.loop(Vector3(-j*(a*.111+.078),0.,zh),.119,.028,SILVER,Vector3(0.,0.,PI*.5),10)
        coil.box(Vector3(-j*.387,0.,0.),Vector3(.098,.383,1.123),WINE,.025)
        coil.box(Vector3(-j*.432,.045,0.),Vector3(.055,.286,1.023),FIRE,.016)
        var joint=k._batch(whole,coil)
        joint.position=Vector3(edge,.369,P.Z)
        springs.append(joint)
    k._batch(whole,ties)
    truck=k._node(whole)
    var deck=Clay.new()
    deck.box(Vector3(0,.345,0),Vector3(1.995,.219,1.156),WINE,.045)
    deck.box(Vector3(0,.43,0),Vector3(2.041,.092,1.204),BRASS,.03)
    for x in [-.678,.678]:
        var wheel=Clay.new()
        for side in [-1.,1.]:
            var t=side*.51
            wheel.rod(Vector3(0,0,t-side*.199),Vector3(0,0,t+side*.089),.192,INK,-1.,12)
            wheel.rod(Vector3(0,0,t+side*.09),Vector3(0,0,t+side*.14),.145,BRASS,-1.,12)
            wheel.box(Vector3(0,0,t+side*.147),Vector3(.23,.06,.055),IRON,.008)
            wheel.rod(Vector3(0,0,t+side*.154),Vector3(0,0,t+side*.183),.065,SHINE)
        var w=k._batch(truck,wheel)
        w.position=Vector3(x,.353,0)
        wheels.append(w)
    deck.rod(Vector3(-1.057,.458,.534),Vector3(1.057,.458,.534),.071,SILVER)
    for x in [-.936,.936]:
        for z in [-.5,.5]:
            deck.rod(Vector3(x,.34,z),Vector3(x,.695,z),.071,BRASS)
            deck.oval(Vector3(x,.697,z),Vector3(.094,.088,.094),SHINE)
        deck.box(Vector3(x,.586,0),Vector3(.102,.124,1.121),LEATHER,.03)
        tell.append(k._box(truck,Vector3(x,.663,0),Vector3(.107,.041,.5),SAND,true))
        deck.rod(Vector3(x,.316,-.534),Vector3(x,.499,.11),.076,FIRE)
    k._batch(truck,deck)
    var face=Clay.new()
    face.box(Vector3(0,.025,-.533),Vector3(1.81,.114,1.111),LEATHER,.04)
    face.box(Vector3(0,.089,-.533),Vector3(1.71,.035,.975),WINE,.027)
    for i in 9:
        face.box(Vector3((i-4)*.185,.116,-.533),Vector3(.157,.028,.946),BRASS if i==0 or abs(i-4)==4 else SAND,.012)
    face.box(Vector3(0,.175,-1.084),Vector3(1.857,.21,.084),LEATHER,.022)
    face.box(Vector3(0,.312,-1.086),Vector3(1.862,.052,.093),SHINE,.014)
    for x in [-.553,.553]:face.box(Vector3(x,.125,-.536),Vector3(.077,.035,1.037),LEATHER,.013)
    # Worn rubber soles in the varnish, split where the planks meet.
    for side in [-1.,1.]:
        var foot=Vector3(side*.263,.138,-.51+side*.081)
        for q in 4:
            var p=foot+Vector3(side*.009*q,.0,(q-1)*.083)
            face.oval(p,Vector3(.117 if q>0 else .089,.011,.022),OIL if q%2 else OAK,Vector3(.0,side*.18,.0),.722,9)
        face.oval(foot+Vector3(.0,.0,-.214),Vector3(.084,.012,.082),OIL,Vector3.ZERO,.755,10)
    table=k._batch(truck,face)
    table.position=Vector3(0,.466,.532)
    lever=k._box(truck,Vector3(0,.38,-.321),Vector3(.883,.213,.137),FIRE)
    for j in 2:
        var c=Clay.new()
        c.box(Vector3.ZERO,Vector3(.741,.033,.416),MILK,.021)
        c.box(Vector3(-.19,.024,0),Vector3(.041,.022,.321),LEATHER)
        for a in 3:c.box(Vector3(.085,.026,(a-1)*.072),Vector3(.293-.046*a,.021,.031),TURQ)
        chits.append(k._batch(whole,c))
    for i in 6:
        var e=k._box(whole,Vector3.ZERO,Vector3(.091,.069,.302),MILK,true)
        sparks.append(e)
func refresh(f,_t):
    var st=f.show
    whole.visible=st.has("shuttle")
    if not whole.visible:return
    var age=f.tick-st.tipped
    var puff=1.-smoothstep(4.,23.,age)
    var flip=smoothstep(-1.,4.,age)*puff
    var landing=f.tick-st.boarded
    var jig=sin(landing*.47)*(1.-smoothstep(0.,22.,landing))
    truck.position=view.pos(P.point(st),.013*sin(st.grind*8.34))
    for w in wheels:w.rotation.z=-st.odometer/.192
    table.rotation.x=flip*1.07-jig*.125
    lever.scale.y=1.+flip*3.77
    lever.position.y=.38+flip*.377
    for i in 2:
        var station=P.WEST if i==0 else P.EAST
        var d=absf(st.shuttle-station)
        springs[i].scale.x=1.-.36*(1.-smoothstep(0.,.159,d))*(.3+.7*puff)
        k._tint(tell[i],MINT if st.platform else (FIRE if flip>.185 else SHINE))
        var after=0 if st.chit<0 else f.tick-st.chit
        var u=clampf(after/(39.+i*6.),0.,1.)
        var dx=(i-.5)*.685
        var y=.655+sin(u*PI)*2.263-.55*u
        var z=P.Z+lerpf(-.01,4.4+i*.726,u)
        chits[i].visible=after<80
        if chits[i].visible:
            chits[i].scale=Vector3.ONE*(1.-smoothstep(62.,80.,after))
            var extra=0. if after==0 else (.418 if i==1 else -.812)*sin(PI*u)
            chits[i].position=Vector3((st.shuttle if after==0 else st.station)+dx*(1.+u)+extra,y,z)
            chits[i].rotation=Vector3(u*TAU,.342-i*.857+u*4.,sin(PI*u*3.)*.406)
    for i in sparks.size():
        var e=sparks[i]
        e.visible=age<15
        if not e.visible:continue
        var v=age/15.
        var side=1. if st.shuttle>0 else -1.
        var dv=Vector3(side*(i-3)*.18,.926+.151*i,(i-2.5)*.671)
        e.position=truck.position+Vector3(side*1.06,.47,0.)+dv*v
        e.scale=Vector3.ONE*(1.-v)
        e.rotation.x=i*.624+v*.98
