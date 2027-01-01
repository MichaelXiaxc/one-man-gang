extends "res://expo_dim_sum.gd"
## A cutaway Cantonese tea hall. Both upper galleries open onto a lower
## dining room. The bridge and its movement belong to the live set pieces.
const LION := "c82c28"
const ORANGE := "e04626"
const GARNET := "8b1929"
const ROSE := "ee5c62"
const TURQUOISE := "168578"
const EMERALD := "0e504d"
const TRIM := "f4bd51"
const VERMILION := "a73326"
const LAMP := "ff8b35"
const BARK := "512023"
const VELVET := "68203a"
const BEAM := "894128"
const DAWN := "f4d29d"
const WALL := "d6af7f"
const IVORY := "fff1d8"
const CEILING := "3b3037"
var _eyes:Array=[]

func edge(g:Geo) -> void:
	_downstairs(g)
	_counter(g)
	_arcade(g)
	_portico(g)
	_canopy(g)
	light(-10.466,4.52,-4.012,"ffcca0",1.846,5.415)
	light(10.458,4.361,-4.041,"ffdfac",1.796,5.262)
	light(-7.133,2.417,.097,"ff9c58",1.837,4.752)
	light(11.633,3.672,2.729,"fff3c5",1.741,5.34)
	light(6.871,2.534,6.111,"ffc766",1.954,4.717)

func animate(t:float) -> void:
	super.animate(t)
	# Leather hinges close the painted eyes momentarily before each nod.
	for item in _eyes:
		var v:=fposmod(t+item[2],4.31)
		var blink:=1.-smoothstep(.013,.12,absf(v-.34))
		var pose:Transform3D=item[1]
		pose.basis=pose.basis*Basis.from_scale(Vector3(1.,1.-.936*blink,1.))
		item[0].transform=pose

func _downstairs(g:Geo) -> void:
	# Continuous gallery supports behind the cutaway. The floor is 3.72 m
	# below play; all dining furniture and lamps are below the span.
	for s in [-1.,1.]:
		g.box(s*5.141,-2.16,-.682,.376,3.553,17.562,BARK)
		g.box(s*4.947,-.327,.257,.181,.633,16.225,VERMILION)
		g.box(s*4.833,-.487,.286,.089,.087,16.246,TRIM,S)
		for z in [-7.312,-3.414,.688,4.201,7.835]:
			g.tube(s*4.712,-1.976,z,.529,3.49,.529,GARNET,S)
			for y in [-3.42,-.756]:
				g.tube(s*4.712,y,z,.649,.179,.631,BRASS,S)
			g.box(s*4.5,-.724,z,.84,.164,.738,BEAM)
	g.push(0,-3.703,2.172)
	g.shade(0,.02,.147,8.158,7.957,.97)
	g.tube(0,.434,0,1.719,.891,1.711,BARK,S)
	g.tube(0,.872,0,4.828,.227,4.828,BEAM,S)
	g.tube(0,.948,0,4.929,.106,4.919,BRASS,S)
	g.tube(0,1.031,0,4.812,.086,4.801,VELVET,F)
	g.hoop(0,1.077,0,4.49,.037,4.483,GARNET,S,Vector3.ZERO,true)
	for i in 8:
		var a:=TAU*i/8.+.211
		var dx:=cos(a)
		var dz:=sin(a)
		g.push(dx*3.102,.041,dz*3.046,Vector3(0.,-rad_to_deg(a)-90.,0))
		g.soft(0,.57,0,1.079,.167,1.014,BEAM)
		g.soft(0,.687,0,.948,.167,.893,GARNET,F)
		for s in [-1.,1.]:
			for t in [-1.,1.]:
				g.tube(.441*s,.283,t*.395,.122,.606,.118,BARK)
			g.rod(Vector3(.451*s,.668,-.383),Vector3(.493*s,1.266,-.486),.093,BEAM)
		g.soft(0,1.226,-.444,1.131,.189,.257,BEAM,S)
		g.box(0,1.306,-.437,.766,.057,.139,BRASS,S)
		g.pop()
		g.push(dx*1.892,1.082,dz*1.894,Vector3(0,-rad_to_deg(a)-90.,0))
		bowl(g,.632,.119,WHITE,P)
		g.push(.074,.116,-.058)
		bowl(g,.439,.278,PALE,V)
		g.pop()
		for s in [-1.,1.]:g.rod(Vector3(.5+s*.047,.07,-.511),Vector3(.411+s*.038,.086,.449),.042,STRAW,S)
		g.pop()
	var tray:=group(g,"Turntable",Vector3(0,1.117,0))
	tray.tube(0,.031,0,2.713,.091,2.713,EMERALD,S)
	tray.hoop(0,.105,0,2.685,.063,2.684,BRASS,S,Vector3.ZERO,true)
	for i in 5:
		var a:=i*TAU/5.
		tray.push(.841*cos(a),.114,.841*sin(a))
		steamer(tray,.769,i%4,i==1,i==4)
		tray.pop()
	tray.push(.0,.119,.0,Vector3(0,24.,0))
	teapot(tray,.712)
	tray.pop()
	spin(tray,Vector3.UP,.042)
	tray.flush()
	g.pop()
	for s in [-1.,1.]:
		for z in [-4.805,3.776]:
			_lantern(g,s*4.095,-1.231,z,.987)
			light(s*4.177,-1.263,z,"ff6e26",1.828,3.771)
	light(0,-.976,2.133,"ffbf76",1.448,4.671)

