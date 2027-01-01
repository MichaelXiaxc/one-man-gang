extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const TYPES=["puck","crown","kite","vase","pearl","bao","bellweight","quilt","shard","bowl","steel","urn"]
const SHADE=Color("1b1732")
const INK=Color("171532")
const LEMON=Color("ffe153")
const SUN=Color("ffa32a")
const GOLD=Color("bb5b1d")
const JADE=Color("11b991")
const AQUA=Color("6af9ea")
const CYAN=Color("11dfe3")
const SILK=Color("fff7c9")
const DAWN=Color("fff1aace")
const FOAM=Color("e6f8ff")
const SCARLET=Color("ff364c")
const RED=Color("c0153a")
const WINE=Color("6b1633")
const BLUE=Color("1846a1")
const NAVY=Color("202976")
const RUST=Color("b65b29")
const WOOD=Color("e9933c")
const BAMBOO=Color("ffce69")
const HALFPI=PI*.5

static func build(m:Clay,kind:String):
    match kind:
        "puck":_puck(m)
        "crown":_crown(m)
        "bellweight":_weight(m)
        "kite":_kite(m)
        "vase":_vase(m)
        "pearl":_pearl(m)
        "steel":
            var p=Vector3.UP*.429
            m.oval(p,Vector3.ONE*.426,Color("586094"),Vector3.ZERO,1.,24)
            m.oval(p+Vector3.UP*.077,Vector3.ONE*.363,Color("bad5ef"),Vector3.ZERO,1.,24)
            m.loop(p,.414,.029,Color("88a0d2"),Vector3(.15,.2,.093))
            m.oval(p+Vector3(-.136,.359,.126),Vector3(.148,.068,.147),FOAM)
            m.oval(p+Vector3(.073,.369,.179),Vector3.ONE*.059,SILK)
        "bao":_bao(m)
        "urn":_urn(m)
        "quilt":_quilt(m)
        "shard":_shard(m,true)
        "bowl":_shard(m,false)

static func star(m:Clay,o:Vector3,r:float,c:Color):
    var tip=o+Vector3.UP*.047
    for i in 10:
        var a=i*PI*.2
        var b=a+PI*.2
        var p=o+Vector3(sin(a),0.,-cos(a))*r*(1. if i%2==0 else .445)
        var q=o+Vector3(sin(b),0.,-cos(b))*r*(.445 if i%2==0 else 1.)
        m.face([tip,p,q],c if i%2==0 else c.darkened(.13),Vector3.UP)

static func _puck(m:Clay):
    m.loft(Vector3.ZERO,[[.02,.48,.48],[.07,.554,.554],[.351,.554,.554],[.401,.49,.49]],SHADE,Vector3.ZERO,1.,32)
    m.loop(Vector3(0,.138,0),.547,.028,SUN,Vector3.ZERO,32)
    m.loop(Vector3(0,.277,0),.547,.028,RED,Vector3.ZERO,32)
    m.rod(Vector3(0,.397,0),Vector3(0,.436,0),.455,GOLD,.436,32)
    m.loop(Vector3(0,.442,0),.433,.043,LEMON,Vector3.ZERO,32)
    m.loop(Vector3(0,.45,0),.391,.012,SILK,Vector3.ZERO,32)
    star(m,Vector3(0,.452,0),.361,LEMON)
    for i in 24:
        var basis=Basis(Vector3.UP,i*TAU/24.)
        m.box(basis*Vector3(0,.202,.556),Vector3(.05,.075,.014),Color("3d405b"),.006,Vector3(0,i*TAU/24.,0))

static func _crown(m:Clay):
    m.loft(Vector3.ZERO,[[.018,.473,.473],[.187,.545,.545],[.613,.618,.618],[.744,.48,.48],[.78,.26,.26]],RED,Vector3.ZERO,.96,20)
    for i in 7:
        var d=Vector3(sin(i*TAU/7.),0,cos(i*TAU/7.))
        m.oval(d*.281+Vector3.UP*.608,Vector3(.322,.287,.319),SCARLET)
        m.rod(d*.486+Vector3.UP*.13,d*.623+Vector3.UP*.842,.139,SUN,.025)
        m.rod(d*.63+Vector3.UP*.82,d*.666+Vector3.UP*.887,.038,LEMON,.021)
        m.oval(d*.665+Vector3.UP*.912,Vector3.ONE*.082,DAWN)
        m.oval(d*.578+Vector3.UP*.275,Vector3.ONE*.135,GOLD)
        m.oval(d*.626+Vector3.UP*.283,Vector3.ONE*.099,AQUA if i%2==0 else RED)
        m.oval(d*.675+Vector3.UP*.334,Vector3.ONE*.04,FOAM)
    m.rod(Vector3.UP*.079,Vector3.UP*.366,.524,SUN,.583,24)
    for y in [.125,.36]:
        m.loop(Vector3.UP*y,.53+y*.133,.054,LEMON,Vector3.ZERO,24)
    for i in 16:
        var a=i*TAU/16.
        m.oval(Vector3(sin(a)*.541,.072,cos(a)*.541),Vector3.ONE*.085,SILK)
    m.oval(Vector3.UP*.936,Vector3(.147,.134,.147),LEMON)
    m.oval(Vector3.UP*1.039,Vector3(.095,.189,.095),CYAN)

