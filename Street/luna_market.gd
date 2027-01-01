extends "res://luna_set.gd"

## The village keeps its grazing terraces and high shuttered shops.
## A turning flour mill, goat bells and a wheel of yellow cheese hang
## above the open market. Only the two trading carts shed their goods.
const LIMEWASH:="ffdfac"
const LINEN:="f6dea2"
const LIMESTONE:="b18c64"
const ORANGE_ROOF:="b95227"
const ROOF_TILE:="df7836"
const TANNIN:="854326"
const WALNUT:="492f2c"
const GRAPE:="7a435e"
const OLIVE:="657b28"
const PEAR:="b9cd3e"
const LAWN:="74983c"
const CREAMERY:="ffd065"
const RIND:="dc7a2a"
const APPLE:="c63d20"
const SQUASH:="ff8c28"
const WILLOW:="207967"
const ENAMEL_BLUE:="2a6193"
const TIN:="aac4c2"

func edge(g:Geo) -> void:
	_village(g)
	for side:float in [-1.,1.]:
		g.push(side*13.934-.052,.0,.116,Vector3(.0,-90.*side,.0))
		_hill(g,side)
		g.pop()
	_front_field(g)
	motes(g,DUST,Vector3(-.254,1.247,-6.729),Vector3(26.347,1.824,3.405),112,.019,.084,1.743)
	light(2.46,1.937,-7.184,"ffbe58",1.936,4.639)
	light(-10.524,1.936,-4.038,"ffe480",2.118,5.378)
	light(11.28,1.641,1.77,"ffb768",2.243,3.211)

func _mill(g:Geo) -> void:
	g.push(.0,.0,.037)
	g.turned("millhouse",[[.0,.018],[1.097,.018],[1.097,.492],[.986,.517],[.776,3.277],
		[.879,3.397],[.879,3.502],[.0,3.502]],Vector3.ZERO,Vector3.ONE,LIMEWASH,S)
	g.tube(.0,.233,.0,2.239,.476,2.24,LIMESTONE,S)
	g.tube(.0,.536,.0,2.11,.133,2.109,TANNIN,S)
	g.tube(.0,3.349,.0,1.921,.144,1.922,WALNUT,S)
	g.cone(.0,3.969,.0,2.229,1.158,2.239,ORANGE_ROOF,S)
	g.hoop(.0,3.442,.0,2.222,.093,2.239,RIND,S,Vector3.ZERO,true)
	g.gem(.0,4.615,.0,.246,.397,.247,GOLD,M)
	g.push(.0,.643,.918)
	g.box(.0,.031,.064,.736,1.229,.175,TANNIN,S)
	g.tube(.0,.626,.063,.731,.194,.731,TANNIN,S,FRONT)
	for k in 4:
		g.box((k-1.5)*.157,.048,.158,.123,1.166,.057,WILLOW,S)
	g.box(.0,.459,.191,.622,.081,.062,WALNUT,S)
	g.box(.0,-.34,.194,.622,.071,.071,WALNUT,S)
	g.orb(.147,.021,.213,.101,.093,.094,BRASS,S)
	g.pop()
	for side:float in [-1.,1.]:
		g.push(.0,1.974,.0,Vector3(.0,57.*side,.0))
		g.box(.0,.0,.891,.348,.567,.066,TANNIN,S)
		g.tube(.0,.253,.889,.356,.067,.353,TANNIN,S,FRONT)
		g.box(.0,.0,.929,.233,.459,.044,COBALT,V)
		g.box(.0,.021,.971,.248,.033,.031,IVORY,S)
		g.box(.0,-.271,.945,.513,.063,.202,MAPLE,S)
		g.pop()
	g.tube(.0,2.792,.773,.283,.937,.288,WALNUT,M,FRONT)
	# The vane tips can pass over the uphill path. Keep them separate so
	# the tower stays in place while the sails fade above a passing actor.
	var hub:Vector3=g.parent.transform*(g.offset+Vector3(.0,2.793,1.296))
	var rotor:=group(Geo.new(stage,stage.assets),"Miller's sails",hub,Vector3(-15.,.0,15.))
	for blade in 4:
		rotor.push(.0,.0,.0,Vector3(.0,.0,blade*90.))
		rotor.box(.0,.99,.0,.083,2.08,.091,TANNIN,S)
		rotor.box(.24,1.376,.0,.066,1.389,.065,TANNIN,S)
		rotor.box(-.246,1.376,.0,.046,1.389,.062,TANNIN,S)
		rotor.box(.016,1.374,-.011,.456,1.318,.033,LINEN,F,Vector3(.0,4.,.0))
		for k in 6:
			rotor.box(.0,.711+k*.267,.0,.567,.04,.058,TANNIN,S)
		rotor.box(.013,1.922,.026,.431,.117,.043,APPLE,F)
		rotor.pop()
	rotor.tube(.0,.0,.089,.446,.274,.447,WALNUT,M,FRONT)
	rotor.gem(.0,.0,.244,.249,.117,.247,BRASS,M,FRONT)
	rotor.flush()
	spin(rotor,Vector3.BACK,-.58)
	var meshes:=rotor.parent.find_children("*","GeometryInstance3D",true,false)
	stage.props.append([Rect2(hub.x-2.324,hub.z-4.639,4.648,5.111),meshes,.0,.0])
	g.pop()

