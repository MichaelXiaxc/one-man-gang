extends "res://expo_set.gd"
## Arctic league. White boards and rubber kick strips line the playable
## rectangle. Red and blue travel benches are loaded from the same atlas.
const HOME := "df3545"
const VISITOR := "3373d4"
const NAVY := "16294c"
const BLUE := "155391"
const ICE := "96deef"
const BEAK := "ffac34"
const SCARF := "ec3042"
var _stands:Array[Node3D]=[]
var _last_result:=Vector2i(-1,-1)
var _jump:=false
var _score_mat:ShaderMaterial

func edge(g:Geo) -> void:
	g.box(-.05,-.09,-7.56,25.64,.62,.29,NAVY)
	g.box(0,.238,-7.52,25.46,.106,.184,MILK,S)
	g.box(0,.286,-7.45,25.48,.049,.105,HOME,E)
	for s in [-1.,1.]:
		var team:=HOME if s<0. else VISITOR
		var x:float=13.69*s
		g.box(x,-.41,.45,2.19,.96,18.58,NAVY,M)
		g.box(x-s*.98,.105,.45,.22,.219,17.28,MILK,S)
		g.box(x-s*.98,.241,.45,.22,.066,17.28,team,E)
		var cheers:=group(g,"Supporters",Vector3(s*8.64,-.026,-8.31))
		sway(cheers,Vector3.RIGHT,3.87,2.34,s*1.49,Vector3(0,.065,0))
		_stands.append(cheers.parent)
		for i in 3:
			var at:float=s*(5.49+i*3.15)
			_stand(g,cheers,at,team,i+int(s*2.))
		cheers.flush()
		_corners(g,x,team,s)
		for f in [-6.05,-4.97,-3.89]:
			_flood(g,x,f,team)
		_net(g,x,.28,s,team)
		_exchange(g,x,5.57,s,team)
		light(x-.31*s,2.66,-4.65,"80d9ff",3.24,5.39)
		light(x-.31*s,2.19,1.76,"ec4244" if s<0. else "358dff",2.68,4.63)
	_score(g)
	_apron(g)
	# Scraps cut up by skates below the benches, clear of the two gaps.
	for i in range(109):
		var x:=rng.randf_range(-8.46,8.46)
		var z:float=4.87-rng.randf_range(.05,.51)*pow(rng.randf(),2.1)
		if i%3==0:
			x=signf(x)*(8.49-rng.randf_range(.0,.28))
			z=rng.randf_range(-4.9,4.62)
		var w:=rng.randf_range(.039,.182)
		g.gem(x,.008,z,w,.014,w*.71,"edf8ff",S,Vector3(0,37*i,0))

func _stand(g:Geo,cheers:Geo,x:float,team:String,id:int) -> void:
	# Two banked tiers, scarves, empty seats and small sections of the crowd
	# waving at different times. Their parent pivots lie below the benches.
	g.push(x,0,-8.31)
	cheers.push(x-signf(x)*8.64,0,0)
	for row in 2:
		var y:float=.16+row*.446
		var z:float=.19-row*.868
		g.box(0,y-.39,z,3.118,.84,1.0,NAVY)
		g.box(0,y+.059,z,3.12,.078,1.02,STEEL,M)
		g.box(0,y+.199,z-.33,3.12,.286,.16,team)
		for j in 4:
			var u:float=(j-1.5)*.747
			var mark:=absi(id*7+j+row*5)
			g.soft(u,y+.183,z,.663,.136,.726,team,S)
			g.soft(u,y+.362,z-.276,.67,.51,.192,team,S)
			if mark%8==0: continue
			var jersey:=team if mark%3!=0 else "f4e8cc"
			_fan(cheers,u,y+.253,z+.048,jersey,mark)
	g.box(0,.396,.719,3.14,.325,.132,team,S)
	for side in [-1.,1.]:
		g.box(side*1.528,.562,.713,.108,.91,.152,STEEL,M)
		g.box(side*1.528,.891,-.083,.107,.079,1.51,STEEL,M,Vector3(24,0,0))
	g.box(0,.58,.741,3.15,.064,.068,ICE,L)
	cheers.pop()
	g.pop()

