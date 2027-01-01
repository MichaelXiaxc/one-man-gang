extends "res://gale_set.gd"

## High in the snow belt the cable car runs past the boiler house.
## The stacks are hollow. Their lower masonry matches the wire colliders.
const BRICKS=preload("res://gale_bricks.gdshader")
const Site=preload("res://atlas_gale.gd")
const BLIZZARD:="e1f2ff"
const ICE:="adcddd"
const FROZEN:="a0bfd4"
const TIMBERLAND:="1c5261"
const TIN:="366376"
const BODY:="236878"
const SLATE:="203445"
const TRESTLE:="33475e"
const WINTER:="47969c"
const MANDARIN:="d9432e"
const CABIN:="e64d31"
const HAZARD:="f5a326"
const FILAMENT:="ffc269"
const PINE:="194e51"
const CONIFER:="276662"
const CRANBERRY:="9d3431"
var _brick_mat:ShaderMaterial
var _cable:Array=[]

func animate(t:float) -> void:
	super.animate(t)
	for entry in _cable:
		var a:float=t*.328+entry[1]
		var x:=sin(a)*6.78-.843
		var sag:=.474*(1.-pow((x+.843)/7.513,2.))
		entry[0].position=Vector3(x,2.921-sag,-8.337)
		entry[0].rotation_degrees.z=sin(a)*3.147+1.327*sin(t*2.81+entry[1])

func edge(g:Geo) -> void:
	motes(g,SNOW,Vector3(-.477,4.819,.0),Vector3(29.365,2.337,22.124),357,.037,.111,5.499)
	motes(g,SNOW,Vector3(-1.781,6.653,-8.234),Vector3(32.1,1.932,4.14),159,.071,.148,7.489)
	_snowline(g)
	_cableway(g)
	for side:float in [-1.,1.]:
		g.push(side*13.126,.0,.331,Vector3(0,-90.*side,0))
		_pipewalk(g,side)
		g.pop()
	_apron(g)
	light(-10.29,1.37,-4.133,"ff9232",3.371,4.881)
	light(8.433,1.827,-5.45,"ff9342",3.172,5.31)
	light(9.849,1.213,4.896,"ff9752",2.741,4.186)
	light(-6.281,1.834,-1.731,"7bfff7",1.768,3.38)

func _snowline(g:Geo) -> void:
	# Tree lines and overlapping mountain ridges are below the parapet.
	for j in 16:
		var x:float=(j-7.5)*2.26
		var h:=rng.randf_range(2.393,4.583)
		g.push(x,-3.278,-13.266+rng.randf()*.762,Vector3(0.,j*32.,0.))
		g.gem(.0,h*.428,.0,4.238,h,5.851,TIN if j%3 else TRESTLE)
		g.gem(0,h*.756,0,3.434,h*.446,4.891,FROZEN if j%2 else BLIZZARD)
		g.pop()
	for side:float in [-1.,1.]:
		for j in 11:
			var x:=side*(14.043+rng.randf_range(-.074,.511))
			var z:float=(j-5.)*2.234-.45
			g.push(x,-2.785,z-.658)
			_spruce(g,rng.randf_range(2.017,4.069))
			g.pop()
	for j in 15:
		g.push((j-7)*1.922+.431,-2.449,-10.515+rng.randf()*.748)
		_spruce(g,rng.randf_range(2.475,3.658))
		g.pop()

func _spruce(g:Geo,h:float) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*h)
	g.tube(.0,.29,.0,.094,.627,.096,TIMBER)
	for k in 3:
		var r:=.664-.146*k
		var y:=.426+k*.179
		g.cone(0,y,.0,r,.381,r,PINE if k%2 else CONIFER)
		g.cone(0,y+.052,.0,r*.944,.357,r*.942,BLIZZARD)
	g.pop()