func _bell(g:Geo,x:float,y:float,z:float,k:float) -> void:
	var chime:=group(g,"Bronze bell",Vector3(x,y,z))
	chime.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*k)
	chime.hoop(.0,-.087,.0,.205,.054,.223,TANNIN,S,FRONT)
	chime.turned("marketbell",[[.0,-.145],[.15,-.169],[.198,-.266],[.241,-.523],[.331,-.641],
		[.344,-.699],[.274,-.693],[.214,-.592],[.0,-.417]],Vector3.ZERO,Vector3.ONE,HONEY,M)
	chime.hoop(.0,-.542,.0,.511,.057,.517,BRASS,S,Vector3.ZERO,true)
	chime.orb(.0,-.713,.0,.181,.233,.179,TANNIN,M)
	chime.pop()
	chime.flush()
	sway(chime,Vector3.BACK,12.31,2.138,x*.851+z)

func _village(g:Geo) -> void:
	g.box(.0,-.464,-9.616,32.585,1.126,4.251,LIMESTONE,S)
	for j in 7:
		var x:float=(j-3)*3.809
		var hue:String=[WILLOW,GRAPE,ENAMEL_BLUE,APPLE,OLIVE,RIND,WILLOW][j]
		var h:float=2.11 if j%3 else 2.64
		g.push(x,.0,-8.967 if j!=3 else -9.672)
		g.box(.0,.512*h,.0,3.773,h,2.669,LIMEWASH if j%2 else LINEN,S)
		g.box(.0,.123,.0,3.791,.347,2.761,LIMESTONE,S)
		for i in 2:
			g.push((i-.5)*1.739,1.149,1.339)
			g.box(.0,.0,.0,.959,1.216,.112,WALNUT,S)
			g.tube(.0,.524,.0,.956,.104,.951,WALNUT,S,FRONT)
			g.box(.0,.0,.054,.768,1.117,.088,GRAPE if j%3==0 else COBALT,V)
			g.box(.0,.0,.113,.059,1.15,.048,LINEN,S)
			g.box(.0,.113,.113,.772,.066,.049,LINEN,S)
			for side:float in [-1.,1.]:
				g.box(.637*side,.0,.043,.261,1.269,.138,hue,S)
				for b in 5:g.box(.637*side,(b-2)*.216,.117,.221,.047,.046,WALNUT,S)
			g.box(.0,-.617,.101,1.079,.09,.327,TANNIN,S)
			g.pop()
		if j==3:g.push(.0,.0,-.729)
		g.box(.0,h+.027,.0,3.849,.218,2.973,ORANGE_ROOF,S,Vector3(16.,.0,.0))
		for i in 14:
			g.tube((i-6.5)*.27,h+.138,.0,.181,3.073,.177,ROOF_TILE if i%3 else CLAY,S,Vector3(106.,.0,.0))
		if j==3:g.pop()
		if j in [1,2,4,5]:
			striped_awning(g,.0,h+.523,.501,3.719,1.341,9,hue,LINEN,-24.)
			for u in [-1.,1.]:
				g.tube(u*1.708,1.061,1.514,.092,2.149,.094,TANNIN,S)
			if j in [2,5]:
				for k in 4:_bell(g,(k-1.5)*.674,h-.272,1.612,.817 if k%2 else 1.039)
			else:flowerbox(g,.0,.534,1.533,3.188,.413,TANNIN,[SCARLET,IVORY,HONEY])
		g.pop()
	g.tube(.0,1.686,-8.291,.161,1.073,.168,TANNIN,S,FRONT)
	g.push(.0,1.728,-7.784,Vector3(-10.,.0,-9.),Vector3(1.,1.314,1.))
	g.tube(.0,.0,.0,2.366,.386,2.369,RIND,S,FRONT)
	g.tube(.0,.0,.192,2.153,.081,2.157,CREAMERY,S,FRONT)
	moon(g,Vector3(.0,.0,.244),2.021,Vector3.ZERO,"ffdd76","904227",1.061)
	for dot in [[.396,.396,.263],[.407,-.184,.151],[.539,-.549,.193],[.0,-.391,.076]]:
		g.tube(dot[0],dot[1],.267,dot[2],.033,dot[2],RIND,S,FRONT)
	g.pop()

