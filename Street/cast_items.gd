extends RefCounted
## Evidence and small props. +Z is front, except that the shopping cart faces -X.

const Clay = preload("res://cast_mesh.gd")
const INK = Color("121429")
const TAR = Color("1d2141")
const STEEL = Color("849fc0")
const IRON = Color("404965")
const ALU = Color("bfdbf0")
const WHITE = Color("f0fcff")
const MILK = Color("ffefdc")
const RED = Color("ed2346")
const CORAL = Color("ff5163")
const SUN = Color("ffc037")
const GOLD = Color("f4a22a")
const BRASS = Color("b4672c")
const MINT = Color("47f9c5")
const CYAN = Color("33d9ff")
const BLUE = Color("1c55d7")
const TEAL = Color("17736e")
const GLOW = Color("72ecc8a3")
const LED = Color("ff274460")
const HONEY = Color("ffe966d5")
const CASH = Color("60cf97")
const FACE = Vector3(PI/2.,0.,0.)

static func footprint(kind:String) -> Vector2:
	match kind:
		"painting","copy": return Vector2(1.56,.71)
		"portrait": return Vector2(2.53,.86)
		"cart": return Vector2(2.43,1.42)
		"car": return Vector2(2.41,3.23)
		"piano": return Vector2(2.86,2.72)
		"trunk": return Vector2(1.85,1.25)
		"diamond","cone": return Vector2(.82,.82)
		"laser": return Vector2(.61,1.21)
		"cat": return Vector2(1.1,1.57)
		_: return Vector2(1.51,1.35)

static func build(m:Clay, kind:String) -> void:
	match kind:
		"till": _till(m)
		"diamond": _diamond(m)
		"painting","copy": _painting(m,kind=="copy")
		"portrait": _portrait(m)
		"cat": _cat(m)
		"gold": _safe(m)
		"machine": _machine(m)
		"cart": _cart(m)
		"car": _car(m)
		"sign": _sign(m)
		"camera": _camera(m)
		"laser": _laser(m)
		"socket": _socket(m)
		"cone": _cone(m)
		"can": _can(m,RED)
		"can2": _can(m,TEAL)
		"can3": _can(m,GOLD)
		_: m.box(Vector3(0,.211,0),Vector3(.64,.422,.52),MILK,.052)

static func _can(m:Clay,paint:Color) -> void:
	# Centre-pivoted so that a bounced tin can settle on its side and roll.
	m.loft(Vector3.ZERO,[[-.154,.092,.092],[-.128,.111,.111],[.128,.111,.111],[.154,.092,.092]],paint,Vector3.ZERO,1.,12)
	m.rod(Vector3(0,-.163,0),Vector3(0,-.144,0),.102,ALU,-1.,12)
	m.rod(Vector3(0,.144,0),Vector3(0,.163,0),.102,ALU,-1.,12)
	m.rod(Vector3(0,.163,0),Vector3(0,.166,0),.081,STEEL,-1.,12)
	m.rod(Vector3(0,.166,.045),Vector3(0,.169,.045),.028,INK)
	m.box(Vector3(0,.171,-.011),Vector3(.042,.011,.071),ALU,.004)
	m.rod(Vector3(0,-.034,0),Vector3(0,.033,0),.112,MILK,-1.,12)
	for s in [-1.,1.]:
		m.oval(Vector3(0,0,s*.104),Vector3(.066,.068,.019),SUN,Vector3.ZERO,1.,8)
		m.box(Vector3(0,0,s*.121),Vector3(.038,.069,.012),paint,.003,Vector3(0,0,-.48))