func _cableway(g:Geo) -> void:
	for side:float in [-1.,1.]:
		var x:=side*7.513-.843
		for k in [-1.,1.]:
			g.rod(Vector3(x+.526*k,-2.82,-8.931),Vector3(x+.137*k,3.443,-8.863),.158,TRESTLE,M)
		for j in 5:
			var y:float=.032+j*.631
			var shift:float=.36-.044*j
			var v:float=shift if j%2 else -shift
			g.rod(Vector3(x-v,y,-8.864),Vector3(x+v,y+.616,-8.875),.086,TIN,M)
		g.soft(x,2.953,-8.709,1.163,.216,1.129,CABIN,S)
		g.soft(x,3.102,-8.717,1.181,.128,1.167,BLIZZARD,S)
		for k in 3:
			g.tube(x+(k-1)*.374,2.917,-8.211,.284,.119,.283,SLATE,M,FRONT)
			g.tube(x+(k-1)*.374,2.919,-8.149,.139,.067,.141,HAZARD,S,FRONT)
	rope(g,Vector3(-8.356,2.918,-8.337),Vector3(6.67,2.918,-8.337),.474,.055,SLATE,M,32)
	rope(g,Vector3(-8.356,3.227,-8.371),Vector3(6.67,3.227,-8.371),.477,.029,SLATE,M,24)
	var car:=group(g,"Cable car")
	car.tube(.0,-.244,.0,.073,.526,.072,SLATE,M)
	car.tube(.0,.0,.0,.187,.16,.189,HAZARD,S,FRONT)
	car.soft(.0,-1.081,.0,2.098,1.338,1.117,CABIN,S)
	car.soft(.0,-.958,.0,2.142,.722,1.154,TRESTLE,S)
	car.soft(.0,-.459,.0,2.219,.232,1.239,SLATE,S)
	car.soft(.0,-.361,.0,2.289,.137,1.267,BLIZZARD,S)
	car.box(.0,-1.443,.553,1.926,.068,.063,IVORY,S)
	for k in 5:
		var x:float=(k-2)*.406
		car.soft(x,-.954,.582,.336,.569,.077,FILAMENT,L)
		car.orb(x+.014,-1.106,.632,.151,.199,.079,TRESTLE,S)
		car.box(x,-1.216,.635,.238,.066,.046,SLATE,S)
	for side in [-1.,1.]:car.box(side*1.034,-.987,.0,.112,.547,.736,ICE,S)
	car.flush()
	_cable.append([car.parent,0.])
	g.box(-.05,-.911,-7.872,25.826,2.212,.962,BODY,S)
	g.box(-.05,.021,-7.723,25.866,.343,.673,BLIZZARD,S)
	for j in 19:
		var x:float=(j-9)*1.396
		g.box(x,-.671,-8.389,1.286,.658,.084,FILAMENT,L)
		g.box(x,.367,-7.752,.098,.523,.099,TRESTLE,M)
	g.tube(.0,.607,-7.752,.087,25.684,.088,CABIN,S,SIDE)
	g.tube(.0,.665,-7.752,.064,25.691,.061,BLIZZARD,S,SIDE)

func _pipewalk(g:Geo,side:float) -> void:
	g.box(0,-.68,.0,15.611,1.443,.923,TRESTLE,M)
	g.box(0,.061,.0,15.756,.173,.949,BLIZZARD,S)
	g.tube(0,.426,-.113,.364,15.478,.369,BODY,S,SIDE)
	g.tube(0,.584,-.114,.228,15.498,.226,BLIZZARD,S,SIDE)
	for j in 9:
		var x:float=(j-4)*1.918
		g.tube(x,.421,-.111,.417,.176,.417,SLATE,S,SIDE)
		g.hoop(x,.425,-.114,.476,.117,.472,HAZARD,S,SIDE)
		g.box(x,.174,-.111,.159,.212,.387,TRESTLE,M)
		if j%3==1:
			g.tube(x,.891,-.12,.096,.749,.094,TRESTLE,M)
			g.tube(x,1.317,-.12,.291,.362,.293,FILAMENT,L)
			g.cone(x,1.585,-.12,.44,.192,.439,MANDARIN,S)
			g.orb(x,1.674,-.128,.242,.083,.241,BLIZZARD)
		if side<0. or j<5:
			g.orb(x+.58,.159,.241,.784,.287,.294,BLIZZARD)
			g.orb(x+.891,.132,.236,.583,.319,.367,BLIZZARD)

