extends "res://gale_set.gd"

## A Victorian greenhouse. Flowers are individual tapered cups with a
## folded stem, a separate calyx and six petals sharing a single mesh.
const BLOOM=preload("res://gale_blossoms.gdshader")
const AZURE:="59cfce"
const PANE:="87d1ad"
const CANOPY:="369681"
const FRAME:="1d5551"
const STEM:="447545"
const WAX:="98bf3b"
const SOIL:="56342b"
const SANDSTONE:="e7be7c"
const BISCUIT:="ffe5ab"
const MOSAIC:="208381"
const IRON:="203f42"
const VIOLET:="993980"
const FUCHSIA:="f83061"
const SANGUINE:="ea282b"
const LEMON:="ffbc17"
const PEACH:="ff9349"
const HYACINTH:="914bc5"
var _tulip:ArrayMesh
var _garden:ShaderMaterial
var _butterflies:Array=[]

func animate(t:float) -> void:
	super.animate(t)
	for entry in _butterflies:
		var a:float=entry[2]+t*1.77
		var b:float=2.3*entry[2]+t*2.41
		var p:Vector3=entry[1]
		p+=Vector3(.565*cos(a),.133*sin(2.*b),.297*sin(b))
		entry[0].position=p
		entry[0].rotation_degrees.y=rad_to_deg(a)+33.3
		entry[0].rotation_degrees.z=7.83*sin(b*.707)

func _flower() -> ArrayMesh:
	if _tulip:return _tulip
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Narrow stalk, slightly bent at the neck.
	for j in 2:
		for k in 6:
			var a:=k*TAU/5.
			st.set_uv(Vector2(0.,.279+j*.269))
			st.set_normal(Vector3(cos(a),0,sin(a)))
			st.add_vertex(Vector3(.019*cos(a),j*.537,.019*sin(a)))
			if j>0 and k>0:
				var p:=j*6+k
				for idx in [p-7,p-6,p,p,p-1,p-7]:st.add_index(idx)
	# The blades open away from the flower. Their folds catch the sun.
	var base:=12
	for blade in 3:
		var a:=TAU*blade/3.+.514
		var u:=Vector3(cos(a),.0,sin(a))
		var v:=Vector3(-sin(a),.0,cos(a))
		for j in 4:
			var s:float=j/3.
			for k in 3:
				var r:float=k-1
				var width:float=[.017,.103,.11,.002][j]
				var along:float=[.0,.094,.194,.299][j]
				var pos:=u*(along+absf(r)*.027)+Vector3.UP*(s*(.557+.079*blade))+v*r*width
				st.set_uv(Vector2(.0,.17+s*.742))
				st.set_normal((u*.813+v*r*.592+Vector3.UP*.14).normalized())
				st.add_vertex(pos)
				if j>0 and k>0:
					var p:=base+blade*12+j*3+k
					for idx in [p-4,p-3,p,p,p-1,p-4]:st.add_index(idx)
	base+=36
	# Three inner and three outer petals meet in an open, six-lobed rim.
	for petal in 6:
		var outer:=petal%2==0
		for j in 4:
			var t:float=j/3.
			for k in 4:
				var s:float=(k-1.5)/1.5
				var a:=TAU*petal/6.+s*(.619 if outer else .661)
				var r:float=[.024,.189,.234,.21][j]
				var y:float=[.466,.567,.779,.939][j]
				r*=1. if outer else .842
				r*=1.-.096*s*s
				y-=s*s*.087*t*t
				y+=.029*t if not outer else .0
				var ny:float=[-.771,-.434,.041,.318][j]
				st.set_uv(Vector2(1.,t))
				st.set_normal(Vector3(cos(a),ny,sin(a)).normalized())
				st.add_vertex(Vector3(r*cos(a),y,r*sin(a)))
				if j>0 and k>0:
					var p:=base+petal*16+j*4+k
					for idx in [p-5,p-4,p,p,p-1,p-5]:st.add_index(idx)
	_tulip=st.commit()
	_garden=ShaderMaterial.new()
	_garden.shader=BLOOM
	_materials.append(_garden)
	return _tulip

