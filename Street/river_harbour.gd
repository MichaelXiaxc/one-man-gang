extends "res://river_set.gd"

## Harbour at blue hour. The water extends under the quay, so the moving
## ice tongue can be cut away, turned or removed without a second deck.
const RUST:="ae4027"
const OIL:="172943"
const PORT:="d8412e"
const FLARE:="f6732b"
const RESCUE:="ff9527"
const NAVY:="224464"
const BOILER:="30536d"
const RUBBER:="1a2531"
const DAWN:="ffb456"
const ICE:="a6dcec"
const SNOW_CAP:="e1f4fc"
const GLACIER:="6eb2cd"
const FROST:="5b99c6"
const SEA:="185881"
const ROPE:="c19465"
const FISH:="4488a3"
const BELLY:="c1e1dd"

func edge(g:Geo) -> void:
	# Separate wharfs line the basin. No posts or fenders intrude into
	# x -8..9, z -5.2..4.45, including on the side that receives the floe.
	for origin in [Vector3(.5,0,-5.243),Vector3(.5,0,4.493)]:
		g.push(origin.x,0,origin.z)
		_wharf(g,17.042,origin.z>0.)
		g.pop()
	for side:float in [-1.,1.]:
		var x:float=-8.046 if side<0. else 9.046
		g.push(x,0,-.375,Vector3(0,-90.*side,0))
		_wharf(g,9.665,false)
		g.pop()
		_outer_quay(g,side)
	for j in 22:
		var x:float=(j-10.5)*1.141
		for s in [-1.,1.]:
			var z:=8.163 if s>0 else -7.483
			g.box(x,-.113,z,1.105,.331,.156,TIMBER)
			g.box(x,.053,z,1.103,.066,.164,ROPE)
			if (j+1)%3==0:
				_post(g,x,.052,z+s*.112,.313)
		if j%3==0:
			_tyre(g,x,-.041,8.338,.567)
		if j%4==1:
			_line(g,x,.118,8.436,.602)
	# A shrimp trawler swings gently in its berth beyond the northern path.
	var boat:=group(g,"Trawler",Vector3(-2.891,-.243,-8.827),Vector3(0,-1.,0))
	_trawler(boat)
	boat.flush()
	sway(boat,Vector3.BACK,.913,1.416,1.24,Vector3(.049,.054,.012))
	# Icebergs, a floating can buoy and two seals in the outer roadstead.
	for i in 11:
		var x:float=2.234+i*.873
		var z:float=-9.897+.804*cos(i*1.873)
		_berg(g,x,-.234,z,rng.randf_range(.721,1.659),rng.randf_range(.291,.967))
	var buoy:=group(g,"Floating buoy",Vector3(4.432,-.302,-8.717))
	_buoy(buoy)
	buoy.flush()
	sway(buoy,Vector3.BACK,6.7,1.91,.41,Vector3(.041,.062,.027))
	for i in 7:
		var x:float=-11.982+i*.967
		_berg(g,x,-.286,9.312+.61*cos(i*2.11),rng.randf_range(.489,1.48),rng.randf_range(.169,.514))
	_seals(g)
	var tender:=group(g,"Dory",Vector3(5.891,-.211,9.662),Vector3(0.,-3.633,0.))
	_hull(tender,6.091,1.804,.873,PORT)
	for j in 3:tender.box((j-1)*1.024,.201,0,.401,.084,1.536,MAPLE)
	_line(tender,-.571,.231,-.261,.597)
	tender.box(-2.461,.324,0,.736,.537,.85,BOILER,S)
	tender.box(-2.571,.641,0,.601,.124,.675,RUST,S)
	_lifering(tender,1.39,.302,-.102,.96,Vector3.ZERO)
	for side in [-1.,1.]:
		tender.rod(Vector3(-.872,.243,.593*side),Vector3(.834,.388,-.421*side),.06,ROPE,S)
		tender.orb(.912,.362,-.537*side,.579,.088,.163,MAPLE,S,Vector3(0,31.*side,0))
	tender.flush()
	sway(tender,Vector3.RIGHT,2.784,1.89,.47,Vector3(.074,.06,.022))
	motes(g,SNOW,Vector3(0,4.115,.287),Vector3(29.,1.811,20.),204,.022,.074,5.359)
	light(-5.101,1.614,-7.521,"ffb763",2.211,4.421)
	light(11.31,2.037,-5.621,"ffac5a",2.242,4.12)
	light(-10.263,2.341,-5.141,"ffb85d",2.203,4.222)
	light(.617,1.041,8.413,"ffc179",1.438,3.11)

