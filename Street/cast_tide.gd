extends RefCounted
## Harbour props in metres, facing +Z. Hand-held objects keep a floor pivot.
## The duck boat uses the original tug's driver, rail and cargo anchors.
const Clay = preload("res://cast_mesh.gd")
const TYPES = ["shipbottle","ballast","postbag","duckboat","urchin","melon","duckling",
	"wicker","subkey","horseshoe","steelpan","moonball","oakbarrel"]
const PARTS = {
	"duckboat": ["body","wheel"],
	"duckling": ["body","head","foot_l","foot_r"],
	"wicker": ["body","nest_0","nest_1","nest_2","chick_0","chick_1","chick_2"],
}
const INK = Color("16162d")
const NAVY = Color("223864")
const SEA = Color("137b95")
const MINT = Color("19cfb0")
const SURF = Color("6be8ffdf")
const BLUE = Color("1d58ab")
const STEEL = Color("4b6283")
const PEWTER = Color("89acc5")
const ZINC = Color("c4e4f4")
const WHITE = Color("f8fcff")
const IVORY = Color("fff5cd")
const SPARK = Color("fffde7ba")
const LEMON = Color("ffda28")
const LIGHT = Color("fff080df")
const GOLD = Color("f99c21")
const ORANGE = Color("ff7420")
const RED = Color("ee3548")
const WINE = Color("9f1e3a")
const BRASS = Color("a15721")
const COCOA = Color("6d2c25")
const TAN = Color("df8c42")
const CREAM = Color("ffe7a1")
const FACE = Vector3(PI*.5,0,0)
const SIDE = Vector3(0,0,-PI*.5)

static func build(m:Clay,kind:String) -> void:
	if PARTS.has(kind):
		for section in PARTS[kind]:
			if kind!="wicker" or section=="body": part(m,kind,section)
		return
	match kind:
		"shipbottle": _bottle(m)
		"ballast": _weight(m)
		"postbag": _mail(m)
		"urchin": _urchin(m)
		"melon": _melon(m)
		"subkey": _key(m)
		"horseshoe": _magnet(m)
		"steelpan": _disc(m)
		"moonball": _moon(m)
		"oakbarrel": _barrel(m)

static func part(m:Clay,kind:String,section:String) -> void:
	match kind:
		"duckboat": _boat(m,section)
		"duckling": _duck(m,section)
		"wicker":
			if section=="body":
				_basket(m)
			elif section.begins_with("nest_"):
				var slot:Vector3=SLOTS[int(section.right(1))]
				var p:=Vector3(slot.x*.836,.307,slot.z*.674)
				m.oval(p,Vector3(.158,.166,.198),LEMON)
				m.oval(p+Vector3(0,-.029,.086),Vector3(.133,.107,.139),LIGHT)
				for s in [-1.,1.]:
					m.oval(p+Vector3(.131*s,.022,0),Vector3(.044,.059,.125),GOLD)
			else:
				var i:=int(section.right(1))
				_chick_head(m,SLOTS[i],i)

static func _star(m:Clay,p:Vector3,w:float,h:float,t:Basis,c:=SPARK) -> void:
	var pts:=[t.x*w,t.z*h,-t.x*w,-t.z*h]
	for i in 4:
		var a:Vector3=pts[i]
		var b:Vector3=pts[(i+1)%4]
		m.face([p,p+a,p+(a+b)*.22,p+b],c,t.y)

static func _arc(m:Clay,p:Vector3,x:Vector3,z:Vector3,a:float,b:float,r:float,c:Color,n:int) -> void:
	var last:=p+x*cos(a)+z*sin(a)
	for i in range(1,n+1):
		var u:=lerpf(a,b,float(i)/n)
		var v:=p+x*cos(u)+z*sin(u)
		m.rod(last,v,r,c,r,6)
		last=v

# A schooner on a carved wooden cradle. Reflected strips and bevels keep
# the static fallback legible even without the optional transparent skin.
const BOTTLE = Vector3(-.116,.405,0)

static func glass(m:Clay) -> void:
	m.loft(BOTTLE,[[-.489,.306,.306],[-.474,.334,.334],[-.41,.36,.36],
		[.397,.36,.36],[.468,.333,.333],[.527,.251,.251],[.574,.132,.132]],WHITE,SIDE,1.,28)

