extends RefCounted
## Toys and mechanisms from the night fair. All points are in metres,
## with the ground at Y = 0 and the front of each vehicle toward +Z.
const Clay = preload("res://cast_mesh.gd")
const TYPES = ["glow_squid","handlamp","mirrorraft","glider","brewcart",
	"trickhat","pocketwatch","dragonhead","dragontail","dragonroll",
	"kidgoat","greencart","cabbage","inkroller","woodprint","tallcake",
	"caketop","cakebase","cakefloat","moonlotus"]
const PARTS = {
	"glow_squid": ["body","fin_l","fin_r","tentacles","whips"],
	"handlamp": ["body","grip","fringe"],
	"brewcart": ["body","wheel_f","wheel_b","lid_l","lid_r"],
	"pocketwatch": ["body","chain","fob","hand"],
	"dragonhead": ["body","mask","jaw","beard"],
	"dragontail": ["body","fin","fringe"],
	"kidgoat": ["body","head","bell","fl","fr","bl","br","shin_fl","shin_fr","shin_bl","shin_br",
		"pad_fl","pad_fr","pad_bl","pad_br","tail"],
	"greencart": ["body","wheel_f","wheel_b","greens"],
	"inkroller": ["body","roll"],
	"woodprint": ["body","reel_l","reel_r","ink"],
	"tallcake": ["body","top","cherry"],
	"caketop": ["body","cherry"],
	"cakefloat": ["body","wheel_f","wheel_b","helm"],
	"moonlotus": ["body","wing_l","wing_r","tip_l","tip_r","wick",
		"petal0","petal1","petal2","petal3","petal4","petal5","petal6","petal7",
		"petal8","petal9","petal10","petal11","petal12","petal13","petal14","petal15"],
}
const INK = Color("19172c")
const NIGHT = Color("28284b")
const HAZE = Color("475d7a")
const STEEL = Color("a3bbd2")
const WHITE = Color("fdfdff")
const GLEAM = Color("fffce8c6")
const MILK = Color("fff2d4")
const CREAM = Color("ffdf98")
const PEACH = Color("ffa467")
const CORAL = Color("fa5143")
const RED = Color("de2038")
const WINE = Color("851936")
const ROSE = Color("fa528c")
const PETAL = Color("ffafbe")
const LILAC = Color("bf9dea")
const IRIS = Color("6e43ba")
const PLUM = Color("432955")
const TEA = Color("6c3726")
const WOOD = Color("aa5832")
const TAN = Color("e08e47")
const BRASS = Color("85452a")
const COPPER = Color("c86a30")
const GOLD = Color("f99b1e")
const SUN = Color("ffcc29")
const HONEY = Color("ffee90d2")
const LAMP = Color("ffbe47ad")
const GREEN = Color("299653")
const LEAF = Color("85d158")
const LIME = Color("d1ef77")
const JADE = Color("11ad8b")
const MINT = Color("8df4c7")
const SEA = Color("155c78")
const AQUA = Color("22c3bd")
const AZURE = Color("419aea")
const BLUE = Color("3b53b1")
const SKY = Color("7fe4fa")
const FROST = Color("7afaffb7")
const FACE = Vector3(PI*.5,0,0)
const SIDE = Vector3(0,0,-PI*.5)

static func build(m:Clay,kind:String) -> void:
	if PARTS.has(kind):
		for section in PARTS[kind]: part(m,kind,section)
		return
	match kind:
		"mirrorraft": _mirror(m)
		"glider": _glider(m)
		"trickhat": _hat(m)
		"dragonroll": _packed(m)
		"cabbage": _cabbage(m,Vector3(0,.284,0),1.)
		"cakebase": _base(m)
		
static func part(m:Clay,kind:String,section:String) -> void:
	match kind:
		"glow_squid": _squid(m,section)
		"handlamp": _lamp(m,section)
		"brewcart": _cart(m,section,true)
		"pocketwatch": _watch(m,section)
		"dragonhead": _head(m,section)
		"dragontail": _tail(m,section)
		"kidgoat": _goat(m,section)
		"greencart": _cart(m,section,false)
		"inkroller": _roller(m,section)
		"woodprint": _paper(m,section)
		"tallcake","caketop": _gateau(m,kind,section)
		"cakefloat": _float(m,section)
		"moonlotus": _lotus(m,section)

static func _arc(m:Clay,p:Vector3,x:Vector3,z:Vector3,start:float,end:float,r:float,c:Color,n:int) -> void:
	var last:=p+x*cos(start)+z*sin(start)
	for i in range(1,n+1):
		var u:=lerpf(start,end,float(i)/n)
		var point:=p+x*cos(u)+z*sin(u)
		m.rod(last,point,r,c,r,8)
		last=point

static func _star(m:Clay,p:Vector3,normal:Vector3,r:float,c:Color,n:=5,phase:=0.) -> void:
	var t:=Basis(Quaternion(Vector3.UP,normal.normalized()))
	for j in n:
		var u:=TAU*j/n+phase
		var a:=t*Vector3(cos(u-PI/n),0,sin(u-PI/n))*(r*.411)
		var b:=t*Vector3(cos(u+PI/n),0,sin(u+PI/n))*(r*.411)
		var tip:=t*Vector3(cos(u),0,sin(u))*r
		m.face([p,p+a,p+tip,p+b],c,normal)

static func _tassel(m:Clay,p:Vector3,k:float,c:Color) -> void:
	m.oval(p,Vector3(.047,.046,.052)*k,RED,Vector3.ZERO,1.,10)
	m.rod(p-Vector3.UP*.021*k,p-Vector3.UP*.095*k,.033*k,GOLD,.052*k)
	for s in [-1.,0.,1.]:
		var tip:=p+Vector3(.063*s,-.259+.019*absf(s),.021*s)*k
		m.rod(p-Vector3.UP*.084*k,tip,.031*k,c,.036*k)

static func _eye(m:Clay,p:Vector3,u:float,k:float,col:=INK) -> void:
	var t:=Basis(Vector3.UP,u)
	m.oval(p,Vector3(.066,.081,.043)*k,col,t.get_euler(),.996,12)
	m.oval(p+t*Vector3(.015,.029,.039)*k,Vector3.ONE*.021*k,GLEAM,Vector3.ZERO,1.,8)

# 41. A luminous cuttlefish. The two long lashes lag the shorter arms.
const SQUID = Vector3(0,.257,.059)
const TIPS = Vector3(0,.202,.271)

static func fin(s:float) -> Vector3:
	return Vector3(.162*s,.256,-.218)

static func _squid(m:Clay,section:String) -> void:
	if section.begins_with("fin"):
		var s:=-1. if section=="fin_l" else 1.
		var p:=fin(s)
		m.oval(p+Vector3(.091*s,0,0),Vector3(.175,.065,.244),AZURE,Vector3(.081,-.487*s,.175*s),.778,14)
		m.oval(p+Vector3(.122*s,.018,0),Vector3(.154,.055,.209),AQUA,Vector3(.081,-.487*s,.175*s),.809,14)
		m.oval(p+Vector3(.17*s,.041,-.021),Vector3(.054,.034,.161),FROST,Vector3(.081,-.487*s,.175*s))
		return
	if section in ["tentacles","whips"]:
		var long:=section=="whips"
		for side in [-1.,1.]:
			for i in (1 if long else 2):
				var start:=TIPS+Vector3((.179 if long else .051+.076*i)*side,0,0)
				var a:=start+Vector3((.066 if long else .011)*side,-.069,.095)
				var b:=a+Vector3((.096 if long else .027)*side,-.037,.146-.042*i)
				var c:=b+Vector3(.018*side,.037+.055*i,.152 if long else .059)
				m.rod(start,a,.053,IRIS,.043)
				m.rod(a,b,.045,AZURE,.039)
				m.rod(b,c,.041,AQUA,.034)
				m.oval(c,Vector3(.042,.044,.058),FROST,Vector3(-.29,.17*side,0),1.,8)
		return
	m.loft(Vector3(0,.263,0),[[-.52,.027,.035],[-.418,.143,.116],[-.226,.239,.192],
		[-.056,.242,.212],[.082,.207,.166]],BLUE,FACE,1.,18)
	m.oval(SQUID+Vector3(0,-.102,.111),Vector3(.228,.106,.174),LILAC)
	m.oval(SQUID+Vector3(0,0,.092),Vector3(.262,.204,.215),IRIS)
	m.loop(Vector3(0,.263,-.015),.218,.022,AQUA,FACE,18)
	for s in [-1.,1.]:
		var p:=SQUID+Vector3(.138*s,.045,.258)
		m.oval(p,Vector3(.105,.111,.069),FROST,Vector3(0,.361*s,0))
		_eye(m,p+Vector3(.016*s,.005,.05),.361*s,1.123)
		for j in 4:
			var pos:=Vector3((.165-.014*j)*s,.402-.009*j,-.103-.071*j)
			m.oval(pos,Vector3(.036,.032,.036)*(.998-j*.097),MINT,Vector3.ZERO,1.,8)
	m.oval(Vector3(0,.436,-.223),Vector3(.06,.032,.138),FROST,Vector3(-.277,0,0))
	m.oval(Vector3(0,.252,.361),Vector3(.028,.026,.019),INK)
	m.oval(Vector3(-.053,.458,.147),Vector3(.076,.018,.031),GLEAM,Vector3(.09,.52,.156))