func _cypress(g:Geo,x:float,y:float,z:float,h:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*h)
	g.tube(.0,.207,.0,.088,.424,.086,TANNIN,S)
	g.turned("cypress",[[.0,.234],[.152,.24],[.216,.348],[.184,.651],[.119,.837],[.035,.997],[.0,1.019]],
		Vector3.ZERO,Vector3.ONE,FERN,S)
	for i in 5:
		var a:float=i*TAU/5.
		g.orb(.129*cos(a),.512,.129*sin(a),.196,.469,.18,MOSS if i%2 else IVY,S)
	g.pop()

func _grass(g:Geo,x:float,y:float,z:float,n:int,area:Vector2) -> void:
	g.push(x,y,z)
	for i in n:
		var u:=rng.randf_range(-.5,.5)*area.x
		var v:=rng.randf_range(-.5,.5)*area.y
		var h:=rng.randf_range(.23,.476)
		sprig(g,u,.0,v,h,MOSS,LAWN,4)
		if i%3==0:
			blossom(g,u,.63*h,v,.218,IVORY if i%2 else HONEY,RIND,Vector3(-71.,.0,.0))
	g.pop()

func _hill(g:Geo,side:float) -> void:
	g.box(.0,-.714,-.861,22.874,1.247,4.163,LIMESTONE,S)
	g.box(.0,-.056,-.819,23.32,.19,4.096,LAWN,S)
	for i in 16:
		g.soft((i-7.5)*1.214,.157,.996,1.231,.347,.487,LIMESTONE if i%2 else MAPLE,S)
	for i in 9:
		var u:float=(i-4)*2.117
		if i%4==0 or i==5:
			_cypress(g,u,.0,-.174,2.673 if i%2 else 3.073)
			_cypress(g,u+.842,.0,.091,1.897)
		elif i%3==0:
			_shrub(g,u,.012,-.051,1.681)
		else:
			g.push(u,.081,.034)
			_bales(g,1.464)
			g.pop()
		_grass(g,u,.054,.343,8,Vector2(1.839,.919))
	if side>0:
		g.tube(.0,.513,.982,.142,17.284,.139,TANNIN,S,SIDE)
		for i in 7:g.tube((i-3)*2.787,.38,.971,.21,.908,.21,TANNIN,S)

func _shrub(g:Geo,x:float,y:float,z:float,h:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*h)
	g.tube(.0,.339,.0,.129,.68,.134,TANNIN,S)
	g.orb(.0,.727,.0,.844,.927,.859,MOSS,S)
	for k in 6:
		var a:float=TAU*k/6.
		g.orb(.283*cos(a),.817+.164*sin(a*2.),.284*sin(a),.508,.584,.53,OLIVE if k%2 else LAWN,S)
		g.orb(.456*cos(a),.949+.133*sin(a*2.),.458*sin(a),.156,.149,.154,SQUASH,S)
	g.orb(.0,1.136,.0,.536,.434,.462,LAWN,S)
	g.pop()