func _counter(g:Geo) -> void:
	g.box(0,-2.018,-9.878,10.281,3.741,1.813,BARK)
	g.box(0,-2.643,-7.256,9.988,2.172,1.966,"5b3025")
	g.box(0,-1.545,-7.256,9.968,.216,1.994,BEAM)
	g.box(0,-1.431,-7.286,9.869,.131,1.781,BAMBOO)
	g.box(0,-1.521,-6.232,9.944,.197,.092,BRASS,S)
	for i in 6:
		var x:float=(i-2.5)*1.554
		g.box(x,-2.678,-6.215,1.441,1.817,.111,EMERALD)
		g.box(x,-2.685,-6.147,1.178,1.484,.086,BARK)
		for s in [-1.,1.]:g.box(x,-2.777,-6.053,.127,1.337,.036,BRASS,S,Vector3(0,0,s*39))
		g.push(x,-1.354,-7.028)
		if i in [0,5]:
			tea_service(g,1.327)
		else:
			steamer(g,1.319,(i+1)%4,i in [1,4],i==3)
		g.pop()
	light(.096,-.133,-6.83,"ffb159",1.911,4.312)

func _lantern(g:Geo,x:float,y:float,z:float,size:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*size)
	g.tube(0,.784,0,.066,.552,.059,BAMBOO,S)
	g.orb(0,.016,0,1.009,1.078,1.013,"f52819",L)
	g.orb(0,.0,.051,.942,1.069,.942,"ff6322",L)
	for j in range(-3,4):
		var d:=sqrt(1.-pow(j*.24,2.))
		g.hoop(0,j*.128,0,d+.027,.034,d+.026,GARNET,S,Vector3.ZERO,true)
	for t in [-1.,1.]:
		g.tube(0,t*.528,0,.49,.111,.488,BRASS,S)
		g.tube(0,t*.452,0,.607,.062,.596,"ffb04b",S)
	g.cone(0,-.762,0,.19,.497,.191,"d33d22",S)
	g.tube(0,-.664,0,.133,.109,.129,GOLD,S)
	g.pop()

