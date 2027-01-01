extends "res://river_set.gd"

## A crescent drive-through built around a smiling blue whale. The paint
## line, water, foam and brushes all stay outside the simulated trolley.
const HULL:="114061"
const LAGOON:="1e8297"
const AQUA:="34cee0"
const TIDE:="097399"
const LEMON:="ffc630"
const PUNCH:="ff6030"
const DEEP:="173348"
const PEARL:="dcf6f2"
const FINS:="2086bc"
const SKY:="42bcea"
const POOL:="73ecff"
const RUBBER:="162230"
const FOAM:=["bddff1","e6fffb","8fcfef","e8eefd"]

func edge(g:Geo) -> void:
	# Rear glazed service wall with a segmented orange utility pipe.
	g.box(.0,-.054,-7.887,25.698,.247,.921,DEEP,M)
	g.push(.0,.0,-.718)
	g.box(-.03,1.038,-7.751,25.67,2.327,.533,HULL,S)
	g.box(-.03,2.152,-7.643,25.84,.137,.681,DEEP,M)
	g.box(-.03,2.198,-7.354,25.57,.071,.129,AQUA,L)
	g.box(-.03,.116,-7.397,25.568,.286,.166,LEMON,S)
	g.box(-.03,1.98,-8.391,25.743,.211,1.119,DEEP,M)
	for k in 44:g.box(-12.477+k*.58,2.116,-8.382,.49,.196,1.143,TIDE,S)
	g.box(-.03,2.216,-8.871,25.81,.239,.132,STEEL,M)
	g.box(-.03,2.263,-8.802,25.805,.089,.065,AQUA,L)
	for k in 12:
		var x:=-11.702+k*2.117
		g.soft(x,1.284,-7.466,1.985,1.344,.155,TIDE,S)
		g.box(x,1.286,-7.375,1.869,1.177,.071,"12334c",V)
		for i in 3:
			g.box(x+(i-1)*.61,1.328,-7.326,.558,1.082,.056,"3388aa" if i%2==0 else "4ea2be",V)
			g.box(x+(i-1)*.61,1.242,-7.282,.551,.065,.063,PEARL,S)
		g.box(x,1.968,-7.172,1.87,.107,.23,PEARL,L)
		g.tube(x+1.044,1.077,-7.341,.101,2.22,.12,STEEL,M)
		g.box(x+1.044,1.725,-7.22,.135,.088,.187,DEEP,M)
		g.box(x+1.044,.451,-7.22,.135,.088,.187,DEEP,M)
	for side:float in [-1.,1.]:
		g.rod(Vector3(side*1.633,2.487,-7.482),Vector3(side*12.862,2.487,-7.482),.195,PUNCH,S)
		for j in 11:g.tube(side*(j+1.93),2.487,-7.482,.241,.086,.242,STEEL,M,SIDE)
		g.rod(Vector3(side*1.961,2.421,-7.412),Vector3(side*1.961,1.952,-7.406),.123,DEEP)
		g.push(side*13.472,-.013,1.094,Vector3(0,-side*90.,0))
		_side_wall(g,side)
		g.pop()
	# Model of a tyre on the sign behind real soap suds.
	g.push(-.28,1.666,-7.165,Vector3(-11.,0,0),Vector3(1.,1.174,.667))
	g.soft(0,0,0,5.684,1.758,.246,DEEP,S)
	g.soft(0,0,.111,5.471,1.588,.194,PUNCH,S)
	g.soft(0,0,.204,5.218,1.421,.092,LAGOON,S)
	for s:float in [-1.,1.]:
		for i in 3:
			g.soft(s*(1.744-.154*absf(float(i)-1.)),.308*(i-1),.292,1.191-absf(float(i)-1.)*.347,.106,.096,PEARL,L)
	_tyre(g,0,0,.431,1.799,.417)
	for k in 9:
		var x:=(k-4)*.193
		g.orb(x,.592+.222*cos(x*5.4),.615,.317,.372,.29,FOAM[k%4],V)
	g.pop()
	g.pop()
	# A perforated drain runs flush along the entire front. Four rows of
	# raised treads are set on the outside lip only, clear of the van.
	g.box(-.05,-.25,8.743,25.813,.541,1.283,DEEP,M)
	g.box(-.05,.041,8.18,25.813,.117,.169,LEMON,S)
	g.box(-.05,.142,9.23,25.813,.383,.263,HULL,M)
	g.box(-.05,.367,9.23,25.813,.096,.264,AQUA,L)
	for i in 99:
		var x:=-12.606+.256*i
		g.box(x,.028,8.671,.147,.085,.843,STEEL,M,Vector3(0,-11.,0))
	for j in 7:
		var x:=-11.712+3.847*j
		g.box(x,.283,9.219,.179,.739,.449,HULL,S)
		g.box(x,.661,9.219,.181,.098,.443,PUNCH,L)
	for x:float in [-9.27,1.374,6.043,11.426]:_foam(g,x,.148,8.617,1.271,.556,11,.244)
	motes(g,BUBBLE,Vector3(-2.12,.33,-6.987),Vector3(11.,.59,.658),23,.062,.253,1.988)
	light(-4.8,2.17,-6.159,"64e6fc",2.47,5.14)
	light(4.3,2.56,-6.243,"6ce5fd",2.27,5.18)

