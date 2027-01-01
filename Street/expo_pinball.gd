extends "res://expo_set.gd"
## Pinball King. An inset score box with six real ten-sided number wheels,
## polished rails, drop targets and the spring-loaded plunger on the right.
const BAKELITE := "47153f"
const BERRY := "932b55"
const CORAL := "fb395b"
const TEAL := "168592"
const MINT := "55f2e6"
const GUM := "ff509d"
const PURPLE := "86459e"
const PRUNE := "281336"
const LEMON := "ffc35c"
const CREAM := "ffe5b3"
const SILVER := "b7cee3"

var _wheels:Array=[]
var _last_tick:=-1
var _feed:Node3D
var _feed_start:=Vector3.ZERO

func live(frame) -> void:
	var score:=clampi(frame.show.get("score",0),0,99999)
	var combo:=clampi(frame.show.get("combo",0),0,9)
	var tick:int=frame.tick
	# Snap across cuts, restarts and reverse seeks. Otherwise travel the short
	# arc between adjacent faces over seven simulation ticks.
	var cut:bool=_last_tick<0 or tick<_last_tick or tick>_last_tick+10 or frame.won
	var divisor:=10000
	for index in _wheels.size():
		var item: Array=_wheels[index]
		var digit:int=combo if index==5 else floori(float(score)/divisor)%10
		var target:=digit*(TAU/10.)
		if digit!=item[1] or cut:
			item[1]=digit
			item[2]=target if cut or tick==_last_tick else item[3]
			item[4]=tick
		var weight:=clampf(float(tick-item[4])/7.,0.,1.)
		item[3]=lerp_angle(item[2],target,1.-pow(1.-weight,3.))
		var pose:Transform3D=item[5]
		pose.basis=pose.basis*Basis(Vector3.RIGHT,item[3])
		item[0].transform=pose
		divisor=maxi(1,floori(divisor*.1))
	_last_tick=tick

func animate(t:float) -> void:
	super.animate(t)
	if _feed:
		var u:=.5+.5*sin(t*.762)
		_feed.position=_feed_start+Vector3(0.,0.,5.41*smoothstep(.04,.96,u))

func edge(g:Geo) -> void:
	_cabinet(g)
	_coin_door(g)
	light(-11.32,2.166,-1.821,"49d4ff",3.24,5.36)
	light(11.49,2.413,-1.426,"ff367a",3.576,6.441)
	light(-5.606,2.777,-6.614,"5ed8f1",2.972,5.012)
	light(5.137,2.684,-6.493,"f354c3",2.937,5.476)
	light(1.817,2.418,7.828,"fe824f",2.027,4.59)

func _wheel(g:Geo,x:float,y:float,combo:bool) -> void:
	var reel:=group(g,"ComboReel" if combo else "ScoreReel",Vector3(x,y,-1.012))
	const RADIUS:=1.539
	for i in 10:
		reel.push(0,0,0,Vector3(-i*36.,0,0))
		reel.soft(0,0,RADIUS,.872,.994,.077,LEMON if combo else CREAM,K)
		_digit(reel,0,0,RADIUS+.042,.817,i,"3b1730" if combo else "18182a","eeba51" if combo else "f1d9ae")
		reel.pop()
	reel.flush()
	_wheels.append([reel.parent,-1,0.,0.,-20,reel.parent.transform])