static func _till(m:Clay) -> void:
	# Cherry enamel register with a sprung drawer, green display and paper receipt.
	m.box(Vector3(0,.071,0),Vector3(1.076,.142,.86),INK,.044)
	m.box(Vector3(0,.208,0),Vector3(1.118,.242,.924),RED,.056)
	m.box(Vector3(0,.196,.454),Vector3(.956,.163,.082),IRON,.028)
	m.box(Vector3(0,.206,.491),Vector3(.888,.109,.048),MILK,.022)
	m.box(Vector3(0,.218,.538),Vector3(.34,.052,.055),SUN,.018)
	m.rod(Vector3(.308,.203,.511),Vector3(.308,.203,.527),.034,TAR)
	m.loft(Vector3.ZERO,[[.282,.519,.408],[.364,.519,.412],[.626,.501,.197,0,-.202],[.667,.474,.179,0,-.209]],CORAL,Vector3.ZERO,.274,16)
	m.box(Vector3(0,.38,.046),Vector3(1.018,.103,.657),MILK,.04,Vector3(.096,0,0))
	m.box(Vector3(0,.491,.132),Vector3(.959,.06,.536),INK,.01,Vector3(.563,0,0))
	for i in 7:
		for j in 3:
			var c := MILK if i<4 else (SUN if i<6 else RED)
			m.box(Vector3((i-3.)*.123,.615-j*.073,.038+j*.113),Vector3(.1,.071,.104),c,.015,Vector3(.563,0,0))
	m.box(Vector3(.176,.681,-.218),Vector3(.638,.311,.172),TAR,.028,Vector3(-.4,0,0))
	m.box(Vector3(.176,.721,-.136),Vector3(.54,.18,.021),Color("133434"),.012,Vector3(-.4,0,0))
	for i in 4:
		m.box(Vector3(.058+i*.098,.73,-.124),Vector3(.072,.126,.018),GLOW,.008,Vector3(-.4,0,0))
		m.box(Vector3(.058+i*.098,.733,-.115),Vector3(.032,.072,.018),TEAL,.005,Vector3(-.4,0,0))
	m.box(Vector3(-.309,.668,-.21),Vector3(.274,.072,.086),TAR,.013)
	m.box(Vector3(-.309,.834,-.257),Vector3(.203,.285,.022),MILK,.005,Vector3(-.354,0,0))
	m.box(Vector3(-.309,.979,-.368),Vector3(.203,.023,.139),MILK,.005,Vector3(.143,0,0))
	for j in 3:
		m.box(Vector3(-.309,.777+j*.058,-.225-j*.022),Vector3(.138,.016,.016),IRON,0,Vector3(-.354,0,0))
	m.rod(Vector3(-.558,.294,.035),Vector3(-.61,.294,.035),.061,SUN)
	m.rod(Vector3(-.61,.294,.035),Vector3(-.61,.529,-.116),.026,ALU)
	m.rod(Vector3(-.593,.529,-.116),Vector3(-.72,.529,-.116),.046,INK)

static func _gemface(m:Clay, pts:Array, color:Color) -> void:
	var a:Vector3 = pts[0]
	var b:Vector3 = pts[1]
	var c:Vector3 = pts[2]
	var normal := (b-a).cross(c-a).normalized()
	if normal.dot(a-Vector3(0,.491,0))<0:
		normal = -normal
	m.face(pts,color,normal)

static func _diamond(m:Clay) -> void:
	var blues := [Color("3d8bffd4"),Color("00c3ffbc"),Color("393ffcea"),Color("65fffdea"),Color("6680ffc1"),Color("c4ffffb1"),Color("2399ffff"),Color("5cd9ffbe")]
	var top := []
	var middle := []
	for i in 8:
		var a := TAU*i/8.
		top.append(Vector3(cos(a)*.296,.772,sin(a)*.296))
		middle.append(Vector3(cos(a+PI/8.)*.55,.528,sin(a+PI/8.)*.55))
	for i in 8:
		var j := (i+1)%8
		_gemface(m,[Vector3(0,.015,0),middle[i],middle[j]],blues[(i*3)%8])
		_gemface(m,[middle[i],middle[j],top[j]],blues[(i+3)%8])
		_gemface(m,[top[i],top[j],middle[i]],blues[(i*5)%8])
		_gemface(m,[top[i],top[j],Vector3(0,.809,0)],blues[1+(i%2)*2])
	# Pinpoint glints make the edges readable from the gameplay camera.
	for i in [1,5]:
		var p:Vector3 = top[i]
		m.rod(p-Vector3(.114,0,0),p+Vector3(.114,0,0),.018,Color("ffffff79"))
		m.rod(p-Vector3(0,.15,0),p+Vector3(0,.15,0),.018,Color("ffffff79"))

static func _frame(m:Clay,w:float,h:float,main:Color,canvas:Color) -> void:
	m.box(Vector3(0,h*.5,0),Vector3(w,h,.152),BRASS,.037)
	m.box(Vector3(0,h*.5,.037),Vector3(w-.043,h-.043,.164),main,.029)
	m.box(Vector3(0,h*.5,.114),Vector3(w-.132,h-.132,.053),Color("6a3336"),.012)
	m.box(Vector3(0,h*.5,.132),Vector3(w-.179,h-.179,.042),HONEY,.009)
	m.box(Vector3(0,h*.5,.154),Vector3(w-.238,h-.238,.025),canvas,.005)
	for s in [-1,1]:
		for r in [-1,1]:
			m.box(Vector3(s*(w*.5-.069),h*.5+r*(h*.5-.069),.124),Vector3(.106,.106,.067),HONEY,.014,Vector3(0,0,PI/4.))
	m.box(Vector3(0,h*.5,-.073),Vector3(w-.203,h-.213,.047),Color("9b6544"),.014)
	m.box(Vector3(0,h*.5,-.101),Vector3(.254,.161,.016),MILK)
	m.box(Vector3(0,h*.5,-.113),Vector3(.178,.034,.012),IRON)