func _apron(g:Geo) -> void:
	g.box(0,-.779,8.944,26.341,1.617,1.618,SLATE,S)
	for j in 9:
		var x:float=(j-4)*2.827
		g.push(x,.0,8.779)
		g.box(0,-.391,.0,2.692,.867,1.036,TIN,S)
		g.box(0,-.425,.476,2.574,.649,.15,FILAMENT,L)
		for k in 6:g.box((k-2.5)*.457,-.417,.567,.068,.685,.094,TRESTLE,M)
		g.box(.0,-.418,.585,2.586,.068,.076,TRESTLE,M)
		g.soft(.0,.078,.0,2.848,.248,1.347,BODY,S)
		g.soft(.0,.206,.0,2.847,.182,1.326,BLIZZARD)
		for k in 5:
			g.cone((k-2)*.497,.047,.649,.152,rng.randf_range(.241,.611),.148,ICE,E,Vector3(180,0,0))
		if j%2==0:
			g.soft(.0,.394,.0,1.911,.223,.541,SLATE,S)
			g.box(0,.443,.0,1.879,.165,.509,MANDARIN,S)
			for k in 4:
				var dx:float=(k-1.5)*.438
				g.box(dx,.53,.0,.213,.023,.391,COTTON,S,Vector3(0,24.,0))
			g.orb(.921,.494,.0,.37,.193,.487,BLIZZARD)
		else:
			for side in [-1.,1.]:
				g.orb(side*.223,.316,.0,1.187,.253,.716,BLIZZARD)
			g.tube(0,.519,.0,.473,.389,.464,BODY,S)
			g.tube(0,.692,.0,.551,.131,.543,TRESTLE,M)
			g.tube(0,.766,.0,.448,.056,.444,SLATE,M)
		g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:_mill(g,w,d,false)
		1:_mill(g,w,d,true)
		2,3:_exchanger(g,w,d,index==2)
		4:_boiler(g,w,d)
		100,101:_stack(g,index-100)

func _stack(g:Geo,index:int) -> void:
	var radius:=Site.STACK_RADIUS
	var h:=3.419 if index==0 else 3.183
	var top:=.808
	const SHOULDER:=1.491
	const SIDES:=48
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile:=[Vector2(radius,.0),Vector2(radius,SHOULDER),Vector2(top,h)]
	for i in 3:
		var level:Vector2=profile[i]
		var slope:=.0 if i==0 else (radius-top)/(h-SHOULDER)
		for k in SIDES+1:
			var a:=TAU*k/SIDES
			st.set_normal(Vector3(cos(a),slope,sin(a)).normalized())
			st.set_uv(Vector2(float(k)/SIDES,level.y))
			st.add_vertex(Vector3(level.x*cos(a),level.y,level.x*sin(a)))
			if k>0 and i>0:
				var p:=i*(SIDES+1)+k
				for idx in [p-SIDES-2,p-SIDES-1,p,p,p-1,p-SIDES-2]:st.add_index(idx)
	if not _brick_mat:
		_brick_mat=ShaderMaterial.new()
		_brick_mat.shader=BRICKS
	var shaft:=MeshInstance3D.new()
	shaft.name="Masonry"
	shaft.mesh=st.commit()
	shaft.material_override=_brick_mat
	g.parent.add_child(shaft)
	g.shade(0,.011,.0,3.794,3.884,.886)
	# The guide line has a smooth, constant contact surface for the first
	# 1.49 metres. The iron strapping and service ladder are above it.
	for y:float in [1.64,2.397,h-.159]:
		var r:=lerpf(radius,top,(y-SHOULDER)/(h-SHOULDER))
		g.tube(0,y,.0,r*2.+.062,.094,2.*r+.06,SLATE,M)
		for k in 9:
			var a:float=TAU*k/9.
			g.gem((r+.031)*cos(a),y,(r+.031)*sin(a),.062,.07,.06,HAZARD,S,Vector3(90.,-rad_to_deg(a),0))
	g.push(0,.0,.0,Vector3(.0,31. if index==0 else -32.,.0))
	for s in [-1.,1.]:
		g.rod(Vector3(s*.147,1.565,1.034),Vector3(s*.147,h,.851),.054,TRESTLE,M)
	for k in 7:
		var t:float=k/7.
		g.tube(.0,lerpf(1.669,h,t),lerpf(1.036,.857,t),.038,.407,.041,HAZARD,S,SIDE)
	g.pop()
	g.tube(.0,h-.213,.0,1.367,.082,1.368,EBONY)
	g.turned("stack_cap",[[.65,-.392],[.652,-.219],[.856,-.113],[.912,-.041],[.904,.093],
		[.869,.137],[.656,.139],[.606,.079],[.606,-.376]],Vector3(.0,h,.0),Vector3.ONE,SLATE,S)
	g.hoop(.0,h+.126,.0,1.788,.109,1.793,BLIZZARD,S)
	g.hoop(.0,h+.049,.0,1.852,.076,1.854,HAZARD,S,Vector3.ZERO,true)
	for j in 7:
		var a:float=j*.737+.45
		g.orb(.753*cos(a),h+.154,.746*sin(a),.307,.137,.338,BLIZZARD)

