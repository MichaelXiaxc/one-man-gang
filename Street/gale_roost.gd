extends "res://gale_set.gd"

## A radial observation deck at sunset. The cloud bank, sister towers
## and passing dirigible occupy the drop beyond the maintenance rail.
const IRON:="293650"
const BEAM:="53657e"
const MESH:="7892a6"
const GLAZING:="485887"
const HULL:="f7dcaa"
const RED:="c74430"
const DAYGLOW:="e75e27"
const YELLOW:="efa133"
const BRICK:="883b3b"
const POWDER:="82b7db"
const WINDOW:="ffd88c"
const NIGHT_SKY:="414873"
const INDIGO:="373762"
const HELMET:="ffa62d"
const TOOL:="396a8f"
var _blimp:Node3D
var _aviators:Array=[]

func animate(t:float) -> void:
	super.animate(t)
	if _blimp:
		_blimp.position=Vector3(fposmod(2.016*t+18.93,39.1)-19.55,-1.671+.139*sin(.72*t),-10.844)
		_blimp.rotation_degrees=Vector3(-36.,.0,2.19*sin(t*1.342))
	for item in _aviators:
		var p:Vector3=item[1]
		var a:float=item[2]+t*.344
		p.x+=sin(a)*1.78
		p.y+=cos(a*2.)*.382
		p.z+=cos(a)*1.068
		item[0].position=p
		item[0].rotation_degrees.y=rad_to_deg(a)-91.

func edge(g:Geo) -> void:
	_skyline(g)
	_airship(g)
	# Guard rails stay low at the front so the actors' feet stay visible.
	for side:float in [-1.,1.]:
		g.push(side*12.702-.05,0,.341,Vector3(0,-90.*side,0))
		_catwalk(g,15.838,9,.708,side>0.)
		g.pop()
	g.push(-.052,.0,-7.643)
	_catwalk(g,25.394,14,.669,true)
	g.pop()
	g.push(-.052,-.126,8.417,Vector3(0,180.,0))
	_catwalk(g,25.395,13,.468,false)
	g.pop()
	for j in 14:
		var x:float=(j-6.5)*1.839
		g.box(x,-.717,8.327,1.731,1.344,.447,IRON,S)
		g.box(x,-.561,8.564,1.591,.793,.071,GLAZING,S)
		for k in 5:
			var u:float=x+(k-2)*.298
			g.box(u,-.829,8.607,.057,1.087,.055,BEAM,M)
			if rng.randf()<.286:g.box(u+.125,-.399,8.609,.189,.311,.057,WINDOW,L)
	for side:float in [-1.,1.]:
		g.push(side*13.059,.0,.0)
		_rig(g)
		g.pop()
	g.push(-11.341,.0,7.741)
	# A projecting maintenance platform hangs off the skirt.
	g.box(.0,-1.192,.902,4.416,.113,1.087,BEAM,M)
	for k in 17:g.box((k-8)*.239,-1.102,.896,.137,.061,.797,IRON,S)
	g.pop()
	light(-10.48,1.922,-2.37,"ff8346",2.1,6.374)
	light(10.698,2.127,-4.535,"ffffd2",2.45,4.665)
	light(7.955,1.584,5.891,"ff9a55",2.169,4.351)

