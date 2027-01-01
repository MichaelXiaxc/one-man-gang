extends RefCounted
## Rooftop and runway exhibits. Neutral poses are complete, even in a
## static catalogue. The optional life pass separates the articulated parts.
const Clay = preload("res://cast_mesh.gd")
const TYPES = ["orb","rainbrolly","piggy","medal","hart","spool","cicada",
	"parasol","frostbloom","suitcase","regalia","royal_crown"]
const PARTS = {
	"piggy": ["body","ear_l","ear_r","tail"],
	"spool": ["body","reel"],
	"cicada": ["body","silk"],
	"parasol": ["body","canopy","wheel_f","wheel_b"],
	"frostbloom": ["body","inner","outer"],
	"regalia": ["body","lid","crown"],
}
const INK = Color("18162e")
const NAVY = Color("28375a")
const IRON = Color("4c5c74")
const STEEL = Color("a7cade")
const SKY = Color("69e4fcde")
const WHITE = Color("f8fcff")
const GLEAM = Color("fffde7bd")
const MILK = Color("fff4d7")
const PEACH = Color("ff9652")
const RED = Color("f53947")
const ROSE = Color("ff6593")
const WINE = Color("96213f")
const COCOA = Color("662c25")
const WOOD = Color("b4572c")
const TAN = Color("e89d4e")
const BRASS = Color("99502a")
const GOLD = Color("f79c28")
const SUN = Color("ffcf32")
const HONEY = Color("fff48de3")
const SEA = Color("0e657e")
const AQUA = Color("16cabb")
const JADE = Color("16b88e")
const VIRIDIAN = Color("085a52")
const PALE = Color("8cf0c4")
const IRIS = Color("4b3182")
const AMETHYST = Color("8762d3")
const FACE = Vector3(PI*.5,0,0)
const SIDE = Vector3(0,0,-PI*.5)

static func build(m:Clay,kind:String) -> void:
	if PARTS.has(kind):
		for section in PARTS[kind]: part(m,kind,section)
		return
	match kind:
		"orb": _orb(m)
		"rainbrolly": _rain(m)
		"medal": _medal(m)
		"hart": _hart(m)
		"suitcase": _case(m,false)
		"royal_crown": _crown(m,Vector3.ZERO,1.)

static func part(m:Clay,kind:String,section:String) -> void:
	match kind:
		"piggy": _pig(m,section)
		"spool": _spool(m,section)
		"cicada": _cicada(m,section)
		"parasol": _shade(m,section)
		"frostbloom": _ice(m,section)
		"regalia":
			if section=="body": _case(m,true)
			elif section=="lid": _lid(m)
			else: _crown(m,CROWN_SEAT,.754)

static func _arc(m:Clay,p:Vector3,x:Vector3,z:Vector3,start:float,end:float,r:float,c:Color,n:int) -> void:
	var last:=p+x*cos(start)+z*sin(start)
	for i in range(1,n+1):
		var u:=lerpf(start,end,float(i)/n)
		var point:=p+x*cos(u)+z*sin(u)
		m.rod(last,point,r,c,r,8)
		last=point

static func _glint(m:Clay,p:Vector3,w:float,h:float,t:Basis,col:=GLEAM) -> void:
	var q:=[t.x*w,t.z*h,-t.x*w,-t.z*h]
	for i in 4:
		var a:Vector3=q[i]
		var b:Vector3=q[(i+1)%4]
		m.face([p,p+a,p+(a+b)*.239,p+b],col,t.y)

# A cat's-eye marble with three twisting ribbons beneath the polished wall.
const ORB_CENTER = Vector3(0,.402,0)
const ORB_RADIUS = .399
static func _orb(m:Clay) -> void:
	var p:=ORB_CENTER
	var t:=Basis.from_euler(Vector3(.605,.244,.377))
	m.oval(p,Vector3.ONE*.368,Color("263a9de1"),Vector3.ZERO,1.,28)
	for i in 3:
		var stripe:Color=[Color("27ecffb8"),Color("ff54adbc"),Color("87fbbcc9")][i]
		var shade:Color=[Color("2479d9"),Color("8938af"),Color("28a1d9")][i]
		var last:=[]
		for j in 39:
			var u:=PI*(.006+.988*j/38.)
			var az:=TAU*i/3.+u*1.862
			var q:=[]
			for edge in [-.52,-.328,-.14,.043,.227,.41]:
				var v:float=az+edge
				var n:=Vector3(sin(u)*cos(v),cos(u),sin(u)*sin(v))
				q.append(t*n*.379)
			if j>0:
				for k in 5:
					var normal:Vector3=(q[k]+q[k+1]+last[k]+last[k+1]).normalized()
					m.face([p+last[k],p+last[k+1],p+q[k+1],p+q[k]],stripe if k>=2 else shade,normal)
			last=q
	var light:=Basis.from_euler(Vector3(.446,-.388,.356))
	m.oval(p+light.y*.383,Vector3(.126,.019,.044),GLEAM,light.get_euler(),1.,12)
	m.oval(p+light.y*.367-light.x*.021+light.z*.139,Vector3(.034,.018,.029),WHITE,light.get_euler(),1.,10)
	_glint(m,p+light.y*.352+light.x*.176,.049,.073,light)

