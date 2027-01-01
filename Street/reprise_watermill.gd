extends "res://reprise_set.gd"

## The sushi boats now service a pair of granaries at dusk. Low dark
## planks let the flour marks and the three ducklings read in motion.
const Mill=preload("res://tide_farm.gd")
const Fish=preload("res://tide_palace.gd")
const GLOW=preload("res://reprise_fireflies.gdshader")
const OAK:="58312c"
const TEAK:="8f4326"
const AMBER_WOOD:="ce7639"
const HULL:="233748"
const BLUE_TILE:="245e78"
const COUPE:="498ba1"
const LINEN_WHITE:="ffefbd"
const COPPER_RED:="b4362d"
const SALMON:="ee5a34"
const REED:="caa64c"
const STRAW:="f8cc63"
const LIME:="7bb24b"
const POND:="165953"
var _mill
var _fish

func edge(g:Geo) -> void:
	_mill=borrow(Mill)
	_fish=borrow(Fish)
	_lips(g)
	_rice_roof(g)
	for s:float in [-1.,1.]:
		g.push(-.05+13.461*s,.0,.345,Vector3(.0,-90.*s,.0))
		_channel(g,s)
		g.pop()
	_barges(g)
	_fireflies(g)
	light(-10.36,2.242,-3.541,"ff942a",3.125,4.667)
	light(9.367,2.257,-3.672,"ffb348",1.654,4.137)
	light(.082,2.121,-6.782,"ffac46",1.831,4.212)
	light(5.92,1.723,4.411,"ffb043",2.173,3.417)
	light(-6.922,1.923,.123,"33e3cb",1.844,4.241)

func _lips(g:Geo) -> void:
	# Each short lip starts on dry boards. The three long ways onto the
	# moving island are separate mechanical pieces.
	for i in Atlas.LANDINGS.size():
		var lips:Rect2=Atlas.LANDINGS[i]
		var center:=lips.get_center()
		var yaw:float=[90.,.0,-90.][i]
		g.push(center.x,.0,center.y,Vector3(0.,yaw,.0))
		g.box(.0,-.076,.0,1.421,.136,.33,HULL,S)
		for j in 5:
			var x:float=(j-2)*.283
			g.box(x,.001,.0,.275,.024,.326,AMBER_WOOD if j%2 else "c36a32",S)
			g.tube(x,.013,.074,.061,.013,.061,BRONZE,S)
		g.box(.0,-.063,.158,1.421,.072,.027,REED,S)
		g.pop()
	for j in 48:
		var a:float=(j+.5)*TAU/48.
		# Iron dowels below the ring flash between paddle ripples.
		var p:=Atlas.MILL_CENTER+Vector2(sin(a),cos(a))*5.269
		g.push(p.x,-.109,p.y,Vector3(.0,rad_to_deg(a),.0))
		g.box(.0,.0,.0,.672,.169,.062,OAK,S)
		g.box(-.293,.0,-.042,.063,.166,.049,REED,M)
		g.pop()

func _fireflies(g:Geo) -> void:
	var item:=MultiMeshInstance3D.new()
	item.name="Marsh lights"
	var points:=MultiMesh.new()
	var plane:=QuadMesh.new()
	plane.size=Vector2.ONE
	points.mesh=plane
	points.transform_format=MultiMesh.TRANSFORM_3D
	points.use_custom_data=true
	points.instance_count=89
	for i in points.instance_count:
		var x:float=(13.368+rng.randf_range(-.83,.84))*(1. if i%2==0 else -1.)
		var z:=rng.randf_range(-7.619,7.803)
		if i%3==0:
			x=rng.randf_range(-12.54,12.57)
			z=8.872+rng.randf_range(.0,1.236)
		var pos:=Vector3(x,rng.randf_range(.387,1.891),z)
		points.set_instance_transform(i,Transform3D(Basis.IDENTITY,pos))
		points.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf_range(.156,.47)))
	var mat:=ShaderMaterial.new()
	mat.shader=GLOW
	_materials.append(mat)
	item.multimesh=points
	item.material_override=mat
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.extra_cull_margin=.651
	g.parent.add_child(item)