func _side_wall(g:Geo,side:float) -> void:
	g.box(0,-.163,0,15.931,.779,1.644,HULL)
	g.box(0,.269,.773,15.809,.191,.179,PUNCH,S)
	for k in 5:
		var x:=-6.33+k*3.166
		g.soft(x,.581,-.432,3.103,1.142,.81,DEEP,M)
		g.box(x,1.17,-.313,3.117,.082,1.071,LAGOON,S)
		g.soft(x,1.246,-.312,2.861,.082,.889,DEEP,M)
		for i in 11:
			g.box(x+(i-5)*.232,1.318,-.322,.103,.078,.674,STEEL,M,Vector3(0,9.,0))
		g.box(x,1.317,.121,2.865,.063,.057,LEMON,S)
		g.box(x,1.317,-.747,2.865,.063,.057,LAGOON,S)
		g.box(x,.809,.018,2.99,.523,.083,AQUA,V)
		g.box(x,.429,.283,3.106,.217,.267,STEEL,M)
		g.box(x,1.027,.221,.947,.094,.225,AQUA,L)
		# Side-fed hoses and pressure tanks.
		if k%2==0:
			g.tube(x,.731,.391,.759,1.204,.719,PEARL,S)
			g.hoop(x,.366,.391,.778,.114,.796,PUNCH,S)
			g.hoop(x,1.164,.391,.778,.114,.796,PUNCH,S)
			g.orb(x,1.31,.391,.762,.317,.717,PEARL,S)
			g.tube(x,1.531,.391,.161,.25,.162,TIDE,M)
			g.orb(x,1.677,.391,.243,.167,.237,LEMON)
			for s:float in [-1.,1.]:
				_tyre(g,x+s*.892,.664,.371,.841,.354)
		else:
			g.push(x,.318,.176,Vector3(0,-side*8.,0))
			_rotor(g,2.98,.439,2.22,0,true)
			g.pop()

func _foam(g:Geo,x:float,y:float,z:float,w:float,d:float,n:int,radius:float) -> void:
	for k in n:
		var a:=rng.randf()-.5
		var b:=rng.randf()-.5
		var r:=rng.randf_range(.42,1.28)*radius
		g.orb(x+a*w,y+radius*(.26-.41*absf(a)),z+b*d,r,r*.884,r,FOAM[k%4],V)