static func _rain(m:Clay) -> void:
	# Stowed along the X axis with a curved chestnut handle and a tie band.
	var p:=Vector3(0,.167,0)
	m.rod(p+Vector3(-.594,0,0),p+Vector3(.68,0,0),.03,IRON,.027)
	var hook:=p+Vector3(-.518,0,-.122)
	_arc(m,hook,Vector3.RIGHT*.122,Vector3.BACK*.122,PI*.5,PI*1.5,.039,COCOA,14)
	m.rod(hook+Vector3(0,0,-.122),hook+Vector3(.092,0,-.122),.04,COCOA)
	m.rod(hook+Vector3(.064,0,-.122),hook+Vector3(.101,0,-.122),.042,SUN)
	m.rod(hook+Vector3(0,0,.122),hook+Vector3(.128,0,.122),.047,WOOD)
	m.rod(hook+Vector3(.108,0,.122),hook+Vector3(.161,0,.122),.058,GOLD)
	m.loft(p,[[-.34,.125,.125],[-.274,.142,.142],[.047,.124,.124],
		[.368,.096,.096],[.594,.043,.043]],WINE,SIDE,1.,12)
	for i in 9:
		var phi:=TAU*i/9.
		var q:=Vector3(0,cos(phi),sin(phi))
		var b:=Vector3(0,cos(phi+.228),sin(phi+.228))
		var a:=p+Vector3(-.351+.029*sin(phi*2.),0,0)+q*.119
		var joint:=p+Vector3(.056,0,0)+b*.096
		var tip:=p+Vector3(.601,0,0)+q*.026
		var c:=RED if i%3 else ROSE
		m.rod(a,joint,.048,c,.041)
		m.rod(joint,tip,.043,c,.022)
		m.oval(a,Vector3(.016,.038,.038),PEACH,Vector3.ZERO,1.,8)
	m.loft(p,[[.028,.142,.142],[.104,.141,.141]],NAVY,SIDE,1.,16)
	m.box(p+Vector3(.061,.141,.031),Vector3(.084,.037,.105),SUN,.015)
	m.rod(p+Vector3(.571,0,0),p+Vector3(.658,0,0),.062,SUN,.036,12)
	m.rod(p+Vector3(.652,0,0),p+Vector3(.718,0,0),.037,INK,.019)

# Kintsugi joints follow the ceramic belly, including its rear quarter.
const PIG_CENTER = Vector3(0,.387,0)
const PIG_RADIUS = Vector3(.368,.341,.409)
const CURL = Vector3(0,.399,-.37)
const BLUSH = Color("ff8c9c")
const EAR = Color("dc4771")

static func _crack(m:Clay,path:Array) -> void:
	var last:=Vector3.ZERO
	for q in path:
		var d:=Vector3(cos(q.x)*sin(q.y),cos(q.y),sin(q.x)*sin(q.y))
		var point:=PIG_CENTER+d*(PIG_RADIUS+Vector3.ONE*.002)
		if last!=Vector3.ZERO:
			m.rod(last,point,.018,BRASS)
			m.rod(last+d*.009,point+d*.009,.012,SUN)
		last=point

static func pig_ear(side:float) -> Vector3:
	return PIG_CENTER+Vector3(.21*side,.216,.153)

# The same three jagged seams drive the painted gold lines and the broken
# edges. A piece keeps its curved glaze, exposed white china and brass foot.
const SEAMS = [
	[Vector2(-.21,.357),Vector2(.083,.572),Vector2(-.106,.849),Vector2(.13,1.071),
		Vector2(.032,1.344),Vector2(.361,1.548),Vector2(.224,1.794),Vector2(.506,2.119)],
	[Vector2(3.51,.385),Vector2(3.72,.681),Vector2(3.446,.899),Vector2(3.527,1.234),
		Vector2(3.208,1.431),Vector2(3.335,1.776),Vector2(3.21,2.065),Vector2(3.437,2.376)],
	[Vector2(4.773,.299),Vector2(4.581,.535),Vector2(4.755,.851),Vector2(4.612,1.073),
		Vector2(4.699,1.441),Vector2(4.959,1.669),Vector2(4.871,1.917),Vector2(5.044,2.225)]
]
static func _pig(m:Clay,section:String) -> void:
	var p:=PIG_CENTER
	if section=="tail":
		m.rod(CURL,CURL+Vector3(0,.028,-.076),.027,EAR)
		var center:=CURL+Vector3(.036,.071,-.086)
		_arc(m,center,Vector3.RIGHT*.067,Vector3.UP*.067,3.916,-1.317,.021,ROSE,14)
		m.rod(center+Vector3(.017,-.065,0),center+Vector3(.065,-.047,-.045),.021,EAR,.013)
		return
	if section.begins_with("ear"):
		var s:=-1. if section=="ear_l" else 1.
		var p0:=pig_ear(s)
		var e:=Vector3(.137,0,-.443*s)
		m.loft(p0,[[0.,.089,.071],[.103,.11,.07],[.192,.052,.051,0,.022],[.213,.017,.012,0,.049]],BLUSH,e,.816,10)
		m.loft(p0+Vector3(0,.028,.056),[[0.,.063,.03],[.095,.075,.029],[.162,.014,.011,0,.024]],EAR,e,1.,8)
		return
	m.oval(p,PIG_RADIUS,BLUSH,Vector3.ZERO,1.,24)
	_pig_face(m)
	for s in [-1.,1.]:
		_pig_foot(m,s,-.2)
	for seam in SEAMS: _crack(m,seam)
	_crack(m,[Vector2(.13,1.071),Vector2(.417,1.031),Vector2(.606,1.207)])
	_crack(m,[Vector2(3.527,1.234),Vector2(3.874,1.381),Vector2(4.163,1.288),
		Vector2(4.316,1.554),Vector2(4.699,1.441)])