const LANTERN = Vector3(0,.396,0)
const BAIL = Vector3(0,.609,0)
const FRINGE = Vector3(.253,.384,.246)

static func _lamp(m:Clay,section:String) -> void:
	if section=="grip":
		_arc(m,BAIL,Vector3.RIGHT*.289,Vector3.UP*.337,0.,PI,.026,TEA,18)
		_arc(m,BAIL,Vector3.RIGHT*.289,Vector3.UP*.337,1.065,2.077,.043,GOLD,8)
		return
	if section=="fringe":
		_tassel(m,FRINGE,.957,RED)
		return
	var p:=LANTERN
	m.loft(p,[[-.314,.152,.152],[-.252,.249,.249],[-.132,.308,.308],
		[.087,.314,.314],[.216,.259,.259],[.287,.154,.154]],LAMP,Vector3.ZERO,1.,20)
	for j in 9:
		var r:=.324-.0076*pow(j-4.,2.)
		m.loop(p+Vector3.UP*(.061*j-.269),r,.012,CORAL if j%2==0 else HONEY,Vector3.ZERO,20)
	for s in [-1.,1.]:
		m.oval(BAIL+Vector3(.274*s,0,0),Vector3(.055,.054,.054),SUN)
		m.rod(p+Vector3(0,.274*s,0),p+Vector3(0,.34*s,0),.194,RED,.201,16)
		m.loop(p+Vector3(0,.287*s,0),.207,.022,GOLD)
	m.rod(Vector3(0,.007,0),Vector3(0,.066,0),.214,TEA,.168,16)
	m.rod(Vector3(0,.713,0),Vector3(0,.784,0),.073,COPPER,.04)
	m.oval(Vector3(0,.767,0),Vector3(.056,.056,.052),SUN)
	m.oval(p+Vector3(0,0,.321),Vector3(.126,.124,.025),RED)
	_star(m,p+Vector3(0,0,.349),Vector3.BACK,.101,HONEY,5,PI*.5)

const MIRROR_HEIGHT = .179
static func _mirror(m:Clay) -> void:
	m.box(Vector3(0,.072,0),Vector3(1.668,.112,1.258),SEA,.056)
	m.box(Vector3(0,.123,0),Vector3(1.61,.092,1.208),GOLD,.041)
	m.box(Vector3(0,.151,0),Vector3(1.487,.056,1.106),SKY,.023)
	for s in [-1.,1.]:
		m.box(Vector3(.847*s,.095,0),Vector3(.162,.174,1.176),AQUA,.07)
		for z in [-.403,.403]:
			m.box(Vector3(.846*s,.094,z),Vector3(.18,.177,.096),MILK,.036)
		for t in [-1.,1.]:
			m.oval(Vector3(.767*s,.169,.555*t),Vector3(.04,.037,.041),BRASS)
	for j in 2:
		var x:=-.247+.333*j
		var gap:=.174-.11*j
		m.face([Vector3(x-.307,.182,.507),Vector3(x+.307,.182,-.507),
			Vector3(x+.307+gap,.182,-.507),Vector3(x-.307+gap,.182,.507)],GLEAM,Vector3.UP)


# 42. The creases are double-sided folds, so a bank exposes the foil lining.
const PLANE = Vector3(0,.131,.033)
static func _fold(m:Clay,points:Array,c:Color,back:Color) -> void:
	var n:Vector3=(points[1]-points[0]).cross(points[2]-points[0]).normalized()
	if n.y<0.: n=-n
	m.face(points,c,n)
	m.face(points,back,-n)

static func _glider(m:Clay) -> void:
	var nose:=Vector3(0,.143,.704)
	for s in [-1.,1.]:
		var keel:=Vector3(0,.013,-.476)
		var fold:=Vector3(.106*s,.152,-.513)
		var tip:=Vector3(.671*s,.271,-.518)
		var edge:=tip.lerp(nose,.236)
		var tail:=tip.lerp(fold,.221)
		_fold(m,[nose,keel,fold],COPPER,CREAM)
		_fold(m,[nose,fold,tail],SUN,PEACH)
		_fold(m,[nose,tail,tip],HONEY,GOLD)
		_fold(m,[tip,tail,edge+Vector3.UP*.024],RED,WINE)
		var a:=fold.lerp(nose,.181)
		var b:=tail.lerp(nose,.181)
		m.face([a,b,b.lerp(nose,.119),a.lerp(nose,.119)].map(func(v):return v+Vector3.UP*.004),CORAL,Vector3.UP)
		m.rod(nose,fold,.013,HONEY,.012)
		m.rod(keel,nose,.011,BRASS)
	m.rod(Vector3(0,.131,.619),Vector3(0,.143,.726),.047,RED,.012)

# The two market carts share the chassis and exposed brass wheel pins.
const CART_R = .143
const CART_BAR = Vector3(0,.864,-.734)
const SPOUT = Vector3(.241,1.226,.117)
static func axle(front:bool) -> Vector3:
	return Vector3(0,CART_R+.004,.424 if front else -.424)

static func _market_wheel(m:Clay,p:Vector3,s:float) -> void:
	m.rod(p-Vector3.RIGHT*.052,p+Vector3.RIGHT*.052,CART_R,NIGHT,CART_R,14)
	var q:=p+Vector3.RIGHT*.058*s
	m.rod(q,q+Vector3.RIGHT*.013*s,.117,TAN,.109,14)
	m.loop(q,.117,.013,COPPER,SIDE,14)
	for i in 5:
		var a:=TAU*i/5.
		m.rod(q+Vector3.RIGHT*.013*s,q+Vector3(.013*s,.095*cos(a),.095*sin(a)),.017,GOLD)
	m.rod(q,q+Vector3.RIGHT*.031*s,.041,BRASS,.033)

