extends "res://river_set.gd"

## A sun court for washing and airing linen. Three different woven
## blankets are suspended from the gallery. The catching sheet is separate.
const QUILT=preload("res://river_quilt.gdshader")
const SAND:="ebb770"
const HAZEL:="884b34"
const PLASTER:="ffdda2"
const PISTACHIO:="46a480"
const TURQUOISE:="087d81"
const AZURE:="11608c"
const SHADE:="49314c"
const AZULEJO:="265582"
const SALMON:="d64e43"
const MELON:="f9aa49"
const MARBLE:="fee7b9"
const BLUEBELL:="6b588d"
const PEACH:="ec9274"
const DYES:=[SALMON,TURQUOISE,AZURE,BLUEBELL,"e78936","aa344f"]

func _quilt(g:Geo,x:float,y:float,z:float,w:float,h:float,index:int) -> void:
	var node:=MeshInstance3D.new()
	node.name="Bedspread"
	var panel:=QuadMesh.new()
	panel.size=Vector2.ONE
	panel.subdivide_width=37
	panel.subdivide_depth=17
	node.mesh=panel
	node.transform=Transform3D(g.frame*Basis.from_scale(Vector3(w,h,h)),g.offset+g.frame*Vector3(x,y-h*.5,z))
	var material:=ShaderMaterial.new()
	material.shader=QUILT
	material.set_shader_parameter("cloth",Color.html(DYES[index%DYES.size()]))
	material.set_shader_parameter("seam",Color.html(IVORY if index%2==1 else "ffdb8c"))
	material.set_shader_parameter("pattern",index%3)
	node.material_override=material
	g.parent.add_child(node)
	_materials.append(material)
	for side in [-1.,1.]:
		g.soft(x+w*.346*side,y+.038,z,.071,.198,.117,HAZEL,S,Vector3(0,0,5.*side))

func edge(g:Geo) -> void:
	# Deep, dark apertures allow the moving cloth to read against the sunlit plaster.
	g.box(-.05,1.524,-8.73,25.81,3.262,1.419,CLAY)
	g.box(-.05,1.445,-7.965,25.81,3.166,.391,SAND)
	g.box(-.05,.149,-7.658,25.84,.397,.491,AZURE,S)
	g.box(-.05,.36,-7.61,25.829,.099,.42,IVORY,S)
	g.box(-.05,3.028,-7.826,25.981,.228,.663,TURQUOISE,S)
	g.box(-.05,3.166,-7.834,25.989,.132,.761,MARBLE,S)
	for k in 9:
		var x:=-11.444+k*2.848
		g.box(x,3.247,-7.872,2.77,.082,.597,CLAY)
		for j in 8:
			g.box(x+(j-3.5)*.337,3.326,-7.884,.181,.037,.181,IVORY,S,Vector3(0,45.,0))
		g.box(x,3.327,-7.612,2.759,.078,.081,MARBLE)
		_arcade(g,x,-7.782,2.792)
		if k>0 and k<8:
			_quilt(g,x,2.414,-7.629,1.672,1.543+.41*cos(k*1.63),(k+1)%6)
		g.box(x,2.451,-7.564,2.681,.064,.072,HAZEL)
		g.box(x,2.913,-7.635,.854,.063,.099,AZURE,S)
	for side:float in [-1.,1.]:
		g.push(side*13.564,-.12,.418,Vector3(0,-90.*side,0))
		g.box(0,.362,-.124,16.108,1.191,1.995,CLAY)
		g.box(0,1.019,-.116,16.116,.271,2.01,MARBLE)
		g.box(0,1.205,-.141,16.115,.127,1.923,TURQUOISE,S)
		for k in 6:
			var x:=-6.663+k*2.662
			g.box(x,1.263,-.048,2.529,.117,1.612,PLASTER)
			if k%2==0:
				_dome(g,x,1.387,-.216,1.864,1.074,k%4==0)
			else:
				pot(g,x,1.305,-.161,.992,.524,AZURE,MARBLE)
				_citrus(g,x,1.715,-.161,.891)
			g.box(x,.984,.882,2.447,.316,.232,AZULEJO,S)
			for j in 6:g.box(x+(j-2.5)*.386,1.02,1.014,.185,.185,.04,IVORY,S,Vector3(0,0,45))
		g.pop()
	# The near edge is a cutaway gallery, with greenery sloping below the floor.
	g.box(-.05,-.486,8.906,25.648,1.111,1.562,HAZEL)
	g.box(-.05,.135,8.265,25.713,.15,.318,AZULEJO,S)
	g.box(-.05,.226,8.262,25.743,.052,.33,PLASTER)
	for i in 11:
		var x:=-11.62+i*2.318
		g.box(x,-.082,8.871,2.204,.262,.812,TURQUOISE,S)
		g.box(x,0,9.316,2.259,.281,.156,MARBLE)
		if i%2==0:
			flowerbox(g,x,-.011,8.813,1.879,.597,CLAY,[IVORY,ROSE,MELON],true)
		else:
			for j in 5:
				g.tube(x+(j-2)*.375,.08,8.862,.205,.686,.203,MARBLE,S,FRONT)
			for s in [-1.,1.]:g.box(x+s*1.021,.127,8.884,.137,.322,.954,HAZEL)
	motes(g,DUST,Vector3(.61,2.731,.3),Vector3(21.,2.1,13.2),74,.013,.061,2.33)
	for side in [-1.,1.]:
		light(side*9.27,2.341,-1.302,"ffc781",1.77,5.137)

