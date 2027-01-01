extends "res://river_set.gd"

## Two wings of a riverside bird market. Canaries, a painted skiff and
## their cages are part of the set. The flying magpie belongs to the play.
const COPPER:="b76536"
const ROOF:="bd492d"
const BLUE:="295b83"
const EGG:="ffda91"
const CREAM:="ffe8b7"
const BRICK:="a54731"
const PALE:="d2a471"
const BIRD:=[
	["f5b528","fff0a6","e97816","dd6231"],["28b685","dded7f","117e81","fd9c22"],
	["3895de","e0fbfe","214c99","e47922"],["ed5444","ffc03f","355cae","e8ba6b"]]

func edge(g:Geo) -> void:
	# Warm stucco facades are built through the cut line at both sides.
	for side:float in [-1.,1.]:
		var x:=side*13.988
		for i in 4:
			var z:=-5.67+3.839*i
			var k:=(i+int(side+1.))%4
			g.push(x,-1.26,z,Vector3(0,-side*90.,0))
			_house(g,3.82,2.43,2.75+.31*cos(float(i)*1.5),k,true)
			if i%2==int((side+1.)*.5):
				# A shuttered dormer breaks the long terracotta roof line.
				g.push(.137,2.811+.31*cos(float(i)*1.5),.648)
				g.box(0,.411,0,1.636,.832,1.154,CREAM)
				_roof(g,1.721,1.228,.859,BLUE)
				g.push(0,.45,.614)
				_window(g,.657,.553,TEAL)
				g.pop()
				flowerbox(g,0,.071,.745,1.324,.375,CLAY,[IVORY,ROSE])
				g.pop()
			else:
				var c:=EGG if i%2==0 else MAPLE
				for j in 3:
					g.push(-.812+j*.782,3.068+.31*cos(float(i)*1.5),.544,Vector3(17.,0,0))
					g.soft(0,0,0,.486,.143,.718,c,S)
					g.box(0,.076,0,.403,.037,.629,BLUE,V)
					g.box(0,.105,0,.045,.025,.655,CREAM)
					g.pop()
			g.pop()
		for i in 7:
			var z:=-6.72+2.29*i
			g.box(side*12.709,-.12,z,.21,.34,2.23,PALE)
			g.box(side*12.708,.063,z,.247,.092,2.256,CREAM)
	for side:float in [-1.,1.]:
		var x:=-9.345 if side<0. else 10.12
		var w:=7.49 if side<0. else 6.44
		g.push(x,-.98,-8.75)
		_house(g,w,2.45,3.21,1 if side<0. else 0,true)
		g.pop()
	# Beyond the canal mouth the far square and its steps are below grade.
	g.box(.651,-1.07,-10.72,13.,1.25,2.38,PALE)
	g.box(.651,-.364,-10.72,13.,.238,2.398,CREAM)
	for k in 3:
		g.box(.651,-.535-k*.213,-9.511+k*.213,12.691,.39,.435,CREAM if k==0 else PALE)
	for i in 4:
		var x:=-4.03+i*3.112
		g.push(x,-.319,-11.324)
		_house(g,3.079,1.88,2.88,i,true)
		g.pop()
		g.tube(x-.763,-.14,-9.411,.133,.865,.133,BRASS,M)
		g.orb(x-.763,.31,-9.411,.253,.376,.253,"ffdb9d",L)
	for i in 7:
		flowerbox(g,-4.683+i*1.742,-.294,-9.816,1.516,.427,CLAY,[ROSE,IVORY])
	_bridge(g)
	# Cutaway front of the arcade. There is a dry pavement above the arches.
	for i in 11:
		var x:=-11.502+i*2.29
		g.box(x,-.573,8.15,2.279,1.308,.336,["d07a59","e1a568","62b8a3"][i%3])
		g.box(x,-.943,8.362,1.434,1.128,.119,"2e3948")
		g.tube(x,-.394,8.364,1.433,.121,.875,"2e3948",0,FRONT)
		g.bend(Vector3(x,-.396,8.427),Vector3(.751,0,0),Vector3(0,.481,0),0,PI,.126,CREAM,0,11)
		g.box(x+1.06,-.525,8.441,.159,1.51,.207,PALE)
		g.box(x,.035,8.257,2.25,.136,.371,CREAM)
	for i:int in [1,4,8,10]:
		var x:=-11.502+i*2.29
		flowerbox(g,x,-.316,8.653,1.53,.418,PALE,[SCARLET,HONEY],true)
	motes(g,DUST,Vector3(-2.4,2.1,.17),Vector3(20.,2.1,9.),42,.026,.063,1.5)
	light(-10.3,2.52,-4.94,"ffad63",2.41,4.57)
	light(10.93,2.89,-4.12,"ffc865",2.2,4.11)

