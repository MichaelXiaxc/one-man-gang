extends "res://luna_set.gd"

## Racing day on a giant frosted biscuit. Piped roses, striped candy
## wheels and little baked spectators run round the perimeter. The
## edible racers and both lanes belong to the live fairground scene.
const VANILLA:="ffedc6"
const SUGAR:="fff4ed"
const RASPBERRY:="d63164"
const CHERRY:="e61940"
const CARAMEL:="d78243"
const BUTTER:="fdb346"
const BERRY:="7b518e"
const ICING:="f68298"
const PISTACHIO:="7dddba"
const BUBBLEGUM:="45b7c2"
const CANDY:="f95c7a"
const COCOA:="633340"
const COOKIE:="ce8649"
const JELLY:="f7b6c3"
const MARZIPAN:="ebb469"
const CONE:="b36a45"

func edge(g:Geo) -> void:
	_box_seats(g)
	for s:float in [-1.,1.]:
		g.push(s*13.837-.055,.0,.331,Vector3(.0,-90.*s,.0))
		_sugar_bank(g,s)
		g.pop()
		light(10.572*s,1.887,-2.468,"ff769e",1.96,5.473)
		light(9.203*s,1.472,5.223,"ffe791",1.947,3.817)
		motes(g,PETAL,Vector3(11.816*s,4.682,-.377),Vector3(2.462,2.873,13.768),64,.043,.164,5.19)
	_counter(g)
	motes(g,DUST,Vector3(.0,3.4,-6.69),Vector3(22.081,1.137,1.536),98,.032,.1,2.757)

func _cream(g:Geo,x:float,y:float,z:float,d:float,h:float,hue:=SUGAR,rot:=Vector3.ZERO) -> void:
	# Turn each star-shaped cross section while squeezing the piping bag.
	# An offset at the very end makes the curled tip lean to one side.
	const TAG:="luna_buttercream"
	const SIDES:=36
	var rings:=[Vector2(.0,.287),Vector2(.07,.386),Vector2(.19,.457),
		Vector2(.36,.391),Vector2(.57,.299),Vector2(.766,.174),
		Vector2(.909,.066),Vector2(.993,.006)]
	if not g.assets.has(TAG):
		var mesh:=SurfaceTool.new()
		mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in rings.size():
			var p:Vector2=rings[i]
			var r:Vector2=rings[min(i+1,rings.size()-1)]-rings[maxi(i-1,0)]
			for j in SIDES+1:
				var angle:float=j*TAU/SIDES
				var a:=angle+p.x*1.673
				var radial:=Vector3(cos(a),.0,sin(a))
				var wave:=sin(angle*6.)
				var front:=Vector3(-sin(a),.0,cos(a))
				var radius:=p.y*(1.+.184*wave)
				var point:=radial*radius+Vector3.UP*p.x+Vector3.RIGHT*.174*pow(p.x,4.)
				var u:=front*radius+radial*(1.104*p.y*cos(angle*6.))
				var v:=Vector3.UP*r.x+radial*(r.y*(1.+.184*wave))+front*radius*1.673*r.x
				mesh.set_normal(v.cross(u).normalized())
				mesh.add_vertex(point)
				if i>0 and j>0:
					var k:=i*(SIDES+1)+j
					for t in [k-SIDES-2,k-SIDES-1,k,k,k-1,k-SIDES-2]:mesh.add_index(t)
		g.assets[TAG]=mesh.commit()
	g._put(TAG,S,Vector3(x,y,z),Vector3(d,h,d),hue,rot)