static func _painting(m:Clay, copy:bool) -> void:
	# "Above the bay". The forgery has a signed pink receipt across the corner.
	_frame(m,1.207,1.01,ALU if copy else SUN,Color("2648a6"))
	m.rod(Vector3(.129,.613,.174),Vector3(.129,.613,.198),.215,Color("ff7959"),-1.,20)
	m.box(Vector3(0,.303,.182),Vector3(.968,.35,.023),Color("178ac0"))
	m.face([Vector3(-.48,.442,.203),Vector3(-.219,.73,.203),Vector3(.097,.442,.203)],Color("29286a"),Vector3.BACK)
	m.face([Vector3(.028,.443,.211),Vector3(.382,.577,.211),Vector3(.481,.459,.211)],Color("201a50"),Vector3.BACK)
	for i in 4:
		m.box(Vector3(.129,.42-i*.068,.209),Vector3(.33-i*.057,.034,.016),SUN)
	m.box(Vector3(-.186,.286,.216),Vector3(.224,.042,.024),INK,.004)
	m.face([Vector3(-.226,.326,.22),Vector3(-.226,.557,.22),Vector3(-.085,.326,.22)],MILK,Vector3.BACK)
	if copy:
		m.box(Vector3(.362,.754,.191),Vector3(.164,.554,.067),CORAL,.012,Vector3(0,0,.785))
		m.box(Vector3(.365,.755,.232),Vector3(.093,.263,.019),MILK,.004,Vector3(0,0,.785))

static func _portrait(m:Clay) -> void:
	# The proprietor's cat, in full regalia.
	_frame(m,2.07,1.74,SUN,Color("1c485d"))
	m.rod(Vector3(0,.916,.166),Vector3(0,.916,.194),.639,TEAL,-1.,24)
	m.oval(Vector3(0,.455,.184),Vector3(.711,.311,.048),Color("c22c56"),Vector3.ZERO,.81,16)
	m.oval(Vector3(0,.653,.213),Vector3(.574,.195,.052),MILK)
	m.oval(Vector3(0,.927,.202),Vector3(.447,.372,.109),Color("ffad44"),Vector3.ZERO,.81,16)
	for s in [-1.,1.]:
		m.face([Vector3(.161*s,1.196,.216),Vector3(.404*s,1.391,.215),Vector3(.403*s,.982,.216)],GOLD,Vector3.BACK)
		m.oval(Vector3(s*.195,.963,.295),Vector3(.061,.084,.024),INK,Vector3.ZERO,.75,8)
		m.oval(Vector3(s*.099,.838,.296),Vector3(.122,.104,.029),MILK)
		m.rod(Vector3(s*.169,.811,.297),Vector3(s*.52,.794,.292),.014,INK)
		m.rod(Vector3(s*.169,.853,.297),Vector3(s*.526,.938,.292),.014,INK)
		for j in 5:
			m.rod(Vector3(s*(.13+j*.106),.54+j*.031,.276),Vector3(s*(.13+j*.106),.54+j*.031,.306),.018,INK)
	m.oval(Vector3(0,.875,.326),Vector3(.058,.041,.016),Color("7e2141"))
	m.box(Vector3(0,1.272,.254),Vector3(.423,.132,.082),SUN,.024)
	for j in 3:
		m.box(Vector3(.155*(j-1.),1.37,.251),Vector3(.139,.139,.075),SUN,.011,Vector3(0,0,PI/4.))
	m.box(Vector3(0,1.311,.314),Vector3(.09,.09,.032),CORAL,.01,Vector3(0,0,PI/4.))
	m.rod(Vector3(0,.455,.236),Vector3(0,.455,.302),.124,SUN)
	m.box(Vector3(0,.455,.31),Vector3(.136,.136,.021),MINT,.008,Vector3(0,0,PI/4.))

