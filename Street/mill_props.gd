extends RefCounted
## Rice mill. Every moving detail is posed from the film frame, including
## the rotating planks, the visible portions of a print, and the cart springs.
const Clay=preload("res://cast_mesh.gd")
const Mill=preload("res://mill.gd")
const M=preload("res://atlas_reprise.gd")
const Grip=preload("res://cast_tide_life.gd")
const OAK=Color("904323")
const COPPER=Color("ce7025")
const BRASS=Color("f6ae3e")
const HONEY=Color("ffe78c")
const ROPE=Color("d59c57")
const IRON=Color("283a4c")
const NAVY=Color("213349")
const BLACK=Color("1c1827")
const RUBBER=Color("433047")
const RED=Color("cb3830")
const BLUE=Color("227283")
const TURQ=Color("42cdb9")
const GLOSS=Color("86fff0c2")
const FOAM=Color("ddffffd0")
const BURLAP=Color("efba77")
const FLOUR=Color("fff7d8db")
const RICE=Color("fffef5cb")
const LEMON=Color("ffd531")
const STEM=Color("848839")
const PADS=[Color("9b322b"),Color("286c76"),Color("457336")]
var view
var deck
var axle
var grain
var fulcrums=[]
var bumpers=[]
var nubs=[]
var shadows=[]
var marks=[]
var kernels=[]
var spray=[]
var dust=[]
var foam=[]
var spin_mist=[]
var blinks=[]
var finery=[]
var ribbons=[]
var boots=[]
var seal

func build(k,_s):
    view=k.view
    _wheel(k)
    _railway(k)
    var apron=Clay.new()
    for i in 3:_nest(apron,i)
    for i in 4:_bag(apron,i)
    k._batch(k,apron)
    _van(k)
    _printing(k)
    _particles(k)
    for key in Mill.BIRDS:
        var sh=k._node(k)
        view.cast._shadow(sh,Vector2(.817,.626))
        shadows.append(sh)
        var root=view.props[key]
        view.tide_life.duckling(root,.0)
        blinks.append(root.get_meta(Grip.CACHE).head)
    _tufts(k)
    for j in 6:
        var shoes=[]
        var m=Clay.new()
        for n in 3:
            m.oval(Vector3((n-1)*.062,-.389,.238-abs(n-1)*.009),Vector3(.049,.066,.056),FLOUR,Vector3.ZERO,.76,6)
        for x in 2:shoes.append(k._batch(k,m))
        boots.append(shoes)