func _arcade(g:Geo) -> void:
	# Pearl River shopfront arches with fanlights and folding green shutters.
	g.box(0,.12,-9.136,29.52,1.951,2.935,"39313c")
	for s in [-1.,1.]:
		for i in 2:
			var x:float=s*(6.285+i*2.537)
			g.push(x,1.116,-7.821,Vector3(-23,0,0))
			g.box(0,0,0,2.54,2.409,.301,WALL)
			g.soft(0,-.48,.183,2.126,1.537,.129,EMERALD,S)
			g.tube(0,.14,.19,2.093,.086,2.09,EMERALD,S,FRONT)
			g.tube(0,.149,.271,1.819,.051,1.82,"ffbd62",L,FRONT)
			for j in range(7):
				var a:=j*PI/6.
				g.rod(Vector3(0,.142,.318),Vector3(.994*cos(a),.14+.957*sin(a),.316),.043,EMERALD,S)
			g.bend(Vector3(0,.147,.333),Vector3(.62,0,0),Vector3(0,.626,0),0,PI,.056,EMERALD,S,14)
			g.bend(Vector3(0,.135,.32),Vector3(1.004,0,0),Vector3(0,.997,0),0,PI,.163,DAWN,S,20)
			g.box(0,-.57,.32,1.9,1.37,.113,TURQUOISE,S)
			g.box(0,.104,.391,2.132,.109,.122,DAWN,S)
			for t in [-1.,1.]:
				for j in 6:
					g.box(t*.446,-.111-.189*j,.413,.727,.101,.153,EMERALD,S,Vector3(-22.,0.,0.))
				g.box(t*1.077,-.554,.409,.172,1.386,.26,DAWN,S)
				g.box(t*1.073,.066,.417,.346,.177,.308,IVORY,S)
			g.pop()
			g.box(x,2.538,-7.977,2.549,.284,.813,DAWN)
			g.box(x,2.707,-7.972,2.564,.118,.884,EMERALD,S)
			for j in 6:
				var u:float=x+(j-2.5)*.419
				g.box(u,2.768,-7.961,.211,.053,.739,TEAL,S)
				g.soft(u,2.798,-7.651,.108,.051,.287,TRIM,S)
			g.box(x,2.776,-7.511,2.542,.095,.102,BAMBOO,S)
			g.box(x,2.397,-7.547,2.559,.104,.079,BRASS,S)
		_lantern(g,s*7.643,1.141,-7.308,.666)
		g.box(s*11.575,1.194,-7.743,2.961,2.61,.637,VERMILION)
		g.box(s*11.611,2.545,-7.739,3.161,.168,.696,EMERALD,S)
		g.box(s*11.611,2.621,-7.381,3.216,.088,.169,TRIM,S)
		for i in 8:
			g.tube(s*(10.213+i*.383),1.38,-7.443,.183,2.497,.191,TRIM if i%3==0 else BARK,S)

func _portico(g:Geo) -> void:
	g.box(0,.375,-8.584,10.151,2.177,1.077,EMERALD)
	g.box(0,.451,-7.986,9.862,1.241,.16,BEAM)
	for j in range(-5,6):
		var x:=j*.844
		g.box(x,.684,-7.866,.653,.969,.152,"f59a42",L)
		for s in [-1.,1.]:
			g.box(x,.692,-7.762,.063,.771,.081,BEAM,S,Vector3(0,0,s*39.))
	for s in [-1.,1.]:
		var x:float=s*4.761
		g.tube(x,.038,-7.346,.442,4.937,.442,VERMILION,S)
		g.tube(x,1.934,-7.346,.584,.291,.582,BRASS,S)
		g.box(x,2.078,-7.351,.831,.325,.802,BEAM,S)
		_lantern(g,x*.874,1.067,-7.321,.771)
		g.rod(Vector3(s*3.794,2.148,-7.473),Vector3(s*4.711,1.064,-7.456),.169,BEAM,S)
	g.box(0,1.374,-7.864,9.478,.536,.432,VERMILION,S)
	g.box(0,1.663,-7.793,9.477,.103,.467,TRIM,S)
	# A tiled ridge sweeping upward at both ends.
	for i in range(-21,22):
		var x:=i*.247
		var rise:=.525*pow(absf(i/21.),4.)
		g.tube(x,1.992+rise,-8.153,.294,1.867,.293,TEAL if i%2 else EMERALD,S,Vector3(102,0,0))
		g.tube(x,1.798+rise,-7.242,.252,.111,.251,BRASS,S,FRONT)
	for s in [-1.,1.]:
		g.push(s*5.077,2.416,-7.65)
		g.cone(0,.3,0,.323,.917,.342,BRASS,S,Vector3(0,0,-s*33.))
		g.orb(s*.296,.727,0,.172,.211,.178,TRIM,S)
		g.pop()
	g.push(0,1.383,-7.243,Vector3(-36.,0,0))
	g.soft(0,0,.0,4.565,1.202,.23,TRIM,S)
	g.soft(0,0,.132,4.421,1.006,.122,EMERALD,S)
	for s in [-1.,1.]:
		for i in 3:
			g.soft(s*1.532,(i-1)*.151,.219,.776-i*.163,.058,.07,TRIM,S)
	for i in 9:
		var a:=PI*i/8.
		g.orb(.563*cos(a),.531*sin(a)-.294,.292,.981,.218,.134,TRIM if i%2==0 else BAMBOO,S,Vector3(0,0,i*22.5))
	g.tube(0,-.283,.437,.476,.093,.478,LION,S,FRONT)
	g.pop()

