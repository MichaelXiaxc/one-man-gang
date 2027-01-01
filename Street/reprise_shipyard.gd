extends "res://reprise_set.gd"

## A grand piano floats in two pieces at the breaker’s yard. The
## treble end has become the wheelhouse. The keyboard is a low rail.
const Harbour=preload("res://river_harbour.gd")
const HULL:="202442"
const TAR:="131626"
const BLACK_KEY:="191628"
const MAPLEWOOD:="ad6435"
const IRON:="324b73"
const STRAP:="604352"
const VELVET:="701a36"
const ROYAL:="b12b3e"
const GILT:="f3b65e"
const OLD_BRASS:="bd753d"
const BUFF:="ffe290"
const LAMP:="ffb147"
const FROST:="a5cae7"
const ICE:="dceefe"
const SNOWCAP:="f2f7fc"
const RUST:="b0432c"
const RESCUE:="ff7e2e"
const IVORY_KEY:="fff2dc"
var _harbour

func edge(g:Geo) -> void:
	_harbour=borrow(Harbour)
	_fenders(g)
	_roadstead(g)
	# Keep drifting flakes on the far side of the cuts, away from the
	# sticks of ice which are lifted and joined by the player.
	for s:float in [-1.,1.]:
		motes(g,SNOW,Vector3(s*12.51,1.41,.4),Vector3(3.794,.291,18.95),69,.027,.067,2.814)
		motes(g,SNOW,Vector3(.0,2.553,s*7.625),Vector3(21.867,.51,2.742),69,.031,.073,2.343)
	light(-6.72,2.921,-5.3,"ffa746",3.711,4.219)
	light(1.471,1.684,-4.331,"ff9148",2.44,4.567)
	light(7.675,2.563,-5.287,"ff881e",3.212,4.78)
	light(6.513,2.177,4.198,"fc883b",1.717,3.833)
	light(-8.548,1.477,4.014,"e2f9ff",2.135,4.211)
	light(10.601,1.633,.881,"7cbeff",1.04,4.711)

func _fenders(g:Geo) -> void:
	var dock:=Atlas.PIANO_DOCK
	var left:=dock.position.x
	var x0:=dock.get_center().x
	var dx:=dock.size.x/24.
	var reach:=dock.size.y*.5
	# The rope sits on a narrow steel backing plate, with the compressed
	# rubber tangent to z = ±2.12. No part enters the floating ice cut.
	for s:float in [-1.,1.]:
		g.box(x0,.012,s*(reach+.129),dock.size.x,.024,.237,IRON,S)
		g.box(x0,.018,s*(reach+.244),dock.size.x,.027,.032,FROST,S)
		for j in 24:
			var x:=left+dx*(j+.5)
			var tyre:=BLACK_KEY if j%2==0 else FROST
			var inner:=IRON if j%2==0 else ICE
			g.box(x,.016,s*(reach+.12),.408,.032,.24,tyre,S)
			g.hoop(x,.008,s*(reach+.121),.527,.241,.431,tyre,S,FRONT)
			g.hoop(x,.011,s*(reach+.123),.406,.227,.337,inner,0,FRONT)
			g.box(x,.023,s*(reach+.168),.107,.04,.314,GILT,M)
			bolt(g,x,.056,s*(reach+.291),.105,FROST)
	for side:float in [-1.,1.]:
		var x:=x0+(dock.size.x*.5+.071)*side
		g.box(x,.011,.0,.13,.022,dock.size.y+.51,IRON,S)
		for j in 7:g.box(x,.026,(j-3)*.663,.074,.024,.298,GILT,S)

