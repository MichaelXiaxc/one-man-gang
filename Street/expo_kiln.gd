extends "res://expo_pottery.gd"
## A single slope of firing chambers, opposite the cool glazing workshop.
## Greenware, celadon and blue-and-white vessels share the throwing profiles.
const ASH := "443544"
const PLUM := "532c35"
const FIREBRICK := "9b5038"
const UMBER := "663823"
const BEAM := "73372b"
const BAMBOO := "c18c4e"
const WOOD := "995b3d"
const MORTAR := "694742"
const OXIDE := "8d4d31"
const REED := "b1824c"
const HOT := "ff8425"
const BRICKS := ["904735","793d35","b36541","8d543d","6e3a2d","ad5c36","a54e31"]
var blaze:OmniLight3D

func animate(t:float) -> void:
	super.animate(t)
	blaze.light_energy=4.721+.632*sin(t*5.3)+.416*sin(t*9.7+.57)+.284*sin(t*16.4)

func edge(g:Geo) -> void:
	_workshop(g)
	_glaze_shed(g)
	_woodpile(g)
	_front_ledge(g)
	light(-11.25,2.532,-5.562,"84e4ec",3.5,5.45)
	light(-6.43,3.68,-4.35,"b6fefa",2.73,5.83)
	light(-12.77,1.735,1.945,"72dbcf",2.543,4.44)
	light(.132,2.414,-7.482,"58d0da",2.947,5.34)
	light(7.88,2.998,1.1,"ffaf64",2.261,5.789)
	light(12.816,1.854,5.096,"ff752f",2.4,4.26)
	blaze=light(10.721,1.631,-4.516,"ff6829",4.87,5.764)
	# Dried drops and fragments of burnished glaze lie below blade height.
	for i in 32:
		var a:=rng.randf_range(.1,PI-.2)
		var radius:=rng.randf_range(.23,1.62)
		var w:=rng.randf_range(.051,.239)
		g.gem(-9.08+cos(a)*radius,.006,-3.224+sin(a)*radius,w,.009,w*.767,CELADON if i%3 else WHITE,S,Vector3(0.,i*51.,0))

func _workshop(g:Geo) -> void:
	g.box(-.24,.357,-9.879,29.983,2.356,2.616,"242335")
	g.box(-.26,.626,-8.57,29.84,1.269,.442,PLUM)
	# A curved moon window tilts into the light. The mountain relief and
	# bamboo slats stand behind a polished hardwood reveal.
	g.push(.714,1.621,-8.048,Vector3(-13.,.0,.0),Vector3(.917,1.121,.763))
	g.tube(0,0,.064,2.633,.158,2.633,"51333c",S,FRONT)
	g.tube(0,0,.161,2.337,.116,2.333,"408893",K,FRONT)
	g.tube(.312,.273,.257,.897,.067,.894,"ffdc86",L,FRONT)
	for i in 3:
		var x:float=[-.537,.421,.071][i]
		var h:float=[1.244,.829,.884][i]
		g.pennant(x,-.128-i*.149,.327+i*.056,.967,h,.128,["376877","2c4e60","164758"][i],K,Vector3(0,0,180.))
	for j in 4:
		g.box(.163+j*.058,-.541-j*.101,.511,.61-j*.103,.026,.027,"84bdbe",K)
	g.hoop(0,0,.416,2.736,.283,2.73,UMBER,S,FRONT)
	g.hoop(0,0,.487,2.564,.106,2.569,BRASS,M,FRONT,true)
	g.pop()
	for s in [-1.,1.]:
		g.push(.721+s*4.847,1.201,-7.816,Vector3(-22,0,0))
		g.box(0,0,0,6.879,2.116,.361,BEAM)
		g.box(0,0,.227,6.771,1.902,.093,"284451",K)
		for j in 6:
			var x:float=(j-2.5)*1.103
			g.soft(x,.082,.264,.853,1.277,.101,"367e80" if s<0. else "b36942",K)
			for u in [-.384,.384]:
				g.box(x+u,.082,.335,.058,1.336,.084,BEAM)
				g.box(x,u*1.629+.071,.337,.821,.054,.081,BEAM)
			g.box(x,0,.328,.063,1.361,.079,BEAM)
			g.box(x,.374,.336,.809,.068,.079,BEAM)
			g.box(x,-.218,.339,.792,.061,.081,BEAM)
		g.box(0,-.925,.331,6.857,.199,.198,UMBER)
		g.box(0,.926,.369,6.77,.217,.163,UMBER)
		g.pop()
		_tiles(g,.718+4.806*s,2.497,-8.538,6.867,1.854)
		for offset in [1.632,4.842,7.974]:
			var x:float=.727+offset*s
			g.box(x,1.193,-7.704,.196,2.66,.241,WOOD)
			_lamp(g,x,1.281,-7.411)
	for x in [-12.37,-9.33,10.71,13.66]:
		_tiles(g,x,2.353,-8.701,3.093,2.169)
	g.box(0,.127,-7.451,25.46,.288,.204,ASH)
	g.box(0,.319,-7.441,25.364,.136,.207,BEAM,S)

