extends RefCounted
## Props for the riverfront cases. Each ordinary prop, including its engraved
## details, bakes into one mesh. A complete rest pose is always available.
## Animated parts share that same coordinate system, in metres facing +Z.
const Clay = preload("res://cast_mesh.gd")
const TYPES = ["goldbutton","silvercoin","magpie","luckycat","hose","china_bunny",
	"pillow","film","hound","camera_cart","silver_plate","linen","ivory"]
const PARTS = {
	"magpie": ["body","head","eyes","jaw","tail","fan_l","fan_r","wing_l","wing_r","tip_l","tip_r"],
	"hound": ["body","head","eyes","ear_l","ear_r","tongue","tail",
		"leg_fl","leg_fr","leg_bl","leg_br","shin_fl","shin_fr","shin_bl","shin_br",
		"paw_fl","paw_fr","paw_bl","paw_br"],
	"luckycat": ["body","paw"],
	"camera_cart": ["body","reel_f","reel_b"],
}
const INK = Color("15162e")
const BLUE = Color("293969")
const PETROL = Color("087c91")
const TEAL = Color("18c9b5")
const ICE = Color("7df4ffd9")
const MILK = Color("fff6df")
const WHITE = Color("f6fcff")
const GLEAM = Color("fffde4ba")
const SILVER = Color("c0ddf0")
const STEEL = Color("688bb3")
const SHADOW = Color("3e5077")
const BRASS = Color("a04c23")
const GOLD = Color("f8971c")
const SUN = Color("ffce33")
const HONEY = Color("fff28bde")
const WINE = Color("8b1739")
const RED = Color("fa3541")
const PINK = Color("ff8d82")
const INDIGO = Color("1b4cbe")
const FACE = Vector3(PI*.5,0,0)
const SIDE = Vector3(0,0,-PI*.5)

static func build(m:Clay, kind:String) -> void:
	if PARTS.has(kind):
		for section in PARTS[kind]: part(m,kind,section)
		return
	match kind:
		"goldbutton": _button(m)
		"silvercoin": _coin(m)
		"hose": _hose(m)
		"china_bunny": _bunny(m)
		"pillow": _pillow(m)
		"film": _film(m)
		"silver_plate": _plate(m)
		"linen": _linen(m)
		"ivory": _ivory(m)

static func part(m:Clay, kind:String, section:String) -> void:
	match kind:
		"magpie": _magpie(m,section)
		"hound": _hound(m,section)
		"luckycat": _cat(m,section)
		"camera_cart": _camera(m,section)

static func _arc(m:Clay,p:Vector3,rx:float,rz:float,r:float,c:Color,a:float,b:float,n:int,t:=Basis.IDENTITY) -> void:
	var last:=p+t*Vector3(rx*cos(a),0,rz*sin(a))
	for i in range(1,n+1):
		var u:=lerpf(a,b,float(i)/n)
		var v:=p+t*Vector3(rx*cos(u),0,rz*sin(u))
		m.rod(last,v,r,c,r,6)
		last=v

# Small raised four-point reflections. Cold metal catches the warm key light.
static func _glint(m:Clay,p:Vector3,w:float,h:float,c:Color,t:=Basis.IDENTITY) -> void:
	var q:=[Vector3(w,0,0),Vector3(0,0,h),Vector3(-w,0,0),Vector3(0,0,-h)]
	for i in 4:
		var a:Vector3=t*q[i]
		var b:Vector3=t*q[(i+1)%4]
		m.face([p,p+a,p+(a+b)*.24,p+b],c,t.y)

static func _button(m:Clay) -> void:
	var p:=Vector3(0,.221,0)
	var e:=Vector3(.303,0,0)
	var t:=Basis.from_euler(e)
	m.loft(p,[[-.078,.425,.425],[-.057,.486,.486],[.014,.503,.503],[.062,.479,.479]],BRASS,e,1.,32)
	m.loft(p,[[-.027,.502,.502],[.016,.514,.514],[.066,.492,.492],[.078,.46,.46]],GOLD,e,1.,32)
	m.loop(p+t.y*.067,.442,.058,SUN,e,32)
	m.loop(p+t.y*.093,.456,.024,HONEY,e,32)
	m.loop(p+t.y*.08,.378,.019,BRASS,e,28)
	m.loft(p,[[.077,.362,.362],[.088,.353,.353]],SUN,e,1.,28)
	# Deep dark countersinks remain separate even in the wide camera.
	for x in [-.125,.125]:
		for z in [-.125,.125]:
			var center:=p+t*Vector3(x,.088,z)
			m.loop(center,.084,.013,GOLD,e,12)
			m.oval(center,Vector3(.081,.015,.081),BRASS,e,1.,12)
			m.oval(center+t.y*.007,Vector3(.069,.012,.069),INK,e,1.,12)
	for j in 20:
		var u:=TAU*j/20.
		var a:=Vector3(cos(u),0,sin(u))
		m.rod(p+t*(a*.295+Vector3.UP*.091),p+t*(a*.331+Vector3.UP*.091),.009,GOLD)
	_arc(m,p+t.y*.126,.434,.434,.016,GLEAM,3.445,4.51,7,t)
	_glint(m,p+t*Vector3(-.318,.134,-.274),.056,.097,GLEAM,t)
	_glint(m,p+t*Vector3(.353,.13,.25),.04,.054,GLEAM,t)

static func _coin(m:Clay) -> void:
	var p:=Vector3(0,.15,0)
	var e:=Vector3(.34,0,0)
	var t:=Basis.from_euler(e)
	m.loft(p,[[-.057,.246,.246],[-.04,.281,.281],[.031,.281,.281],[.048,.254,.254]],SHADOW,e,1.,24)
	for j in 24:
		var u:=TAU*j/24.
		var a:=p+t*Vector3(.275*cos(u),0,.275*sin(u))
		m.rod(a-t.y*.03,a+t.y*.031,.012,STEEL)
	m.loop(p+t.y*.042,.255,.027,WHITE,e,24)
	m.loop(p+t.y*.043,.219,.018,STEEL,e,24)
	m.loft(p,[[.045,.215,.215],[.051,.201,.201]],SILVER,e,1.,24)
	_glint(m,p+t.y*.056,.173,.19,SHADOW,t)
	_glint(m,p+t.y*.059,.119,.139,GLEAM,t)
	_arc(m,p+t.y*.07,.255,.255,.011,ICE,4.615,6.11,6,t)
	_glint(m,p+t*Vector3(-.186,.079,-.157),.057,.092,GLEAM,t)

