extends "res://luna_set.gd"

## A chubby biplane on a wire, an open horseshoe of bleachers and a row
## of windsocks mark out the exhibition field where the paper glider flies.
const DRAB:="24445c"
const CERULEAN:="197992"
const STREAM:="2eabc4"
const PEAR:="8eb439"
const TOMATO:="ea5130"
const TANGERINE:="ff892e"
const VANILLA:="ffebba"
const FUSELAGE:="c32c25"
const INSTRUMENT:="193544"
const JACKET:="407395"
const MAST:="677c93"
const TAIL:="f1ab27"
const WING:="f64a31"
const CREAM:="ffefcb"
const METAL_BLUE:="426178"

func edge(g:Geo) -> void:
	_promenade(g)
	_sky(g)
	_biplane(g)
	_stands(g)
	_fence(g)
	light(-10.452,2.47,-1.174,"ffbd62",1.872,4.741)
	light(.86,2.651,-6.691,"ffac57",1.621,5.163)
	light(8.239,1.416,5.957,"fff09d",1.813,4.184)

func _sky(g:Geo) -> void:
	for i in 15:
		var x:float=(i-7)*2.041
		var high:=rng.randf_range(-.381,.22)
		var cloud:=group(g,"Cloud",Vector3(x,high,-9.567+rng.randf_range(-.5,.0)))
		for j in 4:
			var r:=rng.randf_range(.773,1.696)
			cloud.orb((j-1.5)*.64,rng.randf_range(-.13,.27),.0,r,r*.653,r*.894,PORCELAIN,S)
		cloud.flush()
		sway(cloud,Vector3.UP,2.097,.37,i*.6,Vector3(.523,.083,.0))
	# The lunar emblem is printed on the small balloon over the stands.
	var balloon:=group(g,"Weather balloon",Vector3(6.161,.776,-8.345),Vector3(-21.,.0,6.))
	balloon.turned("balloon",[[.164,-1.072],[.318,-.916],[.676,-.592],[.929,-.167],[.953,.218],
		[.841,.611],[.554,.891],[.273,.964],[.0,.991]],Vector3.ZERO,Vector3.ONE,CERULEAN,F)
	for j in 9:
		var a:float=TAU*j/9.
		balloon.push(0,0,0,Vector3(.0,rad_to_deg(a),.0))
		balloon.wire(PackedVector3Array([Vector3(.13,-1.04,0),Vector3(1.337,-.426,.0),
			Vector3(1.184,.869,.0),Vector3(.164,.992,0)]),.052,TAIL,S,13)
		balloon.pop()
	balloon.tube(.0,.281,.86,1.224,.213,1.218,TAIL,S,Vector3(69.,.0,.0))
	moon(balloon,Vector3(.0,.329,1.001),1.149,Vector3(-21.,.0,.0),"ffefb6","14536a",1.241)
	balloon.soft(.0,-1.203,.0,.521,.274,.511,TIMBER,S)
	balloon.flush()
	sway(balloon,Vector3.BACK,3.4,.933,1.91,Vector3(.124,.061,.0))