static func _cat(m:Clay) -> void:
	var cream := Color("ffd18e")
	var fur := Color("ff9c36")
	m.oval(Vector3(0,.351,-.101),Vector3(.264,.237,.428),fur,Vector3.ZERO,.85)
	m.cord([Vector3(.022,.347,-.447),Vector3(.178,.528,-.591),Vector3(.212,.853,-.66),Vector3(.12,.976,-.652)],.069,fur)
	m.oval(Vector3(.109,.985,-.643),Vector3(.092,.082,.085),MILK)
	for s in [-1.,1.]:
		for q in [-1.,1.]:
			m.rod(Vector3(.147*s,.276,q*.266-.088),Vector3(.157*s,.093,q*.273-.088),.083,fur,.072)
			m.oval(Vector3(s*.157,.067,q*.273-.047),Vector3(.089,.066,.125),MILK)
		m.oval(Vector3(.153*s,.506,-.183),Vector3(.071,.043,.157),Color("ba5924"),Vector3(0,-.31*s,.34*s))
	m.oval(Vector3(0,.434,.171),Vector3(.26,.135,.198),RED)
	m.oval(Vector3(0,.334,.403),Vector3(.087,.087,.087),HONEY)
	var e := Vector3(-.402,0,0)
	m.oval(Vector3(0,.636,.238),Vector3(.348,.311,.309),cream,e,.81,14)
	for s in [-1.,1.]:
		m.loft(Vector3(.207*s,.791,.154),[[0,.122,.114],[.081,.135,.136],[.253,.012,.023]],fur,Vector3(0,0,-.249*s))
		m.loft(Vector3(.21*s,.85,.242),[[0,.094,.059],[.143,.012,.017]],CORAL,Vector3(0,0,-.249*s))
		m.oval(Vector3(.152*s,.732,.492),Vector3(.056,.077,.04),INK,e,.71)
		m.oval(Vector3(.152*s-.015,.768,.519),Vector3(.015,.022,.016),WHITE,e,1.,8)
		m.oval(Vector3(.069*s,.614,.531),Vector3(.1,.083,.065),MILK,e)
		m.rod(Vector3(.138*s,.599,.563),Vector3(.368*s,.546,.569),.012,BRASS)
		m.rod(Vector3(.138*s,.629,.559),Vector3(.361*s,.647,.571),.012,BRASS)
	m.oval(Vector3(0,.666,.574),Vector3(.046,.035,.022),Color("7e2141"),e)
	for j in 3:
		m.oval(Vector3((j-1)*.098,.903,.312),Vector3(.036,.043,.13),fur,e,.86,8)

static func _safe(m:Clay) -> void:
	# Portable vault with a brass dial and a tiny unsecured stack of bullion.
	m.box(Vector3(0,.094,0),Vector3(.989,.184,.859),IRON,.041)
	m.box(Vector3(0,.556,0),Vector3(1.075,.985,.917),TEAL,.078)
	m.box(Vector3(0,.539,.449),Vector3(.963,.877,.089),INK,.028)
	m.box(Vector3(0,.539,.481),Vector3(.889,.795,.102),IRON,.031)
	m.box(Vector3(0,.539,.514),Vector3(.769,.669,.064),TEAL,.022)
	for s in [-1.,1.]:
		m.box(Vector3(-.451,.547+s*.275,.481),Vector3(.107,.198,.152),SUN,.022)
		m.box(Vector3(.49,.557+s*.381,0),Vector3(.137,.101,.89),BRASS,.022)
	m.rod(Vector3(0,.538,.537),Vector3(0,.538,.6),.247,SUN,-1.,16)
	m.rod(Vector3(0,.538,.601),Vector3(0,.538,.624),.186,TAR,-1.,16)
	m.loop(Vector3(0,.538,.706),.146,.028,HONEY,FACE,16)
	m.rod(Vector3(0,.538,.612),Vector3(0,.538,.747),.066,SUN)
	for j in 3:
		var a := TAU*j/3.
		m.rod(Vector3(0,.538,.7),Vector3(.166*sin(a),.538+.166*cos(a),.7),.025,SUN)
	for i in 3:
		m.loft(Vector3(0,1.035+(1 if i==2 else 0)*.119,[-.144,.144,0][i]),[[0,.317,.125],[.127,.258,.101]],SUN,Vector3.ZERO,.24)
		m.box(Vector3(0,1.165+(1 if i==2 else 0)*.119,[-.144,.144,0][i]),Vector3(.394,.021,.127),HONEY,.005)

static func _machine(m:Clay) -> void:
	# Clock with twin gyroscopes and brass connectors.
	m.box(Vector3(0,.138,0),Vector3(1.109,.269,.791),TAR,.071)
	m.box(Vector3(0,.201,0),Vector3(1.151,.073,.811),CYAN,.029)
	m.box(Vector3(0,.383,-.114),Vector3(.969,.411,.53),IRON,.043)
	m.loop(Vector3(0,.761,.036),.494,.034,Color("a779ff73"),Vector3(.968,.73,0),24)
	m.loop(Vector3(0,.761,.036),.492,.044,Color("4adfffb7"),Vector3(1.341,-.67,0),24)
	var p := Vector3(0,.746,.143)
	var d := Vector3(0,.36,.933)
	m.rod(p-.19*d,p+.178*d,.393,BLUE,-1.,24)
	m.rod(p+.178*d,p+.204*d,.365,HONEY,-1.,24)
	m.rod(p+.204*d,p+.225*d,.329,TAR,-1.,24)
	for i in 12:
		var a := TAU*i/12.
		var radial := Vector3(sin(a),.933*cos(a),-.36*cos(a))
		m.rod(p+d*.237+radial*.245,p+d*.237+radial*.301,.018,MINT if i%3 else WHITE)
	m.rod(p+d*.238,p+d*.238+Vector3(.136,.117,-.048),.027,CORAL)
	m.rod(p+d*.238,p+d*.238+Vector3(-.193,.127,-.048),.022,WHITE)
	m.rod(p+d*.236,p+d*.272,.048,SUN)
	m.rod(Vector3(0,1.025,.039),Vector3(0,1.212,.026),.084,SUN)
	for s in [-1,1]:
		m.rod(Vector3(.451*s,.238,-.184),Vector3(.451*s,.69,-.184),.107,CYAN)
		m.rod(Vector3(.451*s,.671,-.184),Vector3(.451*s,.759,-.184),.127,SUN)
		m.cord([Vector3(.423*s,.292,-.26),Vector3(.561*s,.431,-.464),Vector3(.561*s,.678,-.413),Vector3(.449*s,.747,-.211)],.033,Color("fa50a9"))
	for j in 5:
		m.box(Vector3((j-2)*.16,.118,.399),Vector3(.092,.071,.036),GLOW if j<4 else LED,.012)
