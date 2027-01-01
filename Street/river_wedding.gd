extends "res://river_set.gd"

## Wedding garden at golden hour. The cake, fountain, flower-lined
## bandstand and musicians' gramophone leave the two banquet aisles open.
const RUBY:="b12444"
const WINE:="71223c"
const PLUM:="48263d"
const BLUSH:="ffb3a2"
const PEONY:="e75971"
const MAGNOLIA:="fff0c9"
const LACE:="fff7dd"
const COPPER:="b06043"
const GILT:="f3b75d"
const OLIVE:="6c8846"
const LEAVES:="2a5643"
const DEEP:="142e31"
const LAKE:="33626d"
const BERRY:="ed3857"
const PINK:="f78487"
const FLOWERS:=[PEONY,BLUSH,MAGNOLIA,BERRY,BLUSH,IVORY]
var _swans:Array=[]
var _party:=false

func live(frame) -> void:
	_party=frame.won

func animate(t:float) -> void:
	super.animate(t)
	for entry in _swans:
		var node:Node3D=entry[0]
		var base:Transform3D=entry[1]
		var side:float=entry[2]
		var lean:=.027*sin(1.856*t) if not _party else .074+.027*sin(t*3.429)
		base.basis=base.basis*Basis(Vector3.BACK,side*lean)
		base.origin.y+=.028*cos(1.856*t)
		node.transform=base

func edge(g:Geo) -> void:
	# A wrought iron rose garden is wrapped around the dance floor.
	# Layered foliage slopes away from the upper trellis.
	for k in 53:
		var x:float=(k-26)*.547
		var h:=rng.randf_range(.79,1.58)
		var z:=rng.randf_range(-10.03,-9.18)
		g.orb(x,h*.44,z,1.449,h,1.631,LEAVES if k%3==0 else DEEP)
		sprig(g,x,h*.601,z+.467,.846,LEAVES,OLIVE,6)
		if k%3==0 and absf(x)>1.23:blossom(g,x,h*.748,z+.873,.467,FLOWERS[k%6],GILT)
	for side:float in [-1.,1.]:
		g.push(side*13.732,-.176,.279,Vector3(0.,-side*90.,0.))
		_parterre(g)
		g.pop()
		g.push(side*8.259,0.,-8.451)
		_trellis(g,8.836)
		g.pop()
		# The pergola behind the couple cuts a high, rounded silhouette.
		g.push(side*6.406,0.,-7.713)
		for s in [-1.,1.]:
			g.rod(Vector3(s*1.934,.05,0),Vector3(s*1.934,2.777,0),.092,GILT,S)
			g.orb(s*1.934,2.776,0,.181,.182,.182,MAGNOLIA,L)
		g.bend(Vector3(0,2.782,.048),Vector3(1.943,0,0),Vector3(0,.632,0),PI,TAU,.034,TIMBER,S,21)
		for k in 15:
			var a:float=PI*(1.+(k+.5)/15.)
			g.orb(1.934*cos(a),2.755+.636*sin(a),.061,.107,.158,.105,MAGNOLIA,L)
		g.valance(0,2.516,.019,3.893,1.359,.55,PEONY if side<0. else BLUSH)
		for s in [-1.,1.]:
			g.valance(s*1.719,1.833,.127,.569,1.617,.4,WINE)
			blossom(g,s*1.721,1.884,.382,.532,IVORY,GILT)
			g.rod(Vector3(s*1.782,.013,.112),Vector3(s*1.781,1.68,.111),.144,COPPER,S)
		g.pop()
	# The camera looks over a low hedge dotted with paper lanterns.
	g.box(-.04,-.278,8.932,25.701,.655,1.833,DEEP)
	g.box(-.04,.116,8.226,25.679,.182,.173,GILT,S)
	for k in 12:
		var x:float=(k-5.5)*2.133
		g.soft(x,.081,8.951,2.109,.349,1.219,LEAVES)
		for j in 5:
			var u:float=x+(j-2)*.389
			sprig(g,u,.163,8.941,.391,LEAVES,OLIVE,5)
			blossom(g,u,.368,8.946+.137*sin(float(j)),rng.randf_range(.26,.407),FLOWERS[(k+j)%6],GILT)
		if k%2==0:
			_lantern(g,x+.977,.157,8.971,.87)
	for s in [-1.,1.]:
		light(s*6.907,2.017,-6.073,"ff905d",2.736,4.442)
		light(s*10.889,1.733,1.108,"ffc078",1.966,4.197)
	light(0.,3.593,-4.457,"ffceb3",1.301,5.363)
	motes(g,PETAL,Vector3(-.04,3.962,.418),Vector3(24.32,.726,15.49),68,.057,.152,4.421)
	motes(g,DUST,Vector3(.027,2.327,-6.707),Vector3(23.7,2.117,2.16),51,.027,.072,2.231)
	# Pressed rose petals rest on the carpet, never in the active aisle.
	for i in 134:
		var s:float=1. if i%2==0 else -1.
		var x:=s*rng.randf_range(8.59,12.53) if i%4<2 else rng.randf_range(-11.1,11.1)
		var z:=rng.randf_range(-6.43,7.22) if i%4<2 else s*rng.randf_range(5.62,7.17)
		leaf(g,x,.012,z,.075,.134,.019,FLOWERS[i%6],Vector3(-90.,rng.randf_range(0.,360.),0.))