func _fan(g:Geo,x:float,y:float,z:float,team:String,id:int) -> void:
	g.push(x,y,z,Vector3(-16.,sin(id*41.5)*19.,cos(id*2.73)*9.))
	g.orb(0,.22,0,.502,.504,.417,team,F)
	g.orb(0,.521,.052,.573,.581,.531,NAVY,S)
	g.orb(0,.553,.223,.462,.401,.26,MILK)
	g.orb(0,.481,.356,.193,.116,.134,BEAK,S)
	for s in [-1.,1.]:
		g.orb(s*.113,.607,.332,.063,.092,.051,INK,K)
		g.orb(s*.254,.261+.13*float(id%4==0),.05,.138,.427,.199,NAVY,S,Vector3(0,0,s*(28. if id%4==0 else 12.)))
	if id%3!=2:
		g.orb(0,.729,-.022,.504,.278,.487,team,F)
		g.tube(0,.737,-.001,.547,.088,.537,MILK,F)
		g.orb(0,.91,-.035,.172,.179,.189,team,F)
	if id%4==2: g.tube(0,.328,.066,.517,.106,.443,HOME if id%3 else VISITOR,S)
	g.pop()

func _score(g:Geo) -> void:
	g.box(0,.029,-9.089,7.91,1.36,1.637,"142445",M)
	g.push(0,1.291,-8.196,Vector3(-21.,0,0),Vector3(1.,1.114,.748))
	g.soft(0,0,0,8.09,1.863,.38,"0a1630",M)
	g.soft(0,0,.173,7.94,1.742,.224,"6996bd",M)
	g.soft(0,0,.264,7.78,1.617,.131,NAVY,E)
	for s in [-1.,1.]:
		var x:float=s*2.451
		var team:=HOME if s<0. else VISITOR
		g.soft(x,0,.361,2.518,1.29,.074,team,L)
		g.soft(x,0,.405,2.39,1.17,.054,"0d1634",K)
		g.box(x,.77,.32,2.522,.081,.06,team,N)
		_digit(g,x-.34,.01,.45,.871,0,"ffb541","422137",0 if s<0. else 2)
		_digit(g,x+.34,.01,.45,.871,0,"ffb541","422137",1 if s<0. else 3)
		for i in 3:
			g.star(x+s*.918,(i-1)*.322,.48,.25,.25,.05,team if i!=1 else MILK,Geo.DISPLAY)
		g.box(s*3.92,0,.289,.122,1.111,.127,team,N)
	_bulbs(g,Vector3(-3.63,-.772,.344),Vector3(3.63,-.772,.344),31,.084,"abf8ff")
	g.tube(0,.019,.33,2.443,.245,2.443,GOLD,S,FRONT)
	g.tube(0,.019,.462,2.269,.098,2.269,BLUE,E,FRONT)
	g.tube(0,.019,.521,2.06,.098,2.06,ICE,L,FRONT)
	var mascot:=group(g,"KnittedMascot",Vector3(0,.025,.597))
	sway(mascot,Vector3.BACK,4.75,1.96,0.,Vector3(0,.033,0))
	_penguin(mascot)
	mascot.flush()
	g.pop()
	for x in [-4.04,4.04]:
		g.tube(x,1.36,-8.14,.16,2.95,.16,STEEL,M)
		g.tube(x,2.39,-8.14,.52,.255,.52,INK,M)
		g.orb(x,2.594,-8.14,.403,.49,.403,HOME,N)
		g.tube(x,2.812,-8.14,.233,.069,.233,INK)
	light(0,2.74,-6.61,"b9f6ff",2.83,5.53)