func _tiles(g:Geo,x:float,y:float,z:float,w:float,d:float) -> void:
	g.push(x,y,z,Vector3(17.,0,0))
	g.box(0,-.076,0,w,.157,d,ASH)
	var n:=ceili(w/.247)
	for j in n:
		var u:float=(j+.5)*w/n-w*.5
		g.tube(u,.011,0,w/n*.878,d,w/n*.916,["27515a","42666a","28434f"][(j*11)%3],S,FRONT)
		g.tube(u,.019,d*.492,w/n*.862,.056,w/n*.834,"765143",S,FRONT)
	g.box(0,-.111,d*.465,w,.118,.143,WOOD)
	g.pop()

func _lamp(g:Geo,x:float,y:float,z:float) -> void:
	g.push(x,y,z)
	g.rod(Vector3(0,.57,0),Vector3(0,.934,-.306),.039,BAMBOO)
	g.gem(0,.02,0,.552,1.009,.552,"ffd491",L)
	for i in 6:
		var a:=i*TAU/6.
		g.rod(Vector3(.243*cos(a),-.454,.243*sin(a)),Vector3(.159*cos(a),.454,.159*sin(a)),.031,UMBER)
	for s in [-1.,1.]: g.gem(0,s*.494,0,.536-.097*s,.15,.536-.097*s,WOOD,S)
	g.tube(0,-.711,0,.093,.41,.097,FIREBRICK,S)
	g.pop()

func _glaze_shed(g:Geo) -> void:
	g.box(-13.71,.41,-.582,2.13,2.687,17.664,"233343")
	for j in 7:
		var z:float=(j-3)*2.349+.131
		g.soft(-13.717,.831,z,1.798,.397,2.292,BEAM,S)
		g.box(-13.746,1.062,z,1.73,.171,2.179,BAMBOO)
		g.push(-13.673,1.827,z,Vector3(-7,0,0))
		g.tube(0,.014,0,1.688,.143,1.714,TEAL,S)
		g.tube(0,.111,0,1.516,.088,1.547,WOOD,S)
		g.push(0,.184,0.)
		if j%3==0:
			vase(g,1.267,1.478,WHITE,P,j==3)
		elif j%3==1:
			stack(g,1.351,3,CELADON)
		else:
			vase(g,1.016,1.311,CELADON,V,true)
		g.pop()
		g.pop()
		g.box(-12.786,1.954,z,.134,.158,2.295,"b8804c",S)
		g.box(-13.69,1.918,z-1.139,1.775,.089,.123,WOOD)
	g.box(-12.639,.113,.348,.181,.228,15.611,CELADON,S)

func _woodpile(g:Geo) -> void:
	# Split yellow pine and iron-banded chimney pots on the kiln side.
	g.box(13.646,.181,.468,2.31,1.09,16.547,PLUM)
	for j in 9:
		var z:float=-6.869+j*1.832
		if j in [0,1,4,8]:
			g.tube(13.791,1.342,z,1.412,1.347,1.421,OXIDE,S)
			g.tube(13.791,1.791,z,1.513,.142,1.53,ASH,M)
			g.tube(13.791,2.013,z,1.621,.215,1.629,MORTAR)
			g.tube(13.791,2.136,z,1.448,.095,1.464,"2f2024")
			g.hoop(13.791,2.191,z,1.399,.095,1.398,BRASS,M)
			g.tube(13.791,2.162,z,.993,.073,.986,"482426")
			for k in 13:
				var a:float=k*TAU/13.
				var r:float=.479*sqrt(rng.randf())
				var tint:String=["ac2812","cc491c","482731","1f1524","ff7325"][rng.randi_range(0,4)]
				g.gem(13.791+r*cos(a),2.249+.15*rng.randf(),z+r*sin(a),.259,.251,.29,tint,L if tint=="ff7325" else S,Vector3(21.,38*k,0.))
			continue
		_bundle(g,13.664,.773,z,1.492)
	for i in 17:
		g.box(12.606,.149,-7.193+i*.938,.227,.386,.901,BRICKS[i%7])
		g.box(12.606,.406,-7.179+i*.938,.269,.134,.922,MORTAR)

