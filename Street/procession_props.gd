extends "res://festival.gd"
const Trick=preload("res://procession.gd")
var cradle
var roller
var ties=[]
var silk
var drums=[]
var flag=[]
var catches=[]
var mallets=[]
var tassels=[]
var folds=[]
func build(k,_s):
    init(k)
    for p in Trick.LOW:_drum(p)
    _rack()
    _bells()
    silk=kit._node(k,Vector3.ZERO)
    for j in 6:ties.append(kit._box(k,Vector3.ZERO,Vector3.ONE,WOOD))
func _drum(p):
    var m=Clay.new()
    var up=Vector3.UP
    m.rod(up*.018,up*.192,.579,INK,.519,18)
    m.rod(up*.116,up*.617,.505,COCOA,.55,18)
    m.rod(up*.216,up*.604,.525,RED,.559,18)
    m.rod(up*.601,up*.961,.559,RED,.479,18)
    for h in [.176,.849,.966]:
        m.rod(up*h,up*(h+.067),.522,INK if h==.849 else GOLD,-1.,20)
    m.rod(up*.984,up*1.047,.456,MILK,-1.,20)
    m.rod(up*1.047,up*1.061,.282,RED,-1.,22)
    m.rod(up*1.062,up*1.073,.163,GOLD,-1.,18)
    for j in 13:
        var v=Vector3(cos(j*TAU/13.),0,sin(j*TAU/13.))
        m.oval(v*.522+up*.765,Vector3(.052,.048,.051),MILK,Vector3.ZERO,.841,6)
        m.oval(v*.547+up*.299,Vector3.ONE*.055,GOLD,Vector3.ZERO,.813,6)
    var n=kit._batch(kit,m)
    n.position=view.pos(p)
    drums.append(n)
    var beater=Clay.new()
    beater.rod(Vector3.DOWN*.138,Vector3.UP*.14,.066,COCOA)
    beater.rod(Vector3.ZERO,Vector3.RIGHT*.396,.045,WOOD)
    beater.rod(Vector3.RIGHT*.193,Vector3.RIGHT*.262,.053,MILK)
    beater.oval(Vector3.RIGHT*.417,Vector3(.134,.135,.138),RED)
    var rod=kit._node(kit,view.pos(p+Vector2(-.432,.0),1.124))
    kit._batch(rod,beater)
    mallets.append(rod)
    var fringe=Clay.new()
    for j in 3:
        var ang=.104*(j-1)
        var base=Vector3(.18*(j-1),.0,.0)
        var end=base+Vector3(ang,.241+.093*(j%2),.0)
        fringe.rod(base,end,.037,RED)
        fringe.rod(end,(end-base)*.86+base,.041,MILK)
        fringe.oval(end,Vector3.ONE*.052,GOLD)
    var rip=kit._batch(kit,fringe)
    folds.append(rip)
func _bells():
    for j in 2:
        var start=Trick.POSTS[j*2].lerp(Trick.POSTS[j*2+1],.5)
        for s in [-1.,1.]:
            var m=Clay.new()
            var a=Vector3.UP*.0
            var b=Vector3.DOWN*.403
            m.rod(a,b,.023,RUST)
            m.oval(b,Vector3(.104,.122,.104),GOLD)
            m.rod(b-Vector3.UP*.048,b-Vector3.UP*.181,.096,GOLD,.172,10)
            m.rod(b-Vector3.UP*.181,b-Vector3.UP*.231,.174,MILK,-1.,12)
            m.rod(b-Vector3.UP*.196,b-Vector3.UP*.517,.061,AQUA if j else RED,.124,10)
            m.rod(b-Vector3.UP*.379,b-Vector3.UP*.414,.106,GOLD)
            var bell=kit._batch(kit,m)
            bell.position=view.pos(start+Vector2(s*.982,.207),2.651)
            tassels.append(bell)