# A forked tail, long, bowed primaries and a white shoulder flash mark out
# the magpie when the bird is reduced to a few dozen pixels.
const PLUM = Color("202243")
const AZURE = Color("2560ac")
const LAGOON = Color("1b9fbc")
const BEAK = Vector3(0,.091,.781)
const NECK = Vector3(0,.084,.248)
const JAW = Vector3(0,.094,.528)
const RUMP = Vector3(0,.055,-.265)

static func _quill(m:Clay,a:Vector3,b:Vector3,width:float,rise:float,c:Color) -> void:
	var d:=b-a
	var e:=Vector3(PI*.5,atan2(d.x,d.z),0)
	var l:=d.length()
	m.loft(a,[[0.,width*.55,.027],[l*.38,width,.055,0,-rise*.9],
		[l*.71,width*.89,.047,0,-rise],[l*.928,width*.57,.029,0,-rise*.5],
		[l,width*.13,.014,0,-d.y]],c,e,1.,8)

static func _magpie(m:Clay,section:String) -> void:
	var s:=-1. if section.ends_with("_l") else 1.
	match section:
		"body":
			m.oval(Vector3(0,-.04,-.018),Vector3(.245,.194,.431),WHITE,Vector3(-.17,0,0))
			m.oval(Vector3(0,.047,-.045),Vector3(.251,.16,.409),PLUM,Vector3(-.093,0,0))
			m.oval(Vector3(0,.079,.193),Vector3(.25,.18,.21),INK)
			m.oval(Vector3(0,.148,-.12),Vector3(.167,.08,.243),BLUE)
			for x in [-.105,.105]:
				m.rod(Vector3(x,-.119,-.106),Vector3(x,-.206,-.273),.037,INK,.023)
				m.rod(Vector3(x,-.206,-.273),Vector3(x,-.177,-.38),.023,INK,.011)
		"head":
			m.oval(Vector3(0,.164,.357),Vector3(.255,.239,.247),INK,Vector3(-.18,0,0),.95,16)
			m.oval(Vector3(0,.326,.299),Vector3(.195,.085,.188),PLUM)
			m.loft(Vector3(0,.11,.513),[[0.,.128,.101],[.113,.099,.073,0,.01],[.221,.05,.036,0,.014],[.278,.012,.011,0,.021]],BLUE,FACE,1.)
			m.rod(Vector3(0,.195,.532),Vector3(0,.119,.754),.024,STEEL,.008)
			# Pair of swept crown feathers.
			_quill(m,Vector3(.013,.372,.331),Vector3(-.04,.422,.066),.079,.029,PLUM)
			_quill(m,Vector3(.077,.36,.343),Vector3(.108,.39,.116),.049,.03,BLUE)
			for x in [-1.,1.]:
				m.oval(Vector3(.149*x,.315,.456),Vector3(.068,.019,.053),AZURE,Vector3(-.396,.856*x,.294*x),.93,10)
		"eyes","blink":
			for x in [-1.,1.]:
				var a:=Vector3(x*.154,.219,.529)
				if section=="blink":
					m.cord([a+Vector3(-x*.063,-.003,.049),a+Vector3(0,-.021,.021),a+Vector3(x*.059,0,-.031)],.015,ICE)
					continue
				var e:=Vector3(-.216,x*.731,0)
				m.oval(a,Vector3(.093,.092,.038),MILK,e)
				m.oval(a+Vector3(x*.009,0,.037),Vector3(.068,.073,.03),INK,e)
				m.oval(a+Vector3(x*.011,.028,.062),Vector3(.024,.025,.013),GLEAM,e)
				m.oval(a+Vector3(x*.024,-.016,.063),Vector3(.011,.009,.007),ICE,e)
		"jaw":
			m.loft(JAW,[[0.,.113,.059],[.101,.086,.043,0,.008],[.24,.009,.009,0,.011]],INK,FACE,1.,10)
			m.rod(JAW+Vector3(0,.021,0),JAW+Vector3(0,.004,.207),.048,PINK,.012)
		"tail":
			for i in [-1.,1.]:
				_quill(m,RUMP+Vector3(i*.017,.026,0),Vector3(i*.044,.177,-1.298),.069,.094,BLUE)
		"fan_l","fan_r":
			_quill(m,RUMP+Vector3(s*.089,-.026,0),Vector3(s*.214,.104,-1.05),.082,.032,INK)
			_quill(m,RUMP+Vector3(s*.044,.001,0),Vector3(s*.102,.153,-1.215),.092,.071,LAGOON)
		"wing_l","wing_r":
			m.oval(Vector3(.362*s,.089,-.039),Vector3(.307,.105,.294),INK,Vector3(0,s*.1,0))
			for i in 4:
				var a:=Vector3(s*(.135+.08*i),.08,.086)
				var b:=Vector3(s*(.35+.128*i),.073,-.467+.037*i)
				_quill(m,a,b,.122,.034,BLUE if i%2 else INK)
			m.oval(Vector3(.456*s,.14,-.019),Vector3(.289,.092,.199),WHITE,Vector3(0,-s*.04,0))
			for i in 3:
				var a:=Vector3(.264*s,.183,.058-.083*i)
				var b:=Vector3((.791-.068*i)*s,.145,.143-.166*i)
				_quill(m,a,b,.101,.009,WHITE if i<2 else SILVER)
		"tip_l","tip_r":
			for i in 6:
				var a:=Vector3(s*.547,.083+i*.003,.112-i*.043)
				var b:=Vector3(s*(1.325-.083*i-.008*i*i),.091-.009*i,.226-.189*i+.01*i*i)
				_quill(m,a,b,.109,.062,[INK,BLUE,AZURE,BLUE,PLUM,INK][i])
			_quill(m,Vector3(.475*s,.146,.077),Vector3(1.173*s,.158,.188),.109,.035,LAGOON)
			_quill(m,Vector3(.531*s,.122,-.008),Vector3(.995*s,.151,-.037),.125,.075,AZURE)
			_quill(m,Vector3(.548*s,.122,-.074),Vector3(.905*s,.14,-.23),.125,.069,PLUM)

# Sleek brindle whippet. The silk narrows around the tucked waist. Its white
# chevrons and round rosette are readable both from above and on the negative.
const SABLE = Color("893922")
const FAWN = Color("de7735")
const TOAST = Color("f5a250")
const COAL = Color("402038")
const SOCK = Color("fff4cf")
const STERN = Vector3(0,.81,-.562)
const POLL = Vector3(0,1.014,.598)
const TONGUE = Vector3(-.085,.987,.976)