func _biplane(g:Geo) -> void:
	var plane:=group(g,"Stunt plane",Vector3(-1.791,.702,-8.551),Vector3(-44.,.0,3.9))
	plane.turned("red_plane",[[.0,-3.137],[.169,-2.976],[.347,-2.412],[.556,-.781],[.603,.274],
		[.579,1.526],[.483,1.981],[.359,2.153],[.0,2.19]],Vector3.ZERO,Vector3.ONE,TOMATO,S,Vector3(0.,0.,-90.))
	for i in 2:
		var y:float=.877-i*1.129
		plane.soft(.578,y,.0,1.113,.119,3.969,WING,S)
		plane.soft(1.068,y,.0,.168,.147,3.993,TAIL,S)
		for side in [-1.,1.]:
			plane.box(.578,y,side*1.636,1.068,.127,.273,CREAM,S)
			plane.box(.578,y,side*1.889,1.027,.129,.108,TAIL,S)
	for s in [-1.,1.]:
		plane.rod(Vector3(.213,-.257,s*1.285),Vector3(.24,.862,s*1.291),.063,DRAB,M)
		plane.rod(Vector3(.914,-.259,s*1.282),Vector3(.891,.859,s*1.296),.063,DRAB,M)
		plane.rod(Vector3(.213,-.257,s*1.285),Vector3(.891,.859,s*1.296),.02,MAST,M)
		plane.rod(Vector3(.914,-.259,s*1.282),Vector3(.24,.862,s*1.291),.02,MAST,M)
		plane.rod(Vector3(1.187,-.126,.0),Vector3(.891,-.913,s*.52),.082,DRAB,M)
		plane.tube(.891,-.932,s*.55,.442,.192,.445,INSTRUMENT,S,FRONT)
		plane.tube(.891,-.932,s*.645,.19,.046,.188,TAIL,S,FRONT)
	plane.tube(1.79,.0,.0,1.143,.453,1.151,FUSELAGE,S,SIDE)
	plane.tube(1.666,.0,.0,1.181,.112,1.176,TAIL,S,SIDE)
	plane.tube(2.071,.0,.0,.922,.154,.921,DRAB,M,SIDE)
	plane.tube(2.331,.0,.0,.172,.491,.177,MAST,M,SIDE)
	var prop:=group(plane,"Propeller",Vector3(2.381,.0,.0),Vector3(.0,21.,.0))
	for i in 3:
		var a:float=TAU*i/3.
		prop.orb(.0,.509*cos(a),.508*sin(a),.116,.856,.208,INSTRUMENT,S,Vector3(i*120.,14.,.0))
		prop.orb(.0,.839*cos(a),.839*sin(a),.077,.214,.178,TAIL,S,Vector3(i*120.,14.,0))
	prop.orb(.047,.0,.0,.488,.428,.427,TAIL,S)
	prop.flush()
	spin(prop,Vector3.RIGHT,11.693)
	plane.turned("paint_stripe",[[.437,-1.918],[.474,-1.621]],Vector3.ZERO,Vector3.ONE,CREAM,S,Vector3(0,0,-90.))
	plane.orb(-2.611,.27,.0,1.082,1.059,.165,FUSELAGE,S,Vector3(0.,0.,11.))
	plane.orb(-2.697,.0,.0,1.047,.151,1.683,TAIL,S)
	plane.star(-2.64,.496,.109,.348,.349,.062,CREAM,S)
	plane.orb(-.608,.519,.0,1.189,.324,.703,DRAB,S)
	plane.orb(-.656,.767,.0,.668,.693,.686,CREAM,S)
	plane.orb(-.667,.983,-.046,.73,.467,.69,INSTRUMENT,S)
	plane.tube(-.598,.905,.0,.712,.103,.684,BRASS,S)
	for x:float in [-.551,-.254]:
		plane.orb(x,.862,.283,.257,.229,.108,TAIL,S)
		plane.orb(x,.869,.339,.167,.149,.053,DRAB,S)
	plane.cone(-.299,.746,.229,.173,.279,.197,TAIL,S,Vector3(0.,0.,-72.))
	plane.flush()
	plane.parent.scale=Vector3.ONE*.828
	sway(plane,Vector3.RIGHT,4.772,1.345,.551,Vector3(.391,.071,.0))

func _promenade(g:Geo) -> void:
	g.box(.0,-.396,-7.937,25.873,1.117,.914,DRAB,S)
	g.box(.0,.129,-7.584,25.823,.371,.257,CERULEAN,S)
	g.box(.0,.317,-7.563,25.819,.064,.301,TAIL,S)
	for j in 16:
		var x:float=(j-7.5)*1.581
		g.box(x,.171,-7.434,1.365,.134,.049,TOMATO if j%2 else CREAM,S)
	for side:float in [-1.,1.]:
		var x:=side*8.561
		g.tube(x,1.317,-7.877,.117,2.762,.118,MAST,M)
		g.orb(x,2.729,-7.874,.244,.233,.242,TAIL,S)
		g.tube(x+side*3.031,1.116,-7.821,.094,2.363,.092,MAST,M)
		flagline(g,Vector3(x,2.611,-7.874),Vector3(x+side*3.031,2.337,-7.848),6,.379,[TOMATO,CREAM,STREAM,TAIL])

