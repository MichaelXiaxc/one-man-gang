extends "res://luna_set.gd"

## Two high paifang mark the bends of the dragon parade. The slender
## posts and their overhead lintels fade independently behind actors.
const WALL:="792d36"
const VERMILION_RED:="bc2928"
const BANNER:="f34029"
const CATS_EYE:="149a8c"
const AZURE:="256a78"
const MID:="174c59"
const BURGUNDY:="491534"
const CLAY_TILE:="9c3c31"
const HONEY_RED:="fa7040"
const TIN:="966338"
const SCALE:="e59b39"
const STONE:="ceaf8a"
const SLATE:="3c4857"
const WHEAT:="ffce6d"
const INK_RED:="85202c"

func edge(g:Geo) -> void:
	for i in Site.ARCH_CENTRES.size():_lintel(g,Site.ARCH_CENTRES[i],i)
	g.push(.0,.0,-.547)
	_high_street(g)
	g.pop()
	for side:float in [-1.,1.]:
		g.push(side*13.741-.051,.0,.324,Vector3(.0,-90.*side,0))
		_gallery(g,side)
		g.pop()
		light(side*11.521,1.834,-1.289,"ff983d",2.357,4.536)
		light(side*9.437,1.841,4.25,"ff9741",1.895,3.855)
	_front(g)
	motes(g,DUST,Vector3(.0,2.78,-6.721),Vector3(24.073,1.734,1.847),153,.017,.086,2.83)

func _lintel(g:Geo,center:Vector2,index:int) -> void:
	var arch:=group(g,"Lintel "+str(index),Vector3(center.x,.0,center.y))
	var span:=Site.ARCH_SPAN
	var hue:=CATS_EYE if index==0 else VERMILION_RED
	var paint:=MID if index==0 else WALL
	# No closed panels across the passage. The double beams and five
	# open sections cast just a narrow, broken shadow.
	arch.box(0,2.534,.0,span+.812,.127,.182,paint,S)
	arch.box(0,2.623,.0,span+.867,.052,.187,SCALE,S)
	arch.box(0,2.947,.0,span+1.131,.192,.209,paint,S)
	arch.box(0,2.938,.105,span+1.04,.056,.052,SCALE,S)
	for k in 11:
		var x:float=(k-5)*.486
		arch.box(x,2.746,.0,.218,.211,.112,hue,S,Vector3(0,0,45.))
		arch.box(x,2.746,.042,.107,.106,.078,SCALE,S,Vector3(0,0,45.))
	for side:float in [-1.,1.]:
		var x:=side*span*.5
		arch.rod(Vector3(x,1.975,.0),Vector3(x-side*.577,2.52,.0),.136,paint,S)
		arch.box(x,2.261,.0,.457,.07,.436,TIN,S)
		arch.box(x,2.39,.0,.656,.091,.52,hue,S)
		arch.box(x,2.483,.0,.769,.081,.532,SCALE,S)
		arch.box(x,2.801,.0,.327,.637,.339,VERMILION_RED,S)
		arch.rod(Vector3(side*1.276,2.943,.0),Vector3(side*1.276,3.774,.0),.163,paint,S)
		arch.rod(Vector3(side*1.139,3.624,.0),Vector3(side*.595,3.038,.0),.107,hue,S)
		arch.push(side*2.348,3.081,.0)
		eave(arch,2.388,.652,.228,AZURE if index==0 else CLAY_TILE,SCALE,paint)
		arch.pop()
		var knot:=group(arch,"Fringe",Vector3(side*3.258,2.831,.0))
		knot.tube(.0,-.175,.0,.033,.357,.034,SCALE,S)
		lantern(knot,.0,-.538,.0,.482,.584,HONEY_RED if index==0 else WHEAT,INK_RED)
		tassel(knot,.0,-.814,.0,.478,VERMILION_RED,SCALE)
		knot.flush()
		sway(knot,Vector3.BACK,3.97,1.947,index+side)
	arch.push(.0,3.597,.0)
	eave(arch,3.148,.741,.248,AZURE if index==0 else CLAY_TILE,SCALE,paint)
	arch.pop()
	arch.push(0,3.128,.193,Vector3(-32.,.0,.0))
	arch.soft(0,.0,.0,1.819,.583,.168,SCALE,S)
	arch.soft(0,.0,.074,1.692,.487,.116,paint,S)
	for side:float in [-1.,1.]:
		arch.bend(Vector3(.481*side,.008,.138),Vector3(.213,.0,.0),Vector3(0,.126,0),-.777,PI*1.329,.048,GOLD,S,10)
	arch.box(.0,.0,.139,.327,.327,.068,GOLD,S,Vector3(0,0,45.))
	arch.box(.0,.0,.175,.178,.177,.051,hue,S,Vector3(0,0,45.))
	arch.pop()
	arch.flush()
	var pieces:=arch.parent.find_children("*","GeometryInstance3D",true,false)
	stage.props.append([Rect2(center.x-3.873,center.y-3.936,7.746,4.047),pieces,.0,.0])
	light(center.x-.214,2.187,center.y-.064,"ffc781",1.793,4.364)