func _trellis(g:Geo,w:float) -> void:
	g.box(0,-.091,0,w,.551,1.822,DEEP)
	g.soft(0,.434,-.258,w,.823,1.227,LEAVES)
	for k in 7:
		var x:float=(k-3)*w/7.
		g.orb(x,.906,-.318,1.378,1.176,1.227,MOSS if k%2==0 else FERN)
		sprig(g,x,.693,-.03,.899,LEAVES,OLIVE,5)
		g.rod(Vector3(x,0,.435),Vector3(x,2.122,.435),.049,BRASS,S)
		g.bend(Vector3(x,1.756,.441),Vector3(.391,0,0),Vector3(0,.597,0),0.,PI,.036,GILT,S,9)
		for j in 3:
			blossom(g,x+(j-1)*.326,1.084+.358*sin(float(j)*1.6),.619,.463,FLOWERS[(k*2+j)%6],GILT)
	g.box(0,.171,.619,w,.281,.543,PLUM)
	g.box(0,.341,.644,w,.088,.619,GILT,S)

func _parterre(g:Geo) -> void:
	g.box(0,-.118,0,16.507,.723,2.367,DEEP)
	g.box(0,.302,1.059,16.571,.324,.259,WINE)
	g.box(0,.486,1.059,16.571,.083,.302,GILT,S)
	for i in 7:
		var x:float=(i-3)*2.313
		g.soft(x,.386,-.033,2.29,.65,1.812,LEAVES)
		flowerbox(g,x,.589,.473,2.234,.693,WINE,FLOWERS)
		if i%2==0:
			_lantern(g,x,.736,-.31,1.52)
			for s in [-1.,1.]:sprig(g,x+s*.696,.689,-.393,.773,OLIVE,LEAVES,7)
		else:
			# Clipped topiary with a scatter of flowering buds.
			g.tube(x,1.018,-.291,.187,.814,.192,TIMBER)
			g.orb(x,1.624,-.291,1.582,1.528,1.591,MOSS)
			for j in 17:
				var a:=TAU*j/17.
				var h:=1.523+.411*sin(j*2.732)
				blossom(g,x+.663*cos(a),h,-.291+.667*sin(a),.28,FLOWERS[(j+i)%6],GILT)
			blossom(g,x,2.341,-.263,.438,BLUSH,GILT,TOP)
			sprig(g,x-.369,2.032,-.207,.523,OLIVE,FERN,5)
			sprig(g,x+.417,1.984,-.126,.563,LEAVES,OLIVE,5)