static func _pig_foot(m:Clay,s:float,z:float) -> void:
	var q:=Vector3(.174*s,.014,z)
	m.loft(q,[[0.,.081,.072],[.133,.097,.092],[.198,.081,.071]],BLUSH)
	m.loft(q,[[0.,.083,.074],[.042,.094,.082]],BRASS)
	m.loop(q+Vector3.UP*.048,.083,.011,GOLD)

static func _pig_face(m:Clay) -> void:
	var p:=PIG_CENTER
	m.oval(p+Vector3(0,-.115,.204),Vector3(.294,.208,.186),Color("ffc6b7"),Vector3.ZERO,1.,16)
	for s in [-1.,1.]:
		_pig_foot(m,s,.201)
		var eye:=p+Vector3(.151*s,.089,.349)
		m.oval(eye,Vector3(.052,.064,.031),INK,Vector3(-.209,.438*s,0))
		m.oval(eye+Vector3(.007*s,.024,.028),Vector3.ONE*.017,GLEAM,Vector3.ZERO,1.,8)
		m.oval(p+Vector3(.235*s,.014,.314),Vector3(.063,.031,.029),EAR,Vector3(-.1,.618*s,0))
	var nose:=p+Vector3(0,-.017,.412)
	m.oval(nose,Vector3(.172,.107,.106),EAR)
	m.oval(nose+Vector3(0,.011,.049),Vector3(.157,.094,.074),Color("ff7591"))
	for x in [-.061,.061]:
		m.oval(nose+Vector3(x,.027,.113),Vector3(.028,.044,.016),WINE)
	m.box(p+Vector3(0,.33,.028),Vector3(.321,.037,.099),BRASS,.017,Vector3(.083,0,0))
	m.box(p+Vector3(0,.352,.028),Vector3(.263,.021,.049),INK,.008,Vector3(.083,0,0))
	_glint(m,p+Vector3(-.087,.306,.169),.036,.052,Basis.from_euler(Vector3(.41,0,.254)))

static func _meridian(seam:Array,t:float) -> float:
	var prev:Vector2=seam[0]
	if t<=prev.y: return prev.x
	for point in seam:
		if t<=point.y:
			return lerpf(prev.x,point.x,(t-prev.y)/(point.y-prev.y))
		prev=point
	return prev.x

static func _china_row(section:int,t:float,steps:int) -> Array:
	var start:=_meridian(SEAMS[section],t)
	var end:=_meridian(SEAMS[(section+1)%3],t)+(TAU if section==2 else 0.)
	var row:=[]
	for i in steps+1:
		var u:=lerpf(start,end,float(i)/steps)
		var n:=Vector3(cos(u)*sin(t),cos(t),sin(u)*sin(t))
		var q:=PIG_CENTER+PIG_RADIUS*n
		row.append([q,q-n*.037,n])
	return row

static func fragment(m:Clay,section:int) -> void:
	if section==3:
		_pig(m,"tail")
		# A hidden coil is still attached to the brass washer as it escapes.
		var prev:=CURL
		for j in range(1,23):
			var t:=float(j)/22.
			var a:=t*TAU*1.375-PI*.5
			var next:=CURL+Vector3(.072*cos(a),.072*(1.+sin(a)),.182*t)
			m.rod(prev,next,.024,ROSE)
			prev=next
		m.oval(prev,Vector3(.049,.053,.035),GOLD,Vector3.ZERO,1.,10)
		return
	var steps:=15 if section==0 else 8
	var rows:=[.002,.181,2.643,2.913,PI-.002]
	for seam in [SEAMS[section],SEAMS[(section+1)%3]]:
		for key in seam: rows.append(key.y)
	rows.sort()
	var previous:=[]
	for t in rows:
		var row:=_china_row(section,t,steps)
		if not previous.is_empty():
			for i in steps:
				var a:Array=previous[i]
				var b:Array=previous[i+1]
				var c:Array=row[i]
				var d:Array=row[i+1]
				var n:Vector3=(a[2]+b[2]+c[2]+d[2]).normalized()
				m.face([a[0],b[0],d[0],c[0]],BLUSH,n)
				m.face([a[1],b[1],d[1],c[1]],MILK,-n)
				if i==0:
					var out:Vector3=(a[0]-b[0]).normalized()
					m.face([a[0],a[1],c[1],c[0]],GOLD,out)
				if i==steps-1:
					var out:Vector3=(b[0]-a[0]).normalized()
					m.face([b[0],b[1],d[1],d[0]],GOLD,out)
		previous=row
	_crack(m,SEAMS[section])
	if section==0:
		_pig_face(m)
		_pig(m,"ear_l")
		_pig(m,"ear_r")
		_crack(m,[Vector2(.13,1.071),Vector2(.417,1.031),Vector2(.606,1.207)])
	else:
		_pig_foot(m,-1. if section==1 else 1.,-.2)
		if section==1:
			_crack(m,[Vector2(3.527,1.234),Vector2(3.874,1.381),Vector2(4.163,1.288),
				Vector2(4.316,1.554),Vector2(4.699,1.441)])

