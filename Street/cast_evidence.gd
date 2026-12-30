extends RefCounted
## Original stolen goods for the second shift. Geometry is authored in metres
## and batched per prop with the same lacquer-and-metal shader as the crew.
const Clay = preload("res://cast_mesh.gd")
const INK = Color("15162f")
const WHITE = Color("f4fcff")
const RED = Color("fa3645")
const NAVY = Color("1d47a1")
const IRON = Color("3d5071")
const SILVER = Color("a9c8de")
const GREEN = Color("18c7a2")
const AQUA = Color("6cefffc1")
const GOLD = Color("ec9222")
const BRASS = Color("994a25")
const SUN = Color("ffd136")
const LIGHT = Color("fff2a2df")
const DAWN = Color("fff0b1")
const TYPES = ["fish","parcel","record","engine","ingot","clock","piano","trunk"]

static func build(m:Clay,kind:String) -> void:
	match kind:
		"fish": _tuna(m)
		"parcel": _parcel(m)
		"record": _record(m)
		"engine": _engine(m)
		"ingot": _ingots(m)
		"clock": _clock(m)
		"piano": _piano(m)
		"trunk": _trunk(m)

# Grand piano. The bent rim and raised lid share a swept silhouette. The
# cutaway on the treble side follows the decreasing speaking length.
static func _piano(m:Clay) -> void:
	var lacquer:=Color("161229")
	var red:=Color("a91b43")
	var rose:=Color("e7644e")
	var keys:=Color("fffbe3")
	var rim:=[Vector2(-1.036,.492),Vector2(-1.036,-.805),Vector2(-.992,-.982),Vector2(-.89,-1.118),Vector2(-.731,-1.194),Vector2(-.541,-1.221),Vector2(-.324,-1.178),Vector2(-.144,-1.078),Vector2(.029,-.884),Vector2(.168,-.638),Vector2(.266,-.536),Vector2(.436,-.469),Vector2(.715,-.438),Vector2(.865,-.38),Vector2(.965,-.278),Vector2(1.036,-.11),Vector2(1.036,.492)]
	var inset:=[Vector2(-.959,.411),Vector2(-.959,-.788),Vector2(-.918,-.943),Vector2(-.84,-1.064),Vector2(-.712,-1.124),Vector2(-.533,-1.147),Vector2(-.352,-1.108),Vector2(-.19,-1.009),Vector2(-.04,-.838),Vector2(.108,-.572),Vector2(.232,-.464),Vector2(.419,-.391),Vector2(.683,-.357),Vector2(.826,-.307),Vector2(.912,-.214),Vector2(.951,-.097),Vector2(.951,.411)]
	var shape:=[]
	for p in rim:shape.append(Vector3(p.x,.71,p.y))
	for i in rim.size():
		var a=shape[i]
		var b=shape[(i+1)%shape.size()]
		var normal=(Vector3.UP.cross(b-a)).normalized()
		m.face([a,b,b+Vector3.UP*.314,a+Vector3.UP*.314],lacquer,normal)
		m.face([a,b,Vector3(.0,.71,.29)],lacquer,Vector3.DOWN)
		var c=Vector3(inset[i].x,.991,inset[i].y)
		var d=Vector3(inset[(i+1)%rim.size()].x,.991,inset[(i+1)%rim.size()].y)
		m.face([c,d,Vector3(.0,.991,.29)],rose,Vector3.UP)
		m.face([a+Vector3.UP*.314,b+Vector3.UP*.314,d,c],SUN,Vector3.UP)
		m.rod(a+Vector3.UP*.079,b+Vector3.UP*.079,.02,GOLD)
		m.rod(a+Vector3.UP*.118,b+Vector3.UP*.118,.014,red)
	for i in 17:
		var x:=float(i-8)*.105
		var z:float=[-.997,-1.08,-1.1,-1.07,-1.01,-.894,-.775,-.619,-.483,-.387,-.339,-.304,-.29,-.278,-.25,-.204,-.141][i]
		m.rod(Vector3(x,1.,z),Vector3(x,1.,.31),.022,DAWN)
		m.rod(Vector3(x,1.,.32),Vector3(x,1.039,.32),.023,BRASS)
	for x in [-.201,.214,.786]:m.rod(Vector3(x,1.03,.34),Vector3(x-.224,1.03,-.929 if x<0. else -.314),.032,SUN)
	# Top propped open on the bass hinge.
	var tilt:=Basis(Vector3.BACK,1.224)
	var foot:=Vector3(-1.038,1.072,0)
	var center:=foot+tilt*Vector3(.889,0,.292)
	for i in shape.size():
		var a:Vector3=foot+tilt*(shape[i]-Vector3(-1.036,.71,0))
		var b:Vector3=foot+tilt*(shape[(i+1)%shape.size()]-Vector3(-1.036,.71,0))
		m.face([a,b,center],lacquer,tilt.y)
		m.face([a,b,center],Color("242346"),-tilt.y)
		m.rod(a,b,.039,GOLD)
		m.rod(a+tilt.y*.032,b+tilt.y*.032,.023,INK)
	m.rod(Vector3(.764,.995,.209),foot+tilt*Vector3(1.724,0,.205),.036,INK)
	m.rod(Vector3(.742,.996,.199),foot+tilt*Vector3(1.705,0,.205),.014,SUN)
	# Gleaming fallboard and a three-octave keyboard.
	m.box(Vector3(0,.681,.713),Vector3(2.129,.17,.648),lacquer,.041)
	m.box(Vector3(0,.759,1.032),Vector3(2.039,.037,.033),GOLD,.009)
	m.box(Vector3(0,.884,.516),Vector3(1.942,.184,.107),red,.014)
	m.box(Vector3(0,1.027,.513),Vector3(2.125,.097,.121),lacquer,.033)
	m.box(Vector3(0,.938,.58),Vector3(.322,.063,.023),SUN,.008)
	for i in 21:
		m.box(Vector3((i-10)*.089,.807,.794),Vector3(.085,.094,.411),keys,.009)
		if i%7 in [0,1,3,4,5]:
			m.box(Vector3((i-9.5)*.089,.887,.705),Vector3(.057,.082,.248),INK,.011)
	for s in [-1.,1.]:
		m.box(Vector3(s*1.003,.82,.722),Vector3(.143,.242,.561),lacquer,.036)
		m.box(Vector3(s*1.003,.941,.727),Vector3(.037,.016,.414),SUN,.006)
		m.box(Vector3(s*.106,.478,.422),Vector3(.039,.34,.065),BRASS)
	m.box(Vector3(0,.297,.433),Vector3(.281,.079,.134),lacquer,.019)
	for i in range(-1,2):
		m.box(Vector3(i*.088,.264,.524),Vector3(.067,.05,.188),SUN,.013)
	for p in [Vector3(-.919,.721,.777),Vector3(.919,.721,.777),Vector3(-.561,.721,-1.048)]:
		m.rod(p,p-Vector3.UP*.62,.119,INK,.063,12)
		m.rod(p-Vector3.UP*.077,p-Vector3.UP*.147,.128,red,-1.,12)
		m.rod(p-Vector3.UP*.601,p-Vector3.UP*.656,.081,GOLD,-1.,12)
		m.oval(p-Vector3.UP*.646,Vector3(.083,.069,.073),BRASS)