func _roadstead(g:Geo) -> void:
	for side:float in [-1.,1.]:
		var x:float=side*12.833-.05
		for j in 12:
			var z:float=(j-5.5)*1.292+.344
			g.box(x,-.167,z,.427,.436,1.269,HULL,S)
			g.box(x,.053,z,.441,.056,1.267,FROST,S)
			if j%3==0:_cleat(g,x,.067,z)
			if j%3==1:_harbour._tyre(g,x+side*.244,-.014,z,.647,Vector3(90.,90.,.0))
			if j%2==1:
				_harbour._berg(g,x+side*1.263,-.213,z,1.152+.243*cos(j),.433+.162*sin(j))
			elif j%4==2:
				var buoy:=group(g,"Yard beacon",Vector3(x+side*.807,Atlas.PIANO_Y,z))
				_harbour._buoy(buoy)
				buoy.flush()
				sway(buoy,Vector3.BACK,5.44,1.836,j*1.33,Vector3(.0,.083,.0))
		for j in 3:
			var spot:float=(10.77+j*1.454)*side
			if j==2:_harbour._berg(g,spot,-.207,-8.381,1.314,.499)
			_harbour._berg(g,spot-.957,-.203,8.91+j*.261,1.539,.534)
	# The trawler rides outside the southern cut, low enough to keep the
	# goods carrier, the cab doors and the unloading pocket in view.
	var ship:=group(g,"Trawler",Vector3(-6.036,-.399,9.831),Vector3(0.,3.6,.0))
	_harbour._trawler(ship)
	ship.flush()
	sway(ship,Vector3.BACK,1.383,.978,1.367,Vector3(.057,.039,.024))
	for j in 19:
		var x:=.084+(j-9)*1.36
		for s:float in [-1.,1.]:
			var z:float=8.201 if s>0 else -7.528
			g.box(x,-.088,z,1.332,.283,.192,HULL,S)
			g.box(x,.047,z,1.334,.042,.203,MAPLEWOOD,S)
			if j%2==1:
				_harbour._post(g,x,.0,z+.067*s,.163)
				_harbour._line(g,x,.054,z+.087*s,.438)
			if j%2==0:_harbour._tyre(g,x,-.031,z+.209*s,.467)
	for j in 8:
		var x:float=(j-3.5)*2.861
		if absf(x)<5.:_harbour._berg(g,x,-.181,-8.731+(j%2)*.491,1.426,.571)
		if j>3:_harbour._berg(g,x,-.213,9.46,.826+1.15*rng.randf(),.652)
	for j in 2:
		var x:float=[-9.371,9.963][j]
		g.push(x,Atlas.PIANO_Y,-8.689,Vector3(.0,7. if j==0 else 183.,.0))
		_harbour._hull(g,5.422,1.837,1.177,RUST)
		g.tube(.0,.742,.0,.231,1.597,.233,IRON,S)
		g.tube(.0,1.514,.0,.286,.257,.286,LAMP,L)
		for s:float in [-1.,1.]:_harbour._lifering(g,1.387*s,.581,.0,1.093,Vector3.ZERO)
		g.pop()

func _cleat(g:Geo,x:float,y:float,z:float) -> void:
	g.push(x,y,z)
	g.tube(.0,.097,.0,.356,.194,.361,IRON,S)
	g.tube(.0,.272,.0,.231,.437,.233,HULL,S)
	g.tube(.0,.537,.0,.274,.539,.266,GILT,S,FRONT)
	g.orb(.0,.642,.0,.271,.121,.483,ICE,S)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:_grand(g,w,d)
		1:_keys(g,w,d)
		2:_stern(g,w,d)

func _tail(x:float) -> float:
	# Bass end, two soft bends, then the short treble. This curve is
	# reused for the rims, frame and the fan of strings.
	var bow:=1.897-2.191*smoothstep(-5.61,1.65,x)
	return bow-.067*sin(1.181*x)+.308*smoothstep(2.31,4.65,x)

func _wrestplank() -> PackedVector2Array:
	var outline:=PackedVector2Array([Vector2(-7.874,-1.845),Vector2(4.747,-1.845),
		Vector2(5.083,-1.791),Vector2(5.204,-1.577),Vector2(5.203,-.661),
		Vector2(5.159,-.302),Vector2(4.998,-.129)])
	for i in 48:
		var x:float=4.824-12.111*i/47.
		outline.append(Vector2(x,_tail(x)))
	outline.append_array(PackedVector2Array([Vector2(-7.547,1.801),Vector2(-7.796,1.589),
		Vector2(-7.971,1.296),Vector2(-8.036,.861),Vector2(-8.034,-1.586)]))
	return outline