func _score(g:Geo) -> void:
	g.push(.0,1.627,-.267,FACE)
	g.box(0,.0,.061,8.693,3.373,.167,PRUNE,S)
	g.soft(0,.0,-.122,9.71,2.588,.57,PRUNE,S)
	g.soft(0,.0,.008,9.58,2.483,.277,LEMON,S)
	g.soft(0,.0,.123,9.229,2.271,.289,BERRY,E)
	g.soft(0,.0,.224,8.863,2.062,.247,PRUNE,K)
	g.soft(-.749,.018,.347,5.277,1.451,.139,TEAL,S)
	g.soft(-.749,.018,.413,5.14,1.331,.107,NIGHT,K)
	for j in 5:
		_wheel(g,-.75+(j-2)*.993,.03,false)
	for s in [-1.,1.]:
		g.soft(-.75,s*.812,.483,5.311,.579,.321,PRUNE,K)
		g.soft(-.75,s*.839,.627,5.16,.093,.071,MINT,N)
		g.soft(-.745+s*2.547,.028,.633,.154,1.287,.093,TEAL,S)
	for j in range(4): g.box(-.75+(j-1.5)*.993,.018,.628,.103,1.215,.137,INK,K)
	g.soft(2.883,.014,.352,1.596,1.437,.205,LEMON,S)
	g.soft(2.883,.013,.419,1.462,1.293,.119,PRUNE,K)
	for angle in [-42.,42.]:
		g.soft(2.266,0,.626,.074,.407,.066,GUM,N,Vector3(0.,0.,angle))
	_wheel(g,3.039,.031,true)
	for s in [-1.,1.]:
		g.soft(3.039,.031+s*.814,.474,1.024,.577,.319,PRUNE,K)
		g.box(3.039,.036+s*.694,.61,.952,.121,.079,GOLD,S)
		g.soft(4.021*s,.0,.339,.429,1.672,.126,CORAL,E)
		_bulbs(g,Vector3(4.021*s,-.78,.463),Vector3(4.021*s,.78,.463),5,.207,CREAM)
	g.pop()

func _cabinet(g:Geo) -> void:
	g.box(0,-.269,-8.924,28.162,1.034,2.939,"2b1439")
	for s in [-1.,1.]:
		var x:float=s*13.639
		var accent:=GUM if s>0. else MINT
		g.box(x,-.165,.467,1.638,1.763,17.008,BAKELITE,S)
		g.box(x,.662,.496,1.553,.27,16.855,BERRY,E)
		g.box(x,.852,.487,1.371,.131,16.836,PRUNE,S)
		for dx in [-.708,.708]:
			g.tube(x+dx,.877,.472,.136,16.816,.138,SILVER,C,FRONT)
		for i in 13:
			var z:float=-6.341+1.149*i
			g.push(x,.943,z,Vector3(0,s*17.0,0))
			g.soft(0,0,0,1.121,.167,.95,PURPLE if i%2 else BERRY,S)
			g.soft(0,.119,0,1.025,.087,.825,PRUNE,S)
			if i%3==0:
				g.star(0,.192,0,.744,.738,.098,accent,A,TOP)
			else:
				for j in 3:
					g.soft(0,.172,(j-1)*.194,.675 if j==1 else .463,.07,.09,accent if j==1 else SILVER,L if j==1 else M)
			g.pop()
		g.push(s*11.857,1.49,-8.435,FACE)
		g.soft(0,0,0,2.393,1.91,.287,PRUNE,S)
		g.bend(Vector3(0,-.199,.215),Vector3(1.064,0,0),Vector3(0,1.069,0),0.,PI,.152,SILVER,C,15)
		g.bend(Vector3(0,-.199,.238),Vector3(.846,0,0),Vector3(0,.881,0),0.,PI,.083,accent,L,15)
		for j in range(4):
			g.soft(0,-.505+j*.202,.254,1.324-.122*j,.077,.081,SILVER,M)
		g.pop()
		g.tube(x,.027,-7.929,2.31,1.46,2.31,BAKELITE,S)
		g.tube(x,.806,-7.929,2.239,.202,2.232,BRASS,S)
		g.tube(x,.939,-7.929,2.073,.17,2.076,PURPLE,E)
		g.orb(x,1.019,-7.929,1.642,.789,1.646,accent,L)
		g.star(x,1.399,-7.864,1.292,1.28,.135,CREAM,K,TOP)

