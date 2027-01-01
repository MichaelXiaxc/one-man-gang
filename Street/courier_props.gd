extends RefCounted
## The hotel's striped concierge, the valuer's curtain, a spring-mounted
## cork receiver and two quite different glints. All poses read the film.
const Run=preload("res://courier.gd")
const Cat=preload("res://courier_cat.gd")
const Clay=preload("res://cast_mesh.gd")
const Hand=preload("res://cast_river_life.gd")
const NIGHT=Color("20152b")
const EDGE=Color("142c3a")
const VELVET=Color("4b1534")
const PLUM=Color("752154")
const SILK=Color("ae376b")
const BRONZE=Color("a35124")
const GOLD=Color("f7ab45")
const HONEY=Color("ffdf83")
const TEAL=Color("175e63")
const MINT=Color("3eb4a4")
const ICE=Color("66dfef")
const GLASS=Color("aeffffc4")
const LIQUID=Color("e8ffffc0")
const CREAM=Color("fff2cc")
const CORK=Color("d89049")
const PINK=Color("ff174c91")
const PEAK=Color("ffdbb487")
const AMBER=Color("ffb211")
const BUTTON=Color("ffcf37")
const WHEAT=Color("ffd494")
const CORAL=Color("fa8b44")
const WHITE=Color("fff9e3b0")
const TOWER=Vector3(0.,1.92,-3.313)
const RAIL=Vector3(Run.CHUTE,3.914,Run.LINE)
var view
var cat=Cat.new()
var feathers=[]
var glint=[]
var receiver
var stand
var rail
var ribbons=[]
var cords=[]
var tassel
var beams=[]
var spot
var shine
var sparks=[]
var plumage=[]
var crumbs=[]
var shadows=[]
var wind=[]
var dumpling
var red_light
var logo
var catchlight
var nickels=[]

func build(k,_s):
    view=k.view
    cat.build(k)
    _shelf(k)
    _silk(k)
    _lamp(k)
    _bird_bits(k)
    _fish(k)
    _valise(k)
    for diameter in [Vector2(1.68,.981),Vector2(1.14,.883),Vector2(.774,.587),Vector2(.641,.462)]:
        var p=k._node(k)
        view.cast._shadow(p,diameter)
        shadows.append(p)