static func _cart(m:Clay,section:String,brew:bool) -> void:
	if section.begins_with("wheel"):
		for s in [-1.,1.]:
			_market_wheel(m,axle(section=="wheel_f")+Vector3(.461*s,0,0),s)
		return
	if section!="body":
		if brew:
			var p:=Vector3((-.241 if section=="lid_l" else .241),SPOUT.y,SPOUT.z)
			m.loft(p,[[0.,.184,.184],[.042,.196,.196],[.096,.071,.071]],GOLD,Vector3.ZERO,1.,16)
			m.loop(p,.179,.013,HONEY)
			m.oval(p+Vector3.UP*.126,Vector3(.063,.051,.063),TEA)
		else:
			for j in 3:
				var scale:=.634-.029*j
				for s in [-1.,1.]: _cabbage(m,Vector3(.211*s,.792,.363-j*.321),scale)
		return
	var body:=SEA if brew else WOOD
	var rim:=GOLD if brew else TAN
	m.box(Vector3(0,.413,0),Vector3(.902,.483,1.154),body,.092)
	m.box(Vector3(0,.613,0),Vector3(.986,.102,1.234),rim,.044)
	m.box(Vector3(0,.234,0),Vector3(.943,.073,1.178),rim,.029)
	for s in [-1.,1.]:
		m.rod(Vector3(.384*s,.525,-.499),CART_BAR+Vector3(.384*s,0,0),.034,BRASS)
		for z in [-.405,.405]:
			m.box(Vector3(.441*s,.421,z),Vector3(.062,.338,.093),rim,.027)
		if brew:
			m.oval(Vector3(.448*s,.417,0),Vector3(.028,.145,.154),MILK)
			m.oval(Vector3(.461*s,.414,0),Vector3(.026,.094,.061),TEA,Vector3(.573,0,0))
			m.rod(Vector3(.49*s,.348,-.045),Vector3(.49*s,.481,.041),.011,CREAM)
	m.rod(CART_BAR-Vector3.RIGHT*.427,CART_BAR+Vector3.RIGHT*.427,.041,TEA)
	if not brew:
		for j in 3:
			for s in [-1.,1.]:
				m.box(Vector3(.451*s,.664+.077*j,0),Vector3(.059,.061,1.166),TAN,.012)
				m.box(Vector3(0,.664+.077*j,.569*s),Vector3(.86,.061,.058),TAN,.012)
		return
	for s in [-1.,1.]:
		var p:=Vector3(.241*s,.659,.117)
		var col:=COPPER if s<0. else RED
		m.loft(p,[[0.,.126,.126],[.081,.172,.172],[.148,.202,.202],
			[.512,.202,.202],[.57,.162,.162]],col,Vector3.ZERO,1.,18)
		for y in [.158,.479]: m.loop(p+Vector3.UP*y,.202,.019,SUN)
		m.rod(p+Vector3(0,.156,.169),p+Vector3(0,.156,.317),.037,BRASS)
		m.rod(p+Vector3(0,.181,.317),p+Vector3(0,.084,.317),.039,GOLD,.03)
		m.oval(p+Vector3(0,.216,.315),Vector3(.059,.036,.047),INK)
		m.oval(p+Vector3(0,.342,.198),Vector3(.081,.091,.026),MILK)
		m.oval(p+Vector3(0,.343,.22),Vector3(.061,.069,.014),TEA)
		m.rod(p+Vector3(0,.343,.233),p+Vector3(.035*s,.379,.233),.012,WHITE)
		var mug:=Vector3(.25*s,.652,-.361)
		m.loft(mug,[[0.,.107,.107],[.238,.137,.137]],MILK)
		for j in 4: m.loop(mug+Vector3.UP*(.12+.042*j),.131,.013,CORAL if j==0 else WHITE,Vector3.ZERO,12)
		m.oval(mug+Vector3.UP*.251,Vector3(.119,.012,.119),TEA)


# 43. A brass chain peeks out past the hat's brim, even at rest.
const BRIM = .842
const WATCH = Vector3(0,.124,-.137)
const STEM = Vector3(0,.071,.251)
const DIAL = Vector3(.177,0,0)

static func _hat(m:Clay) -> void:
	m.loft(Vector3.ZERO,[[.009,.724,.724],[.046,BRIM,BRIM],[.105,.831,.831],
		[.129,.731,.731]],NIGHT,Vector3.ZERO,1.,28)
	m.loop(Vector3(0,.089,0),.818,.023,IRIS,Vector3.ZERO,28)
	m.loft(Vector3.ZERO,[[.088,.522,.522],[.226,.484,.484],[.633,.496,.496],
		[.913,.546,.546],[.968,.477,.477]],NIGHT,Vector3.ZERO,1.,24)
	m.loop(Vector3(0,.929,0),.521,.021,HAZE,Vector3.ZERO,24)
	m.loft(Vector3.ZERO,[[.163,.506,.506],[.311,.5,.5],[.369,.499,.499]],RED,Vector3.ZERO,1.,24)
	for y in [.167,.361]: m.loop(Vector3(0,y,0),.498,.014,GOLD,Vector3.ZERO,24)
	m.rod(Vector3(0,.265,.468),Vector3(0,.265,.557),.131,GOLD,.123,12)
	_star(m,Vector3(0,.265,.563),Vector3.BACK,.116,WHITE,5,PI*.5)
	var p:=Vector3(-.384,.268,.316)
	var e:=Vector3(.257,-.796,.474)
	var t:=Basis.from_euler(e)
	m.loft(p,[[.023,.019,.014],[.224,.096,.027],[.397,.128,.036],
		[.55,.073,.036],[.689,.006,.004]],IRIS,e,.837,12)
	m.rod(p+t.z*.035,p+t.y*.667+t.z*.035,.014,MILK,.006)
	for j in 5:
		var y:=.139+.084*j
		var w:=.111-.009*pow(j-2.,2.)
		var q:=p+t*Vector3(0,y,.039)
		for s in [-1.,1.]:
			m.rod(q,q+t*Vector3(w*s,.106,-.014),.017,LILAC,.008)
	_star(m,Vector3(0,.971,0),Vector3.UP,.246,IRIS,4,0.)
	_star(m,Vector3(0,.975,0),Vector3.UP,.188,HONEY,4,0.)
	for i in 3:
		var u:=TAU*i/3.+.314
		_star(m,Vector3(.31*cos(u),.972,.31*sin(u)),Vector3.UP,.052,SUN,4,.289)

static func link(t:float) -> Vector3:
	return STEM+Vector3(.131*sin(t*5.396),-.024*sin(t*PI),.774*t)

static func _watch(m:Clay,section:String) -> void:
	var t:=Basis.from_euler(DIAL)
	var p:=WATCH
	if section=="chain":
		for i in 7:
			var u:=float(i+1)/14.
			var q:=link(u)
			var pitch:=.611 if i%2 else -.761
			m.loop(q,.036,.012,SUN if i%2 else GOLD,Vector3(pitch,0,0),10)
		return
	if section=="fob":
		for i in range(7,14):
			var q:=link(float(i+1)/14.)
			var pitch:=.611 if i%2 else -.761
			m.loop(q,.036,.012,SUN if i%2 else GOLD,Vector3(pitch,0,0),10)
		m.loop(link(1.),.062,.018,GOLD,Vector3.ZERO,12)
		m.oval(link(1.),Vector3(.051,.051,.051),RED)
		m.oval(link(1.)+Vector3(-.014,.044,-.008),Vector3.ONE*.011,GLEAM,Vector3.ZERO,1.,8)
		return
	if section=="hand":
		var q:=p+t.y*.116
		m.rod(q,q-t.z*.215,.017,RED,.011)
		m.oval(q,Vector3.ONE*.035,GOLD)
		return
	m.loft(p,[[-.069,.218,.218],[-.051,.282,.282],[.003,.332,.332],
		[.063,.317,.317],[.096,.288,.288]],GOLD,DIAL,1.,24)
	m.loop(p+t.y*.064,.309,.027,SUN,DIAL,24)
	m.loft(p,[[.078,.261,.261],[.102,.266,.266]],MILK,DIAL,1.,24)
	m.loop(p+t.y*.101,.269,.013,BRASS,DIAL,24)
	for j in 12:
		var u:=TAU*j/12.
		var n:=t*Vector3(cos(u),0,sin(u))
		m.rod(p+t.y*.107+n*(.207 if j%3==0 else .228),p+t.y*.107+n*.248,.013 if j%3==0 else .009,INK)
	var q:=p+t.y*.115
	m.rod(q,q+t*Vector3(.159,0,-.12),.023,NIGHT,.016)
	m.rod(q,q+t*Vector3(-.114,0,-.095),.028,NIGHT,.017)
	m.rod(STEM-Vector3.BACK*.117,STEM,.046,BRASS,.046)
	m.loop(STEM,.061,.019,GOLD,Vector3.ZERO,12)


