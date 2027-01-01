extends "res://luna_set.gd"

## Lunar New Year printmakers. The outdoor drying rails are full of
## hand-coloured hares, koi and flowers. Bales of paper, carving tools,
## ink cakes and registration blocks surround the long central press.
const PAPER_SHADER=preload("res://luna_woodcut.gdshader")
const ASH:="422c25"
const REDWOOD:="76332b"
const LAC:="bf3529"
const RUSSET:="8d4027"
const RED_SAND:="9b5935"
const SAWDUST:="c8874e"
const RICE:="ffe9bb"
const RUSH:="dbb566"
const PEACOCK:="11786d"
const GLASS_BLUE:="3f91a3"
const INKWELL:="15242a"
const MALACHITE:="174039"
const DEEP_RED:="6d1b20"
const OCHRE:="e1a045"
const CHALK:="fae4ca"
const LINEN_PAPER:="e7c486"

func edge(g:Geo) -> void:
	g.push(.0,.0,-.739)
	_drying_rails(g)
	g.pop()
	for side:float in [-1.,1.]:
		g.push(side*13.849-.057,.0,.296,Vector3(.0,-90.*side,.0))
		_racks(g,side)
		g.pop()
		var lantern_light:=light(side*7.509,2.718,-5.923,"ffb454",1.671,4.373)
		lantern_light.light_specular=.021
		light(side*11.661,1.37,2.364,"ffbf68",1.668,3.951)
	_front_table(g)
	motes(g,DUST,Vector3(.0,1.417,-6.87),Vector3(23.236,1.223,1.034),92,.021,.063,.631)

func _sheet(g:Geo,design:int,at:Vector3,rot:Vector3,w:float,breeze:float) -> void:
	var node:=MeshInstance3D.new()
	node.name="Woodcut"
	var mesh:=QuadMesh.new()
	mesh.size=Vector2(w,w*1.331)
	if breeze>.0:
		mesh.subdivide_width=6
		mesh.subdivide_depth=10
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.transform=Transform3D(g.frame*Basis.from_euler(rot*PI/180.),g.offset+g.frame*at)
	var material:=ShaderMaterial.new()
	material.shader=PAPER_SHADER
	material.set_shader_parameter("design",design%3)
	material.set_shader_parameter("looseness",breeze)
	material.set_shader_parameter("delay",node.position.x*2.917+node.position.z*.291)
	node.material_override=material
	if breeze>.0:_materials.append(material)
	g.parent.add_child(node)

func _drying_rails(g:Geo) -> void:
	g.box(.0,.543,-8.991,30.743,1.547,3.117,ASH,S)
	g.box(.0,1.486,-8.963,30.179,.574,2.986,RED_SAND,S)
	for j in 24:
		var x:float=(j-11.5)*1.151
		g.box(x,1.524,-8.76,1.139,1.373,1.682,MALACHITE if j%3 else ASH,S)
		g.box(x,1.566,-7.856,.961,1.357,.047,PEACOCK if j%3 else REDWOOD,S)
		g.box(x,2.309,-7.803,1.162,.155,.291,ASH,S)
		g.box(x,.761,-7.48,1.172,.121,.398,REDWOOD,S)
		for i in 3:
			g.box(x+(i-1)*.336,1.631,-7.796,.071,1.427,.078,RUSSET,S)
		g.box(x,2.473,-8.712,1.189,.221,2.592,MALACHITE,S,Vector3(18.,.0,.0))
		for k in 5:
			g.tube(x+(k-2)*.228,2.613,-8.712,.138,2.424,.136,PEACOCK if j%3 else IVY,S,Vector3(108.,.0,.0))
	g.tube(.0,.224,-7.517,.263,27.644,.281,REDWOOD,S,SIDE)
	for j in 11:
		if j==5:continue
		var x:float=(j-5)*2.214
		g.tube(x,1.192,-7.424,.148,2.438,.141,RED_SAND,S)
		g.gem(x,2.466,-7.424,.179,.286,.179,RUSH,S)
		g.tube(x,2.149,-7.283,.093,.684,.089,SAWDUST,S,FRONT)
	for side:float in [-1.,1.]:
		g.tube(side*6.43,2.184,-6.994,.069,10.254,.068,SAWDUST,S,SIDE)
		for j in (6 if side<0. else 5):
			var x:float=(j*1.671+2.126)*side
			var turn:float=side*float(j%3-1)*3.265
			g.push(x,2.213,-6.959,Vector3(-8.,turn*.711,turn))
			_sheet(g,j if side<.0 else 5-j,Vector3(.0,-.843,.0),Vector3.ZERO,1.337,.997)
			for u in [-.47,.47]:
				g.soft(u,.0,.027,.084,.252,.121,RUSH,S,Vector3(11.,.0,turn))
				g.tube(u,.011,.086,.056,.087,.056,RED_SAND,S,FRONT)
			g.pop()
	# The three-quarter moon is printed on a large wooden block.
	g.push(.0,1.762,-7.036,Vector3(-10.,.0,.0),Vector3(1.,1.29,1.))
	g.soft(.0,-.39,-.133,2.351,1.437,.387,REDWOOD,S)
	g.tube(.0,.0,.0,2.414,.31,2.421,MALACHITE,S,FRONT)
	g.hoop(.0,.0,.153,2.139,.123,2.139,SAWDUST,S,FRONT,true)
	moon(g,Vector3(.0,.0,.191),2.074,Vector3.ZERO,"ffe8ae","174539",1.171)
	g.pop()
	for sign_x in [-1.,1.]:
		var x:float=-11.379 if sign_x<.0 else 9.689
		lantern(g,x,1.871,-6.886,.692,1.067,CINNABAR,ASH)
		tassel(g,x,1.347,-6.886,.641,DEEP_RED)

