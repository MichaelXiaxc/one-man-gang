extends "res://gale_set.gd"

## Marquetry, claret velvet and a slightly excitable flock of bidders.
## Gavel geometry is hinged at the grip so its flat face meets the block.
const WINE:="681638"
const PLUM:="381830"
const CURTAIN:="a4293e"
const ORCHID:="a84467"
const MINT:="2c9791"
const WALNUT:="542b2b"
const REDWOOD:="8c4939"
const JET:="202034"
const BRONZING:="d18c37"
const GILT:="ffbc58"
const POLISHED:="ffda89"
const SILK:="ffd8a9"
const LAPIS:="3346a2"
const FAN:="24525d"
const BID:="ecc985"
var _gavel:Node3D
var _paddles:Array=[]
var _birds:Array=[]
var _since:float=-1.

func live(frame) -> void:
	var event:int=frame.show.get("shattered",-999)
	_since=(frame.tick-event)/60. if event>=0 and frame.tick>=event else -1.

func animate(t:float) -> void:
	super.animate(t)
	var down:=smoothstep(.035,.308,_since)
	var up:=smoothstep(.951,2.107,_since)
	var rebound:=sin(clampf((_since-.308)*13.37,.0,PI))
	if _gavel:
		_gavel.rotation_degrees.z=18.6*(1.-down+up)+rebound*4.29+2.*sin(t*2.04)*(1.-down+up)
	for paddle in _paddles:
		var lift:=sin(t*2.47+paddle[2])*.328+.337
		var delay:float=.047+paddle[2]*.034
		var cheer:=smoothstep(.0,.195,_since-delay)*(1.-smoothstep(1.37,2.12,_since-delay))
		lift+=cheer*(1.126+.307*sin(t*14.34+paddle[2]))
		var pose:Transform3D=paddle[1]
		pose.origin.y+=lift*.305
		pose.basis*=Basis(Vector3.BACK,.404*lift)
		paddle[0].transform=pose
	for bird in _birds:
		var jump:=clampf(_since-bird[2]*.038,.0,1.86)
		var rise:=absf(sin(jump*TAU*2.15))*smoothstep(.0,.103,jump)*(1.-smoothstep(.772,1.84,jump))
		var pose:Transform3D=bird[1]
		pose.origin.y+=.206*rise
		pose.basis*=Basis(Vector3.BACK,.107*rise*sin(t*7.39+bird[2]))
		bird[0].transform=pose

func edge(g:Geo) -> void:
	g.box(-.05,-.213,-8.733,27.862,.946,2.618,PLUM)
	# The carved gallery continues along the transverse ends of the room.
	for side:float in [-1.,1.]:
		g.push(side*13.665,0,.36,Vector3(0,-90.*side,0))
		_loggia(g,15.62,5,side)
		g.pop()
	g.push(.0,.0,-.683)
	g.box(0,1.06,-8.669,25.633,3.663,1.413,PLUM)
	g.box(0,.603,-7.758,25.763,1.172,.672,WALNUT,S)
	g.box(0,.776,-7.445,25.635,.105,.193,BRONZING,S)
	for j in 8:
		var x:float=(j-3.5)*3.147
		if j!=5:
			g.valance(x,1.9,-7.856,3.167,1.439,.821,WINE)
			g.valance(x,2.4,-7.539,3.181,.757,.426,CURTAIN)
		for side in [-1.,1.]:
			g.box(x+side*1.579,1.697,-7.673,.19,2.847,.459,BRONZING,S)
			g.gem(x+side*1.579,1.412,-7.382,.171,.176,.171,GILT,M,FRONT)
		if j!=5:g.bend(Vector3(x,1.123,-7.422),Vector3(1.512,.0,.0),Vector3(0,.777,.0),.0,PI,.057,GILT,S,16)
		g.box(x,1.382,-7.374,.196,.196,.104,GILT,S,Vector3(0,0,45.))
	for x:float in [-5.626,2.07,8.127]:
		_chandelier(g,x)
	# The sale room's only portrait hangs between the galleries.
	g.push(4.751,1.672,-7.337,Vector3(-16.,0.,0.),Vector3(.856,1.037,.713))
	_portrait(g)
	g.pop()
	g.pop()
	_front_rail(g)
	light(-1.804,2.216,-5.963,"ffb645",2.616,5.026)
	light(-8.734,2.422,-5.212,"ffa066",2.49,4.786)
	light(9.553,2.395,-5.281,"ffd485",2.146,4.916)
	light(8.663,1.931,5.123,"ff8a46",1.615,4.991)
	motes(g,DUST,Vector3(-.221,2.71,-6.514),Vector3(24.42,1.847,1.277),117,.017,.065,2.647)