func _arcade(g:Geo,x:float,z:float,w:float) -> void:
	g.push(x,0,z)
	g.box(0,.951,0,w*.771,1.91,.111,SHADE)
	g.tube(0,1.816,0,w*.778,.123,1.737,SHADE,0,FRONT)
	g.bend(Vector3(0,1.807,.087),Vector3(w*.391,0,0),Vector3(0,.917,0),0,PI,.166,MARBLE,0,15)
	g.bend(Vector3(0,1.807,.065),Vector3(w*.353,0,0),Vector3(0,.789,0),0,PI,.085,AZULEJO,S,14)
	for s in [-1.,1.]:
		var x0:float=s*w*.433
		g.box(x0,.941,.123,.227,1.854,.231,PLASTER)
		g.tube(x0,1.174,.217,.202,1.349,.21,MARBLE)
		g.box(x0,1.832,.149,.463,.171,.409,PLASTER)
		g.box(x0,.51,.149,.412,.193,.395,PLASTER)
		for y in [.681,1.684]:g.tube(x0,y,.213,.245,.083,.263,TURQUOISE,S)
	for j in 5:
		var a:float=.269+j*.64
		g.box(cos(a)*w*.391,1.813+.913*sin(a),.168,.144,.196,.047,CLAY,S,Vector3(0,0,rad_to_deg(a)))
	g.pop()

func _dome(g:Geo,x:float,y:float,z:float,w:float,h:float,blue:bool) -> void:
	var tone:=TURQUOISE if blue else AZURE
	g.push(x,y,z,Vector3.ZERO,Vector3(w,h,w))
	g.tube(0,.077,0,1.,.157,1.,MARBLE)
	g.tube(0,.158,0,.97,.094,.97,HAZEL)
	g.turned("river_cupola",[[0.,.14],[.453,.14],[.49,.28],[.464,.439],[.404,.591],
		[.269,.724],[.142,.798],[.072,.879],[.048,.973],[0.,1.]],Vector3.ZERO,Vector3.ONE,tone,V)
	for j in 12:
		var a:float=j*TAU/12
		var u:=Vector3(cos(a),0,sin(a))
		g.wire(PackedVector3Array([u*.488+Vector3.UP*.24,u*.52+Vector3.UP*.647,u*.062+Vector3.UP*.781,u*.039+Vector3.UP*.958]),
			.017,PISTACHIO if blue else "3e8ca0",V,8)
	g.tube(0,.957,0,.104,.099,.104,HONEY,S)
	g.tube(0,1.084,0,.023,.269,.023,BRASS,S)
	g.orb(0,1.089,0,.112,.158,.112,HONEY,S)
	g.pop()