func _shelf(k):
    # The coin's step has real height. The guest need not use a new
    # control to climb it or to descend on the carpet side.
    var m=Clay.new()
    var p=view.pos(Run.POST)
    m.loft(p,[[-.016,.996,1.398],[.106,.999,1.402],[.137,.979,1.377]],EDGE,Vector3.ZERO,.38,24)
    for j in 5:
        var h=.135+.198*j
        var w=.96-.094*j
        var d=1.38-.187*j
        m.loft(p,[[h,w,d],[h+.146,w-.019,d-.019]],VELVET if j%2 else TEAL,Vector3.ZERO,.378,22)
        m.loft(p,[[h+.136,w,d],[h+.151,w+.014,d+.014],[h+.176,w+.013,d+.013]],GOLD,Vector3.ZERO,.378,22)
        m.loft(p,[[h+.167,w,d],[h+.197,w-.019,d-.019]],PLUM if j%2 else EDGE,Vector3.ZERO,.38,22)
        for s in [-1.,1.]:
            var q=p+Vector3(.337*s,h+.214,d-.104)
            m.rod(q-Vector3.RIGHT*.042,q+Vector3.RIGHT*.042,.013,HONEY)
    m.loft(p,[[1.116,.542,.572],[1.138,.514,.548]],MINT,Vector3.ZERO,.712,24)
    m.loft(p,[[1.139,.477,.513],[1.149,.462,.489]],TEAL,Vector3.ZERO,.766,24)
    m.loop(p+Vector3.UP*1.147,.406,.024,BRONZE,Vector3.ZERO,24)
    m.loop(p+Vector3.UP*1.156,.407,.014,HONEY,Vector3.ZERO,24)
    for i in 12:
        var a=i*TAU/12.
        var q=p+Vector3(.467*sin(a),1.147,.467*cos(a))
        m.rod(q,q+Vector3.UP*.015,.023,HONEY,.022,7)
    stand=k._batch(k,m)
    # A shallow padded tray, recognisably made by the same workshop
    # as the cat's double-handled saddle.
    m=Clay.new()
    p=view.pos(Run.PLATE)
    m.loft(p,[[.023,.923,.679],[.094,1.064,.829],[.217,1.14,.857]],EDGE,Vector3.ZERO,1.,32)
    m.loft(p,[[.134,1.12,.868],[.208,1.178,.896],[.26,1.146,.862]],GOLD,Vector3.ZERO,1.,32)
    m.loft(p,[[.255,1.129,.846],[.278,1.087,.798]],CORK,Vector3.ZERO,1.,32)
    m.loft(p,[[.277,.925,.672],[.288,.89,.649]],TEAL,Vector3.ZERO,.913,32)
    for j in 28:
        var u=j*TAU/28.
        var q=p+Vector3(.997*cos(u),.281,.738*sin(u))
        m.oval(q,Vector3(.024,.013,.069),HONEY,Vector3(.0,-u,.0),.84,7)
    for side in [-1.,1.]:
        var q=p+Vector3(.0,.268,.815*side)
        m.rod(q-Vector3.RIGHT*.314,q+Vector3.RIGHT*.314,.072,BRONZE,-1.,14)
        m.rod(q-Vector3.RIGHT*.241,q+Vector3.RIGHT*.241,.078,MINT,-1.,14)
        for end in [-1.,1.]:
            m.oval(q+Vector3.RIGHT*end*.316,Vector3(.076,.079,.081),HONEY)
    receiver=k._batch(k,m)
    # A paw woven into the lining of the cork.
    m=Clay.new()
    m.oval(p+Vector3(.0,.292,.047),Vector3(.193,.016,.153),MINT,Vector3.ZERO,.876,14)
    for j in 3:
        var q=p+Vector3((j-1)*.154,.293,-.167+.051*absf(j-1))
        m.oval(q,Vector3(.064,.014,.079),MINT,Vector3(.0,(j-1)*.528,.0),.894,9)
    k._batch(receiver,m)

func _silk(k):
    # Eight independent folds. The low silk hem brushes the button. The
    # floor of the little counter is left clear for the cat's hind feet.
    var m=Clay.new()
    var axis=Vector3(-.384,.0,1.)
    var p=RAIL-axis*.792
    var foot=Vector3(p.x,.0,p.z)
    m.rod(foot,p,.058,BRONZE,-1.,12)
    for h in [.103,1.37,2.6,3.74]:
        var q=foot+Vector3.UP*h
        m.loft(q,[[-.086,.068,.068],[-.052,.098,.098],[.052,.098,.098],[.091,.069,.069]],GOLD,Vector3.ZERO,1.,12)
    m.cord([p-Vector3.UP*.571,p+Vector3(.0,-.211,.102),p+Vector3(.0,-.082,.262),p+Vector3(.0,.0,.589)],.027,GOLD)
    m.rod(p,RAIL+axis*.81,.056,GOLD,-1.,14)
    for side in [-1.,1.]:
        var q=RAIL+axis*.794*side
        m.oval(q,Vector3.ONE*.109,HONEY,Vector3.ZERO,.92,11)
        m.oval(q+Vector3.BACK*.077*side,Vector3.ONE*.068,EDGE,Vector3.ZERO,.922,9)
    m.rod(RAIL-Vector3.RIGHT*1.22-Vector3.BACK*.583,RAIL-Vector3.BACK*.583,.031,BRONZE)
    m.oval(RAIL-Vector3.RIGHT*1.22-Vector3.BACK*.583,Vector3.ONE*.07,HONEY)
    rail=k._batch(k,m)
    for j in 8:
        m=Clay.new()
        var fall=.983+.059*cos(j*PI)+.084*(1.-absf(j-3.5)/3.5)
        var color=[VELVET,PLUM,SILK,PLUM][j%4]
        m.loft(Vector3.ZERO,[[-fall,.047,.116,.0,.0],[-fall+.089,.062,.123,.0,.0],[-.331,.068,.104,.033,.0],[-.093,.057,.097,.0,.0],[.0,.033,.068]],color,Vector3.ZERO,.571,10)
        m.loft(Vector3.ZERO,[[-fall+.066,.057,.126],[-fall+.093,.068,.129]],GOLD,Vector3.ZERO,.641,9)
        m.rod(Vector3(.057,-.144,.09),Vector3(.059,-fall+.17,.087),.011,HONEY)
        m.oval(Vector3(.0,-fall-.023,.0),Vector3(.038,.052,.038),HONEY,Vector3.ZERO,.93,7)
        m.loop(Vector3(.0,-.014,.0),.078,.019,GOLD,Vector3(PI*.5,.0,.0),11)
        ribbons.append(k._batch(k,m))
    for i in 3:
        cords.append(k._box(k,Vector3.ZERO,Vector3.ONE,[GOLD,SILK,GOLD][i]))
    m=Clay.new()
    m.oval(Vector3.ZERO,Vector3(.134,.077,.092),PLUM,Vector3.ZERO,.883,10)
    m.loop(Vector3.ZERO,.097,.022,GOLD,Vector3(PI*.5,.0,.0),11)
    m.loft(Vector3.ZERO,[[-.28,.084,.068],[-.091,.069,.064],[-.04,.039,.039]],SILK,Vector3.ZERO,.731,9)
    m.loop(Vector3.DOWN*.109,.068,.019,HONEY)
    tassel=k._batch(k,m)