static func _trunk(m:Clay) -> void:
	var hide:=Color("c92b41")
	var seam:=Color("78183c")
	var edge:=Color("ff7652")
	m.box(Vector3(0,.321,0),Vector3(1.259,.562,.773),hide,.097)
	m.box(Vector3(0,.627,0),Vector3(1.263,.218,.779),edge,.057)
	m.box(Vector3(0,.72,0),Vector3(1.21,.101,.727),hide,.039)
	m.box(Vector3(0,.519,0),Vector3(1.274,.072,.788),seam,.029)
	m.box(Vector3(0,.518,0),Vector3(1.282,.035,.791),GOLD,.016)
	for s in [-1.,1.]:
		m.box(Vector3(s*.424,.405,0),Vector3(.145,.755,.814),seam,.05)
		m.box(Vector3(s*.424,.405,0),Vector3(.106,.771,.827),SUN,.039)
		for u in [-1.,1.]:
			m.box(Vector3(.57*s,.653,.311*u),Vector3(.153,.177,.163),GOLD,.034)
			m.box(Vector3(.57*s,.12,.311*u),Vector3(.148,.151,.159),SUN,.027)
			m.rod(Vector3(s*.424,.791,u*.259),Vector3(s*.424,.809,u*.259),.028,BRASS)
			m.rod(Vector3(s*.424,.326,u*.41),Vector3(s*.424,.326,u*.422),.031,BRASS)
		m.box(Vector3(.423*s,.51,.422),Vector3(.169,.192,.035),BRASS,.014)
		m.box(Vector3(.423*s,.514,.443),Vector3(.112,.152,.024),LIGHT,.012)
		m.box(Vector3(.423*s,.52,.457),Vector3(.058,.063,.012),INK,.005)
	m.box(Vector3(0,.527,.411),Vector3(.27,.198,.045),SUN,.017)
	m.rod(Vector3(.0,.551,.443),Vector3(.0,.551,.454),.053,INK,-1.,12)
	m.box(Vector3(.0,.5,.453),Vector3(.049,.079,.015),INK,.005)
	m.cord([Vector3(-.183,.311,.377),Vector3(-.151,.311,.525),Vector3(.151,.311,.525),Vector3(.183,.311,.377)],.041,INK)
	# Enamel clock medallion, a rail ticket and a brass luggage tag.
	m.rod(Vector3(0,.765,0),Vector3(0,.808,0),.272,SUN,-1.,18)
	m.rod(Vector3(0,.806,0),Vector3(0,.829,0),.236,NAVY,-1.,18)
	for i in 4:
		var a:=PI*.5*i+.405
		var v:=Vector3(cos(a),0,sin(a))
		var o:=Vector3(0,.836,0)
		var w:=v.cross(Vector3.UP)*.091
		m.face([o+w,o+v*.224,o-w],LIGHT if i%2==0 else WHITE,Vector3.UP)
	m.rod(Vector3(0,.838,0),Vector3(0,.862,0),.068,GOLD,-1.,12)
	m.box(Vector3(-.217,.816,-.184),Vector3(.238,.024,.164),DAWN,.006,Vector3(0,-.346,0))
	m.box(Vector3(-.25,.833,-.191),Vector3(.055,.012,.146),RED,.005,Vector3(0,-.346,0))
	m.box(Vector3(.285,.836,.243),Vector3(.168,.027,.254),LIGHT,.009,Vector3(0,-.39,0))
	m.rod(Vector3(.247,.85,.338),Vector3(.247,.87,.338),.032,BRASS)