func _grand(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.284,TAR,IRON,GILT)
	g.box(.0,.264,.0,w-.227,.146,d-.229,HULL,S)
	g.soft(-.021,.133,1.936,w-.088,.194,.213,ROYAL,S)
	for i in 27:
		g.gem(.613*(i-13),.221,2.036,.083,.089,.067,GILT,S)
	var shell:=_wrestplank()
	plate(g,"Grand",shell,Vector3(.0,.598,.0),Vector3(1.012,1.033,.641),TAR,S,TOP)
	plate(g,"Grand",shell,Vector3(.0,.906,.0),Vector3(1.013,1.031,.119),VELVET,S,TOP)
	plate(g,"Grand",shell,Vector3(.0,.979,.0),Vector3(1.009,1.027,.066),GILT,S,TOP)
	plate(g,"Grand",shell,Vector3(.0,1.03,.0),Vector3(.983,.938,.054),HULL,S,TOP)
	plate(g,"Grand",shell,Vector3(.0,1.065,.0),Vector3(.957,.837,.037),MAPLEWOOD,S,TOP)
	plate(g,"Grand",shell,Vector3(.0,1.095,.0),Vector3(.942,.786,.047),"76372b",S,TOP)
	# Holes in the iron casting and the diagonal bass bridge.
	for i in 8:
		var x:float=-6.801+1.353*i
		var z:=1.027-.341*(_tail(x)+1.52)
		var r:=.773-.042*i
		g.tube(x,1.117,z,r+.144,.047,r+.141,GOLD,S)
		g.tube(x,1.143,z,r,.047,r,HULL,S)
		g.tube(x,1.167,z,r-.136,.038,r-.136,TAR,S)
	g.rod(Vector3(-7.316,1.176,.983),Vector3(-3.213,1.176,-1.065),.183,OLD_BRASS,S)
	g.rod(Vector3(-1.672,1.177,.045),Vector3(2.083,1.177,.969),.119,OLD_BRASS,S)
	# Wound bass strings cross the iron frame in pairs. Every peg sits
	# beneath its own hammer rather than following a straight grid.
	for i in 26:
		var t:=float(i)/25.
		var x:=lerpf(-7.281,4.598,t)
		var p:=Vector3(x,1.203,1.311)
		var x1:=x+.554*(1.-t)
		var q:=Vector3(x1,1.201,-_tail(x1)*.806)
		for s:float in [-1.,1.]:
			g.rod(p+Vector3.RIGHT*s*.061,q+Vector3.RIGHT*s*.061,.034 if i<9 else .024,GILT if i<9 else IVORY_KEY,S)
		g.tube(q.x,1.246,q.z,.224,.173,.229,GILT,S)
		g.gem(q.x,1.354,q.z,.126,.087,.133,HULL,M)
		g.soft(x,1.241,1.355,.286,.126,.232,IVORY_KEY if i%4!=2 else FROST,F)
		g.tube(x,1.288,1.616,.153,.184,.15,OLD_BRASS,S)
	for j in 4:
		var x:float=[-7.484,-4.89,-1.924,1.364][j]
		var last:=x+.431
		var end:=-_tail(last)*.785
		g.push((x+last)*.5,1.292,(end+1.423)*.5,Vector3(.0,-rad_to_deg(atan2(.431,1.423-end)),.0))
		g.soft(.0,.0,.0,.197,.266,Vector2(.431,1.423-end).length(),GILT,S)
		g.soft(.0,.114,.0,.086,.073,1.264-end,IVORY_KEY,S)
		g.pop()
	# Along the high side of the wreck a gangplank leads to the bridge.
	g.push(2.466,.365,-1.277)
	g.box(.0,.056,.0,4.982,.197,1.107,STRAP,S)
	for j in 10:
		g.soft(.454*(j-4.5),.177,.0,.423,.089,1.009,MAPLEWOOD,S)
	for i in 2:
		g.tube((-1.938+2.731*i),.361,.0,.471,.42,.466,IRON,S)
		g.tube((-1.938+2.731*i),.587,.0,.508,.106,.511,FROST,S)
	g.pop()
	for j in 2:
		var x:float=[1.271,4.031][j]
		g.tube(x,1.193,-1.444,.137,1.463,.142,OLD_BRASS,S)
		g.orb(x,1.964,-1.444,.241,.294,.242,LAMP,L)
	rope(g,Vector3(1.271,1.812,-1.444),Vector3(4.031,1.812,-1.444),.397,.063,ICE,S)
	g.push(6.723,.317,-.049)
	_wheelhouse(g)
	g.pop()