func _wheel(k):
    deck=k._node(k,view.pos(Mill.ORIGIN))
    var under=Clay.new()
    under.loft(Vector3.ZERO,[[-.17,4.14,4.14],[-.048,4.23,4.23],[.060,4.196,4.196]],NAVY,Vector3.ZERO,1.,96)
    under.loop(Vector3.UP*.02,4.172,.067,COPPER,Vector3.ZERO,96)
    under.loop(Vector3.UP*.062,4.065,.031,BRASS,Vector3.ZERO,96)
    for j in 48:
        var angle=j*TAU/48.
        var d=Vector3(sin(angle),0.,cos(angle))
        var tangent=Vector3(d.z,.0,-d.x)
        var e=Vector3(.0,angle,.0)
        var foot=d*4.178
        under.box(foot-Vector3.UP*.086,Vector3(.366,.124,.245),IRON,.032,e)
        under.box(foot-Vector3.UP*.013,Vector3(.346,.096,.157),OAK,.018,e)
        under.box(foot+Vector3.UP*.043,Vector3(.295,.065,.145),BRASS if j%3==0 else COPPER,.017,e)
        if j%2==0:
            var rivet=foot+Vector3.UP*.078
            under.rod(rivet,rivet+Vector3.UP*.022,.045,IRON,.034,6)
        if j%6:continue
        # The enamel clasps and sheaves provide a visual reference for
        # the speed of the deck without marking a route on its surface.
        var base=d*3.864+Vector3.UP*.086
        under.loft(base,[[-.02,.406,.19],[.021,.369,.169]],BRASS,e,.47,12)
        under.loft(base,[[.018,.344,.143],[.03,.324,.137]],BLUE if j%12 else RED,e,.47,12)
        under.rod(base+Vector3.UP*.04-tangent*.24,base+Vector3.UP*.04+tangent*.24,.014,HONEY)
        for f in [-1.,1.]:
            var q=base+tangent*.229*f+Vector3.UP*.042
            under.oval(q,Vector3(.042,.017,.042),HONEY,Vector3.ZERO,1.,7)
            var pin=d*3.543+tangent*f*.415+Vector3.UP*.078
            under.rod(pin,pin+Vector3.UP*.022,.039,BLACK,.037,7)
        for h in 3:
            for side in [-1.,1.]:
                var seed=base+tangent*(h*.091-.097)+d*.046*side+Vector3.UP*.046
                under.oval(seed,Vector3(.057,.021,.028),HONEY,Vector3(0.,angle+.73*side,0.),.96,7)
    k._batch(deck,under)
    var planks=Clay.new()
    planks.loft(Vector3.ZERO,[[.024,4.043,4.043],[.071,4.043,4.043]],OAK,Vector3.ZERO,1.,96)
    var wood=k._batch(deck,planks)
    var varnish=ShaderMaterial.new()
    varnish.shader=preload("res://mill_oak.gdshader")
    wood.material_override=varnish
    var spindle=Clay.new()
    spindle.loft(Vector3.ZERO,[[0.,.798,.798],[.10,.789,.789],[.125,.758,.758]],IRON,Vector3.ZERO,1.,48)
    spindle.loop(Vector3.UP*.117,.745,.036,BRASS,Vector3.ZERO,48)
    spindle.loft(Vector3.ZERO,[[.119,.706,.706],[.129,.695,.695]],BLUE,Vector3.ZERO,1.,48)
    spindle.loft(Vector3.ZERO,[[.13,.634,.634],[.14,.617,.617]],TURQ,Vector3.ZERO,1.,48)
    spindle.oval(Vector3(.0,.143,.0),Vector3(.297,.035,.293),BLUE,Vector3.ZERO,1.,20)
    spindle.rod(Vector3.UP*.14,Vector3.UP*.184,.183,COPPER,-1.,8)
    spindle.rod(Vector3.UP*.18,Vector3.UP*.198,.114,HONEY,-1.,8)
    for j in 8:
        var d=Vector3(cos(j*PI*.25),.0,sin(j*PI*.25))
        var p=d*.702+Vector3.UP*.129
        spindle.rod(p,p+Vector3.UP*.014,.035,HONEY,.031,7)
        if j%2:
            var w=d*.458+Vector3.UP*.139
            spindle.oval(w,Vector3(.023,.023,.157),FOAM,Vector3(.0,-j*PI*.25,.0),.76,8)
    axle=k._batch(k,spindle)
    axle.position=deck.position
    var speck=Clay.new()
    for j in 4:
        var p=Vector3(.046*sin(5.*j),.103+.027*j,.093*cos(3.*j))
        speck.oval(p,Vector3(.077,.047,.112),RICE if j!=2 else LEMON,Vector3(.0,2.372*j,.0),.86,7)
    grain=k._batch(deck,speck)
    # A torn patch of flour on either side of the seam gradually comes
    # apart. No other footprints exist before a player's first step.
    var spill=Clay.new()
    var smear=Clay.new()
    for i in 16:
        var p=Vector3(.44+.103*cos(i*5.38),.086,4.201+.024*sin(i*3.1))
        if i>7:p=Vector3(.44+.126*cos(i*5.38),.075,3.912+.063*sin(i*3.1))
        var m=spill if i<=7 else smear
        m.oval(p,Vector3(.059,.024,.041),FLOUR,Vector3(.0,i,.0),.76,6)
    k._batch(deck,spill)
    k._batch(k,smear)