static func hip(key:String) -> Vector3:
	var front:=key.begins_with("f")
	var x:=-1. if key.ends_with("l") else 1.
	return Vector3((.176 if front else .145)*x,.733,.366 if front else -.383)

static func knee(key:String) -> Vector3:
	return hip(key)+Vector3(0,-.342,-.134 if key.begins_with("f") else .144)

static func foot(key:String) -> Vector3:
	return hip(key)+Vector3(0,-.644,.081 if key.begins_with("f") else -.113)

static func _silk(m:Clay,side:float) -> void:
	# Paint directly onto the curved silk. Paired hem points follow each
	# ring, so the chevrons stay on the dog's back even at grazing angles.
	var last:=[]
	for j in 8:
		var phi:=PI*j/16.
		var row:=[]
		for edge in [-1.,1.]:
			var z:float=.119-.104*sin(phi)+.025*edge
			var u:=(z+.017)/.167
			var x:=lerpf(.191,.224,u)+.005
			var y:=lerpf(.222,.279,u)+.005
			row.append(Vector3(side*x*sin(phi),.728-.051*u+y*cos(phi),z))
		if j>0:
			var avg:=phi-PI/32.
			m.face([last[0],last[1],row[1],row[0]],WHITE,Vector3(side*sin(avg),cos(avg),0))
		last=row

static func _hound(m:Clay,section:String) -> void:
	match section:
		"body":
			m.loft(Vector3(0,.728,0),[[-.621,.075,.119],[-.527,.185,.198],[-.376,.207,.222],
				[-.204,.153,.168,0,-.038],[-.055,.164,.189,0,-.011],
				[.142,.211,.265,0,.044],[.332,.216,.262,0,.012],[.476,.19,.228],[.56,.107,.117,0,-.071]],FAWN,FACE,1.,16)
			m.loft(Vector3(0,.721,.332),[[0.,.16,.19],[.171,.193,.191],[.325,.143,.14],[.491,.13,.123]],FAWN,Vector3(.753,0,0),1.,12)
			m.oval(Vector3(0,.827,.565),Vector3(.145,.23,.107),SOCK,Vector3(.56,0,0))
			m.loft(Vector3(0,.728,0),[[-.178,.166,.186,0,-.025],[-.017,.191,.222],
				[.15,.224,.279,0,.051],[.273,.23,.284,0,.016]],PETROL,FACE,1.,16)
			m.loft(Vector3(0,.728,0),[[-.165,.17,.19,0,-.025],[-.105,.183,.208,0,-.018]],TEAL,FACE,1.,16)
			m.loft(Vector3(0,.728,0),[[.227,.235,.289,0,.026],[.278,.236,.289,0,.009]],TEAL,FACE,1.,16)
			for x in [-1.,1.]:
				_silk(m,x)
				m.rod(Vector3(-.194*x,.708,.122),Vector3(-.234*x,.708,.122),.115,INK,.115,16)
				m.rod(Vector3(-.234*x,.708,.122),Vector3(-.244*x,.708,.122),.091,SUN,.091,16)
				_glint(m,Vector3(-.246*x,.708,.122),.062,.054,BRASS,Basis(Vector3.BACK,PI*.5*x))
			var p:=Vector3(0,.965,.547)
			var e:=Vector3(.644,0,0)
			m.loft(p,[[-.053,.188,.171],[.05,.173,.159]],RED,e,1.,16)
			m.loop(p,.178,.014,WINE,e,16)
			m.oval(Vector3(0,.888,.682),Vector3(.052,.076,.023),SUN)
		"head":
			m.oval(Vector3(0,1.103,.704),Vector3(.215,.218,.234),FAWN,Vector3(-.23,0,0),.95,16)
			m.loft(Vector3(0,1.061,.766),[[0.,.168,.14],[.132,.155,.127,0,.017],
				[.272,.123,.097,0,.028],[.347,.085,.073,0,.023]],SOCK,FACE,1.,12)
			m.loft(Vector3(0,1.308,.636),[[0.,.029,.012],[.071,.073,.021,0,-.001],
				[.135,.064,.027,0,.004],[.194,.061,.024,0,.021],[.255,.047,.033,0,.063],
				[.291,.038,.048,0,.123]],MILK,FACE,1.,10)
			m.oval(Vector3(0,.972,.963),Vector3(.136,.062,.153),COAL,Vector3(-.044,0,0),1.)
			m.oval(Vector3(0,.926,.949),Vector3(.112,.042,.136),SOCK)
			m.oval(Vector3(0,1.035,1.115),Vector3(.113,.084,.081),INK)
			m.oval(Vector3(-.029,1.09,1.15),Vector3(.054,.017,.026),STEEL,Vector3(.268,0,.21))
			for x in [-1.,1.]:
				m.oval(Vector3(.151*x,1.156,.839),Vector3(.093,.098,.034),SABLE,Vector3(-.13,.72*x,0))
				m.rod(Vector3(.093*x,1.226,.86),Vector3(.157*x,1.237,.805),.022,TOAST,.015)
				for j in 2:
					m.oval(Vector3(.122*x,1.013+.04*j,1.021-.028*j),Vector3.ONE*.012,SABLE,Vector3.ZERO,1.,6)
		"eyes","blink":
			for x in [-1.,1.]:
				var p:=Vector3(.142*x,1.14,.858)
				if section=="blink":
					m.cord([p+Vector3(-.045*x,0,.042),p+Vector3(.006*x,-.014,.02),p+Vector3(.065*x,0,-.037)],.014,INK)
					continue
				var e:=Vector3(-.13,.72*x,0)
				m.oval(p,Vector3(.069,.073,.048),MILK,e)
				m.oval(p+Vector3(.012*x,.002,.036),Vector3(.053,.062,.028),INK,e)
				m.oval(p+Vector3(.025*x,.027,.061),Vector3(.021,.023,.014),GLEAM,e)
				m.oval(p+Vector3(.017*x,-.017,.063),Vector3(.012,.009,.008),ICE,e)
		"tongue":
			m.loft(TONGUE,[[0.,.033,.027],[.041,.048,.033,0,.018],
				[.099,.043,.027,0,.029],[.133,.029,.017,0,.02],[.14,.009,.008,0,.017]],PINK,
				Vector3(-.042,.39,2.442),.89,10)
		"ear_l","ear_r":
			var s:=-1. if section.ends_with("l") else 1.
			var p:=Vector3(.139*s,1.178,.604)
			var e:=Vector3(-1.032,-.495*s,-.097*s)
			m.loft(p,[[0.,.067,.071],[.082,.111,.093,0,.021],[.188,.096,.068,0,.023],
				[.265,.072,.057,0,-.028],[.307,.032,.026,0,-.051]],COAL,e,1.,12)
			m.loft(p,[[.037,.034,.026,0,.079],[.098,.078,.041,0,.093],
				[.189,.061,.027,0,.083],[.263,.026,.019,0,.031]],SABLE,e,1.,10)
		"tail":
			var p:=STERN
			var pts:=[Vector3(0,.776,-.762),Vector3(.041,.713,-.933),
				Vector3(.082,.713,-1.109),Vector3(.104,.797,-1.239),Vector3(.107,.895,-1.283)]
			var width:=[.075,.061,.05,.043,.032,.015]
			for j in pts.size():
				var shade:=FAWN if j<3 else SOCK
				m.rod(p,pts[j],width[j],shade,width[j+1])
				m.oval(pts[j],Vector3.ONE*width[j+1],shade,Vector3.ZERO,1.,8)
				p=pts[j]
		_:
			var key:=section.right(2)
			var a:=hip(key)
			var b:=knee(key)
			var c:=foot(key)
			var front:=key.begins_with("f")
			if section.begins_with("leg"):
				var r:=.095 if front else .125
				m.oval(a,Vector3(r,r*1.24,r*1.027),FAWN)
				m.rod(a,b,r,FAWN,.077)
				m.oval(b,Vector3.ONE*.078,FAWN,Vector3.ZERO,1.,8)
			elif section.begins_with("shin"):
				var ankle:=b.lerp(c,.518)
				m.rod(b,ankle,.069,FAWN,.053)
				m.rod(ankle,c,.058,SOCK,.052)
				m.oval(c,Vector3.ONE*.059,SOCK,Vector3.ZERO,1.,8)
			else:
				m.oval(c+Vector3(0,-.013,.027),Vector3(.076,.072,.111),SOCK)
				m.oval(c+Vector3(0,-.061,.034),Vector3(.066,.024,.095),COAL)