func _penguin(g:Geo) -> void:
	g.orb(0,.013,.0,1.688,1.725,.836,NAVY,S)
	for s in [-1.,1.]:
		g.orb(.252*s,.031,.264,.836,.962,.311,MILK)
		g.orb(.295*s,.093,.423,.142,.237,.087,INK,K)
		g.orb(.278*s,.162,.468,.043,.054,.027,MILK,L)
		g.orb(.467*s,-.084,.408,.159,.083,.054,"f78375",S)
	g.orb(0,-.137,.432,.378,.22,.268,BEAK,S)
	g.soft(.4,-.698,.212,.264,.702,.197,SCARF,S,Vector3(0,0,21))
	g.soft(.486,-.876,.325,.274,.082,.031,MILK,S,Vector3(0,0,21))
	g.orb(0,-.511,.189,1.57,.334,.584,SCARF,S)
	for x in [-.55,-.42,.39,.53]:
		g.soft(x,-.517,.392,.079,.268,.054,"ffcc89",S,Vector3(0,0,.0))
	g.orb(-.116,.702,.082,1.158,.627,.66,VISITOR,S,Vector3(0,0,8))
	g.soft(-.066,.601,.31,1.387,.171,.214,HOME,S,Vector3(0,0,8))
	g.orb(-.301,1.029,.117,.305,.299,.311,MILK,F)
	g.star(-.127,.748,.435,.424,.413,.119,"ffb832",L,Vector3(0,0,8))

func _corners(g:Geo,x:float,team:String,s:float) -> void:
	g.box(x,.208,-8.35,2.23,1.29,2.06,NAVY)
	g.box(x,.856,-8.35,2.202,.147,2.08,team,S)
	g.push(x,1.35,-8.16,Vector3(-34.,-12.*s,0))
	g.soft(0,0,0,2.129,1.56,.48,team,E)
	g.soft(0,0,.222,1.947,1.421,.132,"293e66",M)
	for u in [-.62,0.,.62]:
		for v in [-.318,.318]:
			g.tube(u,v,.322,.541,.126,.541,MILK,S,FRONT)
			g.orb(u,v,.411,.4,.396,.133,"b5e7ff",L)
	g.pop()

func _flood(g:Geo,x:float,z:float,team:String) -> void:
	g.soft(x,.278,z,1.702,.511,.918,"233d64",M)
	g.box(x,.543,z,1.46,.072,.591,team,E)
	for i in 4:
		g.soft(x-.523+.348*i,.598,z,.269,.108,.43,"98caff",L)
	g.box(x,.722,z-.457,1.732,.142,.122,STEEL,M)

func _net(g:Geo,x:float,z:float,s:float,team:String) -> void:
	g.push(x,.068,z)
	g.soft(0,.026,0,1.768,.141,5.35,BLUE,S)
	for t in [-1.,1.]:
		g.box(0,.124,t*2.29,1.706,.051,.146,team,E)
		g.tube(.291*s,.201,t*2.29,.431,.153,.431,INK)
		g.tube(.232*s,.344,t*2.29,.423,.139,.423,INK)
		g.box(-.463*s,.159,t*2.32,.179,.091,.816,ICE,S,Vector3(0,t*19.,0))
		g.rod(Vector3(-s*.821,.146,t*1.553),Vector3(-s*.821,1.56,t*1.553),.124,HOME,E)
		g.rod(Vector3(.69*s,.146,t*1.397),Vector3(-s*.821,1.56,t*1.553),.12,HOME,E)
		g.rod(Vector3(.69*s,.146,t*1.397),Vector3(-s*.821,.146,t*1.553),.121,HOME,E)
	for i in 14:
		var u:float=i/13.*2.-1.
		g.rod(Vector3(.69*s,.146,u*1.397),Vector3(-s*.821,1.56,u*1.553),.031,"c2e5ff",S)
	for i in 9:
		var u:float=i/8.
		var radius:float=1.397+.156*u
		g.rod(Vector3((.69-1.5*u)*s,.146+u*1.414,-radius),Vector3((.69-1.5*u)*s,.146+u*1.414,radius),.028,MILK)
	for t in [-1.,1.]:
		g.tube(t*.762*s,.146 if t>0. else 1.56,0,.148,3.236,.148,SCARF,E,FRONT)
	g.pop()

