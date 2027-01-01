extends "res://gale_set.gd"

## The arrival hall overlooks a parked liner. A tug and its articulated
## baggage carts circle the apron, behind the windows on either side.
const HULL:="e8f2ec"
const WING:="a8bfcf"
const TURBINE:="6c7d97"
const TARMAC:="263c56"
const JET:="192a44"
const SAFETY:="fa812c"
const AIRLINE:="0b6f91"
const FIN:="24beba"
const INDIGO:="294569"
const ROOF:="386385"
const GLAZING:="74cce1"
const XRAY:="2ec29b"
const BELT:="1c2633"
const YELLOW:="ffbd36"
const BANNER:="ff6651"
const BAG:="ce3954"
var _trains:Array=[]
var _scan:Node3D

func animate(t:float) -> void:
	super.animate(t)
	for train in _trains:
		var z:float=fposmod(5.353*t+train[2]+18.57,37.14)-18.57
		train[0].position.z=train[1]*z
	if _scan:
		_scan.position.x=.656*sin(t*3.17)

func edge(g:Geo) -> void:
	_liner(g)
	# Low glazing frames the jet without hiding its windows or engines.
	g.box(.0,-.684,-7.826,25.997,1.197,.709,INDIGO,S)
	g.box(.0,.061,-7.726,25.68,.391,.472,AIRLINE,S)
	g.box(.0,.246,-7.722,25.684,.074,.487,HULL,S)
	g.box(.0,.347,-7.688,25.727,.213,.069,GLAZING,G)
	g.box(.0,.463,-7.686,25.777,.061,.082,TARMAC,M)
	for j in 17:
		var x:float=(j-8)*1.545
		g.box(x,.375,-7.674,.084,.235,.111,INDIGO,S)
		g.box(x,.489,-7.694,.148,.093,.143,SAFETY if j%2 else FIN,S)
		if j<16:
			g.box(x+.771,.227,-7.49,1.373,.087,.042,GLAZING,L)
			g.box(x+.771,.089,-7.49,.737,.071,.039,HULL,S)
	for side:float in [-1.,1.]:
		g.push(side*12.932-.05,.0,.38,Vector3(0,-90.*side,0))
		_glass(g)
		g.pop()
		_tug(g,side)
		g.push(side*9.863,-.335,-9.487)
		_steps(g,side)
		g.pop()
	_frontage(g)
	light(-8.577,2.346,-6.617,"6ed9ee",2.286,4.713)
	light(8.892,2.241,-6.339,"ffb552",2.179,4.16)
	light(-.142,1.928,6.231,"6cffc4",1.736,4.512)
	light(9.819,2.827,5.741,"ff9846",2.008,4.117)

