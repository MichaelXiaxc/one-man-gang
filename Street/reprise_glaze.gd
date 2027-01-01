extends "res://reprise_set.gd"

## Two half workshops on opposite sides of the cross streets. An opening
## on the bronze side faces a pair of enamel drums on the washing side.
const Kiln=preload("res://expo_kiln.gd")
const Bath=preload("res://river_autowash.gd")
const BRICK:="a35334"
const MORTAR:="614346"
const CLINKER:="61312d"
const MANGANESE:="432a36"
const CHARCOAL:="263039"
const PINE:="894734"
const IRON:="314758"
const COBALT_BLUE:="1e4491"
const CUP:="f2eddb"
const WATER:="178da3"
const ENAMEL_BLUE:="37c0cc"
const LIP:="02708e"
const CRIMSON:="d75232"
const COAL:="372130"
const FIRE:="ff6b18"
const AQUA:="8feced"
const CLAYS:=[MORTAR,CLINKER,"b56244","99533d","a25336","a04631","b36b4f"]
var _kiln
var _wash

func edge(g:Geo) -> void:
	_kiln=borrow(Kiln)
	_wash=borrow(Bath)
	_kiln.blaze=light(-5.991,1.664,-3.678,"ff6415",4.63,5.226)
	light(-11.056,2.114,-3.461,"ff6a22",2.473,5.226)
	light(-4.797,1.237,.217,"ffad68",1.553,3.841)
	# Light the wash drum from the alley to preserve detail in the white
	# glaze on the whale's face when the camera moves in for a close-up.
	light(7.481,2.132,-1.754,"49e1ff",2.116,5.211)
	for bank in stage.banks:
		if bank.position.x>7. and bank.position.z<.0:
			bank.position=Vector3(9.376,4.746,-4.819)
			bank.light_energy=1.837
	light(8.608,2.196,3.351,"55cbed",2.237,5.10)
	_backstreet(g)
	_ledge(g)
	for s:float in [-1.,1.]:
		g.push(-.05+13.634*s,-.113,.341,Vector3(0,-90.*s,0))
		_services(g,s)
		g.pop()
	# Rainwater in the low drains, never across the working jet.
	for x:float in [-6.606,7.862]:
		var length:=6.143 if x<.0 else 6.753
		var z:=.672 if x<.0 else 4.956
		g.box(x,.003,z,.274,.011,length,CHARCOAL,S)
		for k in 33:
			var p:float=z+(k-16.)*length/33.
			g.box(x,.009,p,.281,.011,.057,IRON,M)
		for s in [-1.,1.]:g.box(x+s*.147,.009,z,.021,.012,length,STEEL,M)
	for j in 25:
		var x:=rng.randf_range(-12.327,-7.564)
		var z:=rng.randf_range(-2.89,-2.04)
		var dia:=rng.randf_range(.074,.212)
		g.gem(x,.008,z,dia,.012,dia*.631,CLAYS[j%7],0,Vector3(0.,j*42.,0.))

func _backstreet(g:Geo) -> void:
	g.box(.0,.346,-8.882,26.109,1.716,2.023,MANGANESE,S)
	g.box(.0,.054,-7.582,25.84,.296,.342,CHARCOAL,S)
	for x:float in [-10.671,-4.354,2.628,9.245]:
		g.box(x,1.487,-8.473,6.944,1.032,1.382,PINE,S)
		for j in 9:
			var u:float=x+(j-4)*.763
			g.box(u,1.262,-7.761,.629,.874,.141,"f9c776" if x<0 else "75cedf",L)
			g.box(u,1.188,-7.686,.641,.057,.047,MANGANESE)
			g.box(u,1.123,-7.683,.047,.861,.055,PINE,S)
		g.push(x,1.838,-8.694)
		eave(g,7.135,1.879,.379,IRON,STEEL,CHARCOAL)
		g.pop()
	for j in 7:
		var x:float=.577+j*1.031
		g.tube(x,.942,-7.557,.086,1.869,.089,IRON,M)
		g.tube(x,1.564,-7.556,.153,.15,.149,PINE,M)
	g.tube(3.662,1.462,-7.572,.108,6.226,.107,IRON,M,SIDE)
	g.tube(3.662,.403,-7.572,.108,6.226,.107,IRON,M,SIDE)
	for k in 6:
		var x:float=1.043+k*1.031
		g.push(x,1.027,-7.571,Vector3(-15.,0.,k*11.))
		_dish(g,.658,.0,k%2==1)
		g.pop()