func _stick(g:Geo,x:float,y:float,z:float,yaw:float,team:String) -> void:
	g.push(x,y,z,Vector3(0,yaw,0))
	g.soft(0,.079,0,.115,.113,2.26,"1b2233",S)
	g.soft(-.203,.079,1.084,.687,.118,.178,team,E,Vector3(0,8.,0))
	for dz in [-1.009,-.906,.98]:
		g.box(0,.089,dz,.13,.127,.055,MILK)
	g.pop()

func _exchange(g:Geo,x:float,z:float,s:float,team:String) -> void:
	g.push(x,.113,z)
	g.soft(0,.2,0,1.842,.38,4.79,BLUE,S)
	g.box(0,.43,0,1.66,.116,4.55,"75a7be",S)
	for offset in [-.476,.099]: _stick(g,offset*s,.499,-.976,10.*s,team)
	g.soft(0,.849,1.263,1.541,.79,1.357,team,E)
	g.soft(0,1.303,1.263,1.579,.172,1.382,MILK,S)
	g.box(0,1.406,1.263,.628,.097,.189,STEEL,M)
	for dx in [-.479,.459]:
		g.tube(dx,1.553,1.67,.256,.405,.256,"e58546" if dx<0 else VISITOR,S)
		g.tube(dx,1.803,1.67,.193,.134,.193,INK)
	g.pop()

func _apron(g:Geo) -> void:
	# A cutaway strip in front of the benches, below the van's exit.
	g.box(0,-.433,9.218,29.66,.873,2.064,NAVY,M)
	g.box(0,.031,8.215,25.29,.128,.213,MILK,S)
	g.box(0,.128,8.264,25.32,.047,.111,SCARF,E)
	for i in 8:
		var x:float=(i-3.5)*3.14
		var team:=HOME if x<0. else VISITOR
		g.box(x,.012,9.244,3.13,.087,1.739,BLUE)
		g.box(x,.113,9.82,3.129,.127,.193,team,E)
		g.box(x,.118,8.58,3.11,.141,.104,team,E)
		for j in 4:
			var dx:float=x-1.119+j*.745
			g.soft(dx,.174,9.224,.663,.258,.769,team,S)
			g.soft(dx,.395,9.553,.676,.519,.223,team,S)
			g.box(dx,.628,9.605,.367,.025,.072,MILK,S)
			if (i*4+j)%7==2:
				g.push(dx,.298,9.195,Vector3(0.,18.,0.))
				g.soft(0,.072,0,.406,.142,.611,MILK,F)
				g.soft(0,.178,.073,.406,.116,.446,team,F)
				g.box(0,.243,.17,.409,.024,.058,MILK,S)
				g.pop()
		if i in [1,6]:
			g.push(x,.281,9.091,Vector3(0,-4.,0))
			_stick(g,0,0,0,90.,BEAK)
			g.pop()
	for s in [-1.,1.]:
		for i in 3:
			var x:float=13.186*s
			g.box(x,.247,8.47+i*.458,1.064,.116,.356,"3f5676",M)
			g.box(x,.32,8.378+i*.458,1.044,.063,.06,ICE,L)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	var centre:=index==5
	var h:=.674 if centre else .456
	var n:=maxi(1,ceili(w/1.72))
	g.box(0,.065,0,w,.133,d,BEAK,E)
	g.box(0,h*.51,0,w,h*.63,d,MILK,S)
	g.box(0,h-.057,0,w,.114,d+.035,SCARF,E)
	for i in n:
		var x:float=-w*.5+(i+.5)*w/n
		g.box(x,.206,d*.5,w/n-.054,.138,.039,"e9faff",K)
		g.box(x,h+.006,0,.028,.023,d+.041,"872e38")
		if index==0 or centre:
			g.box(x,h+.184,0,w/n-.036,.382,.041,"9ad8ef",G)
			g.box(x,h+.38,0,w/n,.042,.056,"82b2cb",S)
			g.box(x-w/n*.5+.017,h+.187,0,.033,.389,.054,STEEL,M)
		if centre:
			g.soft(x,h+.046,d*.253,w/n-.069,.105,d*.334,HOME if x<0. else VISITOR,E)
			for j in 4:g.box(x+(j-1.5)*.156,h+.104,d*.247,.071,.01,.194,MILK,K,Vector3(0,25.,0))
	for s in [-1.,1.]:
		g.soft(s*(w*.5-.064),h*.526,0,.122,h*1.047,d+.029,NAVY,S)
		g.box(s*(w*.5-.064),h+.027,0,.133,.039,d+.041,BEAK,S)

