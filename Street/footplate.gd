extends RefCounted
## The rear step slides out on the approach. The curved steel nosing
## matches the reach of the door, including the extra length for wheels.
const Sim=preload("res://sim.gd")
const Clay=preload("res://cast_mesh.gd")
const IRON=Color("142438")
const RUBBER=Color("233649")
const GUN=Color("617581")
const EDGE=Color("aecaca")
const GOLD=Color("ffa629")
const IVORY=Color("fff3b9")
const RED=Color("bc3830")
const GREEN=Color("60ffbd")
var k
var foot
var hinge
var detectors=[]
var nosing=[]
var catches=[]
var base
var plate
var view
func build(factory):
    k=factory
    view=k.view
    base=view.pos(Sim.VAN)
    hinge=k._node(k,base+Vector3(-.22,0.,0.))
    var metal=Clay.new()
    metal.box(Vector3(-.051,.173,0),Vector3(.236,.271,2.083),IRON,.044)
    for side in [-1.,1.]:
        var q=Vector3(-.015,.242,1.031*side)
        metal.box(q,Vector3(.269,.274,.274),RUBBER,.029)
        metal.box(q+Vector3(.0,.14,0),Vector3(.196,.053,.224),GUN,.017)
        metal.rod(q+Vector3(.011,.01,0),q+Vector3(.164,.01,0),.083,EDGE)
        catches.append(k._box(hinge,q+Vector3(.149,.053,0),Vector3(.073,.167,.181),GOLD,true))
    k._batch(hinge,metal)
    foot=k._node(hinge)
    plate=Clay.new()
    # Individual treads follow the actual circular handoff boundary.
    for i in 11:
        var z=(i-5)*.159
        var edge=sqrt(maxf(.01,Sim.HANDOFF*Sim.HANDOFF-z*z))+.22
        var q=Vector3(edge*.5,.073,z)
        plate.box(q,Vector3(edge,.114,.168),IRON,.013)
        plate.box(q+Vector3(-.039,.061,0),Vector3(edge-.132,.034,.152),GUN,.009)
        var trim=Vector3(edge-.06,.139,z)
        plate.box(trim,Vector3(.123,.051,.162),GOLD if i%2 else RUBBER,.009)
        for j in 5:
            var x=.106+.176*j
            if x<edge-.168:plate.box(Vector3(x,.166,z),Vector3(.04,.024,.121),EDGE if i%2 else RUBBER,.006)
        if i in [0,2,5,8,10]:
            var lamp=k._box(foot,trim+Vector3(.041,.032,0),Vector3(.068,.028,.137),IVORY,true)
            nosing.append([lamp,z,edge])
    k._batch(foot,plate)
    for side in [-1.,1.]:
        var post=Vector3(.031,.206,.914*side)
        var grip=Clay.new()
        grip.box(post+Vector3(.228,0,0),Vector3(.61,.144,.091),IRON,.019)
        grip.box(post+Vector3(.231,.077,0),Vector3(.513,.044,.066),GOLD,.011)
        grip.rod(post-Vector3(.082,-.051,0),post+Vector3(.284,-.051,0),.067,EDGE)
        k._batch(foot,grip)
        detectors.append(k._box(foot,post+Vector3(.439,.095,0),Vector3(.204,.046,.087),GOLD,true))
func refresh(f):
    var active=false
    var ext=0.
    var wheels=false
    var close=6.0
    for a in f.actors:
        if a.caught or a.fallen>0 or (a.escaped and f.tick-a.exit_tick>16):continue
        var d=(f.car.p if a.ride else a.p)-Sim.VAN
        var extra=maxf(d.length()-(Sim.DOCK if a.ride else Sim.HANDOFF),maxf(absf(d.y)-.92,-d.x))
        var opening=1.-smoothstep(.164,1.282,extra)
        if opening<=0.:continue
        ext=maxf(ext,opening)
        # The lamps answer the person who is approaching. A bar or a
        # passenger left at the door can't turn them green across the street.
        var priority=extra*.39
        if a.hand=="loot" or (a.ride and f.car.loaded and f.car.driver==a.id):priority-=3.
        if a.id==f.actors.size()-1:priority-=1.
        if a.escaped:priority+=1.67
        if priority>=close:continue
        close=priority
        wheels=a.ride
        active=extra<=0.
    if f.won:
        active=true
        ext=1.
    var tint=GREEN if active else GOLD
    for lamp in catches:k._tint(lamp,tint if ext>.067 else RED,ext>.067)
    foot.visible=ext>.01
    if not foot.visible:return
    foot.scale.x=maxf(.013,ext*(1.343 if wheels else 1.))
    foot.rotation.z=.139*(1.-ext)
    for lamp in detectors:k._tint(lamp,tint)
    for record in nosing:
        var lamp=record[0]
        var z=record[1]
        var length=record[2]
        var bright=active or posmod(f.tick+int(13.*absf(z)),29)<14
        k._tint(lamp,tint if bright else RUBBER,bright)
        if wheels:lamp.position.x=sqrt(maxf(.001,Sim.DOCK*Sim.DOCK-z*z))/1.343+.138
        else:lamp.position.x=length-.019