func _rice_roof(g:Geo) -> void:
	# A bowed fish-market roof over the boats along the north wharf.
	g.box(.0,-.083,-7.833,25.951,.541,.788,OAK,S)
	g.box(.0,.193,-7.579,25.94,.172,.251,TEAK,S)
	for k in 7:
		var x:float=(k-3)*3.86
		g.tube(x,.923,-7.726,.178,1.86,.177,OAK)
		g.tube(x,.368,-7.727,.233,.217,.235,HULL,S)
		g.tube(x,.517,-7.727,.232,.072,.228,GOLD,S)
		if k<6:
			g.box(x+1.933,1.393,-7.74,3.956,.127,.143,TEAK)
			g.box(x+1.931,.634,-7.931,3.861,1.059,.089,BLUE_TILE,S)
			for j in 9:
				var u:float=x+.221+j*.427
				g.box(u,.779,-7.874,.369,.88,.052,LINEN_WHITE if j%2 else REED,F)
				g.box(u,.841,-7.841,.351,.045,.042,TEAK,S)
			g.push(x+1.931,1.62,-7.907)
			_fish._lantern(g,.801,k%2==1)
			g.pop()
		g.gem(x,1.783,-7.728,.24,.511,.24,REED,S)
	for j in 5:
		var x:float=(j-2)*3.86
		g.box(x,1.641,-8.244,.149,.151,1.493,OAK,S)
	g.box(.0,.762,-8.47,18.424,1.642,.678,HULL,S)
	g.push(.0,1.696,-8.891)
	eave(g,18.617,1.253,.409,BLUE_TILE,REED,OAK)
	g.pop()
	for s:float in [-1.,1.]:
		g.push(4.229*s,1.373,-7.851,Vector3(-19.,0.,s*4.5),Vector3.ONE*.768)
		_fish._carp(g,-s,s<0.)
		g.pop()
	# Old grain crest turned into the grist mill's gilded altar piece.
	g.push(.0,1.51,-7.759,Vector3(-18.,.0,.0))
	g.tube(.0,.0,.0,2.309,.159,2.305,HULL,S,FRONT)
	g.tube(.0,.0,.088,2.145,.11,2.139,GOLD,S,FRONT)
	g.tube(.0,.0,.154,1.983,.058,1.983,COPPER_RED,S,FRONT)
	for k in 3:
		g.push((k-1)*.287,-.091,.233,Vector3(.0,.0,(1-k)*24.))
		g.tube(.0,.0,.0,.041,1.061,.042,REED,S)
		for s:float in [-1.,1.]:
			for j in 4:
				leaf(g,.077*s,.043+.166*j,.018,.134,.279,.095,STRAW,Vector3(.0,.0,-s*33.),S)
		g.pop()
	g.box(.0,-.352,.288,.773,.087,.079,HONEY,M)
	g.pop()

func _channel(g:Geo,s:float) -> void:
	g.box(.0,-.063,.68,15.938,.493,.313,OAK,S)
	g.box(.0,.191,.684,15.917,.104,.282,REED,S)
	for i in 7:
		var x:float=(i-3)*2.56
		g.tube(x,.264,.644,.364,1.013,.378,OAK,S)
		g.tube(x,.661,.644,.409,.119,.403,TEAK,S)
		g.tube(x,.746,.644,.371,.083,.369,STRAW,S)
		if i<6:rope(g,Vector3(x,.548,.631),Vector3(x+2.56,.548,.631),.264,.061,REED,S,8)
		var u:float=x+.497*s
		g.orb(u,-.104,-.023,.854,.698,1.037,POND,S)
		sprig(g,u,.003,-.138,.911,LIME,IVY,8)
		if i%2==0:
			g.push(x,1.904,.104)
			g.tube(.0,-.121,.0,.446,.197,.44,TEAK,S)
			g.tube(.0,-1.134,.0,.097,1.943,.096,HULL,M)
			_fish._lantern(g,.867,i%3==0)
			g.pop()
		else:
			_mill._sunflower(g,u,.111,-.049,1.063)
		if i<6:
			for k in 3:
				var a:=rng.randf_range(.104,.257)
				var xx:=x+.713+.571*k
				var z:=rng.randf_range(-.83,.11)
				g.tube(xx,-.139,z,a*3.2,.063,a*3.07,FERN if k%2 else LIME,S)
				if k==1:lotus(g,xx,-.121,z,a*2.674,BONE,false)

