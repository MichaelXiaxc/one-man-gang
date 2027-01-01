extends "res://tide_set.gd"

## A summer postal wharf. Airmail envelopes and packages ride the
## rollers in the southeast kiosk. The playable duck boat is independent.
const MARINE:="165373"
const AQUA:="23adb1"
const BALTIC:="137b8e"
const YOLK:="ffbd27"
const BREEZE:="76d7df"
const CRIMSON:="e63b32"
const VANILLA:="fff3c8"
const BOX:="d7984e"
const TAPE:="ffe2a2"
const GRASS:="49a85c"
const RIBBON:="ce7038"
const INKBLUE:="133351"
var _parcels:Array=[]

func animate(t:float) -> void:
	super.animate(t)
	for item in _parcels:
		var u:=fposmod(t*.201+float(item[1])*.25,1.)
		var scale0:=clampf(minf(u,1.-u)*13.3,.012,1.)
		var pose:Transform3D=item[2]
		pose.origin.x+=3.943*(.5-u)
		pose.basis=pose.basis.scaled(Vector3.ONE*scale0)
		item[0].transform=pose

func edge(g:Geo) -> void:
	# A low arch leaves the mail chute visible over the north quay.
	g.box(0,-.163,-8.481,25.812,.734,2.048,MARINE)
	g.box(0,.259,-8.515,25.801,.249,2.063,BOX)
	g.box(0,.441,-7.631,25.836,.141,.193,IVORY)
	g.push(.0,.0,-.768)
	for k in 11:
		var x:float=(k-5)*2.279
		g.soft(x,1.183,-8.056,2.241,1.707,.721,AQUA,S)
		g.soft(x,1.236,-7.742,2.093,1.497,.24,MARINE,S)
		for j in 3:
			var u:float=x+(j-1)*.593
			g.soft(u,1.291,-7.617,.542,1.273,.119,BREEZE,V)
			g.box(u,1.397,-7.541,.559,.056,.077,IVORY)
			g.box(u,1.777,-7.544,.557,.032,.081,"c8fbff",L)
		g.box(x,2.118,-8.035,2.244,.246,1.162,YOLK,S)
		g.box(x,2.297,-7.596,2.273,.157,.343,CRIMSON,S)
		g.box(x,2.384,-8.139,2.198,.084,.614,IVORY,S)
		g.box(x,2.482,-8.441,2.189,.141,.122,MARINE,S)
	g.pop()
	for side:float in [-1.,1.]:
		# The eastern cable landing crosses the window bay at x = 6.
		g.push(-6.339 if side<0. else 1.367,1.714,-8.223,Vector3(-15.,0,0),Vector3(1.,1.166,.691))
		g.soft(0,0,.047,5.117,1.721,.281,INKBLUE,S)
		g.soft(0,0,.196,4.908,1.527,.189,IVORY,S)
		g.soft(0,0,.321,4.743,1.371,.096,MARINE,S)
		for s in [-1.,1.]:
			for i in 3:
				g.soft(s*(1.645-i*.084),.219*(i-1),.416,1.041+.081*i,.083,.057,BREEZE,L)
		if side<0.:
			var mascot:=group(g,"Postmaster",Vector3(0.,-.2,.391))
			_postmaster(mascot)
			mascot.flush()
			sway(mascot,Vector3.BACK,5.61,1.874,1.07)
		else:_clock(g)
		g.pop()
		_side(g,side)
		_light_post(g,side*12.771,-2.811)
		_light_post(g,side*12.771,2.177)
	_front(g)
	for s in [-1.,1.]:
		light(s*9.31,2.761,-5.897,"ffdd8a",1.826,4.273)
		light(s*9.791,1.948,2.569,"4dd8ef",1.226,3.781)