func _wheelhouse(g:Geo) -> void:
	g.soft(.0,.444,-.171,2.693,.916,2.791,IVORY_KEY,S)
	g.soft(.0,.166,-.139,2.736,.204,2.882,RESCUE,S)
	for j in 4:
		var x:float=(j-1.5)*.613
		g.soft(x,.612,1.244,.533,.568,.117,HULL,S)
		g.soft(x,.612,1.307,.407,.437,.061,LAMP,L)
		g.box(x,.719,1.351,.373,.039,.034,RUST,S)
	g.soft(.0,.993,-.158,2.849,.238,2.941,IRON,S)
	g.soft(.0,1.138,-.184,2.733,.151,2.853,SNOWCAP,S)
	g.soft(.0,1.222,.211,2.411,.113,1.712,HULL,S)
	g.push(-.446,1.232,.227,Vector3.ZERO)
	g.tube(.0,.441,.0,.821,.917,.821,RESCUE,S)
	g.tube(.0,.609,.0,.832,.198,.833,ICE,S)
	g.tube(.0,.951,.0,.901,.208,.903,HULL,S)
	g.tube(.0,1.051,.0,.676,.093,.679,TAR,S)
	g.steam(.0,1.084,.0,.974,1.585)
	g.pop()
	g.soft(.619,1.413,.122,.641,.377,1.202,IRON,S)
	g.soft(.619,1.592,.122,.677,.102,1.24,RESCUE,S)
	for j in 4:g.box(.619,1.661,-.284+.263*j,.543,.057,.132,TAR,S)
	_harbour._lifering(g,.0,.666,1.473,1.128,Vector3(58.,.0,.0))
	for s:float in [-1.,1.]:
		_cleat(g,s*.951,.0,1.676)
		g.tube(s*.904,1.37,-1.096,.221,.446,.22,IRON,S)
		g.orb(s*.904,1.665,-1.096,.277,.306,.279,LAMP,L)

func _keys(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.358,HULL,BLACK_KEY,GILT)
	g.box(.0,.366,-.526,w-.289,.128,.137,ROYAL,F)
	g.box(.0,.271,.589,w-.123,.185,.099,VELVET,S)
	var step:=(w-.492)/35.
	for i in 35:
		var x:=(i-17)*step
		g.box(x,.436,.02,step-.023,.142,1.022,IVORY_KEY,S)
		if i%7!=2 and i%7!=6:
			g.soft(x+step*.5,.563,-.161,step*.612,.267,.693,BLACK_KEY,S)
	for s:float in [-1.,1.]:
		g.soft((w*.5-.117)*s,.399,.0,.195,.468,d-.029,TAR,S)
		g.box((w*.5-.116)*s,.641,.0,.063,.042,d-.124,GILT,S)

func _stern(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.652,TAR,IRON,OLD_BRASS)
	g.soft(.0,.682,.161,w-.346,.197,d-.496,HULL,S)
	for j in 16:
		g.soft((j-7.5)*.627,.775,.176,.594,.089,d-.649,STRAP,S)
	# The split concert case doubles as a seat for the old harbour
	# audience. The thin raised lid is kept south of the service walk.
	g.push(-2.291,.742,.253)
	_case(g)
	g.pop()
	g.push(2.666,.778,.231)
	_capstan(g)
	g.pop()
	for j in 4:
		var x:float=(j-1.5)*3.251
		g.tube(x,.599,1.504,.276,.721,.272,IRON,S)
		g.tube(x,.961,1.504,.314,.134,.317,FROST,S)
		g.orb(x,1.124,1.504,.194,.272,.194,LAMP,L)
		if j<3:rope(g,Vector3(x,.933,1.504),Vector3(x+3.251,.933,1.504),.158,.073,OLD_BRASS,S)
	for j in 5:
		var x:float=(j-2)*1.987
		_harbour._lifering(g,x,.327,1.813,.783,Vector3(67.,0.,0.))