func _bed(g:Geo,w:float,d:float,flowers:Array,offset:float,omit:=.0) -> void:
	var node:=MultiMeshInstance3D.new()
	node.name="Tulip bed"
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=_flower()
	mm.use_custom_data=true
	var cols:=maxi(2,roundi((w-.244)/.434))
	var rows:=maxi(2,roundi((d-.235)/.423))
	var poses:Array[Transform3D]=[]
	var colors:=PackedColorArray()
	for i in cols:
		for j in rows:
			var x:=((i+.5)/cols-.5)*(w-.261)+rng.randf_range(-.068,.068)
			var z:=((j+.5)/rows-.5)*(d-.256)+rng.randf_range(-.069,.069)
			if x*x+z*z<omit*omit:continue
			var h:=rng.randf_range(.647,1.058)
			var r:=rng.randf_range(.773,.973)
			var tilt:=Vector3(rng.randf_range(-.106,.188),rng.randf()*TAU,rng.randf_range(-.173,.211))
			var xf:=Basis.from_euler(tilt)*Basis.from_scale(Vector3(r,h,r))
			poses.append(Transform3D(g.frame*xf,g.offset+g.frame*Vector3(x,.367,z)))
			var wave:=x*.431+z*.249+.592*sin(x*1.966+offset)+offset
			var idx:=posmod(floori(wave+float(j%3)*.144+rng.randf()*.147),flowers.size())
			var seed:=Color.html(flowers[idx]).srgb_to_linear()
			seed.a=rng.randf()
			colors.append(seed)
	mm.instance_count=poses.size()
	for i in poses.size():
		mm.set_instance_transform(i,poses[i])
		mm.set_instance_custom_data(i,colors[i])
	node.multimesh=mm
	node.material_override=_garden
	node.extra_cull_margin=.16
	g.parent.add_child(node)

func _butterfly(g:Geo,x:float,y:float,z:float,hue:String) -> void:
	var insect:=group(g,"Butterfly",Vector3(x,y,z))
	insect.orb(0,0,0,.089,.097,.334,IRON,S)
	for side:float in [-1.,1.]:
		var wing:=group(insect,"Wing",Vector3(.028*side,.0,.0),Vector3(0,0,side*31.))
		for i in 2:
			var lift:=.186 if i==0 else -.147
			var width:=.342 if i==0 else .258
			wing.orb(side*.168,.0,lift*.618,width,.069,width*.772,IRON,S)
			wing.orb(side*.15,.026,lift*.591,width*.844,.057,width*.578,hue,L)
			wing.orb(side*.199,.056,lift*.577,.047,.019,.073,IVORY,S)
		wing.flush()
		sway(wing,Vector3.BACK,37.1*side,18.711,x*.814)
	insect.flush()
	_butterflies.append([insect.parent,insect.parent.position,x])

