extends "res://festival.gd"
const Gala=preload("res://banquet.gd")
const House=preload("res://atlas_reprise.gd")
const Goods=preload("res://cast_expo.gd")
const PEACH=Color("ff9e94")
const CERISE=Color("cd1644")
const BLUE=Color("2155a7")
const GOLDEN=Color("ffdc57")
var guests=preload("res://wedding_props.gd").new()
var beam
var springs=[]
var clowns=[]
var petals=[]
var dais
var slip
var shadow
var candied=[]
class Flowers:
    static func build(m,_kind):
        var cream=Color("fff4d2")
        var stem=Color("077354")
        for j in 9:
            var theta=j*2.403
            var d=Vector3(cos(theta),.0,sin(theta))
            var tip=Vector3.UP*(.754+.073*sin(j*3.))+d*sqrt(j/9.)*.446
            m.rod(d*.073,tip,.032,stem)
            m.oval(tip*.751+d*.154,Vector3(.087,.23,.168),Color("18a76d"),Vector3(.0,-theta,-.89))
            var c=[Color("ff9e94"),Color("ec1844"),cream][j%3]
            for i in 5:
                var p=tip+Vector3(sin(i*1.257),.0,cos(i*1.257))*.109
                m.oval(p,Vector3(.113,.117,.086),c,Vector3(.886,i*1.257,.0))
            m.oval(tip+Vector3.UP*.044,Vector3.ONE*.098,Color("ffbb20"))
        m.loft(Vector3.ZERO,[[.104,.11,.11],[.254,.167,.167],[.513,.424,.424]],cream)
        for side in [-1.,1.]:
            m.loop(Vector3(side*.15,.241,.176),.139,.038,Color("fa1e45"),Vector3(1.5,.1,.63))
            m.rod(Vector3(0.,.211,.174),Vector3(.17*side,.031,.206),.049,Color("ff475c"),.068)

func build(k,_s):
    init(k)
    var m=Clay.new()
    guests.view=view
    guests.kit=k
    guests._table(m,Gala.TABLE,false)
    for i in Gala.CARDS:
        guests._stand(i)
        guests.cards[i].get_parent().position=view.pos(Gala.card(i),.934)
    var axle=view.pos(Gala.BOARD)
    for side in [-1.,1.]:
        var p=axle+Vector3.BACK*side*.541
        m.box(p+Vector3.UP*.052,Vector3(1.55,.105,.214),RUST,.039)
        for d in [-1.,1.]:
            m.rod(p+Vector3.RIGHT*d*.562,p+Vector3.UP*.437,.083,RED)
        m.rod(p+Vector3.UP*.382,p+Vector3(.0,.382,side*.263),.166,GOLD)
    beam=k._node(k,axle+Vector3.UP*.352)
    var b=Clay.new()
    b.box(Vector3.ZERO,Vector3(6.518,.151,1.162),RUST,.061)
    b.box(Vector3.UP*.058,Vector3(6.487,.116,1.184),GOLD,.039)
    for j in 13:
        b.box(Vector3((j-6)*.259,.14,0.),Vector3(.251,.076,1.076),MILK if j%2 else GOLDEN,.016)
    for i in 2:
        var side=i*2.-1.
        var p=Vector3(side*2.471,.151,.0)
        b.box(p,Vector3(1.816,.172,1.524),INK,.087)
        b.box(p+Vector3.UP*.057,Vector3(1.757,.152,1.507),BLUE if i else CERISE,.074)
        for dx in [-1.,1.]:
            b.box(p+Vector3(dx*.766,.143,0.),Vector3(.075,.043,1.418),MILK,.022)
        Goods.star(b,p+Vector3.UP*.15,.536,GOLDEN)
        var d=Clay.new()
        d.oval(Vector3.ZERO,Vector3.ONE*.182,CERISE if i==0 else BLUE)
        d.loop(Vector3.ZERO,.181,.029,MILK,Vector3(.0,.17,.64))
        d.loop(Vector3.ZERO,.182,.028,GOLDEN,Vector3(.71,.14,-.714))
        d.oval(Vector3(.0,.102,.144),Vector3.ONE*.043,MILK)
        clowns.append(k._batch(k,d))
    for z in [-.679,.679]:
        var tip=Vector3(-3.431,.372,z)
        b.rod(tip,tip+Vector3.RIGHT*1.78,.038,GOLD)
        for i in 5:
            var p=tip+Vector3.RIGHT*i*.443
            b.rod(p-Vector3.UP*.206,p+Vector3.UP*.04,.026,MILK)
            b.oval(p+Vector3.UP*.045,Vector3.ONE*.053,GOLD)
    k._batch(beam,b)
    # A low draped flower bower. People duck under it, a tray rings the bells.
    for x in [-6.364,-1.084]:
        var p=Vector3(x,1.042,House.RACK_Z)
        m.rod(p,p+Vector3.UP*1.289,.083,RUST)
        m.rod(p,p+Vector3.UP*.21,.141,GOLD)
        m.oval(p+Vector3.UP*1.326,Vector3.ONE*.158,GOLD)
    m.rod(Vector3(-6.371,2.319,House.RACK_Z),Vector3(-1.084,2.319,House.RACK_Z),.069,GOLD)
    for i in 22:
        var p=Vector3(-6.203+.239*i,2.331,House.RACK_Z)
        if i%4==2:
            m.rod(p-Vector3.UP*.285,p,.029,RED)
            m.oval(p-Vector3.UP*.304,Vector3(.09,.112,.09),GOLDEN)
        m.oval(p,Vector3(.193,.103,.093),MILK if i%2 else PEACH)
        m.oval(p+Vector3.UP*.081,Vector3.ONE*.074,CERISE)
    var c=Clay.new()
    c.rod(Vector3.ZERO,Vector3.UP*.139,.738,BLUE,.716,25)
    c.loop(Vector3.UP*.14,.658,.047,GOLD)
    Goods.star(c,Vector3.UP*.149,.551,MILK)
    dais=k._batch(k,c)
    dais.position=view.pos(Gala.UPSTAIRS,1.05)
    slip=k._batch(k,c)
    slip.position=view.pos(House.NAPKIN_STONE,House.STONE_Y-.082)
    slip.scale=Vector3(.83,.741,.83)
    k._batch(k,m)
    shadow=k._batch(k,claydisc())
    var chip=Clay.new()
    chip.oval(Vector3.ZERO,Vector3(.034,.129,.044),PEACH,Vector3(.0,.0,.623))
    for j in 22:petals.append(k._batch(k,chip))