func _case(g:Geo) -> void:
	g.soft(.0,.153,.0,5.197,.464,2.249,VELVET,S)
	g.soft(.0,.359,.0,5.151,.122,2.257,GILT,S)
	g.soft(.0,.438,.0,4.966,.111,2.051,ROYAL,F)
	for i in 13:g.soft(.373*(i-6),.482,.0,.381,.146,1.786,VELVET,F)
	g.push(.0,.719,-.942,Vector3(-32.,.0,.0))
	g.soft(.0,.0,.0,5.206,.923,.296,TAR,S)
	g.soft(.0,.0,.114,5.063,.771,.172,GILT,S)
	g.soft(.0,.0,.173,4.953,.673,.134,VELVET,S)
	for s:float in [-1.,1.]:
		for j in 3:g.orb(s*(1.61+j*.224),.0,.257,.103,.105,.089,OLD_BRASS,S)
		g.box(s*.955,.031,.232,.733,.077,.073,OLD_BRASS,S)
	_lyre(g,.0,.016,.269,.649)
	g.pop()
	for i in 2:
		var d:float=1.238 if i==0 else .902
		g.push(-.811+i*1.532,.521,.064,Vector3(.0,-8. if i==0 else 13.,.0),Vector3.ONE*d)
		_harbour._seal(g,i==1)
		g.push(.0,.664,.209,Vector3(-52.,.0,.0))
		for s:float in [-1.,1.]:
			g.orb(.11*s,.0,.0,.198,.169,.066,ROYAL if i==0 else GILT,S,Vector3(.0,.0,s*23.))
		g.orb(.0,.0,.051,.104,.104,.052,HULL,S)
		g.pop()
		g.pop()
	for s:float in [-1.,1.]:
		g.soft(2.158*s,.419,.0,.137,.205,2.336,OLD_BRASS,S)
		g.soft(2.153*s,.287,1.154,.393,.297,.113,GILT,S)
		g.box(2.151*s,.267,1.218,.161,.117,.048,HULL,S)

func _lyre(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.bend(Vector3(.0,.023,.0),Vector3(.484,.0,.0),Vector3(.0,.393,.0),-.867*PI,-.133*PI,.094,GILT,S,11)
	for s:float in [-1.,1.]:
		g.orb(.401*s,.096,.0,.094,.661,.084,GILT,S,Vector3(.0,.0,.0))
		g.orb(.376*s,.361,.0,.176,.163,.084,BUFF,S)
	for k in 5:
		g.tube((k-2)*.117,-.081,.0,.037,.481,.037,OLD_BRASS,S)
	g.box(.0,.183,.0,.873,.074,.081,BUFF,S)
	g.box(.0,-.427,.0,.493,.122,.074,GILT,S)
	g.pop()

func _capstan(g:Geo) -> void:
	g.soft(.0,.15,.0,4.159,.314,2.393,IRON,S)
	g.soft(.0,.327,.0,3.958,.11,2.216,HULL,S)
	for s:float in [-1.,1.]:
		g.soft(s*1.731,.411,.0,.318,.109,2.038,RESCUE,S)
		_harbour._line(g,s*1.331,.432,.671,.616)
		g.soft(s*1.304,.512,-.471,.593,.229,.432,OLD_BRASS,S)
		g.soft(s*1.304,.633,-.467,.384,.078,.334,IRON,S)
	g.tube(.0,.432,.0,1.963,.125,1.963,RESCUE,S)
	g.tube(.0,.514,.0,1.731,.139,1.729,HULL,S)
	for k in 5:g.hoop(.0,.632+k*.084,.0,1.524,.097,1.523,OLD_BRASS,S,Vector3.ZERO,true)
	g.tube(.0,.983,.0,1.711,.196,1.711,IRON,S)
	var winch:=group(g,"Steam winch",Vector3(.0,1.071,.0))
	wheel(winch,.0,.058,.0,1.383,GILT,Vector3.ZERO,5)
	winch.tube(.573,.147,.0,.141,.231,.137,RUST,S)
	winch.orb(.573,.276,.0,.163,.154,.162,RESCUE,S)
	winch.flush()
	spin(winch,Vector3.UP,.557)