static func _weight(m:Clay):
    m.loop(Vector3.UP*.967,.186,.063,SUN,Vector3(HALFPI,0,0),16)
    m.loft(Vector3.ZERO,[[0.,.37,.35],[.13,.5,.48],[.65,.36,.34],[.89,.25,.25],[.92,.17,.17]],INK,Vector3.ZERO,.53)
    m.box(Vector3(0,.42,0),Vector3(.889,.126,.864),SCARLET,.055)
    m.loop(Vector3.UP*.86,.264,.041,LEMON)

static func _kite(m:Clay):
    # Diamond cut silk, patches on both faces and a forked swallow tail.
    var origin=Vector3(0,.45,0)
    var front=Vector3(0,.535,-.865)
    var back=Vector3(0,.36,.609)
    for sign in [-1.,1.]:
        var side=Vector3(sign*.799,.404,-.217)
        m.face([front,side,origin],SCARLET,Vector3.UP)
        m.face([back,side,origin],SUN,Vector3.UP)
        m.cord([front,side,back],.038,GOLD)
        m.face([side,Vector3(sign*.659,.37,.258),Vector3(sign*.326,.417,.102)],LEMON,Vector3.UP)
        m.oval(Vector3(.234*sign,.55,-.406),Vector3(.194,.144,.194),SILK)
        m.oval(Vector3(.234*sign,.648,-.373),Vector3(.115,.073,.116),INK)
        m.oval(Vector3(.219*sign,.706,-.39),Vector3.ONE*.03,FOAM)
        m.face([back,Vector3(sign*.52,.28,1.09),Vector3(sign*.269,.355,.499)],RED,Vector3.UP)
        for j in 3:
            var a=Vector3(.236*sign,.487,.02+j*.143)
            m.rod(a,a+Vector3(-.204*sign,0,.128),.037,SILK)
    m.rod(front,back,.026,WOOD)

static func _vase(m:Clay):
    var celadon=Color("82d4ef")
    var porcelain=Color("f7fbff")
    m.loft(Vector3.ZERO,[[.014,.238,.238],[.079,.288,.288],[.162,.279,.279],[.388,.433,.433],[.619,.508,.508],[.823,.465,.465],[.983,.272,.272],[1.066,.182,.182],[1.244,.176,.176],[1.308,.265,.265],[1.336,.261,.261]],porcelain,Vector3.ZERO,1.,24)
    m.rod(Vector3.UP*1.331,Vector3.UP*1.342,.236,NAVY,.197,24)
    for ring in [[.086,.289],[.15,.295],[.358,.416],[.835,.471],[.914,.376],[1.104,.186],[1.237,.18],[1.325,.262]]:
        m.loop(Vector3.UP*ring[0],ring[1],.018,BLUE if ring[0]<1.3 else SUN,Vector3.ZERO,24)
    for i in 10:
        var a=float(i)*TAU/10.
        var d=Vector3(sin(a),0.,cos(a))
        m.rod(d*.337+Vector3.UP*.242,d*.416+Vector3.UP*.355,.017,BLUE,.052)
        m.rod(d*.335+Vector3.UP*.926,d*.246+Vector3.UP*.993,.052,celadon,.029)
        var stem=d*.515+Vector3.UP*.61
        for j in 5:
            var b=float(j)*TAU/5.
            var tip=stem+d.cross(Vector3.UP)*sin(b)*.109+Vector3.UP*cos(b)*.109
            m.oval(tip-d*.032,Vector3.ONE*.081,BLUE if i%2==0 else celadon)
        m.oval(stem,Vector3.ONE*.061,LEMON if i%2==0 else BLUE)

static func _quilt(m:Clay):
    m.box(Vector3(0,.115,0),Vector3(2.51,.206,1.68),RED,.092)
    m.box(Vector3(0,.18,0),Vector3(2.35,.17,1.549),Color("ef8868"),.08)
    for i in 5:
        for j in 3:
            m.box(Vector3((i-2)*.446,.261,(j-1)*.439),Vector3(.403,.033,.401),SCARLET if (i+j)%2==0 else SUN,.016)
    for x in [-1.,1.]:
        m.cord([Vector3(x*1.11,.11,-.25),Vector3(x*1.388,.145,-.18),Vector3(x*1.388,.145,.18),Vector3(x*1.11,.11,.25)],.049,SILK)

static func _pearl(m:Clay):
    var p=Vector3.UP*.555
    m.oval(p,Vector3.ONE*.548,Color("63baff"),Vector3.ZERO,1.,24)
    m.oval(p+Vector3.UP*.056,Vector3.ONE*.498,Color("94f6feed"),Vector3.ZERO,1.,24)
    m.loop(p,.544,.032,Color("2f5af7"),Vector3(.53,.137,-.357),24)
    m.loop(p,.544,.026,DAWN,Vector3(.328,.137,-.357),24)
    m.oval(p+Vector3(-.157,.474,.187),Vector3(.184,.062,.166),Color("ffffffa2"),Vector3(.247,.133,.332))
    m.oval(p+Vector3(.076,.51,.236),Vector3.ONE*.063,Color("fff9dbaf"))
    m.oval(p+Vector3(.334,.34,-.235),Vector3.ONE*.081,Color("efa6e2"))

