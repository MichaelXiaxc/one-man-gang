extends "res://reprise_set.gd"

## A hotel corridor above the bird market. The shellac drawer fronts
## and key hooks are fixed. The cat has 13.68 m of uninterrupted suede.
const Market=preload("res://river_birdmarket.gd")
const DOOR:="57252d"
const MERANTI:="96443b"
const PORT:="3d222a"
const PARLOR:="176862"
const VELVET:="14494f"
const OLD_GOLD:="d39851"
const BUFF:="ffcb72"
const LACE:="ffebcb"
const BLUSH:="f9b08b"
const ICE:="90cac1"
const PISTACHIO:="57a574"
const CLARET:="853444"
const MALLOW:="e58982"
const BLOOMS:=[MALLOW,LACE,BUFF,"e991ad"]
var _market

func edge(g:Geo) -> void:
	_market=borrow(Market)
	_conservatory(g)
	for side:float in [-1.,1.]:
		g.push(13.44*side-.05,.0,.345,Vector3(0.,-side*90.,.0))
		_balcony(g,side)
		g.pop()
	_restaurant(g)
	light(-9.384,2.573,-4.594,"ffb565",2.441,4.782)
	light(10.238,2.132,-4.881,"ffc674",1.738,4.536)
	light(1.527,2.527,-6.776,"f7d890",2.117,5.551)
	light(8.561,1.89,5.85,"ffd171",2.386,4.293)
	light(-10.165,2.574,1.291,"fff2dc",1.367,3.554)
	light(-4.072,1.98,1.15,"83d9fa",.842,4.502)

func _conservatory(g:Geo) -> void:
	# A row of green-shuttered rooms under the old clay tiles.
	g.box(-.05,1.,-9.083,26.573,2.469,1.198,DOOR,S)
	for i in 9:
		var x:float=(i-4)*2.94-.05
		var extra:=.187 if i%2==1 else .0
		g.push(x,0,-8.132-extra*.59)
		if i==4:
			g.box(.0,1.049,-.749,2.986,2.393,.457,DOOR,S)
			g.soft(.0,.154,.251,2.97,.27,.716,PORT,S)
			g.soft(.0,.296,.291,2.91,.069,.653,OLD_GOLD,S)
			g.pop()
			continue
		g.box(.0,1.017,.0,2.926,2.263,.619,BLUSH if i%2==0 else "f8d499",S)
		if i%2==0:
			g.push(.0,1.033,.402,Vector3(-22.,.0,.0))
			_market._window(g,1.432,1.503,PARLOR)
			g.pop()
		else:_keys(g,i)
		_market._roof(g,2.755,1.511,1.969+extra,"ac4736")
		g.tube(-1.447,1.012,.519,.134,2.077,.135,OLD_GOLD,S)
		g.soft(-1.441,1.297,.654,.277,.532,.242,BUFF,L)
		for y:float in [1.031,1.578]:
			g.soft(-1.448,y,.648,.313,.094,.266,PORT,S)
		g.soft(.0,.124,.473,2.94,.227,.441,PORT,S)
		g.soft(.0,.255,.543,2.938,.077,.362,OLD_GOLD,S)
		g.pop()
	g.push(-.05,1.474,-8.017,Vector3(-37.,0.,0.))
	g.soft(.0,.0,.0,3.393,2.009,.271,OLD_GOLD,S)
	g.soft(.0,.0,.125,3.307,1.871,.184,VELVET,S)
	for s:float in [-1.,1.]:
		for i in 3:
			g.box(s*(1.163+.035*i),.226-i*.186,.237,.767-i*.116,.091,.048,OLD_GOLD,S)
	g.hoop(.0,.0,.287,1.974,.112,1.976,BUFF,S,FRONT,true)
	g.tube(.0,.0,.253,1.903,.117,1.903,PARLOR,S,FRONT)
	_paw(g,.0,.0,.372,1.448,BUFF)
	g.pop()