func _bundle(g:Geo,x:float,y:float,z:float,size:float) -> void:
	g.push(x,y,z,Vector3(9.,0.,0.),Vector3.ONE*size)
	for i in 3:
		for j in range(5-i):
			var p:float=(j-(4-i)*.5)*.193
			var h:float=.101+i*.132
			var dz:float=.011*sin(i+j*82.)
			g.gem(p,h,dz,.228,.942,.228,[WOOD,UMBER,BEAM][j%3],0,FRONT)
			g.gem(p,h,dz+.476,.148,.034,.144,["e4ad70","c2874d","bd904f"][i%3],0,FRONT)
	for t in [-.265,.264]:
		g.box(0,.412,t,.583,.031,.047,REED)
		for s in [-1.,1.]:
			g.rod(Vector3(.292*s,.417,t),Vector3(.506*s,.016,t),.044,REED)
	g.pop()

func _front_ledge(g:Geo) -> void:
	g.box(-.14,-.417,9.413,28.726,.684,2.7,PLUM)
	for i in range(16):
		var x:float=(i-7.5)*1.682
		g.box(x,.084,8.259,1.638,.295,.276,MORTAR)
		g.box(x,.016,9.534,1.617,.146,1.674,WOOD,S)
		if i<5:
			g.push(x,.1,9.488)
			stack(g,1.269,3,WHITE if i%2 else CELADON,P if i%2 else V)
			g.pop()
		elif i>=11:
			_bundle(g,x,.166,9.364,1.574)
	for i in 3:
		_tiles(g,(i-1)*3.31,.169,9.438,3.325,2.318)
	for x in [-5.006,5.006]:
		g.tube(x,.289,9.326,.231,.764,.23,WOOD)
		g.tube(x,.678,9.326,.397,.136,.395,BAMBOO,S)
		g.orb(x,.871,9.326,.263,.262,.268,"ffc481",L)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index==0:
		_firebox(g,w,d)
	elif index==5:
		_studio(g,w,d)
	else:
		_brickwork(g,w,d)

func _brickwork(g:Geo,w:float,d:float) -> void:
	g.box(0,.335,0,w,.669,d-.023,MORTAR)
	var n:=ceili(w/.614)
	for row in 3:
		for i in n:
			var x:float=(i+.5)*w/n-w*.5
			g.soft(x,.113+row*.213,0,w/n-.012,.209,d,BRICKS[(i+3*row)%7])
	g.box(0,.713,0,w,.133,d+.043,UMBER)
	g.box(0,.781,0,w,.066,d+.087,WOOD,S)
	n=ceili(w/.213)
	for i in n:
		var x:float=(i+.5)*w/n-w*.5
		g.tube(x,.823,0,w/n*.917,d+.014,w/n*.614,"405e63" if i%3 else "576563",S,FRONT)
	var ribs:=ceili(w/1.87)
	for j in range(1,ribs):
		var x:float=-w*.5+w*j/ribs
		g.box(x,.449,0,.112,.861,d+.063,WOOD,S)
		g.soft(x,.874,0,.257,.117,d+.087,FIREBRICK,S)
		g.box(x,.934,0,.157,.046,d+.097,BAMBOO,S)
	for s in [-1.,1.]:
		var x:float=s*(w*.5-.104)
		g.soft(x,.412,0,.213,.823,d+.065,PLUM,S)
		g.box(x,.853,0,.234,.092,d+.074,BAMBOO,S)
		g.orb(x,.991,0,.248,.272,.248,PALE,V)