func _railway(k):
    var wood=Clay.new()
    for n in 7:
        var z=3.832+n*.172
        var p=Vector3(.0,-.017,z)
        wood.box(p,Vector3(1.509,.143,.168),[OAK,COPPER,Color("b75c29")][n%3],.011)
        for side in [-1.,1.]:
            var q=p+Vector3(side*.68,.071,.0)
            wood.rod(q,q+Vector3.UP*.012,.034,IRON,.033,6)
    for side in [-1.,1.]:
        wood.box(Vector3(side*.726,.037,4.403),Vector3(.043,.072,1.177),BRASS,.01)
    for i in 2:
        var p=view.pos(Mill.CARS[i])
        var forward=Vector3.FORWARD if i==0 else Vector3.BACK
        var extent=absf(p.z-Mill.ORIGIN.y)-sqrt(Mill.R*Mill.R-M.WHEEL_OFFSET*M.WHEEL_OFFSET)
        var start=p-forward*.615
        var stop=p+forward*extent
        var middle=(start+stop)*.5
        var length=start.distance_to(stop)
        for side in [-1.,1.]:
            var q=middle+Vector3.RIGHT*side*.354
            wood.box(q,Vector3(.188,.102,length+.039),IRON,.017)
            wood.box(q+Vector3.UP*.051,Vector3(.127,.036,length),COPPER,.013)
            wood.box(q+Vector3.UP*.07,Vector3(.079,.023,length),HONEY,.005)
            wood.box(start+Vector3.RIGHT*.354*side+Vector3.UP*.096,Vector3(.222,.181,.115),RUBBER,.015)
            var arm=stop+Vector3.RIGHT*.452*side-forward*.204
            wood.box(arm,Vector3(.101,.248,.479),BRASS,.023)
            wood.rod(arm+Vector3.RIGHT*side*.021,arm+Vector3.RIGHT*side*.098,.063,IRON)
        for j in 6:
            var q=start.lerp(stop,j*.184)
            wood.box(q-Vector3.UP*.013,Vector3(1.068,.083,.107),IRON,.014)
            for side in [-1.,1.]:
                var peg=q+Vector3(side*.468,.048,.0)
                wood.rod(peg,peg+Vector3.UP*.01,.04,COPPER)
        var drum=Clay.new()
        drum.rod(Vector3.LEFT*.446,Vector3.RIGHT*.446,.143,RED,-1.,16)
        for j in 8:
            var z=Vector3(.0,cos(j*PI*.25)*.139,sin(j*PI*.25)*.139)
            drum.rod(z+Vector3.LEFT*.422,z+Vector3.RIGHT*.422,.041,HONEY if j%4==0 else RUBBER)
        var roll=k._batch(k,drum)
        roll.position=stop-forward*.092+Vector3.UP*.064
        bumpers.append(roll)
        fulcrums.append(roll.position)
        var c=view.props[Mill.RAILS[i]]
        var load=Clay.new()
        for h in [-1.,1.]:
            var q=Vector3(-.207,.777,h*.17)
            load.oval(q,Vector3(.308,.301,.189),BURLAP,Vector3(0.,.12*h,.016),.68,10)
            load.loft(q+Vector3.UP*.196,[[0.,.165,.119],[.119,.056,.067],[.204,.124,.092]],HONEY,Vector3(.0,.492,.24*h),.83,9)
            load.loop(q+Vector3.UP*.288,.083,.031,RED,Vector3(.14,.09,.1),9)
        var rack=k._batch(c,load)
        nubs.append(rack)
    k._batch(k,wood)

func _nest(m,i):
    var p=view.pos(Mill.NESTS[i])
    m.loft(p,[[-.011,.706,.571],[.051,.63,.504]],PADS[i],Vector3.ZERO,1.,28)
    for j in 49:
        var angle=j*TAU/49.
        var dir=Vector3(cos(angle),0.,sin(angle))
        var tangent=Vector3(-dir.z,.0,dir.x)
        var q=p+dir*Vector3(.577,.0,.442)*(.88+.11*sin(j*6.694))
        q.y=.075+.056*cos(9.*j)
        m.rod(q-tangent*.178,q+tangent*.193,.057,[OAK,ROPE,BRASS,BURLAP][j%4],.017,6)
    for j in 2:
        var q=p+Vector3(.31-.076*j,.092,-.317+.54*j)
        m.loft(q,[[-.054,.092,.096],[.074,.116,.110],[.142,.101,.087]],FLOUR,Vector3(-.23,j,-.61),.963,9)
        for h in 3:
            m.oval(q+Vector3(-.061+.064*h,.134,.0),Vector3(.036,.062,.036),RICE,Vector3(.0,h,.0),.77,7)