func _keys(g:Geo,sequence:int) -> void:
	g.push(.0,1.086,.336,Vector3(-21.,0.,0.))
	g.soft(.0,.0,.0,2.335,1.739,.281,DOOR,S)
	g.soft(.0,.0,.112,2.169,1.549,.191,PORT,S)
	for i in 4:
		var x:float=(i-1.5)*.517
		g.box(x,.0,.192,.434,1.332,.076,MERANTI,S)
		g.orb(x,.524,.29,.087,.088,.142,BUFF,S)
		if (sequence+i)%5==1:continue
		var key:=group(g,"Numbered hook",Vector3(x,.511,.344),Vector3(0.,.0,5.*cos(sequence*1.719+i)))
		key.hoop(.0,-.074,.0,.238,.061,.241,BUFF,S,FRONT)
		key.soft(.0,-.364,.0,.244,.436,.056,ICE if (sequence+i)%2==1 else BLUSH,S)
		key.box(.0,-.693,.0,.065,.372,.057,BUFF,S)
		for j in 2:key.soft(.049,-.734-j*.117,.0,.143,.073,.067,BUFF,S)
		key.flush()
		sway(key,Vector3.BACK,3.821,1.713+.138*i,sequence+.317*i)
	g.pop()

func _paw(g:Geo,x:float,y:float,z:float,d:float,tint:String) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.orb(.0,-.133,.0,.607,.449,.188,tint,S)
	for s:float in [-1.,1.]:
		g.orb(s*.183,-.217,.003,.342,.321,.186,tint,S)
		g.orb(s*.133,.277,.0,.217,.309,.142,tint,S,Vector3(.0,.0,-10.*s))
		g.orb(s*.376,.141,.0,.213,.289,.142,tint,S,Vector3(.0,.0,-29.*s))
	g.pop()

func _balcony(g:Geo,side:float) -> void:
	g.box(.0,.061,-.061,16.14,1.376,1.642,DOOR,S)
	g.box(.0,.717,-.061,16.152,.241,1.647,PORT,S)
	g.tube(.0,.869,.703,.091,16.263,.093,OLD_GOLD,S,SIDE)
	for j in 7:
		var x:float=(j-3)*2.263
		if j%2==0:
			g.push(x,.0,-.158,Vector3(.0,7. if j%4==0 else -7.,.0))
			g.box(.0,1.046,.0,2.292,1.054,.493,BLUSH,S)
			striped_awning(g,.0,1.821,-.711,2.16,1.239,7,PARLOR,LACE,-7.)
			flowerbox(g,.0,1.084,.706,1.926,.362,MERANTI,BLOOMS)
			g.pop()
		else:
			g.tube(x,1.482,-.64,.167,1.989,.172,OLD_GOLD,S)
			g.tube(x,2.399,-.293,.102,.794,.101,OLD_GOLD,S,FRONT)
			g.rod(Vector3(x,2.025,-.575),Vector3(x,2.4,-.108),.056,BUFF,S)
			var hanger:=group(g,"Wedding cage",Vector3(x,2.394,.029))
			_cage(hanger,side)
			hanger.flush()
			sway(hanger,Vector3.BACK,4.581,1.476,.731*j+side)
			for s:float in [-1.,1.]:
				sprig(g,x+.639*s,.794,.072,.628,PISTACHIO,PARLOR)
				blossom(g,x+.734*s,1.229,.083,.312,BLUSH,BUFF)

func _cage(g:Geo,s:float) -> void:
	g.tube(.0,-.054,.0,.167,.216,.171,OLD_GOLD,S)
	g.tube(.0,-1.354,.0,1.121,.192,1.122,MERANTI,S)
	g.hoop(.0,-1.261,.0,1.148,.064,1.147,BUFF,S)
	g.hoop(.0,-.53,.0,1.079,.054,1.083,BUFF,S)
	for i in 9:
		var v:=Vector3(sin(TAU*i/9.),.0,cos(TAU*i/9.))*.513
		g.rod(v+Vector3.DOWN*.518,v+Vector3.DOWN*1.261,.031,OLD_GOLD,S)
		g.bend(Vector3.DOWN*.527,v,Vector3.UP*.411,.0,PI*.5,.031,BUFF,S,7)
	g.orb(.0,-.738,.0,.351,.896,.359,"ffc869",L)
	g.hoop(.0,-.817,.0,.443,.04,.441,OLD_GOLD,S)
	blossom(g,.232*s,-1.044,.354,.472,MALLOW,BUFF)