const MEDAL_CENTER = Vector3(0,.209,0)

static func _medal(m:Clay) -> void:
	var p:=MEDAL_CENTER
	var e:=Vector3(.374,0,0)
	var t:=Basis.from_euler(e)
	m.loft(p,[[-.062,.347,.347],[-.045,.394,.394],[.044,.394,.394],[.059,.353,.353]],BRASS,e,1.,28)
	for j in 28:
		var u:=TAU*j/28.
		var q:=p+t*Vector3(cos(u)*.394,0,sin(u)*.394)
		m.rod(q-t.y*.043,q+t.y*.042,.015,GOLD)
	m.loop(p+t.y*.046,.356,.048,SUN,e,28)
	m.loop(p+t.y*.079,.355,.018,HONEY,e,28)
	m.loft(p,[[.053,.319,.319],[.069,.306,.306]],SEA,e,1.,24)
	m.loop(p+t.y*.069,.288,.012,GOLD,e,24)
	# Emboss the reverse as well. The coin flips clear of the shell.
	m.loft(p,[[-.074,.283,.283],[-.059,.294,.294]],GOLD,e,1.,24)
	m.loop(p-t.y*.062,.309,.017,SUN,e,24)
	_glint(m,p-t.y*.079,.227,.229,t*Basis(Vector3.RIGHT,PI),HONEY)
	m.oval(p-t.y*.082,Vector3(.063,.021,.063),WINE,e,1.,10)
	for i in 12:
		var u:=TAU*i/12.
		m.oval(p+t*Vector3(.253*cos(u),.077,.253*sin(u)),Vector3.ONE*.013,HONEY,Vector3.ZERO,1.,6)
	# Red enamel pig profile on blue foil ties the prize back to its bank.
	var q:=p+t.y*.092
	m.oval(q,Vector3(.163,.029,.149),RED,e,1.,16)
	for s in [-1.,1.]:
		m.oval(q+t*Vector3(.109*s,.003,-.117),Vector3(.061,.022,.072),ROSE,e)
		m.oval(q+t*Vector3(.081*s,.031,-.035),Vector3(.023,.012,.029),INK,e)
	m.oval(q+t*Vector3(0,.036,.057),Vector3(.097,.018,.066),HONEY,e)
	for x in [-.042,.042]:
		m.oval(q+t*Vector3(x,.056,.057),Vector3(.013,.008,.021),BRASS,e,1.,8)
	_glint(m,p+t*Vector3(.23,.117,-.262),.047,.066,t)

# A bronze votive deer. Polished tines and a ring over the shoulders line
# up with a real suspension point rather than the model's bounding box.
const HART_EYE = Vector3(0,1.243,.038)
const BRONZE = Color("ad6736")
const PATINA = Color("257e75")
const COPPER = Color("e3a05a")