# A fishmonger’s giant silver-blue tuna, fresh off the ice.
static func _tuna(m:Clay) -> void:
	var back:=Color("185c9e")
	var blue:=Color("29abe9")
	var silver:=Color("9beaef")
	var tail:=Color("2c66d9")
	var sideways:=Vector3(0.,0.,-PI*.5)
	m.loft(Vector3(0,.386,.0),[[-.714,.113,.102],[-.487,.271,.217],[-.232,.369,.284],[.041,.385,.311],[.344,.301,.263],[.611,.132,.139],[.681,.089,.088]],blue,sideways,.91,16)
	m.loft(Vector3(.0,.508,.0),[[-.618,.032,.059],[-.356,.194,.206],[-.037,.263,.286],[.249,.206,.251],[.521,.067,.126]],back,sideways,.92,16)
	m.loft(Vector3(.0,.271,.0),[[-.656,.026,.072],[-.449,.149,.191],[-.219,.229,.26],[.096,.254,.309],[.341,.192,.247],[.648,.064,.108]],silver,sideways,.86,14)
	m.loft(Vector3(-.697,.362,.0),[[-.037,.051,.051],[.0,.134,.127],[.067,.076,.095]],tail,sideways)
	for s in [-1.,1.]:
		m.loft(Vector3(-.669,.394,0),[[-.052,.102,.082],[.085,.124,.073,-.031,.0],[.261,.079,.051,-.151,.0],[.486,.009,.021,-.326,0]],tail,Vector3(PI if s<0 else 0,0,0),.83,8)
		m.oval(Vector3(.331,.499,.237*s),Vector3(.118,.137,.058),Color("ffda54"),Vector3(0,.449*s,0),.9,10)
		m.oval(Vector3(.334,.505,.269*s),Vector3(.083,.107,.053),INK,Vector3(.09,.49*s,0),.76,10)
		m.oval(Vector3(.338,.547,.309*s),Vector3(.029,.033,.019),WHITE,Vector3.ZERO,.88,8)
		m.oval(Vector3(.038,.438,.302*s),Vector3(.029,.179,.035),NAVY,Vector3(0.,0.,-.121))
		m.loft(Vector3(-.092,.423,.256*s),[[-.037,.079,.052],[.085,.117,.068],[.339,.025,.022]],back,Vector3(.479*s,0,1.994),.87,8)
		for i in 3:
			m.oval(Vector3(-.333+i*.128,.679,.15*s),Vector3(.029,.041,.121),AQUA,Vector3(.627*s,0,-.29),.78,8)
		m.oval(Vector3(.587,.431,.064*s),Vector3(.026,.022,.018),NAVY)
	m.loft(Vector3(-.126,.69,0),[[.0,.201,.063],[.075,.143,.046,-.038],[.246,.017,.018,-.052]],SUN,Vector3(0,0,.384),.91,8)
	m.oval(Vector3(.612,.344,0),Vector3(.107,.029,.135),INK,Vector3(0,0,.113))
	m.oval(Vector3(.613,.302,0),Vector3(.093,.039,.123),silver)
	# Tied sale tag near its tail.
	m.rod(Vector3(-.603,.387,0),Vector3(-.542,.387,0),.231,RED,.244,14)
	m.box(Vector3(-.552,.457,.238),Vector3(.22,.175,.039),DAWN,.014,Vector3(-.375,-.264,.334))
	m.box(Vector3(-.55,.468,.264),Vector3(.137,.05,.025),RED,.005,Vector3(-.375,-.264,.334))