func _restaurant(g:Geo) -> void:
	g.box(-.05,-.151,9.332,26.21,.733,2.354,PORT,S)
	g.box(-.05,.247,9.198,26.271,.122,1.984,OLD_GOLD,S)
	for j in 8:
		var x:float=(j-3.5)*3.218
		g.push(x,.0,9.289)
		g.soft(.0,.289,.0,3.103,.181,1.763,VELVET,S)
		g.soft(.0,.371,.0,2.946,.127,1.616,PARLOR,S)
		for sx:float in [-1.,1.]:
			g.tube(sx*1.191,.408,.0,.079,1.613,.077,OLD_GOLD,S,FRONT)
			g.orb(sx*1.547,.412,-.577,.176,.217,.176,BUFF,S)
		g.push(.0,.457,-.026,TOP)
		_paw(g,.0,.0,.0,.982,OLD_GOLD)
		g.pop()
		g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:_desk(g,w,d)
		1:_lift(g,w,d)
		2:_checkin(g,w,d)
		3:_rack(g,w,d)

func _desk(g:Geo,w:float,d:float) -> void:
	g.shade(.0,.011,.071,w+.764,d+1.096,.862)
	# Use an open carcass so that the cutaway only blends through
	# one layer of suede when a courier passes behind the cabinet.
	for s:float in [-1.,1.]:
		g.box(s*(w*.5-.08),.774,.0,.16,1.546,d-.017,PORT,S)
	g.soft(.0,.746,d*.5-.143,w-.119,1.491,.167,PORT,S)
	g.soft(.0,.172,d*.5-.097,w,.233,.194,OLD_GOLD,S)
	g.soft(.0,.311,d*.5-.113,w,.091,.227,DOOR,S)
	g.box(.0,1.402,d*.5-.084,w,.151,.168,OLD_GOLD,S)
	g.box(.0,1.508,d*.5-.083,w,.103,.166,PORT,S)
	# The fitted runner and both brass edges finish at the same height.
	g.box(.0,Atlas.COUNTER_Y-.0325,.0,w-.212,.065,d-.184,"263643",F)
	for s:float in [-1.,1.]:
		g.box(.0,Atlas.COUNTER_Y-.045,s*(d*.5-.046),w,.09,.092,OLD_GOLD,S)
		g.box(s*(w*.5-.053),Atlas.COUNTER_Y-.045,.0,.106,.09,d-.184,OLD_GOLD,S)
	for j in 11:
		var x:float=(j-5)*(w-.132)/11.
		g.push(x,.816,d*.5-.094)
		g.soft(.0,.0,.0,1.137,.894,.141,MERANTI,S)
		g.soft(.0,.0,.059,1.024,.736,.096,DOOR,S)
		g.soft(.0,.158,.102,.46,.169,.047,OLD_GOLD,S)
		g.soft(.0,.158,.127,.319,.099,.025,LACE,S)
		g.bend(Vector3(.0,-.039,.146),Vector3(.192,.0,.0),Vector3(.0,-.153,.036),.0,PI,.057,BUFF,S,9)
		for s:float in [-1.,1.]:g.orb(.191*s,-.04,.118,.089,.097,.086,OLD_GOLD,S)
		g.pop()

