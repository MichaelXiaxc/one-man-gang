extends "res://reprise_set.gd"

## The trapeze company has taken over a banquet hall. A wedding cake
## rides the big drum and the copper soup kettle has theatre boxes.
const Wedding=preload("res://river_wedding.gd")
const Show=preload("res://expo_circus.gd")
const POPPY:="d42b38"
const FLEUR:="f87573"
const BONBON:="ffbfac"
const RIBBON:="95233c"
const DRAPE:="571936"
const ROYAL:="314b95"
const LILY:="fff3d9"
const SAGE:="7c9b4d"
const PUNCH:="d64c1c"
const KETTLE:="943925"
var _bride
var _circus

func edge(g:Geo) -> void:
	_bride=borrow(Wedding)
	_circus=borrow(Show)
	_soiree(g)
	_kettle(g)
	_boxes(g)
	_balcony(g)
	for sign_x:float in [-1.,1.]:
		g.push(-.047+sign_x*13.693,.0,.346,Vector3(.0,-90.*sign_x,.0))
		_wing(g,sign_x)
		g.pop()
	_front(g)
	light(-7.923,2.272,-4.171,"ff9763",2.811,4.452)
	light(4.678,2.284,-2.942,"ff9354",2.371,5.876)
	light(-3.493,3.017,-6.821,"ffc752",2.342,5.519)
	light(7.452,1.694,5.127,"ff6c69",2.124,3.614)
	motes(g,PETAL,Vector3(-12.797,2.966,-1.247),Vector3(1.316,.557,10.29),32,.034,.134,3.18)

func _soiree(g:Geo) -> void:
	g.box(-.05,-.236,-9.176,28.78,.951,3.634,DRAPE)
	g.push(.0,-.264,-.428)
	g.box(-.05,.719,-8.396,26.37,1.178,1.684,DRAPE)
	for i in 31:
		var x:float=(i-15)*.864
		if absf(x+3.72)<2.821:continue
		var c:String=[POPPY,RIBBON,POPPY,ROYAL][i%4]
		g.box(x,1.019,-8.311,.864,1.917,1.422,c,F)
		g.valance(x,1.771,-7.973,.893,1.734,.477,BONBON if i%2 else LILY,Vector3(-62.,.0,.0))
		g.valance(x,1.637,-7.854,.896,1.424,.323,c,Vector3(-61.,.0,.0))
		if i%2==0:g.star(x,1.168,-7.502,.313,.318,.096,HONEY,S,FACE)
		g.orb(x+.434,1.096,-7.551,.145,.147,.153,CHAMPAGNE,A)
	for j in [-11.71,-7.44,.11,5.434,10.923]:
		_circus._mast(g,j,-7.905,2.328)
		for side in [-1.,1.]:
			var t:float=.26*side
			g.orb(j+t,1.763,-7.662,.326,.412,.452,FLEUR,S)
			blossom(g,j+t,1.826,-7.426,.317,IVORY,HONEY,FACE)
	for k in 5:
		var x:float=6.108+k*.733
		g.orb(x,.852,-7.77,.686,.833,.674,IVY)
		sprig(g,x,1.059,-7.781,.588,SAGE,FERN)
		blossom(g,x+.122,1.218,-7.543,.427,[BONBON,FLEUR,LILY][k%3],GOLD)
	g.pop()

