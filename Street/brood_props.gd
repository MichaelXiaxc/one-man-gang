extends RefCounted
## The feed is visible at every link: the burst grain sacks, dusty soles,
## bitten kernels in each print, bobbing deck and finally the beaks.
const Clay=preload("res://cast_mesh.gd")
const Flock=preload("res://brood.gd")
const WOOD=Color("a45829")
const TEAL=Color("116963")
const AQUA=Color("31b9ab")
const RED=Color("d33b26")
const CREAM=Color("ffeec6")
const INK=Color("463128")
const GOLD=Color("f79414")
const PEARL=Color("fff5c7")
const ROPE=Color("f1b656")
const SURF=Color("c6fffb")
var view
var board
var marks=[]
var corn=[]
var water=[]
var ripples=[]
var tethers=[]
var magnet

func build(k,_s):
    view=k.view
    var m=Clay.new()
    for i in 7:
        var x=(i-3)*.42
        var p=Vector3(x,0.,.018*sin(i*6.97))
        m.box(p,Vector3(.418,.163,2.153+.063*cos(i*2.72)),TEAL if i%3==0 else AQUA if i%3==1 else Color("61d8bf"),.054)
        for side in [-1,1]:
            var peg=p+Vector3(0.,.08,side*.765)
            m.rod(peg,peg+Vector3.UP*.023,.052,INK)
            m.rod(peg+Vector3.UP*.02,peg+Vector3.UP*.03,.036,CREAM)
            m.box(p+Vector3(.0,.079,side*.965),Vector3(.306,.019,.092),CREAM,.009)
    for side in [-1,1]:
        var p=Vector3(-1.48,-.087,side*.766)
        m.rod(p,p+Vector3.RIGHT*2.96,.129,WOOD)
        for signum in [-1,1]:
            var knot=Vector3(signum*1.51,-.01,side*.766)
            m.rod(knot-Vector3.UP*.169,knot+Vector3.UP*.18,.094,RED)
            for j in 3:
                m.loop(knot+Vector3.UP*(.023+j*.047),.095,.029,ROPE)
            m.rod(knot+Vector3.UP*.168,knot+Vector3.UP*.189,.072,PEARL)
        m.cord([Vector3(side*1.511,.09,-.769),Vector3(side*1.527,.029,0.),Vector3(side*1.511,.09,.769)],.043,ROPE)
        var h=Vector3(0.,.04,side*1.056)
        m.cord([h-Vector3.RIGHT*.42,h+Vector3(-.296,.0,side*.182),h+Vector3(.296,.0,side*.182),h+Vector3.RIGHT*.42],.057,RED)
        m.rod(h+Vector3(-.223,.0,side*.182),h+Vector3(.223,.0,side*.182),.062,PEARL)
    board=k._batch(k,m)
    # A little enamel farm logo bolted across the corrugations of the van.
    var badge=Clay.new()
    badge.oval(Vector3.ZERO,Vector3(1.084,.053,.924),TEAL,Vector3.ZERO,.842,32)
    badge.oval(Vector3.UP*.048,Vector3(.977,.033,.826),PEARL,Vector3.ZERO,.85,32)
    badge.oval(Vector3.UP*.065,Vector3(.925,.032,.774),TEAL,Vector3.ZERO,.85,32)
    for i in 3:
        var p=Vector3((i-1)*.466,.119,-.127 if i!=1 else -.31)
        badge.oval(p,Vector3(.236,.073,.274),Color("ffdd20"),Vector3.ZERO,.91,12)
        for j in [-1,1]:badge.oval(p+Vector3(.092*j,.066,-.046),Vector3(.043,.027,.052),INK,Vector3.ZERO,1.,7)
        badge.oval(p+Vector3(.0,.095,.07),Vector3(.12,.036,.07),Color("f46612"),Vector3.ZERO,.85,9)
    for j in 3:
        var p=Vector3(.0,.161,.139+.129*j)
        badge.box(p,Vector3(1.4-.143*j,.08,.127),ROPE if j!=1 else WOOD,.032)
    badge.box(Vector3(-.227,.192,.276),Vector3(.372,.063,.385),RED,.031)
    for i in 2:
        badge.box(Vector3(-.301+i*.161,.225,.268),Vector3(.063,.023,.369),CREAM,.009)
        badge.box(Vector3(-.224,.228,.191+i*.161),Vector3(.359,.027,.063),CREAM,.009)
    magnet=k._batch(k,badge)
    magnet.position=Vector3(-9.997,2.46,6.26)
    var farm=Clay.new()
    for i in 3:_sack(farm,Flock.SEED[i],i)
    # Cracked egg shells, shed feathers and a scruffy bed of straw.
    var nest=view.pos(Flock.NEST+Vector2(.338,-.306))
    farm.oval(nest+Vector3.UP*.021,Vector3(1.04,.045,.619),TEAL,Vector3.ZERO,.89,18)
    for j in 49:
        var angle=j*TAU/49.
        var axis=Vector3(cos(angle),0.,sin(angle))
        var side=Vector3(-axis.z,0.,axis.x)
        var p=nest+axis*Vector3(.967,.0,.56)*(.82+.129*sin(9.12*j))+Vector3.UP*(.069+.038*cos(9.2*j))
        farm.rod(p-side*.228,p+side*.198,.056,[WOOD,TEAL,ROPE,AQUA][j%4],.021,5)
    for x in [-.549,.043,.431]:
        var p=nest+Vector3(x,.061,-.15+.171*sin(x*10.))
        farm.loft(p,[[-.06,.089,.09],[.04,.171,.143],[.167,.147,.126]],PEARL,Vector3(-.46,x,-x))
        for j in 3:farm.oval(p+Vector3(-.052+j*.073,.194,.0),Vector3(.048,.054,.05),CREAM)
    k._batch(k,farm)
    var sole=Clay.new()
    sole.oval(Vector3(.0,.014,-.077),Vector3(.137,.026,.077),WOOD,Vector3.ZERO,.61,6)
    sole.oval(Vector3(.0,.024,.086),Vector3(.171,.039,.093),PEARL,Vector3.ZERO,.66,7)
    for j in 5:
        var p=Vector3(cos(j*2.9)*.168,.056,sin(j*1.44)*.129)
        sole.oval(p,Vector3(.059,.046,.079),GOLD if j%2==0 else PEARL,Vector3(0.,j*2.16,0.),.93,5)
    var master=k._batch(k,sole)
    for j in 117:
        var foot=master if j==0 else master.duplicate()
        if j!=0:k.add_child(foot)
        foot.cast_shadow=0
        marks.append(foot)
    var grain=Clay.new()
    grain.oval(Vector3.ZERO,Vector3(.062,.093,.081),GOLD,Vector3(.134,.27,-.368),.74,6)
    grain.oval(Vector3(-.023,.015,.013),Vector3(.043,.082,.045),PEARL,Vector3.ZERO,.96,6)
    for j in 24:corn.append(k._batch(k,grain))
    var spray=Clay.new()
    spray.oval(Vector3.ZERO,Vector3(.071,.081,.133),SURF,Vector3.ZERO,.876,6)
    for j in 38:water.append(k._batch(k,spray))
    var ripple=Clay.new()
    for j in 12:
        if j%4==3:continue
        var a=j*PI/6.
        ripple.rod(Vector3(cos(a),.0,sin(a)),Vector3(cos(a+.541),.0,sin(a+.541)),.05,SURF,.036,5)
    for j in 6:
        ripples.append(k._batch(k,ripple))
        tethers.append(k._box(k,Vector3.ZERO,Vector3.ONE,ROPE))