# A silver beckoning cat. The raised forepaw turns at the elbow. The other
# one holds an old oval coin against the red braided collar.
const ELBOW = Vector3(-.346,.506,.119)

static func _cat(m:Clay,section:String) -> void:
	if section=="paw":
		m.rod(ELBOW,Vector3(-.443,.783,.163),.104,SILVER,.111)
		m.oval(Vector3(-.444,.84,.181),Vector3(.122,.157,.125),WHITE,Vector3(.371,0,.07))
		m.oval(Vector3(-.445,.803,.283),Vector3(.062,.054,.019),PINK)
		for i in [-1.,0.,1.]:
			m.oval(Vector3(-.446+i*.062,.884-absf(i)*.018,.294),Vector3(.023,.027,.014),PINK)
		m.loop(Vector3(-.419,.696,.149),.104,.019,RED,Vector3(.154,0,.291))
		return
	m.loft(Vector3.ZERO,[[.005,.305,.258],[.048,.363,.29],[.084,.363,.29],[.113,.321,.276]],WINE)
	_arc(m,Vector3(0,.072,0),.359,.29,.014,GOLD,0.,TAU,24)
	var tail:=[Vector3(.014,.167,-.241),Vector3(-.123,.219,-.284),
		Vector3(-.204,.305,-.261),Vector3(-.187,.406,-.257),Vector3(-.081,.457,-.291)]
	m.cord(tail,.064,SILVER)
	m.rod(tail[1],tail[1].lerp(tail[2],.38),.066,STEEL)
	m.rod(tail[2],tail[2].lerp(tail[3],.5),.066,STEEL)
	m.oval(tail[4],Vector3.ONE*.066,WHITE)
	m.oval(Vector3(0,.332,-.029),Vector3(.323,.327,.282),SILVER)
	m.oval(Vector3(0,.357,.089),Vector3(.248,.295,.206),WHITE)
	m.rod(Vector3(-.209,.422,.048),ELBOW,.126,SILVER,.108)
	m.oval(ELBOW,Vector3.ONE*.11,SILVER)
	m.oval(Vector3(.258,.437,.199),Vector3(.128,.213,.114),SILVER,Vector3(-.787,0,-.126))
	m.oval(Vector3(.24,.328,.332),Vector3(.111,.09,.102),WHITE)
	for s in [-1.,1.]:
		m.oval(Vector3(s*.194,.146,.19),Vector3(.137,.082,.139),SILVER)
		for i in [-1.,0.,1.]:
			m.oval(Vector3(s*.199+.067*i,.141,.272),Vector3(.047,.055,.062),WHITE)
	var e:=Vector3(-.097,0,-.217)
	var t:=Basis.from_euler(e)
	var coin:=Vector3(.044,.292,.316)
	m.oval(coin,Vector3(.154,.225,.052),BRASS,e,1.,16)
	m.oval(coin+t.z*.022,Vector3(.14,.207,.039),SUN,e,1.,16)
	for i in [-3.,-2.,2.,3.]:
		var y:float=.048*i
		var r:=.112*sqrt(1.-y*y/.041)
		m.rod(coin+t*Vector3(-r,y,.044),coin+t*Vector3(0,y,.054),.009,GOLD)
		m.rod(coin+t*Vector3(r,y,.044),coin+t*Vector3(0,y,.054),.009,GOLD)
	_glint(m,coin+t.z*.064,.085,.098,BRASS,t*Basis(Vector3.RIGHT,PI*.5))
	_glint(m,coin+t.z*.068,.067,.071,HONEY,t*Basis(Vector3.RIGHT,PI*.5))
	m.loop(Vector3(0,.576,0),.251,.052,WINE)
	m.loop(Vector3(0,.588,0),.268,.043,RED)
	m.oval(Vector3(0,.526,.307),Vector3(.082,.082,.064),SUN)
	m.oval(Vector3(0,.506,.365),Vector3(.019,.025,.011),BRASS)
	m.rod(Vector3(-.078,.539,.352),Vector3(.078,.539,.352),.011,GOLD)
	m.oval(Vector3(0,.79,0),Vector3(.353,.285,.319),SILVER,Vector3(-.154,0,0),.83,16)
	m.oval(Vector3(0,.787,.164),Vector3(.316,.224,.175),WHITE,Vector3(-.396,0,0),.89,16)
	for s in [-1.,1.]:
		var ear:=Vector3(.205*s,.94,-.035)
		var ear_rot:=Vector3(.156,0,-.248*s)
		m.loft(ear,[[0.,.122,.128],[.139,.087,.086],[.269,.024,.028]],STEEL,ear_rot,.83,10)
		m.loft(ear+Vector3(0,.002,.023),[[0.,.116,.119],[.14,.08,.084],[.269,.022,.021]],WHITE,ear_rot,.83,10)
		m.loft(ear+Vector3(.009*s,.045,.11),[[0.,.081,.039],[.152,.017,.014]],PINK,ear_rot,1.,8)
		m.oval(Vector3(.14*s,.923,.245),Vector3(.054,.027,.042),STEEL,Vector3(-.25,.445*s,.069*s))
		m.cord([Vector3(.083*s,.849,.327),Vector3(.119*s,.879,.327),
			Vector3(.157*s,.882,.312),Vector3(.201*s,.842,.293)],.019,INK)
		m.oval(Vector3(.203*s,.799,.304),Vector3(.047,.023,.018),PINK,Vector3(-.074,.559*s,0))
		m.cord([Vector3(0,.766,.342),Vector3(.034*s,.74,.342),Vector3(.073*s,.754,.34)],.012,INK)
		for i in 2:
			m.rod(Vector3(.197*s,.771-.032*i,.311),Vector3(.309*s,.792-.073*i,.219),.009,SHADOW)
	m.oval(Vector3(0,.789,.34),Vector3(.034,.023,.019),WINE)
	for i in [-1.,0.,1.]:
		m.oval(Vector3(i*.075,1.049,.061),Vector3(.023,.026,.097-.027*absf(i)),STEEL,Vector3(.29,0,i*.13))
	_glint(m,Vector3(.173,1.027,.145),.042,.056,GLEAM,Basis.from_euler(Vector3(.341,0,-.612)))

