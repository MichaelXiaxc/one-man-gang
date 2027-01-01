extends "res://gale_set.gd"

## A wet evening along the chandler's quay. The lamps in the hardware
## windows are reflected in the falling rain and the broken cobblestones.
const RAIN=preload("res://gale_drizzle.gdshader")
const OXIDE:="1d5d63"
const VERDIGRIS:="298a89"
const FOOT:="17293e"
const TIDE:="345170"
const PAINT:="963c37"
const VELVET:="6d2948"
const RUBBER:="161b33"
const CHAIN:="88a3ae"
const GLINT:="54e5de"
const PUNCH:="fb5073"
const CITRUS:="ffac4c"
const ORANGE:="e5572b"
const GUTTER:="294155"

func edge(g:Geo) -> void:
	_rain(g)
	# Three shops at different heights share an old cable and downpipe.
	g.box(.03,-.226,-8.857,26.248,1.314,2.86,FOOT)
	for pair in [[-4.807,4.803,0],[.615,5.967,1],[5.977,4.586,2]]:
		g.push(pair[0],.0,-7.993 if pair[2]==1 else -7.736)
		_shop(g,pair[1],pair[2])
		g.pop()
	for side:float in [-1.,1.]:
		g.push(side*9.076,.0,-8.531)
		_eaves(g,side)
		g.pop()
		g.push(side*13.416,-.006,.35,Vector3(0,-90.*side,0))
		_sidewalk(g,side)
		g.pop()
	_boat(g)
	_pier(g)
	light(-9.612,2.116,-3.831,"48e8d3",3.331,5.118)
	light(-4.784,1.452,-7.158,"ffac49",2.48,4.282)
	light(1.063,1.827,-7.291,"ffad78",2.391,6.23)
	light(9.551,2.139,-3.682,"ff3f63",3.721,5.338)
	light(8.84,1.384,6.128,"e95427",2.479,4.169)