func _stands(g:Geo) -> void:
	g.box(-13.529,.11,.378,1.982,1.407,15.773,DRAB,S)
	g.box(-13.574,.713,.338,1.846,.379,15.692,JACKET,S)
	g.push(-13.446,.879,.362,Vector3(.0,90.,0.))
	for j in 5:
		var x:float=(j-2)*3.061
		g.push(x,.0,.0)
		_bleacher(g,3.031,1.662,3,j*2.)
		g.pop()
	g.pop()
	for j in 6:
		var z:float=(j-2.5)*3.109+.382
		g.box(-13.437,1.111,z,1.637,1.357,.099,TAIL,S)
		g.tube(-12.731,1.487,z,.066,2.631,.065,DRAB,M)
		g.pennant(-13.117,2.513,z,.63,.716,.097,TAIL if j%2 else TOMATO,F,Vector3(-12.,0.,-90.))
	g.box(12.707,-.741,.381,.419,1.592,15.83,DRAB,S)
	g.box(12.707,.041,.381,.412,.141,15.748,CERULEAN,S)
	for j in 5:
		var z:float=(j-2)*3.562+.316
		g.tube(12.771,.427,z,.103,.874,.105,MAST,M)
		g.tube(12.773,.873,z,.244,.136,.245,TAIL,S)
		if j<4:rope(g,Vector3(12.774,.82,z),Vector3(12.774,.82,z+3.562),.284,.047,CREAM,F,10)
		if j%2==1:_windsock(g,13.397,z)
		else:
			g.push(13.862,-1.178,z)
			for k in 4:
				var r:=rng.randf_range(.857,1.694)
				g.orb(rng.randf_range(-.579,.453),rng.randf_range(-.372,.472),(k-1.5)*.783,r,r*.816,r*1.384,PORCELAIN,S)
			g.pop()

func _windsock(g:Geo,x:float,z:float) -> void:
	g.tube(x,.88,z,.153,2.086,.157,MAST,M)
	g.tube(x,.0,z,.487,.669,.484,CERULEAN,S)
	g.tube(x,.3,z,.524,.171,.521,TAIL,S)
	g.rod(Vector3(x,.091,z),Vector3(12.751,.0,z),.14,MAST,M)
	g.tube(x,1.827,z,.783,.116,.778,TAIL,S,FRONT)
	var sock:=group(g,"Wind cone",Vector3(x,1.836,z),Vector3(-106.,-17.,.0))
	for j in 6:
		var radius:=.363-.035*j
		var y:=j*.342
		sock.turned("sock_"+str(j),[[radius,y],[radius-.034,y+.347]],Vector3.ZERO,Vector3.ONE,TOMATO if j%2==0 else CREAM,F)
	sock.hoop(.0,.0,.0,.788,.061,.788,INSTRUMENT,M,Vector3.ZERO,true)
	sock.flush()
	sway(sock,Vector3.BACK,16.42,2.143,z)
	g.orb(x,1.832,z+.087,.534,.542,.081,DRAB,S)

func _bleacher(g:Geo,w:float,d:float,n:int,offset:float) -> void:
	g.box(.0,.118,.0,w,.241,d,CREAM,S)
	g.box(.0,.262,-d*.201,w-.038,.296,d*.521,CERULEAN,S)
	g.box(.0,.359,-d*.372,w-.034,.464,d*.213,DRAB,S)
	var crowd:=group(g,"Gallery")
	for k in n:
		var x:float=((k+.5)/n-.5)*w
		var shirt:String=[TOMATO,STREAM,TAIL,MOSS][posmod(k+int(offset),4)]
		var fur:String=[VANILLA,"b99170","f1d6ca","b5bcce"][posmod(k+int(offset),4)]
		crowd.soft(x,.582,.0,.677,.588,.534,shirt,S)
		crowd.orb(x,1.027,.0,.687,.648,.633,fur,S)
		crowd.orb(x,.982,.264,.387,.273,.192,CREAM,S)
		crowd.orb(x,1.041,.371,.121,.093,.078,INSTRUMENT,S)
		for s in [-1.,1.]:
			crowd.orb(x+.247*s,1.261,.0,.311,.318,.234,fur,S)
			crowd.orb(x+.242*s,1.268,.126,.173,.17,.057,CORAL,S)
			crowd.orb(x+.148*s,1.148,.286,.074,.087,.081,INSTRUMENT,S)
			crowd.orb(x+.245*s,.763,.248,.129,.183,.137,fur,S)
		if k%2==0:
			crowd.tube(x,1.317,.0,.527,.137,.493,shirt,S)
			crowd.orb(x,1.328,.224,.52,.071,.439,shirt,S)
			crowd.tube(x,1.418,.0,.127,.101,.126,TAIL,S)
		else:
			crowd.tube(x,.757,.0,.66,.149,.673,TAIL,F)
	crowd.flush()
	sway(crowd,Vector3.UP,4.836,1.832,offset,Vector3(0,.061,.0))
	g.tube(.0,.757,d*.406,.082,w,.082,TAIL,S,SIDE)
	g.box(.0,.5,d*.395,w-.083,.391,.156,DRAB,S)
	for j in n:
		g.pennant(((j+.5)/n-.5)*w,.513,d*.476,.446,.364,.061,TOMATO if j%2 else STREAM,F)