func _loggia(g:Geo,width:float,n:int,side:float) -> void:
	g.box(0,.424,.0,width,1.247,1.812,PLUM)
	g.box(0,.689,.49,width,.594,.68,WINE,S)
	g.box(0,.337,.899,width,.082,.056,BRONZING,M)
	g.tube(0,.999,.756,.111,width,.116,GILT,S,SIDE)
	var w:=width/n
	for j in n:
		var x:float=(j+.5)*w-.5*width
		g.push(x,.0,.078)
		g.box(0,1.005,.0,w-.184,.284,1.224,FAN if j%2==0 else WINE,S)
		g.push(0,1.159,.0,TOP)
		_fan(g,.0,-.497,.0,.943,BRONZING)
		g.pop()
		if (j+int(side))%2==0:
			g.tube(0,1.232,.098,.34,.24,.338,BRONZING,M)
			g.orb(0,1.521,.14,.597,.624,.595,"ffcd89",L)
			g.tube(0,1.843,.14,.217,.118,.221,GILT,S)
			g.gem(0,1.974,.128,.171,.22,.173,BRONZING,S)
		else:
			for i in 3:
				g.box((i-1)*.443,1.293,-.042,.147,.145,.126,GILT,S,Vector3(0,45.,0))
		g.box(w*.48,.814,.144,.175,1.197,1.372,BRONZING,S)
		g.valance(0,1.537,.654,w-.152,.447,.226,CURTAIN)
		for s:float in [-1.,1.]:
			baluster(g,s*w*.419,1.11,.469,.241,.616,BRONZING)
			g.gem(s*w*.419,1.762,.469,.186,.208,.188,GILT,C)
		for k in 5:
			var u:float=(k-2)*w/5.424
			g.box(u,.728,.788,.077,.481,.064,WALNUT,S)
			g.gem(u,.791,.832,.13,.103,.132,BRONZING,M,FRONT)
		g.pop()

func _fan(g:Geo,x:float,y:float,z:float,d:float,col:String) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	for j in 11:
		var a:float=(j-5)*.269
		var rad:float=.936-.247*absf(sin(a))
		var p:=Vector3(rad*sin(a),rad*cos(a),.0)
		g.rod(Vector3.ZERO,p,.053,col,S)
		g.box(p.x,p.y,.0,.088,.087,.074,GILT,M,Vector3(.0,.0,45.))
	g.bend(Vector3.ZERO,Vector3(.689,.0,.0),Vector3(.0,.828,.0),.0,PI,.032,col,S,16)
	g.pop()