func _kettle(g:Geo) -> void:
	var rect:=Atlas.SOUP_POOL
	pipe_rect(g,rect.grow(-.032),-.125,.157,KETTLE)
	pipe_rect(g,rect.grow(-.086),-.044,.093,"db8651",M)
	pipe_rect(g,rect.grow(.034),-.009,.051,BRASS)
	rim_studs(g,rect.grow(.093),.002,.376,.071,GOLD)
	for s in [-1.,1.]:
		var x:float=rect.get_center().x+s*(rect.size.x*.5+.249)
		for v in [-1.,1.]:
			g.box(x,.004,-2.168+v*.513,.489,.024,.193,KETTLE,S)
			g.tube(x+s*.211,.013,-2.168+v*.513,.127,.012,.124,GOLD,S)
		g.tube(x+s*.21,.003,-2.168,.221,1.067,.022,DRAPE,S,FRONT)
		g.tube(x+s*.21,.005,-2.168,.227,.921,.026,"9a4f34",S,FRONT)
	# Croutons and herbs travel in clusters below the walking plane.
	var garnishes:=[Vector2(-8.476,-4.203),Vector2(-5.741,-1.04),Vector2(-.136,-3.471),
		Vector2(4.701,-2.239),Vector2(3.667,-.331),Vector2(-8.571,-.653)]
	for k in garnishes.size():
		var p:Vector2=garnishes[k]
		var herb:=group(g,"Garnish",Vector3(p.x,Atlas.SOUP_Y+.014,p.y))
		for i in 4:
			var a:=rng.randf_range(.0,TAU)
			var r:=rng.randf_range(.137,.454)
			var x:=cos(a)*r
			var z:=sin(a)*r
			if i%2==1:
				herb.hoop(x,.001,z,.281,.045,.273,"d6c349",S,Vector3.ZERO,true)
			else:
				herb.soft(x,.002,z,.203,.127,.226,APRICOT,S,Vector3(.0,rad_to_deg(a),.0))
		for side in [-1.,1.]:
			leaf(herb,side*.054,.026,-.019,.217,.583,.104,SAGE if side<0. else "9daa3c",Vector3(-83.,37.*side,0.))
		herb.flush()
		sway(herb,Vector3.UP,19.,.76,p.x,Vector3(.068,.009,.123))
		if k%2==1:g.steam(p.x,-.161,p.y,.97,1.147)
	var seat:=Atlas.NAPKIN_STONE
	g.push(seat.x,Atlas.STONE_Y,seat.y)
	g.tube(.0,-.251,.0,1.089,.512,1.087,"bb8162",S)
	g.tube(.0,-.128,.0,1.278,.053,1.279,BRASS,S)
	g.tube(.0,-.056,.0,2.*Atlas.STONE_RADIUS,.112,2.*Atlas.STONE_RADIUS,BONE,S)
	for k in 14:
		var a:float=k*TAU/14.
		g.orb(.555*cos(a),-.228,.555*sin(a),.138,.271,.135,"e1aa76",S)
	g.pop()

func _boxes(g:Geo) -> void:
	var h:=Atlas.BALCONY_Y
	for r:Rect2 in [Atlas.WEST_BOX,Atlas.EAST_BOX]:
		var left:=r==Atlas.WEST_BOX
		var q:=r.get_center()
		var color:=RIBBON if left else ROYAL
		var panels:=7 if left else 4
		pipe_rect(g,r.grow(-.023),h-.049,.112,GOLD)
		pipe_rect(g,r.grow(-.057),h-.211,.134,color)
		pipe_rect(g,r.grow(-.047),.106,.125,GOLD)
		for k in panels:
			var w:=r.size.x/panels
			var x:=q.x+(k+.5-.5*panels)*w
			var z:=r.end.y+.014
			g.box(x,.544,z,w-.039,.827,.086,color,S)
			g.valance(x,.632,z+.043,w+.013,.653,.16,BONBON if k%2 else POPPY)
			g.star(x,.507,z+.126,.397,.38,.094,GOLD,S,Vector3(-14.,.0,.0))
			if k<panels-1:g.orb(x+w*.5,.797,z+.132,.126,.13,.126,IVORY,L)
		for s:float in [-1.,1.]:
			var x:=q.x+s*(r.size.x*.5-.073)
			g.tube(x,.456,r.end.y-.061,.207,1.224,.208,KETTLE,S)
			g.tube(x,.531,q.y,.107,r.size.y,.101,CHAMPAGNE,S,FRONT)
		for j in [0,1]:
			var x:float=q.x+(1.-2.*j)*r.size.x*.47
			g.orb(x,.127,r.end.y-.037,.291,.279,.298,BRASS,M)
	# Stitched carpet edges on both ramps show the change of grade.
	for ramp:Rect2 in [Atlas.WEST_RAMP,Atlas.EAST_RAMP]:
		var h0:float=h if ramp==Atlas.EAST_RAMP else .0
		for z:float in [ramp.position.y+.143,ramp.end.y-.093]:
			g.rod(Vector3(ramp.position.x,h0+.009,z),Vector3(ramp.end.x,h-h0+.009,z),.046,CHAMPAGNE,S)
		for j in 12:
			var t:float=(j+.5)/12.
			var x:=ramp.position.x+ramp.size.x*t
			g.box(x,lerpf(h0,h-h0,t)+.006,ramp.position.y+.313,.082,.011,.231,"ae3143",F,
				Vector3(0.,0.,rad_to_deg(atan2(h-2.*h0,ramp.size.x))))
	# A tapering mast descends into the soup beside each outside corner.
	for x:float in [1.363,3.641]:
		g.tube(x,.379,-4.456,.264,1.249,.269,ROYAL,S)
		g.tube(x,.199,-4.456,.29,.098,.291,CHAMPAGNE,S)

