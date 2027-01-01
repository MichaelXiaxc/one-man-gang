extends "res://boat_props.gd"
const Post=preload("res://mailboat.gd")
var tram
var line
var jaws=[]
var drift
var paper=[]
func build(k,s):
    super.build(k,s)
    var station=Clay.new()
    var a=view.pos(Post.GANTRY,3.29)
    var b=view.pos(Post.BAG,3.29)
    for p in [a,b]:
        var foot=Vector3(p.x+.821,0.,p.z-.521)
        station.box(foot+Vector3.UP*.241,Vector3(.594,.482,.587),INK,.084)
        station.rod(foot,foot+Vector3.UP*3.414,.149,RED,.087)
        for j in 5:
            var q=foot+Vector3.UP*(.753+.485*j)
            station.rod(q,q+Vector3.UP*.181,.15-j*.01,WHITE)
        station.rod(foot+Vector3.UP*3.318,p,.135,RED)
        station.rod(foot+Vector3.UP*2.215,p,.074,INK)
        station.rod(p,p+Vector3.UP*.132,.196,GOLD)
        station.oval(foot+Vector3.UP*3.43,Vector3.ONE*.152,GOLD)
    for side in [-1.,1.]:
        var l=Vector3(.082*side,0.,.09*side)
        station.rod(a+l,b+l,.03,INK)
        station.rod(a+l+Vector3.UP*.024,b+l+Vector3.UP*.024,.018,WHITE)
    for i in 7:
        var p=Vector3(1.798,.041,-1.828+.189*i)
        station.rod(p-Vector3.RIGHT*.833,p+Vector3.RIGHT*.833,.082,SEA if i%2 else SKY)
    for v in [-1.,1.]:
        station.box(Vector3(1.823+v*.841,.099,-1.264),Vector3(.143,.183,1.591),GOLD,.051)
    for i in 3:
        var p=Vector3(-.81+i*.542,.042,.77)
        station.box(p,Vector3(.422,.089,.31),WHITE,.04,Vector3(0.,i*.2,0.))
        station.box(p+Vector3(-.062,.048,.0),Vector3(.087,.024,.317),RED,.012)
    k._batch(k,station)
    tram=k._node(k)
    var shell=Clay.new()
    shell.box(Vector3.ZERO,Vector3(.621,.428,.617),RED,.073)
    shell.box(Vector3(0.,-.093,0.),Vector3(.643,.103,.634),WHITE,.021)
    for side in [-1.,1.]:
        var q=Vector3(.193*side,.163,0.)
        shell.rod(q-Vector3.BACK*.247,q+Vector3.BACK*.247,.137,INK)
        shell.rod(q-Vector3.BACK*.281,q+Vector3.BACK*.277,.093,GOLD)
    shell.oval(Vector3(0.,.285,0.),Vector3(.119,.174,.117),GOLD)
    k._batch(tram,shell)
    line=k._box(k,Vector3.ZERO,Vector3.ONE,INK)
    for side in [-1.,1.]:
        var arm=Clay.new()
        arm.rod(Vector3.ZERO,Vector3(side*.25,-.217,0.),.042,INK)
        arm.rod(Vector3(side*.25,-.217,0.),Vector3(side*.204,-.365,0.),.051,GOLD,.023)
        jaws.append(k._batch(k,arm))
    drift=k._node(k)
    var crate=Clay.new()
    crate.box(Vector3(0.,.184,0.),Vector3(.713,.481,.675),Color("d69551"),.072)
    crate.box(Vector3(0.,.241,0.),Vector3(.141,.412,.691),RED,.02)
    crate.box(Vector3(.16,.434,0.),Vector3(.22,.043,.273),WHITE,.017)
    k._batch(drift,crate)
    for i in 6:paper.append(k._box(k,Vector3.ZERO,Vector3(.188,.028,.111),FOAM,true))

func refresh(f,t):
    super.refresh(f,t)
    var st=f.show
    var car=view.car
    drift.position=view.pos(st.carton,-.187+.04*sin(4.*t))
    drift.rotation=Vector3(.071*sin(t*4.),t*1.15,.093*sin(t*4.+1.04))
    tram.position=view.pos(st.hook,3.203)
    var sway=.113*sin(t*6.14)
    var p=view.pos(st.hook,2.324-st.lift*1.201)
    var jaw=1.-smoothstep(0.,8.,f.tick-Post.DISPATCH)
    p.y+=.043*cos(t*8.)
    view._line(line,tram.position,p,.05)
    for i in 2:
        jaws[i].position=p
        jaws[i].rotation.z=sway+(i*2.-1.)*.871*(1.-jaw)
    if f.tick<Post.DISPATCH:
        view.props.loot.position.y=p.y-.982
        view.props.loot.rotation.z=sway
    for i in paper.size():
        var u=fposmod(i*.478+t*.923,1.)
        paper[i].position=drift.position+Vector3(sin(i*4.1),.079,cos(i*4.1))*(.43+.414*u)
        paper[i].scale=Vector3.ONE*maxf(.016,sin(u*PI))