func _lamp(k):
    var m=Clay.new()
    var p=TOWER
    m.rod(p-Vector3.UP*.461,p-Vector3.UP*.098,.057,BRONZE,-1.,10)
    m.rod(p-Vector3.UP*.421,p-Vector3.UP*.363,.129,GOLD,-1.,12)
    for j in [-1.,1.]:
        m.rod(p+Vector3(.0,-.372,.0),p+Vector3(.183*j,-.079,.0),.024,GOLD)
        m.oval(p+Vector3(.202*j,-.061,.0),Vector3(.053,.116,.057),GOLD,Vector3(.0,.0,-.24*j),.926,8)
    m.loft(p,[[-.164,.118,.098],[-.069,.212,.121],[.065,.2,.118],[.212,.046,.043]],MINT,Vector3(.0,.41,.0),.916,6)
    m.loft(p,[[.011,.182,.121],[.211,.033,.033]],ICE,Vector3(.0,.426,.0),.962,6)
    m.rod(p+Vector3(.0,-.036,.093),p+Vector3(.0,.064,.121),.079,LIQUID,.042,6)
    k._batch(k,m)
    for i in 2:
        var beam=k._box(k,Vector3.ZERO,Vector3.ONE,Color("ff284a"),true)
        var mat=beam.material_override.duplicate()
        mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
        mat.albedo_color=Color(1.,.065,.117,.74)
        mat.emission_energy_multiplier=2.27
        beam.material_override=mat
        beams.append(beam)
    m=Clay.new()
    m.oval(Vector3.ZERO,Vector3(.147,.071,.149),PINK,Vector3.ZERO,.981,15)
    m.oval(Vector3.UP*.047,Vector3(.082,.057,.083),PEAK,Vector3.ZERO,.962,11)
    spot=k._batch(k,m)
    spot.cast_shadow=0
    red_light=view._light(k,Vector3.ZERO,Color("ff133e"),2.64,1.42)
    shine=view._light(k,Vector3.ZERO,ICE,1.16,2.03)
    for j in 4:
        var star=Clay.new()
        var col=[GLASS,LIQUID,WHITE,HONEY][j]
        star.oval(Vector3.ZERO,Vector3(.037,.287,.043),col,Vector3(.741,.0,.0),.651,8)
        star.oval(Vector3.ZERO,Vector3(.226,.045,.042),col,Vector3(.741,.0,.0),.683,8)
        star.oval(Vector3.ZERO,Vector3.ONE*.077,col,Vector3.ZERO,.92,9)
        var n=k._batch(k,star)
        n.cast_shadow=0
        sparks.append(n)