func _postmaster(g:Geo) -> void:
	g.orb(0,0,0,1.923,1.617,1.198,YOLK,S)
	g.orb(0,-.191,.112,1.706,1.253,1.13,"ffce4d",S)
	for side in [-1.,1.]:
		g.orb(side*.359,.032,.569,.154,.209,.088,INKBLUE,S)
		g.orb(side*.345,.072,.615,.046,.061,.029,COTTON,L)
		g.orb(side*.584,-.16,.502,.191,.084,.09,"ee7449",S)
	g.orb(0,-.161,.697,.664,.195,.493,"fc6d22",S)
	g.orb(0,-.27,.706,.528,.114,.351,"e74a1f",S)
	g.push(0,.656,.022,Vector3(0,0,-11.))
	g.tube(0,.021,0,1.37,.241,1.197,MARINE,S)
	g.orb(0,.197,-.016,1.713,.41,1.442,BALTIC,S)
	g.orb(0,-.079,.633,1.176,.107,.541,INKBLUE,S)
	g.tube(0,.038,.01,1.414,.093,1.237,IVORY,S)
	_envelope(g,0,.101,.68,.467,Vector3.ZERO)
	g.pop()
	for side in [-1.,1.]:
		for j in 3:
			leaf(g,side*(.941+.104*j),.0+j*.191,.094,.239,.711,.131,IVORY,Vector3(0.,0.,-side*(87.-8.*j)),S)

func _clock(g:Geo) -> void:
	g.tube(0,0,.475,2.083,.307,2.087,CRIMSON,S,FRONT)
	g.tube(0,0,.659,1.94,.157,1.938,IVORY,S,FRONT)
	g.hoop(0,0,.732,1.961,.094,1.962,YOLK,S,FRONT,true)
	for k in 12:
		var a:float=TAU*k/12
		g.box(.759*cos(a),.759*sin(a),.81,.126 if k%3==0 else .077,.047,.044,MARINE,S,Vector3(0,0,rad_to_deg(a)))
	g.box(.159,.098,.846,.532,.079,.072,INKBLUE,S,Vector3(0,0,32.))
	var hand:=group(g,"Minute hand",Vector3(0,0,.909))
	hand.soft(0,.254,0,.073,.859,.042,CRIMSON,S)
	hand.tube(0,0,.069,.163,.094,.169,YOLK,S,FRONT)
	hand.flush()
	spin(hand,Vector3.BACK,-.271)

func _side(g:Geo,side:float) -> void:
	g.push(side*13.373,-.029,.381,Vector3(0,-side*90.,0))
	g.box(0,.029,.323,15.859,.268,.65,BOX,S)
	g.box(0,.172,.417,15.951,.122,.229,MARINE,S)
	for k in 8:
		var x:float=(k-3.5)*1.966
		g.box(x,.156,.627,1.927,.087,.251,IVORY,S)
		g.tube(x,.268,.249,.226,.934,.237,TIMBER)
		for j in 4:g.tube(x,.142+.142*j,.253,.241,.138,.239,CRIMSON if j%2==0 else VANILLA,S)
		g.orb(x,.739,.249,.243,.171,.239,BOX,S)
		if k%3==1:
			g.push(x,.585,.236,Vector3(-63.,0.,0.))
			_lifebelt(g,.817)
			g.pop()
		if k<7:g.bend(Vector3(x+.983,.559,.247),Vector3(.984,0,0),Vector3(0,.161,0),PI,TAU,.045,TAPE,S,14)
		if k in [0,3,6]:
			g.tube(x,-.054,-.407,1.596,.404,1.427,TIMBER)
			g.tube(x,.141,-.407,1.584,.144,1.417,BOX)
			g.hoop(x,.079,-.407,1.616,.078,1.461,TAPE,0,Vector3.ZERO,true)
			_palm(g,x,.214,-.472,.926+.093*k)
	g.pop()