func _helmet(g:Geo,team:String) -> void:
	g.orb(0,.316,0,.794,.603,.88,team,E)
	g.soft(0,.285,.208,.697,.373,.589,team,S)
	g.soft(0,.21,.423,.624,.288,.207,NAVY,M)
	g.soft(0,.316,.503,.547,.121,.086,"8bd4ed",V)
	for dx in [-.221,-.11,.11,.221]:
		g.soft(dx,.201,.559,.027,.243,.054,STEEL,M)
	for y in [.131,.238]: g.box(0,y,.564,.617,.023,.051,STEEL,M)
	for dx in [-.176,.176]:
		g.soft(dx,.587,-.061,.062,.047,.274,NAVY)
	g.soft(0,.611,-.02,.081,.046,.54,MILK,S)
	for s in [-1.,1.]: g.orb(s*.386,.213,.061,.097,.24,.256,"1b2a42")

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	var team:=HOME if index%2==0 else VISITOR
	_bench(g,w,d,NAVY,"e3e2c9",team,.492)
	for j in 3: g.box(0,.504,(j-1)*d*.287,w-.08,.026,.028,"9a7766")
	var n:=maxi(1,floori(w/.925))
	for j in n:
		var x:float=-w*.5+(j+.5)*w/n
		goods.push(x,.518,.34 if d>1.6 else 0.,Vector3(-12.,sin(j*2.8+index)*17.,0))
		if j==(1 if index%2 else n-2):
			_gloves(goods,team)
		else:
			_helmet(goods,team)
		goods.pop()
	if d>1.6:
		for i in 2:
			_stick(goods,-.15,.511,-.511-i*.265,90.,team)
		for x in [-1.57,1.54]:
			for i in range(2 if x<0. else 3):
				goods.tube(x+sin(i)*.056,.592+i*.163,-.587,.479,.16,.479,"121b2c",S)
				goods.tube(x+sin(i)*.056,.677+i*.163,-.587,.313,.021,.313,"26314b",S)

func _gloves(g:Geo,team:String) -> void:
	for s in [-1.,1.]:
		g.push(s*.21,0,s*.038,Vector3(0,s*9.,0))
		g.soft(0,.168,0,.377,.303,.643,NAVY)
		for i in 3:
			g.soft(0,.278,.231-i*.135,.369,.236,.148,team,S)
		g.soft(0,.212,-.247,.416,.377,.214,team,S)
		g.box(0,.401,-.216,.292,.016,.102,MILK,S)
		g.soft(-s*.168,.211,.052,.131,.224,.349,NAVY,S)
		g.pop()

func live(frame) -> void:
	if not _score_mat:
		_score_mat=stage.assets["expo_finish_"+str(Geo.DISPLAY)]
	var count:=Vector2i(clampi(frame.show.get("strikes",0),0,99),clampi(frame.show.get("banks",0),0,99))
	if count!=_last_result:
		_last_result=count
		var bits:=Vector4i(DIGITS[floori(count.x*.1)],DIGITS[count.x%10],DIGITS[floori(count.y*.1)],DIGITS[count.y%10])
		_score_mat.set_shader_parameter("digits",bits)
	if frame.won!=_jump:
		_jump=frame.won
		_score_mat.set_shader_parameter("victory",_jump)

func animate(t:float) -> void:
	super.animate(t)
	if _jump:
		for side in _stands.size():
			_stands[side].position.y+=.279*absf(sin(t*5.2+side*.66))