static func _cart(m:Clay) -> void:
	for s in [-1.,1.]:
		# Caster plinths and blue rubber wheels.
		for d in [-1.,1.]:
			var x:float = .518*d
			m.rod(Vector3(x,.105,.275*s),Vector3(x,.105,.399*s),.112,TAR,-1.,12)
			m.rod(Vector3(x,.105,.271*s),Vector3(x,.105,.409*s),.056,STEEL,-1.,12)
			m.box(Vector3(x,.239,.33*s),Vector3(.093,.132,.094),ALU,.013)
		m.cord([Vector3(-.652,.288,.338*s),Vector3(.467,.288,.338*s),Vector3(.644,.903,.451*s),Vector3(.791,1.045,.451*s)],.043,ALU)
		m.rod(Vector3(-.626,.302,.337*s),Vector3(.443,.486,.34*s),.031,STEEL)
		m.rod(Vector3(-.594,.47,.339*s),Vector3(.516,.47,.339*s),.033,STEEL)
		m.rod(Vector3(-.714,.923,.426*s),Vector3(.62,.923,.426*s),.043,WHITE)
		for j in 8:
			var b := (j/7.)
			m.rod(Vector3(-.588+b*1.104,.476,.336*s),Vector3(-.711+b*1.331,.923,.43*s),.016,ALU)
		m.rod(Vector3(-.656,.706,.382*s),Vector3(.566,.706,.382*s),.019,ALU)
		m.box(Vector3(-.645,.8,.433*s),Vector3(.133,.264,.063),RED,.022,Vector3(0,0,.25))
		m.box(Vector3(.485,.82,.428*s),Vector3(.167,.234,.065),RED,.019,Vector3(0,0,-.237))
	m.rod(Vector3(-.652,.288,-.338),Vector3(-.652,.288,.338),.041,ALU)
	m.rod(Vector3(.458,.288,-.338),Vector3(.458,.288,.338),.041,ALU)
	m.rod(Vector3(.785,1.045,-.516),Vector3(.785,1.045,.516),.076,RED,-1.,12)
	m.rod(Vector3(-.714,.923,-.438),Vector3(-.714,.923,.438),.04,WHITE)
	m.rod(Vector3(.607,.923,-.438),Vector3(.607,.923,.438),.033,ALU)
	m.rod(Vector3(-.651,.719,-.396),Vector3(-.651,.719,.396),.021,ALU)
	m.rod(Vector3(.553,.719,-.396),Vector3(.553,.719,.396),.021,ALU)
	for j in 5:
		var z := (j-2)*.166
		m.rod(Vector3(-.591,.476,z),Vector3(.516,.476,z),.021,STEEL)
		m.rod(Vector3(-.591,.476,z),Vector3(-.711,.926,z*1.27),.018,ALU)
		m.rod(Vector3(.516,.476,z),Vector3(.608,.926,z*1.27),.018,ALU)
	for j in 7:
		m.rod(Vector3(-.593+.183*j,.474,-.338),Vector3(-.593+.183*j,.474,.338),.02,STEEL)
	m.box(Vector3(.386,.742,0),Vector3(.334,.048,.679),RED,.016)
	m.box(Vector3(.267,.817,0),Vector3(.041,.187,.669),CORAL,.014,Vector3(0,0,.164))
	m.box(Vector3(.442,.929,0),Vector3(.063,.068,.689),ALU,.02)
	# Small branded plaques with two forward-pointing chevrons.
	for s in [-1.,1.]:
		m.box(Vector3(-.077,.731,.393*s),Vector3(.617,.279,.047),RED,.016,Vector3(.169*s,0,0))
		for j in 2:
			for d in [-1.,1.]:
				m.box(Vector3(-.169+j*.178,.729+d*.045,.419*s+d*.007*s),Vector3(.149,.047,.026),MILK,.009,Vector3(.169*s,0,.649*d))

