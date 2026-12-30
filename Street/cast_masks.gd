extends RefCounted

const Clay = preload("res://cast_mesh.gd")

const BLACK = Color("131229")
const PUPIL = Color("090b1c")
const MILK = Color("fff6e6")
const ICE = Color("eaf6ff")
const CORAL = Color("ff7096")
const GOLD = Color("ffbf24")
const MOUTH = Color("7e2141")
const FOX = Color("ff6c1f")
const FIN = Color("339de6")
const WHITE = Color(1.,1.,1.,.84)

static func build(m:Clay, id:int, tint:Color) -> void:
	var silk := Color(tint.r,tint.g,tint.b,.76)
	match id:
		0: _rabbit(m,silk)
		1: _fox(m,silk)
		2: _shark(m,silk)
		3: _pigeon(m,silk)
		4: _pig(m,silk)
		5: _panda(m,silk)
		_: _guard(m)

# Broad eye patches and large glints stay legible at the street camera scale.
static func _eye(m:Clay, p:Vector3, r:float=1., mood:float=0., iris:Color=ICE) -> void:
	var side := signf(p.x)
	m.oval(p,Vector3(.105,.145,.059)*r,PUPIL,Vector3(0,side*.19,side*mood),.72)
	m.oval(p+Vector3(-.01,.044,.052)*r,Vector3(.043,.057,.022)*r,WHITE,Vector3.ZERO,.9,8)
	if mood!=0.:
		m.oval(p+Vector3(.005*side,.13,.032)*r,Vector3(.159,.044,.047)*r,BLACK,Vector3(0,side*.23,mood*side),.58,8)
	else:
		m.oval(p+Vector3(.028,-.044,.052)*r,Vector3(.028,.022,.018)*r,iris,Vector3.ZERO,.87,8)

static func _strap(m:Clay, tint:Color, rx:float, rz:float, y:float=0.) -> void:
	m.loft(Vector3(0,y,-.028),[[-.082,rx-.024,rz-.026],[-.055,rx,rz],[.055,rx,rz],[.091,rx-.034,rz-.026]],BLACK,Vector3.ZERO,.75,16)
	m.box(Vector3(0,y,-rz-.03),Vector3(.172,.139,.04),tint,.018)
	m.box(Vector3(0,y,-rz-.057),Vector3(.087,.071,.021),BLACK,.009)

static func _rabbit(m:Clay,tint:Color) -> void:
	var fur := Color("f1f3fb")
	var pink := Color("ff83ab")
	_strap(m,tint,.533,.421,-.014)
	m.oval(Vector3.ZERO,Vector3(.516,.434,.421),fur,Vector3.ZERO,.81,18)
	for side in [-1.,1.]:
		var s:float = side
		var tilt := -.208*s
		var l := .29 if s>0 else .37
		var origin := Vector3(s*.266,.57,-.034)
		var e := Vector3(.07,0,tilt)
		m.oval(origin,Vector3(.147,l,.12),fur,e,.72)
		m.oval(origin+Vector3(0,.013,.078),Vector3(.082,l*.8,.062),pink,e,.83)
		if s>0:
			m.oval(Vector3(.30,.808,.071),Vector3(.15,.106,.212),fur,Vector3(-.24,.24,tilt),.78)
			m.oval(Vector3(.312,.765,.224),Vector3(.099,.061,.068),pink)
			m.oval(Vector3(.286,.646,-.028),Vector3(.158,.042,.143),tint,e,.74)
		m.oval(Vector3(s*.209,.033,.365),Vector3(.181,.163,.065),Color("c1cbe0"),Vector3(0,s*.415,.08*s),.78)
		_eye(m,Vector3(s*.203,.022,.406),.95,.31)
		m.oval(Vector3(s*.356,-.122,.321),Vector3(.089,.046,.047),pink,Vector3(0,.42*s,.13*s),.82,10)
		m.oval(Vector3(s*.081,-.161,.409),Vector3(.115,.093,.089),WHITE)
		m.box(Vector3(s*.038,-.244,.462),Vector3(.071,.118,.052),MILK,.014)
	m.loft(Vector3(0,-.078,.484),[[-.067,.018,.019],[.021,.086,.042],[.035,.064,.035]],MOUTH,Vector3.ZERO,.72,8)
	m.oval(Vector3(0,-.062,.51),Vector3(.057,.026,.027),CORAL,Vector3.ZERO,1.,8)