func _rain(g:Geo) -> void:
	var node:=MultiMeshInstance3D.new()
	node.name="Drizzle"
	var mm:=MultiMesh.new()
	mm.mesh=QuadMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.instance_count=629
	for k in mm.instance_count:
		var pos:=Vector3(rng.randf_range(-16.13,15.05),0.,rng.randf_range(-11.,12.76))
		mm.set_instance_transform(k,Transform3D(Basis.IDENTITY,pos))
		mm.set_instance_custom_data(k,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	var rain:=ShaderMaterial.new()
	rain.shader=RAIN
	_materials.append(rain)
	node.multimesh=mm
	node.material_override=rain
	node.extra_cull_margin=6.
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.parent.add_child(node)

func _shop(g:Geo,width:float,index:int) -> void:
	var body:String=[OXIDE,PAINT,TIDE][index]
	var trim:String=[VERDIGRIS,ORANGE,"d64850"][index]
	var height:float=[2.354,2.891,2.378][index]
	var color:String=[CITRUS,"ffcb79","ff9381"][index]
	g.box(0,height*.407,-.936,width,height*1.228,2.012,body)
	g.soft(.0,.39,.067,width-.109,.797,.428,FOOT,S)
	g.box(.0,.633,.122,width-.237,.177,.342,trim,S)
	g.box(.0,1.484,.117,width-.236,1.27,.168,color,L)
	for k in 12:
		var x:float=(k-5.5)*(width-.14)/11.
		g.box(x,1.426,.226,.069,1.49,.117,FOOT,M)
		if k<11:
			var h:=rng.randf_range(.061,.352)
			g.box(x+(width-.14)/22.,.833+.5*h,.24,.297,h,.096,FOOT if k%3==1 else body,S)
	g.box(0,1.556,.254,width-.012,.057,.084,FOOT,S)
	g.box(0,.869,.218,width-.032,.118,.162,FOOT,S)
	g.box(0,2.097,.089,width-.025,.223,.416,FOOT,S)
	for side:float in [-1.,1.]:
		g.box(side*(width*.5-.086),1.243,.064,.187,2.588,.396,body,S)
		g.tube(side*(width*.5-.064),1.706,.246,.102,3.459,.106,CHAIN,M)
		g.tube(side*(width*.5-.059),.44,.246,.136,.156,.138,BRONZE,M)
		g.tube(side*(width*.5-.059),1.521,.246,.136,.156,.138,BRONZE,M)
	_sheet(g,0,height,-.241 if index==1 else -.138,width+.014,1.31,trim,17.)
	g.tube(0,height-.246,.382 if index==1 else .485,.108,width,.11,BRASS,M,SIDE)
	rope(g,Vector3(-width*.473,height+.352,.366),Vector3(width*.462,height+.173,.366),.386,.044,RUBBER)
	match index:
		0:
			for k in 3:
				var x:float=(k-1)*1.302
				var board:=group(g,"Saw",Vector3(x,1.737,.351),Vector3(-34.,0.,.0))
				gear(board,.0,.0,.0,.857,13,BRASS if k%2 else CHAIN)
				board.flush()
				spin(board,Vector3.BACK,.6 if k==1 else -.91)
		1:
			g.soft(.179,1.659,.279,3.672,1.562,.269,FOOT,S,Vector3(-34.,0.,0.))
			var sign:=group(g,"Shop sign",Vector3(.134,1.713,.592),Vector3(-32.,0.,-7.))
			_anchor(sign)
			sign.flush()
			sway(sign,Vector3.BACK,2.93,1.64,1.)
			for s in [-1.,1.]:
				g.push(s*2.226,.0,.119)
				_lamp(g,1.589,.338,.572,ORANGE)
				g.pop()
		2:
			for k in 7:
				var x:float=(k-3)*.537
				g.tube(x,1.891,.391,.057,.506,.06,FOOT,M)
				var d:=.391 if k%2==0 else .287
				g.gem(x,1.602,.393,d,.252,d,COPPER if k%2 else CHAIN,M,FRONT)
				g.tube(x,1.601,.532,d*.337,.02,d*.34,RUBBER,M,FRONT)

func _sheet(g:Geo,x:float,y:float,z:float,w:float,d:float,col:String,tilt:float) -> void:
	g.push(x,y,z,Vector3(tilt,.0,.0))
	g.box(0,-.043,0,w,.136,d,FOOT,M)
	g.box(0,.016,0,w,.056,d,col,S)
	var n:=maxi(5,roundi(w/.261))
	for i in n:
		var px:=w*((i+.5)/n-.5)
		g.box(px,.056,0,.043,.064,d,col,S)
	g.box(0,.034,.49*d,w,.063,.047,BRASS,S)
	g.pop()

func _spanner(g:Geo,x:float,y:float,z:float,length:float,col:String,roll:float,m:=S) -> void:
	g.push(x,y,z,Vector3(0,0,roll),Vector3.ONE*length)
	plate(g,"spanner",PackedVector2Array([Vector2(-.042,-.375),Vector2(.042,-.375),
		Vector2(.051,.206),Vector2(.124,.252),Vector2(.149,.342),Vector2(.11,.439),
		Vector2(.059,.477),Vector2(.061,.323),Vector2(.0,.286),Vector2(-.068,.322),
		Vector2(-.068,.481),Vector2(-.128,.421),Vector2(-.149,.325),
		Vector2(-.121,.246),Vector2(-.043,.195)]),Vector3.ZERO,Vector3(1.,1.,.082),col,m)
	g.hoop(.0,-.372,.0,.223,.085,.223,col,m,FRONT)
	g.hoop(.0,-.372,.0,.177,.065,.176,col,m,FRONT)
	g.soft(0,-.089,.04,.052,.42,.014,OXIDE if m==L else GRAPHITE,S)
	g.pop()

func _hammer(g:Geo,x:float,y:float,z:float,length:float,col:String,roll:float,m:=S) -> void:
	g.push(x,y,z,Vector3(0,0,roll),Vector3.ONE*length)
	g.soft(0,-.082,0,.096,.807,.086,col if m==L else MAPLE,m)
	g.soft(0,-.299,.0,.134,.371,.121,col,m)
	g.soft(.025,.309,0,.356,.174,.153,col,m)
	g.tube(.204,.308,.0,.23,.106,.224,col,m,SIDE)
	plate(g,"hammer",PackedVector2Array([Vector2(-.101,.391),Vector2(-.212,.378),Vector2(-.32,.352),
		Vector2(-.376,.242),Vector2(-.343,.222),Vector2(-.213,.276),Vector2(-.131,.246)]),Vector3.ZERO,Vector3(1,1,.121),col,m)
	g.pop()

func _lamp(g:Geo,y:float,z:float,d:float,hue:String) -> void:
	g.push(0,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.tube(0,.833,0,.055,.753,.056,RUBBER,M)
	g.cone(0,.42,0,.919,.426,.917,hue,S)
	g.orb(0,.018,0,.713,.767,.717,CITRUS,N)
	g.hoop(.0,-.227,.0,.734,.087,.736,FOOT,M)
	g.tube(.0,-.382,.0,.461,.096,.467,hue,M)
	for j in 5:
		var a:float=TAU*j/5
		g.tube(.347*cos(a),.004,.347*sin(a),.042,.484,.042,FOOT,M)
	g.pop()

func _sidewalk(g:Geo,side:float) -> void:
	# Mooring cleats and timber bumpers frame the central landing.
	g.box(0,-.761,.681,15.693,1.527,.318,GUTTER,S)
	g.box(0,.027,.699,15.764,.121,.29,BRONZE,S)
	for j in 7:
		var x:float=(j-3)*2.478
		g.tube(x,-.525,.493,.369,2.014,.359,TIMBER)
		for h:float in [.197,.285,.372]:g.hoop(x,h,.493,.412,.073,.412,HONEY,F)
		g.tube(x,.483,.493,.297,.034,.298,MAPLE)
		if j<6:rope(g,Vector3(x,.284,.452),Vector3(x+2.478,.284,.452),.293,.037,HONEY,F,7)
		if j%2==0:
			g.hoop(x,-.562,.286,.817,.198,.806,RUBBER,S,FRONT)
			g.hoop(x,-.562,.302,.652,.157,.647,RUBBER,S,FRONT)
	for k in 3:
		var x:float=-6.47+k*4.56
		g.hoop(x,-1.241,-.448,.936,.234,.936,VERMILION,S)
		for i in 4:
			var a:=i*PI*.5
			g.box(x+.399*cos(a),-1.24,.399*sin(a)-.448,.123,.218,.15,COTTON,S,Vector3(0,-90.*i,0))
	if side>0.:
		var pontoon:=group(g,"Coal lighter",Vector3(3.29,-1.33,-.553))
		pontoon.soft(.0,.023,.0,6.392,.806,1.646,FOOT,S)
		pontoon.box(.0,.417,.0,6.223,.042,1.551,MAPLE)
		for j in 4:
			var x:float=(j-1.5)*1.446
			crate(pontoon,x,.428,.0,1.29,.966,1.351,TIMBER,MAPLE)
			for k in 9:pontoon.gem(x+rng.randf_range(-.437,.437),1.32,rng.randf_range(-.454,.454),.466,.427,.491,RUBBER if k%2==0 else GUTTER,M,Vector3(k*7.,k*82.,7.))
		pontoon.flush()
		sway(pontoon,Vector3.BACK,1.61,1.371,.51,Vector3(0,.091,0))

func _boat(g:Geo) -> void:
	var boat:=group(g,"Harbour launch",Vector3(-13.719,-1.348,-.723),Vector3(0,4.1,0))
	boat.push(0,0,0,TOP)
	var bow:=PackedVector2Array([Vector2(-.89,-2.776),Vector2(.893,-2.776),Vector2(.959,1.357),
		Vector2(.775,2.064),Vector2(.468,2.757),Vector2(.0,3.184),
		Vector2(-.472,2.757),Vector2(-.792,2.059),Vector2(-.96,1.357)])
	plate(boat,"prow",bow,Vector3.ZERO,Vector3(1.04,1.032,.923),PAINT)
	plate(boat,"prow",bow,Vector3(0,0,.391),Vector3(1.091,1.04,.189),MILK)
	plate(boat,"prow",bow,Vector3(0,0,.496),Vector3(1.,1.,.086),OXIDE)
	boat.pop()
	boat.soft(.0,1.103,-.399,1.523,1.327,1.821,MILK,S)
	boat.box(.0,1.367,-.391,1.556,.492,1.866,GUTTER,S)
	boat.soft(.0,1.797,-.411,1.749,.205,2.027,VERMILION,S)
	boat.tube(.0,2.223,-.331,.078,.918,.078,CHAIN,M)
	boat.tube(.0,2.166,-.348,.338,.592,.344,FOOT,M)
	boat.tube(.0,2.494,-.349,.384,.114,.387,ORANGE,S)
	boat.orb(.0,2.731,-.327,.184,.227,.183,CITRUS,L)
	for k in 4:boat.box(0,.563,1.018+.462*k,1.531,.082,.253,TIMBER)
	boat.hoop(.0,.752,1.526,.93,.178,.942,HONEY,F)
	for k in 3:boat.hoop(.0,.811+k*.064,1.526,.817-k*.116,.08,.826-k*.116,HONEY,F)
	boat.flush()
	sway(boat,Vector3.RIGHT,2.1,1.35,.0,Vector3(.049,.105,.0))

func _pier(g:Geo) -> void:
	g.box(.0,-.756,8.499,25.882,1.441,.827,FOOT)
	for j in 36:
		var x:float=(j-17.5)*.712
		g.box(x,-.031,8.612,.692,.248,1.056,TIMBER if j%4 else BRONZE)
		g.gem(x,.103,8.901,.083,.024,.086,CHAIN,M)
	for k in 11:
		var x:float=(k-5)*2.513
		g.tube(x,-.691,9.04,.436,2.136,.437,BRONZE)
		g.tube(x,.343,9.04,.468,.127,.467,MAPLE)
		g.hoop(x,.246,9.041,.509,.143,.514,HONEY,F)
		if k<10:
			rope(g,Vector3(x,.237,9.071),Vector3(x+2.513,.237,9.071),.407,.081,HONEY,F,9)
			if k in [2,5,9]:
				g.hoop(x+1.172,.215,8.615,.89,.182,.887,VERMILION,S)
				for j in 4:
					var a:float=j*PI*.5
					g.box(x+1.17+.384*cos(a),.213,8.615+.384*sin(a),.139,.171,.149,IVORY,S)
			elif k%2==0:
				for j in 3:g.hoop(x+1.168,.154+.069*j,8.603,.753-.073*j,.072,.754-.073*j,HONEY,F)
		if k%3==1:
			g.tube(x,.569,9.04,.334,.359,.339,ORANGE,L)
			g.tube(x,.764,9.04,.397,.134,.399,FOOT,S)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index in [0,2]:
		# Glazed doors face the quay at the end of each workshop.
		g.push(.0,1.064,d*.5-.007)
		g.box(0,0,0,w-.267,1.632,.108,GUTTER,S)
		g.box(0,.182,.032,w-.425,.912,.102,CITRUS if index==0 else "ff9182",L)
		for k in 6:g.box((k-2.5)*.376,.187,.104,.071,1.074,.079,FOOT,M)
		g.box(.0,.217,.116,w-.379,.057,.067,FOOT,M)
		g.box(.0,-.32,.091,w-.287,.108,.099,COPPER,M)
		g.box(0,.714,.087,w-.049,.107,.145,VERDIGRIS if index==0 else PAINT,S)
		g.pop()
		g.push(0,0,0,Vector3(0,90. if index==0 else -90.,0))
		_warehouse(g,d,w,index==0)
		g.pop()
	elif index in [1,3]:
		plinth(g,w,d,.469,FOOT,OXIDE if index==1 else PAINT,BRASS)
		var n:=4 if index==1 else 2
		for i in n:
			var x:float=(i+.5)*w/n-.5*w
			var h:=rng.randf_range(1.014,1.543)
			g.tube(x,.391+.5*h,.0,.349,h,.351,BRONZE,M)
			g.tube(x,h+.389,.0,.46,.244,.461,COPPER,S)
			g.tube(x,h+.503,.0,.344,.032,.342,RUBBER,M)
			for j in 2:g.hoop(x,h*(.27+j*.336)+.366,.0,.431,.071,.431,CHAIN,M)
		g.rod(Vector3(-w*.432,.859,d*.373),Vector3(w*.432,.859,d*.373),.086,CHAIN,M)
		g.rod(Vector3(-w*.432,.939,d*.373),Vector3(w*.432,.939,d*.373),.042,RUBBER,M)
	else:
		_cistern(g,w,d)

func _warehouse(g:Geo,w:float,d:float,west:bool) -> void:
	var hue:=OXIDE if west else PAINT
	var hi:=GLINT if west else PUNCH
	var base:=VERDIGRIS if west else ROSE
	var z:=d*.43
	g.shade(0,.011,.0,w*1.221,d*1.34,.874)
	g.box(0,1.109,.0,w-.056,2.261,d-.177,FOOT,S)
	g.box(0,.414,.0,w-.023,.793,d-.042,hue,S)
	g.box(0,.838,.001,w-.036,.132,d-.033,base,S)
	g.box(0,1.433,z,w-.402,1.064,.102+d*.092,hi,L)
	for k in 15:
		g.box((k-7)*w*.07,1.381,z+.154,.097,1.133,.111,GUTTER,M)
	g.box(.0,1.368,z+.17,w-.152,.068,.106,FOOT,M)
	for j in [-1.,1.]:
		g.box(j*w*.457,1.09,.0,.314,2.38,d-.023,hue,S)
		g.tube(j*w*.47,1.09,z+.14,.151,2.44,.149,COPPER,S)
		for k in 3:g.tube(j*w*.47,.313+.722*k,z+.14,.203,.124,.201,BRASS,M)
	_sheet(g,.0,2.296,.0,w+.035,d*1.002,hue,13.4)
	g.tube(.0,2.09,d*.479,.16,w,.161,CHAIN,M,SIDE)
	# Baked enamel panels are laid on the pitched shop roofs.
	var pitch:=Vector3(13.4,0,0)
	g.push(.0,2.476,.0,pitch)
	g.soft(0,0,0,w*.809,.176,d*.636,FOOT,S)
	for s in [-1.,1.]:
		g.box(0,.105,s*d*.287,w*.771,.044,.04,hi,L)
	if west:
		g.push(0,.234,0,TOP)
		_spanner(g,.0,.0,.0,2.798,hi,91.,L)
		g.pop()
	else:
		g.push(.983,.234,0,TOP)
		_hammer(g,.0,-.072,.0,1.641,hi,-66.,L)
		g.pop()
		var wheel_frame:=group(g,"Enamel gears",Vector3(-1.17,.221,0),TOP)
		gear(wheel_frame,.0,.0,.0,1.201,13,CITRUS)
		wheel_frame.flush()
		spin(wheel_frame,Vector3.BACK,.837)
	g.pop()

func _cistern(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.34,FOOT,OXIDE,COPPER)
	g.soft(-.641,.891,.002,2.792,1.097,d-.337,VERDIGRIS,S)
	louvre(g,-.631,1.444,.02,2.551,d-.469,14,OXIDE,TOP)
	for j in 3:
		var x:float=-1.594+j*.756
		g.tube(x,.852,-.828,.204,1.053,.207,BRASS,M)
		g.bend(Vector3(x,1.45,-.454),Vector3(0,.0,.373),Vector3(0,.366,.0),0.,PI,.192,COPPER,S,8)
		g.tube(x,1.438,-.079,.255,.247,.259,CHAIN,M)
	g.push(1.461,.33,0)
	g.turned("cistern",[[0,0],[.667,0],[.711,.054],[.729,1.473],[.675,1.478],[.628,.693],[0,.692]],Vector3.ZERO,Vector3.ONE,PAINT,S)
	for j in 3:g.hoop(0,.159+.635*j,.0,1.558,.128,1.558,BRASS,M,Vector3.ZERO,true)
	g.tube(0,1.297,0,1.324,.087,1.32,GLINT,E)
	for k in 7:
		var a:float=k*2.753
		g.orb(.374*cos(a),1.352,.373*sin(a),.153,.104,.152,MILK,S)
	g.pop()
	g.tube(1.47,1.387,.936,.151,2.17,.158,CHAIN,M)
	g.bend(Vector3(1.47,2.45,.488),Vector3(0,.0,.443),Vector3(0,.43,.0),.0,PI,.161,CHAIN,M,11)
	g.tube(1.47,2.119,.041,.091,.785,.099,GLINT,G)
	motes(g,SPRAY,Vector3(1.47,1.688,.047),Vector3(.15,.07,.16),12,.066,.128,.387)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,FOOT,OXIDE,BRASS,.713)
	var n:=2 if index==1 else 3
	for j in n:
		var x:float=(j+.5)*w/n-w*.5
		var hue:String=[VERMILION,CITRUS,TURQUOISE][(j+index)%3]
		goods.push(x,.716,.0)
		goods.soft(0,.27,.0,.914,.547,.733,hue,S)
		goods.box(.0,.389,.0,.932,.051,.751,FOOT,M)
		for k in [-1.,1.]:
			goods.box(k*.283,.354,.38,.113,.154,.048,CHAIN,M)
			goods.box(k*.224,.602,.0,.059,.198,.075,FOOT,M)
		goods.soft(.0,.694,.0,.514,.094,.097,FOOT,M)
		goods.pop()

func _anchor(g:Geo) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*.922)
	g.hoop(0,.434,0,.396,.098,.399,GLINT,L,FRONT)
	g.rod(Vector3(0,.318,0),Vector3(0,-.496,0),.124,GLINT,L)
	g.rod(Vector3(-.372,.138,.0),Vector3(.372,.138,.0),.101,GLINT,L)
	g.bend(Vector3(0,-.014,0),Vector3(.625,0,0),Vector3(0,.491,0),PI+.16,TAU-.16,.11,GLINT,L,16)
	for side:float in [-1.,1.]:
		g.pennant(side*.627,-.061,.0,.302,.251,.085,GLINT,L,Vector3(0,0,side*163.))
		for k in 2:
			g.bend(Vector3(side*(1.02+k*.33),.06,.0),Vector3(.18,0,0),Vector3(.0,.174,0),PI,TAU,.057,APRICOT,L,6)
		g.rod(Vector3(side*.947,.226,0),Vector3(side*1.439,.226,0),.034,APRICOT,L)
	g.pop()

func _eaves(g:Geo,side:float) -> void:
	g.box(0,.771,.0,3.65,1.644,1.797,OXIDE if side<0. else VELVET,S)
	_sheet(g,.0,1.638,0,3.685,1.931,TIDE if side<0. else VELVET,17.)
	g.box(.0,.963,.918,3.43,.688,.068,FOOT)
	for j in 7:
		g.box((j-3)*.454,.964,.976,.361,.542,.041,CITRUS if j%3 else "e67638",L)
	for k in 2:
		var x:float=side*(.984-k*.573)
		g.tube(x,1.659,.19,.344,1.044,.342,BRASS,M)
		g.tube(x,2.144,.19,.449,.213,.451,BRONZE,M)
		g.tube(x,2.179,.192,.376,.192,.38,RUBBER,M)
	g.rod(Vector3(-side*.195,1.739,.011),Vector3(-side*.195,2.936,.019),.061,STEEL,M)
	rope(g,Vector3(-side*.195,2.929,.0),Vector3(side*4.034,2.15,1.039),.596,.052,RUBBER)