static func _parcel(m:Clay) -> void:
	var paper:=Color("f0ab67")
	var edge:=Color("a76036")
	var size:=Vector3(1.083,.683,.847)
	m.box(Vector3(0,.347,0),size,paper,.057)
	m.box(Vector3(0,.628,0),Vector3(1.108,.146,.865),Color("ffd899"),.027)
	m.box(Vector3(0,.272,.0),Vector3(1.101,.151,.86),WHITE,.017)
	# Wrap-around diagonal airmail stripes on both ends and both sides.
	for s in [-1.,1.]:
		for j in 10:
			m.box(Vector3(-.466+.104*j,.271,.434*s),Vector3(.071,.151,.015),NAVY if j%2 else RED,.003,Vector3(0,0,-.462))
		for j in 8:
			m.box(Vector3(.554*s,.271,-.347+.101*j),Vector3(.015,.151,.067),NAVY if j%2 else RED,.003,Vector3(.462,0,0))
		m.box(Vector3(.051*s+.366*s,.361,.0),Vector3(.071,.712,.899),edge,.009)
		m.box(Vector3(.051*s+.366*s,.371,.0),Vector3(.048,.721,.91),RED,.008)
	m.box(Vector3(0,.36,0),Vector3(1.133,.709,.085),edge,.015)
	m.box(Vector3(0,.367,0),Vector3(1.149,.718,.053),RED,.012)
	m.box(Vector3(.017,.731,.009),Vector3(.597,.037,.49),WHITE,.014,Vector3(0,-.158,0))
	# Blue stamped envelope with red sealing wax.
	m.box(Vector3(.017,.756,.009),Vector3(.513,.026,.368),NAVY,.006,Vector3(0,-.158,0))
	m.box(Vector3(.017,.773,.009),Vector3(.459,.015,.302),Color("bceaff"),.005,Vector3(0,-.158,0))
	m.face([Vector3(-.191,.783,-.17),Vector3(-.015,.783,.065),Vector3(.252,.783,-.109)],NAVY,Vector3.UP)
	m.rod(Vector3(.02,.784,.025),Vector3(.02,.804,.025),.066,RED,-1.,10)
	m.box(Vector3(-.144,.479,.437),Vector3(.273,.164,.034),WHITE,.008,Vector3(0,0,.08))
	for j in 4:
		m.box(Vector3(-.226+j*.049,.475,.459),Vector3(.019,.112,.011),INK)
	m.rod(Vector3(.198,.463,.43),Vector3(.198,.463,.452),.086,RED,-1.,10)

