extends "res://tide_set.gd"

## A mill pond between two barns. The paddies and outer drying racks
## are set beyond the collision line. Inside, the player lays the tracks.
const RUSSET:="a33529"
const TOMATO:="d3532c"
const OAT:="d89c43"
const STRAW:="edc865"
const SUN:="faaf24"
const CHAFF:="b17b33"
const EGGSHELL:="fff2c5"
const CREAM:="ffe4a4"
const TIMBER2:="763624"
const SHADE:="593525"
const GRASS:="7db245"
const FIELD:="6f9033"
const SPROUT:="42752e"
const MILL_BLUE:="2e7795"

func edge(g:Geo) -> void:
	# The side meadows are lower than the playing surface. Keep their
	# crest thin enough for the litter of flour prints to read clearly.
	_wheat(g)
	for side:float in [-1.,1.]:
		g.push(side*13.856,-.116,.408,Vector3(0,-90.*side,0))
		g.soft(0,-.184,-.076,16.461,.708,2.353,FIELD)
		g.soft(0,-.021,.917,16.436,.434,.556,SPROUT)
		_rail(g,15.857,.082,1.123,11)
		for k in 6:
			var x:float=(k-2.5)*2.553
			_sunflower(g,x,.147,.184,1.047+rng.randf()*.394)
			sprig(g,x+.41,.25,.388,.481,LEAF,FIELD)
			for j in 3:
				blossom(g,x-.663+j*.22,.337,.623+rng.randf()*.27,.266,IVORY,SUN)
		g.pop()
		g.push(side*6.676,-.147,-8.593)
		g.soft(0,.122,-.119,13.458,.533,2.392,FIELD)
		g.soft(0,.081,.744,13.446,.31,.835,TIMBER2)
		for k in 6:
			var x:float=side*(2.43+k*.796)
			sprig(g,x,.428,-.497,.831,FIELD,SPROUT,6)
			_sunflower(g,x,.413,.117,.841+.214*cos(k*2.87))
		_rail(g,13.527,.237,1.04,10)
		g.pop()
	_front(g)
	# Drying shed, white streamers and a simple sheaf over the north edge.
	g.box(-.041,.398,-8.503,17.522,.91,1.721,TIMBER)
	g.box(-.041,.933,-8.386,17.532,.161,1.611,STRAW)
	for i in 7:
		var x:float=(i-3)*2.391
		g.push(x,1.001,-8.367)
		_bale(g,0,0,0,1.985,.691,1.277)
		g.pop()
		g.box(x-1.139,1.282,-7.814,.133,2.497,.117,SHADE)
		g.box(x-1.139,1.941,-7.803,.192,.236,.226,STRAW)
	g.box(0,2.449,-7.899,17.441,.184,.241,SHADE)
	g.box(0,2.517,-8.414,17.464,.261,1.417,RUSSET,0,Vector3(18.,0.,0.))
	for i in 46:
		g.box((i-22.5)*.378,2.606,-8.433,.371,.136,1.439,TOMATO if i%3 else "c04a2e",0,Vector3(18.,0.,0.))
	_seed_sign(g)
	for side in [-1.,1.]:
		g.push(side*5.013,2.184,-7.701)
		flagline(g,Vector3(-3.327,0,0),Vector3(3.327,0,0),12,.446,[EGGSHELL,SUN,MILL_BLUE,TOMATO])
		g.pop()
	for j in 19:
		var side:float=1. if j%2 else -1.
		var x0:float=side*rng.randf_range(10.883,12.117)
		var z0:float=rng.randf_range(1.96,7.771)
		sprig(g,x0,.006,z0,.291,LEAF,SPROUT,3)
		if j%3==0:blossom(g,x0,.147,z0,.239,IVORY,SUN)
	motes(g,DUST,Vector3(-1.011,2.026,-.993),Vector3(21.49,1.567,11.149),49,.021,.067,2.173)
	for s in [-1.,1.]:
		light(s*9.291,3.168,-4.001,"ffe293",1.65,4.103)