static func _bottle(m:Clay) -> void:
	var p:=BOTTLE
	var t:=Basis(Vector3.RIGHT,-1.126)
	var pane:=Color("57cbd1")
	var sea:=Color("1b6e9b")
	# Concentric glass shoulders narrow to a thick rolled throat and stopper.
	for s in [-1.,1.]:
		var seat:=p+Vector3(s*.319,0,0)
		m.box(Vector3(seat.x,.049,0),Vector3(.159,.088,.541),COCOA,.024)
		m.box(Vector3(seat.x,.093,0),Vector3(.149,.073,.476),TAN,.021)
		m.box(Vector3(seat.x,.078,0),Vector3(.161,.027,.527),GOLD,.009)
		m.loop(p+Vector3(s*.417,0,0),.339,.029,pane,SIDE,24)
		m.loop(p+Vector3(s*.42,0,0),.353,.012,SURF,SIDE,24)
	# A dark sea-glass lining behind the cream sails. Preserve the open
	# window on the viewing side and round the shoulder into the neck.
	var profile:=[[-.488,.31],[-.431,.36],[.406,.36],[.483,.321],[.568,.15],[.698,.14]]
	for j in profile.size()-1:
		var a:Array=profile[j]
		var b:Array=profile[j+1]
		for i in 14:
			var u:float=PI*i/14.
			var v:float=PI*(i+1)/14.
			var c:=t.y*cos(u)-t.z*sin(u)
			var d:=t.y*cos(v)-t.z*sin(v)
			var l:=p+Vector3(a[0],0,0)
			var r:=p+Vector3(b[0],0,0)
			var points:=[l+c*a[1],r+c*b[1],r+d*b[1],l+d*a[1]]
			var n:Vector3=(points[1]-points[0]).cross(points[2]-points[0]).normalized()
			m.face(points,sea if i>1 and i<12 else pane,n)
			m.face(points,pane,-n)
		for s in [-1.,1.]:
			m.rod(p+Vector3(a[0],0,0)+t.y*a[1]*s,p+Vector3(b[0],0,0)+t.y*b[1]*s,.021,SURF)
	m.loop(p+Vector3(-.476,0,0),.309,.034,pane,SIDE,24)
	m.loop(p+Vector3(-.49,0,0),.28,.011,SURF,SIDE,24)
	m.loft(p,[[.551,.168,.168],[.584,.127,.127],[.699,.127,.127]],pane,SIDE,1.,16)
	m.loop(p+Vector3(.694,0,0),.127,.036,SURF,SIDE,16)
	m.loft(p,[[.688,.099,.099],[.821,.119,.119]],TAN,SIDE,1.,12)
	m.rod(p+Vector3(.818,0,0),p+Vector3(.834,0,0),.119,BRASS,.113,12)
	m.loop(p+Vector3(.586,0,0),.145,.028,RED,SIDE)
	m.loop(p+Vector3(.624,0,0),.133,.013,LEMON,SIDE)
	# Model sits broadside, with a copper keel, mast and two bellied sails.
	var e:=t.get_euler()
	m.loft(p,[[-.325,.237,.061],[-.272,.346,.115],[-.226,.386,.137]],MINT,e,.6,16)
	m.loft(p,[[-.243,.211,.088],[-.179,.291,.112],[-.105,.36,.128]],COCOA,e,.74,14)
	m.loft(p,[[-.161,.314,.116],[-.115,.364,.136]],RED,e,.72,14)
	m.rod(p+t*Vector3(-.352,-.101,.09),p+t*Vector3(.34,-.101,.09),.016,LEMON)
	for i in 5:
		var eye:=p+t*Vector3(.089*(i-2),-.177,.11)
		m.oval(eye,Vector3(.022,.022,.016),IVORY,e,1.,8)
	m.rod(p+t*Vector3(-.058,-.14,0),p+t*Vector3(-.058,.274,0),.019,BRASS,.014)
	for s in [-1.,1.]:
		var start:=p+t*Vector3(-.056+s*.028,-.073,0)
		var end:=p+t*Vector3(-.058+s*.028,.223 if s<0. else .166,0)
		var clew:=start+t*Vector3((.229 if s<0. else .332)*s,.018,.015)
		var swell:=start.lerp(end,.369).lerp(clew,.314)+t.z*.06
		m.face([start,end,swell],WHITE,t.z)
		m.face([clew,start,swell],CREAM,t.z)
		m.face([end,clew,swell],IVORY,t.z)
	m.face([p+t*Vector3(-.061,.29,0),p+t*Vector3(.13,.243,0),p+t*Vector3(-.061,.212,0)],RED,t.z)
	# A few uninterrupted glints on the near glass imply the missing wall.
	m.rod(p+t*Vector3(-.324,.288,.214),p+t*Vector3(-.136,.29,.216),.012,SPARK,.009)
	m.rod(p+t*Vector3(.102,-.28,.211),p+t*Vector3(.352,-.277,.21),.008,SURF,.012)
	_star(m,p+t*Vector3(-.314,.195,.298),.04,.061,t*Basis.from_euler(FACE))