func _bridge(g:Geo) -> void:
	for side:float in [-1.,1.]:
		var x:=-5.61 if side<0. else 6.888
		var z:=-2.665 if side<0. else .967
		# Voussoirs support the lip, with a thinner band along the walk.
		for i in 23:
			var u:=-5.32+.5426*i
			g.box(u,-.109,z,.53,.232,.213,PALE if i%2==0 else "c49468")
			g.box(u,.012,z,.536,.034,.193,CREAM)
		for i in 3:
			var middle:=-3.512+4.162*i
			g.bend(Vector3(middle,-1.285,z),Vector3(2.076,0,0),Vector3(0,1.03,0),0,PI,.277,CREAM,0,19)
			g.box(middle-2.091,-.778,z,.417,.98,.53,PALE)
		g.box(x,-.553,-5.092,.186,1.291,4.837,PALE)
		g.box(x,.032,-5.092,.193,.081,4.833,CREAM)
		for i in 6:
			g.box(x-side*.066,-.608,-7.092+.798*i,.177,.963,.75,"95705e")
		var southern:=-4.29 if side<0. else 6.887
		g.box(southern,-.553,2.28,.176,1.291,2.58,PALE)
		g.box(southern,.032,2.28,.193,.081,2.58,CREAM)
	for k in 3:
		var u:=-3.88+k*5.16
		_pier(g,u,3.369)
	for i in 16:
		g.box(-3.948+i*.7,.009,3.57,.685,.105,.244,CREAM)
	for i in 4:
		_pier(g,-5.432 if i<2 else 6.702,-6.964+(i%2)*3.681)
	# Ridge tiles are rolled at the exposed eaves. The roof itself is playable.
	for i in 13:
		var x:=7.094+i*.445
		g.tube(x,.009,3.527,.153,.313,.142,BRICK,S,FRONT)
		g.tube(x,.016,3.638,.169,.114,.159,COPPER,S,FRONT)
		g.tube(x,.049,3.699,.078,.021,.072,TIMBER,S,FRONT)

func _pier(g:Geo,x:float,z:float) -> void:
	g.tube(x,-.54,z,.203,1.837,.203,TIMBER)
	g.tube(x,.34,z,.218,.094,.218,BRASS,M)
	for i in 3:g.tube(x,.16-i*.059,z,.242,.049,.242,EGG)
	g.tube(x,.388,z,.165,.052,.165,CREAM)

func _house(g:Geo,w:float,d:float,h:float,index:int,small:bool) -> void:
	var wall:String=["e99368","62a691","ecc16d","c95953"][index%4]
	var shutter:String=[BLUE,"34635e",TEAL,"215564"][index%4]
	var roof:String=[ROOF,"ab422a","cf5a39","944134"][index%4]
	g.box(0,h*.5,0,w,h,d,wall)
	g.box(0,.14,0,w+.017,.283,d+.036,"a95e46")
	g.box(0,.314,0,w+.028,.087,d+.044,CREAM)
	g.box(0,h-.232,0,w+.112,.125,d+.15,CREAM)
	for side:float in [-1.,1.]:
		for i in 6:
			g.box(side*(w*.5-.103),.295+i*(h-.41)*.171,d*.5,.237 if i%2==0 else .343,(h-.41)*.156,.107,PALE)
	var n:=maxi(2,roundi(w/1.457))
	for k in n:
		g.push((k+.5)*w/n-w*.5,h*.571,d*.5+.024)
		_window(g,minf(.759,.492*w/n),h*.408,shutter)
		g.pop()
	if not small:
		striped_awning(g,0,h*.671,d*.51+.035,w*.862,.808,9,CREAM,shutter)
		flowerbox(g,0,.203,d*.526,w*.78,.495,PALE,[ROSE,HONEY,IVORY],true)
	_roof(g,w,d,h,roof)
	if w>=2.9:
		g.box(w*.292,h+.38,-.236,.385,.83,.451,wall)
		g.box(w*.292,h+.81,-.236,.525,.174,.559,CREAM)
		g.box(w*.292,h+.892,-.236,.357,.053,.392,TIMBER)

func _window(g:Geo,w:float,h:float,c:String) -> void:
	g.box(0,0,0,w+.15,h+.15,.085,CREAM)
	g.box(0,0,.047,w,h,.066,BLUE)
	g.box(0,0,.094,.047,h,.052,IVORY)
	g.box(0,h*.05,.095,w,.047,.052,IVORY)
	for s in [-1.,1.]:
		g.box(s*w*.688,0,.062,w*.304,h,.115,c)
		for i in 5:g.box(s*w*.687,h*(i*.174-.347),.125,w*.273,.038,.05,"57948b")
	g.box(0,-h*.547,.092,w+.247,.119,.204,CREAM)

