extends "res://expo_set.gd"
## Big top. A cannon, an acrobat's drum and balancing animal statues
## fill the four real corner footprints around the centre ring.
const RED := "c62e38"
const OXBLOOD := "792439"
const BLUE := "21579a"
const SKY := "4d9cd0"
const NAVY := "192e5a"
const CREAM := "ffe1a3"
const LEMON := "ffc04f"
const ROPE := "e7ab6b"
const WOOD := "79422c"

func edge(g:Geo) -> void:
	g.box(0,.033,-8.956,29.6,1.183,2.945,"451831")
	for i in range(-14,14):
		var x:float=i+.5
		if absf(x)<4.13: continue
		g.valance(x,1.042,-8.67,1.022,2.764,.544,RED if i%2==0 else CREAM,Vector3(-31,0,0))
		g.valance(x,2.232,-9.,1.035,.978,.49,BLUE if i%3==0 else RED,Vector3(-43,0,0))
	_entrance(g)
	for s in [-1.,1.]:
		_side(g,s)
		for z in [-7.273,-.864,4.026,8.131]:
			_mast(g,s*13.412,z,2.99 if z<7. else 2.28)
	light(-8.,2.31,-6.02,"ff954c",3.41,5.52)
	light(9.54,2.76,-4.72,"91d6ff",2.8,5.17)
	light(.072,2.7,-6.81,"ffaf50",3.03,4.54)
	light(-9.28,2.71,2.82,"ffdb91",2.369,4.96)
	light(10.21,2.41,6.65,"ffab45",2.337,4.14)
	_apron(g)

func _entrance(g:Geo) -> void:
	g.box(0,.75,-9.276,9.26,1.61,1.37,"5b2136")
	for s in [-1.,1.]:
		g.valance(s*4.164,1.137,-8.568,.961,2.917,.424,RED,Vector3(-39.,0,0))
	g.push(0,1.305,-8.308,Vector3(-23.,.0,.0),Vector3(1.,1.122,.749))
	g.soft(0,.03,.087,8.05,1.67,.357,RED,S)
	g.soft(0,.03,.227,7.76,1.609,.225,"321628",F)
	for s in [-1.,1.]:
		var x:float=s*3.47
		for i in 6:
			var dx:float=x+s*(i-2.5)*.23
			g.orb(dx,.001,.375,.372,2.31,.395,OXBLOOD if i%2 else RED,F,Vector3(0,0,s*(24.1-3.1*i)))
		g.orb(x,.0,.544,1.49,.214,.365,LEMON,S)
		g.tube(x-s*.573,-.403,.744,.105,.741,.096,ROPE,S,Vector3(0,0,-16*s))
		g.cone(x-s*.677,-.73,.741,.23,.381,.222,GOLD,S)
		for i in 4:
			var dx:float=s*(.94+i*.433)
			g.soft(dx,.001,.392,.292,1.43,.296,"722439" if i%2==0 else "8a1b34",F)
		g.rod(Vector3(s*1.02,.158,.679),Vector3(s*2.78,-.473,.679),.074,LEMON,S)
		for i in 6:
			var v:=Vector3(s*(1.04+i*.30),.165-i*.11,.762)
			g.orb(v.x,v.y,v.z,.135,.14,.144,"ffba44",A)
		g.star(s*1.721,.306,.686,.664,.655,.164,"ffc762",S,Vector3(0,0,s*14))
		g.star(s*2.346,.115,.65,.401,.393,.112,"ffc762",S,Vector3(0,0,s*-15))
	g.bend(Vector3(0,-.374,.571),Vector3(4.253,0,0),Vector3(0,1.513,0),.16,PI-.16,.117,GOLD,S,26)
	for i in 31:
		var a:=.16+(PI-.32)*i/30.
		g.orb(4.25*cos(a),1.51*sin(a)-.374,.669,.153,.147,.157,"ffe4a1",A)
	g.star(0,.012,.69,2.718,2.46,.259,RED,S)
	g.star(0,.012,.778,2.432,2.282,.267,LEMON,S)
	g.star(0,.012,.929,1.934,1.789,.227,BLUE,E)
	g.star(0,.012,1.08,1.514,1.441,.233,"ffac45",L)
	g.star(0,.012,1.162,.823,.773,.174,CREAM,L)
	g.pop()

