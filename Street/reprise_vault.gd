extends "res://reprise_set.gd"

## The bank's wet vault. All the machinery here lives on the outer
## walls. The fork channel has no metal strip across the moving carrier.
const Aquarium=preload("res://tide_aquarium.gd")
const PILLOW:="efddae"
const BRASSLEAF:="e4a951"
const LEMON:="ffda86"
const CAST:="525960"
const IRIS:="276770"
const VERDIGRIS:="174c47"
const RESERVE:="153936"
const GUNMETAL:="21383d"
const BURNISH:="986039"
const GLINT:="64e8dd"
var _aquarium

func edge(g:Geo) -> void:
	_aquarium=borrow(Aquarium)
	_arcade(g)
	for s:float in [-1.,1.]:
		g.push(-.05+13.515*s,.0,.345,Vector3(0.,-90.*s,.0))
		_side(g,s)
		g.pop()
	_sill(g)
	# Brass rivets sit on top of the old inlay. The truck and ramps
	# remain entirely free of full-height decorations.
	for tank:Rect2 in [Atlas.WEST_TANK,Atlas.EAST_TANK]:
		var band:=tank.grow(.166)
		for x:float in [band.position.x,band.end.x]:
			var n:=roundi(band.size.y/.721)
			for j in n:g.gem(x,.009,band.position.y+band.size.y*(j+.5)/n,.069,.017,.069,LEMON,S)
		for z:float in [band.position.y,band.end.y]:
			var n:=roundi(band.size.x/.716)
			for j in n:
				var x:=band.position.x+band.size.x*(j+.5)/n
				if z>3.5 and x>Atlas.FORK_EXIT.x-.4 and x<Atlas.FORK_EXIT.y+.4:continue
				g.gem(x,.009,z,.069,.017,.069,LEMON,S)
	light(-9.771,2.721,-4.119,"ffb64a",3.819,5.117)
	light(-10.634,1.41,1.874,"ffad46",1.592,3.73)
	light(11.023,1.69,-3.769,"36dded",3.306,4.86)
	light(1.345,2.34,-7.03,"ffd580",1.731,4.91)
	light(9.103,1.255,6.718,"41b6dc",1.612,4.36)

func _arcade(g:Geo) -> void:
	g.box(-.05,1.281,-8.923,26.44,2.823,.731,GUNMETAL,S)
	card(g,Aquarium.GLASS_BACK,"Undersea branch",Vector3(-.05,1.368,-8.036),Vector3(-22.,0.,0.),Vector2(25.91,2.33))
	g.box(-.05,.144,-7.981,26.87,.435,1.066,RESERVE,S)
	g.box(-.05,.396,-7.943,27.1,.059,.901,BRASSLEAF,S)
	for side:float in [-1.,1.]:
		var center:float=-.05+7.69*side
		g.box(center,2.517,-8.403,11.719,.324,.857,RESERVE,S)
		g.box(center,2.682,-8.418,11.821,.101,.913,IRIS,S)
		g.box(center,2.391,-8.301,11.844,.114,1.019,BRASSLEAF,S)
	for i in 7:
		if i==3:continue
		for j in 9:
			var x:float=(i-3)*3.535+(j-4)*.305-.05
			g.soft(x,2.712,-8.41,.154,.156,.647,BRASSLEAF if j%4==0 else GUNMETAL,S)
	for i in 8:
		var x:float=(i-3.5)*3.535-.05
		_capital(g,x,-7.817)
		if i==7 or i==3:continue
		var mid:=Vector3(x+1.7675,.831,-7.674)
		g.bend(mid,Vector3(1.66,.0,.0),Vector3(.0,1.397,.0),.0,PI,.177,BURNISH,S,22)
		g.bend(mid+Vector3.BACK*.026,Vector3(1.525,.0,.0),Vector3(.0,1.261,.0),.0,PI,.069,BRASSLEAF,S,21)
		for j in 2:
			var wallx:=mid.x+(j-.5)*3.243
			g.tube(wallx,.517,-7.975,.149,.586,.151,BRASSLEAF,M)
		g.orb(mid.x,2.012,-7.777,.126,.287,.181,GLINT,L)
	g.push(-.05,1.28,-8.19,Vector3(-20.,.0,.0))
	g.soft(0,0,0,3.532,2.173,.409,BURNISH,S)
	g.soft(0,0,.131,3.382,2.039,.313,VERDIGRIS,S)
	var cornice:=PackedVector2Array([Vector2(-.5,0.),Vector2(.5,0.),Vector2(.0,1.)])
	plate(g,"Vault cornice",cornice,Vector3(0,.864,.21),Vector3(4.449,.697,.406),BRASSLEAF,S)
	plate(g,"Vault cornice",cornice,Vector3(0,.981,.406),Vector3(3.584,.463,.124),RESERVE,S)
	g.soft(0,.899,.368,4.216,.121,.272,LEMON,S)
	for s:float in [-1.,1.]:
		for j in 4:
			g.box(s*(1.063+.064*j),.354-j*.205,.276,1.036-j*.165,.073,.094,BRASSLEAF,S)
	_shell(g,.0,-.076,.355,1.61)
	g.pop()