func _support(g:Geo,post:int) -> void:
	var d:=2.*Site.ARCH_RADIUS
	var hue:=MID if post<2 else WALL
	g.shade(.0,.011,.0,1.925,1.932,.856)
	g.tube(.0,.139,.0,d,.273,d,SLATE,M)
	g.tube(.0,.277,.0,d*.977,.102,d*.976,STONE,S)
	g.turned("pier",[[.448,.239],[.463,.373],[.389,.511],[.316,.605],[.312,.766],[.344,.805],[.344,.916],[.0,.916]],
		Vector3.ZERO,Vector3.ONE,STONE,S)
	g.tube(.0,1.564,.0,.529,1.678,.529,VERMILION_RED,S)
	g.tube(.0,1.024,.0,.61,.291,.617,hue,S)
	g.tube(.0,2.223,.0,.584,.214,.581,hue,S)
	for h:float in [.879,1.167,2.143,2.301]:
		g.tube(.0,h,.0,.647,.057,.649,GOLD,S)
	for j in 5:
		var a:float=j*TAU/5.
		g.gem(.299*cos(a),1.017,.301*sin(a),.093,.099,.104,GOLD,S,FRONT)

func _high_street(g:Geo) -> void:
	g.box(.0,.177,-8.431,26.236,.648,1.953,WALL,S)
	g.box(.0,.326,-10.093,30.552,1.485,3.711,CLAY_TILE,S)
	for j in 83:g.tube((j-41)*.359,1.081,-10.219,.303,3.971,.313,WALL,S,FRONT)
	g.box(.0,.371,-7.578,26.13,.18,.317,SCALE,S)
	for j in 8:
		var x:float=(j-3.5)*3.129
		g.push(x,.0,-8.372)
		g.box(.0,1.047,.0,3.103,1.672,1.319,INK_RED if j%2 else MID,S)
		for i in 5:
			var u:float=(i-2)*.54
			g.box(u,1.067,.686,.429,.882,.107,WHEAT if j%2 else HONEY_RED,L)
			g.box(u,1.134,.756,.463,.051,.039,WALL,S)
			g.box(u,1.073,.751,.047,.877,.036,WALL,S)
		g.box(0,.593,.756,2.976,.141,.192,STONE,S)
		g.box(.0,1.619,.711,3.111,.181,.252,WALL,S)
		g.box(.0,1.928,.0,3.144,.389,1.519,CLAY_TILE,S,Vector3(19.,0.,0.))
		for k in 11:
			g.tube((k-5)*.274,2.133,.0,.169,1.586,.164,AZURE if j%2 else WALL,S,Vector3(109.,0.,0.))
		g.tube(.0,2.481,-.691,.162,3.131,.164,SCALE,S,SIDE)
		g.pop()
	# The drum over the stage carries the half-moon face.
	g.push(-.822,1.731,-7.199,Vector3(-8.,.0,.0),Vector3(1.,1.331,1.))
	g.tube(.0,.0,.0,2.351,.306,2.363,BURGUNDY,S,FRONT)
	g.hoop(.0,.0,.079,2.386,.157,2.391,GOLD,S,FRONT,true)
	for j in 20:
		var a:float=j*TAU/20.
		g.orb(1.081*cos(a),1.078*sin(a),.177,.104,.111,.108,WHEAT,S)
	moon(g,Vector3(.0,.0,.197),1.961,Vector3.ZERO,"fff1bb","352135",1.297)
	g.pop()
	for s in [-1.,1.]:
		var from:=Vector3(-.781+1.071*s,2.427,-7.147)
		var to:=Vector3(s*9.176,2.16,-7.129)
		rope(g,from,to,.417,.04,TIN,S)
		for j in 8:
			var t:float=(j+.5)/8.
			var p:=from.lerp(to,t)-Vector3.UP*.411*sin(PI*t)
			var ornament:=group(g,"Lantern",p)
			lantern(ornament,.0,-.407,.0,.467,.727,BANNER if j%2 else WHEAT,INK_RED)
			tassel(ornament,.0,-.731,.0,.366,VERMILION_RED)
			ornament.flush()
			sway(ornament,Vector3.BACK,6.1,1.746,p.x*.537)