func _mast(g:Geo,x:float,z:float,h:float) -> void:
	g.tube(x,.132,z,.656,.617,.66,OXBLOOD,S)
	g.tube(x,h*.5,z,.202,h,.209,RED,S)
	for j in 5:
		g.tube(x,(j+.47)*h/5.,z,.207,h*.098,.219,CREAM,S)
	g.tube(x,h,z,.421,.132,.412,GOLD,S)
	g.orb(x,h+.192,z,.416,.42,.42,"ffd87f",L)
	g.cone(x,h*.96,z,.411,.666,.416,GOLD,S)

func _side(g:Geo,s:float) -> void:
	var x:float=13.799*s
	g.box(x,.02,.337,2.21,.784,15.76,OXBLOOD)
	g.box(x,.433,.337,1.97,.148,15.77,RED)
	g.box(12.653*s,.135,.346,.182,.32,15.81,CREAM,S)
	g.push(x,.77,.329,Vector3(0,-90.*s,0))
	for i in 15:
		var dx:float=(i-7)*1.061
		g.valance(dx,.066,-.106,1.075,2.38,.369,CREAM if i%2 else RED,Vector3(-54,0,0))
		g.valance(dx,.017,.252,1.075,1.388,.285,BLUE if i%3 else RED,Vector3(-59,0,0))
		g.orb(dx+.53,.18,.923,.159,.167,.176,"ffcc72",A)
		if i%2: g.star(dx,.0,.706,.39,.43,.076,LEMON,S,Vector3(-62,0,0))
	g.pop()
	for j in 3:
		var start:float=[-7.273,-.864,4.026][j]
		var end:float=[-.864,4.026,8.131][j]
		var h:=2.811 if j<2 else 2.319
		var current:=Vector3(x-.462*s,h,start)
		for k in range(1,13):
			var f:=k/12.
			var next:=Vector3(x-.462*s,h-1.35*sin(f*PI),lerpf(start,end,f))
			g.rod(current,next,.042,ROPE,S)
			if k%2:
				g.orb(next.x,next.y,next.z,.176,.179,.176,"ffe48b",A)
			current=next

func _apron(g:Geo) -> void:
	g.box(0,-.371,9.312,29.88,.571,2.311,"5d2032")
	g.box(0,-.011,8.225,25.725,.329,.269,RED,S)
	g.box(0,.173,8.17,25.724,.069,.149,GOLD,S)
	for i in 30:
		var x:float=(i-14.5)*.974
		g.valance(x,.071,9.353,.99,2.411,.334,RED if i%2 else CREAM,TOP)
	# A cable hanging in five arcs, pinned to the box seats.
	for i in 5:
		var x:float=(i-2.)*5.378
		var current:=Vector3(x-2.689,.403,8.59)
		for j in range(1,19):
			var f:=float(j)/18.
			var next:=Vector3(x+(f-.5)*5.378,.43,8.59+.624*sin(f*PI))
			g.rod(current,next,.055,ROPE,S)
			if j%2:
				var yaw:=rad_to_deg(atan2(current.z-next.z,next.x-current.x))
				g.push(next.x,.394,next.z,Vector3(0,yaw,0))
				g.pennant(0,0,.395,.531,.843,.054,BLUE if j%4==1 else RED,F,TOP)
				g.star(0,.043,.245,.274,.246,.047,LEMON,S,TOP)
				g.orb(0,.047,.008,.157,.144,.137,"ffe5a4",A)
				g.pop()
			current=next

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index<2:
		_barrier(g,w,d)
		return
	g.shade(0,.009,0,w*1.31,d*1.38,.87)
	g.soft(0,.126,0,w,.25,d,OXBLOOD,S)
	g.soft(0,.246,0,w-.084,.089,d-.09,LEMON,S)
	g.soft(0,.31,0,w-.183,.096,d-.18,NAVY if index%2 else RED,F)
	for s in [-1.,1.]:
		for t in [-1.,1.]:
			g.star(s*(w*.5-.386),.366,t*(d*.5-.373),.345,.356,.062,GOLD,S,TOP)
	match index:
		2:
			_cannon(g)
		3:
			_drum(g,0,.367,0,3.19,.634,RED)
			_elephant(g)
		4:
			_drum(g,0,.357,.12,2.747,.576,BLUE)
			_seal(g)
		5:
			_drum(g,.07,.36,-.989,2.722,.682,RED)
			_top_hat(g)
			_drum(g,.09,.353,1.239,1.788,.555,BLUE)
			for j in 3:
				g.push((j-1)*.441,.969,1.257,Vector3(-14.,0.,(1-j)*25.))
				_club(g,RED if j%2==0 else BLUE,1.09)
				g.pop()