static func _weight(m:Clay) -> void:
	m.loft(Vector3.ZERO,[[.009,.339,.339],[.048,.413,.413],[.131,.414,.414],
		[.592,.31,.31],[.64,.283,.283]],BRASS,Vector3.ZERO,1.,24)
	m.loft(Vector3.ZERO,[[.076,.416,.416],[.135,.421,.421],[.571,.325,.325],
		[.617,.309,.309],[.641,.276,.276]],GOLD,Vector3.ZERO,1.,24)
	m.loop(Vector3(0,.14,0),.411,.017,LEMON,Vector3.ZERO,24)
	m.loop(Vector3(0,.579,0),.318,.021,LEMON,Vector3.ZERO,24)
	m.loop(Vector3(0,.636,0),.231,.017,BRASS)
	m.rod(Vector3(0,.624,0),Vector3(0,.761,0),.112,BRASS,.088,16)
	m.loft(Vector3.ZERO,[[.714,.125,.125],[.752,.178,.178],[.839,.179,.179],[.871,.131,.131]],LEMON,Vector3.ZERO,1.,16)
	m.loop(Vector3(0,.788,0),.172,.014,GOLD)
	m.oval(Vector3(0,.864,0),Vector3(.097,.016,.097),LIGHT)
	# A tiny embossed anchor marks the brass harbour weights.
	var p:=Vector3(0,.361,.376)
	var t:=Basis(Vector3.RIGHT,-.216)
	m.loop(p+t.y*.106,.041,.016,COCOA,Vector3(1.355,0,0))
	m.rod(p+t.y*.077,p-t.y*.111,.021,COCOA)
	m.rod(p+t*Vector3(-.077,.038,0),p+t*Vector3(.077,.038,0),.015,COCOA)
	for s in [-1.,1.]:
		m.rod(p-t.y*.111,p+t*Vector3(s*.124,-.044,-.016),.024,COCOA,.017)
		m.rod(p+t*Vector3(s*.119,-.053,-.016),p+t*Vector3(s*.122,-.004,-.015),.032,COCOA,.003)

static func _mail(m:Clay) -> void:
	# A rolled waterproof canvas sack with a broad envelope applique.
	var canvas:=Color("1d63cf")
	m.loft(Vector3.ZERO,[[.01,.35,.201],[.067,.425,.259],[.204,.48,.292],
		[.492,.453,.277],[.688,.394,.233],[.744,.368,.181]],canvas,Vector3.ZERO,.67,18)
	m.loft(Vector3.ZERO,[[.011,.352,.2],[.066,.434,.266],[.162,.473,.294]],NAVY,Vector3.ZERO,.67,18)
	m.box(Vector3(0,.723,-.015),Vector3(.839,.193,.356),LEMON,.075)
	m.rod(Vector3(-.448,.776,.017),Vector3(.448,.776,.017),.094,ORANGE,.094,16)
	for s in [-1.,1.]:
		m.cord([Vector3(.31*s,.092,.238),Vector3(.35*s,.281,.233),Vector3(.322*s,.547,.221),
			Vector3(.279*s,.79,.137),Vector3(.279*s,.869,.013),Vector3(.279*s,.788,-.155),
			Vector3(.323*s,.556,-.23),Vector3(.31*s,.196,-.243)],.034,INK)
		m.box(Vector3(.311*s,.582,.244),Vector3(.124,.132,.054),INK,.02,Vector3(-.234,0,0))
		m.box(Vector3(.311*s,.591,.272),Vector3(.084,.056,.028),GOLD,.011,Vector3(-.234,0,0))
	m.cord([Vector3(-.143,.789,-.05),Vector3(-.131,.96,-.039),
		Vector3(.131,.96,-.039),Vector3(.143,.789,-.05)],.039,INK)
	var p:=Vector3(0,.411,.291)
	var t:=Basis(Vector3.RIGHT,-.196)
	m.box(p,Vector3(.521,.326,.046),NAVY,.02,t.get_euler())
	m.box(p+t.z*.021,Vector3(.458,.273,.045),WHITE,.016,t.get_euler())
	for s in [-1.,1.]:
		m.rod(p+t*Vector3(.207*s,.106,.047),p+t*Vector3(0,-.023,.047),.015,BLUE)
		m.rod(p+t*Vector3(.206*s,-.105,.047),p+t*Vector3(.083*s,.009,.047),.011,PEWTER)
	m.oval(p+t*Vector3(0,-.009,.052),Vector3(.056,.056,.017),RED,t.get_euler(),1.)
	m.box(Vector3(0,.397,-.282),Vector3(.43,.251,.034),NAVY,.016)
	m.box(Vector3(0,.397,-.304),Vector3(.387,.21,.026),ZINC,.012)
	for s in [-1.,1.]:
		m.rod(Vector3(.167*s,.478,-.319),Vector3(0,.382,-.319),.013,BLUE)
	m.oval(Vector3(0,.379,-.32),Vector3(.047,.047,.015),RED)

# The full-size bow and the ducklings share a family resemblance.
const WHEEL = Vector3(0,.353,.019)
const WHEEL_RADIUS = .343
const HEAD = Vector3(0,.431,.12)
const SLOTS = [Vector3(-.336,.622,.063),Vector3(.0,.669,-.073),Vector3(.336,.606,.065)]

static func _bill(m:Clay,p:Vector3,scale:float) -> void:
	m.oval(p+Vector3(0,-.05,.169)*scale,Vector3(.125,.042,.114)*scale,ORANGE)
	m.oval(p+Vector3(0,-.038,.184)*scale,Vector3(.117,.015,.102)*scale,COCOA)
	m.oval(p+Vector3(0,-.019,.182)*scale,Vector3(.128,.037,.112)*scale,ORANGE)
	for s in [-1.,1.]:
		m.oval(p+Vector3(s*.064,.012,.198)*scale,Vector3(.013,.007,.018)*scale,BRASS,Vector3.ZERO,1.,8)