# 44. A bamboo pole is held still while the festival mask turns on its yoke.
const YOKE = Vector3(0,.747,0)
const JAW = Vector3(0,.712,.143)
const CHIN = Vector3(0,.689,.457)
const BACK_RING = Vector3(0,.843,-.294)
const TAIL_RING = Vector3(0,.769,.137)
const TAIL_TRIM = Vector3(0,1.115,-.651)
const SECTION = .324

static func _pole(m:Clay,toward:=1.) -> void:
	m.rod(Vector3(0,.022,0),YOKE,.039,TAN,.041,12)
	m.rod(Vector3(0,.101,0),Vector3(0,.399,0),.048,WINE,.048,12)
	for y in [.034,.105,.394,.601]:
		m.loop(Vector3(0,y,0),.043,.013,GOLD,Vector3.ZERO,12)
	var grip:=Vector3(0,.269,.171*toward)
	m.rod(grip-Vector3.RIGHT*.261,grip+Vector3.RIGHT*.261,.043,TEA)
	m.rod(Vector3(0,.277,0),grip,.038,GOLD)
	for s in [-1.,1.]:
		m.loop(grip+Vector3(.213*s,0,0),.043,.012,GOLD,SIDE,10)
	m.oval(Vector3(0,.607,0),Vector3(.131,.132,.139),GOLD)

static func _head(m:Clay,section:String) -> void:
	if section=="body":
		_pole(m,-1.)
		return
	if section=="jaw":
		m.oval(JAW+Vector3(0,-.011,.197),Vector3(.25,.081,.24),RED)
		m.oval(JAW+Vector3(0,.019,.205),Vector3(.223,.057,.22),WINE)
		m.oval(JAW+Vector3(0,.045,.256),Vector3(.157,.037,.144),ROSE)
		for s in [-1.,1.]:
			var a:=JAW+Vector3(.173*s,.034,.264)
			m.rod(a,a+Vector3(.019*s,.096,0),.046,MILK,.008)
		return
	if section=="beard":
		for j in 7:
			var u:=(j-3.)/3.
			var p:=CHIN+Vector3(.171*u,0,.058-.058*u*u)
			m.rod(p,p+Vector3(.053*u,-.204+.083*u*u,-.029),.036,GOLD,.032)
			m.rod(p+Vector3(.053*u,-.204+.083*u*u,-.029),p+Vector3(.047*u,-.332+.122*u*u,.039),.035,SUN,.009)
		return
	var p:=YOKE
	m.oval(p+Vector3(0,.178,.005),Vector3(.351,.294,.337),RED,Vector3.ZERO,.826,18)
	m.loop(BACK_RING,.257,.037,GOLD,FACE,18)
	m.oval(p+Vector3(0,.129,.301),Vector3(.247,.109,.252),WINE)
	m.oval(p+Vector3(0,.184,.326),Vector3(.294,.116,.246),CORAL)
	m.oval(p+Vector3(0,.218,.468),Vector3(.255,.131,.141),JADE)
	m.oval(p+Vector3(0,.249,.478),Vector3(.213,.112,.134),AQUA)
	m.oval(p+Vector3(0,.442,.166),Vector3(.101,.119,.072),GOLD,Vector3(.286,0,0))
	m.oval(p+Vector3(0,.465,.203),Vector3(.068,.081,.056),JADE)
	_star(m,p+Vector3(0,.529,.225),Vector3.UP,.048,HONEY,4)
	for s in [-1.,1.]:
		var u:float=.441*s
		var t:=Basis(Vector3.UP,u)
		var eye:=p+Vector3(.212*s,.334,.244)
		m.oval(eye,Vector3(.172,.179,.123),GOLD,t.get_euler())
		m.oval(eye+t.z*.048,Vector3(.145,.15,.116),WHITE,t.get_euler())
		m.oval(eye+t*Vector3(-.026*s,.011,.118),Vector3(.091,.102,.068),INK,t.get_euler())
		m.oval(eye+t*Vector3(-.014*s,.057,.178),Vector3.ONE*.029,GLEAM)
		var brow:=eye+Vector3(.05*s,.145,.031)
		m.oval(brow,Vector3(.211,.062,.101),JADE,Vector3(-.119,u,.381*s))
		m.oval(brow+Vector3(0,.028,.017),Vector3(.189,.043,.081),MINT,Vector3(-.119,u,.381*s))
		var horn:=p+Vector3(.179*s,.369,-.136)
		var crook:=horn+Vector3(.093*s,.164,-.089)
		m.rod(horn,crook,.061,GOLD,.043,12)
		m.rod(crook,crook+Vector3(.091*s,.131,-.061),.046,SUN,.009,12)
		m.rod(crook,crook+Vector3(-.028*s,.086,-.084),.031,GOLD,.008)
		for j in 3:
			var q:=p+Vector3((.308+.011*j)*s,.253-.096*j,-.037+.072*j)
			var e:=Vector3(.387,-.732*s,.337*s)
			m.oval(q,Vector3(.113,.102,.223),GOLD,e)
			m.oval(q+Vector3(.032*s,.011,0),Vector3(.109,.091,.209),CORAL,e)
		var nostril:=p+Vector3(.098*s,.292,.573)
		m.oval(nostril,Vector3(.061,.053,.034),SEA,Vector3(-.368,u,0))
		m.oval(nostril+Vector3(0,.009,.003),Vector3(.041,.032,.035),INK)
		var fang:=p+Vector3(.114*s,.114,.528)
		m.rod(fang,fang+Vector3(.014*s,-.093,.019),.043,MILK,.012)
		var q:=p+Vector3(.206*s,.175,.499)
		m.cord([q,q+Vector3(.127*s,-.022,.039),q+Vector3(.219*s,.035,.057),
			q+Vector3(.282*s,.161,.023),q+Vector3(.365*s,.187,-.029)],.02,SUN)
		m.oval(q+Vector3(.365*s,.187,-.029),Vector3.ONE*.032,GOLD)
	for j in 4:
		var q:=p+Vector3(0,.449-j*.037,.019-j*.095)
		m.rod(q,q+Vector3(0,.166,-.138),.095,CORAL,.022)
		m.rod(q+Vector3(0,.117,-.096),q+Vector3(0,.18,-.15),.041,GOLD,.007)


static func _tail(m:Clay,section:String) -> void:
	if section=="body":
		_pole(m)
		return
	if section=="fringe":
		for j in 3:
			var x:=(j-1.)*.088
			_tassel(m,TAIL_TRIM+Vector3(x,0,0),1.375-.12*absf(j-1.),GOLD)
		return
	m.loop(TAIL_RING,.237,.041,GOLD,FACE,16)
	m.oval(YOKE+Vector3(0,.054,-.035),Vector3(.232,.197,.261),RED)
	m.oval(YOKE+Vector3(0,.113,-.211),Vector3(.19,.154,.226),JADE,Vector3(.466,0,0))
	m.oval(YOKE+Vector3(0,.266,-.392),Vector3(.176,.142,.239),CORAL,Vector3(.707,0,0))
	m.loop(YOKE+Vector3(0,.194,-.286),.165,.032,GOLD,Vector3(.812,0,0),14)
	var tip:=TAIL_TRIM+Vector3(.0,.074,.098)
	for j in 5:
		var u:=j-2.
		var e:=Vector3(.902-.176*absf(u),-.251*u,0.)
		var q:=tip+Vector3(u*.112,-.044*absf(u),-.022)
		m.oval(q,Vector3(.11,.077,.289),GOLD,e)
		m.oval(q+Vector3(0,.021,.013),Vector3(.091,.073,.257),RED if j%2 else AQUA,e)
	m.rod(TAIL_TRIM-Vector3.RIGHT*.128,TAIL_TRIM+Vector3.RIGHT*.128,.029,SUN)