func edge(g:Geo) -> void:
	# Tall ribs wrap behind the garden and meet at a stained glass
	# lunette. Narrower side panes are set on a low brick plinth.
	for side in [-1.,1.]:
		g.box(7.476*side,.116,-8.717,11.765,1.183,2.518,FRAME,S)
		g.box(7.273*side,.438,-7.828,11.361,.796,.714,CLAY,S)
		g.box(7.273*side,.703,-7.781,11.362,.158,.622,SANDSTONE,S)
	g.box(.0,-.047,-8.717,3.254,.398,2.518,FRAME,S)
	g.tube(.0,.171,-7.48,.069,3.327,.066,GOLD,S,SIDE)
	for j in 8:
		var x:float=(j-3.5)*3.163
		if j in [3,4]:continue
		g.push(x,.036,-7.836)
		_window(g,3.183,j)
		g.pop()
	_lunette(g)
	for side:float in [-1.,1.]:
		g.push(side*13.647-.05,.0,.348,Vector3(.0,-side*90.,.0))
		_colonnade(g,side)
		g.pop()
	g.box(-.04,-.271,8.947,25.959,.818,1.63,FRAME,S)
	g.box(-.04,.063,8.779,25.987,.217,1.113,CLAY,S)
	g.box(-.04,.149,8.869,25.881,.152,.893,FRAME,S)
	for j in 16:
		var x:float=(j-7.5)*1.586
		g.box(x,.21,8.873,1.481,.126,.729,MOSAIC,S)
		g.hoop(x,.283,8.876,.627,.066,.621,HONEY,S,Vector3.ZERO,true)
		g.box(x,.283,8.865,.216,.056,.209,PANE,S,Vector3(0.,45.,0.))
		for s in [-1.,1.]:
			leaf(g,x+.473*s,.293,8.866,.23,.439,.083,WAX,Vector3(-90.,s*68.,.0))
		if j%2==0:
			g.tube(x+.796,.433,8.887,.285,.624,.291,FRAME,M)
			g.orb(x+.795,.791,8.881,.267,.298,.271,GOLD,S)
		else:
			sprig(g,x+.778,.25,8.892,.366,STEM,WAX,6)
	g.box(.0,.281,9.359,25.886,.087,.083,BRONZE,M)
	motes(g,DUST,Vector3(.0,3.251,-2.391),Vector3(23.87,2.03,11.6),172,.031,.078,3.453)
	light(-5.996,2.363,-1.126,"ffc476",1.436,4.174)
	light(1.433,2.712,3.858,"68deff",1.396,3.754)
	light(7.826,2.993,-5.864,"ffe178",1.942,5.647)

func _window(g:Geo,w:float,index:int) -> void:
	g.box(.0,1.634,-.29,w-.069,2.018,.122,PANE if index%2 else "6ab7ae",S)
	for k in 4:
		var x:float=(k-1.5)*w*.244
		g.box(x,1.637,-.216,.037,2.037,.046,FRAME,S)
		if k%2==0:g.box(x+.121,1.757,-.196,.066,1.516,.029,"c9eebe",K,Vector3(0,0,18.))
	g.box(0,1.863,-.136,w,.061,.11,FRAME,S)
	g.box(0,2.651,-.237,w,.211,.361,FRAME,S)
	g.bend(Vector3(0,.947,.057),Vector3(w*.478,0,0),Vector3(0,1.623,0),0.,PI,.131,FRAME,S,20)
	g.bend(Vector3(0,.947,.057),Vector3(w*.421,0,0),Vector3(0,1.467,0),0.,PI,.044,GOLD,S,17)
	for s in [-1.,1.]:
		g.box(s*w*.477,1.427,.123,.137,2.791,.215,FRAME,S)
		g.tube(s*w*.477,2.622,.127,.284,.097,.263,GOLD,S)
	g.tube(.0,1.923,.083,.055,1.442,.054,FRAME,M)
	g.orb(.0,2.348,.088,.179,.188,.155,HONEY,S)
	g.push(.0,1.265,.116,Vector3(-23.,.0,.0))
	for i in 5:
		var a:float=(i-2)*.699
		leaf(g,.235*sin(a),.235*cos(a),0,.193,.536,.086,[SANGUINE,LEMON,PEACH][index%3],Vector3(0,0,-rad_to_deg(a)),S)
	g.orb(.0,.0,.043,.168,.181,.077,BRASS,S)
	g.pop()
	for j in 3:
		var x:float=(j-1)*.749
		sprig(g,x,.719,.147,.483,STEM,WAX,7)