const NOZZLE = Vector3(0,.64,.682)

static func _hose(m:Clay) -> void:
	# A short brass-and-enamel wash gun, grip hose returning into the base.
	var p:=Vector3(0,.64,0)
	m.cord([Vector3(-.004,.218,-.339),Vector3(0,.089,-.439),
		Vector3(.116,.054,-.557),Vector3(.314,.054,-.431),Vector3(.369,.054,-.107),
		Vector3(.273,.054,.143),Vector3(.104,.054,.216),Vector3(-.118,.054,.226),
		Vector3(-.258,.054,.102),Vector3(-.291,.054,-.144),Vector3(-.214,.054,-.369),
		Vector3(-.071,.054,-.458)],.051,INK)
	m.box(Vector3(0,.356,-.239),Vector3(.174,.506,.173),INK,.049,Vector3(.361,0,0))
	m.loft(Vector3(0,.166,-.32),[[-.058,.105,.087],[.041,.105,.087]],GOLD,Vector3(.361,0,0))
	m.cord([Vector3(0,.572,.149),Vector3(0,.291,.064),Vector3(0,.265,-.161)],.033,PETROL)
	m.rod(Vector3(0,.519,-.095),Vector3(0,.342,-.052),.042,SUN,.026)
	m.loft(p,[[-.351,.069,.081],[-.322,.131,.106],[-.27,.143,.143],
		[.151,.128,.13],[.217,.09,.101]],RED,FACE,.66,12)
	m.box(Vector3(0,.782,-.141),Vector3(.11,.04,.221),WINE,.019)
	m.rod(p+Vector3(0,0,.151),p+Vector3(0,0,.523),.099,STEEL,.088,16)
	m.rod(p+Vector3(0,0,.456),p+Vector3(0,0,.634),.111,GOLD,.153,16)
	m.rod(p+Vector3(0,0,.625),NOZZLE,.161,SUN,.161,16)
	m.rod(NOZZLE,NOZZLE+Vector3(0,0,.005),.126,SHADOW,.126,16)
	m.rod(NOZZLE+Vector3(0,0,.005),NOZZLE+Vector3(0,0,.008),.053,INK)
	for z in [-.278,.124,.232,.464]:
		m.loop(p+Vector3(0,0,z),.144 if z<.2 else .105,.02,MILK if z<.2 else INK,FACE)
	for i in 4:
		m.loop(p+Vector3(0,0,.247+i*.055),.097,.017,TEAL,FACE)

static func _bunny(m:Clay) -> void:
	var glaze:=Color("d9f2ff")
	m.loft(Vector3.ZERO,[[.008,.267,.24],[.033,.311,.289],[.069,.292,.272],[.1,.257,.254]],INDIGO,Vector3.ZERO,1.,20)
	m.loop(Vector3(0,.051,0),.288,.017,SUN,Vector3.ZERO,20)
	m.oval(Vector3(0,.333,-.056),Vector3(.277,.302,.265),glaze,Vector3(.201,0,0),.96,16)
	m.oval(Vector3(0,.337,.052),Vector3(.223,.274,.208),WHITE)
	m.oval(Vector3(.178,.29,-.313),Vector3(.129,.14,.134),WHITE)
	for s in [-1.,1.]:
		m.oval(Vector3(.174*s,.197,.1),Vector3(.124,.136,.209),glaze,Vector3(0,.225*s,0))
		m.oval(Vector3(.139*s,.372,.214),Vector3(.079,.168,.082),WHITE,Vector3(-.436,0,-.343*s))
		# Cobalt flowers and dot gilding, embedded on the round haunches.
		var p:=Vector3(.255*s,.245,.199)
		var t:=Basis.from_euler(Vector3(-.401,.848*s,0))
		for i in 5:
			var a:=TAU*i/5.
			m.oval(p+t*Vector3(.058*cos(a),.058*sin(a),0),Vector3(.039,.03,.037),INDIGO,Vector3.ZERO,1.,8)
		m.oval(p+t.z*.036,Vector3.ONE*.028,SUN,Vector3.ZERO,1.,8)
	m.loop(Vector3(0,.495,.078),.197,.037,INDIGO)
	m.loop(Vector3(0,.486,.078),.219,.018,SUN)
	m.oval(Vector3(0,.667,.072),Vector3(.296,.251,.258),WHITE,Vector3(-.26,0,0),.924,16)
	for s in [-1.,1.]:
		var p:=Vector3(.111*s,.813,.024)
		var e:=Vector3(-.417 if s>0. else -.155,0,-.286*s)
		m.loft(p,[[0.,.084,.074],[.219,.103,.079],[.38,.062,.053],[.431,.018,.019]],glaze,e,1.,12)
		var t:=Basis.from_euler(e)
		var c:=p+t*Vector3(0,.241,.064)
		m.oval(c,Vector3(.082,.165,.031),GOLD,e,1.)
		m.oval(c+t.z*.016,Vector3(.068,.149,.022),INDIGO,e,1.)
		m.oval(c+t.z*.032,Vector3(.037,.116,.014),Color("709cea"),e,1.)
		var eye:=Vector3(.146*s,.724,.296)
		m.oval(eye,Vector3(.043,.055,.028),INK,Vector3(-.24,.563*s,0))
		m.oval(eye+Vector3(.003,.02,.026),Vector3.ONE*.013,GLEAM,Vector3.ZERO,1.,8)
		m.oval(Vector3(.195*s,.651,.272),Vector3(.045,.024,.019),PINK,Vector3(0,.671*s,0))
		m.oval(Vector3(.046*s,.635,.313),Vector3(.078,.054,.043),MILK)
		m.rod(Vector3(0,.637,.35),Vector3(.035*s,.62,.352),.009,WINE)
	m.oval(Vector3(0,.661,.351),Vector3(.033,.021,.013),PINK)
	_glint(m,Vector3(-.152,.864,.192),.038,.047,GLEAM,Basis.from_euler(Vector3(.485,0,.476)))