func _bird_bits(k):
    var quill=Clay.new()
    quill.oval(Vector3(.0,.0,.0),Vector3(.067,.031,.202),EDGE,Vector3(.17,.0,.0),.783,8)
    quill.oval(Vector3(.0,.016,.084),Vector3(.062,.028,.126),MINT,Vector3(.18,.0,.0),.823,8)
    quill.rod(Vector3(.0,-.01,-.241),Vector3(.0,.039,.163),.016,CREAM,.008)
    for j in 11:plumage.append(k._batch(k,quill))
    for j in 6:
        feathers.append(k._batch(k,quill))
        glint.append(k._box(k,Vector3.ZERO,Vector3(.057,.038,.424),HONEY,true))
    var streak=Clay.new()
    streak.oval(Vector3.ZERO,Vector3(.022,.024,.329),LIQUID,Vector3.ZERO,.719,7)
    for j in 4:wind.append(k._batch(k,streak))

func _fish(k):
    # A fish-shaped pastry slips from the cat's tilted salver at the
    # beginning of the take. Its short flight follows its own velocity.
    var m=Clay.new()
    m.oval(Vector3(.0,.145,.0),Vector3(.224,.134,.147),WHEAT,Vector3.ZERO,.83,13)
    for j in [-1.,1.]:
        m.oval(Vector3(-.223,.147,.064*j),Vector3(.123,.061,.066),CORAL,Vector3(.0,.33*j,.0),.74,9)
        m.oval(Vector3(.126,.219,.089*j),Vector3(.031,.031,.018),NIGHT,Vector3.ZERO,.883,7)
    m.oval(Vector3(.045,.113,.126),Vector3(.092,.033,.049),CORAL,Vector3(.0,.17,.0),.81,9)
    for n in 3:
        var q=Vector3(.047-.066*n,.252,.0)
        m.rod(q-Vector3.BACK*.089,q+Vector3.BACK*.089,.019,CORK,.014)
    dumpling=k._batch(k,m)
    var fleck=Clay.new()
    fleck.oval(Vector3.ZERO,Vector3(.056,.039,.058),CREAM,Vector3(.214,.22,.11),.64,6)
    for i in 10:crumbs.append(k._batch(k,fleck))



func _valise(k):
    # Unpacked luggage on the roof. The action still happens at the doors.
    var m=Clay.new()
    m.box(Vector3(.0,.072,.0),Vector3(2.019,.266,1.158),NIGHT,.061)
    m.box(Vector3(.0,.211,.0),Vector3(2.017,.221,1.157),BRONZE,.067)
    m.box(Vector3(.0,.299,.0),Vector3(1.895,.128,1.071),CORK,.052)
    m.box(Vector3(.0,.193,.0),Vector3(2.043,.032,1.173),HONEY,.013)
    for side in [-1.,1.]:
        var offset=Vector3(.621*side,.209,.0)
        m.box(offset,Vector3(.143,.347,1.183),VELVET,.029)
        m.box(offset+Vector3.UP*.169,Vector3(.17,.041,.236),GOLD,.019)
        m.box(offset+Vector3.UP*.197,Vector3(.093,.02,.12),NIGHT,.006)
        m.rod(Vector3(.227*side,.147,.558),Vector3(.227*side,.147,.712),.046,HONEY)
    m.rod(Vector3(-.242,.147,.711),Vector3(.242,.147,.711),.061,PLUM)
    var tag=Vector3(-.118,.381,-.012)
    m.box(tag,Vector3(.71,.044,.446),CREAM,.013,Vector3(0,-.227,0))
    for j in 3:
        var q=tag+Vector3(.051-.022*j,.029,-.082+.078*j)
        m.box(q,Vector3(.382-.061*j,.018,.028),PLUM,.005,Vector3(0,-.227,0))
    logo=k._batch(k,m)
    logo.position=Vector3(-10.01,2.477,6.271)
    logo.rotation.y=.117
    catchlight=view._light(k,Vector3.ZERO,Color("8fecff"),.47,1.584)
    var midge=Clay.new()
    midge.oval(Vector3.ZERO,Vector3(.093,.051,.039),Color("c9f9ff"),Vector3.ZERO,.67,7)
    for j in 7:nickels.append(k._batch(k,midge))