func _palm(g:Geo,x:float,y:float,z:float,h:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*h)
	pot(g,0.,0.,0.,.762,.627,CRIMSON,VANILLA)
	g.rod(Vector3(0,.452,0),Vector3(.063,1.346,0),.127,TIMBER,0)
	for j in 4:g.tube(.016*j,.671+.179*j,0,.15,.073,.151,BOX)
	var canopy:=group(g,"Island palm",Vector3(.063,1.371,0))
	for j in 8:
		var a:float=TAU*j/8
		canopy.push(0.,0.,0.,Vector3(0.,rad_to_deg(a),0.))
		leaf(canopy,0,.014,.449,.396,1.137,.212,GRASS if j%2==0 else "7bbe4c",Vector3(94.+9.*cos(2.321*j),0,0))
		canopy.pop()
	canopy.orb(0,.105,0,.372,.309,.368,FERN)
	canopy.flush()
	sway(canopy,Vector3.RIGHT,5.7,1.981,h*3.1)
	g.pop()

func _light_post(g:Geo,x:float,z:float) -> void:
	g.tube(x,.717,z,.091,1.523,.089,MARINE,S)
	g.tube(x,.151,z,.222,.449,.217,YOLK,S)
	g.tube(x,1.479,z,.308,.144,.309,MARINE,S)
	g.orb(x,1.671,z,.383,.408,.386,VANILLA,L)
	g.cone(x,1.914,z,.497,.213,.488,BALTIC,S)
	g.orb(x,2.074,z,.118,.132,.113,CRIMSON,L)

func _lifebelt(g:Geo,d:float) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*d)
	g.hoop(0,0,0,1.,.213,1.,CORAL,S,FRONT)
	for k in 4:
		var a:float=TAU*k/4.+.272
		g.soft(.433*cos(a),.433*sin(a),0,.151,.171,.231,IVORY,S,Vector3(0,0,rad_to_deg(a)))
	g.pop()

func _front(g:Geo) -> void:
	g.box(-.052,-.046,8.612,25.712,.437,1.018,BALTIC)
	g.box(-.052,.174,8.618,25.721,.126,1.037,YOLK,S)
	g.box(-.052,.253,8.178,25.716,.119,.134,IVORY,S)
	for j in 17:
		var x:float=(j-8)*1.494
		g.box(x,.209,8.674,1.446,.169,.741,BOX)
		g.tube(x+.738,.251,8.613,.148,.743,.159,MARINE,S)
		g.tube(x+.738,.551,8.613,.173,.103,.176,CRIMSON,S)
		if j%3==0:
			g.push(x,.454,8.751,Vector3(-67.,0,0))
			_lifebelt(g,.824)
			g.pop()
		elif j%3==1:
			_envelope(g,x,.313,8.677,.896,Vector3(-90.,9.,0.))
		else:
			g.box(x,.323,8.492,1.181,.073,.103,IVORY,S)
			g.box(x,.323,8.852,1.181,.073,.101,CRIMSON,S)
	for k in 8:
		var x:float=(k-3.5)*2.986
		g.tube(x,.147,9.214,.29,.648,.298,TIMBER)
		g.orb(x,.459,9.214,.307,.103,.313,MAPLE)

func _envelope(g:Geo,x:float,y:float,z:float,d:float,r:Vector3) -> void:
	g.push(x,y,z,r,Vector3.ONE*d)
	g.soft(0,0,0,1.,.646,.076,IVORY,S)
	for s in [-1.,1.]:
		g.rod(Vector3(s*.436,.246,.051),Vector3(.0,-.064,.051),.038,MARINE,S)
		g.rod(Vector3(s*.423,-.279,.049),Vector3(s*.137,.013,.049),.031,STEEL,S)
		g.box(s*.462,.006,.052,.046,.331,.031,CRIMSON,S)
	g.tube(.0,-.054,.073,.151,.048,.151,CRIMSON,S,FRONT)
	g.pop()