static func _duck_eyes(m:Clay,p:Vector3,scale:float) -> void:
	for s in [-1.,1.]:
		var e:=Vector3(-.172,.587*s,0)
		var eye:=p+Vector3(.108*s,.027,.131)*scale
		m.oval(eye,Vector3(.04,.05,.032)*scale,INK,e,1.)
		m.oval(eye+Vector3(.009*s,.018,.025)*scale,Vector3.ONE*.014*scale,SPARK,Vector3.ZERO,1.,8)
		m.oval(p+Vector3(.145*s,-.029,.101)*scale,Vector3(.032,.017,.016)*scale,Color("ff8f50"),e,1.,8)

static func _boat(m:Clay,section:String) -> void:
	if section=="wheel":
		for s in [-1.,1.]:
			var p:=WHEEL+Vector3(.785*s,0,0)
			m.rod(p-Vector3.RIGHT*.123,p+Vector3.RIGHT*.123,.118,NAVY,.118,16)
			m.loop(p,.257,.029,INK,SIDE,24)
			m.loop(p+Vector3(.093*s,0,0),.251,.021,ORANGE,SIDE,24)
			for i in 8:
				var u:=TAU*i/8.
				var ray:=Vector3(0,cos(u),sin(u))
				m.rod(p+ray*.061,p+ray*.309,.029,RED)
				m.box(p+ray*.289,Vector3(.223,.108,.097),RED,.021,Vector3(u,0,0))
				m.box(p+ray*.326,Vector3(.229,.037,.098),IVORY,.013,Vector3(u,0,0))
			m.rod(p+Vector3(.123*s,0,0),p+Vector3(.143*s,0,0),.091,LEMON,.073,12)
			m.rod(p+Vector3(.143*s,0,0),p+Vector3(.155*s,0,0),.036,BRASS)
		return
	# The stern cargo floor stays at .5 m. The raised gunwale and wheel
	# match the tug's seated grip points, including its hanging passengers.
	m.loft(Vector3.ZERO,[[.027,.44,.782],[.096,.571,.934],[.333,.696,1.102],
		[.463,.736,1.178],[.501,.721,1.173]],GOLD,Vector3.ZERO,.57,24)
	m.loft(Vector3.ZERO,[[.309,.701,1.112],[.371,.717,1.143]],RED,Vector3.ZERO,.57,24)
	m.box(Vector3(0,.46,-.51),Vector3(1.151,.09,1.065),SEA,.034)
	m.box(Vector3(0,.597,.216),Vector3(.931,.188,.522),MINT,.071)
	m.box(Vector3(0,.657,-.137),Vector3(1.146,.402,.142),SEA,.056,Vector3(-.111,0,0))
	m.box(Vector3(0,.628,-1.064),Vector3(1.284,.35,.196),LEMON,.073)
	m.box(Vector3(0,.816,-1.067),Vector3(1.257,.067,.176),IVORY,.029)
	for s in [-1.,1.]:
		m.box(Vector3(s*.657,.603,-.037),Vector3(.183,.471,1.987),LEMON,.079)
		m.box(Vector3(s*.662,.846,-.035),Vector3(.174,.071,1.987),IVORY,.032)
		m.box(Vector3(s*.748,.574,-.042),Vector3(.03,.08,1.871),ORANGE,.011)
		m.oval(Vector3(s*.529,.627,.852),Vector3(.193,.193,.268),LEMON)
		var p:=Vector3(s*.783,.359,.02)
		_arc(m,p,Vector3.UP*.416,Vector3.BACK*.419,-1.177,1.177,.046,SEA,12)
		for z in [-.723,.71]:
			m.oval(Vector3(s*.712,.568,z),Vector3(.09,.078,.171),IVORY)
			m.oval(Vector3(s*.746,.61,z-.059),Vector3(.064,.068,.107),WHITE)
		m.box(Vector3(s*.453,.613,-1.162),Vector3(.224,.101,.061),RED,.027)
	m.loop(Vector3(0,.879,.603),.203,.034,NAVY,Vector3(1.033,0,0))
	m.rod(Vector3(0,.89,.594),Vector3(0,.646,.788),.061,STEEL)
	m.rod(Vector3(-.195,.878,.601),Vector3(.195,.878,.601),.021,GOLD)
	m.oval(Vector3(0,.896,.581),Vector3.ONE*.052,RED)
	# A brass-trimmed sailor cap on a toy-duck prow.
	m.oval(Vector3(0,.665,.887),Vector3(.537,.261,.339),LEMON)
	var head:=Vector3(0,.856,.989)
	m.oval(head,Vector3(.316,.281,.269),LEMON,Vector3.ZERO,.899,16)
	_duck_eyes(m,head,1.701)
	_bill(m,head,1.423)
	var cap:=Vector3(.036,1.081,1.013)
	var e:=Vector3(.105,0,-.188)
	var t:=Basis.from_euler(e)
	m.loft(cap,[[-.043,.171,.151],[.056,.165,.136]],NAVY,e,1.,16)
	m.loop(cap+t.y*.036,.157,.013,GOLD,e,16)
	m.loft(cap,[[.043,.191,.156],[.078,.202,.169],[.119,.149,.126],[.131,.057,.049]],WHITE,e,1.,16)
	m.oval(cap+t.y*.142,Vector3(.049,.029,.043),RED,e)