static func _hart(m:Clay) -> void:
	m.loft(Vector3.ZERO,[[.01,.279,.356],[.043,.339,.406],[.101,.334,.399],[.138,.278,.352]],VIRIDIAN,Vector3.ZERO,.702,16)
	m.loft(Vector3.ZERO,[[.055,.342,.41],[.085,.342,.41]],COPPER,Vector3.ZERO,.702,16)
	m.oval(Vector3(0,.507,-.026),Vector3(.231,.213,.347),BRONZE,Vector3(-.137,0,0),.921,16)
	m.oval(Vector3(0,.515,-.195),Vector3(.222,.214,.217),PATINA)
	m.oval(Vector3(0,.682,-.321),Vector3(.061,.063,.129),COPPER,Vector3(1.222,0,0))
	m.loft(Vector3(0,.557,.139),[[0.,.154,.149],[.162,.116,.127,0,.041],
		[.269,.102,.118,0,.044],[.375,.122,.111,0,.072]],BRONZE)
	m.oval(Vector3(0,.921,.222),Vector3(.171,.158,.179),BRONZE,Vector3(-.22,0,0),.891,16)
	m.oval(Vector3(0,.88,.327),Vector3(.135,.093,.122),COPPER)
	m.oval(Vector3(0,.913,.434),Vector3(.079,.043,.041),VIRIDIAN)
	m.loop(Vector3(0,.774,.185),.119,.026,PATINA)
	m.loop(Vector3(0,.756,.185),.123,.011,SUN)
	m.oval(Vector3(0,.709,.308),Vector3(.043,.072,.031),SUN)
	for s in [-1.,1.]:
		for z in [-.211,.184]:
			var foot:=Vector3(.134*s,.122,z)
			var knee:=foot+Vector3(0,.172,.023 if z>0. else -.056)
			var shoulder:=Vector3(.146*s,.485,z)
			m.rod(foot,knee,.043,BRONZE,.052)
			m.rod(knee,shoulder,.059,BRONZE,.089)
			m.oval(knee,Vector3.ONE*.058,BRONZE,Vector3.ZERO,1.,8)
			m.oval(foot+Vector3(0,.031,.021),Vector3(.056,.046,.074),VIRIDIAN)
			m.loop(foot+Vector3.UP*.079,.047,.013,GOLD,Vector3.ZERO,10)
		for i in 4:
			var a:=Vector3(.206*s,.578+sin(i*2.3)*.047,.055-i*.081)
			m.oval(a,Vector3(.025,.026,.024),HONEY,Vector3.ZERO,1.,8)
		var eye:=Vector3(.119*s,.951,.331)
		m.oval(eye,Vector3(.034,.042,.022),INK,Vector3(-.223,.711*s,0))
		m.oval(eye+Vector3(.007*s,.012,.019),Vector3.ONE*.011,GLEAM,Vector3.ZERO,1.,8)
		m.oval(Vector3(.185*s,.996,.158),Vector3(.126,.054,.065),PATINA,Vector3(0,.272*s,.501*s))
		m.oval(Vector3(.201*s,1.019,.198),Vector3(.091,.024,.042),COPPER,Vector3(0,.272*s,.501*s))
		var p0:=Vector3(.091*s,1.019,.17)
		var p1:=Vector3(.159*s,1.17,.115)
		var p2:=Vector3(.312*s,1.202,.056)
		var p3:=Vector3(.411*s,1.324,-.029)
		m.rod(p0,p1,.04,PATINA,.032)
		m.rod(p1,p2,.036,COPPER,.028)
		m.rod(p2,p3,.03,SUN,.013)
		m.rod(p1,Vector3(.179*s,1.318,.164),.033,GOLD,.01)
		m.rod(p2,Vector3(.281*s,1.336,.114),.024,SUN,.009)
		m.rod(p1.lerp(p2,.67),Vector3(.262*s,1.281,-.108),.021,COPPER,.007)
	m.rod(Vector3(0,.918,.117),HART_EYE-Vector3.UP*.083,.034,PATINA)
	m.loop(HART_EYE,.092,.026,GOLD,FACE,18)
	m.loop(HART_EYE+Vector3(0,0,.019),.094,.009,HONEY,FACE,18)

const SPOOL_AXIS = Vector3(0,.323,0)
const GUIDE = Vector3(0,.477,.238)

static func _spool(m:Clay,section:String) -> void:
	var p:=SPOOL_AXIS
	if section=="body":
		m.rod(p-Vector3.RIGHT*.533,p+Vector3.RIGHT*.477,.048,BRASS,.048,12)
		m.rod(p-Vector3.RIGHT*.556,p-Vector3.RIGHT*.353,.071,COCOA,.067,12)
		m.loop(p-Vector3.RIGHT*.499,.071,.012,GOLD,SIDE)
		m.rod(p+Vector3.RIGHT*.361,p+Vector3.RIGHT*.494,.072,COCOA,.068,12)
		for x in [-.371,.371]:
			var q:=p+Vector3(x,0,0)
			m.rod(q,q+Vector3(0,.161,.237),.032,COPPER)
		m.rod(GUIDE-Vector3.RIGHT*.398,GUIDE+Vector3.RIGHT*.398,.026,COPPER)
		m.loop(GUIDE,.061,.018,SUN,FACE)
		return
	m.rod(p-Vector3.RIGHT*.249,p+Vector3.RIGHT*.249,.203,SEA,.203,18)
	for i in 11:
		var q:=p+Vector3((i-5)*.042,0,0)
		m.loop(q,.197,.029,AQUA if i%3!=0 else PALE,SIDE,16)
	for i in 2:
		m.loop(p+Vector3((i*2.-1.)*.071,0,0),.219,.013,WHITE,Vector3(.138,.137,1.31))
	for s in [-1.,1.]:
		var q:=p+Vector3(.282*s,0,0)
		m.rod(q-Vector3.RIGHT*.044,q+Vector3.RIGHT*.044,.291,WOOD,.291,20)
		m.loop(q,.286,.032,TAN,SIDE,20)
		m.loop(q+Vector3(.044*s,0,0),.223,.016,BRASS,SIDE,20)
		m.rod(q,q+Vector3(.075*s,0,0),.091,GOLD,.074,12)
		for i in 6:
			var a:=TAU*i/6.
			var v:=q+Vector3(.042*s,.155*cos(a),.155*sin(a))
			m.rod(v,v+Vector3(.008*s,0,0),.039,COCOA,.039,10)
	var handle:=p+Vector3(.357,.187,0)
	m.rod(handle,handle+Vector3.RIGHT*.151,.026,BRASS)
	m.rod(handle+Vector3.RIGHT*.049,handle+Vector3.RIGHT*.165,.049,RED,.041,10)

# Jade cicada pendant. Raised veins catch light from either end of a turn.
const CICADA_LOOP = Vector3(0,.193,.427)
const TASSEL = Vector3(0,.123,-.381)

static func _vein(s:float,x:float,z:float) -> Vector3:
	var r:=maxf(.001,1.-pow(absf(x),2./.89)-pow(absf(z),2./.89))
	var v:=Vector3(.114*s*x,.076*pow(r,.445),.295*z)
	return Vector3(.272*s,.169,-.089)+v.rotated(Vector3.UP,-.526*s)