static func _record(m:Clay) -> void:
	# Circular grooves, gold centre and a crimson paper sleeve on one corner.
	m.box(Vector3(0,.119,-.044),Vector3(1.115,.117,1.087),INK,.051,Vector3(.113,0.,.0))
	m.box(Vector3(0,.18,-.039),Vector3(1.036,.069,1.021),Color("96285f"),.018,Vector3(.113,0.,.0))
	var n:=Vector3(0.,.969,-.246)
	var center:=Vector3(0,.327,0.)
	var e:=Vector3(-.248,0.,0.)
	m.rod(center-n*.083,center,.52,BRASS,-1.,32)
	m.rod(center,center+n*.051,.518,GOLD,-1.,32)
	m.rod(center+n*.05,center+n*.066,.498,SUN,-1.,32)
	for i in 4:
		m.loop(center+n*.069,.266+.064*i,.012,GOLD,e,28)
	m.loop(center+n*.073,.488,.017,LIGHT,e,28)
	m.rod(center+n*.071,center+n*.086,.214,INK,-1.,24)
	m.rod(center+n*.086,center+n*.095,.164,RED,-1.,24)
	m.rod(center+n*.095,center+n*.11,.046,INK,-1.,12)
	var t:=Basis.from_euler(e)
	for s in [-1.,1.]:
		var q:Vector3=t.z*s
		m.face([center+n*.086+q*.202,center+n*.086+q*.463+t.x*.105,center+n*.086+q*.464-t.x*.018],LIGHT,n)
		m.box(Vector3(.45*s,.187,-.399*s),Vector3(.134,.036,.189),SUN,.012,e)
	m.box(Vector3(.353,.232,.443),Vector3(.312,.062,.199),RED,.013,Vector3(.115,-.578,0))
	m.box(Vector3(.353,.269,.443),Vector3(.246,.025,.059),WHITE,.008,Vector3(.115,-.578,0))

static func _pallet(m:Clay, size:float) -> void:
	m.box(Vector3(0,.094,0),Vector3(size,.146,size*.803),IRON,.03)
	for j in [-1.,0.,1.]:
		m.box(Vector3(size*.404*j,.067,0),Vector3(.147,.125,size*.841),INK,.015)
	m.box(Vector3(0,.181,0),Vector3(size*1.048,.081,size*.867),SILVER,.024)
	for j in 6:
		m.box(Vector3((j-2.5)*size*.158,.166,size*.438),Vector3(.089,.089,.021),SUN if j%2==0 else INK,.003,Vector3(0,0,-.391))

static func _engine(m:Clay) -> void:
	_pallet(m,1.282)
	m.box(Vector3(0,.47,.0),Vector3(.865,.557,.854),IRON,.067)
	m.box(Vector3(0,.539,.0),Vector3(.922,.343,.872),RED,.038)
	for s in [-1.,1.]:
		var x:float=s*.289
		m.box(Vector3(x,.736,0),Vector3(.377,.317,.947),SILVER,.035,Vector3(0,0,-s*.502))
		m.box(Vector3(x+s*.07,.866,0),Vector3(.41,.143,.956),RED,.033,Vector3(0.,0,-s*.502))
		for j in 4:
			var z:=.193*(j-1.5)
			m.rod(Vector3(x,.483,z),Vector3(x+s*.262,.54,z),.07,INK)
			m.rod(Vector3(x+s*.262,.54,z),Vector3(x+s*.336,.716,z),.072,SILVER)
			m.rod(Vector3(x+s*.336,.72,z),Vector3(x+s*.342,.756,z),.053,INK)
			m.box(Vector3(x+s*.036,.945,z),Vector3(.319,.032,.036),SUN,.009,Vector3(0,0,-s*.502))
	m.rod(Vector3(.0,.504,.442),Vector3(.0,.504,.528),.24,Color("24263a"),-1.,16)
	m.rod(Vector3(.0,.504,.525),Vector3(.0,.504,.578),.185,Color("7e98be"),-1.,16)
	m.rod(Vector3(.0,.504,.574),Vector3(.0,.504,.592),.117,INK,-1.,12)
	m.rod(Vector3(.0,.894,.0),Vector3(.0,1.,.0),.211,INK,-1.,16)
	m.box(Vector3(0,1.094,.0),Vector3(.421,.307,.417),SILVER,.052)
	m.box(Vector3(.0,1.087,.207),Vector3(.349,.197,.068),INK,.022)
	for j in range(-1,2):
		m.rod(Vector3(j*.107,1.081,.24),Vector3(j*.107,1.081,.257),.044,RED)
	m.box(Vector3(.0,1.26,.0),Vector3(.326,.029,.222),INK,.01)
	for j in 3:
		m.box(Vector3(.092*(j-1),1.277,0),Vector3(.04,.016,.172),WHITE,.004)
	m.cord([Vector3(.0,.902,-.28),Vector3(.03,1.093,-.399),Vector3(.357,1.08,-.447),Vector3(.445,.871,-.365)],.04,SUN)