func _liner(g:Geo) -> void:
	g.push(-.557,-.361,-9.433,Vector3(-28.,0.,0.),Vector3.ONE*.926)
	g.turned("jet",[[.0,-6.01],[.104,-5.84],[.223,-5.261],[.391,-4.699],[.549,-4.036],[.68,-3.411],
		[.736,-2.818],[.747,-1.937],[.747,3.496],[.722,3.919],[.672,4.336],[.544,4.703],
		[.376,5.029],[.174,5.181],[.0,5.232]],Vector3.ZERO,Vector3.ONE,HULL,S,Vector3(0.,0.,-90.))
	var tail:=PackedVector2Array([Vector2(-5.714,.048),Vector2(-5.996,1.428),Vector2(-5.751,1.512),
		Vector2(-5.134,1.512),Vector2(-4.259,.813),Vector2(-3.39,.499),Vector2(-3.617,.041)])
	plate(g,"tail",tail,Vector3.ZERO,Vector3(1.,.799,.172),AIRLINE,S)
	g.push(-5.409,.899,.087)
	_wingmark(g,.687)
	g.pop()
	for side:float in [-1.,1.]:
		var raceway:=PackedVector2Array([Vector2(-.942,.306),Vector2(-2.43,2.508),Vector2(-2.288,2.727),
			Vector2(-1.809,2.63),Vector2(.847,1.21),Vector2(1.666,.492)])
		plate(g,"swept",raceway,Vector3(0,-.119,0),Vector3(1.,.764,.152),WING,S,Vector3(90.*side,.0,.0))
		plate(g,"stabilizer",PackedVector2Array([Vector2(-5.664,.014),Vector2(-5.983,1.146),
			Vector2(-5.478,1.152),Vector2(-4.132,.12)]),Vector3(.0,.086,.0),Vector3(1.,1.,.099),HULL,S,Vector3(90.*side,.0,.0))
		g.soft(-2.113,-.089,side*2.026,.841,.211,.154,AIRLINE,S,Vector3(0,11.*side,.0))
		g.orb(-2.408,-.085,side*2.088,.131,.133,.123,BANNER if side<0. else FIN,L)
		g.push(.781,-.317,side*1.356)
		g.tube(-.337,.0,.0,.476,.879,.479,TURBINE,M,SIDE)
		g.tube(.0,.0,.0,.617,1.012,.622,AIRLINE,S,SIDE)
		g.tube(.469,.0,.0,.641,.133,.642,WING,M,SIDE)
		g.tube(.551,.0,.0,.546,.078,.546,JET,S,SIDE)
		g.tube(.591,.0,.0,.219,.081,.216,TURBINE,M,SIDE)
		g.soft(-.283,.28,.0,.716,.351,.17,TARMAC,S)
		g.pop()
	g.push(.0,.0,.0,Vector3(-26.,.0,.0))
	g.box(.143,-.313,.663,6.582,.153,.092,AIRLINE,S)
	g.box(.487,-.186,.713,6.57,.064,.063,FIN,S)
	for k in 15:
		var x:float=(k-7)*.372+.214
		g.soft(x,.113,.721,.227,.296,.071,WING,S)
		g.soft(x,.117,.75,.161,.212,.055,JET,S)
	for x:float in [-2.967,3.369]:
		g.soft(x,.018,.719,.398,.731,.067,AIRLINE,S)
		g.soft(x,.024,.747,.341,.629,.038,HULL,S)
		g.soft(x,.146,.772,.173,.17,.035,TARMAC,S)
		g.box(x+.051,-.064,.778,.114,.047,.034,SAFETY,S)
	g.soft(4.026,.197,.684,.563,.316,.092,JET,S,Vector3(0.,12.,.0))
	g.soft(4.536,.173,.553,.411,.317,.091,JET,S,Vector3(0.,19.,-9.))
	g.soft(4.819,.157,.399,.276,.277,.091,JET,S,Vector3(0.,32.,-11.))
	g.box(4.329,.221,.634,.033,.277,.052,HULL,S,Vector3(0.,0.,12.))
	g.pop()
	g.box(-3.987,-.188,.492,1.751,.111,.073,AIRLINE,S,Vector3(0.,-15.,0.))
	g.orb(.0,.772,.0,.109,.111,.117,BANNER,L)
	for x:float in [-.681,3.69]:
		g.tube(x,-.883,.0,.126,.519,.12,TARMAC,M)
		g.tube(x,-1.067,.0,.328,.264,.336,BELT,M,FRONT)
		g.tube(x,-1.067,.136,.178,.026,.178,WING,M,FRONT)
	g.pop()

func _wingmark(g:Geo,d:float) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*d)
	g.orb(-.091,.0,.0,.653,.647,.131,YELLOW,S)
	for j in 3:
		var x:float=.187+j*.051
		g.soft(x,.166-.153*j,.068,.586-.066*j,.099,.078,HULL,S,Vector3(0,0,13.))
	g.pop()

func _steps(g:Geo,side:float) -> void:
	g.push(0,.0,.0,Vector3(.0,side*7.1,.0))
	g.soft(0,.077,.0,3.674,.476,1.24,SAFETY,S)
	for k in 9:
		var x:float=(k-4)*.361
		var h:float=.187+.134*(4.-side*(k-4))
		g.box(x,.274+.5*h,.0,.354,h,1.089,HULL,S)
		g.box(x,.267+h,.0,.366,.071,1.117,TARMAC,S)
	for s in [-1.,1.]:
		g.rod(Vector3(-side*1.452,2.161,s*.58),Vector3(side*1.452,1.088,s*.58),.065,YELLOW,S)
		for i in 5:
			var x:float=(i-2)*.733
			var h:float=.187+.134*(4.-side*(i-2)*2.)
			g.tube(x,.577+h,s*.583,.061,.637,.061,YELLOW,S)
	g.pop()