func _firebox(g:Geo,w:float,d:float) -> void:
	g.soft(0,.23,0,w,.432,d,MORTAR)
	g.soft(0,.424,0,w-.097,.168,d-.052,OXIDE)
	# Tapered earthen dome; the mouth faces slightly up so the arched brick
	# lining and wood grate can be seen from the gameplay camera.
	g.tube(0,1.287,-.637,3.763,1.805,2.693,OXIDE)
	for j in range(9):
		var y:float=.567+j*.276
		var fall:=clampf((j-4.)*.24,0.,1.)
		var rx:=1.809-.594*fall*fall
		var rz:=1.097-.345*fall*fall
		for i in 18:
			var a:float=TAU*(i+.22*(j%2))/18.
			var x:=rx*cos(a)
			var z:float=-.714+rz*sin(a)
			g.soft(x,y,z,.38,.268,.395+.277*absf(sin(a)),BRICKS[(3*i+j*2)%7],0,Vector3(0,-i*20.,0))
	for y in [.768,1.697,2.076]:g.tube(0,y,-.714,3.848,.087,2.58,ASH,M)
	g.cone(0,2.755,-.764,3.26,.915,2.34,FIREBRICK)
	g.tube(-.411,3.091,-.842,1.276,1.167,1.256,UMBER)
	for y in [2.941,3.491,3.719]:
		g.tube(-.411,y,-.842,1.394,.147,1.404,ASH if y<3.55 else FIREBRICK,M)
	g.tube(-.411,3.827,-.842,1.261,.079,1.264,PLUM)
	g.hoop(-.411,3.893,-.842,1.226,.111,1.201,BRASS,M)
	g.push(0,.317,1.014,Vector3(-26,0,0))
	g.box(0,.493,.039,2.468,.991,.524,PLUM)
	g.tube(0,.773,.101,2.515,.51,2.508,PLUM,0,FRONT)
	g.bend(Vector3(0,.746,.307),Vector3(1.273,0,0),Vector3(0,1.22,0),.0,PI,.234,"402633",0,18)
	for i in 15:
		var a:float=PI*(i+.5)/15.
		var x:=1.39*cos(a)
		var y:=.721+1.39*sin(a)
		g.soft(x,y,.382,.453,.292,.592,BRICKS[(i+1)%7],0,Vector3(0.,0.,(i+.5)*12.))
		g.box(1.159*cos(a),.721+1.159*sin(a),.409,.071,.247,.525,"ca6941",S,Vector3(0.,0.,(i+.5)*12.))
	for s in [-1.,1.]:
		for j in range(3):
			g.soft(1.392*s,.129+j*.239,.388,.474,.242,.625,BRICKS[(j+4)%7])
		g.box(1.161*s,.366,.418,.082,.714,.535,"cd7042",S)
	g.box(0,.936,.557,2.252,1.876,.027,HOT,Geo.FIRE)
	g.box(0,.014,.574,2.682,.177,.823,MORTAR)
	g.box(0,.119,.76,2.31,.162,.449,"833125")
	for i in 11:
		var x:float=(i-5)*.189
		g.gem(x,.21+.063*sin(i*9.41),.804,.281,.552,.206,INK,0,Vector3(88.,0.,i*11.))
		if i%2:
			g.orb(x,.28,.784,.132,.095,.119,"ff922f",N)
	for j in 7:
		var x:float=(j-3)*.302
		g.box(x,.42,.663,.062,.542,.061,ASH,M)
	g.box(0,.579,.694,2.278,.061,.064,ASH,M)
	for i in 25:
		var x:=rng.randf_range(-.994,.997)
		var h:=rng.randf_range(.029,.096)
		g.gem(x,rng.randf_range(.25,1.327),.811,h*.52,h,h*.55,"ffbc43",Geo.EMBER)
	g.pop()
	for i in range(5):
		g.gem(-.718+i*.121,3.891,-.937,.052,.079,.046,HOT,Geo.EMBER)
	for t in [-1.,1.]:
		g.tube(t*1.743,1.06,.539,.225,1.479,.221,ASH,M)
		g.tube(t*1.729,1.793,.545,.263,.174,.249,BAMBOO,S)
		g.orb(t*1.729,1.932,.54,.161,.22,.17,HOT,L)