func _bag(m,i):
    var heap=view.pos(Mill.FEED[i])
    var yaw=[-1.245,-1.402,1.248,-.773][i]
    var spin=Vector3(-1.213,yaw,.0)
    var x=Basis.from_euler(spin)
    var base=heap+Vector3(0.,.264,0.)-x.y*.63
    m.loft(base,[[-.537,.28,.26],[-.435,.379,.327],[-.059,.395,.367],[.309,.297,.272],[.383,.217,.198],[.474,.286,.259]],BURLAP,spin,.63,14)
    for j in 2:
        var h=-.276+j*.219
        m.loft(base,[[h,.408,.375],[h+.121,.408,.375]],RED if j==0 else BLUE,spin,.61,14)
    var mouth=base+x.y*.467
    m.loop(mouth,.25,.049,ROPE,spin)
    m.rod(mouth,mouth+x.y*.029,.222,OAK,-1.,12)
    m.oval(mouth+x.y*.046,Vector3(.19,.113,.163),RICE,spin,.74,9)
    for j in 39:
        var u=j/38.
        var axis=Vector3(cos(2.3999*j),.0,sin(2.3999*j))
        var q=heap+axis*(.748*pow(u,.686))
        q.y=.016+.172*pow(1.-u,2.)
        var radius=.037+.162*(1.-u)
        m.oval(q,Vector3(radius,.029+radius*.26,radius*1.39),FLOUR if j%5 else HONEY,Vector3(.0,2.324*j,.0),.832,7)
        if j%4==0:m.oval(q+Vector3.UP*.086,Vector3(.029,.023,.067),BRASS,Vector3(.0,2.324*j,.0),.883,7)

func _van(k):
    var m=Clay.new()
    var plate=Vector3(.0,.0,.0)
    m.oval(plate,Vector3(1.03,.056,.873),BRASS,Vector3.ZERO,.849,32)
    m.oval(plate+Vector3.UP*.023,Vector3(.986,.058,.83),BLUE,Vector3.ZERO,.849,32)
    for j in 3:
        var q=plate+Vector3((j-1)*.467,.098,-.09 if j!=1 else -.287)
        m.oval(q,Vector3(.228,.056,.26),LEMON,Vector3.ZERO,.892,14)
        for side in [-1.,1.]:
            m.oval(q+Vector3(.087*side,.059,-.046),Vector3(.032,.023,.051),BLACK,Vector3.ZERO,1.,8)
        m.oval(q+Vector3(.0,.067,.07),Vector3(.104,.032,.073),Color("ff6822"),Vector3.ZERO,.82,9)
    for j in 3:m.box(plate+Vector3(.0,.151,.181+.129*j),Vector3(1.363-.136*j,.055,.128),[HONEY,COPPER,BRASS][j],.024)
    seal=k._batch(k,m)
    seal.position=Vector3(-10.01,2.471,6.268)


func _tufts(k):
    # Each little passenger keeps its own bow when it changes seats.
    for i in 3:
        var m=Clay.new()
        for side in [-1.,1.]:
            var q=Vector3(.059*side,.0,.0)
            m.oval(q,Vector3(.059,.039,.046),[RED,BLUE,Color("569835")][i],Vector3(.15,.3*side,.0),.68,9)
            m.oval(q+Vector3(.016*side,.032,.006),Vector3(.013,.009,.018),RICE,Vector3.ZERO,.89,6)
        m.oval(Vector3.ZERO,Vector3.ONE*.037,HONEY,Vector3.ZERO,.866,8)
        var pin=k._batch(blinks[i],m)
        pin.position=Grip.Tide.HEAD+Vector3(.0,.168,-.006)
        pin.rotation.z=-.244+i*.18
        finery.append(pin.mesh)
    view.tide_life.wicker(view.props.loot,.0,.0)
    for j in 3:
        var head=view.props.loot.get_meta(Grip.CACHE)["chick_"+str(j)]
        var n=MeshInstance3D.new()
        head.add_child(n)
        n.mesh=finery[j]
        n.material_override=view.cast._paint
        n.position=Grip.Tide.SLOTS[j]+Vector3(.0,.175,-.008)
        ribbons.append(n)