# Every section points along local Z. The hem overlaps the next section
# and hides the join at bends without cutting across a corner.
static func dragon_section(m:Clay,index:int) -> void:
	var back:=Vector3(0,0,SECTION*.5)
	var bg:=RED if index%3 else CORAL
	m.loft(Vector3.ZERO,[[-.189,.207,.18],[-.062,.243,.213],
		[.086,.244,.219],[.197,.217,.18]],bg,FACE,1.,12)
	m.oval(back,Vector3(.206,.202,.181),bg,Vector3.ZERO,1.,8)
	m.loop(back,.213,.023,SUN,FACE,12)
	var fin:=Vector3(0,.181,0)
	var peak:=fin+Vector3(0,.162,.111)
	for s in [-1.,1.]:
		var a:=fin+Vector3(.048*s,0,-.119)
		var b:=fin+Vector3(.048*s,0,.146)
		m.face([a,b,peak],GOLD,Vector3(s,.341,.085).normalized())
		var p:=Vector3(.212*s,.027,.003)
		m.oval(p,Vector3(.052,.093,.138),GOLD,Vector3(-.51,0,0),1.,8)
		m.oval(p+Vector3(.016*s,.004,0),Vector3(.047,.079,.116),JADE,Vector3(-.51,0,0),1.,8)
		if index%2==0:
			m.rod(p-Vector3.UP*.103,p-Vector3.UP*.235,.026,SUN,.019,6)
	for edge in [-.119,.146]:
		m.face([fin+Vector3(-.048,0,edge),fin+Vector3(.048,0,edge),peak],
				HONEY if edge<0. else GOLD,Vector3(0,.309,signf(edge)).normalized())

static func _packed(m:Clay) -> void:
	var p:=Vector3(0,.371,0)
	m.rod(p-Vector3.RIGHT*.54,p+Vector3.RIGHT*.54,.074,TAN,.074,12)
	m.rod(p-Vector3.RIGHT*.361,p+Vector3.RIGHT*.361,.341,CORAL,.341,20)
	for s in [-1.,1.]:
		m.loop(p+Vector3(.35*s,0,0),.306,.051,RED,SIDE,20)
		m.loop(p+Vector3(.24*s,0,0),.343,.024,GOLD,SIDE,20)
		m.rod(p+Vector3(.365*s,0,0),p+Vector3(.381*s,0,0),.267,TAN,.266,18)
		m.loop(p+Vector3(.38*s,0,0),.229,.019,GOLD,SIDE)
		m.loop(p+Vector3(.386*s,0,0),.144,.026,JADE,SIDE)
		m.loop(p+Vector3(.497*s,0,0),.072,.019,BRASS,SIDE)
	var face:=p+Vector3(0,.242,.23)
	m.oval(face,Vector3(.205,.077,.17),GOLD,Vector3(.738,0,0))
	for s in [-1.,1.]:
		var eye:=face+Vector3(.096*s,.093,.037)
		m.oval(eye,Vector3(.078,.073,.072),MILK)
		m.oval(eye+Vector3(0,.044,.041),Vector3(.039,.04,.039),INK)
		m.oval(eye+Vector3(0,.053,.071),Vector3.ONE*.013,GLEAM)
		m.oval(eye+Vector3(0,.032,-.055),Vector3(.111,.036,.057),JADE,Vector3(0,-.24*s,.213*s))
	m.oval(face+Vector3(0,.011,.113),Vector3(.121,.077,.053),AQUA)
	for s in [-1.,1.]:
		m.oval(face+Vector3(.052*s,.052,.149),Vector3(.021,.026,.022),SEA)
		m.rod(face+Vector3(.119*s,.065,0),face+Vector3(.149*s,.158,-.139),.041,GOLD,.008)
		m.cord([face+Vector3(.104*s,.023,.132),face+Vector3(.165*s,-.024,.138),
			face+Vector3(.197*s,.037,.098)],.014,SUN)
	for j in 3:
		var u:=1.794+.883*j
		var v:=p+Vector3(0,.328*cos(u),.328*sin(u))
		m.oval(v,Vector3(.166,.037,.103),GOLD,Vector3(u,0,0))
		m.oval(v+Vector3(0,.015*cos(u),.015*sin(u)),Vector3(.131,.036,.079),JADE,Vector3(u,0,0))


# 45. The knees and hocks are separate rigid pieces, including the hoof.
const CHEST = Vector3(0,.537,0)
const NECK = Vector3(0,.624,.237)
const BELL = Vector3(0,.587,.377)
const TUFT = Vector3(0,.658,-.372)
const COAT = Color("fbe3bf")
const PATCH = Color("965044")

static func shoulder(id:String) -> Vector3:
	return Vector3(-.142 if id.ends_with("l") else .142,.457,.194 if id.begins_with("f") else -.228)

static func knee(id:String) -> Vector3:
	return shoulder(id)+Vector3(0,-.207,.061 if id.begins_with("f") else -.069)

static func hoof(id:String) -> Vector3:
	return shoulder(id)+Vector3(0,-.405,.011 if id.begins_with("f") else -.019)

static func _goat(m:Clay,section:String) -> void:
	if section=="tail":
		m.oval(TUFT+Vector3(0,.054,-.062),Vector3(.058,.059,.113),MILK,Vector3(.797,0,0))
		return
	if section=="bell":
		m.rod(BELL,BELL-Vector3.UP*.096,.021,RED)
		m.loft(BELL,[[-.173,.078,.078],[-.149,.077,.077],[-.09,.056,.056],
			[-.063,.04,.04]],SUN,Vector3.ZERO,1.,10)
		m.loop(BELL-Vector3.UP*.158,.071,.014,GOLD,Vector3.ZERO,10)
		m.oval(BELL-Vector3.UP*.184,Vector3.ONE*.026,BRASS)
		return
	if section=="body":
		m.oval(CHEST+Vector3(0,-.011,-.043),Vector3(.246,.233,.384),COAT,Vector3(.076,0,0),.836,16)
		m.oval(CHEST+Vector3(0,.02,-.241),Vector3(.228,.212,.199),Color("d59462"),Vector3.ZERO,.893,14)
		m.oval(CHEST+Vector3(0,.06,.184),Vector3(.211,.216,.192),MILK)
		m.oval(CHEST+Vector3(0,.185,-.041),Vector3(.138,.067,.202),MILK)
		m.loop(NECK,.174,.036,RED,Vector3(.279,0,0),16)
		return
	if section!="head":
		var id:=section.right(2)
		var a:=shoulder(id)
		var b:=knee(id)
		var p:=hoof(id)
		if section.begins_with("shin"):
			m.rod(b,p,.052,COAT,.042)
		elif section.begins_with("pad"):
			m.oval(p+Vector3(0,.011,.016),Vector3(.057,.056,.08),TEA,Vector3.ZERO,.69,10)
			m.rod(p+Vector3(0,.008,.094),p+Vector3(0,.054,.076),.006,INK)
		else:
			m.rod(a,b,.084,MILK if id.begins_with("f") else PATCH,.056)
			m.oval(b,Vector3.ONE*.054,COAT,Vector3.ZERO,1.,8)
			m.oval(a+Vector3(0,-.021,0),Vector3(.099,.122,.102),COAT if id.begins_with("f") else PATCH)
		return
	var p:=NECK+Vector3(0,.171,.114)
	m.oval(p,Vector3(.231,.211,.215),MILK,Vector3(-.156,0,0),.851,16)
	m.oval(p+Vector3(0,-.056,.136),Vector3(.139,.137,.165),COAT)
	m.oval(p+Vector3(0,-.092,.241),Vector3(.107,.076,.093),MILK)
	m.oval(p+Vector3(0,-.064,.311),Vector3(.067,.041,.039),TEA)
	m.oval(p+Vector3(0,-.138,.281),Vector3(.053,.019,.037),PATCH)
	m.rod(p+Vector3(0,-.141,.241),p+Vector3(0,-.304,.237),.065,WOOD,.011)
	m.rod(p+Vector3(.044,-.131,.23),p+Vector3(.063,-.263,.259),.036,TAN,.012)
	for s in [-1.,1.]:
		m.oval(p+Vector3(.027*s,-.067,.345),Vector3(.016,.012,.01),INK)
		var q:=p+Vector3(.138*s,.011,.146)
		var t:=Basis(Vector3.UP,.606*s)
		m.oval(q,Vector3(.097,.112,.044),PATCH,t.get_euler())
		m.oval(q+t.z*.026,Vector3(.069,.074,.041),CREAM,t.get_euler())
		m.oval(q+t.z*.046,Vector3(.061,.047,.035),INK,t.get_euler())
		m.oval(q+t*Vector3(.017,.018,.077),Vector3.ONE*.014,GLEAM,Vector3.ZERO,1.,8)
		var e:=Vector3(-.146,-.147*s,-.362*s)
		m.oval(p+Vector3(.238*s,.043,-.047),Vector3(.159,.063,.084),PATCH,e)
		m.oval(p+Vector3(.253*s,.047,.001),Vector3(.123,.042,.056),PETAL,e)
		var horn:=p+Vector3(.125*s,.123,-.092)
		var tip:=horn+Vector3(.06*s,.221,-.216)
		var b:=horn+Vector3(.056*s,.172,-.082)
		m.rod(horn,b,.068,TEA,.049)
		m.rod(b,tip,.049,WOOD,.026)
		m.rod(tip,tip+Vector3(-.039*s,-.06,-.117),.027,TAN,.008)
		for j in 3:
			m.loop(horn.lerp(b,.239+.26*j),.061-.008*j,.01,TAN,Vector3(-.272,0,-.307*s),10)
	for j in 3:
		var u:=j-1.
		m.oval(p+Vector3(.068*u,.168+.018*(1.-absf(u)),.082),Vector3(.067,.061,.094),WHITE,Vector3(.412,.257*u,0))