func _roof(g:Geo,w:float,d:float,h:float,c:String) -> void:
	for side:float in [-1.,1.]:
		g.push(0,h+.17,d*.25*side,Vector3(side*17.,0,0))
		g.box(0,0,0,w+.19,.179,d*.542+.14,c)
		var count:=maxi(5,roundi(w/.244))
		for i in count:
			var x:=(i+.5)*(w+.14)/count-(w+.14)*.5
			g.tube(x,.098,0,.123,d*.541+.15,.104,"d06341" if i%3==1 else c,0,FRONT)
		g.box(0,-.055,side*(d*.271+.064),w+.201,.104,.077,BRICK)
		g.pop()
	g.tube(0,h+.206+d*.074,0,.219,w+.293,.224,BRICK,0,SIDE)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0:
			# The boat drifts gently against the bank below the birds.
			var boat:=group(g,"Canal boat",Vector3(-3.58,-1.16,-.084),Vector3(0,-56.,0))
			_gondola(boat)
			boat.flush()
			sway(boat,Vector3.RIGHT,3.27,1.82,0.,Vector3(.065,.054,.017))
			for i in 5:
				var k:=i-2
				g.tube(5.87,-.917,-.893+.263*k,.15,.87,.154,TIMBER)
				g.tube(5.87,-.47,-.893+.263*k,.173,.067,.176,HONEY)
			g.box(5.94,-.691,-.893,.33,.117,1.478,MAPLE)
		1:
			for side:float in [-1.,1.]:
				var x:=side*4.32
				var garland:=group(g,"Water lilies",Vector3(x,-1.223,-.343),Vector3(0,side*53.,0))
				for k in 6:
					var u:=(k-2.5)*.208
					var z:=.28*sin(float(k)*2.33)
					garland.orb(u,k*.007,z,.346,.027,.314,LEAF)
					if k in [1,4]:blossom(garland,u,.067,z,.289,IVORY,HONEY,TOP,7)
				garland.flush()
				sway(garland,Vector3.UP,9.4,1.34,side,Vector3(.054,.014,.047))
		2,3:
			g.shade(0,.013,.062,w*1.47,d*1.411,.68)
			g.push(0,0,-.393)
			_house(g,w-.159,d-.917,2.414 if index==2 else 2.249,3 if index==2 else 2,false)
			g.pop()
			# Each shop has its own cast-iron bracket with a hanging emblem.
			var x:=w*.385 if index==2 else -w*.385
			g.rod(Vector3(x,2.278,.061),Vector3(x,2.278,d*.51),.065,TIMBER)
			g.rod(Vector3(x,2.314,d*.51),Vector3(x,1.97,d*.51),.043,BRASS)
			var sign:=group(g,"Songbird medallion",Vector3(x,2.052,d*.51),Vector3(-20.,0,0))
			sign.tube(0,-.414,0,.91,.117,.924,BLUE,S,FRONT)
			sign.hoop(0,-.414,.064,.879,.079,.879,HONEY,S,FRONT)
			sign.orb(.023,-.443,.086,.463,.279,.089,CREAM,0,Vector3(0,0,15))
			sign.orb(.177,-.309,.091,.23,.234,.094,CREAM)
			sign.pennant(-.204,-.431,.085,.212,.192,.094,CREAM,0,Vector3(0,0,90))
			sign.orb(.21,-.301,.146,.056,.059,.036,BLUE)
			sign.flush()
			sway(sign,Vector3.RIGHT,8.61,1.983,float(index)*1.8)
		4,5:
			# Two large open-front aviaries are the bookends of the market.
			g.shade(0,.009,.035,w*1.395,d*1.462,.77)
			var big:=minf(w,d)*.866
			g.tube(0,.16,0,big+.152,.319,big+.152,"873b31",S)
			g.tube(0,.304,0,big+.076,.072,big+.076,HONEY,S)
			g.gem(0,.558,0,big+.081,.422,big+.081,BLUE,S)
			g.tube(0,.77,0,big,.112,big,TIMBER)
			_cage(g,0,.818,0,big,index-3,true)
			for side:float in [-1.,1.]:
				var x:=side*(w*.5-.376)
				var z:=-d*.32
				pot(g,x,0,z,.558,.635,CLAY,EGG)
				sprig(g,x,.532,z,.76,FERN,MOSS)
				blossom(g,x,.893,z,.426,ROSE,HONEY)

