extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const River=preload("res://cast_river.gd")
const Wash=preload("res://autowash.gd")
const INK=Color("172038")
const GOLD=Color("fff26d")
const RED=Color("e02136")
const CASE=Color("8b2736")
const AQUA=Color("30d7f7")
const ICE=Color("89f4ff")
const SKY=Color("1e8ec4")
const FOAM=Color("f7fffc")
const CLAY=Color("825938")
var view
var kit
var dust=[]
var spout=preload("res://spout.gd").new()
var tracks=[]
var scuffs=[]
var studs=[]
var head
var light
var flash=[]
func build(k,_s):
    kit=k
    view=k.view
    var car=view.props.saloon
    var roof=Clay.new()
    for i in [-1.,1.]:
        for j in [-1.,1.]:
            var p=Vector3(i*.585,.73,j*.55)
            roof.rod(p,p+Vector3.UP*.376,.059,INK)
            roof.rod(p+Vector3.UP*.19,p+Vector3.UP*.397,.061,GOLD)
        roof.box(Vector3(i*.738,.68,-.59),Vector3(.063,.21,.712),RED,.02)
    roof.box(Vector3(0.,1.084,0.),Vector3(1.54,.148,1.44),CASE,.08)
    roof.box(Vector3(0.,1.17,0.),Vector3(1.46,.079,1.39),RED,.046)
    roof.loop(Vector3(0.,1.224,0.),.55,.046,GOLD)
    k._batch(car,roof)
    var stain=Clay.new()
    stain.oval(Vector3.ZERO,Vector3(.221,.168,.261),CLAY,Vector3(.16,.42,.24),.86,8)
    stain.oval(Vector3(-.077,.057,.112),Vector3(.177,.135,.162),Color("b07b4b"),Vector3.ZERO,.76,7)
    for i in 40:
        var item=k._batch(car,stain)
        var h=1.327+.16*sin(i*.89)
        var w=.62
        if i<13:h+=.033+i*.016;w=.586
        elif i>=27:h=.514+i%3*.178;w=.938
        item.position=Vector3(sin(i*2.71)*w,h,cos(i*2.71)*w*1.09)
        dust.append(item)
    var bead=Clay.new()
    bead.oval(Vector3.ZERO,Vector3(.081,.069,.073),FOAM,Vector3.ZERO,.69,7)
    bead.oval(Vector3(.011,-.026,.024),Vector3(.108,.069,.082),ICE,Vector3.ZERO,.71,6)
    spout.build(k,Wash.GUNS)
    for i in 12:
        var trail=k._node(k)
        for side in [-1.,1.]:
            var strip=k._box(trail,Vector3(side*.673,0.,0.),Vector3(.14,.013,.653),Color("476879"))
            k._box(trail,Vector3(side*.788,0.,0.),Vector3(.033,.012,.441),Color("96deeb"))
        tracks.append(trail)
        flash.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD if i%2==0 else FOAM,true))
    for i in 18:scuffs.append(k._batch(k,bead))
    light=view._light(k,Vector3.ZERO,Color("ffd078"),0.,3.7)

func refresh(f,t):
    var st=f.show
    var car=view.props.saloon
    var loot=view.props.loot
    var elapsed=f.tick-st.hops
    var kick=exp(-elapsed*.134)*sin(elapsed*.537)
    car.rotation.z=st.turn*.137+kick*.204
    car.rotation.x=kick*.205
    if f.items.loot.fixed:
        loot.position=car.transform*Vector3(0.,1.224,0.)
        loot.rotation=Vector3(car.rotation.x,.434*sin(t*2.4),car.rotation.z+.033*sin(t*20.))
        view.cast.shadow(loot,false)
    view.river_life.luckycat(loot,f.tick)
    for i in dust.size():
        var v=clampf((st.soot-fposmod(i*.389,.917))*6.35,0.,1.)
        dust[i].visible=v>.03
        if v>.03:dust[i].scale=Vector3(1.16,.84,1.05)*v
    for key in Wash.GUNS:spout.flow(f.items[key],key,t)
    var n=st.tyres.size()
    for i in tracks.size():
        tracks[i].visible=i<n
        if i>=n:continue
        var mark=st.tyres[i]
        tracks[i].position=Vector3(mark.x,.032,mark.z)
        tracks[i].rotation.y=mark.y
        tracks[i].scale.x=.803+i*.017
    var shine=1.-smoothstep(.0,38.,f.tick-st.polish)
    light.light_energy=3.76*shine
    light.position=car.position+Vector3.UP*2.
    for i in scuffs.size():
        var ball=scuffs[i]
        var v=fposmod(.218*i+t*1.72,1.)
        ball.visible=f.items.saloon.vel.length()>.62 or f.tick-st.wet<19
        if not ball.visible:continue
        var p=car.position
        var high=1.46 if f.tick-st.wet<15 else .22
        var a=i*3.71
        ball.position=p+Vector3(.89*cos(a)*(1.+v),high*(1.-v)+.39*sin(v*PI),sin(a)*(1.+v))
        ball.scale=Vector3.ONE*maxf(.012,sin(v*PI)*1.64)
    for i in flash.size():
        var v=(f.tick-st.release)/23.
        flash[i].visible=v>0. and v<1.
        if not flash[i].visible:continue
        var angle=TAU*i/flash.size()
        var dir=Vector3(cos(angle),.57*sin(angle),sin(angle)*.81)
        var p=view.pos(st.pop,1.17)+dir*(.48+v*1.73)
        view._line(flash[i],p,p+dir*(.53-.49*v),.093*(1.-v))