static func toe(side:float) -> Vector3:
	return Vector3(.097*side,.099,.018)

static func _chick_head(m:Clay,p:Vector3,index:int) -> void:
	m.oval(p-Vector3(0,.137,.035),Vector3(.131,.129,.123),LEMON)
	m.oval(p,Vector3(.184,.173,.173),LEMON,Vector3.ZERO,.905,14)
	_duck_eyes(m,p,1.)
	_bill(m,p,1.)
	for i in (2 if index==1 else 1):
		var e:=Vector3(-.566-.177*i,0,.293*(index-1))
		m.oval(p+Vector3(-.025*(index-1)-.032*i,.153,-.055-.036*i),Vector3(.052,.077,.039),LEMON,e)

static func _duck(m:Clay,section:String) -> void:
	match section:
		"body":
			m.oval(Vector3(0,.211,-.041),Vector3(.204,.168,.248),LEMON)
			m.oval(Vector3(0,.176,.039),Vector3(.177,.116,.194),LIGHT)
			m.loft(Vector3(0,.217,-.164),[[0.,.139,.083],[.118,.084,.063],[.19,.029,.024]],LEMON,Vector3(-1.094,0,0))
			for s in [-1.,1.]:
				m.oval(Vector3(.176*s,.233,-.049),Vector3(.064,.092,.159),GOLD,Vector3(.163,0,0))
				m.oval(Vector3(.197*s,.254,-.045),Vector3(.053,.071,.144),LIGHT,Vector3(.163,0,0))
		"head": _chick_head(m,HEAD,1)
		_:
			var s:=-1. if section=="foot_l" else 1.
			var p:=toe(s)
			m.rod(p,p-Vector3.UP*.072,.027,ORANGE)
			m.oval(p+Vector3(0,-.066,.032),Vector3(.073,.031,.104),ORANGE,Vector3(0,.159*s,0),.747,10)

static func _basket(m:Clay) -> void:
	var reed:=Color("db7c34")
	var straw:=Color("ffc069")
	var lining:=Color("7c4228")
	m.loft(Vector3.ZERO,[[.009,.433,.272],[.036,.479,.308],[.147,.498,.324]],lining,Vector3.ZERO,.84,24)
	# Interlaced stakes and narrow, raised willow courses leave a hollow
	# opening. The rolled edge sits below each chick's bill.
	for i in 24:
		var u:=TAU*i/24.
		var x:=signf(cos(u))*pow(absf(cos(u)),.828)
		var z:=signf(sin(u))*pow(absf(sin(u)),.828)
		var a:=Vector3(.463*x,.044,.293*z)
		var b:=Vector3(.577*x,.426,.382*z)
		m.rod(a,b,.024,BRASS,.022,6)
		for j in 5:
			var v:=float(j)/5.
			var q:Vector3=a.lerp(b,v)
			var r:Vector3=a.lerp(b,v+.204)
			var shift:=(.017 if (i+j)%2==0 else -.019)
			m.rod(q+Vector3(x,0,z)*shift,r+Vector3(x,0,z)*shift,.024,straw,.024,6)
		for j in 6:
			var v:=float(j)/5.
			var q:Vector3=a.lerp(b,v)
			var angle:=u+TAU/24.
			var c:=Vector3(signf(cos(angle))*pow(absf(cos(angle)),.828),0,
				signf(sin(angle))*pow(absf(sin(angle)),.828))
			var r:=Vector3(lerpf(.463,.577,v)*c.x,q.y,lerpf(.293,.382,v)*c.z)
			m.rod(q,r,.042 if j in [0,5] else .037,straw if j%2 else reed,-1.,8)
	# A padded liner keeps the background behind the three heads dark.
	m.oval(Vector3(0,.143,0),Vector3(.466,.054,.283),SEA,Vector3.ZERO,.714,18)
	# The same checkered red kerchief is sewn into the tailgate pocket.
	m.box(Vector3(-.265,.397,.299),Vector3(.342,.057,.203),IVORY,.021)
	m.box(Vector3(-.265,.277,.378),Vector3(.342,.268,.036),RED,.018,Vector3(.107,0.,0.))
	for i in 3:
		m.box(Vector3(-.374+.107*i,.277,.399),Vector3(.04,.259,.021),IVORY,.008,Vector3(.107,0.,0.))
		m.box(Vector3(-.265,.17+.1*i,.394+.011*i),Vector3(.34,.04,.016),IVORY,.008,Vector3(.107,0.,0.))
	var center:=Vector3(0,.414,-.191)
	_arc(m,center,Vector3.RIGHT*.551,Vector3.UP*.506,0.,PI,.035,BRASS,20)
	_arc(m,center,Vector3.RIGHT*.546,Vector3.UP*.486,0.,PI,.023,straw,20)
	m.rod(Vector3(-.141,.915,-.191),Vector3(.141,.915,-.191),.046,COCOA)
	for s in [-1.,1.]:
		m.oval(Vector3(.533*s,.436,-.19),Vector3(.057,.071,.069),RED)
	m.box(Vector3(0,.349,.382),Vector3(.187,.096,.058),SEA,.028)
	m.oval(Vector3(0,.35,.414),Vector3(.042,.034,.017),LEMON)

