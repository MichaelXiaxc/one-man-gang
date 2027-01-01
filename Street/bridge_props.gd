extends RefCounted
## A lacquered serving bridge on a brass axle. The last two leaves at each
## end ride freely in a track, maintaining contact with the upper gallery.
const Clay=preload("res://cast_mesh.gd")
const Game=preload("res://swingbridge.gd")
const SHADE=Color("30202e")
const DARK=Color("66242c")
const WOOD=Color("b55131")
const RED=Color("da3029")
const CORAL=Color("ef5944")
const BRASS=Color("a35924")
const HONEY=Color("f39031")
const MILK=Color("ffefc7")
const GOLD=Color("fdc741")
const GLOW=Color("ffde718a")
const JADE=Color("007f75")
const GREEN=Color("3cca79")
const MINT=Color("81efd5")
var kit
var view
var sections=[]
var channels=[]
var bearings=[]
var arms=[]
var hanging=[]
var orange
var wisps=[]
var drops=[]
var scatter
var shine

func build(factory,_s):
    kit=factory
    view=kit.view
    var pier=Clay.new()
    for side in [-1.,1.]:
        for lip in [-1.,1.]:
            var end=Vector3(side*5.076,0,Game.MID+lip*1.78)
            pier.box(end+Vector3(0,-.469,0),Vector3(.313,1.08,.353),DARK,.034)
            pier.box(end+Vector3(0,.177,0),Vector3(.397,.659,.398),RED,.043)
            pier.box(end+Vector3(0,.412,0),Vector3(.463,.156,.457),BRASS,.042)
            pier.box(end+Vector3(0,.523,0),Vector3(.389,.074,.386),GOLD,.023)
            pier.oval(end+Vector3(0,.66,0),Vector3(.128,.144,.128),GLOW)
        var c=Vector3(0.,-.109,Game.MID+side*1.865)
        var d=Vector3.BACK*side
        for k in [-1.,1.]:
            pier.rod(c+Vector3(k*1.196,-3.569,0.),c,.198,DARK)
            pier.rod(c+Vector3(k*.564,-1.587,0.),c+Vector3(-k*.172,-.674,0.),.106,BRASS)
            pier.rod(c+Vector3(k*.321,-.987,0.),c,.168,RED)
        pier.rod(c-d*.219,c+d*.233,.37,BRASS,-1.,24)
        pier.rod(c+d*.214,c+d*.266,.323,GOLD,-1.,24)
        pier.rod(c+d*.29,c+d*.34,.247,JADE,-1.,24)
        pier.rod(c+d*.34,c+d*.395,.108,HONEY,-1.,6)
        # Balance beam on the outside of the axle.
        var hand=Clay.new()
        var base=Vector3(0,.0,side*.443)
        hand.rod(base-Vector3.RIGHT*1.329,base+Vector3.RIGHT*1.329,.072,GOLD)
        for k in [-1.,1.]:
            hand.rod(base+Vector3.RIGHT*k*.992,base+Vector3.RIGHT*k*1.263,.127,RED)
            hand.oval(base+Vector3.RIGHT*k*1.374,Vector3.ONE*.146,HONEY)
        arms.append([kit._batch(kit,hand),c])
    pier.rod(Vector3(0,-.119,-3.63),Vector3(0,-.119,.83),.277,SHADE,-1.,24)
    kit._batch(kit,pier)
    for i in 20:
        var x=(i-9.5)*.5
        var board=Clay.new()
        board.box(Vector3(0,-.099,0),Vector3(.512,.204,3.598),DARK,.028)
        board.box(Vector3.ZERO,Vector3(.489,.095,3.436),WOOD if i%2 else Color("a7472f"),.017)
        for z in [-1.53,1.53]:
            board.box(Vector3(0,.068,z),Vector3(.485,.085,.206),JADE,.016)
            board.box(Vector3(.0,.117,z),Vector3(.123,.028,.117),GOLD,.011,Vector3(0,.7854,0))
            board.box(Vector3(.0,.055,z*.856),Vector3(.487,.018,.039),HONEY)
            board.box(Vector3(0.,.036,z*1.112),Vector3(.515,.181,.139),RED,.033)
        if i in [8,9,10,11]:
            board.box(Vector3(.0,.056,0.),Vector3(.493,.019,2.538),DARK,.009)
            for z in [-1.201,1.201]:
                board.box(Vector3(.0,.068,z),Vector3(.476,.016,.058),GOLD)
        else:
            for z in [-.68,.68]:
                board.box(Vector3(-.027,.056,z),Vector3(.172,.027,.167),BRASS,.014,Vector3(0,.787,0))
                board.box(Vector3(-.027,.069,z),Vector3(.114,.017,.114),HONEY,.009,Vector3(0,.787,0))
        sections.append([kit._batch(kit,board),x])
    var coin=Clay.new()
    for radius in [.795,.639]:
        coin.loop(Vector3.UP*.105,radius,.022,GOLD,Vector3.ZERO,36)
    for i in 8:
        var d=Vector3(sin(i*PI*.25),0.,cos(i*PI*.25))
        coin.rod(d*.161+Vector3.UP*.086,d*.573+Vector3.UP*.086,.062,JADE,.115)
        coin.rod(d*.221+Vector3.UP*.108,d*.522+Vector3.UP*.108,.039,GOLD,.056)
    coin.rod(Vector3.UP*.128,Vector3.UP*.171,.186,GOLD,-1.,24)
    shine=kit._batch(kit,coin)
    for x in [-3.66,-1.991,1.991,3.66]:
        for z in [-1.718,1.728]:
            var support=Clay.new()
            var v=Vector3(0.,.13,0.)
            if z<0.:
                support.rod(v+Vector3.DOWN*.156,v+Vector3.UP*.53,.073,DARK)
                support.rod(v+Vector3.UP*.508,v+Vector3.UP*.593,.116,HONEY)
                support.oval(v+Vector3.UP*.714,Vector3(.123,.15,.123),GLOW)
            else:
                support.rod(v+Vector3.DOWN*.462,v+Vector3.UP*.091,.063,BRASS)
                support.rod(v+Vector3.DOWN*.48,v+Vector3.DOWN*.41,.105,HONEY)
                support.loop(v+Vector3.DOWN*.517,.084,.025,GOLD,Vector3(1.571,0,0))
                var lantern=Clay.new()
                lantern.oval(Vector3(0.,-.327,0),Vector3(.193,.261,.193),CORAL)
                for i in 7:lantern.loop(Vector3(0.,-.526+i*.065,0),.112+.082*sin(PI*i/6.),.017,RED)
                for h in [-.067,-.578]:lantern.rod(Vector3.UP*h,Vector3.UP*(h+.061),.139,GOLD)
                lantern.rod(Vector3.UP*(-.557),Vector3.UP*(-.933),.039,GOLD,.089)
                hanging.append([kit._batch(kit,lantern),x,z])
            bearings.append([kit._batch(kit,support),x,z])
    for j in 16:channels.append(kit._box(kit,Vector3.ZERO,Vector3.ONE,GOLD))
    var fruit=Clay.new()
    fruit.oval(Vector3.ZERO,Vector3(.176,.156,.178),HONEY)
    fruit.oval(Vector3(.042,.137,0.),Vector3(.112,.042,.072),GREEN,Vector3(0.,.315,.45))
    fruit.oval(Vector3(-.069,.108,.091),Vector3.ONE*.031,MILK)
    orange=kit._batch(kit,fruit)
    for i in 9:
        var m=Clay.new()
        m.oval(Vector3.ZERO,Vector3(.061,.081,.066),MILK)
        wisps.append(kit._batch(kit,m))
    for i in 11:
        var m=Clay.new()
        m.oval(Vector3.ZERO,Vector3(.047,.071,.047),MINT)
        drops.append(kit._batch(kit,m))