func _gallery(g:Geo,side:float) -> void:
	g.box(.0,.01,-.334,17.74,.657,2.477,SLATE,S)
	g.box(.0,.367,-.317,17.64,.103,2.462,WALL,S)
	g.box(.0,.393,.819,17.638,.072,.211,GOLD,S)
	for j in 7:
		var x:float=(j-3)*2.426
		var hue:=AZURE if j%2 else WALL
		g.push(x,.373,-.237)
		g.soft(.0,.361,.0,2.372,.713,1.547,hue,S)
		g.box(.0,.773,.0,2.393,.137,1.563,TIN,S)
		g.box(.0,.835,.0,2.236,.064,1.362,MID if j%2 else BURGUNDY,F)
		for s in [-1.,1.]:g.box(.0,.856,.597*s,2.121,.03,.031,SCALE,S)
		for i in 3:
			var u:float=(i-1)*.679
			g.box(u,.382,.77,.428,.428,.067,GOLD,S,Vector3(.0,.0,45.))
			g.box(u,.382,.813,.342,.342,.053,HONEY_RED,S,Vector3(.0,.0,45.))
		if j%2:
			g.push(.0,.849,-.046)
			_drum(g,1.214)
			for s:float in [-1.,1.]:
				_stick(g,s*.781,.034,.0,s*17.)
			g.pop()
		else:
			for i in 3:
				var u:float=(i-1)*.513
				var r:float=side*(1-i)*29.
				var bearer:=group(g,"Standard",Vector3(u,.867,-.015),Vector3(-27.,90.*side,r))
				_standard(bearer,.84 if i!=1 else 1.0,BANNER if i%2 else WHEAT)
				bearer.flush()
				sway(bearer,Vector3.RIGHT,4.26,1.863,j*1.19+i*.397)
		g.pop()

func _standard(g:Geo,k:float,hue:String) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*k)
	g.tube(.0,.878,.0,.057,1.774,.056,TIN,M)
	g.gem(.0,1.834,.0,.172,.296,.173,GOLD,S)
	g.tube(.0,1.687,.0,.058,.914,.054,GOLD,S,SIDE)
	g.pennant(.0,1.113,.046,.769,1.179,.063,hue,F)
	g.box(.0,1.367,.091,.316,.316,.042,INK_RED,S,Vector3(0,0,45.))
	g.box(.0,1.367,.122,.178,.178,.032,WHEAT,S,Vector3(0,0,45.))
	g.pop()

func _front(g:Geo) -> void:
	g.box(-.021,-.332,9.716,29.581,.584,3.187,BURGUNDY,S)
	g.box(-.021,.076,8.474,29.74,.251,.613,VERMILION_RED,S)
	for s in [-1.,1.]:
		g.tube(.0,.221,8.498+s*.236,.047,29.688,.049,GOLD,S,SIDE)
	for j in 17:
		var x:float=(j-8)*1.702
		g.push(x,.068,9.162,Vector3(-76.,.0,.0))
		g.valance(.0,-.103,.0,1.898,1.291,.133,TIN)
		g.valance(.0,-.039,.026,1.823,1.186,.114,WALL if j%2 else MID)
		cloud_scroll(g,.0,.0,.116,.686,SCALE)
		g.pop()
		g.tube(x+.851,.248,8.644,.251,.317,.277,TIN,S)
		g.orb(x+.851,.424,8.644,.179,.223,.182,WHEAT,L)
		g.tube(x+.851,.539,8.644,.217,.067,.224,INK_RED,S)

