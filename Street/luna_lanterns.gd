extends "res://luna_set.gd"

## The first view of the crescent. A pair of paper carp swim in the
## night air and the moon's reflection follows the live lamp position.
const BLUE:="1b3363"
const GALAXY:="152045"
const BRIDGE:="265066"
const TILE:="1f6a7a"
const PAPER:="ff8942"
const RIB:="b1442f"
const LAGOON:="42dfd6"
const SHALE:="294d68"
const SHELL:="c7853b"
const VERMILION_LAMP:="fd5432"
const LOTUS:="de6186"
const MINT:="55baa4"

func edge(g:Geo) -> void:
	_screen(g)
	for side:float in [-1.,1.]:
		g.push(side*13.257-.055,.0,.326,Vector3(0,-90.*side,0))
		_quay(g,side)
		g.pop()
		g.push(side*7.231,.0,-8.853)
		_arcade(g,side)
		g.pop()
		light(side*6.79,1.436,-6.873,"ff6c2f",2.443,4.036)
		light(side*11.149,1.623,.057,"41ded4",1.733,4.912)
	light(.0,2.163,-7.288,"9ccfff",2.15,5.455)
	light(8.313,1.467,5.625,"f99043",1.784,4.132)
	_docks(g)
	motes(g,DUST,Vector3(.0,3.37,-7.367),Vector3(23.19,1.454,2.13),111,.018,.067,3.485)
	motes(g,DUST,Vector3(.0,2.119,8.95),Vector3(25.34,1.821,1.183),73,.019,.073,2.175)

func _screen(g:Geo) -> void:
	# A paper night sky, with an opening between two tile roofs.
	for side in [-1.,1.]:
		g.box(8.578*side,.311,-8.618,8.344,1.053,2.356,BLUE,S)
	g.box(.0,-.051,-8.618,8.992,.361,2.356,BLUE,S)
	g.box(0,.044,-7.474,25.762,.205,.183,BRIDGE,S)
	g.box(0,.13,-7.443,25.724,.054,.213,BRASS,S)
	g.box(0,.696,-9.157,8.846,2.32,1.281,GALAXY,S)
	for side:float in [-1.,1.]:
		g.push(11.437*side,1.26,-8.417,FACE)
		cloud_scroll(g,-.06,.031,.0,.687,GOLD)
		g.star(-.114,.644,.0,.289,.293,.054,PEARL,L)
		g.pop()
	g.push(.0,1.776,-7.879,Vector3(-10.,.0,.0),Vector3(.948,1.215,1.))
	g.soft(.0,.0,.0,8.695,2.396,.287,GALAXY,S)
	for j in 47:
		var x:=rng.randf_range(-4.174,4.163)
		var y:=rng.randf_range(-1.173,1.126)
		g.gem(x,y,.158,.048,.058,.049,PEARL,L,FRONT)
	for side in [-1.,1.]:
		cloud_scroll(g,side*2.497,-.288,.179,.738,SHELL)
		cloud_scroll(g,side*1.716,.242,.161,.538,GOLD)
		g.star(side*3.455,.621,.17,.26,.252,.062,FRUIT,L,Vector3(0,0,17.))
	g.hoop(.0,.0,.147,2.539,.109,2.549,SHELL,S,FRONT,true)
	moon(g,Vector3(.0,.0,.208),2.356,Vector3.ZERO,"c0f4ff","213763",1.917)
	g.pop()

func _arcade(g:Geo,side:float) -> void:
	var wood:=BARK if side<0. else LIQUOR
	g.box(0,1.159,.0,6.228,1.673,1.217,wood,S)
	g.box(0,1.126,.627,5.981,1.303,.179,"ec743f",L)
	for j in 21:
		var x:float=(j-10)*.292
		g.box(x,1.178,.731,.055,1.417,.116,wood,S)
	for y:float in [.777,1.438,1.682]:g.box(.0,y,.744,5.972,.068,.116,wood,S)
	for x:float in [-3.,.0,3.]:
		g.tube(x,1.161,.773,.222,1.489,.223,JUJUBE,S)
		for y:float in [.464,1.837]:g.tube(x,y,.774,.298,.103,.297,GOLD,S)
	g.push(.0,1.942,.054)
	eave(g,6.586,1.673,.446,TILE,SHELL,wood)
	g.pop()
	g.box(.0,1.92,.923,6.167,.091,.113,SHELL,S)
	for i in 2:
		var x:float=(i-.5)*4.382
		g.tube(x,1.628,.971,.031,.567,.032,GOLD,M)
		lantern(g,x,1.213,.947,.639,.88,PAPER,RIB)
		tassel(g,x,.842,.967,.492,JUJUBE)
	g.soft(.0,1.286,.884,2.629,1.316,.183,BLUE,S,Vector3(-31.,0.,0.))
	paper_carp(g,.0,1.337,1.149,.811,VERMILION_LAMP if side<0. else LAGOON,GOLD,side<0.)