# Each pillow corner is a pinched extension of the same shell. The piping
# and woven stripes sample its surface so the seams never hang in midair.
static func _cloth(u:float,v:float,side:float) -> Vector3:
	var u2:=u*u
	var v2:=v*v
	var x:=u*(.483+.058*v2*v2)
	var z:=v*(.336+.054*u2*u2)
	var seam:=.208+.038*u2*v2+.016*u*v
	var rise:=.201*pow(maxf(0.,(1.-u2)*(1.-v2)),.526)
	var dip:=.017*exp(-11.*(u2+v2))
	return Vector3(x,seam+side*(rise-dip),z)

static func _pillow(m:Clay) -> void:
	var cloth:=Color("ecf6ff")
	var piped:=Color("668bde")
	var n:=16
	for i in n:
		var u:=float(i)*2./n-1.
		var r:=u+2./n
		for s in [-1.,1.]:
			m.rod(_cloth(u,s,0.),_cloth(r,s,0.),.014,piped,.014,6)
			m.rod(_cloth(s,u,0.),_cloth(s,r,0.),.014,piped,.014,6)
			for us in [.666,.753]:
				var lift:=Vector3.UP*.003
				var left:float=(us-.016)*s
				var right:float=(us+.016)*s
				m.face([_cloth(left,u,1.)+lift,_cloth(right,u,1.)+lift,
					_cloth(right,r,1.)+lift,_cloth(left,r,1.)+lift],
					piped if us<.7 else SILVER,Vector3.UP)
		for j in n:
			var v:=float(j)*2./n-1.
			var q:=v+2./n
			for side in [-1.,1.]:
				var a:=_cloth(u,v,side)
				var b:=_cloth(r,v,side)
				var c:=_cloth(r,q,side)
				var d:=_cloth(u,q,side)
				var normal:Vector3=(a-c).cross(d-b).normalized()*side
				m.face([a,b,c,d],cloth,normal)
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			var a:=_cloth(.762*x,.786*z,1.)
			var b:=_cloth(.989*x,.989*z,1.)
			m.rod(a,b,.008,SILVER,.014)
			m.oval(_cloth(x,z,0.),Vector3.ONE*.022,piped,Vector3.ZERO,1.,8)

# A single developed frame, flanked by two curling strips of sprocket holes.
# Its leaping silhouette echoes the dog on the track.
static func _film(m:Clay) -> void:
	var p:=Vector3(0,.184,0)
	var e:=Vector3(.374,0,0)
	var t:=Basis.from_euler(e)
	m.box(p,Vector3(1.05,.083,.773),INK,.029,e)
	m.box(p+t.y*.043,Vector3(.942,.023,.555),BRASS,.01,e)
	m.box(p+t.y*.058,Vector3(.886,.016,.509),BLUE,.007,e)
	for s in [-1.,1.]:
		for i in 9:
			m.box(p+t*Vector3((i-4)*.111,.046,.335*s),Vector3(.06,.018,.046),MILK,.008,e)
		m.box(p+t*Vector3(.49*s,.082,0),Vector3(.052,.106,.759),WINE,.014,e)
		m.box(p+t*Vector3(.491*s,.139,0),Vector3(.042,.019,.749),RED,.008,e)
	var wash:=Color("82efdee1")
	var h:=p+t.y*.08
	for a in [
		[Vector3(-.111,0,-.021),Vector3(-.26,0,.092),Vector3(-.365,0,.153)],
		[Vector3(-.126,0,.001),Vector3(-.183,0,.12),Vector3(-.267,0,.16)],
		[Vector3(.089,0,0),Vector3(.208,0,.081),Vector3(.332,0,.046)],
		[Vector3(.079,0,0),Vector3(.155,0,.107),Vector3(.269,0,.146)],
		[Vector3(-.118,0,-.024),Vector3(-.259,0,-.048),Vector3(-.355,0,-.122)]
	]:
		m.rod(h+t*a[0],h+t*a[1],.03,wash,.018)
		m.rod(h+t*a[1],h+t*a[2],.018,wash,.013)
	m.oval(h,Vector3(.163,.026,.06),wash,e)
	m.oval(h+t*Vector3(.069,.003,0),Vector3(.076,.031,.077),wash,e)
	m.rod(h+t*Vector3(.081,0,0),h+t*Vector3(.176,0,-.114),.055,wash,.036)
	m.oval(h+t*Vector3(.198,0,-.116),Vector3(.067,.031,.048),wash,e)
	m.rod(h+t*Vector3(.166,0,-.13),h+t*Vector3(.089,0,-.182),.029,wash,.006)
	m.rod(h+t*Vector3(.199,0,-.114),h+t*Vector3(.289,0,-.102),.048,wash,.021)
	m.rod(h+t*Vector3(.034,.032,.061),h+t*Vector3(-.009,.032,-.064),.014,INDIGO)
	m.oval(h+t*Vector3(.212,.036,-.126),Vector3(.014,.009,.014),INK,e,1.,8)