func _lunette(g:Geo) -> void:
	g.push(.0,.0,-8.414)
	g.box(.0,1.473,-.396,6.339,2.748,.344,FRAME,S)
	g.box(.0,1.536,-.231,6.109,2.271,.143,"6fb1ae",S)
	g.bend(Vector3(0,.363,.013),Vector3(3.131,0,0),Vector3(0,2.772,0),0.,PI,.17,FRAME,S,24)
	g.bend(Vector3(0,.368,.013),Vector3(2.983,0,0),Vector3(0,2.596,0),0.,PI,.045,HONEY,S,24)
	for j in 13:
		var a:float=PI*(j+.5)/13.
		g.rod(Vector3(0,.391,.016),Vector3(3.126*cos(a),.382+2.749*sin(a),.027),.067,FRAME,M)
	for s in [-1.,1.]:
		g.box(s*3.14,1.648,.108,.198,2.781,.296,FRAME,S)
		g.tube(s*3.147,2.986,.119,.381,.131,.358,GOLD,S)
		g.orb(s*3.147,3.127,.116,.247,.313,.25,LEMON,S)
		sprig(g,s*2.418,.608,.113,1.23,FRAME,LEAF,9)
		sprig(g,s*1.793,.597,.133,.763,STEM,WAX,7)
	g.push(0,1.704,.452,Vector3(-12.,0.,0.),Vector3(.833,1.063,.706))
	g.tube(.0,.0,.0,2.837,.194,2.833,FRAME,S,FRONT)
	g.tube(.0,.0,.146,2.598,.142,2.591,MOSAIC,S,FRONT)
	g.hoop(.0,.0,.231,2.697,.107,2.683,GOLD,S,FRONT,true)
	for j in 20:
		var a:float=j*TAU/20.
		var r:=.979 if j%2 else 1.018
		g.rod(Vector3(.776*cos(a),.777*sin(a),.227),Vector3(1.223*cos(a),1.223*sin(a),.227),.034,FRAME,S)
		leaf(g,r*cos(a),r*sin(a),.237,.206,.433,.059,"9cddbc" if j%2 else "f4cd65",Vector3(0,0,90.+rad_to_deg(a)),S)
	g.hoop(.0,.0,.288,1.803,.047,1.792,FRAME,S,FRONT,true)
	g.tube(.0,.0,.261,1.619,.116,1.619,FRAME,S,FRONT)
	g.tube(0,-.196,.362,.079,.83,.085,WAX,S)
	for s in [-1.,1.]:
		leaf(g,s*.269,-.359,.349,.211,.688,.096,WAX,Vector3(.0,.0,-s*53.),S)
		leaf(g,s*.196,.217,.396,.419,.731,.113,SANGUINE,Vector3(0,0,-s*19.),S)
	leaf(g,0,.336,.419,.417,.759,.142,LEMON,Vector3.ZERO,S)
	leaf(g,0,.159,.498,.473,.578,.147,PEACH,Vector3.ZERO,S)
	g.pop()
	g.pop()

func _colonnade(g:Geo,side:float) -> void:
	g.box(.0,.268,.0,16.263,1.176,1.922,FRAME,S)
	g.box(.0,.391,.881,15.944,.649,.251,MOSAIC,S)
	g.box(.0,.763,.897,16.109,.148,.207,GOLD,S)
	g.box(.0,.791,.0,16.088,.217,1.717,SOIL)
	for j in 5:
		var x:float=(j-2)*3.146
		g.push(x,.0,.024)
		g.bend(Vector3(.0,.881,-.13),Vector3(1.493,0,0),Vector3(0,1.64,0),.0,PI,.129,FRAME,S,16)
		g.bend(Vector3(.0,.884,.526),Vector3(1.493,0,0),Vector3(0,1.637,0),.0,PI,.084,FRAME,S,16)
		for k in 6:
			var a:float=PI*(k+.5)/6.
			g.tube(cos(a)*1.493,.88+1.625*sin(a),.211,.061,.688,.061,GOLD,S,FRONT)
		for k in 4:
			var xx:float=(k-1.5)*.67
			sprig(g,xx,.837,.144,.622,STEM,FERN,7)
			sprig(g,xx,.88,.379,.514,MOSS,WAX,6)
			var hue:String=[FUCHSIA,PEACH,LEMON,IVORY][posmod(j+k+int(side),4)]
			blossom(g,xx,1.331,.294,.398,hue,SANDSTONE,Vector3(-48.+side*7.,.0,j*31.),6)
		g.tube(1.526,1.191,.067,.126,1.586,.128,FRAME,S)
		g.orb(1.526,2.054,.074,.281,.404,.286,GOLD,S)
		g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	_planter(g,w,d)
	match index:
		0:
			_bed(g,w,d,[HYACINTH,IVORY,FUCHSIA],.81,1.883)
			_fountain(g)
			_butterfly(g,-1.357,1.671,.43,LEMON)
		1:
			_bed(g,w,d,[LEMON,PEACH],.94)
			_butterfly(g,.0,1.547,-.114,HYACINTH)
		2:
			_bed(g,w,d,[SANGUINE,LEMON,PEACH,FUCHSIA],1.38)
			_butterfly(g,-2.637,1.541,.883,AZURE)
			_butterfly(g,1.524,1.566,.166,IVORY)
		3:
			_bed(g,w,d,[FUCHSIA,IVORY],.017)
			_butterfly(g,.28,1.651,.512,LEMON)
		4:
			_bed(g,w,d,[SANGUINE,IVORY],.615)
			_butterfly(g,.397,1.631,.437,PEACH)
		5:
			_bed(g,w,d,[LEMON,SANGUINE],.38,1.1)
			_can(g,.0,.503,.0,1.249)
			_butterfly(g,1.362,1.716,-.091,AZURE)
		6:_pavilion(g,w,d)