func _lift(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.29,PORT,DOOR,BUFF)
	g.soft(.0,1.277,-.477,w-.042,2.17,d-1.071,PORT,S)
	g.soft(.0,2.334,-.456,w,.227,d-1.024,OLD_GOLD,S)
	g.soft(.0,2.473,-.441,w-.091,.139,d-1.093,DOOR,S)
	for j in 6:
		g.box((j-2.5)*.352,2.544,-.57,.242,.085,2.331,MERANTI,S)
	g.push(.0,1.331,1.091,Vector3(-11.,0.,0.))
	g.box(.0,.0,.0,w-.113,2.104,.217,OLD_GOLD,S)
	g.box(.0,.0,.111,w-.363,1.923,.118,VELVET,S)
	for s:float in [-1.,1.]:
		g.box(.467*s,.0,.184,.851,1.836,.089,PARLOR,S)
		g.box(.806*s,.0,.243,.101,1.783,.056,OLD_GOLD,S)
		g.soft(.133*s,-.037,.256,.104,.444,.127,BUFF,S)
	for j in 5:
		var x:=.328*(j-2)
		g.rod(Vector3(x-.18,.794,.29),Vector3(x+.18,-.79,.29),.037,OLD_GOLD,S)
		g.rod(Vector3(x+.18,.794,.29),Vector3(x-.18,-.79,.29),.037,BUFF,S)
	g.pop()
	g.push(.0,2.488,.313,Vector3(-45.,.0,.0))
	g.tube(.0,.0,.0,1.857,.28,1.857,OLD_GOLD,S,FRONT)
	g.tube(.0,.0,.148,1.656,.154,1.656,PORT,S,FRONT)
	for i in 9:
		var a:=PI*(.5+(i-4.)*.121)
		g.box(.663*cos(a),.663*sin(a),.214,.171,.061,.071,BUFF,S,Vector3(0.,0.,rad_to_deg(a)))
	var needle:=group(g,"Floor indicator",Vector3(.0,.0,.271))
	needle.soft(.0,.262,.0,.064,.689,.053,BLUSH,S)
	needle.orb(.0,.0,.036,.218,.218,.121,BUFF,S)
	needle.flush()
	sway(needle,Vector3.BACK,64.,.428,.741)
	g.soft(.0,-.414,.251,.871,.123,.069,MALLOW,S)
	g.pop()
	for j in 3:g.box(.0,.32,1.494+j*.139,w-.159,.076,.081,OLD_GOLD,S)

func _checkin(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.883,PORT,MERANTI,OLD_GOLD)
	g.soft(.0,.942,.0,w-.156,.144,d-.166,DOOR,S)
	g.soft(.0,1.016,-.202,w-.448,.064,d-1.023,OLD_GOLD,S)
	g.soft(.0,1.052,-.202,w-.656,.067,d-1.198,VELVET,F)
	_bell(g,.423,-.716)
	g.push(-.466,1.136,1.036,Vector3(-9.,-16.,.0))
	g.soft(.0,.0,.0,1.787,.177,1.19,PORT,S)
	for s:float in [-1.,1.]:
		g.push(.397*s,.094,.0,Vector3(.0,.0,s*6.4))
		g.soft(.0,.0,.0,.791,.163,1.081,LACE,S)
		for j in 6:
			var width:=.463+.176*cos(j*2.541+s)
			g.box(-.343+width*.5,.087,-.385+j*.146,width,.016,.047,BLUSH,S)
		g.pop()
	g.tube(.429,.243,-.084,.087,.929,.086,PORT,S,Vector3(90.,-21.,.0))
	g.pop()
	for i in 2:
		var x:float=[-1.154,1.133][i]
		var z:float=[-1.765,1.263][i]
		pot(g,x,1.039,z,.759,.736,PARLOR,OLD_GOLD)
		sprig(g,x,1.703,z,.753,PISTACHIO,PARLOR,9)
		for j in 5:
			var a:=TAU*j/5.
			blossom(g,x+.358*sin(a),2.201+.114*cos(j*2.52),z+.327*cos(a),.371,BLOOMS[(i+j)%4],BUFF)
	for j in 11:
		var x:float=(j-5)*.29
		g.tube(x,1.078,2.058,.119,.47,.118,BLUSH if j%2==1 else OLD_GOLD,S,FRONT)