func _lantern(g:Geo,x:float,y:float,z:float,h:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*h)
	g.tube(0,.068,0,.544,.136,.541,COPPER,S)
	g.tube(0,.301,0,.158,.395,.159,GILT,S)
	g.orb(0,.586,0,.517,.618,.511,"ffc673",L)
	for k in 6:
		var a:float=TAU*k/6
		var u:=Vector3(.262*cos(a),0,.262*sin(a))
		g.bend(Vector3(0,.596,0),u,Vector3(0,.33,0),-PI*.5,PI*.5,.027,GILT,S,9)
	g.gem(0,.907,0,.28,.126,.287,BRASS,S)
	g.orb(0,1.017,0,.101,.169,.106,GILT,S)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	g.shade(0,.009,.047,w*1.36+.331,d*1.423+.337,.72)
	match index:
		0,1:
			_cake_table(g,w,d)
			if index==0:_wedding_cake(g)
			else:_fountain(g)
		2:_gazebo(g,w,d)
		3:_gramophone(g,w,d)

func _gazebo(g:Geo,w:float,d:float) -> void:
	g.soft(0,.172,0,w,.343,d,PLUM,S)
	g.soft(0,.314,0,w-.102,.168,d-.143,GILT,S)
	g.soft(0,.448,0,w-.229,.144,d-.237,IVORY)
	g.soft(0,.519,0,w-.577,.037,d-.357,LAKE,V)
	var pool:=MeshInstance3D.new()
	var pond:=PlaneMesh.new()
	pond.size=Vector2(w-.619,d-.371)
	var water:=ShaderMaterial.new()
	water.shader=preload("res://river_pool.gdshader")
	water.set_shader_parameter("size",pond.size)
	water.set_shader_parameter("fountain",Vector2(0,.113))
	pool.material_override=water
	pool.mesh=pond
	pool.position.y=.539
	pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.parent.add_child(pool)
	_materials.append(water)
	for k in 7:
		var a:float=TAU*k/7.
		g.orb(.439*cos(a),.57,.122+.567*sin(a),.426,.048,.457,OLIVE)
		if k%2==0:blossom(g,.439*cos(a),.639,.122+.567*sin(a),.299,BLUSH,GILT,TOP)
	for side:float in [-1.,1.]:
		var x:=side*3.326
		baluster(g,x,.463,-.483,.476,1.683,IVORY)
		g.tube(x,2.177,-.483,.524,.137,.527,GILT,S)
		g.orb(x,2.349,-.483,.299,.309,.301,MAGNOLIA,L)
		flowerbox(g,x,.511,.41,.938,.684,WINE,[ROSE,BLUSH,MAGNOLIA],true)
		var swan:=group(g,"Porcelain swan",Vector3(side*1.267,.532,.578),Vector3(-27.,0,0))
		_swan(swan,side)
		swan.flush()
		_swans.append([swan.parent,swan.parent.transform,side])
		g.rod(Vector3(side*2.443,.547,-.758),Vector3(side*2.443,2.291,-.758),.062,BRASS,S)
	# The pergola is modelled as two concentric rails, tied with flowers.
	for k in 2:
		g.bend(Vector3(0,2.046,-.479),Vector3(3.343-.153*k,0,0),Vector3(0,1.446-.148*k,0),0.,PI,.083,GILT,S,33)
	for i in 25:
		var a:float=(i+.5)*PI/25.
		var x:=3.335*cos(a)
		var y:=2.057+1.439*sin(a)
		g.orb(x,y-.131,-.468,.147,.154,.153,MAGNOLIA,L)
		if i%2==0:
			blossom(g,x,y+.096,-.445,.447,FLOWERS[(i+1)%6],GILT)
			for s in [-1.,1.]:
				leaf(g,x+s*.235,y+.066,-.537,.198,.478,.124,FERN,Vector3(-21.,0,s*56.))
	for i in 6:
		var x:float=(i-2.5)*1.167
		g.valance(x,.406,d*.5,1.162,.341,.138,PEONY)
		g.orb(x-.572,.337,d*.51,.147,.148,.132,GILT,S)