static func _fox(m:Clay,tint:Color) -> void:
	m.loft(Vector3.ZERO,[[-.376,.163,.215],[-.284,.353,.34],[-.081,.522,.42],[.172,.466,.377],[.333,.331,.266],[.396,.199,.156]],FOX,Vector3.ZERO,.81,16)
	_strap(m,tint,.514,.361,-.049)
	for side in [-1.,1.]:
		var s:float = side
		var e := Vector3(-.06,0,-.33*s)
		m.loft(Vector3(.299*s,.212,-.034),[[-.103,.204,.157],[.174,.206,.151],[.478,.045,.039],[.509,.024,.026]],BLACK,e,.68,10)
		m.loft(Vector3(.299*s,.202,.024),[[-.066,.208,.141],[.13,.192,.13],[.413,.04,.042]],FOX,e,.72,10)
		m.loft(Vector3(.299*s,.219,.103),[[.012,.145,.073],[.125,.121,.074],[.329,.028,.036]],Color("6e2541"),e,.8,10)
		m.loft(Vector3(s*.4,-.10,.086),[[-.127,.123,.149],[.044,.198,.18],[.178,.027,.051]],FOX,Vector3(0,.32*s,-1.12*s))
		m.loft(Vector3(s*.322,-.204,.204),[[-.193,.108,.094],[.042,.219,.145],[.294,.021,.02]],MILK,Vector3(.03,.29*s,-1.43*s))
		m.oval(Vector3(s*.231,.01,.34),Vector3(.172,.127,.094),Color("a43518"),Vector3(0,.49*s,.28*s))
		_eye(m,Vector3(s*.212,.013,.409),.905,.38)
		m.oval(Vector3(s*.188,.222,.324),Vector3(.089,.046,.049),MILK,Vector3(0,.31*s,.26*s))
		m.oval(Vector3(.104*s,-.166,.431),Vector3(.157,.129,.151),MILK,Vector3(0,.45*s,-.14*s))
	m.oval(Vector3(0,-.156,.505),Vector3(.142,.125,.151),MILK)
	m.oval(Vector3(0,-.11,.627),Vector3(.109,.074,.076),BLACK,Vector3.ZERO,.81)
	m.oval(Vector3(-.021,-.079,.686),Vector3(.04,.019,.022),Color("858298"))
	m.oval(Vector3(.424,.473,.07),Vector3(.128,.037,.127),tint,Vector3(0,0,-.33),.72)

static func _shark(m:Clay,tint:Color) -> void:
	m.oval(Vector3.ZERO,Vector3(.54,.496,.515),FIN,Vector3.ZERO,.83,18)
	m.oval(Vector3(0,-.19,.127),Vector3(.47,.337,.455),ICE,Vector3.ZERO,.88,16)
	m.loft(Vector3(0,.38,-.075),[[-.051,.121,.297],[.099,.091,.24,0,-.08],[.287,.042,.124,0,-.213],[.356,.017,.021,0,-.334]],FIN)
	m.loft(Vector3(0,.38,-.075),[[.188,.078,.196,0,-.139],[.237,.068,.162,0,-.171]],tint)
	m.oval(Vector3(0,-.183,.503),Vector3(.367,.235,.126),MOUTH,Vector3.ZERO,.82,16)
	m.oval(Vector3(0,-.201,.525),Vector3(.317,.176,.12),BLACK,Vector3.ZERO,.82,16)
	m.oval(Vector3(0,-.301,.619),Vector3(.181,.064,.031),CORAL)
	m.oval(Vector3(0,.048,.401),Vector3(.36,.142,.221),FIN,Vector3.ZERO,.8,16)
	for j in range(-2,3):
		var x := .112*j
		var y := -.055-.011*absf(j)
		var z := .631-.009*j*j
		m.loft(Vector3(x,y,z),[[-.114,.007,.008],[-.015,.056,.034],[.012,.066,.03]],WHITE,Vector3(0,0,-.153*j),.72,8)
		m.loft(Vector3(x,y-.251,z),[[-.014,.046,.027],[.066,.006,.006]],WHITE,Vector3(0,0,-.1*j),.72,8)
	for side in [-1.,1.]:
		var s:float = side
		var e := Vector3(0,.59*s,.29*s)
		_eye(m,Vector3(s*.348,.133,.426),.927,.21)
		m.oval(Vector3(s*.086,.088,.615),Vector3(.027,.044,.022),BLACK,e)
		m.loft(Vector3(s*.422,-.121,-.18),[[-.118,.141,.107],[.072,.136,.143],[.331,.022,.046]],FIN,Vector3(-.13,.24*s,-1.81*s))
		for k in 3:
			m.oval(Vector3(.521*s,.026,-.12+.09*k),Vector3(.027,.104,.018),Color("1262ab"),Vector3(.33,0,0),.86,8)