func _cherry(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.orb(.0,.461,.0,.996,.929,.989,CHERRY,V)
	g.orb(-.207,.683,.355,.24,.145,.096,SUGAR,L,Vector3(-22.,-21.,.0))
	g.wire(PackedVector3Array([Vector3(.0,.782,.0),Vector3(.0,1.066,.0),
		Vector3(.116,1.319,.0),Vector3(.471,1.497,.0)]),.069,COCOA,S,6)
	leaf(g,.404,1.259,.0,.286,.539,.138,FOREST,Vector3(-21.,.0,-79.),S)
	g.pop()

func _strawberry(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.push(x,y,z,Vector3(-11.,.0,-13.),Vector3.ONE*d)
	g.turned("parade_berry",[[.0,.0],[.134,.0],[.306,.208],[.442,.432],[.481,.734],
		[.428,.961],[.289,1.049],[.0,1.069]],Vector3.ZERO,Vector3.ONE,RASPBERRY,S)
	for j in 2:
		for i in 7:
			var a:float=(i+j*.5)*TAU/7.
			g.orb(.47*cos(a),.477+j*.307,.47*sin(a),.077,.127,.083,PEARL,S)
	sprig(g,.0,1.029,.0,.694,FOREST,LEAF,6)
	g.pop()

func _macaron(g:Geo,d:float,hue:String,cream:String) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*d)
	g.tube(.0,.313,.0,.874,.176,.877,cream,S)
	for side in [-1.,1.]:
		g.orb(.0,.306+side*.167,.0,.992,.331,.99,hue,S)
		g.hoop(.0,.306+side*.107,.0,.971,.102,.973,hue,S,Vector3.ZERO,true)
	g.pop()

func _pastry(g:Geo,size:float,hue:String,fruit:int) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*size)
	g.tube(.0,.046,.0,.989,.094,.989,VANILLA,S)
	g.turned("cupcake",[[.0,.081],[.337,.081],[.479,.611],[.0,.611]],Vector3.ZERO,Vector3.ONE,hue,S)
	for i in 13:
		g.push(.0,.0,.0,Vector3(.0,i*(360./13.),.0))
		g.tube(.0,.361,.416,.069,.514,.068,VANILLA,S,Vector3(14.,.0,.0))
		g.pop()
	g.hoop(.0,.59,.0,1.008,.069,1.008,MARZIPAN,S,Vector3.ZERO,true)
	g.orb(.0,.664,.0,.982,.413,.988,COOKIE,S)
	_cream(g,.0,.691,.0,.921,.731,JELLY if fruit%2 else VANILLA)
	if fruit%2:_strawberry(g,-.037,1.163,.031,.37)
	else:_cherry(g,.0,1.114,.037,.396)
	g.pop()

func _lolly(g:Geo,x:float,y:float,z:float,d:float,hue:String,sign_x:float) -> void:
	g.tube(x,y*.486,z,.097,y,.094,VANILLA,S)
	var candy:=group(g,"Sugar wheel",Vector3(x,y,z),Vector3(-21.,.0,.0))
	candy.parent.scale.y=1.157
	candy.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*d)
	candy.orb(.0,.0,.0,1.031,1.027,.249,hue,S)
	candy.hoop(.0,.0,.0,1.03,.151,1.033,hue,S,FRONT,true)
	var p:=Vector3(.0,.0,.134)
	for k in 49:
		var t:float=(k+1.)/49.
		var a:=t*TAU*2.336
		var point:=Vector3(.463*t*cos(a),.463*t*sin(a),.128-.046*t*t)
		candy.rod(p,point,.092,VANILLA,S)
		p=point
	candy.pop()
	candy.flush()
	spin(candy,Vector3.BACK,sign_x*.737)

func _balloons(g:Geo,x:float,y:float,z:float,sign_x:float) -> void:
	var cluster:=group(g,"Sugar balloons",Vector3(x,y,z))
	for i in 3:
		var pos:=Vector3((i-1)*.563,1.194 if i!=1 else 1.817,.044 if i!=1 else -.043)
		var hue:String=[BUTTER,BUBBLEGUM,CANDY][i if sign_x>.0 else 2-i]
		cluster.rod(Vector3.ZERO,pos,.023,COCOA,S)
		cluster.push(pos.x,pos.y,pos.z,Vector3(-27.,.0,(1-i)*17.))
		cluster.orb(.0,.451,.0,.944,1.159,.941,hue,V)
		cluster.cone(.0,-.114,.0,.17,.163,.169,hue,S)
		cluster.orb(-.161,.737,.374,.113,.214,.087,SUGAR,L,Vector3(0.,.0,-24.))
		cluster.pop()
	cluster.flush()
	sway(cluster,Vector3.BACK,5.17,1.661,x,Vector3(.0,.08,.0))