func _glass(g:Geo) -> void:
	g.box(0,-.396,.0,15.717,1.007,.571,INDIGO,S)
	g.box(0,.126,.0,15.824,.172,.618,FIN,S)
	g.box(0,.736,.0,15.843,1.226,.111,GLAZING,G)
	g.box(0,1.383,.0,15.91,.277,.459,HULL,S)
	g.box(0,1.433,.219,15.926,.089,.111,AIRLINE,S)
	g.box(0,.723,.0,15.853,.063,.219,AIRLINE,S)
	for j in 11:
		var x:float=(j-5)*1.572
		g.box(x,.781,.0,.12,1.381,.25,INDIGO,S)
		g.soft(x,1.477,.0,.337,.071,.496,WING,M)
		if j<10:g.box(x+.786,1.449,.271,.973,.101,.062,GLAZING,L)
	for j in 4:
		var x:float=(j-1.5)*4.37
		g.box(x,.811,.0,.176,1.62,.412,AIRLINE,S)
		g.soft(x,1.66,.0,.667,.131,.526,INDIGO,S)
		g.box(x,1.743,.0,.446,.046,.311,SAFETY,S)

func _tug(g:Geo,side:float) -> void:
	var tug:=group(g,"Apron tug",Vector3(14.017*side,-.816,.0),Vector3(.0,.0 if side>0. else 180.,.0))
	tug.soft(.0,.173,.0,1.188,.43,1.956,YELLOW,S)
	tug.soft(.0,.646,.0,1.061,.761,.918,INDIGO,S)
	tug.soft(.0,1.058,.0,1.22,.129,1.097,HULL,S)
	tug.tube(.0,1.246,.0,.243,.22,.238,SAFETY,A)
	tug.box(.0,.316,.688,.957,.192,.414,TARMAC,S)
	for sign_x in [-1.,1.]:
		tug.box(sign_x*.414,.211,.966,.186,.167,.086,HULL,L)
		for sign_z in [-1.,1.]:tug.tube(sign_x*.525,.012,sign_z*.696,.463,.273,.461,BELT,S,SIDE)
	for j in 3:
		var z:float=-2.46*(j+1)
		tug.tube(.0,.121,z+1.359,.086,.901,.086,TARMAC,M,FRONT)
		tug.soft(.0,.13,z,1.297,.278,1.934,AIRLINE,S)
		for k in 4:
			var x:float=(k%2-.5)*.489
			var h:float=.446+.121*posmod(k+j,3)
			var c:String=[BAG,WING,SAFETY,FIN][(k+j)%4]
			tug.soft(x,.261+.5*h,z-.423+floorf(k*.5)*.841,.451,h,.783,c,S)
			tug.box(x,.27+h,z-.423+floorf(k*.5)*.841,.42,.046,.103,JET,S)
	tug.flush()
	_trains.append([tug.parent,side,4.947 if side>0. else .0])

func _frontage(g:Geo) -> void:
	g.box(.0,-.807,8.855,26.283,1.573,1.443,INDIGO,S)
	for k in 11:
		var x:float=(k-5)*2.368
		g.soft(x,.062,8.788,2.315,.372,1.189,WING,S)
		g.box(x,.219,8.711,2.174,.129,.959,HULL,S)
		g.box(x,.214,9.297,2.318,.164,.18,FIN if k%3 else SAFETY,S)
		g.box(x,-.324,9.579,2.219,.669,.117,GLAZING,S)
		for j in 4:g.box(x+(j-1.5)*.536,-.321,9.662,.069,.711,.072,TARMAC,M)
		if k%3==1:
			g.push(x,.32,8.746,TOP)
			g.soft(0,0,0,1.977,.789,.158,INDIGO,S)
			_plane_badge(g,-.534,.0,.116,.426)
			g.box(.211,.0,.139,.369,.489,.163,SAFETY,S)
			g.box(.696,.0,.139,.371,.493,.159,FIN,S)
			g.pop()
		else:
			for j in 7:
				g.box(x+(j-3)*.241,.281,8.767,.08,.046,.566,TURBINE,M,Vector3(0,11.,0))