func _dish(g:Geo,d:float,z:float,blue:bool) -> void:
	var c:=COBALT_BLUE if blue else "237d6d"
	g.push(.0,.0,z,Vector3.ZERO,Vector3.ONE*d)
	g.tube(0,0,.0,.991,.12,.99,CUP,V,FRONT)
	g.tube(0,0,.061,.863,.028,.862,"d7e9dd",V,FRONT)
	g.hoop(0,0,.052,.99,.054,.99,c,S,FRONT,true)
	g.hoop(0,0,.077,.523,.018,.524,c,S,FRONT,true)
	for i in 10:
		var a:float=i*TAU/10.
		leaf(g,.341*sin(a),.341*cos(a),.08,.138,.219,.027,c,Vector3(0,0,-36.*i+21.),V)
		if i%2==0:
			leaf(g,.109*sin(a),.109*cos(a),.081,.13,.185,.021,c,Vector3(0,0,-36.*i+23.),V)
	g.tube(0,0,.1,.107,.023,.109,CUP,S,FRONT)
	g.pop()

func _ledge(g:Geo) -> void:
	g.box(-.05,-.317,9.217,27.86,.824,2.221,CHARCOAL,S)
	g.box(.0,.061,8.406,27.98,.317,.468,PINE,S)
	g.box(-.05,.261,8.293,27.952,.089,.146,BRICK,S)
	for i in 19:
		var x:float=(i-9)*1.441
		g.box(x,.137,9.395,1.429,.148,1.529,IRON if i%2 else CLINKER,S)
		if i%4==2:
			g.push(x,.262,9.387,Vector3(-69.,7.,0.))
			_dish(g,1.243,.0,i%8==2)
			g.pop()
		elif i%2==1:
			g.push(x,.198,9.411)
			_kiln.stack(g,1.182,3,CELADON,V)
			g.pop()
		else:
			for k in 4:
				var hue:String=[COBALT_BLUE,WATER,CRIMSON,CLINKER][k]
				g.tube(x+(k-1.5)*.264,.434,9.456,.193,.855,.198,hue,S,FRONT)
				g.tube(x+(k-1.5)*.264,.434,9.075,.213,.161,.217,STEEL,M,FRONT)
				g.cone(x+(k-1.5)*.264,.434,8.866,.183,.339,.186,CUP,0,Vector3(-90.,0.,0.))

func _services(g:Geo,s:float) -> void:
	var old_side:=s<0.
	g.box(.0,.074,.0,16.1,1.13,1.937,CLINKER if old_side else IRON)
	g.box(.0,.67,.0,16.133,.142,1.938,PINE if old_side else LIP,S)
	g.tube(.0,.819,.918,.132,15.948,.127,STEEL,M,SIDE)
	for i in 8:
		var x:float=(i-3.5)*1.966
		if old_side:
			if i%2==1:
				g.push(x,.766,-.04,Vector3(0,0,0))
				_kiln.stack(g,1.227,3,PORCELAIN,P)
				g.pop()
			else:
				_kiln._bundle(g,x,.856,.0,1.073)
		else:
			g.push(x,.839,.0,Vector3(-53.,0.,0.))
			g.soft(.0,.0,.0,1.731,1.049,.581,LIP,S)
			_wash._valve(g,.313,-.072,.327,Vector3(.0,.0,.0),.832)
			g.box(-.461,.0,.249,.239,.761,.203,ENAMEL_BLUE,S)
			g.pop()
			if i<7:g.tube(x+.988,.967,.0,.177,.749,.171,STEEL,M,SIDE)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:_fire(g,w,d)
		1:_backstop(g,w,d)
		2:_stacks(g,w,d)
		3:_drying(g,w,d)
		4:_whale(g,w,d)
		5:_glazing(g,w,d)
		6:_divider(g,w,d)