func _portrait(g:Geo) -> void:
	g.tube(.0,.0,.0,2.747,.186,2.428,PLUM,S,FRONT)
	g.tube(.0,.0,.119,2.389,.111,2.222,FAN,F,FRONT)
	g.hoop(.0,.0,.14,2.595,.202,2.364,GILT,C,FRONT,true)
	g.hoop(.0,.0,.142,2.326,.134,2.123,BRONZING,S,FRONT,true)
	for j in 24:
		var a:float=j*TAU/24
		g.orb(1.21*cos(a),1.113*sin(a),.217,.089,.089,.117,POLISHED,S)
	# A carved pig with folded ears, a bow tie and an eyeglass.
	for side in [-1.,1.]:
		g.soft(.51*side,.433,.251,.428,.479,.17,"ea836c",S,Vector3(0,0,-side*24.))
		g.soft(.51*side,.433,.332,.243,.328,.078,"b35857",S,Vector3(0,0,-side*24.))
		g.pennant(.208*side,-.658,.317,.336,.438,.124,CURTAIN,S,Vector3(0,0,-side*90.))
	g.orb(0,.073,.301,1.47,1.202,.473,"f5a883",S)
	g.orb(0,-.171,.534,.739,.394,.247,"d4655c",S)
	for side in [-1.,1.]:
		g.orb(side*.145,-.166,.642,.117,.183,.044,WALNUT)
		g.orb(side*.361,.187,.517,.091,.137,.062,JET,S)
	g.hoop(.361,.183,.526,.398,.068,.401,GILT,S,FRONT)
	g.bend(Vector3(.73,.184,.462),Vector3(.177,0,0),Vector3(0,.442,.0),PI,TAU,.021,GILT,S,12)
	g.gem(0,-.658,.413,.239,.194,.23,POLISHED,S,FRONT)
	g.tube(-.191,.691,.249,.875,.102,.433,JET,S,Vector3(0,0,11.))
	g.tube(-.237,.84,.238,.557,.279,.373,JET,S,Vector3(0,0,11.))
	g.tube(-.217,.763,.253,.568,.071,.389,GILT,S,Vector3(0,0,11.))

func _chandelier(g:Geo,x:float) -> void:
	var lamp:=group(g,"Chandelier",Vector3(x,3.39,-7.262))
	lamp.tube(0,-.717,0,.047,1.431,.047,BRONZING,M)
	lamp.turned("chandelier",[[0.,-2.225],[.163,-2.118],[.293,-1.746],[.141,-1.576],
		[.454,-1.526],[.121,-1.427],[.076,-1.216],[0.,-1.168]],Vector3.ZERO,Vector3.ONE,GILT,C)
	for j in 7:
		var a:float=j*TAU/7.
		lamp.push(0,-1.999,0,Vector3(0,rad_to_deg(a),0))
		lamp.bend(Vector3(.452,.272,0),Vector3(.399,.0,.0),Vector3(.0,.293,.0),PI,TAU,.061,BRONZING,S,8)
		lamp.tube(.855,.278,.0,.233,.103,.235,GILT,S)
		lamp.orb(.855,.472,.0,.177,.326,.171,"ffe9a8",N)
		lamp.gem(.538,-.186,.0,.114,.301,.116,POLISHED,C,Vector3(180,0,0))
		lamp.pop()
	lamp.flush()
	sway(lamp,Vector3.BACK,3.71,1.421,x)
	
func _front_rail(g:Geo) -> void:
	g.box(0,-.412,8.813,25.91,.991,1.293,PLUM,S)
	g.box(0,.077,8.587,25.747,.277,.811,WALNUT,S)
	g.box(0,.13,8.914,25.737,.138,.262,BRONZING,S)
	for j in 12:
		var x:float=(j-5.5)*2.114
		baluster(g,x,.092,8.596,.339,.706,BRONZING)
		g.orb(x,.837,8.594,.239,.248,.238,GILT,S)
		if j<11:
			rope(g,Vector3(x,.778,8.597),Vector3(x+2.114,.778,8.597),.297,.109,CURTAIN,F)
			g.valance(x+1.057,.527,8.995,2.117,.606,.343,WINE)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:_lots(g,w,d)
		1:_rostrum(g,w,d)
		2:_clock(g,w,d)
		3:
			g.push(0,0,0,Vector3(0,90.,0))
			_bidders(g,d,w,false)
			g.pop()
		4:_bidders(g,w,d,true)