func _citrus(g:Geo,x:float,y:float,z:float,scale0:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*scale0)
	g.rod(Vector3(0,0,0),Vector3(.04,1.019,0),.143,HAZEL,0)
	for i in 6:
		var a:float=i*2.391
		var v:=Vector3(.324*cos(a),1.134+i*.088,.32*sin(a))
		g.rod(Vector3(.014,.631,0),v,.089,TIMBER,0)
		g.orb(v.x,v.y,v.z,.814,.742,.805,[MOSS,LEAF,FERN][i%3])
	for i in 17:
		var a:float=i*2.398
		var y0:=1.343+.391*sin(i*4.277)
		var radius:=.541+.086*cos(i*3.123)
		var x0:=cos(a)*radius
		var z0:=sin(a)*radius
		leaf(g,x0,y0+.119,z0,.155,.306,.177,LEAF,Vector3(-25.,rad_to_deg(a),31.))
		g.orb(x0,y0,z0,.211,.225,.216,MELON if i%2==0 else HONEY,S)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	g.shade(0,.009,.012,w*1.33,d*1.45,.72)
	match index:
		0,3:
			var x:float=.32 if index==0 else -.391
			var h:=1.771 if index==0 else 1.627
			g.box(0,h*.5,0,w,h,d,CLAY)
			g.box(0,.316,0,w+.027,.377,d+.049,AZULEJO,S)
			g.box(0,h-.169,0,w+.087,.141,d+.084,MARBLE)
			g.box(0,h,0,w+.168,.191,d+.168,PLASTER)
			g.box(0,h+.112,0,w+.114,.096,d+.117,AZURE)
			_dome(g,x,h+.136,0,2.767 if index==0 else 3.24,1.461 if index==0 else 1.628,index==0)
			for s:float in [-1.,1.]:
				g.box(0,h+.208,s*(d*.5-.091),w+.139,.145,.147,MARBLE)
				g.box(s*(w*.5-.036),h+.226,0,.14,.174,d-.14,PLASTER)
				for k in 10:
					g.box((k-4.5)*w*.096,h+.147,s*(d*.5+.067),w*.067,.184,.146,TURQUOISE,S)
				for j in [-1.,1.]:
					var u:float=s*(w*.5-.168)
					var v:float=j*(d*.5-.166)
					g.tube(u,h+.306,v,.363,.273,.378,PLASTER)
					g.orb(u,h+.493,v,.294,.292,.301,HONEY,S)
			var edge0:=1. if index==3 else -1.
			for j in 2:
				var u:float=edge0*(w*.5-.498)
				var v:float=(j-.5)*d*.52
				sprig(g,u,h+.126,v,.583,MOSS,FERN)
				blossom(g,u,h+.467,v,.371,SALMON,HONEY)
			# Two inlaid niches on the front of the cupola.
			for s in [-1.,1.]:
				g.push(s*w*.249,0,d*.51)
				g.box(0,.781,0,1.172,.993,.111,SHADE)
				g.tube(0,1.251,0,1.161,.099,.733,SHADE,0,FRONT)
				g.bend(Vector3(0,1.243,.029),Vector3(.607,0,0),Vector3(0,.427,0),0,PI,.112,PLASTER,0,12)
				g.tube(0,1.043,.078,.438,.083,.439,HONEY,S,FRONT)
				g.tube(0,1.051,.127,.252,.069,.251,AZURE,S,FRONT)
				g.pop()
		1,4:
			_fountain(g,w,d,index==1)
		2,5:
			var sign0:=1. if index==2 else -1.
			g.soft(0,.29,0,w,.569,d,CLAY)
			g.soft(0,.566,0,w-.041,.144,d-.017,MARBLE)
			for j in 6:
				var u:float=(j-2.5)*w*.147
				g.box(u,.317,d*.501,.161,.165,.066,TURQUOISE,S,Vector3(0,0,45.))
			g.box(0,.657,0,w-.312,.049,d-.344,HAZEL)
			for s in [-1.,1.]:
				var x:float=.15*sign0 if s>0. else -sign0*.28
				var z:float=s*d*.254
				pot(g,x,.676,z,1.281,.68,AZURE if s>0 else PISTACHIO,MARBLE)
				_citrus(g,x,1.145,z,1.027 if s<0. else .786)
			for i in 7:
				var a:=i*TAU/7.
				var x:float=w*.313*cos(a)
				var z:float=d*.366*sin(a)
				sprig(g,x,.69,z,.527,LEAF,FERN,5)
				blossom(g,x,.964,z,.319,SALMON if i%2==0 else IVORY,HONEY)
		6:
			_daybed(g,w,d)
		7:
			pot(g,0,0,0,1.536,.859,TURQUOISE,MARBLE)
			sprig(g,0,.714,0,1.14,FERN,LEAF,11)
			for i in 6:
				var a:=TAU*i/6.
				blossom(g,.502*cos(a),1.323,.524*sin(a),.474,ROSE if i%2==0 else IVORY,HONEY)