func _sack(m,at,i):
    var p=view.pos(at)+Vector3(-.493 if i==1 else .386,.20,-.127)
    var spin=Vector3(-1.27,.849 if i==1 else -.931,0.)
    var axis=Basis.from_euler(spin)
    m.loft(p,[[-.441,.29,.24],[-.36,.39,.32],[.127,.372,.305],[.334,.226,.199],[.39,.306,.247]],CREAM,spin,.74)
    for j in 2:
        var start=.127*j-.219
        m.loft(p,[[start,.402,.324],[start+.068,.399,.328]],RED,spin,.75)
    var lid=p+axis.y*.385
    m.rod(lid,lid+axis.y*.044,.222,WOOD)
    m.loop(lid,.258,.049,ROPE,spin)
    var center=view.pos(at)+Vector3(.0,.0,.138)
    for j in 66:
        var length=.882*pow(j/65.,.641)
        var h=maxf(.044,.248-length*.312)
        var dir=Vector3(cos(j*2.396),0.,sin(j*2.396))
        var q=center+dir*length+Vector3.UP*h
        m.oval(q,Vector3(.097,.063,.127),[ROPE,GOLD,PEARL,Color("efac17")][j%4],Vector3(.1,j*.635,.3),.77,6)

func refresh(f,t):
    var st=f.show
    var tick=f.tick
    magnet.transparency=.83 if f.actors.any(func(a):return a.p.x< -7.93 and a.p.y>2.65 and a.p.y<5.) else .0
    var speed=st.v.length()
    board.position=view.pos(st.board,.004+.013*sin(t*4.133))
    board.rotation=Vector3(.012*sin(t*4.37)+st.v.y*.004,0.,.009*cos(t*5.937)-st.v.x*.004)
    var used=0
    for d in st.tracks:
        if d.eaten>=3:continue
        var node=marks[used]
        used+=1
        var dt=tick-d.t
        node.visible=true
        var p=Flock.spot(st,d)+d.d.orthogonal()*(.11 if d.age%2 else -.11)
        node.position=view.pos(p,.133 if d.wood else .021)
        node.rotation.y=atan2(d.d.x,d.d.y)
        node.scale=Vector3.ONE*(1.-.222*d.eaten)*(.974+.468*exp(-dt*.167))
    for i in range(used,marks.size()):marks[i].visible=false
    for i in 3:
        var key=Flock.BIRDS[i]
        var o=f.items[key]
        if o.hidden:continue
        var duck=view.props[key]
        var leap=(tick-o.hopping)/20. if o.hopping>=0 else 0.
        var peck=tick-o.peck
        var nod=sin(PI*clampf(peck/9.,0.,1.))
        duck.scale=Vector3.ONE*(1.269-.421*pow(leap,3.))
        duck.rotation.x=.468*nod-.63*sin(leap*TAU)
        duck.rotation.z=.086*sin(t*7.933+i*3.)+.139*nod
        if o.hopping>=0:
            duck.position.y+=.556*smoothstep(0.,.91,leap) if f.items.loot.owner>=0 else 0.
            duck.rotation.y=atan2(duck.position.direction_to(view.props.loot.position).x,duck.position.direction_to(view.props.loot.position).z)
        view.tide_life.duckling(duck,tick,o.pace,.241*sin(t*5.079+i*2.1),i,o.travel)
    var squash=exp(-.142*(tick-st.jump))*sin(.434*(tick-st.jump))
    var basket=view.props.loot
    basket.scale=Vector3(1.+.111*squash,1.-.212*squash,1.+.111*squash)*(1.37 if f.items.loot.owner<0 else 1.123)
    view.tide_life.wicker(basket,maxf(0.,st.filled-1.+smoothstep(-1.,6.,tick-st.jump)),tick)
    if f.items.loot.owner<0 and not f.items.loot.air:
        if Flock.raft(st,f.items.loot.p):basket.position.y+=.113
        if Flock.wet(st,f.items.loot.p):basket.position.y-=.083+.05*sin(t*5.03)
    for j in corn.size():
        var dt=tick-st.grew
        var p=st.grain_at
        if j>=12:
            var o=f.items[Flock.BIRDS[j%3]]
            dt=tick-o.peck
            p=o.p+o.face*.226
        var u=(dt-(j%4))/24.
        corn[j].visible=u>=0. and u<1.
        if not corn[j].visible:continue
        var d=Vector2.from_angle(2.38*j)
        var factor=1. if j<12 else .56
        corn[j].position=view.pos(p+d*(.165+.66*u)*factor,.111+factor*sin(PI*u)*(.466+.161*(j%3)))
        corn[j].rotation=Vector3(j*2.1+u*7.38,u*3.,j)
        corn[j].scale=Vector3.ONE*factor*(1.-u*u)
    while tethers.size()<f.actors.size():
        for collection in [tethers,ripples]:
            var more=collection[0].duplicate()
            collection[0].get_parent().add_child(more)
            collection.append(more)
    for a in tethers:a.visible=false
    for a in ripples:a.visible=false
    for a in f.actors:
        if a.escaped or a.caught:continue
        var actor=view.burglars[a.id]
        if a.onboard:actor.position.y+=.104
        if a.wading:
            actor.position.y-=.184
            var w=ripples[a.id]
            w.visible=true
            w.position=view.pos(a.p,-.003)
            var r=.537+.069*sin(14.87*t+.36*a.id)
            w.scale=Vector3(r,.222,r)
        if a.dragging:
            var line=tethers[a.id]
            line.visible=true
            var q=a.p.clamp(st.board-Flock.HALF,st.board+Flock.HALF)
            var d=a.p.direction_to(st.board)
            var length=a.p.distance_to(q)
            var target=q if length>.223 else a.p+d*.37
            var hand=actor.position+view.pos(d)*.337+Vector3.UP*.773
            view._line(line,hand,view.pos(target,.123),.071)
            actor.rotation.y=atan2(d.x,d.y)
    for j in water.size():
        var u=fposmod(t*2.818+j*.38194,1.)
        var v=st.v.normalized()
        var p=st.board+Vector2((j%7-3)*.49,-signf(v.y)*1.169)
        p.y-=v.y*u*.437
        if absf(v.x)>absf(v.y):p=st.board+Vector2(-signf(v.x)*(1.416+u*.41),(j%7-3)*.346)
        var size=clampf(speed*.317,0.,1.)
        if j>=20:
            u=(tick-st.splash-(j%6))/26.
            p=st.splash_at+Vector2.from_angle(j*2.387)*(.113+u*.844)
            size=1. if u>=0. and u<1. else 0.
        water[j].visible=size>.004
        if not water[j].visible:continue
        water[j].position=view.pos(p,.018+sin(u*PI)*(.094+(j%4)*.104))
        water[j].scale=Vector3.ONE*size*(1.-u*u)