func _fire(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.371,MANGANESE,CLINKER,MORTAR)
	var x:=w*.5-2.426
	g.push(x,.187,-.027,Vector3.ZERO,Vector3(1.14,1.04,1.06))
	_kiln._firebox(g,3.913,4.022)
	g.pop()
	var u:=x-4.627
	# Timber stand on the cool side of the kiln with a rotating dish.
	g.box(u,1.073,-.729,4.061,1.427,2.733,PINE,S)
	for j in 4:
		g.box(u+(j-1.5)*.931,1.286,.641,.841,.849,.173,MANGANESE)
		g.push(u+(j-1.5)*.931,.898,.714)
		_kiln.stack(g,.814,3,"d1b59a",S)
		g.pop()
	g.push(u,1.637,-.684)
	eave(g,4.228,2.733,.661,IRON,STEEL,CLINKER)
	g.pop()
	for sign_x:float in [-1.,1.]:
		g.tube(u+sign_x*1.801,1.172,.693,.169,1.613,.167,COAL,S)
		g.tube(u+sign_x*1.801,1.773,.693,.223,.24,.212,BRICK,S)
		g.push(u+sign_x*1.712,.376,1.469)
		_kiln.stack(g,.833,4,CELADON,V)
		g.pop()
	g.tube(u,.574,1.02,2.146,.331,2.147,IRON,S)
	g.tube(u,.791,1.02,1.911,.201,1.913,PINE,S)
	var dish:=group(g,"Glaze test",Vector3(u,1.257,1.064),Vector3(-49.,0.,0.))
	_dish(dish,2.619,.0,true)
	dish.flush()
	spin(dish,Vector3.BACK,.259)
	for s in [-1.,1.]:
		g.tube(u+s*.738,.811,2.009,.113,.687,.114,PINE,S)
		g.orb(u+s*.738,1.146,2.011,.148,.147,.152,MORTAR,S)

func _backstop(g:Geo,w:float,d:float) -> void:
	g.box(.0,.414,.0,w,.826,d,MORTAR)
	for j in 4:
		for i in 5:
			var x:float=(i-2)*w*.2
			g.soft(x,.142+.238*j,d*.5-.101,w*.199,.231,.217,CLAYS[(j*3+i)%7])
	g.soft(.0,.976,.0,w-.041,.066,d-.031,PINE,S)
	_kiln._bundle(g,-.484,.997,.207,1.311)
	_kiln._bundle(g,-.229,.994,-.716,.757)
	for v in [-1.,1.]:
		g.push(.812,1.008,.514*v)
		_kiln.stack(g,.892,3,CLAY,S)
		g.pop()
	# The east face is flush. There is nothing protruding over the
	# vertical throw from the corner to the end of the lower alley.
	for j in 5:
		g.box(w*.5-.027,.502,(j-2)*d*.197,.061,.89,d*.188,BRICK,S)

func _stacks(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.586,CLINKER,PINE,MORTAR)
	for j in 4:
		var z:float=(j-1.5)*1.188
		for i in 2:
			g.push((i-.5)*.943,.609,z)
			if (i+j)%3==1:_kiln.vase(g,.884,.871,"739b87",V,true)
			else:_kiln.stack(g,.934,3+i,CELADON if j%2 else CUP,P if j%2==0 else V)
			g.pop()
	for s:float in [-1.,1.]:
		g.tube(s*.842,.66,.0,.096,d-.216,.098,IRON,M,FRONT)
		g.box(s*.923,.456,.0,.148,.084,d-.019,STEEL,M)

func _drying(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.397,CLINKER,PINE,IRON)
	for side:float in [-1.,1.]:
		g.box(1.427*side,1.129,-.414,.214,1.426,2.611,MANGANESE,S)
		g.box(1.427*side,1.869,-.414,.271,.106,2.716,BRICK,S)
	for k in 6:
		var z:float=-1.441+k*.448
		g.tube(.0,1.122,z,.153,w-.531,.143,STEEL,M,SIDE)
		g.push(.0,1.332,z,Vector3(12.,.0,k*14.))
		_dish(g,1.893,.0,k%3==2)
		g.pop()
	for j in 3:
		var x:float=(j-1)*1.023
		g.push(x,.418,1.393)
		_kiln.stack(g,.965,3,CLAY if j!=1 else MORTAR,S)
		g.pop()
	g.box(.0,.528,2.048,w-.234,.266,.134,CLINKER,S)
	g.box(.0,.668,2.057,w-.237,.055,.143,PINE,S)