func _wharf(g:Geo,w:float,flip:bool) -> void:
	g.push(.0,.0,.0,Vector3(0,180. if flip else 0.,0))
	var n:=roundi(w/.572)
	for i in n:
		var x:float=(i+.5)*w/n-w*.5
		g.box(x,-.136,-.072,w/n-.013,.359,.205,"815546" if i%4==0 else "6e4a3b")
		g.box(x,.051,-.074,w/n-.009,.045,.214,ROPE if i%3!=0 else MAPLE)
		if i%5==0:
			g.box(x,-.103,-.069,.133,.392,.212,BOILER,M)
			g.tube(x,.106,-.071,.088,.059,.091,STEEL,M)
		if i%7 in [0,1,4]:
			g.orb(x,.052,-.078,.497,.079,.213,SNOW_CAP)
	g.pop()

func _outer_quay(g:Geo,side:float) -> void:
	var x:=12.774*side
	for k in 12:
		var z:float=(k-5.5)*1.281+.341
		g.box(x,-.119,z,.367,.338,1.238,TIMBER)
		g.box(x,.055,z,.372,.071,1.237,ROPE)
		if k%3==1:_post(g,x,.059,z,.436)
		if k%3==2:_tyre(g,x+.211*side,-.038,z,.729,Vector3(90.,90.,0.))
		if k%2==0:_berg(g,x+1.143*side,-.247,z+.329,.726+.767*rng.randf(),.266+absf(sin(float(k)*1.31))*.389)
		else:
			g.tube(x+side*.361,-.108,z+.26,.317,.569,.339,TIMBER)
			g.orb(x+side*.361,.193,z+.26,.371,.119,.398,SNOW_CAP)
	for k in 2:
		var z:float=-3.827+k*6.612
		g.tube(x,.852,z,.074,1.711,.072,STEEL,M)
		g.tube(x,.259,z,.146,.418,.147,FLARE,S)
		g.rod(Vector3(x,1.688,z),Vector3(x+side*.446,1.811,z),.061,STEEL)
		g.soft(x+side*.478,1.755,z,.421,.221,.354,OIL,S)
		g.box(x+side*.469,1.621,z,.389,.102,.306,DAWN,N)
		g.orb(x+side*.469,1.865,z,.448,.094,.349,SNOW_CAP)

func _post(g:Geo,x:float,y:float,z:float,h:float) -> void:
	g.tube(x,y+h*.371,z,.231,h*1.27,.23,TIMBER)
	g.tube(x,y+h*.779,z,.263,h*.22,.262,BOILER,M)
	g.orb(x,y+h*1.046,z,.262,h*.213,.275,SNOW_CAP)
	for k in 2:g.hoop(x,y+.098+k*.061,z,.298,.073,.295,ROPE,0)

func _line(g:Geo,x:float,y:float,z:float,d:float) -> void:
	for k in 4:
		g.hoop(x+.036*sin(float(k)*2.12),y+.064*k,z,d-k*.017,.074,d-k*.026,ROPE,0,Vector3(0,k*16.,0.))

func _tyre(g:Geo,x:float,y:float,z:float,d:float,r:=FRONT) -> void:
	g.push(x,y,z,r)
	g.hoop(0,0,0,d,d*.298,d,RUBBER,0)
	g.hoop(0,.017,0,d*.843,d*.276,d*.842,"293849",0)
	g.pop()