func _parcel(g:Geo,x:float,y:float,z:float,w:float,d:float,index:int) -> void:
	var color:String=[BOX,"e7b077",BALTIC,CRIMSON][index%4]
	g.push(x,y,z,Vector3.ZERO,Vector3(w,w,d))
	g.soft(0,.297,0,.969,.586,.977,color)
	g.box(0,.301,0,.137,.604,.996,TAPE)
	g.box(0,.295,0,.99,.607,.117,TAPE)
	_envelope(g,.223,.619,.164,.317,Vector3(-90.,-14.,0))
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	plinth(g,w,d,.44,MARINE,BALTIC,IVORY)
	if index==2:_sorter(g,w,d)
	else:
		var side:=1. if index==0 else -1.
		g.push(0,.441,0,Vector3(-2.,side*5.,0.))
		g.soft(0,1.213,.0,w-.379,2.246,d*.709,CRIMSON,S)
		g.soft(0,.202,0,w-.211,.317,d*.814,MARINE,S)
		g.soft(0,1.702,.024,w-.271,.127,d*.743,YOLK,S)
		g.tube(0,2.254,.021,w-.361,d*.71,1.173,CRIMSON,S,FRONT)
		g.box(0,1.851,d*.387,1.376,.239,.237,MARINE,S)
		g.box(0,1.862,d*.421,1.218,.103,.156,EBONY)
		g.soft(0,1.953,d*.385,1.562,.134,.347,IVORY,S)
		_envelope(g,.0,1.097,d*.367,.947,Vector3(-13.,0,0))
		for j in 3:
			g.orb((j-1)*.161,.517,d*.371,.09,.092,.072,YOLK,S)
		var lever:=group(g,"Mail flag",Vector3(-side*.885,2.17,.254))
		lever.rod(Vector3.ZERO,Vector3(-side*.227,.963,-.074),.057,MARINE,M)
		lever.soft(-side*.396,.921,-.037,.393,.287,.075,YOLK,S)
		lever.tube(0,0,0,.283,.158,.278,IVORY,S,SIDE)
		lever.flush()
		sway(lever,Vector3.RIGHT,28.1,1.537,side)
		for j in 6:g.box(0,2.843,(j-2.5)*.306,.419,.032,.217,YOLK if j%2==0 else IVORY,S)
		g.pop()

func _sorter(g:Geo,w:float,d:float) -> void:
	g.soft(0,.789,0,w-.165,.761,d-.128,CRIMSON,S)
	g.soft(0,1.189,0,w-.234,.161,d-.173,MARINE,S)
	for i in 19:
		var x:float=(i-9)*.241
		g.tube(x,1.269,0,.211,d-.341,.21,STEEL,M,FRONT)
	for side in [-1.,1.]:
		g.push(side*2.313,1.186,0)
		for j in [-1.,1.]:
			g.soft(0,.572,j*.662,.521,1.381,.249,BALTIC,S)
			g.box(0,.681,j*.807,.214,.672,.048,YOLK,S)
		g.soft(0,1.178,0,.814,.335,1.684,IVORY,S)
		g.soft(0,1.316,0,.674,.116,1.614,YOLK,S)
		g.orb(0,1.471,0,.274,.269,.263,CRIMSON,L)
		g.pop()
	for j in 4:
		var box0:=group(g,"Express parcel",Vector3(0,1.377,0))
		_parcel(box0,0,0,0,.777,1.052,j)
		box0.flush()
		_parcels.append([box0.parent,j,box0.parent.transform])
	for j in 7:
		g.soft((j-3)*.71,.758,d*.469,.508,.216,.081,IVORY,S)
		g.box((j-3)*.71,.762,d*.502,.238,.074,.043,MARINE)
	light(8.588,3.839,7.711,"ffda8d",1.366,3.692)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,MARINE,YOLK,CRIMSON,.603)
	for j in 3:
		var x:float=(j-1)*w*.329
		if j==1:
			for k in 5:_envelope(goods,x,.661+.074*k,.01,w*.292,Vector3(-90.,9.7*cos(k*1.71),0))
		else:
			_parcel(goods,x,.618,0,w*.291,d*.774,j+index)