func _tyre(g:Geo,x:float,y:float,z:float,diameter:float,d:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3(diameter,diameter,d))
	g.tube(0,0,0,.979,.688,.979,RUBBER,0,FRONT)
	g.tube(0,0,.373,.636,.287,.636,STEEL,C,FRONT)
	g.tube(0,0,.51,.497,.123,.497,DEEP,M,FRONT)
	g.hoop(0,0,.312,.91,.329,.91,RUBBER,0,FRONT)
	for k in 5:
		var a:=TAU*k/5
		g.box(.165*cos(a),.165*sin(a),.628,.217,.056,.133,PEARL,M,Vector3(0,0,rad_to_deg(a)))
		g.tube(.406*cos(a+.428),.406*sin(a+.428),.497,.047,.083,.047,"395164",S,FRONT)
	g.tube(0,0,.684,.23,.171,.23,LEMON,S,FRONT)
	g.tube(0,0,.794,.094,.061,.094,STEEL,C,FRONT)
	g.pop()

func _rotor(g:Geo,h:float,r:float,speed:float,index:int,horizontal:=false) -> void:
	g.push(0,0,0,Vector3(0,0,90.) if horizontal else Vector3.ZERO)
	if horizontal:g.push(0,-h*.5,0)
	var spinny:=group(g,"Wash roller")
	spinny.tube(0,h*.5,0,r*1.69,h*.882,r*1.69,DEEP,0)
	for j in 9:
		var tint:String=[TIDE,AQUA,FINS,PEARL,LAGOON,AQUA,FINS,PEARL,TIDE][j]
		for i in 9:
			var a:=TAU*i/9+.093*j
			spinny.box(r*.79*cos(a),h*(.112+j*.094),r*.79*sin(a),r*.563,h*.107,r*.368,tint if i%3!=0 else "2c76b6",F,Vector3(0.,-rad_to_deg(a)+21.,3.1))
	for s:float in [-1.,1.]:
		var y:=h*(.5+s*.443)
		spinny.tube(0,y,0,r*1.719,h*.075,r*1.719,PUNCH,S)
		spinny.tube(0,y+s*h*.042,0,r*1.06,h*.028,r*1.06,STEEL,M)
		spinny.tube(0,y+s*h*.061,0,r*.563,h*.056,r*.563,LEMON,S)
	spinny.flush()
	spin(spinny,Vector3.UP,speed if index%2==0 else -speed)
	if horizontal:g.pop()
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	g.shade(0,.008,.014,w*1.343+.31,d*1.45+.351,.719)
	match index:
		0:
			g.soft(0,.23,0,w,.465,d,HULL,S)
			g.soft(0,.39,0,w-.104,.229,d-.049,LEMON,S)
			g.soft(0,.534,0,w-.205,.152,d-.229,TIDE,S)
			g.soft(0,.62,0,w-.39,.052,d-.37,AQUA,V)
			for k in 10:
				g.box((k-4.5)*.603,.275,d*.5,.262,.352,.061,DEEP,S,Vector3(0,0,-29.))
			_foam(g,0,.743,.054,6.09,1.833,68,.438)
			var statue:=group(g,"Spouting whale",Vector3(.494,1.393,-.041),Vector3(-29.,7.,0))
			_whale(statue)
			statue.flush()
			sway(statue,Vector3.BACK,2.18,2.053,0.,Vector3(0,.041,.0))
			motes(g,BUBBLE,Vector3(-.518,1.28,-.015),Vector3(5.01,.91,1.13),27,.091,.372,1.66)
			motes(g,SPRAY,Vector3(.356,2.444,-.383),Vector3(.076,.106,.155),15,.048,.139,.92)
			light(-2.191,3.083,2.172,"83f7ff",1.09,4.7)
		1:
			g.soft(0,.176,0,w,.35,d,HULL,S)
			g.box(0,.321,d*.482,w-.276,.086,.089,AQUA,L)
			g.soft(0,.374,0,w-.38,.075,d-.117,PEARL,S)
			g.push(0,.583,0)
			_rotor(g,w-.549,.305,-3.14,1,true)
			g.pop()
			for s:float in [-1.,1.]:
				g.soft(s*(w*.5-.226),.463,0,.306,.629,d*.829,PUNCH,S)
				g.tube(s*(w*.5-.226),.609,0,.313,.394,.311,LEMON,S,SIDE)
		2,3:
			# A full washer and a compact dryer at opposite ends of the arch.
			var unit_w:=(w-.66)*.5
			g.soft(0,.203,0,w,.414,d,DEEP,S)
			g.box(0,.393,d*.476,w-.132,.156,.182,PUNCH,S)
			g.box(0,1.217,-d*.373,w-.119,1.716,d*.2,LAGOON,S)
			for side:float in [-1.,1.]:
				var x:=side*unit_w*.786
				g.push(x,.417,.116)
				_rotor(g,2.137,unit_w*.424,2.453,index+int(side+1.)/2)
				g.pop()
				g.soft(side*(w*.5-.177),1.463,.092,.398,2.412,d*.811,PEARL,S)
				g.box(side*(w*.5-.185),1.542,d*.447,.211,1.609,.189,PUNCH,S)
				g.box(side*(w*.5-.185),1.543,d*.541,.091,1.46,.093,LEMON,L)
			g.soft(0,2.728,.086,w+.052,.389,d*.837,PEARL,S)
			g.soft(0,2.917,.018,w*.88,.127,d*.689,TIDE,S)
			for s:float in [-1.,1.]:
				var diameter:=minf(w*.357,d*.611)
				var x:=s*w*.218
				g.tube(x,2.997,0,diameter,.109,diameter,DEEP,M)
				g.hoop(x,3.079,0,diameter,.064,diameter,STEEL,M,Vector3.ZERO,true)
				var fan:=group(g,"Air intake",Vector3(x,3.073,0))
				for j in 6:
					var a:=j*TAU/6
					fan.orb(diameter*.244*cos(a),0,diameter*.244*sin(a),diameter*.386,.054,diameter*.127,STEEL,M,Vector3(16.,-rad_to_deg(a)+17.,0))
				fan.tube(0,.027,0,diameter*.243,.127,diameter*.243,PUNCH,S)
				fan.flush()
				spin(fan,Vector3.UP,s*5.237)
			for s in [-1.,1.]:
				g.box(s*w*.438,2.968,-.07,.175,.071,d*.593,PUNCH,S)
			g.soft(0,2.684,d*.461,w-.278,.256,.297,PUNCH,S)
			for i in 7:
				g.box((i-3)*w*.106,2.676,d*.51,w*.065,.104,.086,PEARL,A)
			_foam(g,0,.451,d*.387,w*.813,.449,21,.301)
			motes(g,BUBBLE,Vector3(0,.613,.731),Vector3(w*.781,.61,.396),16,.146,.356,1.972)
		4:
			# Three pressure cisterns in a long padded island.
			g.soft(0,.228,0,w,.457,d,HULL,S)
			for j in 3:
				var z:=(j-1)*d*.313
				g.tube(0,1.074,z,1.382,1.293,1.382,TIDE if j!=1 else PUNCH,S)
				for y in [.564,1.535]:g.tube(0,y,z,1.459,.157,1.459,STEEL,C)
				g.orb(0,1.693,z,1.394,.572,1.394,PEARL,S)
				g.tube(0,2.017,z,.373,.33,.372,LEMON,S)
				g.tube(0,2.211,z,.426,.132,.426,HULL,M)
				_valve(g,-.636,1.132,z,Vector3(-24.,-65.,0),.516)
			g.rod(Vector3(0,2.277,-d*.356),Vector3(0,2.277,d*.351),.177,PUNCH,S)
		5:
			g.soft(0,.302,0,w,.628,d,DEEP,S)
			g.soft(0,1.168,0,w*.724,1.175,d*.74,PUNCH,S)
			g.soft(0,1.681,0,w*.753,.174,d*.79,PEARL,S)
			g.push(0,1.841,.113,Vector3(-54.,19.,0))
			_valve(g,0,0,0,Vector3.ZERO,1.23)
			g.pop()
			for i in 6:
				g.hoop(.496,.919,-.73+.201*i,1.143,.189,1.143,RUBBER,0,FRONT)
			g.rod(Vector3(0,1.9,-.82),Vector3(0,2.485,-.82),.14,STEEL,C)
			g.orb(0,2.416,-.82,.316,.478,.316,LEMON,L)