func _wheat(g:Geo) -> void:
	# The blades and ears share an instance buffer. All stems follow
	# the same travelling gust, with slight differences in height.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side:float in [-1.,1.]:
		for patch in [[0.,.193,.034,.408,.863],[.0,.417,.044,.023,1.21],
			[.0,.581,.239,.124,.937],[1.,.798,.189,.551,1.279],[1.,.897,.131,.872,1.431]]:
			if patch[1]==.193 and side<0.:continue
			var x:float=patch[1]*.294-.159
			var w:float=patch[2]*.307
			var y:float=patch[4]-.351
			var h:float=.232+.132*patch[3]
			var a:=Vector3(0,maxf(.0,y-h),0)
			if patch[0]>0.:a=Vector3(.047,.591,0)
			var b:=Vector3(side*w+.043,y-h*.588,.038*side)
			var c:=Vector3(side*(w*.714)+.06,y,.018*side)
			var d:=Vector3(.059,y+.022,0)
			if patch[1]==.193:
				a=Vector3(-.023,0,0)
				b=Vector3(.023,0,0)
				c=Vector3(.077,.761,0)
				d=Vector3(.036,.762,0)
			elif patch[0]==0.:
				c=Vector3(side*(w+.097),y+.049,.026)
				d=Vector3(.0,y-.043,0.)
			for v in [a,b,c,a,c,d]:
				st.set_normal(Vector3(.017,.697,.713))
				st.set_uv(Vector2(patch[0],x))
				st.add_vertex(v)
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=st.commit()
	mm.instance_count=1100
	for j in mm.instance_count:
		var side:=1. if j%2==0 else -1.
		var pos:=Vector3(side*rng.randf_range(13.184,15.491),.137,rng.randf_range(-8.454,8.52))
		if j>660:
			pos=Vector3(rng.randf_range(-13.171,13.614),.07,rng.randf_range(8.587,10.727))
		var u:=rng.randf_range(.53,1.041)
		mm.set_instance_transform(j,Transform3D(Basis(Vector3.UP,rng.randf_range(-1.187,1.178)).scaled(Vector3.ONE*u),pos))
		mm.set_instance_custom_data(j,Color(rng.randf(),0,0,0))
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://tide_wheat.gdshader")
	var rows:=MultiMeshInstance3D.new()
	rows.name="Ripe wheat"
	rows.multimesh=mm
	rows.material_override=mat
	g.parent.add_child(rows)
	_materials.append(mat)

func _rail(g:Geo,w:float,y:float,z:float,n:int) -> void:
	g.box(0,y+.238,z,w+.041,.139,.117,MAPLE)
	g.box(0,y+.572,z,w+.038,.139,.115,MAPLE)
	for k in n+1:
		var x:float=(float(k)/n-.5)*w
		g.box(x,y+.437,z+.077,.182,.851,.152,TIMBER)
		g.gem(x,y+.916,z+.077,.239,.142,.216,MAPLE)
		g.orb(x,y+.565,z+.174,.056,.059,.041,BRASS,M)

func _sunflower(g:Geo,x:float,y:float,z:float,h:float) -> void:
	g.rod(Vector3(x,y,z),Vector3(x+.104,y+h,z),.061,SPROUT,0)
	leaf(g,x-.117,y+h*.487,z,.263,.382,.103,LEAF,Vector3(-27.,0.,68.))
	leaf(g,x+.137,y+h*.677,z,.234,.412,.109,GRASS,Vector3(-34.,0.,-63.))
	blossom(g,x+.107,y+h,z,.654,SUN,TIMBER2,Vector3(-48.,0,0),11)

