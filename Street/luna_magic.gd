extends "res://luna_set.gd"

## A touring magician's pocket theatre. Two white gloves float around
## the wand while the rabbit leans out from behind a pop-up book.
const CURTAIN:="782254"
const BOW:="ab1852"
const VELVET:="36152f"
const VIOLET:="483674"
const VARNISH:="3a2147"
const SATIN:="f05889"
const GILT:="e29644"
const PIP:="ca1940"
const EVENING:="281946"
const LAPIS:="35275a"
const CROWN:="df9c4e"
const LAVENDER:="9781d8"
const MIST:="e7dafa"
const TAILS:="20203c"
const CARD:="fff2cd"
const LIME:="59dbb0"
var _rabbit:Node3D
var _cards:Array=[]

func animate(t:float) -> void:
	super.animate(t)
	var phase:=fposmod(t+.397,4.441)
	var rise:=smoothstep(.311,1.019,phase)*(1.-smoothstep(3.326,3.881,phase))
	if _rabbit:
		_rabbit.position.y=.579+.917*rise+.058*rise*sin(4.131*t)
		_rabbit.rotation_degrees=Vector3(-127.+104.*rise,0.,17.22*sin(1.47*t))
	for frame in _cards:
		var a:float=frame[2]+t*1.453
		var pose:Transform3D=frame[1]
		pose.origin+=Vector3(.116*sin(a*1.441),.191*cos(a),.047*sin(a))
		pose.basis*=Basis(Vector3.BACK,.138*sin(a))
		frame[0].transform=pose

func edge(g:Geo) -> void:
	g.box(.0,.829,-9.578,26.149,2.821,2.119,EVENING,S)
	g.box(.0,.241,-7.663,26.215,.598,.432,GILT,S)
	g.box(.0,.437,-7.559,26.154,.38,.401,CURTAIN,S)
	for j in 73:
		var x:float=(j-36)*.359
		g.orb(x,.546,-7.316,.11,.127,.109,PEARL,A)
	for j in 8:
		var x:float=(j-3.5)*3.151
		var z:float=-8.984
		g.valance(x,2.243,z,3.191,1.727,.317,CURTAIN)
		g.valance(x,2.724,z+.138,3.194,.965,.431,BOW)
		if j!=4:
			g.box(x-1.575,1.939,z+.169,.124,2.341,.178,GILT,S)
			tassel(g,x-1.57,2.477,z+.214,.769,GOLD)
	g.push(.0,1.908,-7.867,Vector3(-11.,.0,.0),Vector3(1.,1.241,1.))
	g.tube(.0,.0,.0,2.511,.209,2.496,EVENING,S,FRONT)
	g.hoop(.0,0,.166,2.458,.094,2.457,GILT,S,FRONT,true)
	moon(g,Vector3(.0,.0,.247),2.19,Vector3.ZERO,"ffcf8d","342355",1.66)
	for s in [-1.,1.]:
		for j in 3:g.star((1.461+j*.453)*s,.142*sin(j+1.),.323,.326,.329,.076,FRUIT,L,Vector3(0,0,s*j*17.))
	g.pop()
	_wand(g)
	_book(g)
	for side:float in [-1.,1.]:
		g.push(side*9.544,.0,-7.981)
		for j in 3:
			var c:=group(g,"Flying card",Vector3((j-1)*.617,1.491-.176*absf(j-1),.071+.126*j),Vector3(-23.,0.,(1-j)*18.))
			_playing_card(c,.0,.0,.0,.845,posmod(j+(1 if side<0 else 0),4))
			c.flush()
			_cards.append([c.parent,c.parent.transform,j*.947+side*2.041])
		g.pop()
		g.push(side*13.617-.047,.0,.34,Vector3(.0,-side*90.,.0))
		_backstage(g,side)
		g.pop()
		light(side*10.336,1.466,-3.976,"ff6589" if side>0. else "70cfff",2.437,4.467)
	_apron(g)
	light(.0,1.778,-6.663,"ff9764",1.914,4.937)
	motes(g,DUST,Vector3(.0,3.122,-7.261),Vector3(23.834,1.147,.993),162,.018,.083,2.854)

