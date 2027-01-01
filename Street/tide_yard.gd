extends "res://tide_set.gd"

## A submarine is being overhauled above the dry dock. Opposed welding
## arms work on the casing, with small deterministic showers of sparks.
const STEEL_BLUE:="415877"
const STEEL_ROOF:="263950"
const FLARE:="ff7729"
const TEETH:="e9a22f"
const ROYAL:="224875"
const SAFETY:="e4482d"
const BULKHEAD:="162336"
const PILOT:="66def9"
const GRILL:="111c2a"
const GALV:="8da7b3"
const HOSE:="314354"
const PRIMER:="a34032"
var _arcs:Array=[]

func animate(t:float) -> void:
	super.animate(t)
	for part in _arcs:
		var dt:float=t+part[2]
		var burst:=smoothstep(.016,.309,sin(dt*2.682)+.17*sin(dt*6.18))
		part[0].light_energy=.182+burst*(1.285+.284*sin(dt*23.1))
		part[1].visible=burst>.51

func edge(g:Geo) -> void:
	g.push(.0,-.173,.0)
	g.box(.0,.056,-8.383,25.673,.951,1.921,BULKHEAD,S)
	g.box(.0,.328,-7.576,25.727,.659,.213,STEEL_BLUE,M)
	g.box(.0,.197,-7.479,25.713,.384,.143,PRIMER,M)
	for i in 15:
		var x:float=(i-7)*1.671
		g.box(x,.531,-7.473,1.594,.421,.144,GRILL,M)
		for k in 5:g.box(x+(k-2)*.258,.542,-7.402,.111,.345,.067,STEEL_BLUE,M,Vector3(0.,0.,17.))
		g.box(x,.759,-7.418,1.458,.052,.078,PILOT,L)
		g.tube(x+.837,1.49,-8.579,.19,2.878,.182,STEEL,M)
	g.pop()
	g.tube(0,2.839,-8.513,.221,25.926,.223,FLARE,S,SIDE)
	# Recessed service lamps stay within 13 mm of the northwest lining.
	g.push(0,0,-4.5,Vector3.ZERO,Vector3(1.,1.,.079))
	g.push(0,0,4.5)
	for j in 12:
		var x:float=(j-5.5)*1.361
		g.box(x,-.359,-4.463,1.286,.491,.047,STEEL_ROOF,M)
		g.box(x,-.35,-4.421,1.091,.126,.053,GRILL,M)
		g.box(x,-.345,-4.395,.966,.074,.032,PILOT,L)
		g.box(x-.591,-.343,-4.38,.073,.437,.084,HOSE,M)
		for k in 3:g.box(x+(k-1)*.311,-.347,-4.361,.043,.165,.046,BULKHEAD,M)
	g.pop()
	g.pop()
	for side:float in [-1.,1.]:
		for j in 3:
			var x:=side*(10.831+j*.693)
			g.tube(x,1.274,-8.538,.45,3.125,.452,STEEL_BLUE if j==1 else FLARE,S)
			g.bend(Vector3(x,2.731,-8.058),Vector3(.0,.0,.482),Vector3(.0,.477,.0),0.,PI,.446,STEEL_BLUE if j==1 else FLARE,S,9)
			g.tube(x,2.56,-7.594,.474,.46,.477,GALV,M)
		g.soft(side*12.824,1.163,-7.877,1.756,2.696,1.813,ROYAL,S)
		g.box(side*12.822,2.526,-7.889,1.632,.143,1.733,TEETH,S)
		_vent(g,side*12.866,2.57,-7.901,1.411,side)
	for side:float in [-1.,1.]:
		g.push(side*13.634,-.071,.357,Vector3(0,-90.*side,0))
		_cradles(g,side)
		g.pop()
		g.push(side*8.843,0,-7.868)
		_hoist(g,side)
		g.pop()
		_welder(g,side)
	_submarine(g)
	_catwalk(g)
	light(-4.471,1.863,-6.616,"ff904b",1.697,4.529)
	light(3.791,2.016,-6.191,"69dcff",1.941,4.923)
	light(-9.483,1.597,2.593,"468bea",1.819,4.153)