func _drape(f,t):
    var st=f.show
    var flutter=exp(-.092*(f.tick-st.nick))*sin(.417*(f.tick-st.nick))
    var lift=st.drape
    var pass_by=1.-smoothstep(.1,1.53,absf(f.items.tabby.p.x-Run.CHUTE))
    var tilt=st.cloth
    var hidden=f.actors.any(func(a):return a.p.y<Run.LINE-.48 and absf(a.p.x-Run.CHUTE)<1.2)
    rail.transparency=.78 if hidden else .0
    for j in ribbons.size():
        var n=ribbons[j]
        var hem=sin(j*2.46)
        var ripple=sin(t*4.1+.73*j)
        n.position=RAIL+Vector3(.053*hem-(j-3.5)*.067,.0,(j-3.5)*.175)
        n.scale=Vector3(1.,1.-.476*lift-.016*ripple,1.)
        n.rotation=Vector3(.039*ripple,-.361+.063*hem,-.871*lift-.274*flutter-.083*pass_by+.021*ripple)
        n.transparency=.68 if hidden else .53*pass_by if j>=4 else .18*pass_by
    var p=RAIL+Vector3(-.051,-.073,-.285)
    var q=p+Vector3(-.36*lift-1.23*tilt-.059*sin(t*4.706),-.907+.33*lift-.839*tilt,.274*tilt)
    for j in 3:
        var offset=Vector3(.0,.0,(j-1)*.079)
        view._line(cords[j],p+offset,q+offset,.108 if j==1 else .035)
    tassel.position=q
    tassel.rotation.z=-.659*tilt-.21*flutter
    var bounce=sin(.528*(f.tick-st.plate))*exp(-.12*(f.tick-st.plate))
    receiver.position.y=-.093*bounce
    stand.transparency=.64 if f.actors.any(func(a):return a.p.y<Run.LINE-1.34 and absf(a.p.x-Run.POST.x)<1.) else .0
    logo.transparency=.85 if f.actors.any(func(a):return a.p.x< -7.91 and a.p.y>2.77 and a.p.y<4.96) else .0

func _actors(f,t):
    var st=f.show
    for a in f.actors:
        if a.escaped or a.caught:continue
        var body=view.burglars[a.id]
        var h=a.rise
        if Run.on_plate(a.p):h=Run.PLATE_Y
        body.position.y+=h
        if a.fallen>0:continue
        var waiting=st.path in ["out","silk"] and a.hand=="" and a.p.distance_to(f.items.loot.p)<2.096
        if waiting:
            var turn=1.-smoothstep(.819,2.10,a.p.distance_to(f.items.loot.p))
            body.pivot.rotation.y=lerp_angle(body.pivot.rotation.y,PI*.5,turn)
            body.trunk.rotation.x-=.198*turn
            body.mask.rotation.x-=.152*turn
            for arm in body.arms:arm.rotation.x=lerpf(arm.rotation.x,-1.92,turn)
        if a.hand=="":continue
        var o=f.items[a.hand]
        var n=view.props[a.hand]
        n.position.y+=h
        if o.kind in ["goldbutton","silvercoin"]:
            n.scale=Vector3.ONE
            var weight=1.-smoothstep(.012,.785,maxf(a.tension,.77 if a.aiming else 0.))
            if a.give.length_squared()>.0001:weight*=smoothstep(5.,18.,float(f.tick-a.received))
            if o.kind=="silvercoin":
                n.scale=Vector3.ONE*1.127
                n.rotation.y*=.22
                n.rotation.x=-.13
            if weight>.001:Hand._hold(body,a,n,o.kind,weight)
            if o.kind=="silvercoin":
                n.position.z+=.13*weight*absf(a.dir.x)
        elif a.hand=="mirror":
            n.position.y+=.238+.047*sin(t*12.76)
            n.rotation.x-=.247
            for arm in body.arms:arm.rotation.x-=.269
        elif a.hand=="laser":
            var look=body.position.direction_to(TOWER)
            var angle=atan2(look.x,look.z)
            body.pivot.rotation.y=lerp_angle(body.pivot.rotation.y,angle,.89)
            body.mask.rotation.x-=.172
            n.position=body.position+Vector3(.0,.73,.0)+Vector3(sin(angle),.0,cos(angle))*.67
            for arm in body.arms:arm.rotation.x-=.139