func _printing(k):
    # Three grains sit on each print, one for each beak. The heel is
    # slightly grey and a smaller patch of tread survives each peck.
    for left in [false,true]:
        var signum=-1. if left else 1.
        for bites in 3:
            var m=Clay.new()
            var shade=[Color("fffcdeed"),Color("ffe3a8f3"),Color("deba8c")][bites]
            m.oval(Vector3(-signum*.011,.012,-.126),Vector3(.102,.013,.071),shade,Vector3(.0,.0,.0),.67,7)
            m.oval(Vector3(.0,.012,.044),Vector3(.142,.023,.101),shade,Vector3(.0,-.136*signum,.0),.69,8)
            for j in 3:
                var foot=Vector3(signum*(-.091+.089*j),.018,.162-.025*absf(j-1.))
                m.oval(foot,Vector3(.042,.016,.046),shade,Vector3.ZERO,.91,6)
                if j<bites:continue
                m.oval(foot+Vector3(.0,.031,-.071),Vector3(.029,.027,.053),HONEY,Vector3(.0,j*2.387,.04),.91,6)
            kernels.append(m.bake())
    for i in Mill.LIMIT:
        var n=MeshInstance3D.new()
        k.add_child(n)
        n.mesh=kernels[0]
        n.material_override=view.cast._paint
        n.cast_shadow=0
        marks.append(n)

func _particles(k):
    var fleck=Clay.new()
    fleck.oval(Vector3.ZERO,Vector3(.057,.044,.091),RICE,Vector3(.17,0.,-.52),.864,6)
    for j in 37:dust.append(k._batch(k,fleck))
    var drop=Clay.new()
    drop.oval(Vector3.ZERO,Vector3(.061,.094,.062),GLOSS,Vector3.ZERO,.82,6)
    drop.oval(Vector3(-.021,.031,.022),Vector3(.027,.034,.031),FOAM,Vector3.ZERO,.88,5)
    for j in 35:spray.append(k._batch(k,drop))
    var ripple=Clay.new()
    for j in 18:
        if j%6>3:continue
        var a=j*PI/9.
        ripple.rod(Vector3(cos(a),.0,sin(a)),Vector3(cos(a+.363),.0,sin(a+.363)),.045,GLOSS,.036,5)
    for j in 6:foam.append(k._batch(k,ripple))
    var froth=Clay.new()
    froth.cord([Vector3(.0,.0,.0),Vector3(.009,.012,.176),Vector3(.025,.016,.371)],.024,GLOSS)
    froth.oval(Vector3(-.063,.0,.195),Vector3(.024,.024,.099),FOAM,Vector3.ZERO,.87,7)
    for i in 24:
        var n=k._batch(k,froth)
        n.cast_shadow=0
        spin_mist.append(n)

func _tread(f):
    var st=f.show
    var used=0
    for d in st.tracks:
        if d.eaten>=3:continue
        var node=marks[used]
        used+=1
        var age=f.tick-d.t
        var alpha=1. if d.wood else 1.-smoothstep(116.,149.,age) if d.eaten else 1.-smoothstep(410.,452.,age)
        var facing=Mill.toe(st,d)
        var p=Mill.point(st,d)+facing.orthogonal()*(.101 if d.left else -.101)
        node.visible=true
        node.mesh=kernels[(3 if d.left else 0)+d.eaten]
        node.position=view.pos(p,.097 if d.wood else .079 if M.MILL_BRIDGE.has_point(p) else .027)
        node.rotation.y=atan2(facing.x,facing.y)+(.132 if d.left else -.132)
        node.scale=Vector3.ONE*maxf(.005,alpha*(1.-.111*d.eaten)*(1.12+.44*exp(-age*.267)))
    for i in range(used,marks.size()):marks[i].visible=false