func _front(g:Geo) -> void:
	g.soft(0,-.168,9.147,26.402,.553,2.068,FIELD)
	g.push(0,0,.319)
	_rail(g,25.744,.044,8.196,18)
	for k in 11:
		var x:float=(k-5)*2.469
		if k%2==0:
			_sunflower(g,x,.137,8.885,1.009)
			sprig(g,x+.534,.201,8.785,.494,LEAF,SPROUT,6)
		else:
			g.tube(x,.351,8.861,1.154,1.171,1.189,OAT,0,FRONT)
			g.tube(x,.353,9.453,.954,.056,.945,STRAW,0,FRONT)
			g.hoop(x,.353,9.499,.621,.058,.641,CHAFF,0,FRONT)
			for s in [-1.,1.]:g.hoop(x,.351,8.862+s*.343,1.173,.127,1.192,TIMBER,0,FRONT,true)
	g.pop()

func _bale(g:Geo,x:float,y:float,z:float,w:float,h:float,d:float) -> void:
	g.push(x,y,z)
	g.soft(0,h*.5,0,w,h,d,STRAW)
	for j in 5:
		g.box(.0,h*(.226+j*.149),d*.494,w*.936,.038,.037,CHAFF if j%2 else OAT)
		g.box(0,h*.98,d*(j-2)*.169,w*.913,.047,.053,OAT)
	for s in [-1.,1.]:
		g.soft(s*w*.297,h*.51,0,.071,h*1.041,d*1.023,TIMBER)
	g.pop()

func _seed_sign(g:Geo) -> void:
	g.push(0,1.889,-7.714,Vector3(-22.,0,0),Vector3(1.,1.079,.826))
	g.tube(0,0,0,2.287,.214,2.286,SHADE,S,FRONT)
	g.tube(0,0,.123,2.156,.197,2.151,CREAM,S,FRONT)
	g.tube(0,0,.223,1.969,.099,1.962,SPROUT,S,FRONT)
	for k in 3:
		g.push((k-1)*.307,-.041,.274,Vector3(0,0,(k-1)*-17.))
		g.rod(Vector3(0,-.743,0),Vector3(0,.714,0),.043,STRAW,S)
		for s in [-1.,1.]:
			for j in 4:
				leaf(g,s*.082,.043+j*.152,.051,.119,.241,.091,STRAW,Vector3(0,0,-s*41.),S)
		g.pop()
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:
			_mill(g,w,d)
		1:
			_barn(g,w,d)
		2:
			plinth(g,w,d,.343,TIMBER,GRASS,MAPLE)
			for j in 3:
				var z:float=(j-1)*d*.311
				_bale(g,.0,.353,z,1.764,.763,1.731)
				if j==0:
					_bale(g,.05,1.119,z,1.574,.671,1.32)
				else:
					_hen(g,.014,1.137,z,j==2)
		3:
			plinth(g,w,d,.346,SHADE,FIELD,MAPLE)
			for j in 3:
				var z:float=(j-1)*d*.319
				crate(g,0,.347,z,1.856,.751,1.673,MAPLE,SHADE)
				g.soft(0,.941,z,1.703,.276,1.543,STRAW)
				if j==1:_hen(g,0,1.154,z,false)
				else:
					for i in 7:
						var a:float=i*2.399
						g.orb(.451*cos(a),1.262,z+.426*sin(a),.359,.517,.351,EGGSHELL if i%3==0 else CREAM,S,Vector3(0,0,cos(a)*15.))
					g.orb(0,1.238,z,.353,.514,.363,EGGSHELL,S)
		4:
			# Narrow side pieces are turned into the shared horizontal
			# workshop frame. Return this undivided trough to the north.
			g.push(0.,0.,0.,Vector3(0.,90.,0.))
			_trough(g,d,w)
			g.pop()