func _rostrum(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.717,WALNUT,REDWOOD,BRONZING)
	g.soft(.0,.718,.0,w-.203,.089,d-.245,CURTAIN,F)
	for j in 10:
		var x:float=(j-4.5)*.432
		g.box(x,.343,d*.5,.247,.242,.05,BRONZING,S,Vector3(0.,0.,45.))
		g.box(x,.343,d*.5+.023,.19,.185,.051,WALNUT,S,Vector3(0.,0.,45.))
	g.tube(.993,.785,.0,1.65,.196,1.652,PLUM,S)
	g.tube(.993,.856,.0,1.591,.109,1.59,GILT,S)
	g.tube(.993,.937,.0,1.454,.111,1.451,REDWOOD,S)
	g.hoop(.993,.981,.0,1.296,.032,1.292,BRONZING,S,Vector3.ZERO,true)
	g.turned("gavel_rest",[[0.,.0],[.356,.0],[.347,.119],[.172,.165],[.142,.527],
		[.2,.685],[.144,.766],[0.,.77]],Vector3(-1.422,.738,.0),Vector3.ONE,BRONZING,S)
	var wood:=group(g,"Gavel",Vector3(-1.422,1.562,.0))
	wood.turned("gavel_handle",[[0.,-.619],[.119,-.6],[.135,-.421],[.091,.0],[.119,.425],[.105,.824],
		[.089,1.373],[.12,1.91],[.145,2.157],[0.,2.226]],Vector3.ZERO,Vector3.ONE,REDWOOD,S,Vector3(0,0,-90.))
	for x:float in [-.55,.617,1.876,2.048]:wood.tube(x,.0,.0,.275,.109,.274,BRONZING,S,SIDE)
	wood.turned("gavel_head",[[0.,-.572],[.389,-.572],[.47,-.542],[.491,-.413],[.394,-.336],[.437,-.25],
		[.433,.25],[.394,.336],[.491,.413],[.47,.542],[.389,.572],[0.,.572]],
		Vector3(2.415,0,0),Vector3.ONE,WALNUT,S)
	wood.tube(2.415,.0,.0,.901,.44,.903,BRONZING,S)
	for side in [-1.,1.]:
		wood.tube(2.415,side*.23,.0,.922,.062,.919,POLISHED,C)
		wood.tube(2.415,side*.431,.0,.997,.052,.992,BRONZING,S)
	wood.star(2.416,.0,.457,.296,.298,.031,GILT,S)
	wood.flush()
	_gavel=wood.parent

func _bidders(g:Geo,w:float,d:float,front:bool) -> void:
	plinth(g,w,d,.316,PLUM,WINE,BRONZING)
	var c:=w/3.
	for i in 3:
		var x:float=(i-1)*c
		var tone:String=["97b2c9","e3c8bd","70879f"][i]
		var waist:String=[FAN,ORCHID,LAPIS][(i+int(front))%3]
		var face:=(-19.+i*6.) if front else -22.+i*16.
		var pos:float=x
		g.push(pos,.308,0)
		g.soft(.0,.089,.0,c*.84,.262,d*.79,WINE,F)
		g.soft(.0,.441,-.452,c*.858,.891,.242,CURTAIN,F,Vector3(-6.,0.,0.))
		for side in [-1.,1.]:
			g.soft(side*c*.393,.312,.067,.119,.29,d*.664,REDWOOD,S)
			g.orb(side*c*.386,.391,.45,.128,.136,.132,GILT,S)
		var seat:=g
		g=group(seat,"Bidder",Vector3.ZERO,Vector3(.0,face,.0))
		_birds.append([g.parent,g.parent.transform,float(i)+2.68*int(front)])
		for s in [-1.,1.]:
			g.orb(s*.139,.291,.347,.18,.111,.271,AMBER,S)
			leaf(g,s*.252,.491,.097,.207,.399,.219,tone,Vector3(0,0,s*23.))
		g.orb(0,.534,.071,.691,.711,.553,waist,S)
		g.orb(.0,.562,.297,.361,.472,.196,IVORY,S)
		g.orb(.0,.954,.077,.725,.669,.696,tone,S)
		g.push(0,.817,.329,Vector3(-24.,0.,0.))
		g.cone(0,.072,.113,.246,.373,.159,APRICOT,S,FRONT)
		g.pop()
		for side in [-1.,1.]:
			g.orb(side*.202,1.054,.336,.123,.143,.136,INK,S)
			g.orb(side*.2-.013,1.091,.395,.039,.042,.031,MILK,L)
			g.pennant(side*.107,.664,.378,.128,.211,.086,CURTAIN,S,Vector3(.0,.0,side*90.))
		if i==1:
			g.hoop(.213,1.064,.386,.225,.029,.229,GILT,S,FRONT,true)
			g.tube(.0,1.229,.078,.686,.089,.681,JET,S)
			g.tube(.0,1.384,.076,.461,.292,.457,JET,S)
			g.tube(.0,1.309,.078,.466,.071,.468,GILT,S)
		elif i==2:
			g.orb(-.054,1.246,.068,.47,.199,.442,ORCHID,F)
			leaf(g,-.259,1.351,.067,.16,.291,.079,GILT,Vector3(-21.,.0,25.))
		else:
			g.gem(.0,1.273,.046,.412,.208,.418,FAN,S)
			g.tube(.0,1.271,.041,.414,.069,.418,BRONZING,S)
		g.flush()
		g=seat
		var sign:=group(g,"Bid paddle",Vector3(-.349,.562,.294),Vector3(-38.,0.,13.))
		sign.tube(.0,.289,.0,.052,.571,.049,BRONZING,M)
		sign.tube(.0,.616,.0,.427,.093,.426,GILT,S,FRONT)
		sign.tube(.0,.616,.034,.369,.079,.369,waist,S,FRONT)
		sign.box(.0,.616,.081,.174,.169,.037,BID,S,Vector3(.0,.0,45.))
		sign.flush()
		_paddles.append([sign.parent,sign.parent.transform,float(i)+2.68*int(front)])
		g.pop()

