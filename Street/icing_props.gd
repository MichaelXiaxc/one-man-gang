extends "res://festival.gd"
const Cake=preload("res://icing.gd")
const RUBY=Color("bd2051")
const ROSE=Color("fa789d")
const SUGAR=Color("fff4f0")
const TART=Color("ac573a")
const BLUE=Color("48bcc3")
var specks=[]
var lines=[]
var mess=[]
var crumb=[]
var petals=[]
var pedestal
func _curb(m,r,side):
    var count=roundi(r.size.x/.944)
    var span=r.size.x/count
    var z=r.get_center().y
    var left=r.position.x
    for j in count:
        var p=Vector3(left+(j+.5)*span,0,z)
        var colour=ROSE if (j+side)%2==0 else SUGAR
        m.box(p+Vector3.UP*.107,Vector3(span-.024,.194,.642),TART,.063)
        m.box(p+Vector3.UP*.211,Vector3(span-.017,.141,.655),MILK,.051)
        m.box(p+Vector3.UP*.291,Vector3(span-.012,.109,.66),RUBY,.035)
        m.box(p+Vector3.UP*.363,Vector3(span-.006,.132,.681),colour,.059)
        m.box(p+Vector3.UP*.433,Vector3(.076,.025,.659),RUBY if j%2 else GOLD,.01,Vector3(.0,.349 if side else -.349,.0))
        for sign_z in [-1.,1.]:
            for k in 4:
                var c=p+Vector3((k-1.5)*span*.227,.381,.319*sign_z)
                m.oval(c,Vector3(.128,.054+k%2*.037,.044),colour,Vector3.ZERO,.91,8)
    var base=Vector3(r.end.x-.213 if side else r.position.x+.213,.0,z)
    m.rod(base+Vector3.UP*.023,base+Vector3.UP*.451,.479,RUBY,-1.,15)
    for j in 10:
        var p=base+Vector3(cos(.628*j)*.309,.478,sin(.628*j)*.309)
        m.oval(p,Vector3(.153,.179,.131),SUGAR if j%2 else MILK)
    var stalk=base+Vector3.UP*.709
    m.oval(stalk,Vector3(.218,.231,.216),RED)
    m.oval(stalk+Vector3(-.104,.118,.101),Vector3(.045,.043,.086),MILK)
    m.rod(stalk,stalk+Vector3(.122,.414,.069),.031,TEAL)
    m.oval(stalk+Vector3(.219,.319,.061),Vector3(.187,.047,.069),AQUA,Vector3(0,0,.179))
    for j in 7:
        var a=PI*(j-3.)/9.
        var p=base+Vector3(cos(a)*(1.915 if side else -1.915),.064,sin(a)*1.915)
        m.box(p,Vector3(.087,.025,.351),MILK if j%2 else GOLD,.011,Vector3(.0,a if not side else -a,.0))
func _plate(m):
    var p=view.pos(Cake.BOARD)
    m.rod(p+Vector3.UP*.028,p+Vector3.UP*.127,.531,INK,.508,17)
    m.rod(p+Vector3.UP*.126,p+Vector3.UP*.598,.387,BLUE,.213,17)
    m.rod(p+Vector3.UP*.527,p+Vector3.UP*.661,.327,GOLD,.608,18)
    m.rod(p+Vector3.UP*.661,p+Vector3.UP*.723,.609,SUGAR,-1.,18)
    m.loop(p+Vector3.UP*.734,.536,.047,RED)
    for j in 17:
        var v=Vector3(cos(j*TAU/17.),0,sin(j*TAU/17.))
        m.oval(p+v*.592+Vector3.UP*.631,Vector3.ONE*.051,SUGAR,Vector3.ZERO,.915,7)
func build(k,_s):
    init(k)
    var m=Clay.new()
    for j in 2:_curb(m,Cake.CURBS[j],j)
    _plate(m)
    k._batch(k,m)
    var stain=Clay.new()
    for j in 8:
        var d=Vector3(cos(2.931*j),.0,sin(2.931*j))
        stain.oval(d*.342+Vector3.UP*.056,Vector3(.253,.061,.184),SUGAR if j%3 else ROSE,Vector3(0,j*.716,0),.838,8)
    for i in 8:mess.append(k._batch(k,stain))
    for j in 34:lines.append(k._box(k,Vector3.ZERO,Vector3.ONE,Color("527e92")))
    for j in 21:
        var b=Clay.new()
        b.oval(Vector3.ZERO,Vector3(.096,.105,.09),ROSE if j%2 else SUGAR,Vector3.ZERO,.91,8)
        specks.append(k._batch(k,b))
    for i in 12:petals.append(k._box(k,Vector3.ZERO,Vector3.ONE,SUGAR,true))