func _barrier(g:Geo,w:float,d:float) -> void:
	g.box(0,.078,0,w,.151,d,OXBLOOD)
	g.box(0,.42,0,w,.543,d-.05,BLUE)
	var n:=ceili(w/.507)
	for i in n:
		var dx:float=(i+.5)*w/n-w*.5
		g.soft(dx,.446,0,w/n-.019,.488,d,RED if i%2 else CREAM,S)
		g.box(dx,.672,0,w/n,.094,d+.019,RED if i%2 else CREAM,F)
		if i%3==1:g.star(dx,.449,d*.5,.213,.213,.068,BLUE,S)
	g.box(0,.758,0,w,.088,d+.024,GOLD,S)
	g.box(0,.797,0,w,.076,d*.64,RED,E)
	for t in [-1.,1.]:
		g.soft(t*(w*.5-.101),.479,0,.214,.873,d+.061,BLUE,S)
		g.orb(t*(w*.5-.101),.962,0,.225,.225,.225,LEMON,S)

func _drum(g:Geo,x:float,y:float,z:float,d:float,h:float,color:String) -> void:
	g.push(x,y,z)
	g.tube(0,h*.485,0,d*.909,h*.962,d*.909,color,F)
	for at in [.061,h-.061]:
		g.tube(0,at,0,d,.118,d,GOLD,S)
		g.tube(0,at-.026,0,d+.016,.047,d+.016,CREAM)
	g.tube(0,h-.013,0,d*.923,.065,d*.923,CREAM,F)
	g.hoop(0,h+.029,0,d*.882,.046,d*.882,color,S,Vector3.ZERO,true)
	var n:=16 if d>2. else 12
	for i in n:
		var a:=TAU*i/n
		var b:=TAU*(i+1)/n
		var v:=Vector3(cos(a),0,sin(a))*d*.46
		var u:=Vector3(cos(b),0,sin(b))*d*.46
		var down:=Vector3.UP*.103
		var up:=Vector3.UP*(h-.102)
		g.rod(v+(down if i%2 else up),u+(up if i%2 else down),.055,CREAM,S)
		g.orb(v.x,h-.11 if i%2==0 else .11,v.z,.125,.134,.131,LEMON,S)
	g.pop()

func _wheel(g:Geo,x:float,y:float,z:float,size:float) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*size)
	g.hoop(0,0,0,1.684,.263,1.684,WOOD,S,FRONT)
	g.hoop(0,0,.046,1.706,.222,1.706,LEMON,S,FRONT,true)
	for i in 5:
		g.soft(0,0,0,.079,1.49,.163,"c47a37",S,Vector3(0,0,i*36.))
	g.tube(0,0,.04,.411,.262,.411,BLUE,E,FRONT)
	g.tube(0,0,.224,.267,.12,.267,LEMON,S,FRONT)
	g.pop()

func _cannon(g:Geo) -> void:
	# Flared, hollow barrel with a spoked carriage and hemmed star appliqué.
	g.push(-.071,0,0,Vector3(0,-12,0))
	g.soft(0,.59,0,3.12,.4,1.966,"884322",S)
	for s in [-1.,1.]:
		g.soft(-.16,.97,s*.716,2.59,.514,.304,RED,S,Vector3(0,0,4.))
		g.box(0,1.191,s*.73,2.59,.113,.318,GOLD,S,Vector3(0,0,4.))
		_wheel(g,-.297,1.076,s*1.034,.953)
	g.push(0,1.574,.055,Vector3(11,-9,-60))
	var body:=[[0,-1.51],[.34,-1.497],[.592,-1.38],[.706,-1.173],[.741,-1.01],[.687,-.771],
		[.484,.932],[.59,1.232],[.811,1.502],[.831,1.621],[.676,1.621],[.398,.862],[.39,.19],[0,.15]]
	g.turned("cannon",body,Vector3.ZERO,Vector3.ONE,BLUE,E)
	for pair in [[-1.154,1.464],[-.722,1.406],[.698,1.125],[1.102,1.147]]:
		g.tube(0,pair[0],0,pair[1],.119,pair[1],GOLD,S)
	g.turned("cannon_trim",[[.709,-.662],[.694,-.61],[.572,.41],[.56,.411]],Vector3.ZERO,Vector3.ONE,RED,S)
	g.push(0,-.138,0,Vector3(0,-59,0))
	g.star(0,.0,.677,.732,.732,.221,CREAM,S)
	g.pop()
	g.hoop(0,1.628,0,1.739,.242,1.739,LEMON,S)
	g.hoop(0,1.692,0,1.428,.137,1.428,"691d2a")
	g.tube(0,1.493,0,1.296,.178,1.296,INK,K)
	g.orb(0,-1.537,0,.453,.441,.445,GOLD,S)
	g.pop()
	g.pop()