func _whale(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.366,IRON,LIP,ENAMEL_BLUE)
	g.soft(.0,1.249,-1.414,w-.238,1.761,3.337,LIP,E)
	g.soft(.0,2.039,-1.531,w-.319,.201,3.18,ENAMEL_BLUE,S)
	g.soft(.0,2.166,-1.617,w-.45,.199,2.969,IRON,S)
	for k in 10:
		g.box(.0,2.277,-2.782+.241*k,w-.801,.042,.157,STEEL,M)
	# A small version of the original spouting whale painted on the
	# fascia above a much larger washing drum, now filled with plates.
	g.push(.0,2.782,-.794,Vector3(-36.,.0,.0),Vector3.ONE*.732)
	_wash._whale(g)
	g.pop()
	for s:float in [-1.,1.]:
		g.soft(2.128*s,1.12,1.338,.878,1.483,3.582,ENAMEL_BLUE,S)
		g.soft(2.128*s,1.471,1.337,.913,.251,3.672,CUP,S)
		g.soft(2.128*s,1.953,1.39,.719,.163,3.286,LIP,E)
		g.tube(2.128*s,1.989,1.328,.218,3.366,.222,STEEL,M,FRONT)
		_wash._valve(g,2.126*s,1.591,2.799,Vector3(-56.,0.,0.),.831)
		g.tube(2.161*s,2.231,.131,.307,.441,.303,CRIMSON,S)
		g.tube(2.161*s,2.443,.131,.26,.212,.262,AQUA,L)
	g.box(.0,.583,1.737,3.557,.331,2.771,WATER,E)
	g.box(.0,.79,1.786,3.542,.162,2.686,AQUA,V)
	g.push(.0,1.387,.848)
	_wash._rotor(g,3.59,.497,2.246,1,true)
	g.pop()
	for j in 3:
		g.push((j-1)*1.039,1.119,1.957,Vector3(-17.,.0,j*8.))
		_dish(g,1.027,.0,true)
		g.pop()
	_wash._foam(g,.0,.978,2.426,3.171,.815,31,.318)
	motes(g,BUBBLE,Vector3(.0,1.116,2.486),Vector3(3.089,.327,.373),18,.097,.256,.93)
	g.soft(.0,.486,d*.5-.137,w-.119,.287,.256,IRON,S)
	g.box(.0,.539,d*.5+.003,w-.318,.077,.057,AQUA,L)

func _glazing(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.484,IRON,CHARCOAL,ENAMEL_BLUE)
	# Shallow slip trays and the tilted potter's wheel. Hide the tallest
	# pieces towards the back of the stand, clear of the east lane.
	for j in 3:
		var x:float=(j-1)*1.296
		var paint:String=[CELADON,COBALT_BLUE,CUP][j]
		g.tube(x,.747,-2.304,1.174,.529,1.181,LIP,S)
		g.tube(x,1.029,-2.304,1.11,.116,1.111,STEEL,M)
		g.tube(x,1.096,-2.304,.979,.044,.981,paint,V)
		g.tube(x-.076,1.195,-2.157,.086,.746,.083,PINE,S,Vector3(-24.,.0,27.+j*11.))
	g.tube(-.36,.916,.053,2.926,.893,2.921,IRON,E)
	g.hoop(-.36,1.36,.053,3.031,.277,3.032,CELADON,S)
	var head:=group(g,"Wet clay",Vector3(-.368,1.453,.057),Vector3(-7.,.0,0.))
	head.tube(.0,.0,.0,2.528,.171,2.531,"bb926d",S)
	head.hoop(.0,.087,.0,2.233,.052,2.237,MORTAR,S,Vector3.ZERO,true)
	head.push(.03,.07,.0)
	_kiln.vase(head,1.661,1.219,CELADON,V,true)
	head.pop()
	for k in 3:head.soft(.871,.127,.417-.386*k,.169,.111,.24,CLAY,S)
	head.flush()
	spin(head,Vector3.UP,-1.637)
	for j in 4:
		var x:float=(j-1.5)*.977
		g.push(x,.523,2.187)
		_kiln.stack(g,.973,j%3+2,PORCELAIN,P)
		g.pop()
	for k in 8:
		g.hoop(1.641,1.068,(k-3.5)*.173,1.125,.176,1.127,CHARCOAL,S,FRONT)
	g.tube(1.645,.788,.0,.223,2.221,.223,STEEL,M,FRONT)

func _divider(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.413,IRON,WATER,STEEL)
	for k in 5:
		var x:float=(k-2)*w*.178
		g.soft(x,.534,.0,w*.155,.244,d-.122,"438692",S)
		g.soft(x,.652,.0,w*.15,.032,d-.224,CUP if k%2 else CELADON,V)