func _wand(g:Geo) -> void:
	var wand:=group(g,"Wand",Vector3(-5.263,1.487,-7.957),Vector3(-31.,0.,19.))
	wand.tube(.0,.0,.0,.181,2.977,.186,TAILS,S,SIDE)
	for s in [-1.,1.]:
		wand.tube(s*1.453,.0,.0,.196,.432,.199,CARD,S,SIDE)
		wand.tube(s*1.219,.0,.0,.198,.073,.197,GILT,S,SIDE)
	wand.star(1.731,.17,.0,.613,.624,.134,FRUIT,L,Vector3(0,0,-7.))
	for i in 3:
		wand.star(1.58+.177*i,.581-.516*i,.0,.176,.176,.062,GOLD,A)
	wand.flush()
	sway(wand,Vector3.BACK,13.73,2.198,.181,Vector3(.081,.061,.0))
	for side:float in [-1.,1.]:
		var hand:=group(g,"White glove",Vector3(-5.442+1.183*side,1.203,-7.771),Vector3(-52.,0.,side*44.))
		hand.orb(0,.0,.0,.602,.497,.327,MIST,S)
		hand.tube(0,-.293,.0,.429,.207,.322,CARD,S)
		hand.tube(0,-.221,.0,.491,.077,.363,GILT,S)
		for j in 4:
			var x:float=(j-1.5)*.147
			hand.orb(x,.246-.077*absf(j-1.5),.031,.149,.407,.178,CARD,S,Vector3(0,0,-x*69.))
		hand.orb(.281*side,.0,.093,.241,.374,.223,CARD,S,Vector3(0,0,-side*43.))
		hand.flush()
		sway(hand,Vector3.BACK,17.94,2.193,1.017+side,Vector3(.0,.158,.0))

func _book(g:Geo) -> void:
	g.push(5.111,.0,-8.463)
	var rabbit:=group(g,"Rabbit",Vector3(.0,.0,.379),Vector3(-31.,.0,.0))
	for side:float in [-1.,1.]:
		rabbit.orb(side*.329,.661,.0,.354,1.091,.309,IVORY,S,Vector3(0.,0.,-side*13.))
		rabbit.orb(side*.328,.669,.089,.176,.871,.149,SATIN,S,Vector3(0.,0.,-side*13.))
	rabbit.orb(.0,.0,.0,1.431,1.151,1.001,IVORY,S)
	for side:float in [-1.,1.]:
		rabbit.orb(.302*side,.037,.437,.134,.196,.063,TAILS,S)
		rabbit.orb(.309*side,.083,.471,.041,.064,.034,CARD,L)
		rabbit.orb(.276*side,-.226,.379,.336,.111,.156,SATIN,S)
		rabbit.pennant(.168*side,-.512,.267,.304,.359,.153,BOW,S,Vector3(0,0,side*90.))
		for j in 2:
			rabbit.rod(Vector3(.391*side,-.17,.461),Vector3(.823*side,-.179+.137*j,.391),.021,GILT,M)
	rabbit.orb(.0,-.117,.507,.168,.111,.072,PIP,S)
	rabbit.orb(.0,-.508,.306,.226,.219,.137,GILT,S)
	rabbit.flush()
	_rabbit=rabbit.parent
	# The book stands forward of the moving figure, hiding the lower edge.
	g.push(.0,.967,.717,Vector3(-19.,.0,.0))
	for s in [-1.,1.]:
		g.push(.811*s,.0,.0,Vector3(.0,s*9.,s*8.))
		g.soft(.0,.0,.0,1.751,.972,.218,VIOLET,S)
		g.soft(.0,.047,.076,1.661,.843,.196,CARD,F)
		for j in 4:
			var length:=1.284 if j<3 else .984
			g.box(.0,.269-.145*j,.187,length,.051,.021,GILT,S)
		g.pop()
	g.box(.0,.018,.187,.108,.967,.148,CURTAIN,S)
	g.pop()
	g.pop()

func _playing_card(g:Geo,x:float,y:float,z:float,d:float,suit:int,r:=Vector3.ZERO) -> void:
	g.push(x,y,z,r,Vector3.ONE*d)
	g.soft(0,0,0,1.056,1.513,.081,CARD,S)
	var color:=PIP if suit%2 else INK
	for s in [-1.,1.]:
		g.box(s*.466,.0,.052,.023,1.38,.012,GILT,S)
		g.box(.0,s*.687,.052,.946,.021,.014,GILT,S)
		g.box(s*.347,-s*.561,.057,.124,.116,.014,color,S,Vector3(0,0,45.))
	match suit:
		0:
			g.tube(.0,-.19,.069,.084,.352,.071,color,S)
			g.orb(0,.189,.071,.367,.371,.047,color,S)
			for s in [-1.,1.]:g.orb(s*.166,-.024,.071,.366,.362,.044,color,S)
		1:
			g.box(.0,.0,.071,.472,.468,.042,color,S,Vector3(0,0,45.))
		2,3:
			var top:=suit==2
			g.push(.0,.0,.061,Vector3(0,0,180. if top else .0))
			g.pennant(.0,-.133,.0,.687,.399,.052,color,S)
			for s in [-1.,1.]:g.orb(s*.153,.108,.0,.389,.394,.056,color,S)
			g.pop()
			if top:g.pennant(.0,-.269,.065,.227,.283,.052,color,S,Vector3(.0,.0,180.))
	g.pop()