func _elephant(g:Geo) -> void:
	var blue:="78a7c1"
	var body:="5387a5"
	var pink:="df8d7b"
	g.push(0,1.018,.148,Vector3(0,-12.,0))
	g.orb(0,.735,-.41,1.863,1.624,1.902,body)
	g.orb(0,.598,.069,1.914,1.299,1.61,blue)
	for s in [-1.,1.]:
		g.orb(s*.744,.319,.609,.774,.778,.864,body)
		g.orb(s*.761,.305,.862,.646,.697,.669,blue)
		for j in 3:
			g.orb(s*.771+(j-1)*.166,.211,1.152,.129,.18,.114,BONE,S)
		g.orb(s*.557,.826,.611,.472,.988,.528,blue,0,Vector3(-20,0,s*12))
	g.tube(0,1.203,.108,1.934,.256,1.861,RED,S)
	g.tube(0,1.116,.108,1.903,.063,1.898,GOLD,S)
	g.star(0,1.102,1.021,.34,.34,.137,LEMON,S)
	var head:=group(g,"Elephant",Vector3(0,1.739,.484),Vector3(-33,0,-6))
	sway(head,Vector3.BACK,3.76,1.32,1.1)
	for s in [-1.,1.]:
		head.orb(s*.937,.057,-.153,1.347,1.701,.478,body,0,Vector3(0,-s*31.,-s*16.))
		head.orb(s*1.067,.135,.051,.863,1.299,.28,pink,0,Vector3(0,-s*31.,-s*16.))
	head.orb(0,.082,.036,1.979,1.752,1.516,blue)
	for s in [-1.,1.]:
		head.orb(s*.423,.068,.733,.201,.283,.127,INK,S)
		head.orb(s*.395,.129,.804,.075,.084,.059,MILK,L)
		head.orb(s*.613,-.152,.649,.274,.131,.073,pink,S,Vector3(0,s*42.,0))
		head.cone(s*.317,-.397,.748,.171,.514,.171,BONE,S,Vector3(118,0,s*23.))
	head.push(.026,-.102,.758)
	for i in 10:
		var u:float=i/9.
		var radius:float=.442-u*.184
		var a:float=u*2.64
		head.orb(.331*(1.-cos(a)),-.536*sin(a),.487*u,radius,radius*1.16,radius,blue if i%2==0 else "77a3bd")
	head.orb(.677,-.197,.54,.388,.339,.323,blue)
	head.orb(.677,-.137,.659,.206,.149,.105,"396480")
	head.pop()
	head.push(-.187,.823,.196,Vector3(0,0,15.))
	head.cone(0,.347,0,.798,.792,.783,RED,S)
	head.tube(0,.051,0,.832,.126,.814,GOLD,S)
	head.orb(0,.78,0,.29,.301,.304,LEMON,S)
	head.star(0,.329,.276,.281,.275,.077,CREAM,S)
	head.pop()
	head.flush()
	g.pop()