func _swan(g:Geo,side:float) -> void:
	g.orb(side*.253,.356,0,1.943,.976,.982,LACE,V)
	g.orb(side*.539,.498,.31,1.477,.592,.537,MAGNOLIA,S,Vector3(0,0,side*14.))
	for i in 5:
		var x:=side*(.327+i*.171)
		leaf(g,x,.501+.077*i,.586-i*.053,.331,1.016-i*.053,.217,LACE,Vector3(-12.,0,-side*(63.-4.*i)),V)
	g.orb(side*1.081,.748,-.043,.79,.342,.518,LACE,V,Vector3(0,0,side*29.))
	var key:="river_neck_left" if side<0. else "river_neck_right"
	if not g.assets.has(key):g.assets[key]=_neck(side)
	g._put(key,V,Vector3.ZERO,Vector3.ONE,LACE,Vector3.ZERO)
	# Opposed beaks close the loop made by both necks.
	g.push(-side*.472,1.936,.052,Vector3(0,0,side*19.))
	g.orb(0,0,0,.664,.536,.561,LACE,V)
	g.orb(-side*.163,-.034,.205,.218,.19,.109,INK,S)
	g.orb(-side*.103,.019,.232,.088,.106,.062,IVORY)
	g.orb(-side*.119,.023,.261,.056,.072,.046,INK,S)
	g.orb(-side*.264,-.038,.021,.162,.221,.38,INK,S)
	g.orb(-side*.475,-.058,.058,.498,.164,.232,"ea8237",S)
	g.orb(-side*.657,-.033,.082,.124,.103,.137,TIMBER,S)
	if side>0.:
		for i in 3:
			g.cone((i-1)*.133,.343,0,.169,.237,.179,GILT,S)
			g.orb((i-1)*.133,.466,.001,.066,.064,.069,BERRY,V)
		g.tube(0,.26,0,.406,.076,.379,GILT,S)
	else:
		g.tube(0,.251,0,.714,.08,.578,PLUM,F)
		g.tube(0,.409,0,.463,.274,.486,PLUM,F)
		g.tube(0,.336,0,.472,.096,.494,RUBY,S)
	g.pop()
	if side<0.:
		for s in [-1.,1.]:
			g.pennant(s*.137,.855,.273,.233,.319,.148,RUBY,F,Vector3(0,0,-s*88.))
		g.orb(0,.85,.325,.161,.163,.138,GILT,S)
	else:blossom(g,.0,.862,.278,.372,PEONY,GILT)

func _neck(side:float) -> ArrayMesh:
	# An uninterrupted taper along the neck avoids a visible seam between
	# the rising curve and the turn toward the second bird.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points:=[Vector3(-.354*side,.325,0),Vector3(-.127*side,1.047,0),
		Vector3(.314*side,1.985,0),Vector3(-.503*side,1.94,.052)]
	const STEPS:=22
	const SIDES:=14
	for j in range(STEPS+1):
		var t:=float(j)/STEPS
		var origin:Vector3=points[0].bezier_interpolate(points[1],points[2],points[3],t)
		var tangent:Vector3=points[0].bezier_derivative(points[1],points[2],points[3],t).normalized()
		var u:=tangent.cross(Vector3.BACK).normalized()
		var v:=u.cross(tangent).normalized()
		var r:=.126+.173*pow(1.-t,2.)
		for k in range(SIDES+1):
			var a:float=TAU*k/SIDES
			var nx:=u*cos(a)+v*sin(a)
			st.set_normal(nx)
			st.set_uv(Vector2(float(k)/SIDES,t))
			st.add_vertex(origin+nx*r)
			if j>0 and k>0:
				var idx:=j*(SIDES+1)+k
				for pt in [idx-SIDES-2,idx-SIDES-1,idx,idx,idx-1,idx-SIDES-2]:st.add_index(pt)
	return st.commit()

func _cake_table(g:Geo,w:float,d:float) -> void:
	g.soft(0,.143,0,w,.286,d,WINE)
	g.soft(0,.303,0,w-.087,.151,d-.104,GILT,S)
	g.soft(0,.507,0,w-.248,.311,d-.182,PEONY,F)
	g.soft(0,.739,0,w-.154,.156,d-.115,IVORY)
	for i in 4:
		var x:float=(i-1.5)*w*.231
		g.valance(x,.721,d*.49,w*.236,.512,.254,BLUSH)
		g.orb(x-w*.114,.627,d*.513,.161,.171,.143,GILT,S)
	for s in [-1.,1.]:
		_lantern(g,s*w*.405,.838,-d*.293,.827)
		sprig(g,s*w*.373,.806,d*.302,.619,FERN,OLIVE)
		blossom(g,s*w*.373,1.093,d*.342,.601,BERRY,GILT)
		blossom(g,s*w*.246,.989,d*.383,.37,MAGNOLIA,GILT)