func _gondola(g:Geo) -> void:
	g.orb(0,.012,0,3.819,.379,1.278,BLUE,S)
	g.orb(0,.144,0,3.731,.157,1.184,MAPLE)
	for side:float in [-1.,1.]:
		var ridge:=PackedVector3Array([Vector3(-1.972,.477,0),Vector3(-.672,.025,side*.848),
			Vector3(.831,.052,side*.852),Vector3(1.973,.391,0)])
		g.wire(ridge,.163,BLUE,S,17)
		for i in 4:ridge[i].y+=.078
		g.wire(ridge,.071,EGG,S,17)
		g.box(side*.781,.276,0,.286,.098,.969,TIMBER)
		g.rod(Vector3(side*.93,.326,-.32),Vector3(side*1.84,.029,.825),.056,BRASS)
		g.orb(side*1.803,.025,.789,.233,.086,.542,PALE,0,Vector3(0,side*39.,0))
	flowerbox(g,-.073,.214,0,.96,.693,CLAY,[ROSE,HONEY,CLOUD],true)
	flowerbox(g,1.046,.249,0,.722,.437,CLAY,[IVORY,ROSE])
	g.bend(Vector3(-1.822,.501,0),Vector3(.16,0,0),Vector3(0,.209,0),1.42,4.68,.077,HONEY,S,10)

func _cage(g:Geo,x:float,y:float,z:float,diameter:float,index:int,large:bool) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*diameter)
	var ribs:=12 if large else 9
	var width:=.019 if large else .023
	g.tube(0,.051,0,1.,.104,1.,TIMBER,S)
	g.tube(0,.113,0,.892,.058,.892,"976954")
	g.hoop(0,.117,0,.996,.053,.996,HONEY,S)
	g.hoop(0,.028,0,1.005,.037,1.005,BRASS,S)
	for k in ribs:
		var a:=k*TAU/ribs
		var u:=Vector3(sin(a),0,cos(a))*.459
		if absf(u.x)<.249 and u.z>0.:continue
		g.rod(u+Vector3.UP*.132,u+Vector3.UP*.794,width,"dca952",S)
		g.bend(Vector3(0,.788,0),u,Vector3(0,.339,0),0.,PI*.5,width,"eabb66",S,7)
	g.bend(Vector3(0,.788,0),Vector3(.463,0,0),Vector3(0,0,.463),2.286,7.136,.034,HONEY,S,21)
	g.bend(Vector3(0,.889,0),Vector3(.442,0,0),Vector3(0,0,.442),2.286,7.136,.021,BRASS,S,21)
	g.tube(0,1.124,0,.177,.067,.177,COPPER,S)
	g.hoop(0,1.21,0,.189,.029,.189,HONEY,M,FRONT)
	g.rod(Vector3(-.437,.289,.052),Vector3(.437,.289,.052),.049,MAPLE,S)
	if large:
		for s in [-1.,1.]:
			blossom(g,s*.325,.786,.338,.213,IVORY,HONEY)
			leaf(g,s*.407,.842,.302,.136,.205,.059,FERN,Vector3(-24.,0,-s*34.))
		var singer:=group(g,"Singer",Vector3(0,.313,.109),Vector3(-38.,27. if index==1 else -29.,0))
		_bird(singer,index)
		singer.flush()
		sway(singer,Vector3.RIGHT,7.42,3.009,float(index)*1.47,Vector3(0,.017,0))
	else:
		g.push(0,.306,.089,Vector3(-31.,27. if index%2==0 else -30.,0))
		_bird(g,index)
		g.pop()
	g.pop()

func _bird(g:Geo,index:int) -> void:
	var dyes:Array=BIRD[index%4]
	g.orb(0,.193,-.305,.191,.117,.418,dyes[2],S,Vector3(18.,0,0))
	g.orb(0,.212,0,.444,.424,.487,dyes[0])
	g.orb(0,.199,.117,.357,.345,.283,dyes[1])
	g.orb(0,.433,.075,.398,.397,.403,dyes[0])
	for s in [-1.,1.]:
		g.orb(s*.196,.225,-.018,.154,.272,.358,dyes[2],S,Vector3(32.,0,0))
		g.orb(s*.076,.002,.073,.089,.061,.142,dyes[3])
		g.orb(s*.121,.451,.204,.116,.127,.096,IVORY)
		g.orb(s*.121,.45,.241,.076,.087,.056,INK,S)
		g.orb(s*.115,.466,.266,.019,.021,.019,IVORY,L)
		g.orb(s*.142,.382,.194,.058,.034,.043,"ec8751")
	g.cone(0,.395,.316,.096,.137,.085,dyes[3],S,FRONT)
	for k in 3:
		leaf(g,(k-1)*.039,.616,.011,.056,.137,.044,dyes[2],Vector3(-30.,0,(k-1)*-27.))

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,"743e2e",MAPLE,EGG,.633)
	var n:=maxi(2,roundi(w/.945))
	for k in n:
		var x:=(k+.5)*w/n-w*.5
		var span:=minf(w/n,d)*.868
		if k==n-1 and index%2==0:
			pot(goods,x,.651,0,span,.376,TEAL,CREAM)
			sprig(goods,x,.928,0,.52,LEAF,FERN)
			blossom(goods,x,1.254,.044,.383,ROSE,HONEY)
		else: _cage(goods,x,.652,0,span,(index+k)%4,false)