func _seal(g:Geo) -> void:
	var fur:="2c4866"
	g.push(-.232,.936,.357,Vector3(0,5,0))
	g.orb(-.592,.131,.22,1.317,.331,.566,fur,S,Vector3(0,14.,0))
	g.orb(.723,.923,.027,.448,1.566,.49,fur,S,Vector3(2,0,-27))
	g.orb(.043,.564,.023,1.32,1.31,1.32,fur,S)
	g.orb(-.047,.942,.093,.995,1.466,1.06,fur,S,Vector3(0,0,10.))
	g.orb(-.099,.804,.51,.793,1.176,.315,"9cc3cc",S,Vector3(-12,0,5.))
	g.orb(-.096,1.159,0,1.16,.237,1.207,RED,S)
	g.star(-.17,1.113,.619,.358,.335,.116,LEMON,S)
	g.push(-.315,1.67,.141,Vector3(-37,0,-8))
	g.orb(0,0,.032,1.347,1.081,1.215,fur,S)
	for s in [-1.,1.]:
		g.orb(.35*s,.119,.53,.16,.219,.133,INK,S)
		g.orb(.327*s,.167,.593,.051,.066,.047,MILK,L)
		g.orb(.176*s,-.111,.58,.422,.336,.199,"c5dace")
		for j in range(3):
			g.rod(Vector3(s*.247,-.089-j*.032,.649),Vector3(s*.633,-.009-j*.113,.72),.024,CREAM)
	g.orb(0,.012,.688,.269,.195,.169,INK,S)
	g.pop()
	var ball:=group(g,"BalancingBall",Vector3(1.08,2.239,.1),Vector3(-21,0,13))
	ball.orb(0,0,0,1.31,1.31,1.31,RED,Geo.BALL)
	spin(ball,Vector3.UP,1.59)
	ball.flush()
	g.pop()

func _top_hat(g:Geo) -> void:
	g.push(.04,1.034,-.864,Vector3(-22.,0.,7.))
	g.turned("hat",[[0,0],[.717,0],[.752,.025],[.803,1.126],[.743,1.14],[.63,.289],[0,.28]],Vector3.ZERO,Vector3.ONE,INK,S)
	g.turned("hat_band",[[.791,.617],[.806,.642],[.82,.964],[.794,.993]],Vector3.ZERO,Vector3.ONE,RED,S)
	g.tube(0,.381,0,1.403,.055,1.403,INK,K)
	g.hoop(0,1.126,0,1.689,.083,1.689,GOLD,S,Vector3.ZERO,true)
	g.hoop(0,1.062,0,2.283,.197,2.283,NIGHT,S)
	g.hoop(0,1.056,0,2.106,.177,2.106,INK,S)
	g.star(0,.796,.751,.402,.397,.118,LEMON,S)
	for j in range(5):
		var spray:=group(g,"SpringStar",Vector3(0,.719,0),Vector3(0,8*j,(j-2)*28.))
		var h:float=2.11-.247*absf(j-2.)
		spray.rod(Vector3.ZERO,Vector3(0,h,0),.044,BRASS,M)
		spray.star(0,h,0,.712,.722,.183,LEMON if j%2==0 else RED,L if j==2 else S,Vector3(-19.,0.,j*29.))
		sway(spray,Vector3.BACK,4.61,2.3,j*1.31)
		spray.flush()
	g.pop()

func _club(g:Geo,color:String,size:float) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*size)
	g.orb(0,.762,0,.398,.761,.398,color,E)
	g.tube(0,.304,0,.136,.588,.136,CREAM,S)
	g.orb(0,.037,0,.185,.169,.185,GOLD,S)
	g.tube(0,.792,0,.401,.102,.401,CREAM,S)
	g.tube(0,.676,0,.392,.049,.392,GOLD,S)
	g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	var color:=RED if index%2 else BLUE
	_bench(g,w,d,color,CREAM,LEMON,.583)
	for j in 3:
		g.pennant((j-1)*w*.284,.354,d*.476,w*.237,.334,.073,RED if index%2==0 else BLUE)
		g.star((j-1)*w*.284,.387,d*.511,.158,.155,.061,LEMON,S)
	if index%2==1:
		var n:=maxi(2,floori(w/.443))
		for j in n:
			goods.push((j+.5)*w/n-w*.5,.615,.437,Vector3(-66.,0,sin(j*3.81)*5.))
			_club(goods,[RED,BLUE,"4b9e84",GOLD][j%4],.926)
			goods.pop()
	else:
		var n:=maxi(2,floori(w/.794))
		for j in n:
			var x:float=(j+.5)*w/n-w*.5
			goods.orb(x,.957,0,.751,.751,.751,RED if j%2 else SKY,Geo.BALL,Vector3(13+j*51.,0,j*71.+index*28.))
			goods.hoop(x,.637,0,.61,.156,.611,GOLD,S)