func _players(f,t):
    for w in foam:w.visible=false
    for pair in boots:
        for shoe in pair:shoe.visible=false
    for a in f.actors:
        if a.escaped or a.caught:continue
        var body=view.burglars[a.id]
        if a.deck or a.p.distance_to(Mill.ORIGIN)<=Mill.HUB:
            body.position.y+=.144 if not a.deck else .079
            body.trunk.rotation.z+=a.tilt
        elif a.wading and a.id<foam.size():
            body.position.y-=.186
            var ripple=foam[a.id]
            ripple.visible=true
            ripple.position=view.pos(a.p,-.119)
            ripple.scale=Vector3(.481,.41,.39)*(1.+.168*sin(t*9.135+a.id))
            ripple.rotation.y=t*1.8
        if a.flour>.047 and a.id<boots.size():
            for j in 2:
                var shoe=boots[a.id][j]
                shoe.visible=true
                shoe.global_transform=body.legs[j].global_transform
                shoe.scale*=.83+.23*clampf(a.flour,0.,1.)
        if a.hand in ["loot","fruit"] and a.fallen==0 and a.strike==0:
            var weight=1.-smoothstep(.012,.785,maxf(a.tension,.77 if a.aiming else 0.))
            if a.give.length_squared()>.0001:weight*=smoothstep(5.,18.,float(f.tick-a.received))
            if weight>.001:
                var lower=f.show.low*weight if a.hand=="loot" else 0.
                # A quiet bend at the knees lowers the mouth of the
                # basket. Keep the shoes grounded and both grips attached.
                body.position.y-=.154*lower
                body.trunk.rotation.x+=.114*lower
                body.mask.rotation.x+=.129*lower
                Grip._hold(body,a,view.props[a.hand],f.items[a.hand].kind,weight)
                body.position.y+=.154*lower
                body.trunk.position.y-=.154*lower
                for leg in body.legs:leg.position.x*=1.+.224*lower
    for i in 2:
        var key=Mill.RAILS[i]
        var c=f.items[key]
        var cart=view.props[key]
        var dt=f.tick-c.hit_at
        var recoil=sin(.47*maxf(0.,dt))*exp(-.125*maxf(0.,dt))
        cart.position.y=.071+.009*sin(c.roll*31.)-.01*recoil
        cart.rotation=Vector3(.016*recoil,c.yaw,-.112*recoil+.0062*c.speed)
        nubs[i].position=Vector3(-.038*recoil,.15*absf(recoil),.0)
        nubs[i].rotation.z=.13*recoil
        var drum=bumpers[i]
        drum.position=fulcrums[i]+Vector3.UP*.036*recoil
        drum.rotation.x=(1. if i==0 else -1.)*(c.roll*6.37+6.3*f.show.turn)
    var fruit=view.props.fruit
    var m=f.items.fruit
    if m.owner<0 and m.air==0:
        if Mill.board(m.p):fruit.position.y+=Mill.VERT
        elif Mill.water(m.p):fruit.position.y=-.104+.03*sin(6.*t)
    seal.transparency=.86 if f.actors.any(func(a):return a.p.x< -7.91 and a.p.y>2.71 and a.p.y<4.97) else .0

func _ducks(f,t):
    var st=f.show
    var tick=f.tick
    var basket=view.props.loot
    var squash=sin(.427*(tick-st.jump))*exp(-.132*(tick-st.jump))
    basket.scale=Vector3(1.+.138*squash,1.-.218*squash,1.+.141*squash)*(1.30 if f.items.loot.owner<0 else 1.13)
    view.tide_life.wicker(basket,maxf(0.,st.filled-1.+smoothstep(-1.,8.,tick-st.jump)),tick)
    for j in 3:
        ribbons[j].visible=st.filled>j
        if ribbons[j].visible:ribbons[j].mesh=finery[st.passengers[j]]
    if f.items.loot.owner<0 and not f.items.loot.air:
        var q=f.items.loot.p
        if Mill.board(q):basket.position.y+=Mill.VERT
        elif Mill.water(q):basket.position.y=-.117+.046*sin(t*4.86)
        elif q.distance_to(Mill.ORIGIN)<=Mill.HUB:basket.position.y+=.15
    for i in 3:
        var key=Mill.BIRDS[i]
        var o=f.items[key]
        var shadow=shadows[i]
        var duck=view.props[key]
        shadow.visible=not o.hidden
        if o.hidden:continue
        view.cast.shadow(duck,false)
        var leap=(tick-o.hopping)/float(Mill.FLIGHT) if o.hopping>=0 else 0.
        var dip=sin(PI*clampf((tick-o.peck)/8.,0.,1.))
        var blink=sin(PI*clampf((tick-o.watch)/16.,0.,1.))
        var flap=sin(PI*clampf((tick-o.missed)/14.,0.,1.)) if o.missed>=0 else 0.
        var neck=o.focus*(1.-o.pace)*(1.-dip)
        var strain=clampf(o.windup*.25,0.,1.)*(1.-o.pace)
        var arch=o.stretch*(1.-smoothstep(.0,14.,tick-o.missed)) if o.missed>=0 else leap
        var scale=1.53-.686*pow(arch,2.)
        var launch=sin(PI*leap)
        if leap==0.:duck.rotation.y=lerp_angle(duck.rotation.y,.0,.23*(1.-o.pace)*(1.-o.focus))
        duck.rotation.x=.209*dip-.55*sin(leap*TAU)-.564*blink+.102*strain-.437*flap
        duck.rotation.z=.058*sin(t*9.+i*2.)+.078*dip+.422*blink+.22*flap*sin(t*52.)
        duck.scale=Vector3(1.+.14*strain,1.-.129*strain-.17*blink,1.+.081*neck)*scale
        view.tide_life.duckling(duck,tick,o.pace,.145*sin(t*5.607+i*1.14),i,o.travel)
        var head=blinks[i]
        head.position+=Vector3(.0,.048*neck-.057*dip,.081*neck+.04*o.pace)
        head.rotation.x+=.427*dip-.171*neck+.26*launch-.125*(1.-o.pace)
        shadow.position=view.pos(o.p,.06 if o.aboard else -.148 if Mill.water(o.p) else .0)
        shadow.scale=Vector3.ONE*(1.-.31*launch)
        if o.hopping>=0:
            var look=duck.position.direction_to(basket.position)
            duck.rotation.y=atan2(look.x,look.z)