func _mill(g:Geo,w:float,d:float) -> void:
	g.shade(0,.009,0,w*1.218,d*1.344,.785)
	g.tube(0,.256,-.431,2.773,.462,2.47,SHADE)
	g.turned("grain_mill",[[.0,.0],[1.278,0.],[1.023,2.231],[.961,2.474],[0.,2.474]],Vector3(0,.414,-.427),Vector3.ONE,CREAM)
	for j in 3:
		g.tube(0,.757+j*.731,-.427,2.566-j*.147,.114,2.577-j*.147,TIMBER)
	g.cone(0,3.121,-.423,2.717,.941,2.693,MILL_BLUE,S)
	g.hoop(0,2.706,-.434,2.771,.147,2.772,"205776",S,Vector3.ZERO,true)
	g.orb(0,3.624,-.424,.329,.328,.327,RUSSET)
	for side in [-1.,1.]:
		var x:float=side*1.431
		_sunflower(g,x,.102,.087,1.258)
		sprig(g,x,.057,.282,.632,LEAF,FIELD)
	g.tube(.0,2.139,.967,.278,1.376,.284,TIMBER2,S,FRONT)
	var sail:=group(g,"Flour mill",Vector3(0,2.131,1.219),Vector3(-32.,0,0))
	for j in 4:
		sail.push(0,0,0,Vector3(0,0,90.*j))
		sail.box(0,1.086,0,.119,2.106,.153,TIMBER)
		sail.box(.319,1.369,-.054,.571,1.519,.071,EGGSHELL,F)
		sail.box(.609,1.384,.003,.057,1.521,.055,RUSSET,S)
		sail.box(.303,1.928,.009,.621,.231,.077,RUSSET,S)
		for k in 5:sail.box(.316,.671+k*.307,.039,.661,.041,.064,MAPLE)
		sail.pop()
	sail.tube(0,0,.073,.57,.241,.574,RUSSET,S,FRONT)
	sail.tube(0,0,.22,.371,.183,.381,STRAW,S,FRONT)
	sail.gem(0,0,.347,.238,.159,.243,BRASS,S,FRONT)
	sail.flush()
	spin(sail,Vector3.BACK,-.801)

func _barn(g:Geo,w:float,d:float) -> void:
	g.shade(0,.009,0,w*1.273,d*1.349,.77)
	g.box(0,1.015,-.066,w-.341,2.031,d-.432,RUSSET)
	for k in 14:
		g.box((k-6.5)*(w-.296)/14.,1.003,d*.414,(w-.416)/14.,2.027,.104,TOMATO if k%3 else RUSSET)
	for side:float in [-1.,1.]:
		g.box(side*.581,.929,d*.451,1.093,1.794,.158,RUSSET)
		g.box(side*.593,.962,d*.478,.099,1.949,.077,CREAM,0,Vector3(0,0,-side*31.))
		g.box(side*.611,.953,d*.479,.098,1.948,.072,CREAM,0,Vector3(0,0,side*31.))
		g.box(side*1.191,.98,d*.472,.143,1.97,.138,EGGSHELL)
		g.box(side*(w*.5-.173),1.038,d*.453,.151,2.077,.179,EGGSHELL)
		g.push(side*w*.249,2.342,-.073,Vector3(0,0,-side*21.))
		g.box(0,0,0,w*.542,.226,d-.133,"275365",S)
		for k in 8:
			g.box((k-3.5)*w*.067,.137,0,.091,.119,d-.09,MILL_BLUE)
		g.box(0,0,d*.499,w*.556,.197,.177,CREAM)
		g.pop()
	g.box(0,1.955,d*.471,2.593,.178,.147,EGGSHELL)
	g.box(0,2.396,.041,1.41,.688,d-.654,TOMATO)
	g.box(.0,2.349,d*.421,.665,.554,.121,CREAM)
	g.box(0,2.346,d*.452,.577,.437,.046,SHADE)
	g.box(0,2.346,d*.465,.058,.488,.068,CREAM)
	g.box(0,2.347,d*.465,.623,.056,.062,CREAM)
	g.box(0,2.839,-.046,.29,.212,d+.042,TIMBER)
	g.rod(Vector3(-.052,2.876,.31),Vector3(-.056,3.569,.318),.061,BRASS)
	var wind:=group(g,"Weather vane",Vector3(-.056,3.527,.318),Vector3(-21.,0,0))
	wind.rod(Vector3(-.822,0,0),Vector3(.719,0,0),.052,BRASS)
	wind.pennant(.703,0,0,.291,.311,.072,OAT,0,Vector3(0,0,90.))
	wind.orb(-.119,.211,.0,.553,.371,.198,STRAW,S)
	wind.orb(.122,.422,.0,.239,.284,.187,STRAW,S)
	wind.cone(.274,.414,0,.139,.179,.127,BRASS,S,Vector3(0,0,-90.))
	wind.orb(-.368,.368,0,.331,.189,.134,RUSSET,S,Vector3(0,0,-39.))
	wind.flush()
	sway(wind,Vector3.UP,24.18,1.31)