func _wedding_cake(g:Geo) -> void:
	g.tube(0,.924,0,2.806,.177,2.81,GILT,S)
	g.tube(0,1.013,0,2.689,.094,2.689,LACE,S)
	for i in 3:
		var y:float=1.073+i*.594
		var dia:float=2.397-i*.556
		g.tube(0,y+.294,0,dia,.603,dia,LACE,S)
		g.tube(0,y+.113,0,dia+.037,.139,dia+.037,BLUSH,S)
		g.tube(0,y+.056,0,dia+.044,.036,dia+.044,GILT,S)
		g.hoop(0,y+.566,0,dia+.072,.104,dia+.072,MAGNOLIA,V,Vector3.ZERO,true)
		var n:=12-i*3
		for j in n:
			var a:=TAU*j/n
			var r:=dia*.465
			var x:=r*cos(a)
			var z:=r*sin(a)
			g.orb(x,y+.619,z,.191,.153,.191,LACE,V)
			if j%2==0:
				blossom(g,x,y+.69,z,.279,FLOWERS[(j+i)%6],GILT)
				leaf(g,x+.12,y+.666,z,.147,.202,.127,OLIVE,FACE)
			else:
				g.orb(x*1.091,y+.342,z*1.091,.109,.112,.109,PEONY,S)
	for side in [-1.,1.]:
		g.hoop(side*.206,3.083,0,.574,.069,.576,GILT,S,Vector3(-239.,side*13.,0))
		blossom(g,side*.292,2.906,.184,.341,ROSE,HONEY)

func _coupe(g:Geo,x:float,y:float,z:float,dia:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*dia)
	g.tube(0,.041,0,.564,.078,.573,MAGNOLIA,S)
	g.tube(0,.292,0,.086,.508,.085,LACE,V)
	g.turned("river_coupe",[[.021,.443],[.136,.514],[.337,.576],[.452,.734],[.478,.909],[.441,.916],[.395,.72],[.0,.586]],Vector3.ZERO,Vector3.ONE,"ffc588",V)
	g.tube(0,.872,0,.892,.083,.893,"e88f47",S)
	g.hoop(0,.916,0,.978,.067,.978,IVORY,S,Vector3.ZERO,true)
	g.orb(.217,.932,-.072,.229,.224,.224,BERRY,V)
	g.pop()

func _fountain(g:Geo) -> void:
	g.tube(0,.91,0,3.063,.144,3.063,COPPER,S)
	g.tube(0,1.019,0,2.895,.113,2.895,MAGNOLIA,S)
	g.tube(0,1.101,0,2.703,.075,2.703,PEONY,V)
	for k in 3:
		var n:=3-k
		for i in n:
			for j in n:
				_coupe(g,(i-(n-1)*.5)*.696,1.152+k*.629,(j-(n-1)*.5)*.696,.662)
	motes(g,DUST,Vector3(.0,2.842,0),Vector3(2.271,.254,2.15),20,.024,.064,1.822)
	for s in [-1.,1.]:
		g.push(s*1.254,.823,-.286,Vector3(0,0,s*12.))
		_bottle(g)
		g.pop()

func _bottle(g:Geo) -> void:
	g.turned("river_vintage",[[0.,0.],[.188,0.],[.191,.48],[.171,.649],[.084,.774],[.084,1.065],[.019,1.067]],Vector3.ZERO,Vector3.ONE,LEAVES,V)
	g.tube(0,.323,0,.392,.243,.393,MAGNOLIA,F)
	g.tube(0,.92,0,.193,.331,.192,GILT,S)
	g.tube(0,1.051,0,.229,.095,.231,RUBY,S)
	g.orb(0,.322,.184,.144,.136,.056,WINE,S)