func _whale(g:Geo) -> void:
	g.orb(.51,0,0,3.349,2.224,2.116,SKY,S)
	g.orb(-.765,-.139,-.032,2.374,1.49,1.338,FINS,S,Vector3(0,0,-3.))
	g.orb(.669,-.317,.389,2.779,1.58,1.618,PEARL,V)
	var tail:=group(g,"Fluke",Vector3(-1.444,-.117,0),Vector3(0,0,-21.))
	tail.orb(-.454,0,0,1.345,.736,.697,FINS,S)
	for i in [-1.,1.]:
		tail.orb(-1.087,i*.293,.031,.571,.967,.432,SKY,S,Vector3(0,0,34.*i))
		leaf(tail,-1.231,i*.401,.176,.291,.626,.161,AQUA,Vector3(0,0,i*39.),S)
	tail.flush()
	sway(tail,Vector3.BACK,9.34,3.513,1.22)
	for s:float in [-1.,1.]:
		var x:float=.735+s*.644
		g.orb(x,.162,.964,.419,.483,.23,HULL,S)
		g.orb(x-.045,.241,1.064,.107,.142,.066,CLOUD,L)
		g.orb(x+s*.214,-.103,.934,.324,.122,.114,"fa8d82",S)
		g.orb(x+s*.337,-.442,.728,.534,.974,.536,FINS,S,Vector3(0,0,41.*s))
		var o:=Vector3(.45,1.036,-.025)
		g.wire(PackedVector3Array([o,o+Vector3(s*.023,.817,0),o+Vector3(s*.82,.873,0),o+Vector3(s*.951,.422,.061)]),.102,POOL,V,11)
		g.orb(o.x+s*.956,o.y+.427,.053,.198,.243,.219,POOL,V)
	g.bend(Vector3(.743,-.061,1.176),Vector3(.326,0,0),Vector3(0,.188,0),PI,TAU,.076,HULL,S,14)
	g.hoop(.44,1.104,0,.369,.116,.391,FINS,S)
	for k in 3:g.orb(-.507+.191*k,.376-.142*k,.841,.155,.151,.153,AQUA,S)