func _canopy(g:Geo) -> void:
	for s in [-1.,1.]:
		var x:float=13.736*s
		g.box(x,.171,.443,2.316,1.193,17.62,EMERALD)
		g.box(x,.831,.435,2.279,.137,17.624,BEAM)
		for j in 7:
			var z:float=-6.449+j*2.347
			g.push(x,.952,z)
			g.tube(0,.094,0,1.772,.18,1.762,BRASS,S)
			g.tube(0,.198,0,1.623,.146,1.623,BARK,S)
			g.push(0,.291,0)
			var slot:int=(j+2 if s<0. else j+5)%7
			match slot:
				0:
					g.push(0,0,0,Vector3(0.,s*27.,0.))
					tea_service(g,1.51)
					g.pop()
				1,5:
					_greenery(g)
				2:
					steamer(g,1.43,0,false,true)
					g.push(0,.511,.015)
					steamer(g,1.437,1,true)
					g.pop()
				3:
					steamer(g,1.429,2)
				4:
					g.push(.204,0.,-.133)
					stack(g,1.018,4,WHITE,P)
					g.pop()
					g.push(-.412,0.,.385)
					bowl(g,.478,.383,CELADON,V,true)
					g.pop()
				6:
					steamer(g,1.368,0,true)
			g.pop()
			g.pop()
		g.box(s*12.669,.171,.366,.178,.452,15.912,EMERALD,S)
		g.box(s*12.669,.423,.366,.207,.097,15.912,TRIM,S)
		for j in range(7):
			var z:float=j*2.35-5.307
			g.tube(s*12.912,1.092,z,.224,2.307,.226,VERMILION,S)
			g.tube(s*12.912,2.206,z,.347,.174,.345,GOLD,S)
			if j%2==0:_lantern(g,s*13.24,1.79,z,.608)
		var u:float=s*8.83
		g.box(u,-.139,9.24,7.751,.578,2.267,EMERALD)
		g.box(u,.062,8.235,7.791,.196,.291,VERMILION,S)
		g.box(u,.162,8.217,7.81,.068,.221,TRIM,S)
		for j in range(26):
			var dx:float=u-.148*25+j*.296
			g.tube(dx,.026,9.391,.278,1.932,.275,TURQUOISE if j%2 else EMERALD,S,FRONT)
		for dx in [-2.623,0.,2.623]:
			_lantern(g,u+dx,.476,9.493,.886)
	g.box(0,-.361,8.826,10.088,.611,1.227,BARK)
	for i in range(-6,7):
		var x:=i*.751
		g.push(x,.012,8.845,TOP)
		g.soft(.0,.0,.033,.693,.759,.098,VERMILION,S)
		g.soft(.0,.0,.108,.417,.417,.061,TRIM,S,Vector3(0,0,45.))
		g.soft(.0,.0,.164,.284,.284,.063,VELVET,S,Vector3(0,0,45.))
		g.tube(.0,.0,.227,.224,.081,.223,BRASS,S,FRONT)
		g.pop()
	for z in [8.362,9.296]:
		g.box(0,-.007,z,10.117,.137,.096,BRASS,S)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index<2:
		for s in [-1.,1.]:
			g.push(s*(w*.5-.14),0,0,Vector3(0,90,0))
			_rail(g,d-.271)
			g.pop()
	else:
		_pedestal(g,w,d,index==2)

func _rail(g:Geo,w:float) -> void:
	g.box(0,.099,0,w,.194,.259,BARK,S)
	g.box(0,.643,0,w,.143,.257,VERMILION,S)
	g.box(0,.744,0,w,.067,.202,TRIM,S)
	var n:=maxi(2,roundi(w/.887))
	for j in n:
		var x:float=(j+.5)*w/n-w*.5
		g.box(x,.388,.017,.064,.421,.084,TRIM,S)
		for s in [-1.,1.]:
			g.box(x+.256*s,.381,.015,.054,.467,.077,BEAM,S,Vector3(0,0,s*41.))
	for i in range(n+1):
		var x:float=-w*.5+w*i/n
		g.tube(x,.412,0,.169,.839,.177,VERMILION,S)
		g.orb(x,.837,0,.204,.193,.204,GOLD,S)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,BARK,BEAM,TRIM,.592)
	var n:=maxi(1,roundi(w/1.051))
	for j in n:
		var x:float=(j+.5)*w/n-w*.5
		var size:=minf(w/n*.928,d*.934)
		goods.push(x,.609,.0)
		if index==0 and j==0:
			tea_service(goods,size)
		else:
			steamer(goods,size,0,false,true)
			goods.push(0,size*.367,0)
			steamer(goods,size,(index*2+j)%4,j==0 or (index==2 and j==2))
			goods.pop()
		goods.pop()