func _light(f,t):
    var st=f.show
    var m=f.items.mirror
    var mirror=view.props.mirror
    var coin=view.props.nickel
    var button=view.props.loot
    var source=view.props.laser
    var shine_on=(m.owner>=0 or f.tick-st.flash<93) and (st.beak=="loot" or f.tick-st.gleam<31 or f.tick-st.flash<93)
    var active=m.owner>=0 and st.beak=="nickel"
    var fade=1.-smoothstep(16.,31.,float(f.tick-st.gleam)) if active and f.tick-st.flash>=93 else 1.
    mirror.rotation.x+=.093*sin(t*11.)*fade+.34*(1.-fade)
    shine.light_energy=(1.51+.382*cos(t*12.8))*fade
    shine.visible=shine_on
    shine.position=mirror.position+Vector3.UP*.91
    var facet=coin.position+coin.basis*Vector3(.196,.233,-.168) if f.items.nickel.owner<0 and not f.items.nickel.fixed else coin.position+Vector3(.174,.436,.041)
    var offsets=[mirror.position+Vector3(-.14,.788,.016),facet,
        button.position+Vector3(-.316,.443,.0),TOWER+Vector3.UP*.117]
    for j in sparks.size():
        var n=sparks[j]
        var freq=12.8 if shine_on else 7.51
        var pulse=pow(.5+.5*cos(t*freq+2.191*j),3.)
        if j==1 and f.items.nickel.owner<0:pulse=1.48*pow(.5+.5*cos(t*4.12),4.)
        n.visible=(j!=3 or st.visible) and (j!=0 or not active or shine_on)
        n.position=offsets[j]
        n.scale=Vector3.ONE*(.186+.926*pulse)*(.563 if j==3 else 1.18 if j==0 and shine_on else .856)
        if active and j==0:n.scale*=fade*1.47
        if j==2 and st.seat:n.scale*=1.34
        n.rotation.z=.161*cos(t*11.3+j)
    spot.visible=st.visible
    red_light.visible=st.visible
    for n in beams:n.visible=st.visible
    if not st.visible:return
    var dir=source.position.direction_to(TOWER)
    source.rotation=Vector3(-asin(dir.y),atan2(dir.x,dir.z),.0)
    var origin=source.position+source.basis*Vector3(.0,.136,.525)
    var point=view.pos(st.red,Run.TOP+.064)
    view._line(beams[0],origin,TOWER,.025)
    view._line(beams[1],TOWER,point,.028)
    spot.position=point
    spot.scale=Vector3.ONE*(1.081+.085*sin(t*17.268))
    red_light.position=point+Vector3.UP*.254
    red_light.light_energy=2.73+.41*sin(t*12.894)