static func _car(m:Clay) -> void:
	# Open-cab armoured bank tug with bullion bed and ram.
	m.box(Vector3(0,.284,0),Vector3(1.462,.279,2.158),TAR,.065)
	m.box(Vector3(0,.41,0),Vector3(1.473,.217,2.211),TEAL,.054)
	m.box(Vector3(0,.438,-.546),Vector3(1.159,.109,.989),IRON,.025)
	m.box(Vector3(0,.616,-1.079),Vector3(1.486,.436,.183),TEAL,.044)
	m.box(Vector3(0,.643,.934),Vector3(1.466,.488,.534),TEAL,.076)
	m.box(Vector3(0,.872,.908),Vector3(1.378,.057,.412),MINT,.025)
	m.box(Vector3(0,.679,1.202),Vector3(.741,.244,.07),INK,.027)
	for i in 5:
		m.box(Vector3((i-2.)*.144,.679,1.241),Vector3(.046,.177,.027),STEEL,.006)
	m.box(Vector3(0,.434,1.229),Vector3(1.709,.182,.187),IRON,.047)
	m.box(Vector3(0,.931,.901),Vector3(.542,.08,.194),TAR,.017)
	m.box(Vector3(-.134,.979,.901),Vector3(.25,.083,.17),LED,.027)
	m.box(Vector3(.134,.979,.901),Vector3(.25,.083,.17),Color("22beff75"),.027)
	m.box(Vector3(0,.659,-.148),Vector3(1.145,.43,.112),TAR,.055,Vector3(-.102,0,0))
	m.box(Vector3(0,.608,.234),Vector3(.793,.171,.468),INK,.056)
	m.loop(Vector3(0,.879,.603),.203,.034,INK,Vector3(1.033,0,0))
	m.rod(Vector3(0,.86,.6),Vector3(0,.685,.79),.063,STEEL)
	for s in [-1.,1.]:
		m.box(Vector3(s*.668,.591,-.009),Vector3(.156,.441,2.093),TEAL,.05)
		m.box(Vector3(s*.678,.824,-.009),Vector3(.163,.079,2.093),ALU,.023)
		m.box(Vector3(s*.741,.651,-.009),Vector3(.043,.101,2.014),SUN,.008)
		m.box(Vector3(s*.753,.66,.052),Vector3(.06,.31,.411),TEAL,.016)
		m.box(Vector3(s*.793,.66,.052),Vector3(.03,.226,.226),SUN,.004,Vector3(PI/4.,0,0))
		for d in [-1.,1.]:
			m.rod(Vector3(s*.541,.31,.719*d),Vector3(s*.874,.31,.719*d),.304,INK,-1.,14)
			m.rod(Vector3(s*.875,.31,.719*d),Vector3(s*.892,.31,.719*d),.18,STEEL,-1.,12)
			m.rod(Vector3(s*.892,.31,.719*d),Vector3(s*.914,.31,.719*d),.103,TAR,-1.,8)
		m.box(Vector3(s*.523,.682,1.195),Vector3(.227,.156,.061),HONEY,.024)
		m.box(Vector3(s*.532,.662,-1.171),Vector3(.213,.124,.054),LED,.021)
		m.box(Vector3(s*.427,.569,1.214),Vector3(.091,.425,.133),STEEL,.017)
		m.rod(Vector3(s*.632,.81,.648),Vector3(s*.685,1.048,.636),.047,INK)
		m.box(Vector3(s*.715,1.083,.637),Vector3(.164,.124,.087),STEEL,.019)
	m.box(Vector3(0,.585,-1.175),Vector3(.378,.119,.043),HONEY,.011)

static func _sign(m:Clay) -> void:
	# A smiling fries carton on a folding sale board.
	for s in [-1.,1.]:
		m.box(Vector3(.003,.473,.163*s),Vector3(.779,1.024,.083),GOLD,.032,Vector3(-s*.338,0,0))
		m.box(Vector3(0,.497,.21*s),Vector3(.679,.811,.034),RED,.014,Vector3(-s*.338,0,0))
		for j in 4:
			m.box(Vector3((j-1.5)*.108,.97,.025*s),Vector3(.094,.396+(j%3)*.078,.11),SUN,.018,Vector3(0,0,-.177*(j-1.5)))
		for j in [-1,1]:
			m.box(Vector3(j*.102,.617,.212*s),Vector3(.063,.121,.031),MILK,.011,Vector3(-s*.338,0,0))
		m.box(Vector3(0,.448,.258*s),Vector3(.219,.052,.049),SUN,.012,Vector3(-s*.338,0,0))
		m.box(Vector3(0,.27,.313*s),Vector3(.489,.081,.053),MILK,.012,Vector3(-s*.338,0,0))
	m.rod(Vector3(-.444,.962,0),Vector3(.444,.962,0),.049,BRASS)