func _lots(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.651,WALNUT,FAN,BRONZING)
	g.push(-1.516,.633,.0)
	_gramophone(g)
	g.pop()
	g.push(1.078,.72,.0,Vector3(-17.,0.,0.))
	for i in 2:
		var dia:=1.811 if i==0 else .727
		var x:=.496 if i==0 else -.933
		g.push(x,dia*.5,.0)
		g.hoop(0,0,0,dia,.114,dia,JET,S,FRONT,true)
		g.hoop(0,0,0,dia*.947,.073,dia*.947,GILT,S,FRONT,true)
		for k in 10:
			var a:=TAU*k/10.
			g.rod(Vector3.ZERO,Vector3(dia*.434*cos(a),dia*.434*sin(a),0),.029,GILT,M)
		g.tube(.0,.0,.0,.135,.238,.137,BRONZING,S,FRONT)
		g.pop()
	g.rod(Vector3(.489,.912,.0),Vector3(.48,2.158,.0),.101,CURTAIN,S)
	g.rod(Vector3(.49,2.112,-.443),Vector3(.489,2.112,.444),.082,REDWOOD,S)
	g.wire(PackedVector3Array([Vector3(.506,1.956,.0),Vector3(-.661,1.986,0),Vector3(-.873,.791,.0),Vector3(-.933,.362,0)]),.118,CURTAIN,S,15)
	g.soft(-.247,1.871,.0,.554,.121,.416,REDWOOD,S)
	g.pop()