func _brush(g:Geo,size:float,ink:String) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*size)
	g.tube(.0,.41,.0,.086,.837,.085,SAWDUST,S)
	g.tube(.0,.096,.0,.096,.14,.098,ASH,S)
	g.tube(.0,.827,.0,.122,.177,.126,INKWELL,S)
	g.tube(.0,.801,.0,.13,.036,.131,RUSH,S)
	g.turned("bamboo_brush",[[.0,.914],[.067,.914],[.081,1.019],[.052,1.163],[.011,1.288],[.0,1.312]],
		Vector3.ZERO,Vector3.ONE,CHALK,S)
	g.cone(.0,1.217,.0,.126,.244,.127,ink,S)
	g.pop()

func _brushpot(g:Geo,size:float,hue:String) -> void:
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*size)
	pot(g,.0,.0,.0,.707,.773,hue,SAWDUST)
	for i in 5:
		g.push((i-2)*.079,.626,.077 if i%2 else -.043,Vector3(-18. if i%2 else -4.,.0,(i-2)*-13.))
		_brush(g,.667+.089*(i%3),[LAC,INKWELL,PEACOCK][i%3])
		g.pop()
	g.pop()

func _roll(g:Geo,d:float,w:float,band:String,axis:=SIDE) -> void:
	g.push(.0,.0,.0,axis)
	g.tube(.0,.0,.0,d,w,d,RICE,S)
	g.tube(.0,.0,.0,d*.77,w+.018,d*.773,LINEN_PAPER,S)
	g.tube(.0,.0,.0,d*.49,w+.036,d*.494,RICE,S)
	g.tube(.0,.0,.0,d*.216,w+.046,d*.219,ASH,S)
	for s:float in [-1.,1.]:
		g.tube(.0,w*.273*s,.0,d+.012,.125,d+.013,band,F)
		g.tube(.0,w*.308*s,.0,d+.017,.03,d+.017,RUSH,S)
	g.pop()

func _inkstone(g:Geo,x:float,y:float,z:float,w:float,ink:String) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*w)
	g.soft(.0,.082,.0,1.,.159,.689,INKWELL,S)
	g.soft(.0,.161,.0,.879,.046,.597,GRAPHITE,S)
	g.tube(-.135,.19,.0,.53,.03,.516,ASH,S)
	g.tube(-.135,.216,.0,.459,.027,.457,ink,V)
	g.soft(.257,.224,.037,.237,.126,.494,ink,S,Vector3(.0,8.,.0))
	g.box(.257,.292,.036,.153,.023,.183,RUSH,S,Vector3(.0,8.,.0))
	g.pop()

func _racks(g:Geo,side:float) -> void:
	g.box(.0,-.161,-.331,22.493,.838,3.17,ASH,S)
	g.box(.0,.146,-.344,22.587,.28,3.217,REDWOOD,S)
	g.box(.0,.291,1.121,22.472,.129,.178,SAWDUST,S)
	for j in 7:
		g.push((j-3)*2.656,.301,.123)
		g.soft(.0,.33,.0,2.556,.658,1.682,MALACHITE if j%2 else REDWOOD,S)
		g.box(.0,.702,.0,2.606,.12,1.78,SAWDUST,S)
		g.box(.0,.767,.0,2.469,.051,1.609,RED_SAND,S)
		for s in [-1.,1.]:
			g.box(1.211*s,.91,.0,.094,.347,1.704,RUSSET,S)
		if j%3==0:
			for i in 3:
				g.push((i-1)*.752,.803,.0,Vector3(.0,side*90.,.0))
				_brushpot(g,.883,GLASS_BLUE if i%2 else PEACOCK)
				g.pop()
		elif j%3==1:
			g.push(.0,.799,.0,Vector3(.0,side*90.,.0))
			_inkstone(g,.0,.0,.553,1.337,LAC if j%2 else INKWELL)
			_inkstone(g,.0,.0,-.574,1.296,PEACOCK if j%2 else LAC)
			g.pop()
		else:
			for i in 3:
				g.push(.0,1.039,(i-1)*.478)
				_roll(g,.456,2.127,[PEACOCK,LAC,INKWELL][i])
				g.pop()
			g.push(.0,1.441,.174)
			_roll(g,.487,2.078,RUSH)
			g.pop()
		g.pop()