func _lifering(g:Geo,x:float,y:float,z:float,d:float,r:=FRONT) -> void:
	g.push(x,y,z,r,Vector3.ONE*d)
	g.hoop(0,0,0,1.,.188,1.,FLARE,S)
	for k in 4:
		var a:=TAU*k/4.+.06
		g.soft(.433*cos(a),0,.433*sin(a),.171,.213,.18,SNOW_CAP,S,Vector3(0,-rad_to_deg(a),0))
	g.pop()

func _berg(g:Geo,x:float,y:float,z:float,d:float,h:float) -> void:
	g.push(x,y,z,Vector3(0,rng.randf_range(-33.,37.),0))
	g.gem(0,h*.139,0,d*1.201,h*.648,d,GLACIER,V)
	g.gem(0,h*.512,0,d*.915,h*.226,d*.784,ICE,S)
	g.gem(0,h*.626,0,d*.869,h*.119,d*.732,SNOW_CAP)
	g.pop()

func _buoy(g:Geo) -> void:
	g.tube(0,.144,0,.682,.307,.679,PORT,S)
	g.hoop(0,.069,0,.811,.168,.811,RUBBER)
	g.cone(0,.497,0,.622,.493,.617,PORT,S)
	g.tube(0,.711,0,.269,.247,.265,IVORY,S)
	g.orb(0,.909,0,.271,.357,.259,FLARE,L)
	g.hoop(0,1.081,0,.184,.037,.186,OIL,M,FRONT)

func _hull(g:Geo,length:float,beam:float,h:float,paint:String) -> void:
	# Loft four longitudinal rails over frames that taper into a high bow.
	var frames:=[Vector3(-.5,.321,.167),Vector3(-.431,.438,.241),Vector3(-.283,.494,.281),
		Vector3(.162,.491,.216),Vector3(.326,.393,.261),Vector3(.448,.211,.351),Vector3(.5,.018,.403)]
	var tag:="river_hull"
	if not g.assets.has(tag):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var prior:=[]
		for frame:Vector3 in frames:
			var section:=[Vector3(frame.x,frame.z,-frame.y),Vector3(frame.x,frame.z,frame.y),
				Vector3(frame.x*.94,-.22,frame.y*.732),Vector3(frame.x*.94,-.22,-frame.y*.732)]
			if prior.is_empty() or is_equal_approx(frame.x,.5):
				g._quad(st,section[0],section[1],section[2],section[3])
			if not prior.is_empty():
				for i in 4:
					g._quad(st,prior[i],section[i],section[(i+1)%4],prior[(i+1)%4])
			prior=section
		g.assets[tag]=st.commit()
	g._put(tag,S,Vector3.ZERO,Vector3(length,h,beam),paint,Vector3.ZERO)
	g.soft(-.065*length,h*.258,0,.624*length,.09,.847*beam,"986142")
	for side:float in [-1.,1.]:
		for j in range(1,frames.size()):
			var a:Vector3=frames[j-1]
			var b:Vector3=frames[j]
			var start:=Vector3(a.x*length,a.z*h,a.y*beam*side)
			var end:=Vector3(b.x*length,b.z*h,b.y*beam*side)
			g.rod(start,end,.084,SNOW_CAP,S)
			g.rod(start+Vector3.DOWN*.116,end+Vector3.DOWN*.116,.062,DAWN,S)
			if j>1:
				g.rod(start,start+Vector3.UP*.211,.034,STEEL,M)
				g.rod(start+Vector3.UP*.211,end+Vector3.UP*.211,.039,OIL,M)
		g.rod(Vector3(-.498*length,.174*h,-beam*.317),Vector3(-.498*length,.174*h,beam*.317),.083,ICE,S)