func _fountain(g:Geo,w:float,d:float,mirrored:bool) -> void:
	g.soft(0,.211,0,w,.407,d,HAZEL)
	g.soft(0,.418,0,w-.086,.217,d-.097,MARBLE)
	g.soft(0,.558,0,w-.267,.193,d-.261,AZURE,S)
	g.soft(0,.653,0,w-.432,.109,d-.421,TURQUOISE,V)
	var bath:=MeshInstance3D.new()
	var tiles:=PlaneMesh.new()
	tiles.size=Vector2(w-.476,d-.471)
	bath.mesh=tiles
	bath.position=Vector3(0,.761,0)
	var water:=ShaderMaterial.new()
	water.shader=preload("res://river_pool.gdshader")
	water.set_shader_parameter("size",tiles.size)
	water.set_shader_parameter("fountain",Vector2(w*(.13 if mirrored else -.13),-d*.233+.729))
	bath.material_override=water
	bath.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.parent.add_child(bath)
	_materials.append(water)
	for side in [-1.,1.]:
		for j in 17:
			var x:float=(j-8)*(w-.08)/17.
			g.soft(x,.586,side*(d*.5-.136),(w-.08)/17.-.011,.273,.187,TURQUOISE if j%2==0 else AZULEJO,S)
			g.box(x,.593,side*(d*.5-.027),.109,.109,.032,IVORY,S,Vector3(0,0,45))
		for j in 7:
			g.soft(side*(w*.5-.122),.584,(j-3)*(d-.37)/7.,.198,.279,(d-.37)/7.-.014,AZULEJO if j%2==0 else TURQUOISE,S)
	var x:=w*(.13 if mirrored else -.13)
	g.push(x,.702,-d*.233)
	g.tube(0,.256,0,.865,.573,.865,IVORY,S)
	g.tube(0,.617,0,1.173,.144,1.173,AZURE,V)
	g.tube(0,.713,0,1.141,.076,1.141,"58d1d4",V)
	g.hoop(0,.745,0,1.161,.103,1.161,MARBLE,V)
	g.turned("river_spring",[[.0,0.],[.18,.0],[.16,.12],[.083,.276],[.131,.383],[.0,.478]],Vector3(0,.712,0),Vector3.ONE,TURQUOISE,S)
	g.orb(0,1.181,0,.369,.373,.378,HONEY,V)
	for s in [-1.,1.]:
		var v:=PackedVector3Array([Vector3(s*.081,1.277,.018),Vector3(s*.543,1.718,.192),Vector3(s*.871,.789,.697),Vector3(s*.918,.084,.729)])
		g.wire(v,.062,"6fddeb",V,13)
		motes(g,SPRAY,Vector3(s*.904,.068,.728),Vector3(.192,.071,.217),9,.032,.085,.373)
	g.pop()
	for s in [-1.,1.]:
		var u:float=s*w*.346
		var duck:=group(g,"Bath toy",Vector3(u,.803,d*.131),Vector3(-13.,s*58.,0))
		duck.orb(0,.134,0,.381,.286,.582,"ffc439",S)
		duck.orb(0,.301,.157,.334,.319,.342,"ffce4e",S)
		for e in [-1.,1.]:
			duck.orb(e*.116,.333,.264,.048,.054,.046,INK)
			duck.orb(e*.179,.124,-.031,.085,.16,.296,MELON)
		duck.orb(0,.278,.347,.212,.079,.138,SALMON,S)
		duck.flush()
		sway(duck,Vector3.UP,16.64,2.12,u,Vector3(.083,.025,.034))