static func _bao(m:Clay):
    m.rod(Vector3.UP*.039,Vector3.UP*.19,.59,RUST,.622,28)
    m.rod(Vector3.UP*.116,Vector3.UP*.48,.629,BAMBOO,.631,28)
    m.rod(Vector3.UP*.469,Vector3.UP*.49,.599,RUST,.599,28)
    for y in [.067,.19,.385,.484]:
        m.loop(Vector3.UP*y,.622,.042,WOOD,Vector3.ZERO,28)
    for i in 24:
        var a=float(i)*TAU/24.
        var d=Vector3(sin(a),0.,cos(a))
        m.rod(d*.632+Vector3.UP*.12,d*.632+Vector3.UP*.475,.019,WOOD)
    m.oval(Vector3.UP*.646,Vector3(.58,.37,.58),SILK)
    for i in 10:
        var a=float(i)*TAU/10.
        var d=Vector3(sin(a),0.,cos(a))
        m.oval(d*.249+Vector3.UP*.808,Vector3(.15,.256,.255),Color("fff3cf"),Vector3(-.66,a,.04))
        m.rod(Vector3.UP*.99+d*.186,Vector3.UP*1.121+d*.071,.093,SILK,.058)
    m.oval(Vector3.UP*1.145,Vector3(.094,.051,.096),RED)
    for x in [-1.,1.]:
        m.oval(Vector3(x*.197,.847,.439),Vector3(.051,.067,.045),GOLD)

static func _shard(m:Clay,upper:bool):
    if upper:
        m.loft(Vector3.ZERO,[[.02,.481,.481],[.187,.46,.46],[.284,.292,.292],[.44,.173,.173],[.603,.187,.187],[.699,.25,.25]],FOAM,Vector3.ZERO,1.,24)
        m.rod(Vector3.UP*.687,Vector3.UP*.695,.217,NAVY)
        m.loop(Vector3.UP*.699,.253,.033,LEMON)
        m.loop(Vector3.UP*.251,.361,.027,BLUE)
        m.loop(Vector3.UP*.478,.181,.026,BLUE)
    else:
        m.loft(Vector3.ZERO,[[.014,.25,.25],[.128,.27,.27],[.39,.435,.435],[.629,.510,.510]],FOAM,Vector3.ZERO,1.,24)
        m.rod(Vector3.UP*.623,Vector3.UP*.647,.501,BLUE,.459,24)
        m.loop(Vector3.UP*.133,.27,.024,BLUE)
        m.loop(Vector3.UP*.292,.374,.025,BLUE)
    for i in 12:
        var a=i*TAU/12.
        var d=Vector3(sin(a),0.,cos(a))
        var p=d*(.471 if upper else .5)+Vector3.UP*(.091 if upper else .523)
        m.oval(p,Vector3(.071,.104,.075),BLUE)
        var start=p+Vector3.UP*(-.063 if upper else .09)
        var point=d.rotated(Vector3.UP,.15)*.489+Vector3.UP*((.016 if i%2==0 else .063) if upper else (.788 if i%2==0 else .686))
        m.rod(start,point,.092,LEMON,.021)

static func _urn(m:Clay):
    m.loft(Vector3.ZERO,[[.033,.369,.369],[.139,.432,.432],[.582,.528,.528],[.814,.481,.481],[.997,.362,.362]],GOLD,Vector3.ZERO,1.,24)
    m.loop(Vector3.UP*.11,.429,.047,SUN,Vector3.ZERO,24)
    m.loop(Vector3.UP*.791,.49,.043,SUN,Vector3.ZERO,24)
    m.loop(Vector3.UP*.607,.524,.039,JADE,Vector3.ZERO,24)
    m.loop(Vector3.UP*.469,.49,.039,JADE,Vector3.ZERO,24)
    m.rod(Vector3.UP*.98,Vector3.UP*1.157,.442,WOOD,.176,20)
    m.loop(Vector3.UP*1.001,.438,.034,LEMON,Vector3.ZERO,24)
    m.oval(Vector3.UP*1.222,Vector3(.109,.099,.109),LEMON)
    m.cord([Vector3(-.43,.53,0.),Vector3(-.702,.646,0.),Vector3(-.829,1.044,0.)],.112,SUN)
    m.loop(Vector3(-.829,1.044,0),.127,.043,LEMON)
    m.rod(Vector3(-.829,1.018,0.),Vector3(-.829,1.058,0.),.099,INK)
    m.cord([Vector3(.398,.84,0.),Vector3(.729,.931,0.),Vector3(.824,.664,0.),Vector3(.698,.344,0.),Vector3(.406,.273,0.)],.076,WINE)
    for j in 12:
        var d=Vector3(sin(j*TAU/12.),0,cos(j*TAU/12.))
        m.oval(d*.522+Vector3.UP*.54,Vector3.ONE*.071,LEMON)