func _trawler(g:Geo) -> void:
	_hull(g,8.592,2.232,1.471,FLARE)
	for i in 4:
		var x:float=-2.772+i*1.539
		g.rod(Vector3(x,.631,1.052),Vector3(x,.097,1.161),.043,ROPE)
		_tyre(g,x,.127,1.156,.559)
	# Galley, brass whistle and swept railings.
	g.push(-1.713,.462,-.047)
	g.soft(0,.447,0,2.321,.949,1.626,IVORY)
	g.box(0,.142,0,2.348,.173,1.672,PORT,S)
	for k in 4:
		var x:float=(k-1.5)*.511
		g.soft(x,.579,.819,.436,.428,.109,OIL,S)
		g.soft(x,.59,.886,.322,.322,.049,DAWN,L)
		g.box(x,.641,.933,.327,.026,.028,ROPE)
	g.soft(0,.983,0,2.527,.243,1.823,NAVY,S)
	g.soft(0,1.117,0,2.504,.153,1.826,SNOW_CAP)
	g.tube(-.607,1.458,-.093,.341,.649,.348,PORT,S)
	g.tube(-.607,1.818,-.093,.431,.157,.435,OIL,M)
	g.steam(-.607,1.887,-.093,.851,1.528)
	g.box(.593,1.243,.211,.412,.174,.419,BOILER,M)
	g.orb(.598,1.424,.213,.271,.331,.263,DAWN,L)
	g.pop()
	g.tube(.408,1.682,.017,.129,2.741,.122,RESCUE,S)
	g.rod(Vector3(-.189,1.727,.023),Vector3(1.041,1.727,.023),.075,OIL,M)
	g.rod(Vector3(.408,1.908,.029),Vector3(2.849,.631,.485),.034,ROPE)
	g.rod(Vector3(.408,2.122,.029),Vector3(-.744,1.614,.192),.027,ROPE)
	for k in 4:
		g.box(.418,.945+.359*k,.027,.176,.073,.193,PORT,S)
	g.orb(1.042,1.724,.055,.189,.193,.178,DAWN,L)
	g.orb(-.203,1.724,.055,.194,.192,.172,DAWN,L)
	_line(g,1.337,.44,.476,.764)
	crate(g,2.441,.428,-.06,1.012,.612,1.045,MAPLE,TIMBER,Vector3(0,12.,0))
	_lifering(g,2.391,1.081,-.047,.953,Vector3.ZERO)
	g.tube(3.468,.649,0,.15,.489,.152,STEEL)
	g.orb(3.468,.913,0,.247,.281,.24,PORT,L)

func _seals(g:Geo) -> void:
	var floe:=group(g,"Seal floe",Vector3(-2.171,-.22,9.674),Vector3(0,-8.,0))
	floe.gem(0,.014,0,4.933,.478,2.838,GLACIER,V)
	floe.gem(0,.218,0,4.167,.191,2.481,SNOW_CAP)
	for i in 2:
		var scale0:=1. if i==0 else .699
		floe.push(-.407+1.206*i,.326,.076,Vector3(0,-31.+i*28.,0),Vector3.ONE*scale0)
		_seal(floe,i==1)
		floe.pop()
	floe.flush()
	sway(floe,Vector3.BACK,2.05,1.673,.383,Vector3(.075,.054,.014))

func _seal(g:Geo,baby:bool) -> void:
	var fur:=SNOW_CAP if baby else "7396ad"
	var flipper:=ICE if baby else "4b687f"
	g.orb(.0,.327,.116,.992,.614,1.359,fur,0,Vector3(-7.,0,0))
	g.orb(.0,.373,-.086,.773,.529,1.117,"c8dddf")
	for side in [-1.,1.]:
		g.orb(side*.534,.164,.067,.313,.191,.712,flipper,0,Vector3(0,side*39.,0))
		g.orb(side*.142,.368,.842,.204,.119,.512,flipper,0,Vector3(-31.,side*31.,0))
	var head:=group(g,"Harbour watch",Vector3(0,.702,-.328),Vector3(-66.,0.,0.))
	head.orb(.0,0,0,.927,.821,.863,fur)
	for s in [-1.,1.]:
		head.orb(.223*s,.063,.346,.109,.127,.086,INK,S)
		head.orb(.224*s-.014,.083,.383,.033,.039,.024,IVORY,L)
		head.orb(.109*s,-.088,.366,.285,.205,.184,SNOW_CAP)
		for j in 3:head.rod(Vector3(s*.176,-.086,.433),Vector3(s*.414,-.031-.069*j,.372),.011,BOILER)
	head.orb(0,-.026,.469,.162,.105,.078,OIL,S)
	head.flush()
	sway(head,Vector3.UP,17.2,2.11,.8 if baby else 2.4)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	g.shade(0,.012,.027,w*1.33,d*1.57,.691)
	match index:
		0:_shack(g,w,d)
		1:_crane(g,w,d)
		2:_lighthouse(g,w,d)