func _valve(g:Geo,x:float,y:float,z:float,r:Vector3,w:float) -> void:
	g.push(x,y,z,r,Vector3.ONE*w)
	g.tube(0,0,0,.992,.182,.992,HULL,S,FRONT)
	g.tube(0,0,.097,.868,.101,.868,PEARL,V,FRONT)
	g.bend(Vector3(0,0,.175),Vector3(.335,0,0),Vector3(0,.335,0),0,PI,.068,TIDE,S,12)
	g.bend(Vector3(0,0,.178),Vector3(.335,0,0),Vector3(0,.335,0),0,.62,.069,PUNCH,S,6)
	var needle:=group(g,"Needle",Vector3(0,0,.194),Vector3(0,0,-32.))
	needle.box(0,.126,0,.037,.339,.043,PUNCH,S)
	needle.orb(0,0,.024,.124,.123,.066,DEEP)
	needle.flush()
	sway(needle,Vector3.BACK,18.,3.648,x*3.15)
	g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,HULL,PEARL,PUNCH,.624)
	for k in 4:
		var x:=(k-1.5)*w*.229
		var c:String=[PUNCH,AQUA,LEMON,TIDE][(index+k)%4]
		if k==0:
			for i in 3:goods.soft(x,.704+i*.142,0,w*.192,.128,d*.622,c if i%2==0 else PEARL,F,Vector3(0,i*5.,0))
		else:
			goods.soft(x,.955,0,w*.161,.614,d*.428,c,S)
			goods.soft(x,.94,0,w*.166,.266,d*.442,PEARL,V)
			goods.tube(x,1.307,0,.184,.177,.184,DEEP,S)
			goods.soft(x+.046,1.421,0,.276,.126,.167,PUNCH if k%2==0 else TIDE,S)
			goods.orb(x-.041,.965,d*.224,.133,.138,.059,c,S)