func _prizes(f,t):
    var st=f.show
    var o=f.items.loot
    var button=view.props.loot
    var coin=view.props.nickel
    var b=view.props.magpie
    if f.items.nickel.owner<0:coin.scale=Vector3.ONE
    var dt=f.tick-st.blink
    b.scale=Vector3.ONE*1.221
    view.cast.shadow(b,false)
    var nickel=f.items.nickel
    var unclaimed=not nickel.fixed and nickel.owner<0
    var loose=unclaimed and not nickel.air and st.roll<=0
    var glance=.0
    var nod=.0
    var look=f.items.magpie
    var to_coin=nickel.p-look.p
    var turn=angle_difference(look.yaw,atan2(to_coin.x,to_coin.y))
    var pitch=pow(.5+.5*cos(4.12*t),3.)
    if st.get("warning",false):
        var d=o.p-look.p
        glance=clampf(angle_difference(look.yaw,atan2(d.x,d.y)),-.51,.51)
        nod=.33+.194*sin((f.tick-st.challenge)*.329)
    elif st.locked_on:
        glance=clampf(turn,-.932,.932)
        nod=.323
    elif loose and st.beak=="loot" and f.items.mirror.owner<0 and f.tick-st.flash>93:
        var interest=(1.-smoothstep(3.7,6.932,to_coin.length()))*pitch
        glance=clampf(turn,-.964,.964)*interest
        nod=.314*interest
    if loose:
        var angle=.424+.145*cos(t*4.12)
        var swiv=.76*sin(t*2.06)
        coin.scale=Vector3.ONE*1.684
        coin.rotation=Vector3(angle,swiv,-.087*cos(t*7.17))
        # Keep the reeded edge resting on the step as it rocks.
        coin.position=view.pos(nickel.p,nickel.height+.441)-coin.basis*Vector3.UP*.15
        view.cast.shadow(coin,false)
    catchlight.position=coin.position+Vector3(-.19,.547,.13)
    catchlight.visible=unclaimed
    catchlight.light_energy=.28+.62*pitch if loose else .62
    var beak=view.river_life.magpie(b,f.tick,st.dive,maxf(st.dive,.89*(1.-smoothstep(.0,14.,dt))),st.bank,glance,nod)
    var carried=view.props[st.beak]
    carried.position=beak-Vector3.UP*(.324 if st.beak=="loot" else .221)
    carried.rotation=Vector3(-.103+.143*sin(t*8.),.184*cos(t*4.),.13*sin(t*4.836))
    view.cast.shadow(carried,false)
    if not loose and unclaimed:
        coin.scale=Vector3.ONE*1.285
        if st.roll>0:coin.rotation=Vector3(.317,.523*sin(t*7.),-18.6*t)
    for j in nickels.size():
        var u=(f.tick-st.pop-j%3)/22.
        var chip=nickels[j]
        chip.visible=u>=0. and u<1.
        if not chip.visible:continue
        var a=j*2.401
        var radius=.327+.81*u
        chip.position=coin.position+Vector3(cos(a)*radius,.198+.465*sin(PI*u),sin(a)*radius)
        chip.scale=Vector3.ONE*(1.-u)
        chip.rotation.y=-a
    if st.path in ["air","out"]:
        var spin=f.tick-(st.fall if st.path=="air" else st.kick)
        button.rotation=Vector3(-.136+.33*sin(spin*.133),.112*spin,.317*sin(.23*spin))
    if st.path=="ride":
        var age=f.tick-st.saddle
        var bounce=.106*absf(sin(.521*age))*exp(-.088*age)
        var amp=st.roll_v.x-f.items.tabby.vel.x
        button.position.y+=bounce+cat.tray.position.y-Run.TRAY-.078
        button.rotation=Vector3(-.132+.048*sin(t*9.3),.431*sin(.18*age)*exp(-.039*age),.081*amp+cat.tray.rotation.z)
        view.cast.shadow(button,false)
    if st.path=="silk":
        button.rotation=Vector3(-.111,st.cloth*.784,.054+st.cloth*.37)
        view.cast.shadow(button,false)
    if st.path=="loose" and f.tick-st.plate<48:
        var age=f.tick-st.plate
        button.position.y+=absf(sin(.412*age))*.176*exp(-.11*age)
        button.rotation.z=.259*sin(.73*age)*exp(-.089*age)
    if st.path=="beak" and o.owner<0:
        button.scale=Vector3.ONE*1.021
    else:button.scale=Vector3.ONE
    for j in plumage.size():
        var u=(f.tick-st.spark-j%4)/41.
        var n=plumage[j]
        n.visible=u>=0. and u<1.
        if not n.visible:continue
        var d=Vector2.from_angle(j*2.391)
        n.position=view.pos(st.shed+d*(.13+1.327*u),2.917+sin(u*PI)*.653-.995*u)
        n.rotation=Vector3(j*1.036+u*7.81,u*7.094,j*2.66)
        n.scale=Vector3.ONE*(1.-u)
    # The warning is attached to the bird, so a moving sparkle
    # and the flight of the chasing animal always read independently.
    for i in feathers.size():
        var n=feathers[i]
        var light=glint[i]
        var threat=st.get("warning",false)
        var k=st.get("challenge",-1)
        var u=(f.tick-k)/43.
        n.visible=threat
        light.visible=threat
        if not threat:continue
        var d=Vector3(cos(i*2.48),.33,sin(i*2.48))
        var r=(u*2.893+i*.227)
        r-=floorf(r)
        n.position=b.position+d*(.565+r*.75)-Vector3.UP*(.16+.51*r)
        n.rotation=Vector3(r*3.62,i*1.44-r*2.742,2.5*r)
        n.scale=Vector3.ONE*(1.-r)
        var phi=i*PI/3.+u*1.316
        light.position=beak+Vector3(cos(phi)*.38,.119,sin(phi)*.38)
        light.rotation.y=PI*.5-phi
        light.scale=Vector3.ONE*maxf(.016,sin(PI*minf(1.,u*1.44))*.91)
    for i in wind.size():
        var n=wind[i]
        n.visible=st.peck or st.locked_on
        if not n.visible:continue
        var p=Vector3(.847*(1. if i%2 else -1.),.269 if i>=2 else -.064,-.63-.141*i)
        n.position=b.position+b.basis*p
        n.rotation.y=b.rotation.y
        n.scale=Vector3.ONE*(.722+.338*sin(t*17.17+i))