func _shack(g:Geo,w:float,d:float) -> void:
	g.box(0,.159,0,w,.318,d,BOILER)
	g.box(0,.314,0,w-.059,.136,d-.081,TIMBER)
	g.box(0,1.158,-.121,w-.224,1.677,d-.325,RUST)
	for i in 15:
		var x:float=(i-7)*(w-.281)/15.
		g.box(x,1.178,d*.402,(w-.33)/15.-.014,1.629,.085,PORT if i%3==0 else RUST)
	for side in [-1.,1.]:
		g.box(side*(w*.5-.161),1.216,d*.407,.121,1.771,.187,IVORY)
		g.box(side*.839,1.221,d*.42,.987,.826,.144,IVORY,S)
		g.box(side*.839,1.228,d*.456,.84,.719,.074,OIL)
		g.box(side*.839,1.231,d*.476,.787,.66,.053,DAWN,L)
		g.box(side*.839,1.235,d*.49,.059,.669,.036,RUST)
		g.box(side*.839,1.232,d*.49,.804,.054,.034,RUST)
		g.box(side*.839,.774,d*.494,1.126,.097,.171,SNOW_CAP)
	# A snow-loaded pitched roof topped with a pair of silver fish.
	for side:float in [-1.,1.]:
		g.push(0,2.167,side*d*.261-.107,Vector3(side*22.,0,0))
		g.soft(0,0,0,w+.128,.244,d*.597,NAVY)
		g.soft(0,.147,0,w+.076,.217,d*.602,SNOW_CAP)
		for k in 9:
			var x:float=(k-4)*w*.107
			g.orb(x,.127,side*d*.272,.516,.264,.303,ICE if k%4==0 else SNOW_CAP)
			if k%3!=0:
				g.cone(x,-.051,side*d*.287,.089,.384,.087,ICE,V,Vector3(180.,0,0))
		g.pop()
	g.push(.0,2.562,.594,Vector3(-31.,0,0))
	g.soft(0,0,0,2.219,.801,.159,NAVY,S)
	g.box(0,-.313,.084,2.089,.042,.043,RESCUE)
	_fish(g,0,.053,.166,1.706,"6cbccb",Vector3(-12.,0.,0.))
	g.pop()
	g.box(-1.184,2.489,-.419,.393,.918,.457,RUST)
	g.box(-1.184,2.932,-.419,.498,.223,.568,BOILER,M)
	g.box(-1.184,3.047,-.419,.507,.017,.569,SNOW_CAP)
	g.steam(-1.184,3.05,-.42,.933,1.61)
	g.tube(1.36,1.933,1.034,.088,.562,.093,OIL)
	g.cone(1.36,1.794,1.031,.477,.261,.48,BOILER,S)
	g.orb(1.36,1.599,1.034,.263,.271,.26,DAWN,N)
	_lifering(g,-.042,1.089,d*.504,.669)