func _studio(g:Geo,w:float,d:float) -> void:
	g.soft(0,.32,0,w,.637,d,TEAL)
	g.soft(0,.53,0,w-.121,.273,d-.118,PLUM)
	for i in 9:
		var z:float=(i+.5)*d/9.-d*.5
		g.box(0,.712,z,w,.163,d/9.-.018,[UMBER,WOOD,BEAM][i%3])
	for s in [-1.,1.]:
		g.box(s*(w*.5-.248),.532,0,.169,.219,d+.051,BRASS,M)
	g.push(-1.911,.811,-.479,Vector3(-14.,0.,4.))
	g.tube(0,.104,0,2.183,.181,2.175,TEAL,S)
	g.tube(0,.2,0,2.018,.087,2.021,BAMBOO,S)
	g.push(0,.241,0)
	vase(g,1.772,2.112,WHITE,P)
	g.pop()
	g.pop()
	g.push(-.481,.808,-1.306)
	vase(g,1.281,1.689,CELADON,V,true)
	g.pop()
	g.push(-1.217,.816,.784)
	stack(g,1.433,4,CELADON,V)
	g.pop()
	g.push(-2.591,.799,1.057)
	vase(g,.787,1.02,TEAL,V,false)
	g.pop()
	# Throwing wheel, thrown clay and a loop made by a damp thumb.
	g.push(1.622,.851,-.21,Vector3(-11.,0,0))
	g.tube(0,.133,0,2.801,.334,2.784,TEAL,M)
	g.tube(0,.312,0,2.46,.129,2.459,WOOD,S)
	g.hoop(0,.323,0,2.852,.249,2.855,CELADON,S)
	g.hoop(0,.369,0,2.341,.081,2.344,CLAY,S,Vector3.ZERO,true)
	var wheel:=group(g,"ThrowingWheel",Vector3(0,.417,0))
	spin(wheel,Vector3.UP,1.015)
	wheel.tube(0,.025,0,2.216,.143,2.216,BISCUIT,S)
	for s in [-1.,1.]:wheel.box(.973*s,.109,0,.182,.042,.097,UMBER)
	wheel.hoop(0,.107,0,1.912,.051,1.912,OXIDE,S,Vector3.ZERO,true)
	wheel.push(.012,.12,0)
	var unfinished:=[[.0,.0],[.38,.0],[.527,.118],[.589,.394],[.61,.717],[.52,.924],[.478,1.057],
		[.529,1.171],[.446,1.174],[.403,.993],[.501,.715],[.488,.466],[.42,.223],[0,.217]]
	wheel.turned("greenware",unfinished,Vector3.ZERO,Vector3.ONE,"be7243",S)
	for j in range(5):
		var diameter:float=[1.174,1.212,1.247,1.224,1.182][j]
		wheel.hoop(0,.356+j*.119,0,diameter,.037,diameter,"b56948",S,Vector3.ZERO,true)
	wheel.hoop(0,1.172,0,1.103,.067,1.101,"da8751",S)
	wheel.pop()
	for j in 5:
		var a:=TAU*j/5.
		wheel.orb(.833*cos(a),.091,.861*sin(a),.172,.089,.158,CLAY)
	wheel.flush()
	g.pop()
	g.push(.099,.831,.654)
	g.turned("slip",CUP,Vector3.ZERO,Vector3(.927,.893,.924),PALE,V)
	for i in 5:
		var end:=Vector3(-.52+i*.241,1.681+sin(i)*.182,.324*cos(i*2.75))
		g.rod(Vector3(0,.254,0),end,.067,BAMBOO,S)
		g.cone(end.x,end.y+.131,end.z,.123,.276,.121,UMBER)
	g.pop()
	for j in range(3):
		g.push(.829+j*.593,.864,1.537,Vector3(0.,8.+j*7.,0.))
		g.soft(0,.031,0,.164,.077,.732,BAMBOO,S)
		g.soft(.0,.043,-.444,.293,.064,.309,BISCUIT)
		g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,BEAM,WOOD,BAMBOO,.634)
	g.box(0,.64,0,w*.938,.029,d*.874,"a77c52",F)
	var n:=maxi(1,roundi(w/1.056))
	for j in n:
		var size:=minf(w/n-.09,d*.837)
		var x:float=(j+.5)*w/n-w*.5
		var id:=(j+index*3)%5
		goods.push(x,.662,.061,Vector3(-9.,0,(j-1.5)*2.))
		match id:
			0:vase(goods,size,size*1.37,WHITE,P)
			1:vase(goods,size*.86,size*1.07,CELADON,V,true)
			2:stack(goods,size,3,PALE,V)
			3:vase(goods,size*.887,size*1.31,TEAL,V)
			4:vase(goods,size,size*.962,WHITE,P,true)
		goods.pop()