func _drum(g:Geo,size:float) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*size)
	g.turned("drum",[[.0,.02],[.448,.02],[.458,.12],[.49,.243],[.503,.419],[.482,.617],[.438,.724],[.0,.724]],
		Vector3.ZERO,Vector3.ONE,VERMILION_RED,S)
	for h:float in [.132,.587]:
		g.hoop(.0,h,.0,.957,.055,.968,TIN,S,Vector3.ZERO,true)
	g.tube(.0,.733,.0,.917,.081,.916,WHEAT,S)
	g.tube(.0,.776,.0,.786,.022,.792,PARCHMENT,S)
	g.hoop(.0,.79,.0,.358,.028,.339,INK_RED,S,Vector3.ZERO,true)
	for j in 11:
		var a:float=TAU/11.*j
		g.orb(.421*cos(a),.776,.42*sin(a),.038,.049,.04,INK_RED,S)
	g.pop()

func _stick(g:Geo,x:float,h:float,z:float,angle:float) -> void:
	g.push(x,h,z,Vector3(.0,angle,.0))
	g.tube(.0,.076,.0,.067,.98,.065,BRASS,S,FRONT)
	g.tube(.0,.075,.252,.089,.276,.091,INK_RED,S,FRONT)
	g.orb(.0,.101,-.476,.184,.197,.194,VERMILION_RED,S)
	g.pop()

func _gong(g:Geo,size:float) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*size)
	g.tube(.0,.033,.0,.944,.069,.944,TIN,M)
	g.hoop(.0,.086,.0,.909,.086,.913,SCALE,S,Vector3.ZERO,true)
	g.tube(.0,.082,.0,.857,.058,.854,GOLD,M)
	g.orb(.0,.126,.0,.319,.18,.321,WHEAT,S)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index>=100:
		_support(g,index-100)
		return
	if index<2:
		plinth(g,w,d,.68,SLATE,STONE,TIN)
		g.box(.0,1.474,.0,w*.929,1.584,d*.832,BURGUNDY,S)
		for k in 7:
			var x:float=(k-3)*w*.117
			g.box(x,1.471,d*.411,w*.102,1.222,.098,HONEY_RED if k%2 else WHEAT,L)
			for y in [1.113,1.79]:g.box(x,y,d*.447,w*.101,.048,.097,INK_RED,S)
		g.box(.0,.922,d*.437,w*.913,.133,.218,VERMILION_RED,S)
		for s:float in [-1.,1.]:
			g.tube(w*.43*s,1.468,d*.418,.262,1.771,.261,BANNER,S)
			g.tube(w*.43*s,2.068,d*.418,.291,.153,.297,GOLD,S)
		g.push(.0,2.311,.0)
		eave(g,w+.253,d+.319,.547,AZURE if index==0 else CLAY_TILE,SCALE,WALL)
		g.pop()
		for s:float in [-1.,1.]:
			lantern(g,s*(w*.5-.681),1.82,d*.539,.559,.733,BANNER,TIN)
			tassel(g,s*(w*.5-.681),1.483,d*.539,.682,VERMILION_RED,SCALE)
		light(_rect.get_center().x,1.227,_rect.end.y+.086,"ffad4f",2.688,4.121)
	elif index==2:
		plinth(g,w,d,.438,MID,WALL,SCALE)
		for k in 2:
			g.push((k-.5)*1.684,.438,.0)
			_drum(g,1.573)
			_stick(g,.0,1.267,.081,54. if k else -54.)
			g.pop()
	else:
		_bench(g,w,d,MID,BURGUNDY,GOLD,.443)
		for j in 5:
			g.push((j-2)*.724,.444,.316,Vector3(-24.,-14.,.0))
			_standard(g,.712 if j%2 else .854,WHEAT if j%2 else BANNER)
			g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,INK_RED,WALL,SCALE,.588)
	for k in 3:
		var x:float=(k-1)*w*.284
		goods.push(x,.602,.0)
		if index==0:
			lantern(goods,.0,.443,.0,.739,.881,BANNER if k%2 else WHEAT,TIN)
		elif index==1:
			_drum(goods,.918)
		else:
			_gong(goods,.927)
			_stick(goods,.174,.134,.119,49.)
		goods.pop()
