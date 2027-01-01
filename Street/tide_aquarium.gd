extends "res://tide_set.gd"

## The brass aquarium. A moving school of fish winds around a gallery
## of riveted tanks. The two central wells are left to the hydraulics.
const GLASS_BACK=preload("res://tide_glass.gdshader")
const GREEN:="185448"
const PIPE:="6e3926"
const AQUA:="57ecdf"
const PEARL:="ffebc9"
const SQUID:="eb5135"
const COIN:="e3933b"
const OXIDE:="398074"
const CASE:="194454"
const FLASK:="42bda8"
const SUGAR:="fcb680"
const GREENERY:="69ba65"

func edge(g:Geo) -> void:
	g.box(-.028,1.101,-8.589,25.59,2.683,.624,CASE,S)
	card(g,GLASS_BACK,"Blue gallery",Vector3(-.051,1.377,-8.206),Vector3.ZERO,Vector2(25.354,2.633))
	for side:float in [-1.,1.]:
		g.push(side*13.714,0,.402,Vector3(0,-side*90.,0))
		g.box(0,.461,-.121,16.27,1.217,2.048,GRAPHITE)
		g.box(0,.899,-.314,16.267,.615,1.55,COPPER,S)
		g.box(0,1.131,.047,16.213,.191,.809,CASE,S)
		g.push(0,1.251,.073,Vector3(-54.,0.,0.))
		card(g,GLASS_BACK,"Side tank",Vector3.ZERO,Vector3.ZERO,Vector2(16.162,1.973))
		g.pop()
		for k in 10:
			var x:float=(k-4.5)*1.61
			g.soft(x,.675,.782,.153,1.344,.357,GOLD,S)
			g.rod(Vector3(x,.684,.852),Vector3(x,1.883,-.762),.124,COPPER,S)
			g.tube(x,1.902,-.848,.218,.207,.21,GOLD,S)
		g.rod(Vector3(-7.997,.644,.935),Vector3(7.997,.644,.935),.174,BRASS,S)
		g.rod(Vector3(-7.997,1.891,-.851),Vector3(7.997,1.891,-.851),.152,BRASS,S)
		g.rod(Vector3(-7.997,.432,.874),Vector3(7.997,.432,.874),.077,AQUA,L)
		for j in 5:
			var x:float=(j-2)*3.191
			g.tube(x,1.891,-.853,.27,.197,.273,CHAMPAGNE,S,SIDE)
			g.tube(x,.661,.938,.261,.183,.27,CHAMPAGNE,S,SIDE)
			g.orb(x,.537,1.043,.157,.158,.119,TURQUOISE,L)
		g.pop()
	g.box(.0,-.077,-7.858,25.626,.266,.873,PIPE,S)
	g.tube(.0,.079,-7.521,.073,25.715,.078,BRASS,S,SIDE)
	for k in 24:
		var u:float=(k-11.5)*1.049
		g.tube(u,.084,-7.798,.142,.043,.144,COIN,S)
	g.push(.0,.0,-.605)
	for i in 13:
		var x:float=(i-6)*2.101
		g.tube(x,1.36,-7.59,.147,2.74,.147,BRASS,S)
		g.tube(x,2.669,-7.586,.241,.256,.26,COPPER,S)
		g.tube(x,.196,-7.589,.271,.414,.258,GOLD,S)
		g.orb(x,2.827,-7.569,.28,.304,.258,TURQUOISE,L)
	for y in [.103,.374,2.612]:
		g.tube(0,y,-7.61,.162,25.58,.163,COPPER,S,SIDE)
		for k in 12:g.tube((k-5.5)*2.076,y,-7.61,.216,.123,.219,GOLD,S,SIDE)
	g.box(0,2.941,-8.067,25.69,.264,.797,GREEN,S)
	for k in 15:
		var x:float=(k-7)*1.683
		g.box(x,3.112,-8.114,1.643,.137,.743,PIPE,S)
		g.box(x,3.197,-8.211,1.433,.067,.139,COIN,S)
	# The captain leans out from the middle of the aquarium.
	var mascot:=group(g,"Octopus",Vector3(.184,1.653,-7.207),Vector3(-19.,0,0))
	mascot.parent.scale=Vector3(.945,.943,.672)
	_octopus(mascot)
	mascot.flush()
	sway(mascot,Vector3.BACK,3.27,1.543,.68,Vector3(0,.072,.0))
	g.pop()
	motes(g,BUBBLE,Vector3(-.14,1.046,-8.066),Vector3(17.781,1.061,.229),31,.048,.19,1.343)
	# A row of brass oval windows continues into the cutaway below the van.
	g.box(-.027,-.559,8.627,25.79,1.236,1.08,GREEN)
	g.box(-.025,.091,8.629,25.824,.168,1.129,CASE,S)
	for j in 14:
		var x:float=(j-6.5)*1.811
		g.box(x,.191,8.571,1.76,.107,.781,OXIDE,S)
		portal(g,x,.239,8.743,.883,COPPER,TURQUOISE,Vector3(-53.,0,0))
		g.box(x+.841,.234,8.619,.089,.172,1.079,GOLD,S)
	g.tube(0,.268,8.149,.118,25.788,.122,BRASS,S,SIDE)
	g.tube(0,-.131,9.207,.244,25.794,.249,COPPER,S,SIDE)
	for side:float in [-1.,1.]:
		var x:=side*13.212
		for j in 2:
			var u:=x+side*.376*j
			g.tube(u,.963,-7.885,.338,2.934,.335,COPPER,S)
			g.bend(Vector3(u,2.412,-7.297),Vector3(0,0,.589),Vector3(0,.641,0),0.,PI,.338,COIN,S,12)
			g.tube(u,2.064,-6.706,.335,.721,.339,COPPER,S)
			for k in 4:g.tube(u,.526+k*.559,-7.885,.424,.141,.418,GOLD,S)
		g.soft(x,1.811,-7.213,1.429,.424,1.754,GREEN,S)
		g.soft(x,1.873,-7.211,1.474,.104,1.782,GOLD,S)
		light(side*10.173,3.668,-4.391,"ffbc68",1.918,4.763)
		for j in 3:
			var u:=side*(2.75+j*3.59)
			g.push(u,.207,8.846,Vector3(-51.,0,0))
			gear(g,0,0,.061,1.221,15,COIN)
			g.pop()
	light(.886,3.114,-5.757,"ffbd76",1.38,3.394)
	light(8.226,3.785,7.332,"ffc972",1.987,4.131)
	light(-5.62,2.271,-6.49,"43eabc",1.986,4.112)
	light(4.31,2.651,-6.291,"45e9fc",2.193,4.73)