func _quay(g:Geo,side:float) -> void:
	g.box(0,-.143,.467,15.603,.625,.339,BLUE,S)
	g.box(0,.113,.472,15.615,.196,.376,SHELL,S)
	g.tube(0,.517,.475,.083,15.545,.081,BRASS,M,SIDE)
	for j in 6:
		var x:float=(j-2.5)*3.072
		g.soft(x,.384,.337,.397,.981,.459,BRIDGE,S)
		g.tube(x,.84,.331,.494,.082,.486,SHELL,S)
		g.orb(x,1.019,.337,.323,.432,.324,PAPER,L)
		if j<5:
			rope(g,Vector3(x,.729,.237),Vector3(x+3.072,.729,.237),.421,.039,GOLD,S,10)
			g.push(x+1.456,.0,-.353,Vector3(0,0,0))
			var hues:=[LOTUS,PORCELAIN,PAPER]
			for k in 3:
				var pos:=Vector3((k-1)*.89,-.136,rng.randf_range(-.44,.36))
				var float_lamp:=group(g,"Floating lantern",pos)
				lotus(float_lamp,.0,.0,.0,.887 if k==1 else .653,hues[k],k==1)
				float_lamp.flush()
				sway(float_lamp,Vector3.RIGHT,4.84,1.317,x+k*.711,Vector3(.064,.032,.08))
			for k in 4:
				var px:=rng.randf_range(-1.317,1.37)
				g.tube(px,-.154,-.517,.58,.031,.442,FOREST,S)
			g.pop()
		if (j+int(side))%2==1:
			for k in 5:
				var length:=rng.randf_range(.516,1.449)
				g.push(x+rng.randf_range(-.436,.397),-.16,-.547,Vector3(-14.,k*45.,rng.randf_range(-18.,18.)))
				leaf(g,.0,length*.44,.0,.136,length,.076,MINT)
				g.pop()

func _docks(g:Geo) -> void:
	g.box(.0,-.137,8.337,25.864,.43,.441,BRIDGE,S)
	g.box(.0,.087,8.347,25.863,.063,.346,SHELL,S)
	for j in 14:
		var x:float=(j-6.5)*1.973
		g.tube(x,.167,8.371,.268,.641,.268,BLUE,S)
		g.tube(x,.469,8.371,.317,.088,.317,BRASS,S)
		if j<13:
			g.rod(Vector3(x,.341,8.369),Vector3(x+1.973,.341,8.369),.053,SHELL,M)
		if j%3==1:g.orb(x,.634,8.367,.202,.252,.204,PAPER,L)
	for j in 31:
		var x:float=(j-15)*.907
		var pos:=Vector3(x,-.137,rng.randf_range(8.859,10.173))
		g.tube(x+.251,-.148,pos.z+.181,.786,.038,.713,FOREST,S)
		if j%3==0:
			var pad:=group(g,"River bloom",pos)
			lotus(pad,.0,.0,.0,rng.randf_range(.701,1.139),LOTUS if j%2 else PORCELAIN,true)
			pad.flush()
			sway(pad,Vector3.BACK,5.39,1.943,x,Vector3(.159,.037,.043))
		elif j%3==2:
			g.tube(x,.033,pos.z,.463,.317,.457,VERMILION_LAMP,L)
			g.tube(x,.241,pos.z,.391,.094,.394,PARCHMENT,L)
			g.hoop(x,.0,pos.z,.552,.142,.548,LIQUOR,S)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index<2:_beacon(g,w,d,index)
	else:_carp_stage(g,w,d)

func _beacon(g:Geo,w:float,d:float,index:int) -> void:
	plinth(g,w,d,.573,BLUE,BRIDGE,SHELL)
	var z:=d*.186
	g.tube(.0,.763,-z,1.393,.521,1.384,SHALE,S)
	g.tube(.0,1.314,-z,1.207,1.128,1.216,SHELL,S)
	g.tube(.0,1.382,-z,1.179,.937,1.181,LAGOON,L)
	for j in 8:
		var a:float=TAU*j/8.
		g.tube(.599*cos(a),1.377,.599*sin(a)-z,.079,1.12,.081,BARK,S)
	g.push(.0,1.891,-z)
	eave(g,w,1.62,.543,TILE,GOLD,LIQUOR)
	g.pop()
	g.tube(.0,2.59,-z,.321,.393,.324,COPPER,S)
	g.orb(.0,2.889,-z,.261,.317,.259,PAPER,L)
	lantern(g,.0,1.017,z,.828,.911,VERMILION_LAMP if index==0 else PAPER)
	g.tube(.0,.602,z,.971,.11,.969,GOLD,S)

func _carp_stage(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.458,BLUE,BRIDGE,SHELL)
	g.soft(.0,.481,.0,w-.269,.112,d-.268,GALAXY,S)
	for j in 6:
		var x:float=(j-2.5)*.894
		g.bend(Vector3(x,.489,.633),Vector3(.445,.0,.0),Vector3(0,.0,.327),.0,PI,.044,MINT,S,8)
	for s in [-1.,1.]:
		g.tube(s*2.233,1.421,.0,.133,2.164,.133,JUJUBE,S)
		g.tube(s*2.233,.697,.0,.357,.39,.363,BRASS,S)
		g.orb(s*2.233,2.624,.0,.247,.314,.248,FRUIT,L)
	g.tube(.0,2.374,.0,.095,4.863,.097,SHELL,M,SIDE)
	for x:float in [-.334,.317]:g.tube(x,2.056,0,.033,.536,.032,FRUIT,S)
	paper_carp(g,-.126,1.524,.091,1.413,PAPER,VERMILION,false)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,BARK,LIQUOR,GOLD,.538)
	for j in 3:
		var x:float=(j-1)*w*.316
		goods.tube(x,.59,.0,.687,.121,.686,SHELL,S)
		var c:String=[LAGOON,VERMILION_LAMP,PAPER][(index+j)%3]
		lantern(goods,x,1.006,.0,.756,.792,c,JUJUBE,L)
		goods.hoop(x,1.432,.0,.269,.057,.268,SHELL,S,FRONT)