func _submarine(g:Geo) -> void:
	# The dry dock's namesake. Its elliptical pressure hull is clamped on
	# blue steel stands rather than floating in the water below the glass.
	g.push(-.319,1.244,-8.238,Vector3(-10.,0.,0.),Vector3(1.,.927,.776))
	g.turned("pressure_hull",[[.0,-7.052],[.358,-6.766],[.547,-6.221],[.874,-5.163],[.991,-3.741],
		[1.042,-1.431],[1.032,4.127],[1.011,4.504]],
		Vector3.ZERO,Vector3(1.,1.,1.),"aa3d2c",S,Vector3(0,0,-90.))
	g.turned("sonar_dome",[[1.011,4.504],[.981,5.013],[.928,5.437],[.806,5.871],
		[.651,6.168],[.45,6.405],[.243,6.566],[.094,6.619],[.0,6.625]],
		Vector3.ZERO,Vector3.ONE,FLARE,S,Vector3(0,0,-90.))
	g.box(-.749,.08,.963,9.186,.213,.083,BULKHEAD,S)
	for side in [-1.,1.]:
		var x0:float=side*2.926
		g.soft(x0,.798,.186,1.633,.414,.784,STEEL_ROOF,S)
		g.soft(x0,.971,.186,1.499,.257,.668,GALV,M)
		for j in 6:g.box(x0+(j-2.5)*.208,1.102,.186,.113,.061,.498,GRILL)
		g.box(x0,-.454,.943,1.246,.137,.116,TEETH,S)
	g.box(-.749,.113,1.014,9.196,.067,.036,IVORY,S)
	for j in 9:
		var x:float=(j-4)*1.126
		var radius:=2.052 if j>0 else 1.864
		g.tube(x,0,0,radius+.038,.083,radius+.052,STEEL_ROOF,M,SIDE)
		for k in 6:
			var a:float=(k-2.5)*.49
			g.gem(x,radius*.515*sin(a),radius*.519*cos(a),.082,.084,.082,GALV,M,Vector3(90.-rad_to_deg(a),0,0))
	for j in 7:
		var x:float=(j-3)*1.126+.566
		portal(g,x,.216,1.001,.517,TEETH,PILOT)
	g.soft(-1.257,1.082,-.061,2.193,.797,1.317,STEEL_BLUE,S)
	g.box(-1.257,1.249,.617,1.729,.207,.144,GRILL,S)
	for j in 4:g.box(-1.262+(j-1.5)*.419,1.253,.696,.308,.122,.074,PILOT,L)
	g.box(-1.257,1.527,-.054,2.264,.123,1.378,TEETH,S)
	g.tube(-1.653,1.852,.213,.127,.597,.125,STEEL,M)
	g.orb(-1.658,2.161,.218,.151,.174,.148,SAFETY,L)
	for s in [-1.,1.]:
		g.soft(-5.937,s*.55,.0,1.351,1.061,.213,STEEL_ROOF,S,Vector3(0,0,s*27.))
		g.box(-6.063,s*.862,0,.807,.16,.239,TEETH,S,Vector3(0,0,s*27.))
	g.tube(-7.296,0,0,.238,.887,.233,GALV,M,SIDE)
	var screw:=group(g,"Propeller",Vector3(-7.251,.0,.0),Vector3(.0,-38.,.0))
	for k in 5:
		var a:float=TAU*k/5
		screw.orb(.0,.546*cos(a),.546*sin(a),.188,.858,.316,TEETH,S,Vector3(rad_to_deg(a),23.,0))
	screw.orb(.0,.0,.0,.393,.437,.437,STEEL_ROOF,S)
	screw.flush()
	spin(screw,Vector3.RIGHT,1.732)
	g.pop()

func _hoist(g:Geo,side:float) -> void:
	for s in [-1.,1.]:
		g.box(s*.602,1.44,0,.183,2.904,.319,FLARE,S)
		g.box(s*.602,.251,0,.347,.492,.538,STEEL_ROOF,M)
	for i in 5:
		var y:float=.436+i*.486
		var dir:float=-1. if i%2 else 1.
		g.rod(Vector3(-.606,y,0),Vector3(.606,y+.464*dir,0),.069,TEETH,M)
	g.soft(.0,2.767,.0,1.731,.339,.717,STEEL_BLUE,S)
	g.soft(.0,2.857,.012,1.771,.166,.759,FLARE,S)
	var drum:=group(g,"Hoist drum",Vector3(.0,2.362,.197))
	gear(drum,.0,.0,.0,.969,16,TEETH)
	drum.flush()
	sway(drum,Vector3.BACK,18.7,1.577,side)
	for k in 2:
		g.rod(Vector3(-side*.25,2.23,.241+k*.178),Vector3(-side*.25,.703,.241+k*.178),.033,GALV,M)