static func _cicada(m:Clay,section:String) -> void:
	if section=="silk":
		var p:=TASSEL
		m.loop(p,.046,.015,GOLD,Vector3.ZERO,12)
		m.oval(p+Vector3(0,0,-.076),Vector3(.044,.042,.051),WINE)
		for i in [-1.,0.,1.]:
			m.rod(p+Vector3(0,0,-.102),p+Vector3(.053*i,-.008,-.268+.022*absf(i)),.022,RED,.031)
		m.rod(p+Vector3(0,0,-.094),p+Vector3(0,0,-.131),.044,GOLD,.041,10)
		return
	m.loft(Vector3(0,.139,0),[[-.363,.031,.041],[-.281,.083,.071],[-.103,.099,.079],
		[.088,.148,.097],[.185,.115,.089],[.284,.144,.071]],VIRIDIAN,FACE,1.,14)
	for i in 4:
		var z:=-.242+.069*i
		m.oval(Vector3(0,.168,z),Vector3(.076+.008*i,.066,.052),JADE)
	m.oval(Vector3(0,.182,.151),Vector3(.16,.122,.172),JADE)
	m.oval(Vector3(0,.164,.292),Vector3(.184,.091,.117),PALE)
	m.oval(Vector3(0,.259,.112),Vector3(.076,.054,.121),PALE)
	m.loop(CICADA_LOOP,.059,.019,SUN,Vector3.ZERO,14)
	for s in [-1.,1.]:
		var p:=Vector3(.137*s,.214,.311)
		m.oval(p,Vector3(.064,.057,.063),VIRIDIAN)
		m.oval(p+Vector3(.009*s,.033,.018),Vector3(.044,.029,.04),INK)
		m.oval(p+Vector3(.006*s,.058,.029),Vector3.ONE*.012,GLEAM,Vector3.ZERO,1.,8)
		m.oval(Vector3(.165*s,.111,-.108),Vector3(.113,.08,.285),VIRIDIAN,Vector3(0,-.343*s,0),.891,14)
		m.oval(Vector3(.252*s,.142,-.096),Vector3(.137,.093,.327),JADE,Vector3(0,-.526*s,0),.882,16)
		m.oval(Vector3(.272*s,.169,-.089),Vector3(.114,.076,.295),PALE,Vector3(0,-.526*s,0),.89,14)
		m.cord([_vein(s,-.211,.877),_vein(s,-.064,.444),_vein(s,.041,.069),
			_vein(s,.068,-.298),_vein(s,.011,-.741),_vein(s,-.069,-.908)],.013,SEA)
		for i in 3:
			var z:=.507-.401*i
			var q:=_vein(s,-.02,z)
			for side in [-1.,1.]:
				m.rod(q,_vein(s,.674*side,z-.272),.009,VIRIDIAN,.006)
		m.oval(Vector3(.115*s,.231,.143),Vector3.ONE*.034,SUN,Vector3.ZERO,1.,8)
	_glint(m,_vein(-1.,.371,.416)+Vector3.UP*.007,.032,.044,Basis.IDENTITY)

# Separate cloth and carriage let the player see a character under the shade.
const SHADE_RADIUS = 1.33
const SHADE_HEIGHT = 1.87
const HUB_RADIUS = .079

static func hub(front:bool) -> Vector3:
	return Vector3(0,.081,.224 if front else -.224)

static func _panel(u:float,v:float,curve:float) -> Vector3:
	var r:=(SHADE_RADIUS-.012)*v
	var y:=1.812-.306*v*v+.034*curve*v
	return Vector3(r*cos(u),y,r*sin(u))

static func _shade(m:Clay,section:String) -> void:
	if section.begins_with("wheel"):
		for s in [-1.,1.]:
			var p:=hub(section=="wheel_f")+Vector3(.242*s,0,0)
			m.rod(p-Vector3.RIGHT*.042,p+Vector3.RIGHT*.042,HUB_RADIUS,INK,HUB_RADIUS,12)
			m.rod(p+Vector3(.04*s,0,0),p+Vector3(.053*s,0,0),.051,STEEL,.048,12)
			m.rod(p+Vector3(.053*s,0,0),p+Vector3(.062*s,0,0),.028,GOLD,.024)
		return
	if section=="body":
		m.loft(Vector3.ZERO,[[.113,.291,.291],[.173,.362,.362],[.238,.349,.349],[.297,.218,.218]],SEA,Vector3.ZERO,1.,20)
		m.loop(Vector3(0,.239,0),.336,.022,AQUA,Vector3.ZERO,20)
		m.rod(Vector3(0,.241,0),Vector3(0,.369,0),.169,NAVY,.099,12)
		m.rod(Vector3(0,.363,0),Vector3(0,1.806,0),.046,STEEL,.038,12)
		m.rod(Vector3(0,.399,0),Vector3(0,.879,0),.052,BRASS,.052,12)
		m.loop(Vector3(0,.837,0),.052,.014,GOLD)
		m.rod(Vector3(0,1.162,0),Vector3(0,1.279,0),.072,SEA,.067,12)
		m.rod(Vector3(-.219,.776,0),Vector3(.219,.776,0),.036,GOLD)
		for s in [-1.,1.]:
			m.rod(Vector3(.133*s,.776,0),Vector3(.251*s,.776,0),.047,NAVY)
		return
	for i in 12:
		var start:=TAU*i/12.
		var c:=AQUA if i%2 else MILK
		var hem:=SEA if i%2 else PEACH
		for j in 5:
			var a:=start+TAU*j/60.
			var b:=start+TAU*(j+1)/60.
			var f:=sin(PI*j/5.)
			var g:=sin(PI*(j+1)/5.)
			for k in 4:
				var r0:=.033+.967*k/4.
				var r1:=.033+.967*(k+1)/4.
				var p:=_panel(a,r0,f)
				var q:=_panel(b,r0,g)
				var u:=_panel(a,r1,f)
				var v:=_panel(b,r1,g)
				var normal:=(q-p).cross(u-p).normalized()
				m.face([p,q,v,u],c,normal)
			var u:=_panel(a,1.,f)
			var v:=_panel(b,1.,g)
			var p:=u-Vector3.UP*(.078+.128*f)
			var q:=v-Vector3.UP*(.078+.128*g)
			var outward:=Vector3(cos(a),0,sin(a))
			m.face([u,v,q,p],c,outward)
			m.rod(p,q,.012,hem)
		var e:=_panel(start,1.,0.)
		m.oval(e-Vector3.UP*.083-Vector3(cos(start),0,sin(start))*.016,Vector3.ONE*.028,GOLD,Vector3.ZERO,1.,8)
	m.oval(Vector3(0,1.812,0),Vector3(.113,.058,.113),SUN)