func _planter(g:Geo,w:float,d:float) -> void:
	g.shade(.0,.012,.0,w*1.27,d*1.34,.69)
	g.soft(.0,.197,.0,w-.057,.392,d-.035,FRAME,S)
	g.soft(.0,.163,.0,w,.163,d,SANDSTONE,S)
	g.soft(.0,.368,.0,w-.028,.119,d-.013,BISCUIT,S)
	g.soft(.0,.406,.0,w-.216,.074,d-.214,SOIL)
	for sign_x in [-1.,1.]:
		for sign_z in [-1.,1.]:
			g.orb(sign_x*(w*.5-.15),.456,sign_z*(d*.5-.15),.276,.175,.271,HONEY,S)

func _fountain(g:Geo) -> void:
	g.push(.0,.337,-.117)
	g.turned("garden_pool",[[0.,0.],[1.631,0.],[1.649,.197],[1.817,.393],[1.823,.527],
		[1.691,.546],[1.623,.517],[1.553,.224],[.0,.197]],Vector3.ZERO,Vector3.ONE,SANDSTONE,S)
	g.tube(0,.344,0,3.24,.186,3.235,MOSAIC,E)
	g.tube(.0,.446,.0,3.167,.043,3.172,AZURE,E)
	g.hoop(0,.533,0,3.67,.127,3.669,BISCUIT,S,Vector3.ZERO,true)
	g.turned("garden_bowl",[[.0,.27],[.458,.282],[.521,.553],[.218,.664],[.191,.98],[.781,1.122],
		[.94,1.319],[.946,1.439],[.886,1.476],[.791,1.366],[.53,1.271],[0,1.218]],
		Vector3.ZERO,Vector3.ONE,BISCUIT,S)
	g.tube(0,1.311,.0,1.548,.125,1.559,AZURE,E)
	g.hoop(.0,1.438,.0,1.898,.079,1.89,GOLD,S,Vector3.ZERO,true)
	g.tube(.0,1.588,.0,.234,.464,.237,MOSAIC,S)
	g.orb(.0,1.817,.0,.268,.263,.268,GOLD,S)
	for k in 9:
		var a:float=TAU*k/9.
		g.push(.0,.0,.0,Vector3(0,rad_to_deg(a),0))
		g.wire(PackedVector3Array([Vector3(.0,1.837,.0),Vector3(.446,2.426,.0),
			Vector3(.689,1.68,0),Vector3(.677,1.36,0)]),.038,AZURE,V,10)
		g.wire(PackedVector3Array([Vector3(.783,1.39,.0),Vector3(1.127,1.724,.0),
			Vector3(1.369,.924,0),Vector3(1.325,.459,0)]),.057,AZURE,E,11)
		g.orb(1.328,.467,.0,.281,.091,.233,IVORY,S)
		g.pop()
	motes(g,SPRAY,Vector3(.0,1.38,.0),Vector3(.64,.172,.422),18,.072,.134,.769)
	motes(g,SPRAY,Vector3(.0,.478,.0),Vector3(1.479,.171,1.227),22,.059,.113,.441)
	g.pop()