func claydisc():
    var m=Clay.new()
    m.oval(Vector3.ZERO,Vector3(.338,.029,.284),Color("76432c"))
    return m
func refresh(f,t):
    var st=f.show
    for i in Gala.CARDS:
        var p=guests.cards[i]
        var u=0. if st.cards[i]<0 else clampf((f.tick-st.cards[i])/10.,.0,1.)
        p.rotation.z=-st.slope[i]*u*u*1.143
    for a in f.actors:
        var n=view.burglars[a.id]
        if a.caught or a.escaped:continue
        n.position.y+=a.elev
        if a.flying:
            var pop=sin(PI*a.vault)
            n.pivot.rotation.x=-TAU*smoothstep(.092,.881,a.vault)
            n.position.y+=pop*1.32
            n.pivot.position.y+=pop*.611
            n.pivot.position.z+=pop*.451
            view.cast.shadow(n,false)
        elif a.board:
            n.trunk.rotation.z-=st.spring*.531
        elif absf(a.p.y-House.RACK_Z)<.468 and House.dining_height(a.p)>.6:
            n.trunk.rotation.x=.401
            n.pivot.position.y-=.219
    view.river_life.carry(f,view.burglars,view.props)
    var dish=f.items.loot
    shadow.visible=false
    for k in ["loot","napkin","bouquet"]:
        var o=f.items[k]
        var item=view.props[k]
        if o.air:
            var u=o.air/32.
            item.position.y+=lerpf(o.degree,o.high,u)
            if k=="loot":
                item.rotation=Vector3(.319*sin(t*14.),u*PI*3.,.137)
                shadow.visible=Gala.dunk(o.p)
                shadow.position=view.pos(o.p,-.112)
        elif o.owner>=0:
            if k=="bouquet":item.position.y+=f.actors[o.owner].elev
        elif o.loose:item.rotation.z=.172*sin(12.*t)
        elif Gala.pad(o.p)!=0:
            item.rotation.z=st.spring
            item.position.y=.663+o.p.x*sin(st.spring)
    var pop=f.tick-st.poke
    dais.scale.y=1.+1.101*sin(PI*clampf(pop/15.,.0,1.))+.139*sin(4.3*t)
    beam.rotation.z=st.spring
    for i in 2:
        var side=i*2.-1.
        var u=clampf((f.tick-st.pulse[i])/44.,.0,1.)
        var h=sin(PI*u)
        var p=Gala.BOARD+Vector2(side*(2.631+.092*h),-.756-.152*h)
        clowns[i].position=view.pos(p,.846+side*2.63*sin(st.spring)+2.114*h)
        clowns[i].rotation.z=side*TAU*u
    var nap=view.props.napkin
    var stretch=smoothstep(.0,19.,f.tick-st.rattle) if st.cushion>=0 else .0
    var dip=sin(TAU*clampf((f.tick-st.bounce)/22.,.0,1.)) if st.bounce>=0 else .0
    nap.scale=Vector3(1.133+stretch*.467,1.263-.56*stretch-.301*dip,1.116+.908*stretch)
    if st.cushion>=0:nap.rotation.y=.0
    var at=st.bounce if st.bounce>st.spark else st.spark
    tuft(nap.position+Vector3.UP*.267 if st.bounce>st.spark else view.pos(st.spot,.877),f.tick-at)
    for i in petals.size():
        var p=petals[i]
        var u=(f.tick-st.poke-i*.487)/33.
        p.visible=u>=0. and u<1.
        if p.visible:
            var d=Vector2.from_angle(i*2.402)
            p.position=view.pos(Gala.UPSTAIRS+d*(.222+1.044*u),1.167+sin(PI*u)*(.881+.442*cos(i)))
            p.rotation=Vector3(t*14.+i,i,sin(i+t))
            p.scale=Vector3.ONE*(1.288-u)