func height(x,angle):
    return .078+Game.offset(Vector2(x,Game.MID),angle)

func refresh(f,t):
    var st=f.show
    var angle=st.angle
    for info in sections:
        var board=info[0]
        var x=info[1]
        var delta=height(x+.251,angle)-height(x-.251,angle)
        board.position=Vector3(x,height(x,angle),Game.MID)
        board.rotation.z=atan2(delta,.502)
        board.scale.x=sqrt(.252+delta*delta)*1.996
    shine.position=Vector3(0.,.081,Game.MID)
    shine.rotation.z=angle
    for pair in arms:
        pair[0].position=pair[1]
        pair[0].rotation.z=angle
    for post in bearings:
        post[0].position=Vector3(post[1],height(post[1],angle),Game.MID+post[2])
        post[0].rotation.z=angle
    for lamp in hanging:
        lamp[0].position=Vector3(lamp[1],height(lamp[1],angle)-.371,Game.MID+lamp[2])
        lamp[0].rotation.z=st.omega*6.57+.084*sin(t*3.87+lamp[1])
    for i in channels.size():
        var x=lerpf(-4.84,4.84,(i%8)/8.)
        var z=-3.127 if i<8 else .176
        var h=.569 if i<8 else .132
        var target=x+9.68/8.
        view._line(channels[i],Vector3(x,height(x,angle)+h,z),Vector3(target,height(target,angle)+h,z),.051)
    orange.position=Vector3(st.ball,height(st.ball,angle)+.318,.026)
    orange.rotation.z=-st.ball*5.66
    for a in f.actors:
        var b=view.burglars[a.id]
        if a.escaped or not Game.on_deck(a.p):continue
        var u=height(a.p.x,angle)+.073
        b.position.y+=u
        b.rotation.z=angle*.48
        b.trunk.rotation.z-=a.slip*.031
        b.mask.rotation.z+=a.slip*.061
        if a.hand=="":
            for j in 2:b.arms[j].rotation.z-=(j*2.-1.)*minf(1.,absf(a.slip)*.148)
    for a in f.actors:
        if not Game.on_deck(a.p):view.burglars[a.id].rotation.z=0.
    for key in ["loot","urn"]:
        var o=f.items[key]
        var n=view.props[key]
        if Game.on_deck(o.p):
            n.position.y+=height(o.p.x,angle)+.073
            if not o.air:n.rotation.z=angle if o.owner<0 else angle*.33
        if key=="urn":
            if o.owner>=0:n.rotation.y=clampf(n.rotation.y*.178,-.43,.43)
            n.rotation.z+=.051*sin(t*16.)*minf(absf(angle)*5.,1.)
        if key=="loot" and o.owner<0 and not o.air:n.rotation.z+=st.rolling_speed*.031
    for i in wisps.size():
        var fume=wisps[i]
        var v=fposmod(t*.996+i*.354,1.)
        var a=t*3.2+i*2.4
        var strength=sin(PI*v)
        fume.position=view.props.loot.position+Vector3(.267*sin(a)+v*.116,1.04+v*.794,.173*cos(a))
        fume.scale=Vector3.ONE*maxf(.005,strength*(1.+v*.99))
    for i in drops.size():
        var ball=drops[i]
        var v=fposmod(t*1.754+i*.254,1.)
        ball.visible=f.items.urn.air or absf(st.omega)>.016 or f.items.urn.owner>=0
        if ball.visible:
            var start=view.props.urn
            ball.position=start.position+start.basis*Vector3(-.8-.47*v,.993+.227*sin(PI*v)-v*v*.821,.109*cos(i*2.46))
            ball.scale=Vector3.ONE*maxf(.015,.94*sin(PI*v))