const LENS = Vector3(0,1.078,.874)

static func reel(front:bool) -> Vector3:
	return Vector3(0,1.674,.275 if front else -.319)

static func _camera(m:Clay,section:String) -> void:
	var enamel:=Color("174560")
	if section!="body":
		var p:=reel(section=="reel_f")
		m.rod(p-Vector3.RIGHT*.121,p+Vector3.RIGHT*.121,.274,INK,.274,24)
		for s in [-1.,1.]:
			var c:=p+Vector3(.142*s,0,0)
			m.rod(c-Vector3.RIGHT*.023*s,c+Vector3.RIGHT*.023*s,.286,STEEL,.286,24)
			m.loop(c,.268,.031,SILVER,SIDE,24)
			m.loop(c+Vector3.RIGHT*.022*s,.239,.011,INK,SIDE,24)
			for i in 5:
				var u:=TAU*i/5.
				var q:=c+Vector3(.023*s,.151*sin(u),.151*cos(u))
				m.rod(q,q+Vector3(.008*s,0,0),.068,INK,.068,12)
			m.rod(c+Vector3.RIGHT*.026*s,c+Vector3.RIGHT*.056*s,.065,GOLD,.05,12)
			m.rod(c+Vector3.RIGHT*.056*s,c+Vector3.RIGHT*.067*s,.028,BRASS)
		return
	m.box(Vector3(0,.311,-.048),Vector3(.854,.145,1.223),INK,.066)
	m.box(Vector3(0,.385,-.048),Vector3(.862,.064,1.197),RED,.023)
	for x in [-1.,1.]:
		for z in [-.456,.359]:
			var w:=Vector3(.423*x,.201,z)
			m.rod(w-Vector3.RIGHT*.068,w+Vector3.RIGHT*.068,.193,INK,.193,16)
			m.loop(w,.158,.046,INK,SIDE)
			m.rod(w+Vector3.RIGHT*.066*x,w+Vector3.RIGHT*.077*x,.128,STEEL,.116,12)
			m.rod(w+Vector3.RIGHT*.077*x,w+Vector3.RIGHT*.095*x,.061,SUN,.056,12)
		m.rod(Vector3(.371*x,.362,-.516),Vector3(.371*x,.932,-.797),.04,STEEL)
	m.rod(Vector3(-.421,.932,-.797),Vector3(.421,.932,-.797),.061,INK)
	m.rod(Vector3(0,.414,-.048),Vector3(0,.798,-.048),.115,STEEL,.099,12)
	m.rod(Vector3(0,.414,-.048),Vector3(0,.518,-.048),.229,INK,.164,12)
	m.rod(Vector3(0,.698,-.048),Vector3(0,.799,-.048),.189,GOLD,.221,12)
	m.box(Vector3(0,1.072,-.044),Vector3(.558,.63,.93),INK,.073)
	m.box(Vector3(0,1.087,-.045),Vector3(.594,.532,.812),enamel,.05)
	m.box(Vector3(0,1.345,-.019),Vector3(.469,.193,.67),INK,.051)
	for z in [-.381,.29]:
		m.box(Vector3(0,1.075,z),Vector3(.602,.631,.055),GOLD,.019)
		for x in [-1.,1.]:
			m.rod(Vector3(.189*x,1.374,z),Vector3(.136*x,1.674,z),.026,SHADOW)
	for x in [-1.,1.]:
		var p:=Vector3(.306*x,1.089,-.043)
		m.box(p,Vector3(.03,.321,.442),PETROL,.012)
		m.loop(p+Vector3(.021*x,0,0),.115,.018,GOLD,SIDE)
		m.rod(p,p+Vector3(.048*x,0,0),.083,INK,.079,12)
		m.rod(p+Vector3(.048*x,0,0),p+Vector3(.066*x,0,0),.044,RED)
	var c:=Vector3(0,LENS.y,0)
	m.loft(c,[[.363,.19,.19],[.449,.218,.218],[.573,.169,.169],
		[.641,.167,.167],[.8,.245,.245],[.87,.245,.245]],INK,FACE,1.,20)
	m.loop(c+Vector3(0,0,.479),.208,.024,STEEL,FACE,20)
	m.loop(c+Vector3(0,0,.612),.176,.022,GOLD,FACE,20)
	m.loop(LENS,.234,.019,GOLD,FACE,24)
	m.loop(LENS,.181,.021,SHADOW,FACE,20)
	m.oval(LENS,Vector3(.157,.157,.059),INDIGO,Vector3.ZERO,1.,16)
	m.oval(LENS+Vector3(0,0,.036),Vector3(.111,.107,.036),INK)
	m.oval(LENS+Vector3(-.062,.071,.048),Vector3(.067,.031,.019),ICE,Vector3(0,0,.592))
	m.oval(LENS+Vector3(.03,-.095,.048),Vector3.ONE*.02,GLEAM)

static func _plate(m:Clay) -> void:
	# Rolled oval rim, gilt open handles and polished silver facet bands.
	var p:=Vector3(0,.118,0)
	var e:=Vector3(.182,0,0)
	var t:=Basis.from_euler(e)
	m.loft(p,[[-.062,.434,.285],[-.037,.482,.343],[.047,.605,.437],[.086,.636,.454]],STEEL,e,1.,36)
	m.loft(p,[[.073,.63,.446],[.099,.633,.452],[.118,.574,.394]],SILVER,e,1.,36)
	m.loft(p,[[.117,.543,.381],[.132,.489,.333]],WHITE,e,1.,36)
	var c:=p+t.y*.133
	for i in 36:
		var a:=TAU*i/36.
		var b:=TAU*(i+1)/36.
		var q:=c+t*Vector3(.49*cos(a),0,.334*sin(a))
		var r:=c+t*Vector3(.49*cos(b),0,.334*sin(b))
		m.face([c,q,r],[SILVER,SILVER,WHITE,SILVER,STEEL,SILVER][(i%18)/3],t.y)
	m.oval(c,Vector3(.402,.021,.26),SILVER,e,1.,24)
	_arc(m,p+t.y*.116,.626,.448,.024,WHITE,0.,TAU,36,t)
	_arc(m,p+t.y*.129,.554,.38,.012,GOLD,0.,TAU,32,t)
	_arc(m,p+t.y*.132,.509,.34,.01,STEEL,0.,TAU,32,t)
	for s in [-1.,1.]:
		var handle:=[]
		for i in 9:
			var a:=(i-4)*PI/8.
			handle.append(p+t*Vector3(s*(.585+.183*cos(a)),.104+.061*cos(a),.176*sin(a)))
		m.cord(handle,.029,SUN)
		for z in [-.177,.177]:
			m.oval(p+t*Vector3(.58*s,.114,z),Vector3(.054,.042,.042),GOLD,e)
		for i in 13:
			var a:=(i-6)*.175
			m.oval(p+t*Vector3(.594*sin(a)*s,.123,.417*cos(a)*s),Vector3.ONE*.016,HONEY,Vector3.ZERO,1.,6)
	_glint(m,c+t*Vector3(-.23,.031,-.083),.077,.11,GLEAM,t)
	_glint(m,c+t*Vector3(.31,.031,.079),.05,.064,WHITE,t)