static func _cabbage(m:Clay,p:Vector3,k:float) -> void:
	m.oval(p,Vector3(.27,.268,.271)*k,LEAF,Vector3.ZERO,1.,12)
	for j in 2:
		var r:=(.25-.075*j)*k
		for i in 5:
			var u:=TAU*(i+.5*j)/5.
			var t:=Basis(Vector3.UP,u)
			var q:=p+t.z*r+Vector3.UP*(.12*j-.031)*k
			m.loft(q,[[-.199*k,.044*k,.029*k,0,-.133*k],[-.094*k,.144*k,.046*k,0,.024*k],
				[.061*k,.171*k,.054*k,0,.053*k],[.169*k,.133*k,.04*k],
				[.218*k,.046*k,.027*k,0,-.074*k]],GREEN if j==0 else LEAF,t.get_euler(),.84,8)
			var a:=q+t*Vector3(0,-.12,.068)*k
			var b:=q+t*Vector3(0,.067,.106)*k
			m.rod(a,b,.013*k,MINT if j==0 else LIME,.009*k,6)
			m.rod(b,q+t*Vector3(0,.187,.006)*k,.01*k,LIME,.006*k,6)
	m.oval(p+Vector3.UP*.249*k,Vector3(.137,.093,.134)*k,LIME,Vector3.ZERO,1.,10)


# 46. The handles straddle the ink cylinder. An asymmetric paint streak
# makes the speed of rotation readable from overhead.
const ROLLER = Vector3(0,.274,.059)
const ROLLER_R = .257
const PAPER_HALF = .526
const PAGE = .144
const ROLL_R = .117
static func reel(left:bool) -> Vector3:
	return Vector3(-PAPER_HALF if left else PAPER_HALF,.126,0)

static func _roller(m:Clay,section:String) -> void:
	if section=="body":
		m.rod(ROLLER-Vector3.RIGHT*.486,ROLLER+Vector3.RIGHT*.486,.067,GOLD)
		m.rod(Vector3(-.439,.479,-.448),Vector3(.439,.479,-.448),.048,BRASS)
		for s in [-1.,1.]:
			var q:=ROLLER+Vector3(.447*s,0,0)
			m.rod(q,Vector3(.432*s,.479,-.448),.037,HAZE)
			m.rod(Vector3(.119*s,.479,-.448),Vector3(.419*s,.479,-.448),.067,TEA)
		return
	var p:=ROLLER
	m.rod(p-Vector3.RIGHT*.396,p+Vector3.RIGHT*.396,ROLLER_R,WINE,ROLLER_R,24)
	for s in [-1.,1.]:
		var q:=p+Vector3(.401*s,0,0)
		m.rod(q,q+Vector3(.021*s,0,0),.249,COPPER,.226,24)
		m.loop(q+Vector3(.022*s,0,0),.191,.014,GOLD,SIDE,18)
		m.loop(q-Vector3(.042*s,0,0),.254,.017,RED,SIDE,20)
	for j in 3:
		var a:=j*1.761
		var q:=p+Vector3(0,.252*cos(a),.252*sin(a))
		m.oval(q,Vector3(.346-.064*j,.016,.036),CORAL if j==0 else RED,Vector3(a,0,0),.794,14)

static func _print_dot(m:Clay,x:float,z:float,w:float,h:float,c:Color,layer:int,a:=0.) -> void:
	var points:=[]
	for j in 16:
		var u:=TAU*j/16.
		var v:=Vector2(w*cos(u),h*sin(u)).rotated(a)
		points.append(Vector3(x+v.x,PAGE+.0014*layer,z+v.y))
	m.face(points,c,Vector3.UP)

static func _brush(m:Clay,a:Vector2,b:Vector2,width:float,c:Color,layer:int) -> void:
	var t:=(a-b).normalized()
	var w:=Vector2(-t.y,t.x)*width*.5
	var row:=[]
	for p in [a-w,a+w,b+w,b-w]:
		row.append(Vector3(p.x,PAGE+.0014*layer,p.y))
	m.face(row,c,Vector3.UP)

static func _paper(m:Clay,section:String) -> void:
	if section=="body":
		m.box(Vector3(0,PAGE-.016,0),Vector3(PAPER_HALF*2.,.032,.767),MILK,.009)
		return
	if section!="ink":
		var p:=reel(section=="reel_l")
		m.rod(p-Vector3.BACK*.462,p+Vector3.BACK*.462,.066,TEA,.066,12)
		m.rod(p-Vector3.BACK*.389,p+Vector3.BACK*.389,ROLL_R,CREAM,ROLL_R,18)
		for s in [-1.,1.]:
			m.loop(p+Vector3(0,0,.364*s),.114,.012,RED,FACE)
			m.loop(p+Vector3(0,0,.441*s),.066,.009,GOLD,FACE)
		m.rod(p+Vector3(.115,0,-.338),p+Vector3(.115,0,.338),.009,BRASS)
		return
	# Roundel, rabbit and flowering boughs in successive woodblock colours.
	for s in [-1.,1.]:
		_brush(m,Vector2(-.497,.341*s),Vector2(.497,.341*s),.027,RED,1)
		_brush(m,Vector2(-.497,.309*s),Vector2(.497,.309*s),.011,COPPER,1)
		var p:=Vector2(-.438*s,.164*s)
		var q:=Vector2(-.228*s,-.169*s)
		_brush(m,p,q,.021,WOOD,1)
		for j in 3:
			var v:=p.lerp(q,j*.449)
			var side:=1. if j!=1 else -1.
			var z:=v+Vector2(.077*side*s,-.038*s)
			_brush(m,v,z,.011,TEA,2)
			for k in 5:
				var u:=TAU*k/5.
				_print_dot(m,z.x+.031*cos(u),z.y+.031*sin(u),.031,.03,RED,3)
			_print_dot(m,z.x,z.y,.023,.022,SUN,4)
			_print_dot(m,v.x-.028*s,v.y-.035*s,.029,.062,JADE,2,-.616)
	_print_dot(m,0,0,.274,.275,RED,4)
	_print_dot(m,0,0,.248,.25,SEA,5)
	_print_dot(m,.083,-.085,.116,.116,SUN,6)
	_print_dot(m,.058,.091,.141,.113,MILK,7,-.087)
	_print_dot(m,.196,.055,.041,.041,WHITE,8)
	_print_dot(m,.055,.176,.109,.041,WHITE,8)
	_print_dot(m,-.083,.096,.043,.102,WHITE,8,.662)
	_print_dot(m,-.043,.039,.097,.044,RED,9,.337)
	_print_dot(m,-.129,-.119,.047,.131,MILK,8,-.277)
	_print_dot(m,-.049,-.128,.047,.163,WHITE,8,.263)
	_print_dot(m,-.038,-.141,.021,.107,CORAL,9,.263)
	_print_dot(m,-.132,-.138,.021,.071,CORAL,9,-.277)
	_print_dot(m,-.092,-.039,.118,.093,WHITE,10)
	_print_dot(m,-.102,-.048,.019,.023,INK,11)
	_print_dot(m,-.198,-.022,.023,.017,RED,11)
	_print_dot(m,-.061,-.012,.026,.017,PETAL,11)