func _barges(g:Geo) -> void:
	g.box(.0,-.18,8.219,25.77,.514,.317,OAK,S)
	g.box(.0,.097,8.213,25.87,.082,.336,TEAK,S)
	for k in 3:
		var x:float=(k-1)*8.713
		var hull:=group(g,"Rice barge",Vector3(x,.0,9.737),Vector3(0.,(k-1)*-2.117,0.))
		var tint:String=[COPPER_RED,BLUE_TILE,POND][k]
		var profile:=PackedVector2Array([Vector2(-4.132,.0),Vector2(-3.096,.842),Vector2(-2.569,1.037),
			Vector2(2.946,1.037),Vector2(3.641,.634),Vector2(3.94,.0),
			Vector2(3.641,-.633),Vector2(2.946,-1.037),Vector2(-2.569,-1.037),Vector2(-3.096,-.842)])
		plate(hull,"rice_boat",profile,Vector3(.0,-.044,.0),Vector3(1.,1.,.548),tint,S,TOP)
		plate(hull,"rice_boat",profile,Vector3(.0,.171,.0),Vector3(1.012,1.021,.114),APRICOT,S,TOP)
		plate(hull,"rice_boat",profile,Vector3(.0,.238,.0),Vector3(.913,.844,.1),OAK,S,TOP)
		for i in 10:
			hull.box((i-4.5)*.579,.304,.0,.549,.052,1.611,AMBER_WOOD,S)
		for i in 2:
			_mill._bale(hull,.846+i*1.297,.337,.0,1.241,.678,1.547)
		for j in 3:
			_sack(hull,-2.822,.318,(j-1)*.439,.469)
		for s:float in [-1.,1.]:
			for sz:float in [-1.,1.]:
				hull.tube(-1.288+s*1.123,.793,sz*.693,.089,.896,.091,TEAK,S)
			hull.tube(.0,.347,s*.907,.108,5.473,.114,tint,S,SIDE)
			hull.tube(2.968,.521,s*.427,.129,.557,.128,TEAK,S)
			hull.orb(2.967,.846,s*.427,.246,.267,.244,STRAW,L)
		for i in 10:
			var x0:float=-1.293+(i-4.5)*.263
			for sz:float in [-1.,1.]:
				hull.box(x0,1.269,.445*sz,.27,.115,1.054,tint if i%2 else STRAW,F,Vector3(19.*sz,.0,.0))
		hull.tube(-1.29,1.445,.0,.131,2.74,.133,OAK,S,SIDE)
		hull.rod(Vector3(2.447,.672,.703),Vector3(4.364,.194,-.89),.081,LINEN_WHITE,S)
		hull.flush()
		sway(hull,Vector3.BACK,.621,1.341,k*1.27,Vector3(.019,.046,.011))
		g.tube(x+1.241,.153,8.341,.298,.646,.296,OAK,S)
		rope(g,Vector3(x+1.24,.443,8.361),Vector3(x+2.97,.478,9.311),.173,.059,STRAW,S)