static func _linen(m:Clay) -> void:
	m.box(Vector3(0,.084,0),Vector3(1.023,.153,.684),SILVER,.063)
	m.box(Vector3(.019,.168,-.014),Vector3(1.014,.139,.692),WHITE,.059)
	m.box(Vector3(-.011,.258,0),Vector3(1.035,.13,.678),MILK,.054)
	for s in [-1.,1.]:
		m.box(Vector3(s*.393,.326,0),Vector3(.029,.009,.583),GOLD,.004)
		m.box(Vector3(s*.438,.326,0),Vector3(.032,.009,.583),WINE,.004)
	for i in 13:
		m.oval(Vector3((i-6)*.075,.227,.322),Vector3(.057,.073,.041),MILK,Vector3.ZERO,1.,8)
		m.oval(Vector3((i-6)*.075,.193,.362),Vector3.ONE*.014,SUN,Vector3.ZERO,1.,6)
	m.box(Vector3(0,.174,0),Vector3(.151,.341,.751),WINE,.037)
	m.box(Vector3(0,.178,0),Vector3(.077,.361,.763),RED,.023)
	for s in [-1.,1.]:
		m.oval(Vector3(s*.104,.403,.009),Vector3(.141,.059,.083),RED,Vector3(0,.193*s,.209*s))
		m.oval(Vector3(s*.127,.455,0),Vector3(.056,.018,.037),WINE,Vector3(0,.193*s,.209*s))
		m.box(Vector3(.071*s,.362,.139),Vector3(.089,.034,.211),WINE,.012,Vector3(0,.462*s,0))
	m.oval(Vector3(0,.419,0),Vector3(.069,.07,.079),SUN)

static func _ivory(m:Clay) -> void:
	var bone:=Color("fff4c6")
	var tan:=Color("dfad63")
	# A shallow tilt shows the sculpture from both sides when it changes
	# hands. The dark jade mount separates the bone from the ice beneath it.
	m.loft(Vector3.ZERO,[[.012,.562,.267],[.049,.647,.327],[.09,.633,.319],[.128,.599,.278]],INK,Vector3.ZERO,.61,20)
	m.loft(Vector3.ZERO,[[.071,.645,.328],[.091,.644,.317]],GOLD,Vector3.ZERO,.61,20)
	m.loft(Vector3.ZERO,[[.115,.609,.285],[.143,.586,.261]],PETROL,Vector3.ZERO,.61,20)
	var p:=Vector3(0,.336,0)
	var t:=Basis(Vector3.RIGHT,.375)
	var cross:=(t*Basis.from_euler(SIDE)).get_euler()
	for x in [-.331,.318]:
		m.rod(Vector3(x,.126,0),p+t*Vector3(x,0,0),.028,GOLD)
		m.oval(Vector3(x,.144,0),Vector3(.077,.025,.081),SUN)
	var prev:=p+t*Vector3(-.464,0,0)
	for i in 9:
		var u:=float(i)/8.
		var x:=-.414+.727*u
		var q:=p+t*Vector3(x,0,-.058*sin(PI*u))
		m.rod(prev,q,.034,bone,.048)
		m.oval(q,Vector3(.041,.051,.055),bone,t.get_euler(),1.,10)
		m.rod(q-t.x*.022,q-t.x*.009,.046,tan)
		if i>0 and i<8:
			var w:=.077+.172*sin(PI*u*.856)
			for s in [-1.,1.]:
				var b:=q+t*Vector3(-.053,.005,w*.561*s)
				var c:=q+t*Vector3(-.076,.026,w*s)
				m.rod(q,b,.032,bone,.025)
				m.oval(b,Vector3.ONE*.025,bone,Vector3.ZERO,1.,8)
				m.rod(b,c,.025,bone,.007)
		prev=q
	for s in [-1.,1.]:
		var tail:=p+t*Vector3(-.689,0,0)
		m.loft(tail,[[0.,.016,.019,0,.237*s],[.057,.033,.069,0,.163*s],
			[.116,.049,.094,0,.111*s],[.196,.054,.062,0,.028*s],[.258,.035,.036]],bone,cross,1.,10)
		for i in 2:
			var a:=tail+t*Vector3(.193,.053,.043*s)
			var b:=tail+t*Vector3(.041+.041*i,.037,(.178-.063*i)*s)
			m.rod(a,b,.009,tan,.003)
	var skull:=p+t*Vector3(.263,0,-.019)
	m.loft(skull,[[0.,.061,.133],[.069,.104,.193],[.192,.121,.168,0,-.013],
		[.32,.081,.093,0,-.013],[.407,.026,.029]],bone,cross,1.,16)
	m.rod(skull+t*Vector3(.147,0,.111),skull+t*Vector3(.355,0,.076),.046,bone,.023)
	m.rod(skull+t*Vector3(.236,.073,.076),skull+t*Vector3(.369,.031,.027),.014,BRASS,.01)
	var eye:=skull+t*Vector3(.184,.111,-.048)
	m.loop(eye,.069,.016,tan,t.get_euler())
	m.oval(eye,Vector3(.062,.016,.062),INK,t.get_euler(),1.)
	m.oval(eye+t*Vector3(-.021,.017,-.017),Vector3.ONE*.014,GLEAM,Vector3.ZERO,1.,8)
	m.cord([skull+t*Vector3(.086,.059,-.151),skull+t*Vector3(.052,.104,-.041),
		skull+t*Vector3(.08,.091,.085),skull+t*Vector3(.146,.049,.134)],.011,tan)