# 47. The same top fits the stacked cake and the loose upper section.
const TIER = Vector3(0,.424,0)
const BERRY = Vector3(.022,.673,.021)
const TRAY = Vector3(.211,.665,-.564)
const DRIVER = Vector3(-.4,.415,.227)
const HELM = Vector3(-.4,.971,.669)
const TYRE = .224
const WHEELBASE = 1.35
const HELM_TILT = -.947

static func _icing(m:Clay,p:Vector3,r:float,c:Color,n:int) -> void:
	for i in n:
		var a:=TAU*i/n
		var q:=p+Vector3(cos(a),0,sin(a))*r
		var w:=r*3.58/n
		m.oval(q,Vector3(.736*w,.79*w,w),c,Vector3(.171,-a,0),.87,8)

static func _base(m:Clay) -> void:
	m.loft(Vector3.ZERO,[[.008,.372,.372],[.046,.491,.491],[.084,.478,.478]],SEA,Vector3.ZERO,1.,24)
	m.loop(Vector3(0,.071,0),.478,.017,SUN,Vector3.ZERO,24)
	m.loft(Vector3.ZERO,[[.074,.394,.394],[.138,.416,.416],[.354,.411,.411],
		[.421,.376,.376]],MILK,Vector3.ZERO,1.,24)
	m.loop(Vector3(0,.214,0),.408,.021,CORAL,Vector3.ZERO,24)
	m.loop(Vector3(0,.24,0),.405,.015,ROSE,Vector3.ZERO,24)
	_icing(m,Vector3(0,.351,0),.397,PETAL,16)
	_icing(m,Vector3(0,.107,0),.405,WHITE,20)
	for j in 8:
		var u:=TAU*j/8.
		var q:=Vector3(.416*cos(u),.316,.416*sin(u))
		m.oval(q,Vector3(.047,.069,.047),RED,Vector3.ZERO,1.,8)
		m.oval(q+Vector3(0,.072,0),Vector3(.047,.021,.043),GREEN,Vector3.ZERO,1.,8)

static func _gateau(m:Clay,kind:String,section:String) -> void:
	var whole:=kind=="tallcake"
	if whole and section=="body":
		_base(m)
		return
	var p:=TIER if whole else Vector3.ZERO
	if section=="cherry":
		var q:=p+BERRY
		m.oval(q,Vector3(.111,.098,.109),RED,Vector3.ZERO,.916,14)
		m.oval(q+Vector3(-.052,.064,.061),Vector3(.032,.018,.028),GLEAM)
		m.cord([q+Vector3.UP*.075,q+Vector3(.021,.163,0),q+Vector3(.113,.209,0)],.012,TEA)
		m.oval(q+Vector3(-.027,.182,-.017),Vector3(.089,.023,.044),GREEN,Vector3(0,.213,-.424))
		return
	m.loft(p,[[.002,.299,.299],[.051,.316,.316],[.231,.315,.315],[.274,.281,.281]],PETAL,Vector3.ZERO,1.,20)
	m.loop(p+Vector3.UP*.106,.308,.029,ROSE,Vector3.ZERO,20)
	_icing(m,p+Vector3.UP*.218,.298,WHITE,14)
	# A chocolate top hat, iced bow and sugar cherry.
	m.loft(p,[[.264,.246,.246],[.307,.31,.31],[.336,.269,.269]],TEA,Vector3.ZERO,1.,20)
	m.loft(p,[[.316,.194,.194],[.57,.221,.221],[.593,.201,.201]],Color("5b2c36"),Vector3.ZERO,1.,18)
	m.loop(p+Vector3.UP*.386,.215,.029,AQUA,Vector3.ZERO,18)
	_icing(m,p+Vector3.UP*.574,.209,MILK,12)
	for s in [-1.,1.]:
		m.oval(p+Vector3(.086*s,.384,.224),Vector3(.09,.063,.042),AQUA,Vector3(0,.082*s,.288*s))
	m.oval(p+Vector3(0,.382,.249),Vector3(.051,.041,.039),SUN)

static func wheel(front:bool) -> Vector3:
	return Vector3(0,TYRE+.004,(.5 if front else -.5)*WHEELBASE)

static func _float(m:Clay,section:String) -> void:
	if section.begins_with("wheel"):
		for s in [-1.,1.]:
			var q:=wheel(section=="wheel_f")+Vector3(.731*s,0,0)
			m.rod(q-Vector3.RIGHT*.079,q+Vector3.RIGHT*.079,TYRE,PLUM,TYRE,18)
			var p:=q+Vector3(.083*s,0,0)
			m.rod(p,p+Vector3(.009*s,0,0),.163,MILK,.155,16)
			m.loop(p,.158,.016,GOLD,SIDE)
			for j in 6:
				var a:=TAU*j/6.
				m.rod(p+Vector3(.009*s,0,0),p+Vector3(.009*s,.134*cos(a),.134*sin(a)),.023,CORAL)
			m.rod(p,p+Vector3(.041*s,0,0),.061,AQUA,.052,12)
		return
	if section=="helm":
		var t:=Basis(Vector3.RIGHT,HELM_TILT)
		m.loop(HELM,.177,.029,TEA,t.get_euler(),16)
		for j in 3:
			var a:=TAU*j/3.+PI*.5
			m.rod(HELM,HELM+t*Vector3(.174*cos(a),0,.174*sin(a)),.019,GOLD)
		m.oval(HELM,Vector3(.066,.044,.066),CORAL,t.get_euler())
		return
	m.box(Vector3(0,.314,0),Vector3(1.304,.244,1.982),WINE,.113)
	m.box(Vector3(0,.398,0),Vector3(1.416,.156,2.058),CORAL,.064)
	for s in [-1.,1.]:
		m.box(Vector3(0,.387,1.016*s),Vector3(1.622,.174,.168),GOLD,.067)
		m.box(Vector3(.771*s,.507,0),Vector3(.178,.14,1.927),ROSE,.066)
		m.box(Vector3(.761*s,.594,0),Vector3(.141,.096,1.908),MILK,.045)
		for j in 8:
			m.oval(Vector3(.77*s,.549,.81-j*.229),Vector3(.087,.092,.147),MILK,Vector3.ZERO,1.,10)
	m.box(Vector3(0,.539,-.543),Vector3(1.384,.226,1.02),AQUA,.058)
	m.box(Vector3(0,.632,-.549),Vector3(1.381,.066,.958),MINT,.026)
	for x in [-.729,.729]:
		m.box(Vector3(x,.652,-.538),Vector3(.143,.112,1.015),MILK,.045)
	m.box(Vector3(0,.646,-1.023),Vector3(1.554,.154,.096),MILK,.042)
	m.box(Vector3(-.4,.554,.232),Vector3(.584,.177,.462),SEA,.072)
	m.box(Vector3(-.4,.665,.227),Vector3(.617,.129,.457),AQUA,.062)
	m.box(Vector3(-.4,.732,.001),Vector3(.596,.322,.116),SEA,.054,Vector3(-.123,0,0))
	m.box(Vector3(0,.591,.88),Vector3(1.459,.276,.296),CORAL,.106)
	m.box(Vector3(0,.72,.885),Vector3(1.376,.104,.292),MILK,.051)
	m.rod(Vector3(-.4,.638,.837),HELM,.037,STEEL,.031)
	for s in [-1.,1.]:
		var q:=Vector3(.51*s,.586,1.004)
		m.oval(q,Vector3(.149,.129,.06),TEA)
		m.oval(q+Vector3.BACK*.036,Vector3(.113,.103,.042),HONEY)
	m.oval(Vector3(0,.59,1.038),Vector3(.106,.107,.058),RED)
	m.oval(Vector3(.076,.704,1.033),Vector3(.103,.041,.042),GREEN,Vector3(0,0,.487))
	# Refrigerated side box with three little piped rosettes.
	m.box(Vector3(.351,.593,.351),Vector3(.596,.248,.605),SEA,.069)
	m.box(Vector3(.351,.731,.351),Vector3(.606,.073,.611),AQUA,.034)
	for j in 3:
		var q:=Vector3(.179+.169*j,.769,.333)
		m.oval(q,Vector3(.078,.051,.087),[PETAL,MILK,CREAM][j],Vector3.ZERO,1.,10)
		m.oval(q+Vector3.UP*.046,Vector3(.061,.044,.064),[PETAL,MILK,CREAM][j],Vector3.ZERO,1.,10)
	m.rod(Vector3(.209,.814,.11),Vector3(.491,.814,.11),.023,GOLD)