func _balcony(g:Geo) -> void:
	var x0:=Atlas.WEST_BOX.get_center().x
	g.push(x0,1.076,-8.022)
	g.box(.0,-.246,.0,5.356,.559,.983,DRAPE,S)
	g.box(.0,.119,.0,5.733,.147,1.06,GOLD,S)
	g.box(.0,.229,.0,5.591,.158,.903,ROYAL,S)
	g.box(.0,.816,-.584,5.696,1.764,.237,"203863",S)
	for s:float in [-1.,1.]:
		var bird:=group(g,"Porcelain swan",Vector3(s*.812,.244,.169),Vector3(-21.,0.,.0))
		bird.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*.638)
		_bride._swan(bird,s)
		bird.pop()
		bird.flush()
		sway(bird,Vector3.BACK,1.66,1.383,s*PI*.5,Vector3(0.,.018,.0))
		g.rod(Vector3(s*2.569,.057,.188),Vector3(s*2.569,1.273,.188),.075,BRASS,S)
		g.orb(s*2.569,1.344,.188,.28,.276,.277,LILY,A)
		for i in 4:
			var u:float=s*(1.888+i*.191)
			blossom(g,u,.419+.28*i,.292,.388,[FLEUR,LILY,BONBON,POPPY][i],HONEY)
	g.bend(Vector3(.0,.741,-.096),Vector3(2.59,0,0),Vector3(0,1.128,0),0.,PI,.084,GOLD,S,24)
	for j in 17:
		var a:float=j*PI/16.
		g.orb(2.554*cos(a),.733+1.094*sin(a),.018,.114,.112,.112,CHAMPAGNE,A)
	g.star(.0,.893,.208,.608,.587,.151,HONEY,S,Vector3(-19.,0.,0.))
	g.pop()

func _wing(g:Geo,side:float) -> void:
	g.box(.0,-.152,-.02,16.337,1.087,2.071,DRAPE,S)
	g.box(.0,.412,.0,16.01,.147,2.149,BRASS,S)
	g.box(.0,.552,.0,15.963,.149,2.043,ROYAL,S)
	for k in 13:
		var x:float=(k-6)*1.221
		g.valance(x,.942,.0,1.242,2.196,.422,POPPY if k%2==1 else RIBBON,Vector3(-84.,0.,0.))
		g.valance(x,1.031,-.395,1.218,1.37,.313,BONBON if k%2==1 else LILY,Vector3(-82.,.0,.0))
		g.tube(x+.614,1.172,.444,.069,1.169,.073,GOLD,S,FRONT)
		g.orb(x+.614,1.164,.964,.162,.171,.167,IVORY,A)
		if k%3==0:
			g.star(x,1.247,.515,.508,.51,.083,GOLD,S,TOP)
	for k in 3:
		var x:float=(k-1)*5.362
		g.tube(x,1.216,-.054,1.461,.19,1.486,RIBBON,S)
		g.tube(x,1.338,-.054,1.379,.163,1.382,GOLD,S)
		sprig(g,x,1.413,.0,.896,FERN,SAGE,10)
		for j in 5:
			var a:float=j*TAU/5.
			blossom(g,x+.381*cos(a),1.767+.14*sin(a),.366*sin(a),.53,[LILY,FLEUR,BONBON][j%3],HONEY,
				Vector3(-64.,rad_to_deg(a),side*12.),6)

func _front(g:Geo) -> void:
	g.box(.0,-.187,9.124,27.56,.554,2.117,DRAPE)
	for i in 27:
		var x:float=(i-13)*1.017
		g.valance(x,.277,9.192,1.027,2.127,.344,POPPY if i%2 else RIBBON,Vector3(-81.,0,0))
		g.valance(x,.337,8.702,1.024,1.081,.217,LILY if i%2 else BONBON,Vector3(-81.,0,0))
		g.orb(x+.507,.499,8.424,.189,.191,.188,CHAMPAGNE,A)
		if i%4==1:
			g.star(x,.576,9.337,.691,.677,.094,HONEY,S,Vector3(-76.,0.,0.))
	g.rod(Vector3(-13.24,.382,8.273),Vector3(13.19,.382,8.273),.097,BRASS)
	for s:float in [-1.,1.]:
		var x:=s*4.336
		g.push(x,.362,8.946,Vector3(-64.,0.,0.))
		_bow(g)
		g.pop()