func _crane(g:Geo,w:float,d:float) -> void:
	g.soft(0,.132,0,w,.264,d,NAVY,S)
	g.soft(0,.273,0,w-.085,.196,d-.071,RESCUE,S)
	for k in 13:
		g.box((k-6)*w*.072,.274,d*.487,.121,.169,.054,OIL,0,Vector3(0,0,-27.))
	# The jib sits diagonally on a narrow pier, clear of the eastern route.
	g.push(.031,.056,.013,Vector3(0,-37.,0),Vector3(.704,.892,.704))
	g.tube(.718,.592,-.066,1.77,.577,1.763,NAVY,S)
	g.tube(.718,.873,-.066,1.826,.187,1.819,RUST,S)
	g.soft(.729,1.339,-.083,1.535,.861,1.479,RESCUE,S)
	g.box(.719,1.541,.674,1.135,.401,.091,BOILER)
	g.box(.741,1.55,.72,.943,.284,.038,DAWN,L)
	g.box(.718,1.53,.754,.058,.38,.067,OIL,M)
	g.soft(.696,1.847,-.079,1.716,.182,1.594,BOILER,S)
	g.soft(.698,1.943,-.069,1.721,.126,1.596,SNOW_CAP)
	g.box(1.227,2.124,-.063,.179,.388,.175,BOILER,M)
	g.orb(1.231,2.367,-.064,.236,.266,.224,PORT,L)
	for side:float in [-1.,1.]:
		var z:=side*.278-.109
		g.rod(Vector3(.034,1.521,z),Vector3(-1.437,2.696,z),.137,RESCUE,S)
		g.rod(Vector3(.337,2.571,z),Vector3(-1.437,2.696,z),.134,RESCUE,S)
		g.rod(Vector3(.034,1.521,z),Vector3(.337,2.571,z),.127,RUST,S)
		g.rod(Vector3(.335,2.571,z),Vector3(1.181,1.997,z),.079,OIL,M)
		g.rod(Vector3(-.583,1.991,z),Vector3(-.81,2.66,z),.093,RESCUE,S)
		g.tube(-1.429,2.698,z,.397,.117,.394,OIL,M,FRONT)
		g.tube(-1.429,2.698,z,.237,.16,.241,FLARE,S,FRONT)
		g.rod(Vector3(-1.431,2.687,z),Vector3(-1.245,1.165,z),.024,OIL,M)
	var sling:=group(g,"Fish sling",Vector3(-1.326,2.633,.247))
	for s in [-1.,1.]:
		sling.rod(Vector3(0,0,0),Vector3(s*.437,-1.459,0),.027,TIMBER)
	sling.rod(Vector3(0,0,0),Vector3(0,-1.11,0),.034,ROPE)
	sling.bend(Vector3(0,-1.161,0),Vector3(.119,0,0),Vector3(0,.154,0),.061,4.742,.043,STEEL,C,9)
	sling.soft(0,-1.627,.114,1.096,.333,1.229,"896748")
	sling.box(0,-1.427,.141,1.094,.078,1.228,ROPE)
	sling.soft(0,-1.409,.108,.974,.092,1.157,SNOW_CAP)
	_fish(sling,.0,-1.241,.122,.968,FISH,Vector3(-49.,-21.,0))
	sling.flush()
	sway(sling,Vector3.RIGHT,7.473,1.643,1.47)
	g.pop()