func _pedestal(g:Geo,w:float,d:float,west:bool) -> void:
	var side:float=-1. if west else 1.
	var painted:=GARNET if west else EMERALD
	g.soft(0,.231,0,w,.462,d,BARK,S)
	g.soft(0,.469,0,w,.126,d,TRIM,S)
	g.soft(0,.587,0,w-.091,.151,d-.142,painted,F)
	for s in [-1.,1.]:
		g.box(0,.676,s*(d*.5-.216),w-.32,.058,.068,TRIM,S)
		g.box(s*(w*.5-.171),.676,.0,.068,.058,d-.424,TRIM,S)
	g.tube(0,.814,.126,2.628,.401,2.609,painted,S)
	g.tube(0,1.037,.128,2.489,.113,2.467,GOLD,S)
	g.tube(0,1.122,.135,2.392,.112,2.379,painted,F)
	for i in range(19):
		var a:=i*TAU/19.
		g.orb(1.301*cos(a),.854,.125+1.301*sin(a),.128,.129,.132,TRIM,S)
	g.push(0,1.751,.096,Vector3(-44.,-side*9.,side*5.8),Vector3.ONE*.888)
	var head:=group(g,"FoshanLion")
	sway(head,Vector3.BACK,3.958,1.526,side*1.66,Vector3(0,.061,-.026))
	_lion(head,west)
	head.flush()
	g.pop()