static func _camera(m:Clay) -> void:
	m.rod(Vector3(0,0,0),Vector3(0,.104,0),.251,IRON,-1.,12)
	m.rod(Vector3(0,.102,0),Vector3(0,.441,0),.093,ALU,-1.,12)
	m.oval(Vector3(0,.421,-.034),Vector3(.144,.118,.113),TAR)
	m.box(Vector3(0,.637,0),Vector3(.472,.431,.786),WHITE,.061,Vector3(.163,0,0))
	m.box(Vector3(0,.828,.033),Vector3(.513,.059,.875),ALU,.023,Vector3(.163,0,0))
	m.box(Vector3(0,.571,.372),Vector3(.424,.37,.097),INK,.036,Vector3(.163,0,0))
	m.rod(Vector3(0,.571,.377),Vector3(0,.546,.507),.169,IRON,-1.,12)
	m.rod(Vector3(0,.542,.504),Vector3(0,.534,.549),.126,LED,-1.,12)
	m.rod(Vector3(0,.536,.54),Vector3(0,.534,.556),.076,MILK,-1.,12)
	m.box(Vector3(0,.932,-.233),Vector3(.166,.102,.147),LED,.021)
	for s in [-1,1]:
		m.box(Vector3(s*.239,.655,-.023),Vector3(.037,.148,.239),RED,.01,Vector3(.163,0,0))

static func _laser(m:Clay) -> void:
	m.rod(Vector3(0,.136,-.431),Vector3(0,.136,.37),.117,TAR,-1.,12)
	m.rod(Vector3(0,.136,.236),Vector3(0,.136,.476),.146,RED,-1.,12)
	m.rod(Vector3(0,.136,.478),Vector3(0,.136,.501),.101,INK,-1.,12)
	m.rod(Vector3(0,.136,.501),Vector3(0,.136,.523),.071,LED,-1.,12)
	m.rod(Vector3(0,.136,-.417),Vector3(0,.136,-.326),.132,ALU,-1.,12)
	m.rod(Vector3(0,.219,.072),Vector3(0,.285,.072),.073,LED,-1.,12)
	m.loop(Vector3(0,.117,-.499),.1,.02,STEEL)

static func _socket(m:Clay) -> void:
	m.box(Vector3(0,.116,0),Vector3(.953,.229,.779),TAR,.051)
	m.box(Vector3(0,.393,0),Vector3(.742,.639,.598),SUN,.041)
	m.box(Vector3(0,.718,0),Vector3(.829,.096,.66),TAR,.033)
	m.box(Vector3(0,.779,0),Vector3(.474,.063,.455),IRON,.01)
	m.rod(Vector3(0,.796,0),Vector3(0,.919,0),.194,RED,-1.,14)
	m.rod(Vector3(0,.916,0),Vector3(0,.97,0),.178,LED,-1.,14)
	m.rod(Vector3(0,.397,.291),Vector3(0,.397,.344),.218,IRON,-1.,16)
	m.rod(Vector3(0,.397,.345),Vector3(0,.397,.39),.181,MILK,-1.,16)
	for s in [-1.,1.]:
		m.box(Vector3(s*.067,.391,.395),Vector3(.041,.121,.024),INK,.005)
		m.box(Vector3(s*.289,.541,.303),Vector3(.077,.087,.03),INK,.008)
		m.box(Vector3(s*.297,.715,.114),Vector3(.088,.135,.098),ALU,.014)

static func _cone(m:Clay) -> void:
	var orange := Color("ff561d")
	m.box(Vector3(0,.048,0),Vector3(.634,.096,.634),TAR,.031)
	m.box(Vector3(0,.107,0),Vector3(.57,.048,.57),orange,.018)
	m.rod(Vector3(0,.122,0),Vector3(0,.811,0),.255,orange,.058,14)
	m.rod(Vector3(0,.319,0),Vector3(0,.474,0),.201,WHITE,.158,14)
	m.rod(Vector3(0,.624,0),Vector3(0,.708,0),.113,WHITE,.093,14)
	m.rod(Vector3(0,.812,0),Vector3(0,.817,0),.041,TAR,-1.,12)

# Poster props live in hand-local coordinates. Origin is the centre of the fist.
static func poster(m:Clay,id:int) -> void:
	match id:
		0: _sack(m)
		1: _bat(m)
		_: _fan(m)