func _rack():
    var m=Clay.new()
    var p=view.pos(Trick.RACK)
    cradle=kit._node(kit,p)
    foot(m,Vector3.UP*.052,2.836,1.607,RUST)
    for x in [-1.193,1.193]:
        var mid=Vector3(x,.641,.0)
        for z in [-.527,.527]:
            bar(m,Vector3(x,.17,z),mid,.105,WOOD)
            strut(m,mid,mid+Vector3(.0,.269,z*.579),.069,RED)
        m.rod(mid-Vector3.RIGHT*.129,mid+Vector3.RIGHT*.129,.211,GOLD)
        m.rod(mid-Vector3.RIGHT*.161,mid+Vector3.RIGHT*.161,.119,TEAL)
    for j in 9:
        m.box(Vector3((j-4)*.237,.243,0),Vector3(.201,.106,1.379),MILK if j%3 else WOOD,.044)
    kit._batch(cradle,m)
    roller=kit._node(cradle,Vector3(.0,.558,0))
    m=Clay.new()
    m.rod(Vector3.LEFT*1.115,Vector3.RIGHT*1.115,.183,RED)
    for x in [-1.,-.748,.748,1.]:
        m.rod(Vector3.RIGHT*(x-.063),Vector3.RIGHT*(x+.063),.198,GOLD)
    for j in 4:
        var a=j*PI*.5
        bar(m,Vector3(-.667,.18*sin(a),.18*cos(a)),Vector3(.667,.18*sin(a),.18*cos(a)),.025,MILK)
    kit._batch(roller,m)
    # Two bronze pendants just like the bells at the ends of the dragon.
    # Each flips up, catches its end and tugs the crank.
    for j in 2:
        var clasp=Clay.new()
        clasp.rod(Vector3.ZERO,Vector3.UP*.634,.056,TEAL)
        clasp.rod(Vector3.UP*.458,Vector3.UP*.576,.101,MILK)
        clasp.rod(Vector3.UP*.561,Vector3.UP*.746,.159,GOLD,.109)
        for h in [-1.,1.]:
            var a=Vector3.UP*.714
            var b=a+Vector3(.147*h,.158,.0)
            clasp.rod(a,b,.057,GOLD)
            clasp.rod(b,b+Vector3.UP*.131,.048,GOLD)
            clasp.oval(b+Vector3.UP*.133,Vector3.ONE*.076,RED)
        var catch_pin=kit._batch(cradle,clasp)
        catch_pin.position=Vector3(-1.202 if j==0 else 1.202,.684,.0)
        catches.append(catch_pin)
    for z in [-.407,.407]:
        var m2=Clay.new()
        m2.rod(Vector3.LEFT*1.067,Vector3.RIGHT*1.067,.064,TEAL)
        for x in [-1.,1.]:
            m2.rod(Vector3(x,-.188,-z),Vector3(x,0,0),.055,INK)
            m2.oval(Vector3(x,0,0),Vector3.ONE*.102,GOLD)
        var n=kit._batch(cradle,m2)
        n.position=Vector3(.0,.419,z)
        flag.append(n)
func _knot(f,mark):
    if mark.pin==-1:return performer.dragon_joint(view.props.face)
    if mark.pin==-2:return performer.dragon_joint(view.props.fin)
    var p=view.pos(mark.p,.865)
    if mark.pin>=0:
        var a=f.actors[mark.pin]
        p+=view.pos(a.dir*.392,.712+.113*sin(a.step*8.))
        p.y+=.301 if f.show.raised.has(true) else .0
        var hand=view.burglars[a.id].position+view.pos(a.dir*.464,.856)
        var stick=ties[a.id]
        stick.visible=true
        view._line(stick,hand-Vector3.UP*.32,p,.079)
    return p

func _fabric(f):
    var st=f.show
    var path=PackedVector3Array()
    if st.wrapped<.824:
        var arc=.0
        var p=_knot(f,st.body[0])
        path.append(p)
        var fold=1.-smoothstep(2.,11.,st.stretch)
        var phase=f.tick*.075
        var slack=1.-st.tight
        for j in range(1,st.body.size()):
            var q=_knot(f,st.body[j])
            var start=p
            var d=p.direction_to(q)
            var side=Vector3(-d.z,.0,d.x)
            var dist=p.distance_to(q)
            var n=ceili(dist/.211)
            var sag=smoothstep(.451,3.04,dist)*slack*(1.-st.wrapped)
            for i in range(1,n):
                var u=float(i)/n
                var at=start.lerp(q,u)
                var w=sin(PI*u)*sag
                var z=(arc+dist*u)*(1.747+fold*.622)-phase
                var cross=(.163+.633*fold)*sin(z*.837)
                var raise=(.19+.29*fold)*cos(z)+.071+fold*.087
                at+=(side*cross+Vector3.UP*raise)*w
                for k in 2:
                    if st.raised[k]:
                        var away=Vector2(at.x,at.z).distance_to(Trick.LOW[k])
                        at.y=maxf(at.y,1.692-.419*smoothstep(.413,1.272,away))
                path.append(at)
            path.append(q)
            arc+=dist
            p=q
    performer.dragon(silk,path,f.tick,st.tight)