func _octopus(g:Geo) -> void:
	g.orb(0,.194,0,2.176,1.858,1.27,SQUID,S)
	g.orb(0,-.203,.144,1.616,1.089,1.346,"f47a4d",S)
	g.orb(-.362,.764,.342,.28,.131,.171,SUGAR)
	g.orb(-.612,.574,.431,.146,.107,.113,SUGAR)
	for side:float in [-1.,1.]:
		for i in 4:
			var x:float=side*(.386+.14*i)
			var arm:=group(g,"Tentacle",Vector3(x,-.411+.223*i,-.016))
			var dy:float=[-.674,-.858,-.262,.483][i]
			var end:=Vector3(side*(.201+.437*i),dy,.036)
			var p:=PackedVector3Array([Vector3.ZERO,Vector3(side*.591,-.961+.182*i,.253),end+Vector3(side*.334,-.277+.24*i,0),end])
			if i==3:p[1]=Vector3(side*.672,.353,.099)
			taper(arm,"octopus"+str(i)+str(side),p,.212,.061,SQUID,S,15)
			for k in 6:
				var f:=.206+k*.129
				var u:=p[0].bezier_interpolate(p[1],p[2],p[3],f)
				var d:=.126-.064*f
				arm.orb(u.x,u.y,u.z+.188-.124*f,d,d,d*.69,SUGAR,V)
			arm.orb(end.x,end.y,end.z,.131,.132,.127,SQUID,S)
			arm.flush()
			sway(arm,Vector3.BACK,5.37+float(i)*2.473,1.817+i*.171,side*2.+i*1.371)
		g.orb(side*.396,.071,.632,.467,.511,.227,PEARL,S)
		g.orb(side*.376,.06,.731,.251,.304,.129,EBONY,S)
		g.orb(side*.348,.119,.792,.078,.078,.063,COTTON,L)
		g.orb(side*.632,-.171,.603,.229,.08,.093,"dd352e")
	g.tube(0,-.218,.882,.279,.153,.285,"561831",S,FRONT)
	g.hoop(0,-.218,.904,.339,.131,.343,SQUID,S,FRONT)
	g.push(.371,.939,-.017,Vector3(0,0,-19.))
	g.tube(0,0,0,.962,.169,.833,EBONY,S)
	g.soft(0,.157,0,.838,.236,.682,PEARL,S)
	g.tube(0,.319,0,.932,.118,.795,IVORY,S)
	g.star(0,.163,.354,.151,.166,.057,GOLD,S)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	plinth(g,w,d,.514,GREEN,CASE,GOLD)
	match index:
		0,1:
			var side:float=1. if index==0 else -1.
			g.soft(0,1.397,-.616,w-.29,1.714,d*.492,GREEN,S)
			g.tube(0,1.141,-.081,1.748,1.237,1.791,OXIDE,S)
			for y in [.632,1.596]:g.hoop(0,y,-.081,1.836,.137,1.886,COIN,S,Vector3.ZERO,true)
			for s:float in [-1.,1.]:
				var x:float=s*(w*.5-.259)
				g.tube(x,1.709,-.278,.282,2.489,.281,COPPER,S)
				g.bend(Vector3(x,2.946,.081),Vector3(0,0,.361),Vector3(0,.371,0),0.,PI,.286,COPPER,S,11)
				g.tube(x,2.636,.438,.297,.664,.302,COIN,S)
				for y in [.71,1.334,2.452,2.826]:
					var z:float=.439 if y>2.1 else -.276
					g.tube(x,y,z,.363,.103,.365,CHAMPAGNE,S)
				g.box(x,1.631,.34,.192,1.723,.211,GREEN,S)
				g.tube(x,1.579,.496,.111,1.319,.115,AQUA,L)
			g.push(0,2.396,.294,Vector3(-32.,0,0))
			if index==0:_dial(g,1.936)
			else:
				portal(g,0,0,0,1.937,COPPER,CASE)
				var gears:=group(g,"Pump wheel",Vector3(0,0,.571))
				gear(gears,0,0,0,1.344,16,COIN)
				gears.flush()
				spin(gears,Vector3.BACK,-.987)
			g.pop()
			g.push(0,.976,.978,Vector3(-28.,0,0))
			g.tube(0,0,0,.398,.561,.398,COPPER,S,FRONT)
			var tap:=group(g,"Valve handwheel",Vector3(0,0,.283))
			wheel(tap,0,0,0,.968,VERMILION)
			tap.flush()
			sway(tap,Vector3.BACK,12.972,1.73,side)
			g.pop()
			g.steam(side*.879,2.937,-.181,.694,1.211)
		2:
			_submersible(g,w)
		3:
			for i in 3:
				var x:float=(i-1)*w*.304
				g.tube(x,1.063,0,.667,1.09,.662,OXIDE,S)
				g.tube(x,1.622,0,.721,.186,.726,COPPER,S)
				g.tube(x,1.786,0,.232,.217,.237,GOLD,S)
				g.orb(x,1.944,0,.334,.388,.338,CHAMPAGNE if i==1 else AQUA,L)
				for j in 3:g.box(x+.087*(j-1),1.056,.291,.041,.783,.105,CHAMPAGNE,S)
			g.rod(Vector3(-.936,.674,.173),Vector3(.933,.674,.167),.142,BRASS,S)