# The sun urchin has a chased bronze test and five radial rows of warm
# gold tips. Alternate rings are staggered to leave gaps in silhouette.
const URCHIN_CENTER = Vector3(0,.445,0)

static func _urchin(m:Clay) -> void:
	var p:=URCHIN_CENTER
	m.oval(p,Vector3(.277,.246,.277),Color("823653"),Vector3.ZERO,1.,16)
	var rows:=[[-1.198,6],[-.807,10],[-.394,14],[.035,17],[.479,13],[.958,8]]
	for i in rows.size():
		var angle:float=rows[i][0]
		var count:int=rows[i][1]
		for j in count:
			var a:=TAU*j/count+.246*i
			var normal:=Vector3(cos(a)*cos(angle),sin(angle),sin(a)*cos(angle))
			var length:=.426+.038*sin(j*5.3+i*.45)
			var out:=normal*length
			var c:=LEMON if (i+j)%3 else GOLD
			m.rod(p+normal*.218,p+normal*.284,.069,BRASS,.048,6)
			m.rod(p+normal*.261,p+out,.058,c,.012,7)
			m.rod(p+out*.931,p+out*1.021,.02,LIGHT,.006,6)
	m.loop(p+Vector3.UP*.236,.101,.024,LEMON)
	for i in 5:
		var u:=TAU*i/5.
		var a:=Vector3(cos(u),0,sin(u))
		m.oval(p+a*.07+Vector3.UP*.266,Vector3(.056,.037,.039),GOLD,Vector3(0,-u,0),1.,8)
	m.oval(p+Vector3.UP*.289,Vector3(.047,.047,.047),LIGHT)
	_star(m,p+Vector3(-.193,.33,.096),.039,.069,Basis(Vector3.RIGHT,.587))

const MELON_CENTER = Vector3(0,.369,0)
static func _melon(m:Clay) -> void:
	var p:=MELON_CENTER
	var e:=Vector3(.309,0,0)
	var t:=Basis.from_euler(e)
	var green:=Color("13775c")
	var stripe:=Color("6fbb44")
	var red:=Color("fa3849")
	m.loft(p,[[-.364,.066,.066],[-.317,.192,.192],[-.237,.281,.281],
		[-.112,.351,.351],[-.025,.369,.369],[.011,.371,.371]],green,e,1.,24)
	for i in 10:
		var u:=TAU*i/10.
		var last:=[]
		for row in [[-.361,.081,.082],[-.318,.201,.106],[-.237,.286,.073],[-.116,.356,.122],[-.023,.373,.092],[.004,.373,.102]]:
			var q:=[]
			for s in [-1.,1.]:
				var v:float=u+s*row[2]+.074*sin(row[0]*11.)
				q.append(p+t*Vector3(row[1]*cos(v),row[0],row[1]*sin(v)))
			if not last.is_empty():
				m.face([q[0],q[1],last[1],last[0]],stripe,t*Vector3(cos(u),row[0]/.371,sin(u)).normalized())
			last=q
	m.loft(p,[[.007,.352,.352],[.019,.345,.345]],IVORY,e,1.,24)
	m.loft(p,[[.018,.303,.303],[.027,.289,.289]],Color("ff8880"),e,1.,24)
	m.oval(p+t.y*.029,Vector3(.277,.018,.277),red,e,1.,24)
	for i in 11:
		var u:=TAU*i/11.
		var r:=.181+.024*sin(u*3.)
		var q:=p+t*Vector3(cos(u)*r,.044,sin(u)*r)
		m.oval(q,Vector3(.032,.009,.015),INK,(t*Basis(Vector3.UP,-u)).get_euler(),1.,8)
	_arc(m,p+t.y*.049,t.x*.121,t.z*.121,3.38,4.758,.009,Color("ff957d"),6)