func _snack(f,t):
    var st=f.show
    var age=f.tick-st.treat_off
    dumpling.visible=st.treat_off<0 or age<9
    dumpling.position=view.pos(st.treat,st.treat_h)
    dumpling.rotation=Vector3(.231*sin(t*8.),.18*sin(t*4.),-14.*t)
    dumpling.scale=Vector3.ONE*1.27*(1.-smoothstep(.0,9.,age) if st.treat_off>=0 else 1.)
    for j in crumbs.size():
        var u=(age-j%4)/24.
        var n=crumbs[j]
        n.visible=st.treat_off>=0 and u>=.0 and u<1.
        if not n.visible:continue
        var d=Vector2.from_angle(j*2.399)
        n.position=view.pos(st.treat+d*(.137+.571*u),.08+(.248+.146*(j%3))*sin(u*PI))
        n.rotation=Vector3(j*3.+u*4.62,t*9.,j*.64)
        n.scale=Vector3.ONE*(1.-u*u)

func _contact(f):
    var st=f.show
    var bird=f.items.magpie
    var coin=f.items.nickel
    var o=f.items.loot
    var positions=[bird.p,o.p,coin.p,st.treat]
    var heights=[bird.height,o.height,coin.height,st.treat_h]
    var active=[true,o.owner<0 and st.path not in ["beak","ride"],coin.owner<0 and not coin.fixed and (coin.air or st.roll),st.treat_off<0]
    for j in 4:
        var n=shadows[j]
        n.visible=active[j]
        if not n.visible:continue
        var y=Run.ground(positions[j])
        n.position=view.pos(positions[j],y+.009)
        n.scale=Vector3.ONE*(1.-.412*clampf((heights[j]-y)*.326,.0,1.))

func _preview(f):
    # The standard throw preview is relative to the floor. The silver
    # takes off from the height of the step under the player's feet.
    var cues=view.factory.cues
    var a=f.actors.back()
    if not cues.preview.visible or a.hand!="nickel":return
    for i in cues.points.size():
        var k=5+3*i
        cues.points[i].position.y+=Run.coin_rise(a.rise,32-k)

func refresh(f,t):
    _actors(f,t)
    _drape(f,t)
    cat.refresh(f,t)
    _snack(f,t)
    _prizes(f,t)
    _light(f,t)
    _contact(f)
    _preview(f)