const HEART = Vector3(0,.169,0)
const ICE = Color("9eedffdb")
const DEEP = Color("1781bc")

static func _crystal(m:Clay,a:Vector3,b:Vector3,r:float,twist:float) -> void:
	var t:=Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	var p:=a.lerp(b,.571)
	var q:=a.lerp(b,.801)
	for j in 5:
		var u:=TAU*j/5.+twist
		var v:=TAU*(j+1)/5.+twist
		var d:=t*Vector3(r*cos(u),0,r*.849*sin(u))
		var e:=t*Vector3(r*cos(v),0,r*.849*sin(v))
		var x:=p+d
		var y:=p+e
		var l:=q+d*.721
		var h:=q+e*.721
		var n:=(d+e).normalized()
		m.face([a,x,y],[SEA,DEEP,SKY,DEEP,AQUA][j],n)
		m.face([x,y,h,l],[SKY,ICE,WHITE,SKY,Color("42b2ef")][j],n)
		m.face([l,h,b],WHITE if j%2 else ICE,(n+t.y*.715).normalized())

static func _ice(m:Clay,section:String) -> void:
	var p:=HEART
	if section=="body":
		m.loft(Vector3.ZERO,[[.009,.194,.194],[.042,.247,.247],[.099,.216,.216],
			[.162,.176,.176]],SEA,Vector3.ZERO,1.,14)
		m.loop(Vector3(0,.063,0),.223,.016,GOLD)
		for i in 6:
			var u:=TAU*i/6.
			var n:=Vector3(cos(u),0,sin(u))
			m.oval(p+n*.137,Vector3(.087,.046,.156),JADE,Vector3(-.107,PI*.5-u,0))
		for j in 2:
			for i in 6:
				var u:=TAU*i/6.+PI*j/6.
				var n:=Vector3(cos(u),0,sin(u))
				var x:=p+n*(.121-.054*j)+Vector3.UP*(.074+.052*j)
				m.oval(x,Vector3(.081,.052,.107),ROSE if j==0 else RED,Vector3(-.418-.285*j,PI*.5-u,0))
		m.oval(p+Vector3.UP*.18,Vector3(.09,.068,.091),SUN)
		for j in 5:
			var u:=TAU*j/5.
			m.oval(p+Vector3(cos(u)*.046,.229,sin(u)*.046),Vector3.ONE*.021,HONEY,Vector3.ZERO,1.,8)
		return
	var outer:=section=="outer"
	var n:=10 if outer else 7
	for j in n:
		var u:=TAU*j/n+(.174 if outer else .504)
		var ray:=Vector3(cos(u),0,sin(u))
		var a:=p+ray*.148-Vector3.UP*.043
		var h:=.196+.056*sin(j*2.42) if outer else .415+.072*cos(j*2.067)
		var b:=p+ray*(.558 if outer else .351)+Vector3.UP*h
		_crystal(m,a,b,.106 if outer else .097,u)

# Matching footprints, different construction: a buckled travel case and
# an open velvet-lined case with a removable coronet.
const CROWN_SEAT = Vector3(0,.31,.029)
const LID_HINGE = Vector3(0,.34,-.264)