func _skyline(g:Geo) -> void:
	for side:float in [-1.,1.]:
		for j in 6:
			var z:float=(j-2.57)*3.76
			var high:float=-1.71-rng.randf()*4.38
			var x:float=side*rng.randf_range(13.692,14.926)
			g.push(x,high,z+.781*high,Vector3(.0,rng.randf_range(-16.,15.),.0))
			_tower(g,rng.randf_range(1.353,2.097),rng.randf_range(1.293,2.623),j,side)
			g.pop()
		for j in 3:
			var x:float=side*(9.331+1.97*j)+rng.randf_range(-.319,.329)
			var high:float=-2.49-rng.randf()*4.169
			g.push(x,high,-10.14+.781*high,Vector3(.0,rng.randf_range(-23.,29.),.0))
			if j!=1 or side<0.:_tower(g,1.596,1.449,(j+int(side+1.)+1)%5,side)
			g.pop()
	for j in 8:
		var x:float=(j-3.4)*3.351
		var high:float=-6.29-rng.randf()*4.068
		g.push(x,high,10.841+.781*high,Vector3(.0,rng.randf_range(-31.,34.),.0))
		_tower(g,2.479,1.927,j,1.)
		g.pop()
	for j in 5:
		var point:=Vector3((j-2)*2.873,-2.451-rng.randf(),-11.783+rng.randf())
		var gull:=group(g,"Swift",point)
		gull.orb(.0,.0,.0,.116,.109,.342,COTTON,S)
		for side:float in [-1.,1.]:
			var wing:=group(gull,"Wing")
			plate(wing,"swift",PackedVector2Array([Vector2(-.018,.117),Vector2(.24,.119),
				Vector2(.479,-.156),Vector2(.204,-.012),Vector2(0.,.0)]),
				Vector3.ZERO,Vector3(.821,.736,.037),COTTON,S,TOP)
			if side<0.:wing.parent.rotation.y=PI
			wing.flush()
			sway(wing,Vector3.BACK,19.67,5.751,j*.684)
		gull.flush()
		_aviators.append([gull.parent,point,j*2.54])

func _tower(g:Geo,w:float,d:float,index:int,side:float) -> void:
	var col:String=[INDIGO,NIGHT_SKY,GLAZING][index%3]
	var warm:=side<0. and index%3!=0
	var glass:="c48977" if warm else "738cb1"
	g.box(.0,-3.8,.0,w,7.607,d,col,S)
	g.box(.0,-.113,.0,w+.142,.179,d+.149,glass,S)
	g.box(0,.0,.0,w*.732,.206,d*.768,BEAM,M)
	g.box(.0,.114,.0,w*.639,.045,d*.662,NIGHT_SKY,S)
	for j in 7:
		var y:float=-.403-j*.433
		g.box(.0,y,.0,w+.034,.263,d+.027,glass,S)
		if (j+index)%6==1:g.box(.206*w,y,d*.51,w*.317,.181,.041,WINDOW,L)
	for j in 4:
		var x:float=(j-1.5)*w*.275
		g.box(x,-1.899,d*.507,.074,3.372,.093,col,S)
	if index%2==0:
		g.box(-w*.117,.271,.0,w*.376,.479,d*.353,glass,S)
		g.tube(-.274,.861,.0,.067,1.279,.068,IRON,M)
		g.tube(-.274,1.493,.0,.115,.127,.114,RED,L)
	else:
		g.tube(.0,.197,.0,w*.432,.124,w*.434,IRON,M)
		g.tube(.0,.274,.0,w*.269,.056,w*.269,BEAM,M)