func _coin_door(g:Geo) -> void:
	g.box(0,-.298,9.155,29.036,1.022,2.09,BAKELITE,S)
	g.box(0,.157,9.184,28.938,.158,1.947,BERRY,E)
	for z in [8.351,9.964]:
		g.tube(0,.296,z,.178,28.721,.188,SILVER,C,SIDE)
	g.push(.0,.313,9.157,TOP)
	g.soft(0,0,0,6.06,1.53,.127,PRUNE,S)
	for s in [-1.,1.]:
		var x:float=s*1.328
		g.soft(x,.0,.093,2.079,1.072,.133,STEEL,C)
		g.soft(x,.0,.176,1.894,.874,.119,INK,K)
		g.soft(x-s*.181,.0,.224,1.063,.537,.086,CORAL,L)
		g.soft(x-s*.171,.0,.266,.821,.144,.083,INK,K)
		g.tube(x+s*.647,0,.232,.405,.167,.402,LEMON,S,FRONT)
		g.box(x+s*.647,0,.329,.214,.043,.052,NIGHT)
		g.soft(s*7.824,0,.026,8.724,.929,.119,BAKELITE,S)
		for j in range(7):
			var u:float=s*(4.091+j*1.171)
			g.star(u,0,.127,.749,.728,.121,LEMON if j%2 else CORAL,S)
			g.orb(u+s*.58,0,.146,.139,.132,.129,CREAM,A)
		for y in [-.54,.54]:
			g.soft(s*7.666,y,.052,8.914,.075,.071,GUM if s>0. else MINT,L)
		g.tube(s*13.349,0,.041,1.601,.218,1.592,NIGHT,M,FRONT)
		g.tube(s*13.349,0,.209,1.444,.19,1.437,SILVER,C,FRONT)
		g.orb(s*13.349,0,.328,1.12,1.122,.437,CORAL,S)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0,1:_lane(g,w,d,index==1)
		2:
			g.box(0,.122,-.327,w,.625,d+.659,BAKELITE)
			g.box(0,.718,-1.271,w,1.735,d+1.202,BAKELITE)
			_wings(g)
			_score(g)
		_:
			_bumper(g,w,d,index==3)

func _wings(g:Geo) -> void:
	g.push(0,1.627,-.267,FACE)
	g.box(0,-1.394,.041,21.777,.556,.228,BAKELITE,E)
	for s in [-1.,1.]:
		var accent:=MINT if s<0. else GUM
		var body:=TEAL if s<0. else PURPLE
		g.soft(s*7.682,0,.077,6.505,3.37,.233,body,S)
		g.soft(s*7.662,0,.207,6.368,3.177,.246,PRUNE,S)
		for i in 3:
			var w:float=4.578-.731*i
			var y:float=.655-.522*i
			g.push(s*(8.132-.291*i),y,.407,Vector3(0.,0.,s*(8.+i*4.)))
			g.soft(0,0,0,w,.462,.168,accent if i%2==0 else LEMON,S)
			g.soft(0,0,.071,w-.272,.274,.121,body if i%2==0 else CORAL,E)
			g.pop()
		g.tube(s*6.791,-.066,.529,2.665,.184,2.64,LEMON,S,FRONT)
		g.tube(s*6.791,-.067,.691,2.418,.231,2.412,BAKELITE,E,FRONT)
		g.orb(s*6.791,-.187,.791,1.989,1.987,1.43,MILK,C)
		g.hoop(s*6.777,-.254,1.15,2.873,.121,.885,accent,S,Vector3(82.,0,s*16.),true)
		g.push(s*6.621,.773,1.37,Vector3(0.,0.,s*13.))
		_crown(g)
		g.pop()
		g.box(s*7.91,1.497,.363,5.771,.094,.068,accent,N)
		g.box(s*7.91,-1.498,.363,5.774,.094,.068,accent,N)
		g.star(s*9.659,-.663,.697,.842,.811,.152,LEMON,L,Vector3(0.,0.,s*17.))
		g.star(s*10.245,-.128,.753,.373,.38,.092,accent,L)
		_bulbs(g,Vector3(s*5.146,-1.196,.514),Vector3(s*5.146,1.21,.514),7,.157,CREAM)
	for y in [-1.279,1.484]:
		g.soft(0,y,.313,8.837,.383,.267,BERRY,S)
		_bulbs(g,Vector3(-4.176,y,.472),Vector3(4.176,y,.472),24,.159,LEMON)
	g.pop()