func _daybed(g:Geo,w:float,d:float) -> void:
	g.soft(0,.292,0,w,.585,d,HAZEL)
	g.soft(0,.554,0,w-.043,.172,d-.083,HONEY,S)
	g.soft(0,.722,0,w-.178,.291,d-.253,AZULEJO,F)
	g.soft(0,.917,0,w-.286,.177,d-.332,BLUEBELL,F)
	for j in 16:
		var x:float=(j-7.5)*w*.059
		g.rod(Vector3(x,.761,-d*.46),Vector3(x,.439,-d*.493),.033,PLASTER)
		g.orb(x,.422,-d*.493,.111,.133,.107,HONEY,S)
	for s in [-1.,1.]:
		var x:float=s*w*.406
		g.tube(x,1.184,0,.66,d*.78,.66,SALMON,F,FRONT)
		for k in [-1.,1.]:g.hoop(x,1.184,k*d*.317,.691,.133,.691,HONEY,S,FRONT)
		for i in 3:
			g.soft(x*.706,1.147+i*.236,.158*cos(i*4.),1.132,.299,1.539,[PEACH,IVORY,PISTACHIO][i],F,Vector3(0,17.*s-12.*i,0))
	# A ginger cat has claimed the freshly aired quilts.
	var cat:=group(g,"Dreaming cat",Vector3(0,1.212,.02),Vector3(-23.,-9.,0))
	cat.orb(.137,.131,0,2.12,.991,1.284,"df7b3d")
	cat.orb(.23,-.046,.418,1.664,.671,.684,IVORY)
	for i in 3:
		cat.orb(.082+i*.317,.481,.01,.198,.374,1.016,"ae5030",0,Vector3(0,0,11.))
	cat.orb(-.693,.271,.222,1.207,1.026,1.02,"ed9049")
	for side in [-1.,1.]:
		var x:float=-.692+side*.371
		cat.cone(x,.746,.194,.437,.511,.471,"dc733a",0,Vector3(-3.,0,-17.*side))
		cat.cone(x,.772,.333,.246,.31,.229,"f8a777",0,Vector3(0.,0.,-17.*side))
		cat.orb(-.691+side*.126,.164,.677,.403,.271,.184,IVORY)
		cat.bend(Vector3(-.691+side*.261,.373,.682),Vector3(.11,0,0),Vector3(0,.054,0),PI,TAU,.031,TIMBER,0,8)
		cat.orb(x,.024,.659,.386,.278,.346,IVORY)
	cat.orb(-.691,.236,.768,.143,.103,.096,"8d4838")
	var tail:=group(cat,"Tail flick",Vector3(1.096,.095,.114))
	tail.wire(PackedVector3Array([Vector3.ZERO,Vector3(.354,.252,.783),Vector3(-.532,.632,.812),Vector3(-.611,.362,.803)]),.229,"eb9141",0,12)
	tail.orb(-.603,.361,.798,.257,.254,.256,IVORY)
	tail.flush()
	sway(tail,Vector3.BACK,6.8,2.77)
	cat.flush()
	sway(cat,Vector3.RIGHT,1.783,2.31,.84,Vector3(0,.026,0))

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,CLAY,HAZEL,HONEY,.534)
	var n:=maxi(2,roundi(w/.819))
	for k in n:
		var x:float=(k+.5)*w/n-w*.5
		var span:=w/n*.851
		if k%2==0:
			for j in (3 if index==1 else 4):
				goods.soft(x,.643+j*.173,0,span,.219,d*.766,DYES[(j+index)%6],F,Vector3(0,6.58*cos(j*7.),0))
				goods.box(x,.643+j*.173,d*.389,span*.838,.061,.038,IVORY,F)
		else:
			goods.tube(x,.804,0,span,.51,span,"ae662b")
			for j in 5:goods.hoop(x,.613+j*.102,0,span+.038,.076,span+.038,SAND,S,Vector3.ZERO,true)
			for j in 3:
				goods.tube(x+(j-1)*span*.202,1.141,(j-1)*.122,span*.334,.516,span*.345,IVORY if j!=1 else PEACH,F,Vector3(-8.,0,(j-1)*-19.))