func _plane_badge(g:Geo,x:float,y:float,z:float,d:float) -> void:
	var profile:=PackedVector2Array([Vector2(-.854,.06),Vector2(-.901,.287),Vector2(-.744,.287),
		Vector2(-.614,.081),Vector2(-.043,.081),Vector2(-.254,.686),Vector2(-.097,.686),
		Vector2(.269,.104),Vector2(.677,.092),Vector2(.802,.048),Vector2(.842,.0),
		Vector2(.802,-.048),Vector2(.677,-.092),Vector2(.269,-.104),Vector2(-.097,-.686),
		Vector2(-.254,-.686),Vector2(-.043,-.081),Vector2(-.614,-.081),Vector2(-.744,-.287),
		Vector2(-.901,-.287),Vector2(-.854,-.06)])
	plate(g,"flight",profile,Vector3(x,y,z),Vector3(d,d,.031),HULL,K,Vector3(0,0,21.))

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:_tower(g,w,d)
		1:_flaps(g,w,d)
		2:_scanner(g,w,d)
		3:_passport(g,w,d)
		4:_chairs(g,w,d)

func _tower(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.543,TARMAC,AIRLINE,HULL)
	g.soft(.0,1.122,-.447,1.317,1.66,1.714,HULL,S)
	for k in 6:
		var y:float=.713+k*.179
		g.box(0,y,.429,1.087,.079,.092,INDIGO,M)
	g.soft(.0,1.888,-.447,1.544,.592,1.974,AIRLINE,S)
	g.soft(.0,2.044,-.446,1.59,.312,1.986,JET,S)
	g.soft(.0,2.264,-.448,1.624,.156,2.026,WING,S)
	for j in 4:g.box((j-1.5)*.336,2.018,.57,.043,.311,.064,GLAZING,S)
	g.tube(0,2.447,-.446,.183,.43,.187,TARMAC,S)
	var sweep:=group(g,"Ground radar",Vector3(.0,2.771,-.449))
	sweep.soft(0,0,0,1.376,.297,.277,SAFETY,S)
	for s in [-1.,1.]:sweep.box(s*.273,.0,.0,.171,.318,.31,HULL,S)
	sweep.flush()
	spin(sweep,Vector3.UP,1.162)
	g.soft(.0,.727,.976,1.236,.364,.759,INDIGO,S)
	g.push(0,1.067,.952,FACE)
	_plane_badge(g,.0,.0,.0,.522)
	g.pop()

func _flaps(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.596,INDIGO,HULL,FIN)
	for s in [-1.,1.]:
		g.tube(s*1.018,1.014,.0,.161,.988,.159,AIRLINE,S)
		g.tube(s*1.018,.591,.0,.364,.139,.371,WING,M)
	g.push(-.172,1.658,.0,Vector3(-43.,.0,.0))
	g.soft(.0,.0,.0,w-.374,1.796,.286,TARMAC,S)
	g.box(.0,.647,.147,w-.487,.323,.074,AIRLINE,S)
	_plane_badge(g,-.945,.655,.184,.308)
	g.box(.0,.65,.193,.983,.167,.036,FIN,S)
	g.box(1.079,.65,.193,.332,.169,.036,SAFETY,S)
	for j in 4:
		var y:float=.293-j*.278
		g.box(0,y,.133,w-.512,.232,.068,BELT,S)
		for k in 9:
			var x:float=(k-4)*.278
			var c:=SAFETY if k<2 else (FIN if k>6 else WING)
			var count:=2 if k>5 else 1
			for i in count:
				var len:=rng.randf_range(.066,.216)
				g.box(x,y+(i-.5)*.081,.191,len,.04,.033,c,L)
	g.pop()