static func _sack(m:Clay) -> void:
	var burlap := Color("f0ba64")
	var shade := Color("ab5737")
	var seam := Color("ffc86e")
	var stamp := Color("2d3142")
	m.loft(Vector3.ZERO,[[-.767,.197,.169],[-.717,.347,.298],[-.585,.411,.36],[-.424,.403,.368],[-.275,.32,.288],[-.154,.179,.169],[-.093,.108,.119],[.02,.083,.076]],burlap,Vector3.ZERO,.88,18)
	m.loft(Vector3.ZERO,[[-.054,.078,.078],[.079,.096,.104],[.174,.211,.179],[.24,.146,.151]],burlap,Vector3.ZERO,.78)
	m.loop(Vector3(0,-.106,0),.115,.028,shade)
	m.loop(Vector3(0,-.086,0),.119,.02,INK)
	m.loop(Vector3(.051,-.124,.141),.062,.014,shade,Vector3(PI/2.,0,.343))
	m.loop(Vector3(-.066,-.124,.138),.057,.014,shade,Vector3(PI/2.,0,-.343))
	m.rod(Vector3(-.046,-.119,.146),Vector3(-.149,-.214,.228),.016,shade)
	m.rod(Vector3(.045,-.119,.146),Vector3(.111,-.175,.182),.014,shade)
	for s in [-1.,1.]:
		for k in 6:
			var a := -.631+.067*k
			var x:float = (.327-.016*(k-2)*(k-2))*s
			m.rod(Vector3(x,a,.235),Vector3(x,a+.028,.252),.011,shade)
		m.oval(Vector3(.156*s,-.296,.221),Vector3(.045,.128,.039),seam,Vector3(-.327,0,-.331*s),.73,8)
	m.rod(Vector3(0,-.66,.32),Vector3(0,-.54,.375),.02,stamp)
	m.rod(Vector3(0,-.54,.375),Vector3(0,-.379,.37),.02,stamp)
	m.rod(Vector3(0,-.379,.37),Vector3(0,-.28,.314),.02,stamp)
	m.cord([Vector3(.102,-.381,.36),Vector3(.068,-.337,.359),Vector3(-.056,-.337,.359),Vector3(-.102,-.389,.365),Vector3(-.095,-.437,.373),Vector3(.087,-.521,.373),Vector3(.102,-.582,.365),Vector3(.061,-.626,.352),Vector3(-.064,-.626,.352),Vector3(-.111,-.582,.357)],.036,stamp)
	for j in 2:
		_bill(m,Vector3(-.112+j*.168,.228,-.045),Vector3(-.31,.118,.49-.68*j),.78)

static func _bat(m:Clay) -> void:
	# Decorated lacquered slugger with candy-striped tape.
	var wood := Color("efae63")
	var tape := Color("eedfcc")
	m.loft(Vector3.ZERO,[[-.242,.06,.06],[-.223,.074,.074],[-.183,.071,.071],[-.151,.049,.049],[.243,.052,.052],[.5,.081,.081],[.725,.111,.111],[1.048,.122,.122],[1.109,.111,.111],[1.147,.087,.087],[1.158,.055,.055]],wood,Vector3.ZERO,1.,16)
	m.rod(Vector3(0,-.192,0),Vector3(0,.287,0),.059,RED,-1.,12)
	for j in 8:
		m.loop(Vector3(0,-.143+.054*j,0),.057,.007,CORAL,Vector3(0,0,-.344),12)
	m.rod(Vector3(0,.271,0),Vector3(0,.32,0),.066,INK,-1.,12)
	for j in 3:
		m.rod(Vector3(0,.771+.117*j,0),Vector3(0,.842+.117*j,0),.117+.005*j,RED,-1.,16)
	for j in 2:
		m.loop(Vector3(0,.334+.042*j,0),.069,.009,INK)
	m.oval(Vector3(0,.57,.084),Vector3(.061,.096,.017),INK,Vector3.ZERO,.88,10)
	m.box(Vector3(0,.571,.103),Vector3(.055,.055,.016),tape,.005,Vector3(0,0,PI/4.))

static func _fan(m:Clay) -> void:
	for j in 6:
		var a := (j-2.5)*.395
		_bill(m,Vector3(.249*sin(a),.247*cos(a)+.015,.015*j-.052),Vector3(-.131,-.13,-a),1.1)
	# Elastic paper band around the fist.
	m.loop(Vector3(0,.087,0),.117,.017,MINT,Vector3(.122,0,0),14)

static func _bill(m:Clay,p:Vector3,e:Vector3,size:float) -> void:
	var t := Basis.from_euler(e)
	m.box(p,Vector3(.204,.417,.009)*size,CASH,.002,e)
	var f := p+t.z*.005*size
	m.box(f,Vector3(.17,.359,.007)*size,TEAL,.002,e)
	var g := p+t.z*.009*size
	m.box(g,Vector3(.156,.344,.006)*size,CASH,.001,e)
	m.oval(g+t.z*.003*size,Vector3(.06,.075,.006)*size,TEAL,e,.9,10)
	m.box(g+t.z*.009*size,Vector3(.014,.083,.006)*size,MILK,.001,e)
	for s in [-1.,1.]:
		m.box(g+(t.y*.133*s+t.z*.004)*size,Vector3(.11,.033,.009)*size,MILK,.001,e)