func _gramophone(g:Geo,w:float,d:float) -> void:
	g.soft(0,.133,0,w,.269,d,PLUM)
	g.soft(0,.302,0,w-.082,.131,d-.105,GILT,S)
	g.soft(0,.62,0,w-.157,.541,d-.276,COPPER,S)
	g.soft(0,.936,0,w-.231,.142,d-.221,WINE,S)
	g.soft(0,1.014,0,w-.427,.116,d-.423,PLUM,S)
	g.push(0,1.113,.479)
	g.tube(0,.061,0,2.23,.121,2.23,GILT,S)
	var record:=group(g,"Turntable",Vector3(0,.174,0))
	record.tube(0,0,0,2.124,.081,2.124,INK,V)
	for j in 4:record.hoop(0,.031,0,1.916-j*.321,.014,1.916-j*.321,"353047",V,Vector3.ZERO,true)
	record.tube(0,.051,0,.768,.057,.771,PEONY,S)
	record.tube(0,.097,0,.141,.128,.137,GILT,S)
	record.orb(.201,.092,0,.131,.034,.131,IVORY)
	record.flush()
	spin(record,Vector3.UP,2.617)
	g.tube(1.128,.197,-.726,.238,.416,.243,GILT,S)
	g.rod(Vector3(1.128,.397,-.726),Vector3(.831,.309,.156),.073,IVORY,S)
	g.soft(.796,.234,.201,.172,.182,.231,GILT,S)
	g.pop()
	g.wire(PackedVector3Array([Vector3(.841,1.027,-1.344),Vector3(.962,1.981,-1.361),Vector3(-.253,1.727,-1.344),Vector3(-.303,2.039,-1.104)]),.188,GILT,S,16)
	g.push(-.298,1.998,-1.112,Vector3(39.,0,24.))
	g.turned("river_horn",[[.067,0.],[.128,.217],[.227,.489],[.413,.716],[.649,.86],[.942,.947],[.964,1.04],[.907,1.077],[.848,.991],[.595,.945],[.337,.774],[.146,.467],[.06,.23]],Vector3.ZERO,Vector3.ONE,GILT,S)
	g.hoop(0,1.01,0,1.975,.102,1.975,"ffd489",S,Vector3.ZERO,true)
	g.tube(0,.681,0,.496,.045,.492,COPPER,V)
	g.tube(0,.719,0,.347,.038,.347,WINE,S)
	for k in 12:
		var a:float=k*TAU/12
		g.rod(Vector3(.841*cos(a),.999,.841*sin(a)),Vector3(.42*cos(a),.821,.42*sin(a)),.027,"d88f41",S)
	g.pop()
	for s in [-1.,1.]:
		sprig(g,s*w*.354,1.093,d*.364,.494,LEAVES,OLIVE)
		blossom(g,s*w*.388,1.367,d*.376,.484,PEONY,GILT)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,WINE,IVORY,GILT,.703)
	for k in 3:
		g.valance((k-1)*w*.334,.67,d*.497,w*.339,.501,.273,PEONY if index%2==0 else BLUSH)
	if index==3:
		for j in 5:
			goods.push((j-2)*.605,.704,-.129)
			if j%2==0:_bottle(goods)
			else:_coupe(goods,0.,0.,.307,.576)
			goods.pop()
	else:
		for s in [-1.,1.]:
			var x:float=s*w*.222
			goods.tube(x,.778,0,1.031,.132,1.036,GILT,S)
			goods.tube(x,.848,0,.947,.078,.947,LACE,S)
			if index==1:
				_coupe(goods,x,.861,0,.691)
			else:
				goods.tube(x,1.004,0,.738,.238,.738,PEONY if index==2 else COPPER,S)
				goods.tube(x,1.135,0,.754,.123,.758,BLUSH if index==2 else MAGNOLIA,S)
				for j in 3:
					goods.orb(x+.168*cos(j*2.094),1.251,.171*sin(j*2.094),.201,.192,.198,BERRY,V)