func _bell(g:Geo,x:float,z:float) -> void:
	g.push(x,1.105,z)
	g.tube(.0,.091,.0,2.196,.181,2.196,PORT,S)
	g.tube(.0,.186,.0,2.095,.102,2.095,OLD_GOLD,S)
	g.tube(.0,.242,.0,1.931,.11,1.938,PORT,S)
	g.turned("porter bell",[[.08,.73],[.21,.719],[.35,.669],[.505,.574],[.611,.437],[.672,.306],[.704,.147],[.775,.095],[.814,.0],[.73,.0],[.62,.09],[.494,.422],[.302,.566],[.08,.59]],Vector3(.0,.364,.0),Vector3.ONE*1.187,BUFF,S)
	g.hoop(.0,.383,.0,1.976,.107,1.977,OLD_GOLD,S)
	g.tube(.0,1.278,.0,.211,.454,.214,PORT,S)
	g.tube(.0,1.496,.0,.421,.133,.422,OLD_GOLD,S)
	g.orb(.0,1.563,.0,.433,.143,.432,BUFF,S)
	g.pop()

func _rack(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.483,PORT,VELVET,OLD_GOLD)
	for s:float in [-1.,1.]:
		for k:float in [-1.,1.]:
			g.tube(s*(w*.5-.189),.741,.44*k,.089,.781,.094,OLD_GOLD,S)
			g.orb(s*(w*.5-.189),1.144,.44*k,.184,.176,.174,BUFF,S)
		g.tube(s*(w*.5-.189),1.114,.0,.093,.916,.091,BUFF,S,FRONT)
	_suitcase(g,-1.136,.47,.0,1.317,MERANTI,7.)
	_suitcase(g,-1.142,.951,.0,1.119,MALLOW,-12.)
	_suitcase(g,.962,.475,.0,1.572,ICE,-4.)
	g.tube(-.073,.712,.09,.78,.473,.787,CLARET,F)
	g.tube(-.073,.909,.09,.816,.117,.821,BLUSH,F)
	g.tube(-.073,.952,.09,.683,.093,.685,MALLOW,F)

func _suitcase(g:Geo,x:float,y:float,z:float,d:float,hue:String,yaw:float) -> void:
	g.push(x,y,z,Vector3(.0,yaw,.0),Vector3.ONE*d)
	g.soft(.0,.173,.0,1.,.351,.676,hue,S)
	g.soft(.0,.221,.0,1.012,.033,.683,PORT,S)
	for sx:float in [-1.,1.]:
		g.soft(sx*.297,.176,.0,.081,.369,.687,PORT,S)
		g.soft(sx*.297,.366,.0,.093,.029,.105,BUFF,S)
		g.orb(.161*sx,.172,.362,.07,.087,.052,OLD_GOLD,S)
	g.bend(Vector3(.0,.176,.344),Vector3(.163,.0,.0),Vector3(.0,.0,.116),0.,PI,.041,PORT,S,8)
	g.soft(.108,.356,-.048,.138,.022,.183,LACE,S,Vector3(0.,-21.,.0))
	g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,PORT,MERANTI,OLD_GOLD,.498)
	if index==0:
		_suitcase(goods,-.467,.494,.0,1.149,PARLOR,6.)
		_suitcase(goods,-.453,.901,-.057,1.012,MALLOW,-8.)
		_suitcase(goods,.577,.494,.0,.924,BLUSH,-7.)
	else:
		for i in 3:
			var x:=.471*(i-1)
			var color:String=[MALLOW,ICE,BLUSH][i]
			goods.tube(x,.771,.0,.411,1.063,.407,color,F,FRONT)
			goods.tube(x,.771,.0,.428,.147,.421,OLD_GOLD,S,FRONT)
			goods.tube(x,.771,.543,.293,.022,.293,LACE,S,FRONT)
			goods.tube(x,.771,.561,.121,.023,.121,DOOR,S,FRONT)