func _can(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.push(x,y,z,Vector3(0,19.,-.0),Vector3.ONE*d)
	g.tube(.0,.485,.0,1.033,.889,1.036,CANOPY,S)
	g.tube(.0,.973,.0,.983,.079,.989,FRAME,S)
	g.hoop(0,.959,0,1.077,.127,1.069,GOLD,S,Vector3.ZERO,true)
	g.hoop(0,.097,0,1.067,.099,1.071,GOLD,S,Vector3.ZERO,true)
	g.bend(Vector3(.394,.523,.0),Vector3(.456,.0,.0),Vector3(0,.369,.0),-PI*.5,PI*.5,.107,MOSAIC,S,12)
	g.bend(Vector3(.0,.871,0),Vector3(.0,.0,.454),Vector3(0,.547,.0),0.,PI,.082,CANOPY,S,12)
	g.rod(Vector3(-.413,.222,.0),Vector3(-1.217,1.141,.0),.208,CANOPY,S)
	g.cone(-1.243,1.175,.0,.464,.266,.466,GOLD,S,Vector3(0,0,-139.))
	g.tube(-1.333,1.276,.0,.39,.051,.391,FRAME,S,Vector3(0,0,41.))
	g.push(-1.333,1.276,.0,Vector3(0,0,41.))
	for k in 7:
		var a:float=k*TAU/7.
		g.tube(cos(a)*.123,.032,sin(a)*.123,.043,.012,.043,BISCUIT,S)
	g.tube(.0,.033,.0,.053,.014,.052,BISCUIT,S)
	g.pop()
	blossom(g,.0,.526,.508,.501,IVORY,LEMON,Vector3(-13.,0,0))
	g.pop()

func _pavilion(g:Geo,w:float,d:float) -> void:
	var radius:=minf(d,w)*.462
	g.tube(0,.597,.0,1.994*radius,.547,1.996*radius,FRAME,S)
	g.turned("palm_house",[[.0,.0],[1.,.0],[.986,.86],[.884,1.304],[.598,1.674],[.148,1.8],[.0,1.874]],
		Vector3(0,.727,.0),Vector3(radius,1.,radius),CANOPY,E)
	for i in 11:
		var a:float=TAU*i/11.
		g.push(0,.0,.0,Vector3(0,rad_to_deg(a),0))
		g.box(0,1.197,radius,.067,.991,.077,FRAME,S)
		g.box(.234,1.212,radius-.029,.311,.69,.063,PANE,L,Vector3(0,15.,0))
		g.bend(Vector3(0,1.573,.0),Vector3(.0,.0,radius),Vector3(.0,.984,.0),.0,PI*.5,.064,GOLD,S,8)
		g.pop()
	g.hoop(.0,1.575,.0,radius*2.113,.108,radius*2.114,FRAME,S,Vector3.ZERO,true)
	g.tube(.0,2.582,.0,.286,.424,.281,FRAME,S)
	g.orb(.0,2.822,.0,.267,.343,.271,LEMON,S)
	for side in [-1.,1.]:
		sprig(g,.978*side,.429,.657,.576,FRAME,WAX,7)
		blossom(g,.971*side,.991,.739,.419,SANGUINE,LEMON,FACE,7)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,FRAME,SANDSTONE,GOLD,.527)
	for j in 3:
		var x:float=(j-1)*w*.313
		if j==1 and index==1:
			_can(goods,x+.113,.517,.0,.686)
		else:
			pot(goods,x,.526,.0,.761,.629,CLAY,SANDSTONE)
			sprig(goods,x,1.027,.0,.443,FRAME,WAX,8)
			var hue:String=[PEACH,LEMON,FUCHSIA,HYACINTH][j+index]
			blossom(goods,x,1.347,.067,.51,hue,LEMON,Vector3(-52.,0.,j*23.),7)