func _airship(g:Geo) -> void:
	var ship:=group(g,"Airship")
	_bag(ship,"aft",[[0,-3.065],[.218,-2.911],[.484,-2.261],[.658,-1.753]],DAYGLOW)
	_bag(ship,"skirt",[[.658,-1.753],[.729,-1.439],[.792,-1.027]],HULL)
	_bag(ship,"stripe",[[.792,-1.027],[.816,-.851],[.834,-.623]],RED)
	_bag(ship,"cream",[[.834,-.623],[.858,-.28],[.876,.517],[.819,1.331],[.72,1.887],[.608,2.226]],HULL)
	_bag(ship,"bow",[[.608,2.226],[.482,2.443],[.269,2.616],[.133,2.67],[0.,2.697]],DAYGLOW)
	for i in 4:
		plate(ship,"tailfin",PackedVector2Array([Vector2(-2.826,.131),Vector2(-2.863,.992),
			Vector2(-2.539,1.042),Vector2(-1.741,.564),Vector2(-1.938,.228)]),
			Vector3.ZERO,Vector3(1.,1.,.074),RED,S,Vector3(90.*i,0.,0.))
	for i in 2:
		var a:float=.278+i*.584
		ship.push(0,0,0,Vector3(rad_to_deg(a),.0,.0))
		ship.wire(PackedVector3Array([Vector3(-2.654,0,.376),Vector3(-1.164,.0,.96),
			Vector3(1.658,.0,1.282),Vector3(2.589,.0,.316)]),.035,BRASS,S,18)
		ship.pop()
	ship.soft(.22,-.914,.163,1.759,.446,.514,DAYGLOW,S)
	ship.box(.22,-.947,.396,1.631,.269,.084,IRON,S)
	for j in 6:ship.box(-.46+j*.27,-.926,.442,.192,.151,.021,WINDOW,L)
	for side in [-1.,1.]:
		ship.rod(Vector3(.298+side*1.474,-.239,.662),Vector3(.211+side*.742,-.856,.363),.029,BEAM,M)
	ship.push(.346,.271,.842,Vector3(-18.,0.,0.))
	ship.star(.0,.0,.0,.739,.671,.093,DAYGLOW,S)
	ship.pop()
	ship.tube(-3.101,.0,.0,.145,.391,.147,IRON,M,SIDE)
	var screw:=group(ship,"Air screw",Vector3(-3.229,.0,.0),Vector3(0,-23.,0.))
	for j in 3:
		var a:float=TAU*j/3.
		screw.orb(.0,.231*cos(a),.23*sin(a),.073,.467,.132,IRON,S,Vector3(j*120.,12.,0.))
	screw.flush()
	spin(screw,Vector3.RIGHT,12.316)
	ship.flush()
	_blimp=ship.parent
	_blimp.scale=Vector3.ONE*.866

func _bag(g:Geo,tag:String,section:Array,hue:String) -> void:
	g.turned("airship_"+tag,section,Vector3.ZERO,Vector3.ONE,hue,F,Vector3(.0,.0,-90.))

func _catwalk(g:Geo,w:float,n:int,h:float,mesh:bool) -> void:
	g.box(.0,-.375,.0,w,.793,.517,IRON,S)
	g.box(.0,.042,.0,w,.082,.453,DAYGLOW,S)
	g.tube(.0,h,.0,.087,w,.091,BEAM,M,SIDE)
	g.tube(.0,h*.497,.0,.044,w,.044,MESH,M,SIDE)
	for j in n+1:
		var x:float=(float(j)/n-.5)*w
		g.tube(x,h*.45,0,.109,h*1.12,.11,BEAM,M)
		g.box(x,.089,.0,.186,.118,.253,GLAZING,S)
		if j<n:
			var mid:=x+w/n*.5
			g.box(mid,.092,0,w/n*.524,.019,.288,IVORY,S)
			if mesh:g.rod(Vector3(x,.1,.0),Vector3(x+w/n,h,.0),.033,MESH,M)
		if j%3==0:
			g.tube(x,h+.036,0,.168,.116,.169,RED,S)
			g.orb(x,h+.119,.0,.142,.145,.142,RED,N)

func _rig(g:Geo) -> void:
	for j in 5:
		var z:float=-5.91+j*3.04
		g.box(0,-1.472,z,.737,2.558,.273,IRON,S)
		g.rod(Vector3(.0,-.261,z+.077),Vector3(.0,-2.443,z+2.93),.172,BEAM,M)
		g.tube(.0,-.027,z,.291,.388,.294,DAYGLOW,S)
		g.tube(.0,.188,z,.301,.084,.302,MESH,M)
	g.box(.0,-.348,.271,.68,.193,15.682,BEAM,M)
	g.box(.0,-.421,.271,.621,.163,15.646,IRON,M)
	for j in 18:g.box(.0,-.164,(j-8.5)*.878+.252,.445,.223,.175,IRON,M)
	for j in 2:
		var z:=float(j)*7.471-2.65
		g.tube(.0,.723,z,.117,1.676,.119,BEAM,M)
		_beacon(g,.0,1.519,z,.362)
	rope(g,Vector3(.0,1.284,-2.65),Vector3(.0,1.284,4.821),.91,.048,IRON)