func _bow(g:Geo) -> void:
	for s in [-1.,1.]:
		g.orb(s*.588,.0,.0,1.361,.794,.35,ROYAL,S,Vector3(0.,0.,s*17.))
		g.orb(s*.632,.064,.077,1.153,.643,.364,"5183bd",S,Vector3(0.,0.,s*18.))
		g.orb(s*.547,.028,.162,.861,.214,.278,ROYAL,F,Vector3(.0,.0,s*10.))
		g.pennant(s*.488,-.426,.059,.49,.971,.157,ROYAL,F,Vector3(.0,.0,s*34.))
	g.tube(.0,.0,.317,.423,.174,.427,CHAMPAGNE,M,FRONT)
	g.star(.0,.0,.465,.664,.643,.126,HONEY,S)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:
			plinth(g,w,d,.325,RIBBON,ROYAL,GOLD)
			_circus._drum(g,.0,.321,.0,3.662,.632,POPPY)
			g.push(.0,.087,.018,Vector3.ZERO,Vector3.ONE*.98)
			_bride._wedding_cake(g)
			g.pop()
			# A tight pair of balloon bouquets tied to the giant cake.
			for side in [-1.,1.]:
				g.push(side*1.516,.944,-.151)
				_balloons(g,side)
				g.pop()
			for j in 3:
				var x:float=(j-1)*.876
				g.star(x,.406,d*.476,.722,.682,.149,CHAMPAGNE,S,Vector3(-27.,0.,14.*j))
		1:
			plinth(g,w,d,.318,DRAPE,RIBBON,GOLD)
			_circus._drum(g,.0,.318,.0,2.921,.667,ROYAL)
			g.push(-.133,.169,-.063,Vector3(.0,-18.,.0),Vector3.ONE*.879)
			_circus._seal(g)
			g.pop()
			g.push(-.386,1.036,1.216,Vector3(-20.,.0,.0),Vector3.ONE*.419)
			_bow(g)
			g.pop()
			for j in 3:
				blossom(g,.81+.24*j,.957,.836-j*.264,.534,[FLEUR,LILY,BONBON][j],HONEY)
		2:_sweets(g,w,d)

func _balloons(g:Geo,side:float) -> void:
	var bunch:=group(g,"Silk balloons")
	for j in 3:
		var x:float=(j-1)*.338
		var h:float=[1.46,2.087,1.563][j]
		var z:float=[-.336,-.121,.199][j]
		var c:String=[BONBON,FLEUR,ROYAL][j if side>0. else 2-j]
		bunch.rod(Vector3.ZERO,Vector3(x,h-.291,z),.024,LILY,F)
		bunch.orb(x,h,z,.775,.918,.751,c,V)
		bunch.cone(x,h-.487,z,.114,.129,.117,c,E)
		bunch.orb(x-.187,h+.22,z+.217,.094,.243,.093,LILY,S,Vector3(-17.,0.,-29.))
	bunch.flush()
	sway(bunch,Vector3.BACK,4.796,1.741,side*1.627)

func _sweets(g:Geo,w:float,d:float) -> void:
	_bride._cake_table(g,w,d)
	for i in 3:
		var x:float=(i-1)*1.857
		g.push(x,.826,.027)
		if i==1:
			g.tube(.0,.035,.0,1.454,.068,1.43,BONE,S)
			g.tube(.0,.131,.0,1.322,.178,1.318,FLEUR,S)
			g.orb(.0,.213,.0,1.33,1.223,1.324,ROYAL,E)
			g.hoop(.0,.269,.0,1.366,.044,1.362,GOLD,S,Vector3.ZERO,true)
			g.tube(.0,.812,.0,.288,.139,.29,GOLD,M)
			g.star(.0,1.038,.0,.616,.624,.142,CHAMPAGNE,S,Vector3(-43.,0.,0.))
		else:
			g.tube(.0,.084,.0,1.452,.127,1.451,GOLD,S)
			g.tube(.0,.179,.0,1.383,.102,1.387,LILY,S)
			for k in 5:
				var a:float=k*TAU/5.
				_macaron(g,.413*cos(a),.241,.413*sin(a),[POPPY,FLEUR,SAGE,BONBON,APRICOT][k])
			_macaron(g,.0,.412,.0,RIBBON)
		g.pop()

func _macaron(g:Geo,x:float,y:float,z:float,c:String) -> void:
	g.orb(x,y+.097,z,.521,.231,.519,c,S)
	g.tube(x,y+.164,z,.493,.096,.492,LILY,S)
	g.orb(x,y+.224,z,.536,.217,.525,c,S)

func stock(g:Geo,goods:Geo,w:float,d:float,_index:int) -> void:
	_bench(g,w,d,ROYAL,LILY,RIBBON,.681)
	g.valance(.0,.453,d*.507,w-.028,.472,.118,POPPY)
	g.star(.0,.447,d*.557,.344,.337,.071,CHAMPAGNE,S)
	for i in 3:
		var x:float=(i-1)*.549
		for s in [-1.,1.]:
			_macaron(goods,x,.701,.261*s,[FLEUR,APRICOT,ROYAL][i])
		_macaron(goods,x,.994,.0,[SAGE,POPPY,BONBON][i])