func _capital(g:Geo,x:float,z:float) -> void:
	g.tube(x,1.159,z,.519,2.449,.519,PILLOW,S)
	for j in 8:
		var a:=TAU*j/8.
		g.tube(x+.259*cos(a),1.216,z+.259*sin(a),.069,1.667,.069,"d9caa8",S)
	for y:float in [.315,2.06]:
		g.tube(x,y,z,.663,.319,.664,BRASSLEAF,S)
		g.tube(x,y,z,.697,.093,.697,RESERVE,S)
		g.tube(x,.133 if y<1. else 2.271,z,.811,.139,.812,PILLOW,S)

func _shell(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.tube(0,0,0,1.,.158,1.,BRASSLEAF,S,FRONT)
	g.tube(0,0,.067,.896,.116,.896,RESERVE,S,FRONT)
	for i in 7:
		var a:=.322*(i-3)
		var b:=.289-.002*(i-3)*(i-3)
		g.orb(b*sin(a),b*cos(a)-.147,.131,.126,.501,.116,LEMON if i%2==0 else BRASSLEAF,S,Vector3(.0,.0,-rad_to_deg(a)))
	g.orb(.0,-.163,.163,.257,.26,.195,PILLOW,V)
	g.pop()

func _side(g:Geo,s:float) -> void:
	g.box(0,.346,-.046,16.19,1.168,1.721,RESERVE,S)
	g.box(0,.904,-.036,16.26,.101,1.742,BURNISH,S)
	if s>0:
		g.push(0,1.433,-.011,FACE)
		card(g,Aquarium.GLASS_BACK,"Inspection window",Vector3(0,0,.009),Vector3.ZERO,Vector2(15.736,1.633))
		for j in 9:
			var x:float=(j-4)*1.964
			g.soft(x,0,.0,.193,1.748,.263,BURNISH,S)
			g.tube(x,.0,.124,.083,1.709,.085,BRASSLEAF,S)
			for dy:float in [-.679,.679]:bolt(g,x,dy,.163,.182,LEMON,FRONT)
		for dy:float in [-.825,.825]:
			g.tube(0,dy,0,.176,15.873,.181,BRASSLEAF,S,SIDE)
		g.pop()
	else:
		# Dark cash drawers on the left make a continuous silhouette
		# around the recessed, warm light of the open door.
		g.push(.0,1.077,.0,TOP)
		for j in 14:
			var x:float=(j-6.5)*1.123
			if j%4==2:
				_ingots(g,x,.0,.043,.956)
			else:_deposit(g,x,.0,.0,1.068,1.461,j%3==0)
		g.pop()
		g.tube(.0,1.184,.754,.097,16.01,.099,BRASSLEAF,S,SIDE)
		g.tube(.0,1.184,-.754,.097,16.01,.099,BRASSLEAF,S,SIDE)

func _sill(g:Geo) -> void:
	g.box(-.05,-.33,8.89,27.713,.919,1.537,GUNMETAL,S)
	g.box(-.05,.157,8.927,27.533,.195,1.337,RESERVE,S)
	g.tube(-.05,.271,8.257,.115,27.656,.109,BRASSLEAF,S,SIDE)
	g.tube(-.05,.228,9.51,.143,27.656,.145,BURNISH,S,SIDE)
	for i in 18:
		var x:float=(i-8.5)*1.527
		if i%3==1:
			g.push(x,.317,8.894,TOP)
			_shell(g,.0,.0,.0,1.167)
			g.pop()
		else:
			for j in 4:g.tube(x+(j-1.5)*.27,.255,8.817,.137,.968,.137,IRIS,S,FRONT)
			g.tube(x,.344,8.849,.089,1.193,.089,BRASSLEAF,S,SIDE)

func _deposit(g:Geo,x:float,y:float,z:float,w:float,h:float,lit:bool) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3(w,h,1.))
	g.soft(.0,.0,.0,1.,1.,.334,BURNISH if lit else CAST,S)
	g.soft(.0,.0,.167,.869,.857,.105,GUNMETAL if lit else RESERVE,S)
	g.soft(.0,.153,.251,.476,.224,.074,LEMON if lit else BRASSLEAF,L if lit else S)
	g.tube(.0,-.177,.231,.201,.106,.149,BRASSLEAF,S,FRONT)
	g.tube(.0,-.177,.289,.069,.011,.067,RESERVE,S,FRONT)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:_vault(g,w,d)
		1:_safes(g,w,d)
		2:_column(g,w,d)