func _scanner(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.521,TARMAC,AIRLINE,HULL)
	for j in 21:
		var x:float=(j-10)*.225
		g.tube(x,.553,.0,.211,1.39,.21,WING,M,FRONT)
	for s in [-1.,1.]:
		g.box(.0,.619,.821*s,4.882,.179,.213,INDIGO,S)
		g.box(0,.658,.934*s,4.876,.074,.044,SAFETY,S)
	g.soft(.0,1.173,.0,2.538,1.236,1.767,HULL,S)
	for s in [-1.,1.]:
		g.soft(s*1.257,1.069,.0,.183,1.072,1.68,FIN,S)
		g.box(s*1.358,.969,.0,.041,.746,1.419,JET,S)
		for j in 7:
			g.box(s*1.389,1.024,(j-3)*.197,.049,.656,.154,TARMAC,S)
	g.push(.0,1.967,.188,Vector3(-65.,0.,0.))
	g.soft(.0,.0,.0,1.981,1.126,.176,JET,S)
	g.soft(.0,.0,.076,1.795,.913,.078,"14383c",S)
	g.hoop(-.43,.031,.137,.564,.043,.571,XRAY,L,FRONT,true)
	g.rod(Vector3(-.217,-.15,.152),Vector3(-.017,-.343,.149),.081,XRAY,L)
	for k in 3:g.box(.437,.212-k*.18,.119,.436,.089,.069,XRAY,L)
	var beam:=group(g,"Inspection beam")
	beam.box(0,.0,.172,.054,.861,.049,"a9fff1",L)
	beam.flush()
	_scan=beam.parent
	g.pop()
	for s in [-1.,1.]:
		g.box(s*.566,1.197,.894,.858,.273,.083,TARMAC,S)
		for j in 4:g.tube(s*.566+(j-1.5)*.194,1.197,.947,.117,.04,.116,FIN if j<3 else SAFETY,L,FRONT)
	g.tube(1.04,1.901,-.437,.183,.238,.181,SAFETY,A)

func _passport(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.561,INDIGO,HULL,AIRLINE)
	for k in 5:
		var x:float=(k-2)*.621
		g.soft(x,.711,.0,.519,.348,1.89,INDIGO,S)
	g.push(-.679,.921,.0,Vector3(-12.,-16.,.0))
	for j in 3:
		g.push(0,.11*j,0,Vector3(0,7.*j,0))
		g.soft(0,.0,.0,1.107,.104,1.471,WING,S)
		g.soft(0,.054,.0,1.181,.061,1.513,AIRLINE if j%2 else BAG,S)
		g.pop()
	g.push(.0,.327,.0,Vector3(.0,14.,.0))
	g.hoop(.0,.0,.0,.689,.036,.691,YELLOW,S,Vector3.ZERO,true)
	g.hoop(.0,.0,.0,.33,.027,.64,YELLOW,S,Vector3.ZERO,true)
	g.box(.0,.0,.0,.618,.044,.042,YELLOW,S)
	g.box(.0,.0,-.519,.592,.049,.078,YELLOW,S)
	g.pop()
	g.pop()
	g.push(.773,1.026,.0,Vector3(0,15.,0))
	g.soft(.0,.017,.0,1.187,.126,.936,FIN,S)
	g.tube(.0,.21,.0,.719,.29,.719,SAFETY,S)
	g.tube(.0,.389,.0,.729,.129,.727,HULL,S)
	g.turned("customs",[[.0,.0],[.309,.0],[.368,.108],[.114,.257],[.127,.429],
		[.257,.517],[.328,.651],[.222,.811],[.0,.864]],Vector3(0,.464,0),Vector3.ONE,BAG,S)
	g.pop()

func _chairs(g:Geo,w:float,d:float) -> void:
	g.push(.0,.0,.0,Vector3(0,-90.,0))
	plinth(g,d,w,.364,TARMAC,WING,INDIGO)
	for i in 3:
		var x:float=(i-1)*.959
		var c:=SAFETY if i==1 else AIRLINE
		g.soft(x,.546,.0,.831,.231,1.07,c,S)
		g.soft(x,.919,-.469,.836,.879,.188,c,S,Vector3(-14.,0.,0.))
		for s in [-1.,1.]:g.box(x+s*.394,.679,.0,.066,.264,.865,WING,S)
	g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,TARMAC,ROOF,FIN,.526)
	var count:=2 if index==2 else 3
	for j in count:
		var x:float=((j+.5)/count-.5)*w
		var col:String=[BAG,FIN,SAFETY][(index+j)%3]
		goods.push(x,.547,.0)
		goods.soft(.0,.407,.0,.712,.793,.664,col,S)
		goods.soft(.0,.301,.339,.536,.388,.186,INDIGO,S)
		goods.box(0,.428,.434,.483,.037,.041,FIN,S)
		goods.soft(.0,.637,.0,.732,.283,.711,col,S)
		goods.hoop(.0,.811,.0,.329,.078,.312,JET,S,FRONT)
		goods.box(.175,.615,.364,.137,.163,.038,HULL,S,Vector3(0,0,9.))
		goods.pop()