func _spectator(g:Geo,x:float,y:float,z:float,hue:String,species:int) -> void:
	# A parade of bun bears and chef chicks spills out over the rail.
	var spectator:=group(g,"Jelly stand",Vector3(x,y,z),Vector3(-27.,.0,.0))
	spectator.orb(.0,.11,-.164,.967,.878,.726,hue,S)
	spectator.orb(.0,.659,.0,1.214,1.119,.962,hue,S)
	for side in [-1.,1.]:
		if species==0:
			spectator.orb(side*.421,1.071,.0,.448,.449,.257,hue,S)
			spectator.orb(side*.421,1.071,.114,.251,.243,.087,JELLY,S)
		spectator.orb(side*.192,.739,.451,.126,.162,.091,COCOA,S)
		spectator.orb(side*.186-.017,.78,.495,.044,.038,.029,SUGAR,S)
		spectator.orb(side*.347,.571,.394,.193,.117,.09,ICING,S)
		spectator.orb(side*.364,.014,.234,.311,.343,.353,hue,S)
	if species==0:
		spectator.orb(.0,.536,.449,.446,.326,.144,VANILLA,S)
		spectator.orb(.0,.591,.527,.143,.111,.086,COCOA,S)
	else:
		spectator.orb(.0,.563,.476,.326,.159,.18,CARAMEL,S)
		spectator.tube(.0,1.192,.0,.486,.239,.457,SUGAR,S)
		spectator.orb(.0,1.343,.0,.662,.343,.541,SUGAR,S)
	spectator.flush()
	sway(spectator,Vector3.BACK,6.283,2.713,x*.863,Vector3(.0,.14,.0))

func _box_seats(g:Geo) -> void:
	g.box(.0,.271,-9.489,30.341,1.161,3.119,COCOA,S)
	g.box(.0,.466,-9.453,30.321,.67,2.913,ICING,S)
	g.box(.0,1.13,-9.336,30.613,.661,2.093,CANDY,S)
	g.box(.0,1.074,-8.32,30.688,.113,.379,SUGAR,S)
	for j in 33:
		var x:float=(j-16)*.864
		g.box(x,1.839,-9.13,.879,1.329,1.533,VANILLA if j%2 else ICING,S,Vector3(14.,.0,.0))
		g.orb(x,2.041,-8.524,.891,.922,.687,JELLY if j%2 else RASPBERRY,S)
		g.star(x,1.993,-8.174,.439,.441,.127,BUTTER,S,Vector3(-28.,.0,.0))
	for side:float in [-1.,1.]:
		for k in 4:
			var hue:String=[MARZIPAN,BUTTER,JELLY,BUTTER][k]
			_spectator(g,(2.433+k*2.193)*side,1.219,-7.763,hue,k%2)
			g.push((1.332+k*2.193)*side,.773,-7.916)
			_macaron(g,.738,BUBBLEGUM if k%2 else ICING,SUGAR)
			g.pop()
		g.tube(side*6.096,.974,-7.471,.165,10.156,.171,VANILLA,S,SIDE)
		for k in 25:
			g.orb((k*.389+1.296)*side,.751,-7.439,.424,.443,.417,SUGAR if k%2 else CANDY,S)
	# The nearly full moon sits inside a ring of piped roses.
	g.push(.0,1.923,-7.961,Vector3(-9.,.0,.0),Vector3(.924,1.193,1.))
	g.tube(.0,.0,.0,2.477,.457,2.47,COOKIE,S,FRONT)
	g.tube(.0,.0,.219,2.331,.143,2.333,COCOA,S,FRONT)
	for j in 22:
		var a:float=j*TAU/22.
		_cream(g,1.157*cos(a),1.157*sin(a),.249,.36,.332,JELLY if j%2 else SUGAR,FRONT)
	moon(g,Vector3(.0,.0,.313),2.017,Vector3.ZERO,"fff5c8","954746",1.174)
	g.pop()
	_balloons(g,10.887,.827,-7.971,1.)
	_lolly(g,-11.716,1.694,-7.873,2.165,RASPBERRY,-1.)
	_lolly(g,-10.242,1.247,-7.726,1.517,BUBBLEGUM,1.)