static func _key(m:Clay) -> void:
	var p:=Vector3(-.358,.157,0)
	var e:=Vector3(.329,0,0)
	var t:=Basis.from_euler(e)
	m.loop(p,.232,.068,BRASS,e,24)
	m.loop(p+t.y*.024,.235,.061,GOLD,e,24)
	m.loop(p+t.y*.073,.234,.022,LIGHT,e,24)
	for i in 6:
		var a:=TAU*i/6.
		var n:=t*Vector3(cos(a),0,sin(a))
		m.rod(p+n*.069,p+n*.198,.019,GOLD)
		m.oval(p+n*.231+t.y*.084,Vector3.ONE*.024,BRASS,Vector3.ZERO,1.,8)
	m.rod(p-t.y*.062,p+t.y*.076,.099,GOLD,.088,12)
	m.oval(p+t.y*.068,Vector3(.069,.041,.069),SEA,e)
	m.oval(p+t.y*.094,Vector3(.039,.018,.039),SURF,e)
	var axis:=Vector3(0,.157,0)
	m.rod(axis-Vector3.RIGHT*.161,axis+Vector3.RIGHT*.607,.085,GOLD,.085,12)
	m.rod(axis+t.y*.067-Vector3.RIGHT*.116,axis+t.y*.067+Vector3.RIGHT*.574,.021,LEMON)
	for x in [-.044,.07,.357,.587]:
		m.loop(axis+Vector3.RIGHT*x,.084,.026,BRASS if x<.06 else LEMON,SIDE,16)
	m.rod(axis+Vector3.RIGHT*.009,axis+Vector3.RIGHT*.061,.113,RED,.113,12)
	for i in 2:
		var l:=.261 if i else .209
		m.box(axis+t*Vector3(.42+.132*i,0,l*.521),Vector3(.112,.136,l),GOLD,.021,e)
		m.box(axis+t*Vector3(.42+.132*i,.04,l*.945),Vector3(.111,.059,.065),LEMON,.017,e)
	_star(m,p+t*Vector3(-.137,.103,-.184),.036,.057,t)

# The open ends of the U lie across the local +Z axis.
const POLES = Vector3(0,.124,.476)

static func _magnet(m:Clay) -> void:
	var p:=Vector3(0,.124,-.129)
	var profile:=[Vector2(.169,-.076),Vector2(.196,-.109),Vector2(.336,-.109),
		Vector2(.369,-.076),Vector2(.369,.073),Vector2(.336,.108),Vector2(.196,.108),Vector2(.169,.073)]
	var prev:=[]
	for i in 17:
		var u:=PI+PI*i/16.
		var n:=Vector3(cos(u),0,sin(u))
		var ring:=[]
		for v in profile:
			ring.append(p+n*v.x+Vector3.UP*v.y)
		if i>0:
			for j in profile.size():
				var k:=(j+1)%profile.size()
				var d:Vector2=profile[k]-profile[j]
				var normal:Vector3=(n*d.y-Vector3.UP*d.x).normalized()
				m.face([prev[j],prev[k],ring[k],ring[j]],WINE if j in [0,1,7] else RED,normal)
		prev=ring
	for s in [-1.,1.]:
		m.box(Vector3(.269*s,.124,.082),Vector3(.201,.217,.49),RED,.031)
		m.box(Vector3(.269*s,.124,.278),Vector3(.207,.223,.063),WINE,.017)
		m.box(Vector3(.269*s,.124,.38),Vector3(.213,.224,.192),PEWTER,.029)
		m.box(Vector3(.269*s,.124,.422),Vector3(.218,.231,.109),WHITE,.018)
		m.box(Vector3(.269*s,.234,.042),Vector3(.084,.018,.159),WINE,.008)
		m.box(Vector3(.269*s,.239,.109),Vector3(.089,.016,.036),IVORY,.008)
	_arc(m,p+Vector3.UP*.109,Vector3.RIGHT*.317,Vector3.BACK*.317,3.57,4.844,.009,Color("ff9390"),9)

static func _disc(m:Clay) -> void:
	m.loft(Vector3.ZERO,[[.005,.369,.369],[.037,.439,.439],[.137,.439,.439],
		[.172,.402,.402]],STEEL,Vector3.ZERO,1.,28)
	m.loop(Vector3(0,.075,0),.435,.017,INK,Vector3.ZERO,28)
	m.loop(Vector3(0,.14,0),.419,.024,ZINC,Vector3.ZERO,28)
	m.loft(Vector3.ZERO,[[.158,.386,.386],[.181,.364,.364]],PEWTER,Vector3.ZERO,1.,28)
	m.loop(Vector3(0,.18,0),.296,.016,STEEL,Vector3.ZERO,24)
	m.loop(Vector3(0,.185,0),.134,.026,ZINC)
	m.rod(Vector3(0,.179,0),Vector3(0,.184,0),.124,INK,.124,16)
	for i in 4:
		var u:=TAU*(i+.5)/4.
		var p:=Vector3(.213*cos(u),.187,.213*sin(u))
		m.oval(p,Vector3(.041,.013,.041),NAVY,Vector3.ZERO,1.,8)
		m.rod(p,p+Vector3.UP*.014,.028,ZINC,.027,6)
	_arc(m,Vector3.UP*.191,Vector3.RIGHT*.348,Vector3.BACK*.348,3.62,4.787,.009,SPARK,7)

const MOON_CENTER = Vector3(0,.446,0)
const MOON_RING = Vector3(.678,.19,-.378)
const LUNAR_RADIUS = .442