static func _pigeon(m:Clay,tint:Color) -> void:
	var feather := Color("8583cf")
	m.oval(Vector3(0,-.241,.005),Vector3(.418,.236,.382),Color("15c5c6"))
	m.oval(Vector3(0,-.168,.003),Vector3(.452,.228,.394),Color("3668bc"))
	m.oval(Vector3(0,.076,.009),Vector3(.493,.438,.446),feather,Vector3.ZERO,.93,16)
	for side in [-1.,1.]:
		var s:float = side
		m.oval(Vector3(s*.241,.069,.366),Vector3(.214,.224,.098),Color("f48831"),Vector3(0,.42*s,0))
		m.oval(Vector3(s*.236,.069,.391),Vector3(.182,.197,.102),MILK,Vector3(0,.42*s,0))
		_eye(m,Vector3(s*.196,.064,.473),.82,0.,GOLD)
		m.oval(Vector3(.314*s,.311,.251),Vector3(.126,.049,.064),BLACK,Vector3(0,.44*s,.43*s))
		m.oval(Vector3(.405*s,-.124,-.031),Vector3(.107,.151,.225),Color("5363a6"),Vector3(.256,.18*s,0))
		m.oval(Vector3(.407*s,-.068,-.019),Vector3(.119,.047,.219),tint,Vector3(.256,.18*s,0))
	m.loft(Vector3(0,-.098,.376),[[-.056,.157,.081],[.121,.154,.089],[.351,.026,.019]],Color("f68a18"),Vector3(1.826,0,0))
	m.loft(Vector3(0,-.067,.374),[[-.043,.181,.108],[.172,.159,.107],[.355,.029,.027]],GOLD,Vector3(1.708,0,0))
	m.oval(Vector3(0,-.014,.491),Vector3(.132,.068,.099),MILK)
	for k in 3:
		m.oval(Vector3(-.098+.116*k,.477,-.136),Vector3(.078,.167-.024*k,.067),Color("42437b"),Vector3(-.69,0,.524-.263*k))

static func _pig(m:Clay,tint:Color) -> void:
	var peach := Color("ff94af")
	m.oval(Vector3.ZERO,Vector3(.518,.451,.442),peach,Vector3.ZERO,.77,16)
	_strap(m,tint,.529,.429,.036)
	for side in [-1.,1.]:
		var s:float = side
		m.loft(Vector3(.329*s,.295,-.057),[[-.099,.151,.143],[.121,.192,.149],[.203,.066,.059]],peach,Vector3(0,0,-.68*s))
		m.oval(Vector3(.465*s,.376,.067),Vector3(.144,.141,.082),CORAL,Vector3(0,.12*s,-.65*s),.78)
		m.oval(Vector3(.407*s,.409,.118),Vector3(.139,.073,.067),peach,Vector3(0,.26*s,-.499*s))
		_eye(m,Vector3(s*.229,.06,.418),.888,.395)
		m.oval(Vector3(s*.332,-.141,.318),Vector3(.134,.081,.051),CORAL,Vector3(0,.44*s,0))
	m.oval(Vector3(0,-.111,.457),Vector3(.257,.182,.139),Color("f75a8c"),Vector3.ZERO,.68,16)
	for s in [-1,1]:
		m.oval(Vector3(.093*s,-.103,.585),Vector3(.053,.085,.021),MOUTH,Vector3.ZERO,.72,10)
	m.box(Vector3(0,.451,.013),Vector3(.291,.03,.076),MOUTH,.011)
	m.rod(Vector3(-.223,.414,0),Vector3(-.224,.414,.041),.129,GOLD,-1.,14)
	m.loop(Vector3(.512,.267,.099),.089,.023,GOLD,Vector3(PI/2.,0,0))