func _dial(g:Geo,d:float) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*d)
	g.tube(0,0,0,.975,.239,.977,PIPE,S,FRONT)
	g.tube(0,0,.127,.902,.062,.903,PEARL,S,FRONT)
	g.hoop(0,0,.157,.983,.104,.983,COIN,S,FRONT,true)
	for k in 17:
		var a:=PI*(1.177-k*.085)
		var c:=VERMILION if k>12 else CASE
		g.box(.36*cos(a),.36*sin(a),.175,.081 if k%4==0 else .051,.026,.027,c,S,Vector3(0,0,rad_to_deg(a)))
	g.bend(Vector3(0,0,.168),Vector3(.416,0,0),Vector3(0,.416,0),-.513,.527,.037,VERMILION,S,8)
	var hand:=group(g,"Manometer",Vector3(0,0,.205),Vector3(0,0,-21.))
	hand.box(0,.106,0,.027,.417,.022,VERMILION,S)
	hand.orb(0,0,.019,.101,.104,.063,CASE,S)
	hand.flush()
	sway(hand,Vector3.BACK,11.6,2.5)
	g.pop()

func _submersible(g:Geo,w:float) -> void:
	g.push(-.136,1.433,.024,Vector3(-32.,0,0))
	g.orb(.537,.002,0,w*.783,1.698,1.674,AMBER,S)
	g.orb(-1.561,-.003,.0,2.573,1.246,1.206,COIN,S)
	g.orb(2.627,0,0,.991,1.337,1.308,PIPE,S)
	for k in 4:
		var x:float=-1.363+k*1.053
		portal(g,x,0,.734-.092*absf(k-2.),.773,PIPE,FLASK)
	for s in [-1.,1.]:
		g.orb(1.974,s*.509,.392,.68,.191,.227,PIPE,S,Vector3(0,0,-s*21.))
		g.orb(-2.214,.369*s,.0,.566,.748,.169,VERMILION,S,Vector3(0,0,s*24.))
	g.tube(-.694,.834,0,.823,.492,.841,COPPER,S)
	g.tube(-.701,1.071,0,.883,.131,.883,AMBER,S)
	g.tube(-.764,1.318,0,.185,.474,.189,CASE,S)
	g.tube(-.612,1.501,0,.216,.471,.218,CASE,S,SIDE)
	g.orb(-.371,1.51,0,.193,.233,.212,AQUA,L)
	g.tube(-2.833,0,0,.241,.567,.252,BRASS,M,SIDE)
	var prop:=group(g,"Screw",Vector3(-3.119,0,0),Vector3(0,-26.,0))
	for j in 3:
		var a:=TAU*j/3.
		prop.orb(0,.396*cos(a),.396*sin(a),.231,.632,.297,GOLD,S,Vector3(rad_to_deg(a),17.,0))
	prop.orb(0,0,0,.318,.309,.311,PIPE,S)
	prop.flush()
	spin(prop,Vector3.RIGHT,3.896)
	g.pop()
	motes(g,BUBBLE,Vector3(2.209,1.187,0),Vector3(1.227,.147,.594),12,.089,.223,1.616)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,GREEN,OXIDE,COIN,.583)
	var n:=maxi(2,roundi(w/1.09))
	for k in n:
		var x:float=(k+.5)*w/n-w*.5
		var span:=minf(w/n,d)*.79
		var tint:String=[CORAL,AQUA,CHAMPAGNE,"f7a8ea"][(k+index)%4]
		goods.tube(x,.699,0,span+.052,.184,span+.052,COPPER,S)
		goods.orb(x,1.119,0,span,.819,span,"63dedd8f",G)
		goods.hoop(x,1.439,0,span*.724,.076,span*.734,COIN,S)
		goods.tube(x,1.508,0,span*.438,.091,span*.439,CASE,S)
		goods.orb(x,1.581,0,.127,.121,.132,tint,L)
		goods.orb(x,1.096,0,span*.6,.446,span*.591,tint,V)
		for s in [-1.,1.]:
			goods.orb(x+.107*s,1.157,.181,.074,.077,.062,INK,S)
			goods.rod(Vector3(x+.119*s,.948,.086),Vector3(x+.184*s,.785,.063),.047,tint,S)