static func _moon(m:Clay) -> void:
	var p:=MOON_CENTER
	var high:=Color("fff8cee9")
	var rock:=Color("a5add5")
	m.oval(p,Vector3.ONE*LUNAR_RADIUS,high,Vector3.ZERO,1.,32)
	# Small elevated crater lips have a darker floor and a sunlit inner arc.
	# Each one's local tangent is aligned to the actual lunar surface.
	for crater in [
		[-.46,.82,.37,.106],[.38,.971,.1,.067],[-.09,.35,.91,.076],
		[.581,.51,.584,.116],[.823,.631,-.36,.052],[-.79,.496,-.36,.066],
		[-.304,.282,.876,.026],[-.286,.123,.994,.032],[.737,.091,.732,.034],
		[-.849,.081,.574,.056],[.15,.74,-.699,.09],[.36,.54,-.733,.038],
		[-.062,.956,.291,.031],[.512,-.457,.681,.062],[-.626,-.467,-.613,.08]
	]:
		var n:=Vector3(crater[0],crater[1],crater[2]).normalized()
		var r:float=crater[3]
		var t:=Basis(Quaternion(Vector3.UP,n))
		var c:=p+n*sqrt(LUNAR_RADIUS*LUNAR_RADIUS-r*r)
		m.oval(p+n*(LUNAR_RADIUS-.01),Vector3(r,.017,r),rock,t.get_euler(),1.,12)
		m.loop(c+n*.012,r,.012 if r>.05 else .007,CREAM,t.get_euler(),12)
		if r>.05:
			_arc(m,c+n*.02,t.x*r,t.z*r,.531,2.92,.009,IVORY,6)
	# A meridian hoop and polar bosses give the moon its globe silhouette.
	var t:=Basis.from_euler(MOON_RING)
	m.loop(p,.507,.029,BRASS,MOON_RING,36)
	m.loop(p+t.y*.016,.508,.018,LEMON,MOON_RING,36)
	for s in [-1.,1.]:
		var n:Vector3=t.x*s
		m.rod(p+n*.417,p+n*.519,.048,GOLD,.031)
		m.oval(p+n*.529,Vector3.ONE*.049,LEMON)
	for j in 12:
		var u:=j*TAU/12.
		var n:=t*Vector3(cos(u),0,sin(u))
		m.rod(p+n*.484+t.y*.024,p+n*.524+t.y*.024,.008,BRASS)
	_star(m,p+t*Vector3(.167,.451,-.056),.041,.066,t)

static func _barrel(m:Clay) -> void:
	# Individual oak staves taper toward two inset heads.
	var tones:=[Color("b25828"),Color("c86d31"),Color("e88f48"),Color("cf6c35")]
	var profile:=[[.012,.345],[.107,.386],[.299,.423],[.468,.435],
		[.65,.421],[.809,.39],[.919,.358]]
	m.loft(Vector3.ZERO,profile.map(func(r):return [r[0],r[1]-.016,r[1]-.016]),COCOA,Vector3.ZERO,1.,16)
	for i in 16:
		var u:=TAU*i/16.+.007
		var v:=TAU*(i+1)/16.-.007
		var a:=Vector3(cos(u),0,sin(u))
		var b:=Vector3(cos(v),0,sin(v))
		for j in profile.size()-1:
			var f:Array=profile[j]
			var g:Array=profile[j+1]
			var l:Vector3=a*f[1]+Vector3.UP*f[0]
			var r:Vector3=b*f[1]+Vector3.UP*f[0]
			var h:Vector3=a*g[1]+Vector3.UP*g[0]
			var k:Vector3=b*g[1]+Vector3.UP*g[0]
			m.face([l,r,k,h],tones[i%4],(h-l).cross(r-l).normalized())
	for band in [[.092,.393],[.466,.441],[.839,.389]]:
		var pos:=Vector3(0,band[0],0)
		var rad:float=band[1]
		m.loft(pos,[[-.049,rad,rad],[-.036,rad+.013,rad+.013],[.036,rad+.013,rad+.013],
			[.05,rad,rad]],STEEL,Vector3.ZERO,1.,16)
		m.loop(pos+Vector3.UP*.042,rad,.009,PEWTER,Vector3.ZERO,16)
		for j in 8:
			var u:=TAU*j/8.
			m.oval(pos+Vector3(cos(u),0,sin(u))*(rad+.011),Vector3.ONE*.021,ZINC,Vector3.ZERO,1.,8)
	m.loop(Vector3(0,.912,0),.331,.031,BRASS,Vector3.ZERO,16)
	m.rod(Vector3(0,.916,0),Vector3(0,.924,0),.306,TAN,.303,16)
	for j in 4:
		var z:=(j-1.5)*.133
		var half:=sqrt(.303*.303-z*z)
		m.rod(Vector3(-half,.925,z),Vector3(half,.925,z),.008,BRASS)
	m.rod(Vector3(.119,.923,.117),Vector3(.119,.955,.117),.065,COCOA,.058,12)
	m.oval(Vector3(.119,.951,.117),Vector3(.043,.013,.043),CREAM,Vector3.ZERO,1.,10)