func _sugar_bank(g:Geo,side:float) -> void:
	g.box(.0,-.082,-.416,21.446,.722,3.278,COCOA,S)
	g.box(.0,.281,-.386,21.443,.127,3.246,VANILLA,S)
	g.box(.0,.433,-.375,21.435,.216,3.235,ICING,S)
	for j in 8:
		var x:float=(j-3.5)*2.317
		g.push(x,.511,.0,Vector3(.0,90.*side,.0))
		g.tube(.0,.128,.0,2.231,.341,2.253,BUTTER if j%2 else BERRY,S)
		g.tube(.0,.313,.0,2.179,.071,2.161,SUGAR,S)
		g.tube(.0,.386,.0,2.073,.097,2.09,ICING if j%2 else PISTACHIO,S)
		if j==1 or j==6:
			_balloons(g,.0,.407,.0,side)
			_cream(g,.0,.417,.0,1.196,.782)
		elif j%2:
			g.push(.0,.394,.0,Vector3(-21.,.0,-7.))
			_pastry(g,1.438,BUBBLEGUM if j%3 else BERRY,j%3)
			g.pop()
		else:
			_cream(g,.0,.413,.0,1.643,1.264)
			_lolly(g,.0,1.823,.069,1.407,BUBBLEGUM if j==2 else RASPBERRY,side)
		g.pop()
	for j in 45:
		g.orb((j-22)*.434,.619,.999,.462,.397,.458,SUGAR if j%2 else JELLY,S)

func _counter(g:Geo) -> void:
	g.box(.0,-.283,9.793,30.441,.737,3.311,COCOA,S)
	g.box(.0,.044,9.742,29.863,.221,3.138,CARAMEL,S)
	g.box(.0,.179,9.484,29.76,.157,2.458,CANDY,S)
	g.tube(.0,.344,8.376,.211,26.876,.224,VANILLA,S,SIDE)
	for j in 20:
		var x:float=(j-9.5)*1.307
		g.push(x,.186,9.347)
		if j%2:
			_cream(g,.0,.0,.0,1.379,.977)
			_cherry(g,.0,.731,.0,.532)
		else:
			_macaron(g,1.251,BUBBLEGUM if j%4 else BUTTER,SUGAR)
			g.star(.0,.794,.0,.71,.71,.146,VANILLA,S,TOP)
		g.pop()
	for k in 55:
		g.orb((k-27)*.477,.241,10.116,.567,.513,.66,SUGAR if k%2 else ICING,S)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index==0:
		plinth(g,w,d,.506,CANDY,VANILLA,BUTTER)
		g.push(.0,.512,.0,Vector3(-8.,.0,.0))
		_pastry(g,1.754,RASPBERRY,1)
		g.pop()
	else:
		_bench(g,w,d,COCOA,ICING,VANILLA,.514)
		for s:float in [-1.,1.]:
			g.box(.0,.533,s*d*.456,w,.113,.093,BUTTER,S)
		for j in 5:
			g.push((j-2)*1.094,.52,.0)
			_pastry(g,.997,BUBBLEGUM if j%2 else RASPBERRY,j)
			g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,_index:int) -> void:
	_bench(g,w,d,RASPBERRY,JELLY,VANILLA,.537)
	for k in 4:
		goods.push((k-1.5)*.931,.541,.0)
		_macaron(goods,.889,[PISTACHIO,BUTTER,ICING,BERRY][k],SUGAR)
		goods.pop()