func _welder(g:Geo,side:float) -> void:
	var x:float=side*6.382-.31
	var y:=1.171 if side<0. else 1.379
	var z:=-7.316
	g.push(x,y,z)
	g.rod(Vector3(side*2.212,1.092,.071),Vector3(side*.527,.781,.023),.14,STEEL,M)
	g.rod(Vector3(side*.542,.792,.049),Vector3(.0,.0,0),.129,STEEL_ROOF,M)
	g.tube(side*.556,.796,.116,.334,.247,.335,TEETH,S,FRONT)
	g.tube(side*.556,.796,.254,.166,.057,.167,GRILL,M,FRONT)
	g.orb(side*.073,.095,0,.156,.167,.124,PILOT,L)
	var light0:=light(x,y+.051,z+.315,"7addea",1.332,2.474)
	var spark:=group(g,"Weld arc")
	spark.orb(0,.0,.0,.198,.198,.189,"affcff",Geo.BULB)
	spark.flush()
	var shift:=.744 if side<0. else 1.977
	_arcs.append([light0,spark.parent,shift])
	var dots:=MultiMesh.new()
	var quad:=QuadMesh.new()
	quad.size=Vector2.ONE
	dots.mesh=quad
	dots.transform_format=MultiMesh.TRANSFORM_3D
	dots.use_custom_data=true
	dots.instance_count=29
	for k in dots.instance_count:
		dots.set_instance_transform(k,Transform3D(Basis.IDENTITY,g.offset))
		dots.set_instance_custom_data(k,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	var item:=MultiMeshInstance3D.new()
	item.multimesh=dots
	item.extra_cull_margin=3.
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://tide_weld.gdshader")
	mat.set_shader_parameter("shift",shift)
	item.material_override=mat
	g.parent.add_child(item)
	_materials.append(mat)
	g.pop()

func _cradles(g:Geo,side:float) -> void:
	g.box(0,.043,0,16.09,.497,1.887,BULKHEAD)
	g.box(0,.307,.843,16.084,.189,.189,TEETH,S)
	for j in 7:
		var x:float=(j-3)*2.273
		g.soft(x,.446,-.157,2.191,.577,1.467,STEEL_ROOF,M)
		g.box(x,.721,.529,2.011,.235,.131,GALV,M)
		for k in 3:
			g.tube(x,.769,-.719+k*.381,.312,1.973,.309,FLARE if k==1 else STEEL_BLUE,S,SIDE)
			for dir in [-1.,1.]:g.tube(x+dir*.722,.769,-.719+k*.381,.343,.096,.346,GALV,M,SIDE)
		if j%3==0:
			g.soft(x,.903,-.261,1.569,.382,1.176,STEEL,S)
			_vent(g,x,1.138,-.262,.927,side)
		else:
			g.box(x,.963,-.266,.162,.113,1.518,GRILL,S)
			g.box(x,1.047,-.267,.081,.059,1.371,PILOT,L)
	g.rod(Vector3(-7.947,.693,.791),Vector3(7.947,.693,.791),.072,TEETH,M)
	for i in 12:
		g.tube((i-5.5)*1.417,.52,.779,.071,.517,.067,TEETH,M)

func _vent(g:Geo,x:float,y:float,z:float,d:float,side:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.tube(0,.041,0,.997,.197,.997,GRILL,M)
	g.hoop(0,.147,0,1.,.117,1.,GALV,M,Vector3.ZERO,true)
	var rotor:=group(g,"Turbine",Vector3(.0,.168,0))
	for j in 6:
		var a:float=TAU*j/6
		rotor.orb(.268*cos(a),.0,.268*sin(a),.354,.103,.147,STEEL,M,Vector3(16.,-rad_to_deg(a)+15.,0))
	rotor.tube(0,.037,0,.212,.137,.212,TEETH,S)
	rotor.flush()
	spin(rotor,Vector3.UP,side*5.987)
	g.hoop(0,.286,0,.687,.034,.688,HOSE,M,Vector3.ZERO,true)
	for j in 2:g.box(.0,.291,.0,.893,.033,.044,HOSE,M,Vector3(0,90.*j,0))
	g.pop()

func _catwalk(g:Geo) -> void:
	g.box(.0,-.366,8.967,25.689,.714,1.817,GRILL)
	for i in 12:
		var x:float=(i-5.5)*2.127
		g.box(x,.023,8.776,2.084,.216,1.098,STEEL_BLUE,M)
		for j in 8:
			g.box(x+(j-3.5)*.254,.151,8.77,.148,.066,.951,HOSE,M,Vector3(0,-16.,0))
		g.box(x,.224,8.307,2.113,.144,.115,TEETH,S)
		g.box(x,.282,9.179,2.114,.246,.156,STEEL_ROOF,S)
		g.box(x,.321,9.267,1.439,.091,.089,PILOT,L)
		g.box(x-.947,.411,9.222,.162,.673,.241,FLARE,S)
		g.box(x-.931,.717,9.204,.193,.136,.297,STEEL,M)
		if i in [1,5,10]:
			for j in 4:g.hoop(x,.272+.098*j,8.737,.729,.11,.726,SAFETY if i==5 else BULKHEAD,S)
	for i in 2:g.rod(Vector3(-12.971,.44+i*.25,9.223),Vector3(12.981,.44+i*.25,9.223),.049,STEEL,M)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	plinth(g,w,d,.458,STEEL_ROOF,HOSE,FLARE)
	if index==2:
		_generator(g,w,d)
		return
	var side:float=-1. if index==0 else 1.
	g.soft(0,.861,0,w-.26,.912,d-.223,ROYAL,S)
	g.soft(0,1.251,0,w-.22,.23,d-.196,TEETH,S)
	for j in 4:
		var x:float=(j-1.5)*.426
		g.box(x,.808,d*.46,.231,.406,.081,GRILL,M)
		for k in 3:g.box(x,.741+k*.091,d*.478,.166,.034,.047,GALV,M)
	g.tube(0,1.444,-.222,1.863,.477,1.866,STEEL_ROOF,M)
	g.tube(0,1.707,-.222,1.738,.137,1.746,FLARE,S)
	# Articulated inspection lamp and a pressure reel share the base.
	g.push(0,1.714,-.233,Vector3(0,-side*9.,0))
	for s in [-1.,1.]:
		g.rod(Vector3(s*.47,.0,.0),Vector3(s*.47,.969,-.407),.297,TEETH,S)
		g.rod(Vector3(s*.47,.969,-.407),Vector3(s*.47,.98,1.058),.237,FLARE,S)
		g.tube(s*.47,.967,-.4,.518,.361,.521,GALV,M,SIDE)
		g.tube(s*.571,.957,-.396,.348,.419,.354,STEEL_ROOF,S,SIDE)
	g.push(.0,.923,1.061,Vector3(-19.,0,0))
	g.soft(0,0,0,1.667,.983,.782,STEEL_BLUE,S)
	g.soft(0,0,.354,1.426,.831,.2,GRILL,M)
	for j in 3:
		for i in 2:
			g.tube((j-1)*.398,(i-.5)*.35,.469,.33,.114,.327,GALV,M,FRONT)
			g.tube((j-1)*.398,(i-.5)*.35,.539,.243,.054,.24,PILOT if side>0. else "ffbb64",L,FRONT)
	g.pop()
	for j in 5:
		g.hoop((j-2)*.147,.43,.024,.758,.137,.752,HOSE,S,SIDE)
	g.pop()
	g.tube(-side*.799,1.659,.959,.286,.699,.285,GRILL,M)
	g.orb(-side*.799,2.111,.959,.293,.431,.293,SAFETY,L)

func _generator(g:Geo,w:float,d:float) -> void:
	g.soft(0,.719,0,w-.236,.573,d-.143,STEEL_ROOF,M)
	g.soft(0,1.047,0,w-.372,.268,d-.247,TEETH,S)
	for k in 3:
		var x:float=(k-1)*1.657
		g.soft(x,1.153,0,1.539,.287,1.386,STEEL_BLUE,S)
		_vent(g,x,1.331,0,1.24,1. if k%2==0 else -1.)
		for j in 3:g.box(x+(j-1)*.377,.761,d*.461,.264,.107,.067,FLARE if k==1 else PILOT,L)
	g.rod(Vector3(-w*.453,1.317,d*.404),Vector3(w*.441,1.317,d*.404),.104,SAFETY,S)
	for s in [-1.,1.]:
		g.rod(Vector3(s*w*.452,1.329,d*.411),Vector3(s*w*.452,.723,d*.461),.097,GALV,M)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,STEEL_BLUE,STEEL,FLARE,.576)
	for k in 3:
		var x:float=(k-1)*w*.317
		if index==2:
			for j in 3:
				goods.hoop(x,.697+j*.128,0,.793,.182,.792,TEETH if k==1 else BULKHEAD,S)
			goods.tube(x,.776,0,.317,.497,.317,GALV,M)
		else:
			var dye:String=[SAFETY,ROYAL,TEETH][(k+index)%3]
			goods.tube(x,1.023,0,.589,.824,.59,dye,S)
			goods.orb(x,1.4,0,.587,.297,.588,dye,S)
			goods.tube(x,1.207,0,.597,.139,.591,IVORY,S)
			goods.tube(x,1.58,0,.154,.208,.157,GALV,M)
			wheel(goods,x,1.681,0,.326,SAFETY,Vector3.ZERO,4)