func _vault(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.395,RESERVE,BURNISH,BRASSLEAF)
	g.soft(.0,1.246,-1.247,w-.053,1.812,1.294,CAST,S)
	g.soft(.0,1.324,-1.192,w-.092,1.621,1.311,GUNMETAL,S)
	g.box(.0,2.117,-1.139,w,.175,1.392,GUNMETAL,S)
	g.push(.0,2.177,-1.134,TOP)
	for j in 3:_ingots(g,(j-1)*.889,.0,.0,.859)
	g.pop()
	g.push(.0,1.369,-.539,Vector3(-18.,.0,.0))
	for i in 4:
		for j in 3:
			_deposit(g,(i-1.5)*.617,(j-1)*.527,-.012,.571,.474,(i+j)%4!=1)
	g.pop()
	for j in 2:
		var y:=.871+j*.752
		g.soft(-1.304,y,.0,.29,.269,1.576,BURNISH,S)
		g.tube(-1.294,y,.739,.347,.529,.351,BRASSLEAF,S)
	g.push(-.047,1.626,.528,Vector3(-36.,14.,-9.),Vector3.ONE*.952)
	g.tube(0,0,0,3.104,.481,3.104,GUNMETAL,M,FRONT)
	g.tube(0,0,.167,3.128,.147,3.128,BRASSLEAF,S,FRONT)
	g.tube(0,0,.226,2.966,.154,2.966,CAST,S,FRONT)
	g.tube(0,0,.301,2.663,.094,2.663,RESERVE,S,FRONT)
	g.hoop(0,0,.349,2.568,.115,2.568,BURNISH,S,FRONT,true)
	for i in 16:
		var a:=TAU*i/16.
		g.push(1.236*cos(a),1.236*sin(a),.263,Vector3(.0,.0,rad_to_deg(a)))
		if i%2==0:
			g.tube(.158,.0,-.265,.226,.586,.219,STEEL,M,SIDE)
			g.tube(.132,.0,-.26,.231,.151,.235,BURNISH,S,SIDE)
			g.soft(-.208,0,.122,.501,.164,.146,BRASSLEAF,S)
			bolt(g,-.026,.0,.194,.123,CAST,FRONT)
		else:
			g.soft(-.173,0,.094,.281,.105,.094,PILLOW,S)
		bolt(g,.157,.0,.031,.109,BRASSLEAF,FRONT)
		g.pop()
	var lock:=group(g,"Clockwork")
	gear(lock,.0,.0,.407,2.047,29,BURNISH)
	lock.tube(0,0,.408,1.657,.151,1.657,CAST,S,FRONT)
	lock.tube(0,0,.495,1.316,.102,1.316,GUNMETAL,S,FRONT)
	lock.flush()
	spin(lock,Vector3.BACK,-.0961)
	var crank:=group(g,"Combination wheel")
	wheel(crank,.0,.0,.651,1.61,LEMON,FRONT,6)
	crank.tube(.0,.0,.748,.494,.137,.494,BURNISH,S,FRONT)
	crank.gem(.0,.0,.874,.284,.176,.284,BRASSLEAF,S,FRONT)
	crank.tube(.733,0,.802,.164,.347,.161,BURNISH,S,FRONT)
	crank.orb(.733,.0,.993,.23,.23,.22,GLINT,V)
	crank.flush()
	sway(crank,Vector3.BACK,26.,.927)
	g.pop()