func _mill(g:Geo,w:float,d:float,wide:bool) -> void:
	var body:=BODY if wide else CRANBERRY
	var wall:=1.436 if wide else 1.798
	g.shade(.0,.012,.0,w*1.271,d*1.332,.829)
	g.box(.0,wall*.5,.0,w-.07,wall,d-.067,body,S)
	g.box(.0,.213,.0,w-.021,.448,d-.023,SLATE,S)
	var n:=3 if wide else 2
	var dx:=(w-.188)/n
	for j in n:
		var x:float=(j+.5-.5*n)*dx+(.047 if wide else -.122)
		g.push(x,0,d*.5-.117)
		g.box(0,.891,.084,dx-.356,.775,.099,FILAMENT,L)
		g.box(.0,.886,.165,dx-.321,.052,.071,TRESTLE,S)
		for k in 4:g.box((k-1.5)*(dx-.301)/3.,.891,.187,.056,.791,.04,SLATE,S)
		g.box(.0,.467,.143,dx-.187,.129,.114,WINTER,S)
		g.push(.0,wall,.117-d*.5)
		plate(g,"sawtooth",PackedVector2Array([Vector2(-.5,.0),Vector2(.5,.0),Vector2(.377,.767),Vector2(.223,.767)]),
			Vector3.ZERO,Vector3(dx,1.,d-.129),body,S)
		g.box(.28,.312,d*.5-.043,.571,.362,.088,FILAMENT,L)
		g.box(.28,.306,d*.5+.014,.041,.363,.034,SLATE,S)
		var a:=rad_to_deg(atan2(.767,dx*.723))
		var span:=sqrt(pow(dx*.723,2.)+.767*.767)
		g.push(-.1385*dx,.399,.0,Vector3(0,0,a))
		g.box(0,.0,.0,span+.19,.142,d-.026,TIN,S)
		g.soft(0,.102,.0,span+.166,.166,d+.027,BLIZZARD)
		for k in 4:g.box(0,.193,(k-1.5)*d*.264,span-.017,.051,.061,ICE,S)
		g.pop()
		g.push(dx*.427,.396,.0,Vector3(0,0,a-90.))
		g.box(0,0,0,.942,.127,d-.06,SLATE,S)
		g.box(0,.037,0,.781,.107,d-.217,FILAMENT,L)
		for k in 5:g.box(.0,.113,(k-2)*d*.197,.817,.071,.064,TRESTLE,M)
		g.pop()
		g.soft(dx*.305,.849,.0,dx*.223,.173,d+.027,BLIZZARD)
		g.pop()
		g.pop()
	g.box(0,wall,.0,w,.116,d,SLATE,S)
	g.box(.0,.261,d*.5+.021,w-.167,.212,.118,body,S)
	for j in 9:g.orb((j-4)*w*.108,.102,d*.485,w*.173,rng.randf_range(.143,.387),.321,BLIZZARD)
	if not wide:
		g.push(0,1.426,d*.5-.028)
		striped_awning(g,.0,.0,.0,w*.868,.331,9,BODY,COTTON,-16.)
		g.pop()