static func _panda(m:Clay,tint:Color) -> void:
	m.oval(Vector3.ZERO,Vector3(.526,.433,.431),ICE,Vector3.ZERO,.823,18)
	for side in [-1.,1.]:
		var s:float = side
		m.oval(Vector3(.376*s,.324,-.041),Vector3(.213,.201,.172),BLACK)
		m.oval(Vector3(.376*s,.342,.014),Vector3(.131,.134,.141),Color("454260"))
		m.oval(Vector3(.249*s,.005,.345),Vector3(.161,.211,.095),BLACK,Vector3(0,.356*s,.572*s))
		m.oval(Vector3(.224*s,.023,.424),Vector3(.074,.094,.039),WHITE,Vector3(0,.181*s,.24*s))
		m.oval(Vector3(.216*s,.009,.453),Vector3(.045,.057,.031),PUPIL)
		m.oval(Vector3(.098*s,-.144,.398),Vector3(.149,.111,.115),MILK)
	m.oval(Vector3(0,-.079,.482),Vector3(.106,.061,.052),BLACK)
	m.loft(Vector3.ZERO,[[.161,.515,.428],[.209,.515,.428],[.293,.456,.395]],tint,Vector3.ZERO,.87,16)
	m.box(Vector3(0,.221,.429),Vector3(.16,.125,.037),WHITE,.012)
	m.box(Vector3(0,.221,.454),Vector3(.098,.048,.027),BLACK,.012)
	m.rod(Vector3(.079,-.204,.486),Vector3(.466,-.252,.697),.034,Color("70c74a"))
	m.oval(Vector3(.419,-.209,.644),Vector3(.115,.048,.052),Color("aeeb57"),Vector3(0,-.42,.65))

static func _guard(m:Clay) -> void:
	var fur := Color("df9966")
	var cap := Color("274f9e")
	m.oval(Vector3(0,-.013,0),Vector3(.5,.412,.407),fur,Vector3.ZERO,.75,16)
	m.oval(Vector3(0,-.224,.336),Vector3(.323,.202,.141),Color("ad623d"))
	m.oval(Vector3(0,-.147,.422),Vector3(.294,.139,.099),BLACK)
	for side in [-1.,1.]:
		var s:float = side
		m.oval(Vector3(s*.454,.108,.028),Vector3(.153,.21,.133),Color("73402e"),Vector3(0,0,.42*s))
		m.oval(Vector3(s*.235,.057,.348),Vector3(.227,.13,.093),BLACK,Vector3(0,.29*s,.17*s),.565)
		m.box(Vector3(s*.226,.079,.437),Vector3(.038,.142,.018),Color("799ac5"),.006,Vector3(0,.29*s,-.49))
		m.oval(Vector3(s*.143,-.157,.43),Vector3(.196,.141,.119),Color("ffe0ac"),Vector3(0,.39*s,-.26*s))
		m.oval(Vector3(s*.195,-.093,.484),Vector3(.167,.048,.053),Color("6e392a"),Vector3(0,.37*s,-.44*s))
		m.rod(Vector3(s*.215,-.303,.452),Vector3(s*.211,-.218,.49),.049,MILK,.01)
	m.box(Vector3(0,.082,.426),Vector3(.149,.044,.043),BLACK,.01)
	m.oval(Vector3(0,-.071,.51),Vector3(.153,.091,.087),PUPIL)
	# Patrol cap, visor and shield.
	m.oval(Vector3(0,.246,.298),Vector3(.491,.055,.359),BLACK,Vector3(.051,0,0),.74,16)
	m.loft(Vector3.ZERO,[[.208,.467,.409],[.276,.482,.42],[.361,.541,.483],[.496,.562,.536,0,.062],[.547,.471,.492,0,.058]],cap,Vector3.ZERO,.82,16)
	m.loft(Vector3.ZERO,[[.267,.491,.434],[.309,.529,.463]],GOLD,Vector3.ZERO,.82,16)
	m.box(Vector3(0,.408,.535),Vector3(.177,.149,.056),GOLD,.021,Vector3(-.282,0,PI/4.))
	m.box(Vector3(0,.408,.572),Vector3(.072,.065,.031),MILK,.014,Vector3(-.282,0,PI/4.))
	m.box(Vector3(0,.543,.003),Vector3(.341,.044,.197),BLACK,.014)
	m.box(Vector3(0,.569,.003),Vector3(.245,.023,.074),GOLD,.009)