static func _case(m:Clay,royal:bool) -> void:
	var leather:=IRIS if royal else WOOD
	var piping:=GOLD if royal else COCOA
	var h:=.371 if royal else .564
	m.box(Vector3(0,.154,0),Vector3(.995,.297,.601),leather,.057)
	if royal:
		m.box(Vector3(0,.294,.024),Vector3(.864,.046,.492),WINE,.021)
		m.box(Vector3(0,.283,-.243),Vector3(.938,.214,.092),IRIS,.026)
	else:
		m.box(Vector3(0,.414,0),Vector3(1.006,.304,.605),WOOD,.064)
		m.box(Vector3(0,.305,0),Vector3(1.015,.042,.616),COCOA,.017)
		m.box(Vector3(0,.556,0),Vector3(.891,.041,.518),TAN,.019)
		m.cord([Vector3(-.154,.575,.048),Vector3(-.151,.714,.041),
			Vector3(.151,.714,.041),Vector3(.154,.575,.048)],.034,COCOA)
		m.box(Vector3(.137,.594,.114),Vector3(.139,.027,.223),SEA,.012,Vector3(0,.381,0))
		m.box(Vector3(.147,.611,.143),Vector3(.069,.012,.069),MILK,.005,Vector3(0,1.166,0))
	for s in [-1.,1.]:
		if royal:
			m.box(Vector3(.456*s,.242,0),Vector3(.092,.269,.59),IRIS,.031)
			m.box(Vector3(.458*s,.376,0),Vector3(.098,.032,.548),GOLD,.013)
		else:
			m.box(Vector3(.323*s,.302,0),Vector3(.112,.591,.639),COCOA,.025)
			m.box(Vector3(.323*s,.337,.329),Vector3(.146,.15,.041),GOLD,.013)
			m.box(Vector3(.323*s,.329,.351),Vector3(.079,.069,.017),COCOA,.006)
		for front in [-1.,1.]:
			var z:float=.273*front
			for y in [.067,h-.06]:
				m.box(Vector3(.464*s,y,z),Vector3(.109,.128,.109),piping,.029)
				m.oval(Vector3(.46*s,y,.332*front),Vector3.ONE*.016,COPPER,Vector3.ZERO,1.,8)
	m.box(Vector3(0,.215,.314),Vector3(.236,.123,.051),piping,.021)
	m.box(Vector3(0,.213,.342),Vector3(.112,.088,.022),SUN,.01)
	if royal:
		m.box(Vector3(0,.211,.362),Vector3(.057,.057,.025),RED,.009,Vector3(0,0,.785))
		m.rod(Vector3(-.462,.291,.306),Vector3(.462,.291,.306),.022,GOLD)
	else:
		m.oval(Vector3(0,.228,.358),Vector3(.016,.015,.011),INK)

static func _lid(m:Clay) -> void:
	var p:=LID_HINGE
	var e:=Vector3(-.304,0,0)
	var t:=Basis.from_euler(e)
	m.box(p+t.y*.206,Vector3(.974,.491,.112),IRIS,.051,e)
	m.box(p+t.y*.205+t.z*.046,Vector3(.899,.425,.061),GOLD,.028,e)
	m.box(p+t.y*.204+t.z*.073,Vector3(.829,.351,.043),WINE,.02,e)
	for s in [-1.,1.]:
		m.box(p+t*Vector3(.359*s,.208,-.059),Vector3(.059,.431,.026),GOLD,.011,e)
		m.oval(p+t*Vector3(.426*s,.397,.048),Vector3(.044,.035,.039),SUN,e)
	m.box(p+t*Vector3(0,.464,.013),Vector3(.117,.067,.1),GOLD,.019,e)
	m.box(p+t*Vector3(0,.215,-.063),Vector3(.179,.178,.043),GOLD,.019,Vector3(-.304,0,.784))
	m.oval(p+t*Vector3(0,.215,-.09),Vector3(.062,.069,.029),ROSE,e)

static func _crown(m:Clay,p:Vector3,k:float) -> void:
	m.oval(p+Vector3.UP*.213*k,Vector3(.281,.199,.281)*k,WINE,Vector3.ZERO,1.,18)
	m.loft(p,[[.007*k,.263*k,.263*k],[.034*k,.322*k,.322*k],[.155*k,.311*k,.311*k],
		[.242*k,.338*k,.338*k]],GOLD,Vector3.ZERO,1.,24)
	m.loop(p+Vector3.UP*.052*k,.309*k,.024*k,SUN,Vector3.ZERO,24)
	m.loop(p+Vector3.UP*.193*k,.327*k,.019*k,HONEY,Vector3.ZERO,24)
	for i in 8:
		var u:=TAU*i/8.
		var n:=Vector3(cos(u),0,sin(u))
		var side:=Vector3(-sin(u),0,cos(u))
		var a:=p+(n*.309+Vector3.UP*.218)*k
		var b:=p+(n*.362+Vector3.UP*(.443+.046*(i%2)))*k
		m.face([a-side*.129*k,a+side*.129*k,b],SUN,n)
		m.face([a-side*.129*k,a+side*.129*k,b],GOLD,-n)
		m.rod(a-side*.129*k,b,.016*k,GOLD)
		m.rod(a+side*.129*k,b,.016*k,GOLD)
		m.oval(b,Vector3.ONE*.038*k,HONEY,Vector3.ZERO,1.,10)
		var jewel:=p+(n*.322+Vector3.UP*.121)*k
		m.oval(jewel,Vector3.ONE*.047*k,RED if i%2==0 else SKY,Vector3.ZERO,1.,8)
	m.oval(p+Vector3.UP*.404*k,Vector3(.082,.047,.082)*k,GOLD)
	m.oval(p+Vector3.UP*.462*k,Vector3(.053,.067,.053)*k,SKY)