func _backstage(g:Geo,side:float) -> void:
	g.box(.0,.224,.0,15.823,1.242,1.943,VELVET,S)
	g.box(.0,.543,.883,15.743,.541,.144,CURTAIN,F)
	g.box(.0,.793,.868,15.731,.086,.18,GILT,S)
	for j in 9:
		var x:float=(j-4)*1.727
		g.push(x,.943,.174,TOP)
		g.box(.0,.0,.0,1.625,1.186,.161,LAPIS,S)
		if j%2:
			_playing_card(g,.0,.0,.143,.751,posmod((j-1)/2+int(side),4),Vector3(0,0,-74.))
		else:
			g.star(.0,.0,.159,.821,.827,.219,GILT,S,Vector3(0,0,side*11.))
			g.orb(.0,.0,.261,.231,.24,.131,SATIN,L)
		g.pop()
		g.tube(x+.87,.957,.0,.089,1.489,.093,GILT,S,FRONT)
		for s in [-1.,1.]:g.orb(x+.863,1.039,s*.738,.132,.132,.143,FRUIT,A)
		g.valance(x,1.119,.764,1.727,.857,.231,CURTAIN)

func _apron(g:Geo) -> void:
	g.box(.0,-.267,8.736,25.82,.772,1.216,VELVET,S)
	g.box(.0,.08,8.783,25.876,.153,1.071,BOW,F)
	for j in 13:
		var x:float=(j-6)*1.971
		g.box(x,.151,8.778,1.868,.219,.875,LAPIS,S)
		g.valance(x,.26,9.216,1.919,.464,.23,CURTAIN)
		for s in [-1.,1.]:
			g.box(x+s*.792,.311,8.776,.116,.111,.114,PEARL,A,Vector3(0,45.,0))
		if j%2:_playing_card(g,x,.292,8.77,.493,j%4,Vector3(-90.,-74.,.0))
		else:
			g.push(x,.383,8.761,TOP)
			g.star(.0,.0,.0,.67,.683,.137,GOLD,S)
			g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index<2:
		plinth(g,w,d,.529,VELVET,VIOLET,GILT)
		for z:float in [-.833,.834]:
			g.tube(.0,.681,z,1.382,.299,1.388,EVENING,S)
			for s in [-1.,1.]:g.box(s*.652,1.077,z,.181,.934,.182,GILT,S)
			var lamp:=group(g,"Footlight",Vector3(.0,1.389,z),Vector3(35.,.0,16. if index==0 else -16.))
			lamp.tube(0,0,0,1.216,1.107,1.216,VARNISH,S)
			lamp.tube(0,.482,0,1.274,.148,1.276,GILT,S)
			lamp.tube(.0,.562,.0,1.108,.101,1.106,TAILS,S)
			var hue:=SATIN if index==1 else "59d4ff"
			lamp.orb(.0,.576,.0,.923,.289,.926,hue,L)
			for k in 4:
				var a:float=k*PI*.5
				lamp.box(.546*cos(a),.714,.546*sin(a),.149,.384,.586,VARNISH,S,Vector3(0,-rad_to_deg(a),0))
			lamp.flush()
			sway(lamp,Vector3.BACK,12.8,1.027,index*2.44+z)
	else:
		plinth(g,w,d,.483,VARNISH,VIOLET,GILT)
		g.soft(.0,.979,.0,3.911,1.066,d-.298,CURTAIN,F)
		for s in [-1.,1.]:
			g.box(s*1.53,1.017,.0,.16,1.104,d-.213,GILT,S)
			g.box(0,1.053,s*(.5*d-.144),3.857,.141,.103,GILT,S)
		g.soft(.0,1.527,.0,3.807,.174,1.432,LAPIS,S)
		g.push(.0,1.692,.031,Vector3(-79.,0.,.0))
		for i in 3:
			_playing_card(g,(i-1)*.596,.0,.034*i,.747,i+1,Vector3(0,0,(1-i)*22.))
		g.pop()
		g.tube(.0,1.047,.846,.419,.179,.411,BRASS,M,FRONT)
		g.tube(.0,1.047,.931,.163,.072,.161,TAILS,S,FRONT)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,VARNISH,VIOLET,GILT,.663)
	for i in 3:
		var x:float=(i-1)*w*.311
		var c:=SATIN if index==1 else (LIME if i==1 else LAVENDER)
		goods.push(x,.653,.0)
		goods.tube(.0,.087,.0,.86,.147,.86,TAILS,S)
		goods.tube(.0,.172,.0,.746,.113,.748,GILT,S)
		goods.orb(.0,.539,.0,.827,.824,.815,c,V)
		goods.star(.0,.807,.27,.37,.37,.051,PEARL,L,FACE)
		goods.pop()