func _bales(g:Geo,w:float) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*w)
	for k in 2:
		g.push(.0,.179+k*.337,.0,Vector3(.0,13. if k==0 else .0,.0))
		g.soft(.0,.0,.0,.997,.361,.654,CREAMERY if k else HONEY,S)
		for i in 8:g.tube((i-3.5)*.119,.166,.0,.047,.633,.047,LINEN if i%2 else HONEY,S,FRONT)
		for s in [-1.,1.]:
			g.soft(.251*s,.0,.0,.062,.402,.686,TANNIN,F)
		g.pop()
	g.pop()

func _front_field(g:Geo) -> void:
	g.box(.0,-.522,9.961,30.173,.964,3.657,LIMESTONE,S)
	g.box(.0,-.065,9.977,30.061,.139,3.661,LAWN,S)
	g.box(.0,.062,9.108,24.863,.131,1.294,TANNIN,S)
	for j in 11:
		var x:float=(j-5)*2.216
		g.push(x,.127,9.087)
		g.box(.0,.017,.0,2.182,.089,1.217,WALNUT,S)
		for s in [-1.,1.]:g.box(.0,.112,s*.566,2.176,.237,.082,MAPLE,S)
		g.box(-1.059,.112,.0,.077,.248,1.145,MAPLE,S)
		for k in 4:
			_produce(g,(k-1.5)*.503,.057,.0,.476,[1,2,4][j%3])
			_produce(g,(k-1.5)*.503,.044,.411,.415,[1,2,4][j%3])
		g.pop()
		_grass(g,x,.0,10.083,6,Vector2(2.175,.55))

func _produce(g:Geo,x:float,y:float,z:float,size:float,kind:int) -> void:
	g.push(x,y,z,Vector3(.0,rng.randf_range(-55.,55.),.0),Vector3.ONE*size)
	match kind:
		0,1:
			# Red-skinned apples and fresh lemons with the leaves still on.
			g.orb(.0,.422,.0,.895,.883,.861,APPLE if kind==0 else CREAMERY,S)
			g.rod(Vector3(.0,.763,.0),Vector3(.109,1.017,.0),.073,WALNUT,S)
			leaf(g,.22,.973,.0,.19,.514,.098,FERN,Vector3(-24.,.0,-67.),S)
		2:
			# Curled outer leaves around the pale heart of a cabbage.
			g.orb(.0,.508,.0,.679,.831,.692,PEAR,S)
			for k in 5:
				var a:float=k*TAU/5.
				leaf(g,.34*sin(a),.426,.34*cos(a),.604,.971,.194,LEAF if k%2 else LAWN,Vector3(-17.,rad_to_deg(a),.0),S)
		3:
			g.orb(.0,.327,.0,.851,.677,.844,GRAPE,S)
			g.tube(.0,.713,.0,.246,.248,.239,MOSS,S)
			sprig(g,.0,.737,.0,.68,MOSS,LAWN,4)
		4:
			for k in 5:
				var a:float=k*TAU/5.
				g.orb(.214*cos(a),.419,.214*sin(a),.624,.696,.611,SQUASH if k%2 else ROOF_TILE,S)
			g.tube(.0,.843,.0,.164,.299,.171,OLIVE,S,Vector3(.0,.0,16.))
	g.pop()

func _tray(g:Geo,w:float,d:float,kind:int) -> void:
	var count:=maxi(2,roundi(w/.439))
	var rows:=maxi(2,roundi(d/.449))
	var size:=minf((w-.09)/count,(d-.121)/rows)
	crate(g,.0,.0,.0,w,.373,d,MAPLE,TANNIN)
	g.box(.0,.087,.0,w*.871,.168,d*.851,WALNUT,S)
	for j in rows:
		for i in count:
			_produce(g,(i+.5-count*.5)*(w-.19)/count,.141,(j+.5-rows*.5)*(d-.179)/rows,size,kind)