static func _ingots(m:Clay) -> void:
	_pallet(m,1.)
	for layer in 3:
		var count:=3-layer
		for k in count:
			var x:float=(k-(count-1)*.5)*.318
			var y:=.207+.176*layer
			m.loft(Vector3(x,y,0),[[.0,.158,.394],[.126,.129,.353],[.177,.111,.331]],SUN,Vector3.ZERO,.255,12)
			m.box(Vector3(x,y+.174,.0),Vector3(.213,.024,.621),LIGHT,.005)
			m.box(Vector3(x,y+.189,.085),Vector3(.115,.018,.175),GOLD,.004)
			for j in range(-1,2):
				m.box(Vector3(x+j*.036,y+.203,.081),Vector3(.018,.009,.104),SUN)
			m.rod(Vector3(x,y+.076,.372),Vector3(x,y+.081,.386),.047,BRASS,-1.,8)
	for s in [-1.,1.]:
		m.cord([Vector3(-.491,.183,.223*s),Vector3(-.455,.32,.223*s),Vector3(-.116,.786,.223*s),Vector3(.116,.786,.223*s),Vector3(.455,.32,.223*s),Vector3(.491,.183,.223*s)],.027,RED)

static func _clock(m:Clay) -> void:
	# Gilt mantel clock with enamel dial, pendulum and two exposed gears.
	m.box(Vector3(0,.102,0),Vector3(1.171,.198,.584),BRASS,.06)
	m.box(Vector3(0,.193,0),Vector3(1.117,.071,.554),SUN,.023)
	m.box(Vector3(0,.282,0),Vector3(.965,.149,.399),INK,.027)
	for s in [-1.,1.]:
		m.rod(Vector3(.407*s,.202,0),Vector3(.407*s,.708,0),.088,GOLD,-1.,12)
		m.rod(Vector3(.407*s,.66,0),Vector3(.407*s,.72,0),.101,LIGHT,-1.,12)
		_gear(m,Vector3(.446*s,.412,.232),.149)
	var n:=Vector3(0,.602,.798)
	var center:=Vector3(0,.74,.045)
	m.rod(center-n*.182,center+n*.152,.499,GOLD,-1.,24)
	m.rod(center+n*.152,center+n*.195,.48,LIGHT,-1.,24)
	m.rod(center+n*.195,center+n*.2,.441,INK,-1.,24)
	m.rod(center+n*.201,center+n*.212,.387,DAWN,-1.,24)
	for j in 12:
		var a:=TAU*float(j)/12.
		var arm:=Vector3(sin(a),.798*cos(a),-.602*cos(a))
		m.rod(center+n*.224+arm*(.278 if j%3==0 else .318),center+n*.224+arm*.361,.023,BRASS if j%3 else INK)
	m.rod(center+n*.242,center+n*.242+Vector3(.116,.122,-.092),.037,INK)
	m.rod(center+n*.242,center+n*.242+Vector3(-.255,.092,-.069),.029,INK)
	m.rod(center+n*.243,center+n*.266,.062,RED,-1.,12)
	m.rod(center+n*.232,center+n*.232+Vector3(.09,-.186,.143),.011,RED)
	m.rod(Vector3(0,1.11,-.139),Vector3(0,1.262,-.177),.069,GOLD)
	m.oval(Vector3(0,1.27,-.163),Vector3(.116,.064,.087),SUN)
	m.loop(Vector3(0,1.36,-.181),.097,.025,LIGHT,Vector3(1.25,0,0))

static func _gear(m:Clay,p:Vector3,r:float) -> void:
	m.rod(p,p+Vector3.BACK*.046,r*.85,SUN,-1.,12)
	m.rod(p+Vector3.BACK*.046,p+Vector3.BACK*.052,r*.411,BRASS,-1.,10)
	for j in 8:
		var a:=TAU*j/8.
		m.box(p+Vector3(r*cos(a),r*sin(a),.016)*.906,Vector3(r*.41,r*.35,.052),GOLD,.006,Vector3(0,0,a))