func _front_table(g:Geo) -> void:
	g.box(.0,-.326,9.744,30.148,.64,3.253,ASH,S)
	g.box(.0,.017,9.125,26.938,.147,1.871,REDWOOD,S)
	for k in 15:
		var x:float=(k-7)*1.753
		g.push(x,.084,9.174,Vector3(.0,3.736*(k%3-1),.0))
		if k%2==0:
			g.soft(.0,.095,.0,1.564,.197,1.417,RED_SAND,S)
			_sheet(g,k%3,Vector3(.0,.214,.0),TOP,1.012,.0)
			g.box(-.604,.211,.0,.114,.103,1.314,ASH,S)
			g.box(.604,.211,.0,.114,.103,1.314,ASH,S)
		else:
			_inkstone(g,.0,.0,.153,1.421,[LAC,INKWELL,PEACOCK][k%3])
			g.push(-.713,.142,-.534,Vector3(.0,.0,-90.))
			_brush(g,1.117,INKWELL)
			g.pop()
		g.pop()
	g.tube(.0,.181,8.241,.121,26.994,.124,RUSH,S,SIDE)
	g.tube(.0,.184,10.013,.127,27.143,.126,RUSSET,S,SIDE)

func _press(g:Geo,w:float,d:float) -> void:
	_bench(g,w,d,REDWOOD,SAWDUST,INKWELL,.631)
	g.box(.0,.707,.0,w*.798,.139,d*.821,ASH,S)
	g.box(.0,.804,.0,w*.761,.051,d*.756,RICE,S)
	_sheet(g,0,Vector3(-.436,.839,.0),TOP,.983,.0)
	for s in [-1.,1.]:
		g.box(w*.431*s,1.274,.0,.209,1.628,d*.226,RUSSET,S)
		g.box(w*.431*s,1.861,.0,.297,.281,d*.252,REDWOOD,S)
		g.box(w*.43*s,2.08,.0,.318,.174,d*.266,RUSH,S)
	g.box(.0,1.948,.0,w*.923,.225,d*.134,RUSSET,S)
	g.box(.0,1.938,d*.076,w*.867,.047,.088,RUSH,S)
	g.tube(.0,1.87,.0,.229,1.164,.223,ASH,S)
	for k in 6:g.hoop(.0,1.474+k*.098,.0,.269,.049,.269,SAWDUST,S,Vector3.ZERO,true)
	g.soft(.0,1.304,.0,w*.744,.209,d*.517,REDWOOD,S)
	g.soft(.0,1.168,.0,w*.757,.103,d*.556,INKWELL,S)
	wheel(g,.0,2.458,.0,1.314,ASH,Vector3.ZERO)
	g.tube(.0,2.497,.0,.214,.176,.219,RUSH,M)
	g.tube(.0,2.599,.491,.122,.278,.123,LAC,S)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index==0:
		var depth:=maxf(w,d)
		var span:=minf(w,d)
		if w>d:g.push(.0,.0,.0,Vector3(.0,90.,.0))
		plinth(g,span,depth,.456,MALACHITE,RED_SAND,RUSH)
		g.push(.0,.444,.0)
		_brushpot(g,1.263,GLASS_BLUE)
		g.pop()
		for i in 2:
			g.push(.0,.444,(i-.5)*2.124)
			_brushpot(g,1.16,INKWELL if i%2 else PEACOCK)
			g.pop()
		if w>d:g.pop()
	elif index==1:
		_press(g,w,d)
	else:
		_bench(g,w,d,ASH,SAWDUST,REDWOOD,.536)
		for k in 3:
			g.push((k-1)*1.643,.542,.0)
			g.soft(.0,.127,.0,1.462,.263,1.227,RED_SAND,S)
			g.soft(.0,.271,.0,1.382,.049,1.162,RICE,S)
			_sheet(g,k,Vector3(.0,.301,.0),Vector3(-90.,.0,90.),.992,.0)
			for s in [-1.,1.]:
				g.tube(.544*s,.316,.0,.121,1.227,.122,REDWOOD,S,FRONT)
				g.tube(.544*s,.316,.0,.067,1.399,.066,RUSH,S,FRONT)
			g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,REDWOOD,RUSSET,RUSH,.571)
	for i in 3:
		goods.push((i-1)*w*.303,.577,.0)
		if index==0:
			_brushpot(goods,.823,MALACHITE if i%2 else PEACOCK)
		elif index==1:
			for j in 2:
				goods.push(.0,.184,(j-.5)*.361)
				_roll(goods,.337,.927,REDWOOD if j%2 else PEACOCK)
				goods.pop()
			goods.push(.0,.498,.0)
			_roll(goods,.36,.917,INKWELL)
			goods.pop()
		else:
			_inkstone(goods,.0,.0,.0,.993,[PEACOCK,LAC,INKWELL][i])
		goods.pop()