func _hen(g:Geo,x:float,y:float,z:float,red:bool) -> void:
	var body:=TOMATO if red else COTTON
	var wing:=OAT if red else STRAW
	g.push(x,y,z,Vector3(-21.,-24. if red else 27.,0))
	g.orb(0,.276,.0,1.237,.866,1.252,body)
	for s in [-1.,1.]:
		g.orb(s*.471,.361,-.072,.474,.598,.879,wing,0,Vector3(-22.,0,0))
		leaf(g,s*.121,.742,-.442,.369,.746,.135,SHADE,Vector3(-27.,0,34.*s))
	var head:=group(g,"Hen",Vector3(0,.659,.431),Vector3(-12.,0,0))
	head.orb(0,0,0,.781,.717,.74,body)
	head.orb(.0,-.247,.294,.177,.269,.134,RUSSET,S)
	head.cone(0,-.063,.411,.174,.219,.159,OAT,S,FRONT)
	for s in [-1.,1.]:
		head.orb(.188*s,.066,.311,.088,.116,.068,INK,S)
		head.orb(.182*s,.089,.347,.027,.028,.022,IVORY,L)
	for k in 3:
		head.orb(.0,.337,(k-1)*.146,.129,.289 if k==1 else .211,.218,RUSSET,S)
	head.flush()
	sway(head,Vector3.RIGHT,11.7,3.1,z*1.121)
	g.pop()

func _trough(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.431,TIMBER,MAPLE,CHAFF)
	g.soft(0,.459,0,w*.774,.141,d-.183,MILL_BLUE,S)
	g.soft(0,.564,.111,w*.748,.067,d-.588,"6edcc4",V)
	for s in [-1.,1.]:
		g.box(s*w*.458,.558,.0,.127,.324,d,TIMBER)
		g.box(0,.577,s*d*.474,w,.341,.147,MAPLE)
	for k in 5:
		g.box(0,.558,(k-2)*d*.206,w+.027,.062,.081,STEEL,M)
	g.tube(0,.924,-1.22,.226,1.533,.231,SPROUT,S)
	g.tube(0,1.624,-1.22,.326,.132,.343,FIELD,S)
	g.tube(0,1.374,-.959,.122,.629,.127,SPROUT,S,FRONT)
	g.tube(0,1.287,-.659,.139,.246,.141,FIELD,S)
	g.tube(0,.874,-.661,.042,.577,.039,"9fefff",V)
	motes(g,SPRAY,Vector3(0,.627,-.66),Vector3(.172,.098,.159),6,.031,.061,.212)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,TIMBER,MAPLE,STRAW,.457)
	for k in 3:
		var x:float=(k-1)*w*.316
		var h:float=.777+.141*cos(k*4.21)
		if k==1 and index>0:
			_bale(goods,x,.479,.0,w*.278,h,d*.749)
		else:
			goods.turned("flour",[[0.,0.],[.341,.0],[.461,.139],[.477,.481],[.411,.737],[.217,.893],[.129,.966],[.273,1.089],[.0,1.09]],Vector3(x,.486,0),Vector3(.85,h,.85),CREAM,F)
			goods.tube(x,.486+h*.914,0,.356,.084,.362,TIMBER)
			goods.tube(x,.511+h*.419,.346,.309,.107,.317,MILL_BLUE if k==0 else RUSSET,S,FRONT)
			leaf(goods,x,.516+h*.441,.423,.104,.213,.042,STRAW,Vector3(0,0,-16.))