func _lighthouse(g:Geo,w:float,d:float) -> void:
	g.soft(0,.231,0,w,.462,d,BOILER)
	g.soft(0,.487,0,w-.031,.137,d-.141,SNOW_CAP)
	g.push(-.164,.059,-.069,Vector3.ZERO,Vector3(.751,.889,.751))
	g.tube(.212,.692,.042,2.681,.356,2.651,NAVY)
	g.tube(.212,.914,.042,2.434,.164,2.426,FLARE,S)
	g.push(.212,.997,.042)
	# Alternating bands follow the taper instead of a stack of cylinders.
	for j in 3:
		var r0:=.945-j*.124
		var r1:=r0-.124
		g.turned("river_tower_"+str(j),[[0.,0.],[r0,0.],[r1,.616],[0.,.616]],Vector3(0,.611*j,0),Vector3.ONE,
			IVORY if j%2==0 else PORT,S)
	for j in 3:
		var a:float=-.767+j*.783
		g.push(.839*sin(a),.547,.839*cos(a),Vector3(0,rad_to_deg(a),0))
		g.soft(0,0,0,.238,.361,.123,NAVY)
		g.box(0,0,.069,.158,.242,.044,DAWN,L)
		g.pop()
	g.tube(0,1.884,0,1.876,.146,1.869,BOILER,S)
	g.hoop(0,2.291,0,1.812,.065,1.812,IVORY,S,Vector3.ZERO,true)
	for k in 10:
		var a:float=TAU*k/10
		g.tube(.871*sin(a),2.11,.871*cos(a),.037,.399,.037,STEEL,M)
	g.tube(0,2.015,0,1.031,.121,1.031,PORT,S)
	for k in 4:
		var a:float=TAU*k/4.
		g.tube(.438*sin(a),2.391,.438*cos(a),.048,.723,.051,OIL,M)
	g.orb(0,2.407,0,.457,.459,.473,DAWN,N)
	var prism:=group(g,"Rotating lens",Vector3(0,2.384,0))
	prism.tube(0,0,.241,.474,.306,.479,RESCUE,S,FRONT)
	prism.tube(0,0,.434,.437,.141,.432,DAWN,L,FRONT)
	prism.orb(0,0,.536,.383,.381,.178,"ffde92",N)
	prism.tube(0,0,-.351,.534,.147,.536,BOILER,S,FRONT)
	prism.flush()
	spin(prism,Vector3.UP,1.523)
	g.tube(0,2.753,0,1.126,.125,1.129,PORT,S)
	g.cone(0,2.947,0,1.471,.349,1.468,PORT,S)
	g.hoop(0,2.797,0,1.529,.084,1.534,SNOW_CAP,S,Vector3.ZERO,true)
	g.tube(0,3.247,0,.056,.439,.057,OIL)
	g.orb(0,3.486,0,.126,.134,.143,DAWN,L)
	g.pop()
	g.pop()
	for s in [-1.,1.]:
		var x:float=s*w*.381
		g.tube(x,.961,d*.29,.533,.834,.529,RESCUE,S)
		g.tube(x,1.285,d*.29,.563,.176,.564,IVORY,S)
		g.tube(x,1.413,d*.29,.229,.167,.226,BOILER,M)
		_line(g,x,1.517,d*.29,.531)
	light(11.578,3.761,7.549,"ff9954",2.064,4.639)

func _fish(g:Geo,x:float,y:float,z:float,w:float,c:String,r:=Vector3.ZERO) -> void:
	g.push(x,y,z,r,Vector3.ONE*w)
	g.orb(-.074,.017,0,.824,.286,.271,c,S)
	g.orb(-.072,-.038,.012,.786,.206,.254,BELLY,S)
	g.pennant(.354,.018,.003,.369,.277,.11,c,S,Vector3(0,0,-90.))
	g.pennant(-.071,.143,.019,.191,.156,.082,c,S,Vector3(0,0,168.))
	for s in [-1.,1.]:
		g.orb(-.333,.032,s*.106,.092,.089,.042,IVORY)
		g.orb(-.342,.035,s*.129,.049,.051,.027,INK,S)
		for i in 3:g.orb(-.134+.087*i,.064,s*.128,.027,.028,.024,NAVY,S)
	g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	g.soft(0,.141,0,w,.282,d,BOILER)
	g.soft(0,.266,0,w-.065,.171,d-.017,ROPE)
	var n:=maxi(2,roundi(w/1.378))
	for k in n:
		var x:float=(k+.5)*w/n-w*.5
		var diameter:=w/n*.929
		crate(g,x,.338,0,diameter,.374,d*.929,MAPLE,TIMBER)
		goods.soft(x,.649,0,diameter-.082,.133,d*.824,SNOW_CAP)
		for j in 3:
			var z:float=(j-1)*d*.236
			_fish(goods,x,.784,z,diameter*.743,FISH if (j+k+index)%2==0 else FROST,Vector3(-56.,12.*sin(k*1.981+j),0))