func _fence(g:Geo) -> void:
	g.box(.0,-.361,8.611,25.782,.843,1.028,CERULEAN,S)
	g.box(.0,.057,8.598,25.696,.124,.891,CREAM,S)
	for i in 9:
		var x:float=(i-4)*3.138
		g.tube(x,.409,8.639,.131,.812,.134,MAST,M)
		g.orb(x,.82,8.639,.201,.226,.202,TAIL,S)
		if i<8:flagline(g,Vector3(x,.774,8.657),Vector3(x+3.138,.774,8.656),6,.171,[TOMATO,CREAM,STREAM,TAIL])
	for j in 22:
		var x:float=(j-10.5)*1.241
		g.box(x,-.321,9.102,1.162,.54,.083,DRAB,S)
		g.box(x,-.193,9.143,.967,.075,.061,STREAM,S)
		if j%2==1:
			g.gem(x,-.379,9.251,.22,.183,.222,TAIL,M,FRONT)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:
			plinth(g,w,d,.62,DRAB,JACKET,TAIL)
			g.push(.0,.59,.0,Vector3(0,31.,0))
			_bleacher(g,w*.804,d*.706,2,1.)
			g.pop()
		1:
			plinth(g,w,d,.496,CERULEAN,STREAM,TAIL)
			for j in 4:
				g.tube((j-1.5)*.607,.867,.0,.411,.622,.414,CREAM if j%2 else FUSELAGE,S)
				g.tube((j-1.5)*.607,1.213,.0,.482,.112,.48,TAIL,S)
		2:
			plinth(g,w,d,.471,DRAB,CERULEAN,TAIL)
			g.push(.0,.483,.0,Vector3(0,90.,0))
			_bleacher(g,d-.079,w-.151,4,1.579)
			g.pop()
		3:_refreshments(g,w,d)

func _refreshments(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.697,DRAB,TOMATO,TAIL)
	g.soft(.0,.724,.0,w-.031,.139,d-.039,VANILLA,S)
	g.push(.0,.726,.0)
	for x:float in [-2.147,-.918]:
		g.tube(x,.584,.0,.953,1.124,.958,CERULEAN,S)
		g.tube(x,.693,.0,.967,.463,.972,VANILLA,S)
		g.tube(x,1.162,.0,.995,.133,.992,DRAB,S)
		g.orb(x,1.22,.0,.862,.397,.864,TOMATO,S)
		g.tube(x,1.46,.0,.218,.151,.221,TAIL,S)
		g.tube(x,.711,.526,.137,.271,.134,METAL_BLUE,M,FRONT)
		g.tube(x,.679,.673,.143,.232,.146,DRAB,S)
	for j in 3:
		var x:float=.161+j*.894
		_cup(g,x,.061,.251,.774,TOMATO if j%2 else STREAM)
		for k in 2:g.tube(x,.127+.163*k,-.489,.568,.147,.571,BRONZE,S)
	g.pop()

func _cup(g:Geo,x:float,y:float,z:float,d:float,c:String) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.turned("cup",[[.0,.0],[.291,.0],[.397,.747],[.411,.926],[.378,.931],[.331,.686],[0.,.679]],Vector3.ZERO,Vector3.ONE,c,S)
	g.tube(.0,.779,.0,.737,.186,.74,BRONZE,S)
	g.tube(.0,.517,.0,.773,.323,.771,VANILLA,F)
	g.hoop(.0,.911,.0,.863,.067,.861,CREAM,S,Vector3.ZERO,true)
	g.rod(Vector3(-.143,.821,.0),Vector3(-.261,1.229,.041),.054,TAIL,S)
	g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,DRAB,CERULEAN,TAIL,.601)
	for j in 3:
		var x:float=(j-1)*w*.313
		var size:=.653 if index==1 else .993
		_cup(goods,x,.61,.0,size,TOMATO if j%2 else STREAM)