func _cheese(g:Geo,d:float,cut:bool) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*d)
	if not cut:
		g.tube(.0,.194,.0,1.,.383,1.,RIND,S)
		g.tube(.0,.196,.0,1.014,.156,1.014,CREAMERY,F)
		g.tube(.0,.386,.0,.929,.041,.929,CREAMERY,S)
	else:
		var arc:=PackedVector2Array([Vector2.ZERO])
		for k in 17:
			var a:float=k*TAU*.783/16.-.413
			arc.append(Vector2(.5*cos(a),.5*sin(a)))
		plate(g,"wheel_of_cheese",arc,Vector3(.0,.201,.0),Vector3(1.,1.,.381),CREAMERY,S,TOP)
	for q in [[-.185,.184,.114],[.144,-.226,.212],[.279,.041,.139],[-.188,-.191,.138],[-.041,.038,.101]]:
		if cut and q[1]>.0 and q[0]>.0:continue
		g.tube(q[0],.412 if not cut else .397,q[1],q[2],.016,q[2],RIND,S)
	g.pop()

func _churn(g:Geo,size:float) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*size)
	g.turned("churn",[[.0,.0],[.303,.0],[.322,.076],[.322,.696],[.251,.804],[.196,.828],
		[.176,.942],[.211,.973],[.211,.997],[.0,.997]],Vector3.ZERO,Vector3.ONE,TIN,M)
	for h in [.133,.61]:g.hoop(.0,h,.0,.667,.034,.669,STEEL,M,Vector3.ZERO,true)
	g.tube(.0,.427,.0,.649,.147,.646,ENAMEL_BLUE,S)
	g.tube(.0,1.023,.0,.468,.066,.469,TANNIN,S)
	g.bend(Vector3(.0,.687,.0),Vector3(.354,.0,.0),Vector3(.0,.624,.0),.0,PI,.038,WALNUT,S,10)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index==0:
		_mill(g)
		flowerbox(g,.0,.0,1.523,2.24,.532,MAPLE,[SCARLET,IVORY],true)
	elif index==1:
		plinth(g,w,d,.467,LIMESTONE,LIMEWASH,MAPLE)
		for i in 3:
			g.push((i-1)*.987,.469,.0)
			if i==0:_churn(g,.983)
			else:_cheese(g,.897,i==1)
			g.pop()
	elif index==2:
		plinth(g,w,d,.327,LIMESTONE,LAWN,TANNIN)
		_cypress(g,.314,.327,-.936,3.119)
		_cypress(g,-.381,.327,-.373,2.393)
		g.push(.0,.326,.926,Vector3(.0,13.,.0))
		_bales(g,1.484)
		g.pop()
		_grass(g,.0,.349,.0,18,Vector2(w-.237,d-.428))
	elif index==3:
		g.push(.0,.0,.0,Vector3(.0,-90.,.0))
		_bench(g,d,w,TANNIN,MAPLE,WALNUT,.569)
		for k in 2:
			g.push((k-.5)*d*.5,.572,w*.185)
			_tray(g,d*.468,w*.561,0 if k==0 else 1)
			g.pop()
		for s:float in [-1.,1.]:
			g.tube(s*d*.444,1.096,-.779,.099,2.251,.099,TANNIN,S)
		striped_awning(g,.0,2.237,-.917,d,1.043,9,APPLE,LINEN,-28.)
		g.pop()
	else:
		_bench(g,w,d,WALNUT,TANNIN,HONEY,.496)
		for k in 3:
			g.push((k-1)*1.682,.5,.0)
			_tray(g,1.627,d-.152,[4,2,3][k])
			g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,WILLOW,MAPLE,LINEN,.566)
	if index==0:
		for i in 2:
			goods.push((i-.5)*w*.479,.57,.0)
			_tray(goods,w*.446,d-.156,3 if i==0 else 4)
			goods.pop()
	else:
		for k in 3:
			goods.push((k-1)*1.143,.568,.0,Vector3(.0,46.-k*56.,.0))
			if k==1:_churn(goods,.893)
			else:_cheese(goods,1.014,k==0)
			goods.pop()