func _beacon(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.tube(.0,.0,.0,.979,.447,.973,IRON,S)
	g.tube(.0,.201,.0,1.027,.143,1.018,YELLOW,S)
	g.tube(.0,.538,.0,.819,.578,.826,RED,L)
	g.orb(.0,.793,.0,.826,.473,.824,RED,N)
	for j in 5:
		var a:float=TAU*j/5.
		g.tube(.401*cos(a),.574,.401*sin(a),.054,.668,.055,IRON,M)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:
			plinth(g,w,d,.739,IRON,DAYGLOW,YELLOW)
			_turbine(g,.0,.787,.03,minf(w,d)*.877)
		1:
			plinth(g,w,d,.488,IRON,MESH,DAYGLOW)
			for k in 7:
				var x:float=(k-3)*.43
				g.soft(x,.667,.0,.287,.388,.547,IRON if k%2==0 else DAYGLOW,S)
				g.box(x,.811,.193,.263,.131,.162,WINDOW,L)
		2:_radar(g,w,d)
		3:
			plinth(g,w,d,.483,IRON,BEAM,MESH)
			_signal(g)
		4:
			plinth(g,w,d,.485,IRON,BEAM,DAYGLOW)
			_turbine(g,.0,.522,.0,1.936)
			for side in [-1.,1.]:
				g.soft(.0,.757,side*1.301,1.753,.457,.395,GLAZING,S)
				g.tube(.0,.933,side*1.308,.116,1.61,.111,YELLOW,S,SIDE)
		5:
			plinth(g,w,d,.704,IRON,TOOL,YELLOW)
			_bench_plan(g,w)

func _turbine(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.tube(0,.176,.0,1.,.379,1.,BEAM,M)
	g.tube(.0,.37,.0,.879,.061,.875,EBONY,M)
	g.hoop(.0,.368,.0,1.019,.098,1.017,DAYGLOW,S,Vector3.ZERO,true)
	g.hoop(.0,.066,.0,1.018,.074,1.019,YELLOW,S,Vector3.ZERO,true)
	var fan:=group(g,"Impeller",Vector3(.0,.424,.0))
	for k in 7:
		var a:float=TAU*k/7.
		fan.push(0,0,0,Vector3(.0,rad_to_deg(a),.0))
		plate(fan,"fan",PackedVector2Array([Vector2(.0,.028),Vector2(.058,.286),Vector2(.227,.357),
			Vector2(.268,.264),Vector2(.156,.144)]),Vector3.ZERO,Vector3(.971,.984,.033),POWDER,S,Vector3(-79.,1.,15.))
		fan.pop()
	fan.tube(.0,.006,.0,.218,.097,.214,IRON,M)
	fan.tube(.0,.052,.0,.139,.059,.141,YELLOW,S)
	fan.flush()
	spin(fan,Vector3.UP,2.243)
	for j in 3:
		g.rod(Vector3(.466, .523,.0).rotated(Vector3.UP,j*PI/3.),
			Vector3(-.466,.523,.0).rotated(Vector3.UP,j*PI/3.),.019,IRON)
	g.hoop(.0,.521,.0,.677,.02,.678,IRON,M,Vector3.ZERO,true)
	g.pop()

func _radar(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.521,IRON,TOOL,DAYGLOW)
	g.tube(.0,.745,.0,1.517,.442,1.514,BEAM,S)
	g.tube(.0,.937,.0,1.682,.181,1.684,YELLOW,S)
	for s in [-1.,1.]:
		g.rod(Vector3(s*.61,.994,.031),Vector3(s*.36,1.515,.064),.134,MESH,M)
	g.tube(.0,1.428,.064,.481,.816,.487,DAYGLOW,S,SIDE)
	var dish:=group(g,"Survey dish",Vector3(.0,1.594,.0),Vector3(31.,-31.,.0))
	dish.turned("radar",[[.0,.0],[.377,.031],[.716,.139],[1.016,.338],[1.18,.513],
		[1.196,.566],[1.114,.563],[.847,.353],[.536,.229],[.224,.142],[.0,.125]],
		Vector3.ZERO,Vector3.ONE,HULL,S)
	dish.hoop(.0,.517,.0,2.412,.093,2.417,DAYGLOW,S,Vector3.ZERO,true)
	for k in 3:
		var a:float=TAU*k/3.
		dish.rod(Vector3(.991*cos(a),.486,.999*sin(a)),Vector3(0,1.147,0),.041,IRON,M)
	dish.tube(.0,1.13,.0,.196,.27,.198,RED,S)
	dish.orb(.0,1.281,.0,.154,.136,.15,RED,L)
	dish.flush()
	sway(dish,Vector3.BACK,17.3,1.033)

func _signal(g:Geo) -> void:
	for s in [-1.,1.]:
		g.tube(s*.836,.672,.0,.396,.401,.393,BEAM,M)
		g.tube(s*.836,1.497,.0,.099,1.659,.096,MESH,M)
		_beacon(g,s*.836,2.184,.0,.333)
	g.rod(Vector3(-.836,1.146,0),Vector3(.836,1.932,0),.082,MESH,M)
	g.rod(Vector3(-.836,1.932,0),Vector3(.836,1.146,0),.082,MESH,M)
	g.box(.0,1.135,.0,1.913,.157,.148,DAYGLOW,S)
	g.box(.0,1.965,.0,1.913,.157,.148,DAYGLOW,S)
	g.tube(.0,.83,.0,.139,1.415,.137,WINDOW,L,SIDE)

func _bench_plan(g:Geo,w:float) -> void:
	g.soft(.0,.763,.0,w-.222,.149,1.799,TOOL,S)
	g.push(-.564,.847,.0,Vector3(0,11.,0))
	g.box(.0,.01,.0,1.949,.032,1.435,COBALT,F)
	for s in [-1.,1.]:
		g.box(.0,.035,s*.603,1.794,.013,.031,POWDER,F)
		g.tube(s*.922,.123,.0,.239,1.497,.237,COTTON,S,FRONT)
		g.tube(s*.922,.124,.752,.118,.023,.116,BEAM,S,FRONT)
	for j in 2:
		g.hoop(.233,.063,.0,.693+j*.267,.014,.693+j*.267,POWDER,S,Vector3.ZERO,true)
	for j in 5:g.box(-.516,.05,(j-2)*.191,.354,.02,.021,POWDER,S)
	g.pop()
	for j in 2:_hardhat(g,1.016,.889,(j-.5)*.853,YELLOW if j==0 else DAYGLOW)

func _hardhat(g:Geo,x:float,y:float,z:float,col:String) -> void:
	g.push(x,y,z)
	g.orb(.0,.121,.0,.721,.693,.711,col,S)
	g.tube(.0,.041,.084,.799,.099,.924,col,S)
	g.bend(Vector3(.0,.065,.0),Vector3(.0,.0,.37),Vector3(.0,.414,.0),0.,PI,.068,col,S,9)
	g.box(.0,.206,.321,.257,.173,.084,IRON,S)
	g.box(.0,.211,.365,.189,.104,.033,WINDOW,L)
	g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,BEAM,TOOL,DAYGLOW,.712)
	for j in 3:
		var x:float=(j-1)*w*.321
		if (index+j)%2==0:
			_hardhat(goods,x,.841,.0,YELLOW if j%2==0 else DAYGLOW)
		else:
			goods.push(x,.72,.0)
			goods.tube(0,.374,.0,.712,.683,.71,MESH,M)
			for k in 4:goods.hoop(.0,.149+k*.127,.0,.871,.127,.879,DAYGLOW if j==1 else POWDER,S)
			for s in [-1.,1.]:
				goods.tube(.0,.363+s*.309,.0,.924,.056,.927,IRON,S)
			goods.tube(.0,.719,.0,.331,.087,.333,BEAM,M)
			goods.tube(.0,.764,.0,.188,.057,.188,EBONY,M)
			goods.pop()