func _ambient(f,t):
    var st=f.show
    var tick=f.tick
    for j in dust.size():
        var age=tick-st.dust
        var spot=st.scatter
        var lift=.148
        var scale=1.
        if j>=13:
            var o=f.items[Mill.BIRDS[j%3]]
            age=tick-o.meal
            spot=o.p+o.face*.347
            lift=.304
            scale=.54
        var u=(age-(j%4))/22.
        var particle=dust[j]
        particle.visible=u>=0. and u<1.
        if not particle.visible:continue
        var dir=Vector2.from_angle(j*2.41)
        particle.position=view.pos(spot+dir*(.152+.676*u)*scale,lift+scale*sin(u*PI)*(.499+.167*(j%3)))
        particle.rotation=Vector3(j*3.2+u*8.295,j*.611,2.569*u)
        particle.scale=Vector3.ONE*scale*(1.-u*u)
    for j in spray.size():
        var age=tick-st.spray
        var spot=st.splash
        if j>=17:
            var i=j%2
            var c=f.items[Mill.RAILS[i]]
            age=tick-c.hit_at
            spot=Vector2(fulcrums[i].x,fulcrums[i].z)
        var u=(age-j%6)/24.
        var water=spray[j]
        water.visible=u>=0. and u<1.
        if not water.visible:continue
        var dir=Vector2.from_angle(j*2.39)
        water.position=view.pos(spot+dir*(.136+.751*u),.038+sin(u*PI)*(.329+.129*(j%4)))
        water.rotation=Vector3(.0,-dir.angle(),u*2.-.87)
        water.scale=Vector3.ONE*(1.-u*u)
    var wash=clampf(absf(st.spin)*.818,.0,1.)
    for j in spin_mist.size():
        var node=spin_mist[j]
        var angle=TAU*j/24.+.162*st.turn
        var side=Vector2.from_angle(angle)
        var p=Mill.ORIGIN+side*(4.46+.244*sin(j*31.196+.651*st.turn))
        node.position=view.pos(p,-.126+.008*cos(j+t))
        node.rotation.y=-angle
        node.scale=Vector3(.561,.76,1.)*(.22+.51*wash)*(.84+.212*sin(t*7.+2.91*j))

func _preview(f):
    # Preserve the common projection, including all its visibility rules.
    # A heavier basket inherits a smaller launch speed.
    var marks_on=view.factory.cues
    var a=f.actors.back()
    if not marks_on.preview.visible or a.hand!="loot" or f.show.filled==0:return
    var step=view.sim.throw_velocity(a,"loot")*Mill.load_drag(f.show.filled)/60.
    var p=a.p
    var count=0
    for k in range(1,30):
        var prev=p
        p=view.sim.airborne(p,step)
        if p.distance_to(prev)<.004:break
        if k>=5 and (k-5)%3==0:
            var u=k/32.
            marks_on.points[count].position=view.pos(p,.72*(1.-u)+sin(PI*u)*1.4)
            count+=1
    for j in marks_on.points.size():marks_on.points[j].visible=j<count

func refresh(f,t):
    deck.rotation.y=-f.show.turn
    grain.position=view.pos(f.show.crumb)
    _tread(f)
    _ducks(f,t)
    _players(f,t)
    _ambient(f,t)
    _preview(f)