func refresh(f,_ts):
    var st=f.show
    var car=view.car
    var dir=f.car.dir
    var lean=Vector2(dir.y,-dir.x)
    var n=view.props.loot
    var dough=view.props.cream
    var top=f.items.cream
    var tilt=Vector2(st.tilt.dot(lean),st.tilt.dot(dir))
    var cherry=Vector2(st.cherry.dot(lean),st.cherry.dot(dir))
    var placed=f.tick-st.restacked
    var burst=sin(PI*clampf(placed/19.,0.,1.))
    performer.cakefloat(car,f.car.dist,st.steer)
    view.cast.shadow(car,true)
    if f.car.driver>=0:
        var driver=view.burglars[f.car.driver]
        performer.driver(car,driver,st.steer)
        driver.trunk.rotation.z+=st.steer*.184
    for a in f.actors:
        if a.ride:continue
        var b=view.burglars[a.id]
        b.position.y+=a.sole
        if a.hand!="":view.props[a.hand].position.y+=a.sole
    var tray=car.transform*Fair.TRAY
    n.position=tray+view.pos(st.tilt*.126)
    n.rotation=Vector3(.0,car.rotation.y,.0)
    n.scale=Vector3(1.176+.139*burst,1.219-.301*burst,1.176+.139*burst)
    performer.tallcake(n,tilt*1.619,st.cake==Cake.FROST,cherry)
    if dough.visible:
        performer.caketop(dough,cherry if st.cake==Cake.SKIP else Vector2(.0,0.))
        var spin=clampf((f.tick-st.loose)/29.,0.,1.)
        dough.scale=Vector3.ONE*(1.316 if top.owner<0 else 1.152)
        if st.cake==Cake.SKIP:dough.rotation=Vector3(.212*sin(spin*PI),spin*4.36,-st.tilt.x*.211)
        elif top.air>0:dough.rotation=Vector3(.331*sin(top.air*.245),.481*top.air,.425*cos(top.air*.234))
        if st.staff<0:dough.rotation.y=.25*sin(f.tick*.051)
    for j in lines.size():
        var row=j/2
        var stripe=lines[j]
        stripe.visible=row<st.tyres.size()
        if not stripe.visible:continue
        var point=st.tyres[row]
        var v=point[1]
        var p=view.pos(point[0]+Vector2(v.y,-v.x)*(.653 if j%2 else -.653),.074)
        var u=1.-(f.tick-point[2])/66.
        view._line(stripe,p,p+view.pos(v*.316),.068*u)
    for j in mess.size():
        var splat=mess[j]
        splat.visible=j<st.smears.size()
        if splat.visible:splat.position=view.pos(st.smears[-j-1])
    var launch=f.tick-st.loose
    var lean_dist=st.tilt.length()
    var soft=smoothstep(.268,.579,lean_dist)
    var wave=f.tick-st.bounce
    for j in specks.size():
        var node=specks[j]
        var u=(minf(wave,launch)-j%4)/21.
        # A line of sugar peels off on the outside of the turn, first
        # stretched between the tiers, then torn loose with the top.
        if st.cake==Cake.FROST and j<15 and soft>.024:
            var travel=fposmod(f.tick*.073+.618*j,1.)
            var dir2=st.tilt.normalized().rotated(.72*cos(j*2.73))
            node.visible=true
            node.position=tray+Vector3.UP*(1.122-travel*.381)+view.pos(dir2*(.342+.754*soft*travel))
            node.scale=Vector3.ONE*maxf(.011,soft*(1.515-travel))
            continue
        node.visible=u>=0 and u<1.
        if not node.visible:continue
        var q=view.pos(st.spot,.071) if wave<launch else tray+Vector3.UP*.471
        var ray=Vector3(cos(j*1.612),.193*sin(j),sin(j*1.612))
        node.position=q+ray*(.204+u*.781)+Vector3.UP*sin(PI*u)*.524
        node.scale=Vector3.ONE*(1.-u)
    for j in petals.size():
        var n2=petals[j]
        var u=(f.tick-st.lastbrake)/21.
        n2.visible=u>=0. and u<1. and st.cake==Cake.FROST
        if n2.visible:
            var d=Vector3(cos(j*TAU/12.),.0,sin(j*TAU/12.))
            var p0=tray+Vector3.UP*.574+d*(.623+u*.157)
            view._line(n2,p0,p0+d*(.117+.182*u),.062*(1.-u))
    tuft(tray+Vector3.UP*.671,placed,.875)