func refresh(f,_ts):
    var st=f.show
    while ties.size()<f.actors.size():ties.append(kit._box(kit,Vector3.ZERO,Vector3.ONE,WOOD))
    for b in ties:b.visible=false
    for a in f.actors:
        if a.cloth<0:continue
        var b=view.burglars[a.id]
        b.pivot.rotation.y=atan2(a.dir.x,a.dir.y)
        b.trunk.rotation.x=-.147-.367*a.brake
        for arm in b.arms:arm.rotation.x=-1.962 if a.grab>0 else -1.298
    for j in 2:
        var key=Trick.ENDS[j]
        var o=f.items[key]
        var n=view.props[key]
        var held=o.owner>=0
        var sway=sin(f.tick*.197+j)*(.076 if held else .023)
        n.position=view.pos(o.p,o.height+sway)
        n.rotation=Vector3(.0,o.yaw,.0)
        if held:
            var a=f.actors[o.owner]
            n.position+=view.pos(a.dir*.641,.169)
        if j:performer.dragontail(n,f.tick,.0,sway*1.96)
        else:performer.dragonhead(n,f.tick,.0,sway*1.73-.072)
        n.scale=Vector3.ONE*(1.-st.wrapped*.679)
        var k=drums[j]
        var pull=st.strain[j]
        var rebound=f.tick-st.cymbal[j]
        var hop=sin(rebound*.57)*exp(-rebound*.069)
        k.scale.y=1.-.186*pull+.094*hop
        k.scale.x=1.+pull*.061
        k.scale.z=k.scale.x
        var stick=mallets[j]
        stick.position.y=k.scale.y*1.148
        stick.rotation.z=.674-.674*pull+.236*hop+.121*pull*sin(f.tick*.61)
        var rip=folds[j]
        rip.visible=pull>.125 and st.mode==0
        if rip.visible:
            var across=Vector2.ZERO
            for mark in st.body:
                if mark.drum==4+j:across+=mark.p-Trick.LOW[j]
            var normal=across.normalized()
            rip.position=view.pos(Trick.LOW[j]+normal*.692,1.119+.108*absf(sin(.57*f.tick)))
            rip.rotation.y=atan2(normal.x,normal.y)
            rip.rotation.z=.187*sin(f.tick*.651)
            rip.scale=Vector3.ONE*pull
        for i in 2:
            var tassel=tassels[2*j+i]
            var time=f.tick-st.fringe[j]
            tassel.rotation.z=.058*cos(.067*f.tick+2.64*i)+1.321*sin(time*.195)*exp(-time*.039)
            tassel.rotation.x=.19*sin(.25*time)*exp(-.032*time)
        var age=f.tick-st.dock[j]
        var engage=smoothstep(0.,7.,age) if st.rack[j] else .0
        var recoil=sin(age*.413)*exp(-age*.076)
        var stationary=st.carrier[j]<0
        if st.rack[j] and st.mode==0 and stationary:
            var latch=view.pos(Trick.RACK+Vector2(-.755 if j==0 else .755,.0),.516)
            n.position=n.position.lerp(latch,engage*.83)
        catches[j].rotation.z=(1. if j==0 else -1.)*(-.461+1.041*engage+recoil*.386+st.wrapped*.827)
        flag[j].position.y=.419+.254*engage-.156*st.wrapped+recoil*.083
    _fabric(f)
    roller.rotation.x=st.wrapped*TAU*2.19
    var wrap=sin(PI*st.wrapped)
    roller.scale=Vector3(1.,1.+.913*wrap,1.+.913*wrap)
    if st.mode and f.items.loot.owner<0 and st.packed<0:
        view.props.loot.position=view.pos(Trick.RACK,.713+.217*wrap)
        view.props.loot.rotation=Vector3(.0,.267,.0)
        view.props.loot.scale=Vector3.ONE*smoothstep(.677,.991,st.wrapped)
    var near=maxi(st.dock[0],st.dock[1])
    if f.tick-near<23 and st.mode==0:
        tuft(catches[st.dock.find(near)].global_position+Vector3.UP*.592,f.tick-near,.723,20.)
    elif f.tick-st.wound<56:tuft(view.pos(Trick.RACK,.847),f.tick-st.wound-28)
    else:tuft(view.pos(st.knot,1.33),f.tick-st.pulse)