func _exchanger(g:Geo,w:float,d:float,west:bool) -> void:
	g.push(.0,.0,.0,Vector3(0,90.,0),Vector3(1.,.335,1.))
	plinth(g,d,w,.396,SLATE,TIN,FROZEN)
	var color:=BODY if west else CRANBERRY
	var n:=11 if west else 13
	var span:=d-.446
	for k in n:
		var x:float=((k+.5)/n-.5)*span
		g.soft(x,.852,.0,.164,.922,w*.772,color,S)
		g.soft(x,1.293,.0,.194,.19,w*.736,BLIZZARD,S)
	g.tube(.0,.666,.0,.39,d-.296,.391,TRESTLE,M,SIDE)
	g.tube(.0,1.096,.0,.336,d-.186,.341,SLATE,M,SIDE)
	for s in [-1.,1.]:
		var x:float=(d*.5-.153)*s
		g.tube(x,.919,.0,.237,1.247,.233,HAZARD,S)
		g.tube(x,1.51,.0,.32,.177,.327,SLATE,M)
		g.orb(x,1.619,.0,.317,.15,.321,BLIZZARD)
	g.box(.0,.721,.599,d-.199,.094,.097,HAZARD,S)
	g.pop()

func _boiler(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.617,SLATE,TRESTLE,ICE)
	g.push(-.121,.641,.418)
	g.soft(0,.796,.0,2.493,1.613,2.766,BODY,S)
	g.soft(0,1.411,.0,2.641,.297,2.837,SLATE,M)
	g.soft(.0,1.562,.0,2.69,.212,2.919,BLIZZARD)
	g.push(0,1.882,.139,FACE)
	g.tube(.0,.0,.0,2.073,.782,2.076,CRANBERRY,S,FRONT)
	g.tube(.0,.0,.365,1.804,.203,1.808,SLATE,S,FRONT)
	g.tube(.0,.0,.472,1.444,.119,1.45,VERMILION,L,FRONT)
	g.hoop(.0,.0,.509,1.689,.125,1.69,HAZARD,S,FRONT,true)
	for j in 7:
		var x:float=(j-3)*.199
		var l:=2.*sqrt(.783*.783-x*x)
		g.tube(x,.0,.592,.078,l,.078,SLATE,M)
	g.pop()
	for j in 5:g.box((j-2)*.441,.731,1.392,.254,.763,.059,SLATE,S)
	g.pop()
	for i in 3:
		var x:float=(i-1)*.947
		g.tube(x,1.117,-1.485,.364,1.012,.369,SLATE,M)
		g.bend(Vector3(x,1.608,-1.088),Vector3(.0,.0,.397),Vector3(.0,.392,.0),0.,PI,.327,CABIN,S)
		g.tube(x,1.616,-.671,.419,.528,.418,HAZARD,S)
		g.orb(x,1.974,-1.081,.366,.158,.614,BLIZZARD)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,SLATE,BODY,HAZARD,.676)
	for k in 3:
		var x:float=(k-1)*w*.317
		goods.push(x,.683,.0)
		if (k+index)%2==0:
			goods.tube(0,.396,.0,.789,.781,.787,CABIN,S)
			for y:float in [.099,.393,.709]:
				goods.tube(0,y,0,.817,.079,.819,SLATE,S)
			goods.orb(.0,.79,.0,.814,.243,.811,BLIZZARD)
			goods.tube(-.209,.893,.0,.194,.17,.195,HAZARD,S)
		else:
			goods.soft(.0,.364,.0,.881,.73,.871,HAZARD,S)
			goods.box(.0,.406,.0,.899,.157,.885,SLATE,M)
			goods.soft(.0,.771,.0,.883,.164,.869,BLIZZARD)
			goods.box(.0,.775,.0,.127,.191,.906,CABIN,S)
		goods.pop()