func _crown(g:Geo) -> void:
	g.soft(0,-.179,.0,1.223,.341,.114,GOLD,S)
	for i in range(-1,2):
		g.pennant(.429*i,.112,.032,.562,.747-.062*absf(i),.116,LEMON,S,Vector3(0,0,180.-i*21.))
		g.orb(.526*i,.47-.029*absf(i),.084,.205,.206,.187,CREAM,L)
	g.soft(0,-.245,.131,1.286,.077,.092,CREAM,S)
	g.soft(0,-.163,.183,.274,.276,.103,CORAL,E,Vector3(0.,0.,45.))

func _lane(g:Geo,w:float,d:float,right:bool) -> void:
	var accent:=GUM if right else MINT
	var wall:=BERRY if right else TEAL
	g.box(0,.013,0,w,.49,d,PRUNE,S)
	g.box(0,.283,0,w-.034,.153,d-.01,wall,E)
	g.box(0,.406,0,w-.274,.165,d-.196,NIGHT,M)
	g.soft(0,.503,0,w-.433,.053,d-.248,PRUNE,S)
	for s in [-1.,1.]:
		var x:float=(w*.5-.123)*s
		g.box(x,.571,0,.225,.314,d,wall,S)
		g.box(x,.735,0,.184,.094,d-.096,accent,N)
		g.tube(s*.719,.658,.0,.129,d-.574,.129,SILVER,C,FRONT)
		for j in range(7 if right else 5):
			var z:float=-d*.5+.746+j*(d-1.47)/(6. if right else 4.)
			g.tube(x,.838,z,.263,.144,.261,SILVER,C)
			g.box(x,.915,z,.137,.018,.032,PRUNE,S,Vector3(0,j*42.,0))
	g.push(0,.433,-d*.5+.459)
	g.soft(0,.378,0,w-.264,.537,.687,wall,E)
	g.soft(0,.677,0,w-.376,.134,.551,SILVER,M)
	g.tube(0,.477,.401,.341,1.416,.341,INK,0,SIDE)
	g.pop()
	if right:
		_plunger(g,d)
	else:
		_return(g,d)

func _return(g:Geo,d:float) -> void:
	for x in [-.387,.387]:
		g.tube(x,.553,-.06,.094,d-1.913,.096,STEEL,M,FRONT)
	for j in 9:
		var z:float=-d*.5+1.363+j*.919
		g.tube(0,.558,z,.438,.048,.433,TEAL,S)
		g.tube(0,.598,z,.237,.071,.239,MINT,A)
	g.soft(0,.728,d*.5-1.329,1.646,.451,2.614,BAKELITE,S)
	g.soft(0,.943,d*.5-1.403,1.481,.29,2.308,TEAL,S)
	g.soft(0,1.107,d*.5-1.368,1.294,.119,2.166,PRUNE,S)
	for i in 3:
		g.star(0,1.186,d*.5-.719-i*.664,.637,.635,.083,LEMON if i%2 else MINT,A,TOP)
	var rolling:=group(g,"ReturnBall",Vector3(0,1.169,-d*.5+1.752))
	rolling.orb(0,0,0,1.238,1.232,1.237,MILK,C)
	rolling.flush()
	_feed=rolling.parent
	_feed_start=_feed.position
	for dx in [-.149,.149]:
		var a:=Vector3(dx,.797,d*.5-2.742)
		var b:=Vector3(dx,.794,d*.5-2.411)
		var c:=Vector3(dx,1.193,d*.5-2.311)
		var end:=Vector3(dx,1.203,d*.5-2.213)
		g.wire(PackedVector3Array([a,b,c,end]),.089,SILVER,C,6)