# 48. A sealed, lacquered bowl, the printed moon and two hinged paper fans.
const BOWL = Vector3(0,.146,0)
const MOON = Vector3(0,.537,.005)
const KNOT = Vector3(0,.923,0)

static func hinge(side:float) -> Vector3:
	return Vector3(.286*side,.439,.091)

static func fold(side:float,k:float) -> Basis:
	return Basis(Vector3.UP,side*1.417*k)*Basis(Vector3.BACK,side*.029*k)*Basis(Vector3.RIGHT,.891*k)

const FAN_BEND = 2.433
static func crease(s:float) -> Vector3:
	return hinge(s)+fold(s,1.)*Vector3(.378*s,.092,0)

static func _fan(m:Clay,s:float,tip:bool) -> void:
	var p:=hinge(s)
	var axis:=Vector3(.378*s,.092,0)
	var t:=fold(s,1.)
	var bend:=Basis(Vector3.BACK,s*FAN_BEND)
	var n:=t*bend if tip else t
	var heel:=p+t*Vector3(.066*s,.018,-.098)
	var fore:=p+t*Vector3(.057*s,.029,.098)
	var prior:=p
	var seam:=p
	for i in 7:
		var u:=i/6.
		var l:=.574+.201*sin(PI*u)+.045*(i%2)
		var outer:=Vector3(l*s,.119+.064*sin(u*PI)+.034*(i%2),-.268+u*.505)
		var mid:=p+t*(axis+Vector3(0,0,outer.z*.594))
		var point:=p+t*(axis+bend*(outer-axis))
		if i>0:
			var c:=CREAM if i%2 else MILK
			if tip:
				var a:=seam.lerp(prior,.451)
				var b:=mid.lerp(point,.451)
				m.face([seam,a,b,mid],c,n.y)
				m.face([seam,a,b,mid],PETAL,-n.y)
				m.face([a,prior,point,b],CORAL if i%2 else PETAL,n.y)
				m.face([a,prior,point,b],ROSE,-n.y)
				m.rod(prior,point,.008,HONEY)
			else:
				var base:=heel if i<4 else fore
				m.face([base,seam,mid],c,n.y)
				m.face([base,seam,mid],PETAL,-n.y)
				if i==3:
					m.face([heel,fore,mid],MILK,t.y)
					m.face([heel,fore,mid],PETAL,-t.y)
		if tip:m.rod(mid,point,.009,GOLD if i%2 else WHITE,.006)
		else:m.rod(heel if i<=3 else fore,mid,.011,GOLD if i%2 else WHITE,.009)
		prior=point
		seam=mid
	if not tip:
		m.face([p,heel,fore],GOLD,t.y)
		m.face([p,heel,fore],GOLD,-t.y)
		m.rod(crease(s)-t.z*.167,crease(s)+t.z*.161,.012,SUN)
		m.oval(p,Vector3.ONE*.049,GOLD,Vector3.ZERO,1.,10)

static func petal_angle(index:int) -> float:
	return TAU*(index%8+(.5 if index>=8 else 0.))/8.

static func bud(index:int) -> Vector3:
	var t:=Basis(Vector3.UP,petal_angle(index))
	return BOWL+t.z*(.14 if index>=8 else .217)+Vector3.UP*(.092 if index>=8 else .027)

static func _seal(m:Clay,t:Basis,q:Vector2,r:Vector2,layer:int,c:Color,angle:=0.) -> void:
	var radius:=.286+.0018*layer
	var center:=MOON+t*Vector3(q.x,q.y,sqrt(radius*radius-q.length_squared()))
	var prev:=Vector3.ZERO
	for i in 15:
		var a:=TAU*i/14.
		var v:=q+Vector2(r.x*cos(a),r.y*sin(a)).rotated(angle)
		var p:=MOON+t*Vector3(v.x,v.y,sqrt(radius*radius-v.length_squared()))
		if i>0: m.face([center,prev,p],c,(center-MOON).normalized())
		prev=p

static func _lotus(m:Clay,section:String) -> void:
	if section.begins_with("wing") or section.begins_with("tip"):
		_fan(m,-1. if section.ends_with("l") else 1.,section.begins_with("tip"))
		return
	if section=="wick":
		m.oval(MOON,Vector3(.281,.284,.281),LAMP,Vector3.ZERO,1.,22)
		# The rabbit from the woodcut is printed directly on the curved paper.
		var t:=Basis(Vector3.RIGHT,-.773)
		_seal(m,t,Vector2(.059,-.057),Vector2(.097,.079),1,MILK)
		_seal(m,t,Vector2(.166,-.027),Vector2(.036,.036),2,WHITE)
		_seal(m,t,Vector2(-.098,.094),Vector2(.033,.105),1,WHITE,.347)
		_seal(m,t,Vector2(-.017,.104),Vector2(.036,.117),1,MILK,-.291)
		_seal(m,t,Vector2(-.011,.119),Vector2(.017,.078),2,CORAL,-.291)
		_seal(m,t,Vector2(-.047,-.064),Vector2(.021,.073),2,CORAL,-.407)
		_seal(m,t,Vector2(-.069,.012),Vector2(.087,.071),3,WHITE)
		_seal(m,t,Vector2(-.096,.026),Vector2(.016,.017),4,BRASS)
		_seal(m,t,Vector2(-.149,.004),Vector2(.016,.013),4,RED)
		_seal(m,t,Vector2(-.06,-.006),Vector2(.021,.016),4,PETAL)
		return
	if section.begins_with("petal"):
		var i:=section.trim_prefix("petal").to_int()
		var p:=bud(i)
		var e:=Vector3(.517 if i>=8 else .846,petal_angle(i),0)
		m.loft(p,[[0.,.059,.029],[.119,.165,.054],[.242,.138,.055],
			[.339,.088,.039],[.417,.008,.007]],PEACH if i>=8 else ROSE,e,.881,10)
		var q:=p-Basis.from_euler(e).z*.026
		m.loft(q,[[.071,.077,.014],[.217,.138,.044],[.319,.093,.031],
			[.418,.008,.009]],HONEY if i>=8 else PETAL,e,1.,10)
		return
	m.loft(Vector3.ZERO,[[.007,.163,.163],[.026,.236,.236],[.118,.366,.366],
		[.181,.419,.419],[.221,.422,.422]],TEA,Vector3.ZERO,1.,22)
	m.loop(Vector3(0,.137,0),.379,.027,JADE,Vector3.ZERO,22)
	m.loop(Vector3(0,.2,0),.422,.024,SUN,Vector3.ZERO,22)
	m.oval(Vector3(0,.808,0),Vector3(.112,.032,.112),RED)
	m.rod(Vector3(0,.806,0),Vector3(0,.874,0),.054,GOLD,.034)
	m.loop(KNOT,.064,.017,SUN,FACE,14)