func _gramophone(g:Geo) -> void:
	g.soft(.0,.261,.0,1.684,.493,1.223,REDWOOD,S)
	g.box(.0,.38,.0,1.714,.066,1.271,GILT,M)
	var disk:=group(g,"Shellac",Vector3(.121,.531,.0))
	disk.tube(.0,.0,.0,1.086,.117,1.076,JET,S)
	disk.tube(.0,.071,.0,.327,.074,.323,CURTAIN,S)
	disk.box(.035,.117,.0,.091,.041,.038,GILT,S)
	disk.flush()
	spin(disk,Vector3.UP,2.4)
	g.wire(PackedVector3Array([Vector3(-.65,.494,-.21),Vector3(-.723,1.09,-.219),Vector3(-.63,1.45,-.191),Vector3(-.12,1.477,-.177)]),.127,BRONZING,S,10)
	g.push(-.18,1.46,-.18,Vector3(37.,19.,-63.))
	g.turned("gramophone",[[.061,0],[.112,.252],[.188,.476],[.342,.772],[.561,.948],[.702,.982],
		[.692,1.039],[.497,.976],[.299,.811],[.124,.507],[.06,.278],[.026,.072]],Vector3.ZERO,Vector3.ONE,GILT,S)
	g.hoop(.0,1.028,.0,1.472,.087,1.468,POLISHED,S,Vector3.ZERO,true)
	for j in 10:
		var a:float=j*TAU/10
		g.rod(Vector3(.054*cos(a),.269,.054*sin(a)),Vector3(.682*cos(a),1.034,.682*sin(a)),.029,BRONZING,S)
	g.pop()

func _clock(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.574,PLUM,WALNUT,BRONZING)
	g.soft(.0,1.632,-.277,2.23,2.272,1.293,REDWOOD,S)
	g.soft(0,1.376,.356,1.431,1.317,.141,JET,F)
	for s in [-1.,1.]:
		baluster(g,s*.921,.513,.493,.371,2.031,BRONZING)
		g.orb(s*.931,2.644,.406,.289,.287,.298,GILT,S)
	g.soft(0,.607,.556,2.437,.145,.476,BRONZING,S)
	var pendulum:=group(g,"Foucault",Vector3(.0,2.217,.638))
	pendulum.tube(0,-.636,.0,.069,1.197,.068,GILT,M)
	pendulum.orb(0,-1.19,.0,.491,.488,.219,GILT,C)
	pendulum.flush()
	sway(pendulum,Vector3.BACK,14.39,3.766)
	g.push(0,2.557,.286,Vector3(-39.,0.,0.))
	g.tube(0,.0,.0,2.226,.368,2.224,WALNUT,S,FRONT)
	g.tube(0,0,.152,2.133,.156,2.132,POLISHED,S,FRONT)
	g.tube(0,0,.254,1.871,.062,1.873,SILK,F,FRONT)
	for k in 12:
		var a:float=TAU*k/12.
		g.box(.822*cos(a),.822*sin(a),.307,.138,.061,.036,WALNUT,M,Vector3(0,0,rad_to_deg(a)))
	for i in 2:
		var hand:=group(g,"Minute hand",Vector3(.0,.0,.324+.04*i),Vector3(0,0,51.-116.*i))
		hand.box(0,.279-i*.094,0,.068+i*.031,.739-i*.158,.062,JET,S)
		hand.flush()
		spin(hand,Vector3.BACK,-.1811 if i==0 else -.0151)
	g.orb(.0,.0,.422,.164,.167,.119,CURTAIN,S)
	g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,PLUM,FAN,BRONZING,.641)
	g.valance(0,.577,d*.47,w,.434,.154,WINE)
	for j in 3:
		var x:float=(j-1)*w*.319
		goods.push(x,.621,0)
		var c:String=[LAPIS,MINT,CURTAIN][(index+j)%3]
		var h:=1.14 if j==1 else .879
		goods.tube(.0,.091,.0,.71,.171,.712,BRONZING,S)
		goods.tube(.0,.193,.0,.617,.113,.615,GILT,S)
		goods.turned("egg",[[0,.0],[.246,.024],[.388,.25],[.407,.448],[.324,.666],[.191,.845],[.0,.909]],
			Vector3(0,.223,.0),Vector3(.916,h,.923),c,V)
		goods.hoop(.0,.223+.428*h,.0,.784,.078,.783,BRONZING,S,Vector3.ZERO,true)
		for k in 7:
			var a:float=k*TAU/7.
			goods.gem(.358*cos(a),.224+.422*h,.358*sin(a),.113,.149,.115,POLISHED,M,FRONT)
		goods.gem(.0,.227+.899*h,.0,.144,.143,.145,GILT,S)
		goods.pop()