func _safes(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.687,VERDIGRIS,GUNMETAL,BRASSLEAF)
	g.push(.0,.707,.0,TOP)
	for j in 4:
		for i in 2:
			_deposit(g,(i-.5)*.881,(j-1.5)*.849,.117,.832,.781,(i+j)%3==1)
	g.pop()
	for x:float in [-.885,.885]:
		g.tube(x,.939,.0,.124,d-.176,.126,BRASSLEAF,S,FRONT)
		for j in 3:g.tube(x,.937,(j-1)*1.533,.203,.144,.207,BURNISH,S,FRONT)

func _column(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.411,RESERVE,IRIS,BRASSLEAF)
	g.tube(.0,1.067,-.861,1.531,1.57,1.531,RESERVE,S)
	g.tube(.0,1.856,-.861,1.662,.227,1.662,BURNISH,S)
	g.tube(.0,2.017,-.861,1.427,.163,1.427,BRASSLEAF,S)
	g.orb(.0,1.987,-.861,1.323,.653,1.323,IRIS,V)
	for i in 10:
		var a:=TAU*i/10.
		g.tube(.75*cos(a),1.123,-.861+.75*sin(a),.102,1.336,.113,BRASSLEAF,S)
	for s:float in [-1.,1.]:
		g.tube(.341*s,.804,1.182,.604,1.071,.604,GUNMETAL,S)
		g.tube(.341*s,.973,1.182,.641,.129,.641,BURNISH,S)
		g.tube(.341*s,1.312,1.182,.567,.227,.567,BRASSLEAF,S)
		g.tube(.341*s,1.409,1.182,.386,.129,.386,GLINT,L)
	g.push(.049,1.408,.279,Vector3(-48.,-9.,.0),Vector3.ONE*.843)
	portal(g,.0,.0,.0,2.151,BURNISH,"32c8c4")
	# The cap has been removed from the submarine lens. A shoal
	# continues behind the seal, with the same ripples as the gallery.
	var disc:=MeshInstance3D.new()
	var material:=ShaderMaterial.new()
	material.shader=Aquarium.GLASS_BACK
	var panel:=SurfaceTool.new()
	panel.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 32:
		for a in [j,j+1,-1]:
			var p:=Vector2.ZERO if a<0 else Vector2.from_angle(TAU*a/32.)*.744
			panel.set_uv(Vector2(.5+p.x/1.492,.5-p.y/1.492))
			panel.set_normal(Vector3.BACK)
			panel.add_vertex(Vector3(p.x,p.y,.569))
	disc.mesh=panel.commit()
	disc.material_override=material
	disc.transform=Transform3D(g.frame,g.offset)
	disc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.parent.add_child(disc)
	_materials.append(material)
	g.hoop(.0,.0,.561,1.535,.163,1.535,BRASSLEAF,S,FRONT,true)
	g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,_index:int) -> void:
	_bench(g,w,d,IRIS,RESERVE,BRASSLEAF,.519)
	for i in 3:
		var x:float=(i-1)*1.009
		goods.tube(x,.641,.0,.861,.221,.861,BURNISH,S)
		goods.tube(x,.858,.0,.662,.467,.662,GUNMETAL,S)
		goods.push(x,1.194,.0,Vector3(-51.,90.,.0))
		_aquarium._dial(goods,.93)
		goods.pop()
		goods.tube(x,.599,.535,.106,.146,.111,GLINT,L)

func _ingots(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.soft(.0,.0,.0,1.,1.433,.294,BURNISH,S)
	g.soft(.0,.0,.074,.913,1.326,.193,GUNMETAL,S)
	for i in 2:
		for j in 3:
			var x1:=.379*(i-.5)
			var y1:float=(j-1)*.371
			g.soft(x1,y1,.189,.337,.302,.196,BRASSLEAF,S)
			g.soft(x1,y1,.302,.281,.246,.111,LEMON if (i+j)%2==1 else GOLD,S)
			g.tube(x1,y1,.376,.131,.051,.131,BRASSLEAF,M,FRONT)
	g.pop()