func _lion(g:Geo,west:bool) -> void:
	var head:=LION if west else TURQUOISE
	var cheek:=ORANGE if west else "38aa8f"
	var fur:=IVORY if west else "ffbb4d"
	var velvet:=GARNET if west else EMERALD
	var jewel:=TURQUOISE if west else ROSE
	# Foiled cheeks, broad painted ears, then the scalloped fur lining.
	g.orb(0,.05,0,2.867,2.257,1.669,velvet,S)
	g.orb(0,.211,.236,2.615,2.169,1.421,head,S)
	for s in [-1.,1.]:
		g.orb(s*1.247,.788,.074,.931,1.093,.392,fur,F,Vector3(0,0,-s*37.))
		g.orb(s*1.29,.83,.271,.663,.819,.287,velvet,S,Vector3(0,0,-s*36.))
		g.orb(s*1.34,.892,.373,.407,.527,.23,jewel,S,Vector3(0,0,-s*38.))
		for j in 6:
			var a:=j*.34-.927
			var dx:float=s*(.851+.547*cos(a))
			var dy:float=-.052+.942*sin(a)
			g.orb(dx,dy,.236,.469,.527,.493,fur,F)
			g.orb(dx*.948,dy-.036,.463,.181,.19,.188,TRIM,S)
		g.orb(s*1.107,-.171,.497,.653,1.197,.391,cheek,S,Vector3(0,0,s*-21))
		g.bend(Vector3(s*1.029,-.379,.718),Vector3(s*.217,0,0),Vector3(0,.218,0),-.597*PI,.877*PI,.092,TRIM,S,10)
		g.orb(s*1.017,-.37,.741,.174,.169,.144,jewel,S)
		# Painted eyes on elastic lids. Each inner eye is a complete assembly
		# with a pupil and double highlight, so it closes without a colour pop.
		g.orb(s*.602,.191,.711,1.185,1.131,.631,fur,F)
		g.tube(s*.611,.235,.944,1.024,.149,1.018,velvet,S,FRONT)
		g.tube(s*.611,.235,1.038,.939,.088,.939,TRIM,S,FRONT)
		g.tube(s*.611,.235,1.116,.84,.077,.843,INK,K,FRONT)
		var eye:=group(g,"Lid",Vector3(s*.611,.235,1.174))
		eye.orb(0,0,0,.751,.741,.163,IVORY,S)
		eye.orb(-s*.052,-.013,.084,.553,.572,.116,jewel,S)
		eye.orb(-s*.065,-.018,.139,.482,.49,.104,INK,K)
		eye.orb(-s*.073-.071,.089,.194,.168,.158,.063,MILK,L)
		eye.orb(-s*.06+.09,-.078,.192,.076,.075,.031,MILK,K)
		eye.flush()
		_eyes.append([eye.parent,eye.parent.transform,.0 if west else 1.97])
		g.bend(Vector3(s*.624,.265,1.082),Vector3(.527,0,0),Vector3(0,.515,0),.016,PI-.021,.161,velvet,S,11)
		for j in 6:
			var a:=.111*PI+j*.157*PI
			var dx:float=s*(.629+.52*cos(a))
			var dy:float=.406+.433*sin(a)
			g.orb(dx,dy,1.141,.292,.29,.231,fur,F)
		g.orb(s*.859,.88,.867,.619,.234,.251,head,S,Vector3(0,0,-s*31.))
		g.orb(s*.568,1.083,.673,.258,.26,.266,TRIM,S)
		g.orb(s*.519,1.266,.526,.154,.162,.165,jewel,S)
		g.orb(s*1.151,-.641,.457,.429,.371,.341,fur,F)
		g.orb(s*1.259,-.816,.264,.251,.303,.242,TRIM,S)
		g.tube(s*1.243,-1.043,.301,.171,.493,.176,head,F,Vector3(0,0,s*6.))
	# Forehead mirror, tassels and a curled horn ending in a red pompom.
	g.cone(0,1.359,.126,.531,.838,.471,TRIM,S,Vector3(-18.,0.,0))
	g.orb(0,1.684,.093,.349,.343,.346,LION,F)
	g.orb(0,1.156,.718,.74,.798,.48,velvet,S)
	g.tube(0,1.109,.988,.604,.17,.6,TRIM,S,FRONT)
	g.tube(0,1.109,1.063,.449,.116,.448,jewel,E,FRONT)
	g.soft(0,1.116,1.158,.231,.232,.076,IVORY,S,Vector3(0,0,45.))
	for s in [-1.,1.]:
		g.rod(Vector3(.146*s,1.277,.321),Vector3(.548*s,1.612,.316),.037,GOLD,S)
		g.orb(.551*s,1.614,.324,.242,.244,.252,LION,F)
	g.orb(0,-.687,.712,1.984,.971,.692,velvet,S)
	g.orb(0,-.754,.906,1.667,.766,.504,"310e24")
	for s in [-1.,1.]:
		g.orb(s*.413,-.468,1.071,1.106,.41,.273,head,S,Vector3(0,0,s*11.))
		g.orb(s*.282,-.214,1.104,.573,.439,.32,cheek,S)
		g.orb(s*.284,-.235,1.249,.237,.143,.066,"521923",S,Vector3(0,0,-s*23.))
		for j in 5:
			g.orb(s*(.109+j*.184),-.461+j*.041,1.204,.247,.207,.177,fur,F)
		for j in 3:
			g.soft(s*(.101+.217*j),-.652+.022*j,1.166,.199,.201,.137,IVORY,S)
	g.orb(0,-.186,1.208,.442,.361,.271,ROSE,S)
	g.orb(0,.037,1.124,.232,.233,.217,TRIM,S)
	var jaw:=group(g,"Chin",Vector3(.0,-.953,1.01))
	var phase:=.35 if west else 1.943
	sway(jaw,Vector3.RIGHT,8.,2.96,phase,Vector3(0,.067,0))
	jaw.orb(0,.0,.0,1.589,.487,.49,head,S)
	jaw.orb(0,.072,.146,1.436,.187,.193,TRIM,S)
	jaw.orb(0,.143,.096,.562,.168,.116,ROSE,S)
	for i in range(-4,5):
		var y:=.037*absf(i)
		jaw.orb(i*.157,y-.197,.094,.239,.24,.187,fur,F)
		jaw.soft(i*.142,y-.412,.033,.114,.483-y*.536,.109,fur,F,Vector3(3,0,i*2.57))
	jaw.flush()

func _greenery(g:Geo) -> void:
	# Sago palm in a porcelain planter. Broad leaves keep the side alcoves
	# distinct from the bamboo baskets that can actually be knocked down.
	g.turned("planter",BOWL,Vector3.ZERO,Vector3(1.24,.791,1.24),WHITE,P)
	g.tube(0,.702,0,1.049,.085,1.043,BARK)
	for j in 12:
		var a:=j*TAU/12.
		var v:=Vector3(cos(a),.357+.184*sin(j*2.77),sin(a))
		var tint:String=["1c5646","38835a","6ca86f","2a7458"][j%4]
		g.orb(.438*v.x,.873+v.y*.491,.438*v.z,1.021,.183,.427,tint,S,Vector3(0,-j*30.,20.+j%3*9.))
	g.orb(.0,1.193,.0,.36,.671,.367,"82a452",S)