func _plunger(g:Geo,d:float) -> void:
	# Helical wire around a central shaft, with rubber stops at each end.
	var z_top:=d*.5-7.285
	var z_end:=d*.5-1.249
	g.tube(0,.997,(z_top+z_end)*.5,.327,z_end-z_top+.382,.327,STEEL,C,FRONT)
	var last:=Vector3(.521,1.021,z_top)
	const TURNS:=11
	for i in range(1,TURNS*14+1):
		var a:=TAU*i/14.
		var z:=lerpf(z_top,z_end,float(i)/(TURNS*14.))
		var pt:=Vector3(.521*cos(a),1.021+.424*sin(a),z)
		g.rod(last,pt,.084,SILVER,C)
		last=pt
	for z in [z_top,z_end]:
		g.tube(0,1.011,z,1.392,.238,1.389,STEEL,C,FRONT)
		g.tube(0,1.011,z+.187,1.321,.181,1.319,CORAL,S,FRONT)
	g.orb(0,1.136,z_top-.872,1.217,1.212,1.217,MILK,C)
	g.soft(0,.748,d*.5-.588,1.892,.646,1.093,BAKELITE,S)
	g.soft(0,1.048,d*.5-.622,1.673,.163,.956,TEAL,S)
	g.tube(0,1.199,d*.5-.573,1.198,.421,1.199,CORAL,E)
	g.tube(0,1.392,d*.5-.578,1.057,.232,1.054,CORAL,S)
	g.hoop(0,1.573,d*.5-.578,.931,.086,.938,GUM,L,Vector3.ZERO,true)
	for j in range(4):
		var z:float=-d*.5+1.646+j*1.486
		g.tube(0,.568,z,1.284,.134,1.287,BERRY,E)
		g.tube(0,.667,z,.954,.086,.952,BAKELITE,S)
		g.star(0,.754,z,.74,.717,.174,LEMON if j%2 else CORAL,A,TOP)

func _bumper(g:Geo,w:float,d:float,side:bool) -> void:
	var accent:=MINT if side else GUM
	g.shade(0,.019,.047,w+.426,d+.743,.71)
	g.box(0,.24,0,w-.21,.46,d,PRUNE,S)
	g.box(0,.384,0,w-.274,.133,d+.037,CORAL,E)
	g.box(0,.486,0,w-.294,.114,d-.043,SILVER,C)
	g.tube(0,.588,0,d*.527,w-.271,d*.533,accent,L,SIDE)
	var n:=ceili(w/1.784)
	for i in range(n+1):
		var x:float=-w*.5+.218+i*(w-.436)/n
		g.tube(x,.358,0,d+.083,.691,d+.082,BAKELITE,S)
		g.tube(x,.731,0,d+.095,.118,d+.094,GOLD,E)
		g.tube(x,.809,0,d-.088,.074,d-.088,accent,L)

func stock(g:Geo,goods:Geo,w:float,d:float,_index:int) -> void:
	_bench(g,w,d,BAKELITE,TEAL,LEMON,.611)
	# Drop targets have individual spring plates; they all disappear with
	# the breakable rack, leaving its lower half in the simulation exactly.
	goods.push(0,.606,0,Vector3(0,90,0))
	goods.soft(0,.073,0,d-.122,.132,w-.151,PRUNE,S)
	for i in 3:
		var z:float=(i-1)*.761
		for s in [-1.,1.]:
			goods.push(s*.44,.216,z,Vector3(-14.,0,0))
			goods.soft(0,.113,0,.784,.319,.624,CORAL if s<0 else PURPLE,E)
			goods.soft(0,.283,0,.73,.128,.591,CREAM,S)
			goods.star(0,.38,0,.559,.48,.123,TEAL if i%2 else BERRY,S,TOP)
			goods.pop()
	goods.pop()