func _sack(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.turned("ricebag",[[.0,.0],[.384,.0],[.501,.157],[.49,.586],[.414,.69],[.463,.807],
		[.422,.841],[.374,.719],[.0,.719]],Vector3.ZERO,Vector3.ONE,"cf9f5f",F)
	g.hoop(.0,.741,.0,.962,.068,.966,OAK,S,Vector3.ZERO,true)
	g.orb(.0,.741,.0,.844,.331,.845,LINEN_WHITE,S)
	for k in 8:
		var a:float=k*2.744
		var r:float=k*.047
		g.orb(cos(a)*r,.883-.057*r,sin(a)*r,.079,.066,.152,STRAW if k%4==2 else IVORY,S,Vector3(0.,k*81.,.0))
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:_wheelhouse(g,w,d)
		1:_grain_store(g,w,d)
		2:_husker(g,w,d)

func _wheelhouse(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.333,HULL,POND,TEAK)
	g.box(.0,1.264,-1.038,w-.194,2.134,1.67,OAK,S)
	g.box(.0,1.413,-.178,w-.402,1.158,.107,LINEN_WHITE,L)
	for j in 9:g.box((j-4)*.287,1.387,-.093,.064,1.348,.114,TEAK,S)
	g.push(.0,2.076,-.978)
	eave(g,3.086,1.657,.576,BLUE_TILE,REED,OAK)
	g.pop()
	g.box(.0,.323,.893,2.9,.151,1.853,"156574",V)
	for s:float in [-1.,1.]:
		g.box(1.117*s,1.164,.394,.221,1.872,.306,TEAK,S,Vector3(.0,.0,-s*10.))
		g.box(1.182*s,.598,.964,.157,.692,1.587,OAK,S)
		_mill._sunflower(g,1.127*s,.456,1.516,.739)
	g.box(.0,1.764,.129,2.511,.296,.22,OAK,S)
	g.tube(.0,1.759,.488,.285,1.466,.286,BRONZE,M,FRONT)
	var wheel_g:=group(g,"Paddle wheel",Vector3(-.031,1.783,.892),Vector3(-21.,-9.,.0))
	for s:float in [-1.,1.]:
		wheel_g.hoop(0,0,s*.304,2.627,.162,2.637,TEAK,S,FRONT)
		wheel_g.hoop(0,0,s*.361,2.458,.069,2.462,REED,S,FRONT,true)
		wheel_g.hoop(0,0,s*.359,1.614,.123,1.614,OAK,S,FRONT,true)
	for j in 14:
		wheel_g.push(.0,.0,.0,Vector3(.0,.0,j*360./14.))
		wheel_g.box(.0,1.323,.0,.444,.159,.848,AMBER_WOOD,S,Vector3(0.,0.,13.))
		wheel_g.box(.196,1.268,.0,.093,.247,.841,TEAK,S,Vector3(0.,0.,13.))
		wheel_g.box(.0,.692,.267,.097,1.149,.143,TEAK,S)
		wheel_g.tube(.0,1.221,.422,.078,.079,.077,GOLD,S,FRONT)
		wheel_g.pop()
	wheel_g.tube(.0,.0,.0,.648,.927,.648,TEAK,S,FRONT)
	wheel_g.tube(.0,.0,.493,.512,.126,.512,REED,M,FRONT)
	wheel_g.gem(.0,.0,.596,.363,.216,.36,HULL,M,FRONT)
	wheel_g.flush()
	wheel_g.parent.scale=Vector3.ONE*1.084
	spin(wheel_g,Vector3.BACK,-.648)
	motes(g,SPRAY,Vector3(.41,.326,1.448),Vector3(.166,.059,.156),19,.042,.142,.487)

func _grain_store(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.413,HULL,OAK,AMBER_WOOD)
	g.box(.0,1.083,-.576,w-.23,1.462,d-.958,TEAK,S)
	g.box(.0,1.174,.473,w-.517,1.109,.089,STRAW,F)
	for k in 8:
		var x:float=(k-3.5)*.64
		g.box(x,1.037,.544,.109,1.544,.109,OAK,S)
		if k%2==0:
			g.box(x+.312,1.223,.576,.477,.311,.094,LINEN_WHITE,L)
	for s in [-1.,1.]:
		g.push(1.967*s,1.923,.837)
		_fish._lantern(g,.677,true)
		g.pop()
	g.push(.0,1.844,-.333)
	eave(g,w-.123,d-.324,.364,BLUE_TILE,STRAW,OAK)
	g.pop()
	for k in 3:_sack(g,(k-1)*.827,.426,1.01,.836)
	g.push(.0,2.176,.927,Vector3(-26.,.0,.0),Vector3(.496,.493,.52))
	_fish._carp(g,-1.,false)
	g.pop()

func _husker(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.388,HULL,OAK,AMBER_WOOD)
	var base:=d*.211
	g.push(.0,.377,-base)
	for s:float in [-1.,1.]:
		g.box(1.471*s,.818,.0,.289,1.612,1.871,TEAK,S)
		g.box(1.458*s,1.516,.0,.374,.203,1.959,STRAW,S)
	g.tube(.0,.731,.0,2.74,.413,2.743,BRONZE,S)
	g.tube(.0,.933,.0,2.692,.127,2.714,HULL,S)
	var runner:=group(g,"Runner stone",Vector3(.0,1.081,.0))
	runner.tube(.0,.0,.0,2.446,.303,2.447,"83988a",S)
	runner.tube(.0,.147,.0,2.369,.064,2.367,"c8c3a2",S)
	runner.tube(.0,.213,.0,.568,.317,.567,TEAK,S)
	runner.box(.0,.448,.0,2.681,.164,.176,AMBER_WOOD,S)
	for k in 12:
		runner.push(.0,.0,.0,Vector3(.0,30.*k,.0))
		runner.box(.831,.189,.0,.627,.029,.061,"ad9e85",S,Vector3(0.,24.,0.))
		runner.pop()
	runner.flush()
	spin(runner,Vector3.UP,1.206)
	g.pop()
	for j in 3:
		var x:float=(j-1)*1.164
		_mill._bale(g,x,.423,.76,1.102,.749,1.012)
		_sack(g,x,.427,1.822,1.066)
		if j==1:_sack(g,x,1.187,.72,.789)
		else:_mill._sunflower(g,x,1.189,.76,.656)
	for side:float in [-1.,1.]:
		g.push(1.692*side,2.207,-1.324)
		g.tube(.0,-.931,-.078,.071,1.866,.074,OAK)
		_fish._lantern(g,.727,side>0.)
		g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,HULL,TEAK,AMBER_WOOD,.571)
	if index==0:
		_mill._bale(goods,0.,.584,.0,w-.122,.568,d-.291)
		_mill._bale(goods,.0,1.153,.0,w*.74,.496,d*.587)
	else:
		for i in 3:
			var x:float=(i-1)*.7
			goods.orb(x,.997,.0,.709,.882,.779,LIME if i%2 else REED,S)
			for j in 5:
				goods.hoop(x,.991,.0,.751,.031,.908,IVY if i%2 else AMBER_WOOD,S,Vector3(0,j*36.,90.),true)
			goods.tube(x+.026,1.452,.0,.073,.143,.066,OAK,S,Vector3(.0,.0,-21.))




