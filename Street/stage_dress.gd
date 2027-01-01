extends RefCounted
## Original procedural set dressing. All dimensions refer to the simulation deck.
const Geo=preload("res://stage_geo.gd")
const K=Geo.INK
const M=Geo.METAL
const S=Geo.SATIN
const L=Geo.LAMP
const N=Geo.NEON
const G=Geo.GLASS
const T=Geo.SMOKE
const FRONT=Vector3(90,0,0)
const TOP=Vector3(-90,0,0)
const SIDE=Vector3(0,0,90)
const BLACK="101525"
const NIGHT="1a2434"
const BONE="ffe8be"
const GREY="8497a6"
const GOLD="dda451"
const COPPER="9f5936"
const CRIMSON="ae2733"

var sea:ShaderMaterial
var stage
var level:int
var trim:String
var lamp:String
var enamel:String
var wall:String
var p:Array
var vintage=false
var spin:Array=[]
var ponds:Array=[]

func prepare(manager, sim) -> void:
	var tour=manager
	stage=tour.stage
	level=stage.level
	vintage=sim.vintage
	p=tour.palette
	trim=p[2]
	lamp=p[3]
	enamel=p[4]
	wall=p[5]
	match level:
		3: tour.split=sim.gates[0].rect.get_center().y
		4: tour.split=7.58
		5: tour.centre=Vector2(2.32,-2.03)
		7:
			tour.centre=Vector2(0,-4.28)
			tour.split=.1
		11: tour.centre=Vector2(-6.03,-.07)

func animate(t:float) -> void:
	for q in spin: q[0].rotation.y=q[1]*t
	for mat in ponds: mat.set_shader_parameter("clock_time",t)

func _rim(g:Geo,x:float,z:float,r:float,w:float,color:String,y:=.007,m:=S,n:=36) -> void:
	for i in n:
		var a:=i*TAU/n
		var v:=Vector2.from_angle(a)
		g.box(x+v.x*r,y,z+v.y*r,w,.004,r*TAU*1.013/n,color,m,Vector3(0,-rad_to_deg(a),0))

func _spoke(g:Geo,x,y,z,r,w,depth,c,count:=12,m:=S) -> void:
	for i in count:
		var a:=i*TAU/count
		g.box(x+r*cos(a),y,z+r*sin(a),w,.044,depth,c,m,Vector3(0,-rad_to_deg(a),0))

func _screw(g:Geo,x,y,z,size,c) -> void:
	g.gem(x,y,z,size,size*.31,size,c,M)
	g.box(x,y+size*.18,z,size*.58,.013,size*.16,BLACK,K,Vector3(0,31,0))

func _hazard(g:Geo,x,z,w,c: String,base:=.005) -> void:
	g.box(x,base,z,w,.005,.29,"282634",S)
	var n:=maxi(1,int(w/.42))
	for i in n:
		g.box(x-w*.5+(i+.5)*w/n,base+.005,z,.18,.004,.32,c,K,Vector3(0,29,0))

func _crate(g:Geo,x,y,z,w,h,d,c:String,tape:String="cfaa70") -> void:
	g.soft(x,y+h*.5,z,w,h,d,c)
	g.box(x,y+h*.49,z,w+.017,h*.15,d+.018,tape,S)
	g.box(x,y+h+.007,z,w*.16,.018,d*.99,tape,S)
	g.box(x-.23*w,y+h+.009,z-d*.19,w*.23,.018,d*.31,"f1d9ad",S)
	for j in 3: g.box(x-.26*w+j*.052,y+h+.023,z-d*.19,.019,.012,d*.189,NIGHT)

func _mat(g:Geo,x,z,w,d,c:String,c2:String) -> void:
	g.box(x,.002,z,w,.004,d,c)
	g.box(x,.005,z,w-.12,.003,d-.12,c2)
	g.box(x,.007,z,w-.2,.002,d-.2,c)
	g.box(x,.009,z,w-.25,.002,d-.25,c2)

func _crate_block(g:Geo,w:float,d:float,i:int) -> void:
	var tint:String=["905b3d","bb9156","936647"][i%3]
	_crate(g,0,0,0,w,.97,d,tint)

func _gear(g:Geo,x,y,z,r,c:String,depth:=.17) -> void:
	g.tube(x,y,z,2.*r,depth,2.*r,c,M)
	g.tube(x,y+depth*.56,z,1.76*r,depth*.29,1.76*r,NIGHT,M)
	_spoke(g,x,y,z,r,r*.26,r*.2,c,18,M)
	_spoke(g,x,y+depth*.81,z,r*.43,r*.94,r*.134,c,8,M)
	g.tube(x,y+depth*.83,z,.72*r,depth*.63,.72*r,c,S)
	g.tube(x,y+depth*1.22,z,.41*r,depth*.27,.41*r,BLACK,M)
	_screw(g,x,y+depth*1.38,z,.25*r,GREY)

func _motor(parent:Node3D,x,y,z,speed:float) -> Geo:
	var n:=Node3D.new()
	n.position=Vector3(x,y,z)
	parent.add_child(n)
	spin.append([n,speed])
	return Geo.new(n,stage.assets)

func _pond(g:Geo,w:float,d:float,mode:int,point:=Vector3.ZERO) -> void:
	var mat:ShaderMaterial=sea.duplicate()
	mat.set_shader_parameter("chapter",mode)
	mat.set_shader_parameter("inserted",true)
	var tile:=MeshInstance3D.new()
	tile.mesh=PlaneMesh.new()
	tile.mesh.size=Vector2(w,d)
	tile.position=point+Vector3.UP*.015
	tile.material_override=mat
	tile.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.parent.add_child(tile)
	ponds.append(mat)

func _crosslight(g:Geo,x,z,span,shade) -> void:
	g.light(x,.012,z,span,span,shade,.19)

func edge(g:Geo) -> void:
	match level:
		2: _port(g)
		3: _hotel(g)
		4: _airport(g)
		5: _gemini(g)
		6: _salon(g)
		7: _theater(g)
		8: _yard(g)
		9: _foundry(g)
		10: _bank(g)
		11: _archives(g)
		12: _lab(g)
	g.pose()

func solid(g:Geo,w:float,d:float,index:int,rect:Rect2) -> void:
	if d<=.79 or level==11 and not vintage:
		_wall(g,w,d)
		return
	match level:
		2: _pier(g,w,d,index)
		3: _lobby(g,w,d,index)
		4: _airplane(g,w,d)
		5: _showcase(g,w,d,index)
		6: _sculpture(g,w,d,index)
		7: _box_seats(g,w,d,index)
		8: _canal(g,w,d,rect)
		9: _mill(g,w,d,index)
		10: _vault(g,w,d,index)
		12: _reactor(g,w,d,index)
		_: _crate_block(g,w,d,index)

func _wall(g:Geo,w:float,d:float) -> void:
	var n:=maxi(1,ceili(w/2.17))
	var h:=.85
	if level==4: h=1.13
	if level==7: h=1.18
	if level in [8,10,12]: h=1.02
	g.box(0,.095,0,w,.19,d,enamel)
	g.box(0,h*.45,0,w,h*.76,d*.97,enamel if level in [5,8,11] else wall)
	g.box(0,.178,0,w,.055,d+.038,trim,S)
	g.box(0,h+.026,0,w,.097,d+.031,trim,M)
	if d>.48 and w>2.2:
		for j in int(w/.9): _screw(g,-w*.5+.49+j*.9,h+.096,0,.142,"d5c1a0")
	for i in range(n+1):
		var x:float=-.5*w+i*w/n
		g.box(x,h*.58,0,.112,h*1.08,d+.056,enamel,S)
		g.box(x,h*1.14,0,.129,.082,d+.064,trim,K)
	match level:
		3,5,6:
			g.box(0,h*.86,0,w,.28,d*.48,"92c9dd",G)
			g.box(0,h*.89,0,w,.05,d+.023,trim,L)
			if level==6:
				for i in n:
					var x:float=-w*.5+(i+.5)*w/n
					g.box(x,.525,0,w/n*.89,.47,d+.01,"5b92a3",S)
					g.box(x-.19,.53,0,.116,.44,d+.024,"c2e5e7",T,Vector3(0,0,-23))
		4:
			g.box(0,.65,0,w,.61,d,"274b86")
			for i in int(w/.51):
				var t:float=-w*.5+(i+.5)*.51
				g.box(t,.67,0,.157,.56,d+.021,"f3e1cb" if i%2 else "ef5241",K,Vector3(0,0,-24))
		7:
			for i in int(w/.22):
				g.tube(-w*.5+(i+.5)*.22,.61,0,.214,1.02,d+.01,"9a1838" if i%2==0 else "c02539",S)
				g.orb(-w*.5+(i+.5)*.22,1.26,0,.104,.093,.116,"ffbb66",N)
		8,10,12:
			var colour: String=lamp if level==12 else trim
			g.box(0,.81,0,w,.28,d+.041,NIGHT,M)
			g.box(0,.82,0,w,.098,d+.048,colour,L if level==12 else S)
			for i in int(w/.62):
				g.box(-w*.5+(i+.5)*.62,.47,0,.05,.43,d+.033,"29374a",M)
		11:
			_books(g,-w*.5+.12,.28,0,w-.24,.59,d+.019)

func stock(g:Geo,items:Geo,w:float,d:float,i:int) -> void:
	g.shade(0,.018,0,w*1.56,d*2.22,.78)
	g.soft(0,.32,0,w,.64,d,enamel)
	g.box(0,.48,0,w,.063,d+.035,trim,S)
	g.soft(0,.7,0,w+.018,.12,d+.033,wall,S)
	var n:=maxi(1,int(w/.84))
	match level:
		2:
			_fish_box(items,0,.764,0,w-.12,d-.09)
		3:
			for j in n: _suitcase(items,-w*.5+(j+.5)*w/n,.75,0,w/n-.065,d*.77,j)
		4,8:
			for j in n:
				_crate(items,-w*.5+(j+.5)*w/n,.76,0,w/n-.067,.46+(j%2)*.21,d*.86,["c39560","96764e","b55d41"][j%3])
		5:
			for j in n: _jewel(items,-w*.5+(j+.5)*w/n,.77,0,.81,j)
			items.box(0,1.14,0,w-.025,.83,d-.02,"b4bfe5",G)
		6:
			for j in n:
				var x:float=-w*.5+(j+.5)*w/n
				items.tube(x,.83,0,.52,.11,.52,"61352c",M)
				items.tube(x,1.,0,.21,.31,.21,"92643e",S)
				items.orb(x,1.21,0,.62,.24,.39,"d39446",M,Vector3(0,0,32))
				items.orb(x,1.41,0,.46,.47,.54,"e7b373",M)
				items.orb(x,1.58,0,.47,.13,.51,"8d572e",M,Vector3(0,0,11))
		7:
			for j in n: _seat(items,-w*.5+(j+.5)*w/n,.76,0,w/n)
		9,10:
			for j in n:
				for k in 3:
					items.soft(-w*.5+(j+.5)*w/n,.864+.188*k,0,w/n-.165,.19,.69,"ce9638" if j%2==0 else "b29352",S,Vector3(0,5*k,0))
		11:
			_books(items,-w*.5+.04,.76,0,w-.08,.74,d*.71)
		12:
			for j in n:
				var x:float=-w*.5+(j+.5)*w/n
				items.tube(x,.89,0,.62,.22,.62,"65849e",M)
				items.tube(x,1.26,0,.44,.62,.44,"39ecfd" if j%2 else "cf61ff",L)
				items.tube(x,1.57,0,.57,.13,.57,"3e5468",M)
				items.tube(x,1.66,0,.39,.062,.39,lamp,L)

# 02 · refrigerated wharf
func _runout(g:Geo,x:float,z:float,angle:float,ice:bool) -> void:
	# Recessed roller bed after the conveyor. The far buffer and worn side
	# guards frame the outlet without closing the aisle beside the chute.
	g.pose(x,0,z,Vector3(0,angle,0))
	var paint:="2896ae" if ice else "ae6133"
	var lip:="c1e0d6" if ice else "db9a51"
	g.soft(0,.026,.517,2.12,.052,1.124,NIGHT,M)
	for i in 5:
		g.tube(0,.033,.119+i*.19,1.0*.136,1.96,.142,"8195a1" if ice else "7e7576",M,SIDE)
	for s in [-1.,1.]:
		g.soft(s*1.021,.119,.529,.129,.235,1.136,paint,S)
		g.box(s*1.02,.247,.53,.078,.019,1.106,lip,S)
		g.soft(s*1.02,.238,.998,.193,.168,.206,NIGHT,M)
		g.tube(s*1.02,.336,.998,.145,.047,.145,lip,S)
	g.soft(0,.127,1.092,2.168,.255,.155,paint,M)
	g.box(0,.26,1.096,1.994,.028,.094,lip,S)
	for j in range(-2,3):
		g.box(j*.412,.27,1.097,.134,.047,.123,NIGHT,M)
	g.pose()

func _port(g:Geo) -> void:
	_runout(g,-8.738,-4.55,-90.,true)
	for j in 9:
		var x:float=-9.84+.33*sin(j*2.7)
		var z:float=-5.51+j*.231
		g.gem(x,.078,z,.204,.168,.252,"a9daed",S,Vector3(13,j*52,8))
	for x in [-12.67,12.58]:
		for z in [-6.,-3.67,-1.34,1.02,3.3,7.97]:
			g.tube(x,.26,z,.48,.52,.48,"825033",S)
			g.tube(x,.47,z,.54,.108,.54,"393642",M)
			g.tube(x,.572,z,.42,.075,.42,"da9157",S)
		for z in [-4.8,-1.8,2.75,6.08]:
			var x1:float=x+signf(x)*.49
			g.tube(x1,.02,z,.84,.39,.84,NIGHT)
			g.tube(x1,.23,z,.54,.032,.54,BLACK)
			g.soft(x1,.084,z,.19,.48,.98,"e79044",S)
		for z in [-3.2,3.84]:
			_buoy(g,x+signf(x)*1.32,z)
	for x in [-11.92,-8.2,-5.27,-2.24,1.,4.05,7.,10.02,12.3]:
		g.tube(x,.156,8.08,.38,.32,.38,"885a42")
		g.tube(x,.297,8.08,.45,.142,.45,"f3a340",S)
		g.tube(x,.39,8.08,.32,.11,.32,NIGHT)
	_hazard(g,4.98,7.77,10.44,"dfbd61")
	_hazard(g,-5.38,7.77,3.07,"dfbd61")
	for x in [-11.74,-10.44]:
		g.box(x,.003,-3.25,.071,.007,4.8,"ebb865",S)
	for x in [6.27,9.1]:
		g.box(x,.003,.6,.052,.007,6.39,"e7c067",S)
	for i in range(7):
		g.box(7.73,.004,4.69+i*.29,2.95,.008,.087,"bfcfce",S)
	# Ice chutes and wind chop.
	stage._lamp(Vector3(-.1,2.16,-1.04),"55dafa",2.2,6.1)

func _buoy(g:Geo,x,z) -> void:
	g.orb(x,-.41,z,.91,.81,.91,"cc3330",S)
	g.tube(x,-.25,z,.851,.19,.851,"fde5b4",S)
	g.tube(x,.36,z,.11,1.15,.11,"506779",M)
	g.tube(x,.92,z,.34,.22,.34,"ff5c24",N)
	g.light(x,.93,z,1.5,1.5,"ff6a22",.52)

func _fish_box(g:Geo,x,y,z,w,d) -> void:
	g.soft(x,y+.18,z,w,.36,d,"1e617e",S)
	g.box(x,y+.41,z,w+.044,.092,d+.044,"66bad7",S)
	g.box(x,y+.469,z,w-.115,.051,d-.127,"c8e7f1")
	var n:=maxi(1,int(w/.459))
	for i in n:
		var u:float=x-w*.5+w*(i+.5)/n
		g.orb(u,y+.562,z,.279,.224,d*.78,"40749a" if i%2 else "4692af",S)
		g.orb(u-.052,y+.63,z+.043,.154,.12,d*.53,"8fd1de",S)
		g.cone(u,y+.53,z-d*.316,.266,.19,.183,"30516e",S,FRONT)
		g.orb(u,y+.631,z+d*.29,.054,.075,.059,NIGHT)
		g.box(u+.107,y+.556,z-d*.21,.076,.15,.17,"ecfdff",S,Vector3(6,17,19))

func _pier(g:Geo,w:float,d:float,i:int) -> void:
	if i==0:
		g.box(0,.27,0,w,.54,d,"313b48",M)
		for x in range(-12,13,2):
			g.soft(x,.72,.04,1.92,.44,d-.2,"476278" if x%4==0 else "336576",S)
			g.box(x,.98,.0,1.7,.13,d-.28,"91c2d4")
			for j in 4: g.box(x-.6+j*.4,1.051,.0,.09,.058,d-.28,"c9f0f8",S)
			g.box(x,.59,.86,1.85,.14,.09,"213141",M)
			if x%4==0:g.box(x,.59,.915,.91,.078,.062,"74e7f7",L)
		return
	if i==2:
		g.soft(0,.46,0,w,.92,d,"174567")
		g.soft(0,.95,0,w,.114,d,"ff7047")
		for z in [-1.65,0.,1.65]:
			g.soft(0,1.18,z,w-.32,.43,1.52,"3c738d")
			g.soft(0,1.43,z,w-.44,.12,1.35,"94aaa9",S)
			for x in [-.7,.71]:
				g.tube(x,1.536,z,1.05,.066,1.05,"1d384f",M)
				var blade:=_motor(g.parent,x,1.62,z,x*2.32)
				for j in 4: blade.box(0,0,0,.89,.038,.096,"53718b",S,Vector3(0,j*45,0))
				blade.tube(0,.072,0,.18,.083,.18,"b3c0bc",S)
				blade.flush()
		return
	# A cutout of the harbour inside the jetty. The trawler itself is solid.
	_pond(g,w,d,2)
	for x in [-w*.5,w*.5]:
		g.box(x,.13,0,.18,.26,d,"775348")
	for z in [-d*.5,d*.5]:
		g.box(0,.13,z,w,.26,.18,"775348")
	g.orb(-.14,.32,0,10.65,.81,3.57,"c13b31",S)
	g.soft(-.24,.51,0,8.91,.72,3.45,"be312b",S)
	g.soft(-.19,.91,0,9.27,.19,3.51,"fff0ca")
	g.soft(-.27,1.014,0,8.91,.103,3.23,"ad7e55")
	for z in [-1.36,1.36]:
		g.box(0,1.13,z,8.6,.17,.108,"d0d6bf",S)
		for q in range(-4,5,2):
			g.tube(q,1.29,z,.11,.58,.11,"dadddb",S)
		g.box(0,1.59,z,8.27,.062,.079,"b8d2d8",M)
	for q in range(-4,5):
		g.tube(q+.05,.75,1.7,.49,.196,.49,"171d2a",0,FRONT)
		g.tube(q+.05,.75,1.817,.267,.044,.267,"4d4e54",M,FRONT)
	# Wheelhouse, amber beacons and shrimp baskets.
	g.soft(-2.12,1.68,.08,3.07,1.27,2.08,"f5eade")
	g.soft(-2.12,2.07,.08,3.14,.57,2.11,"213f55",M)
	g.soft(-2.12,2.391,.08,3.43,.21,2.22,"e15b3e",S)
	for xx in [-3.05,-2.12,-1.20]:
		g.box(xx,2.08,1.142,.79,.43,.065,"4b90a7",S)
	g.signboard("冰 鲜 02",-2.1,1.568,1.099,.46,"134260")
	g.tube(-2.05,2.76,.11,.153,.57,.153,"f5e4c6",M)
	g.tube(-2.05,3.028,.11,.37,.17,.37,"ffc858",N)
	g.box(-2.05,2.87,.11,1.53,.097,.09,"d4e1d9",S)
	for xx in [.59,2.88]:
		_fish_box(g,xx,1.095,0,2.,2.27)

# 03 · The Cat's Paw Hotel
func _suitcase(g:Geo,x,y,z,w,d,j) -> void:
	var c:String=["9c332e","13625d","ab7040","8c2953"][j%4]
	g.soft(x,y+.267,z,w,.533,d,c,S)
	for s in [-1.,1.]:
		g.box(x+s*w*.29,y+.27,z,.053,.561,d+.016,"e7ab65",M)
		g.box(x+s*.13,y+.261,z+d*.51,.041,.06,.13,GOLD,M)
	g.box(x,y+.256,z+d*.512+.06,.281,.046,.071,"473330",M)

func _palm(g:Geo,x,y,z,h:=1.) -> void:
	g.cone(x,y+.34*h,z,.47*h,.65*h,.47*h,COPPER,S,Vector3(180,0,0))
	g.tube(x,y+.632*h,z,.73*h,.155*h,.73*h,trim,M)
	for i in 9:
		var a:=float(i)*TAU/9.
		var tone: String=["387960","528541","245b3b"][i%3]
		g.orb(x+.245*h*cos(a),y+1.014*h,z+.245*h*sin(a),.42*h,1.01*h,.26*h,tone,S,Vector3(0,-rad_to_deg(a),-37.-(i%4)*9.))

func _hotel(g:Geo) -> void:
	g.box(0,1.17,-7.69,25.91,2.35,.44,"57252d")
	for i in range(-11,13,3):
		g.soft(i,.93,-7.51,2.38,1.91,.262,"3d222a")
		g.box(i,.93,-7.348,2.17,1.79,.093,"96443b")
		g.box(i,.986,-7.286,1.82,.93,.037,"732f2e",S)
		g.tube(i+.722,.89,-7.227,.18,.096,.18,GOLD,M,FRONT)
		g.signboard("2%02d"%((i+11)/3+1),i,1.04,-7.205,.38,BONE,Vector3.ZERO,0,1.,1)
		g.box(i+1.508,1.08,-7.385,.13,2.24,.23,GOLD,M)
		g.soft(i+1.508,1.36,-7.259,.39,.59,.24,"ffd586",L)
	for x in [-12.89,12.79]:
		g.box(x,.61,.22,.44,1.22,15.89,"543539")
		g.box(x,1.236,.22,.46,.126,15.89,GOLD,M)
		for z in [-6.53,-3.6,3.1,7.59]: _palm(g,x,.79,z)
	_mat(g,-.15,5.8,6.38,3.66,"d6a459","8d2938")
	g.signboard("LE CHAT",0,.016,5.63,.94,"deae75",TOP,0,1.,1)
	g.signboard("金 爪 大 酒 店",0,.017,6.54,.383,"f6cf9b",TOP)
	for x in [-5.99,6.14]:
		g.box(x,.003,-4.65,3.4,.003,3.48,"863038")
		g.box(x,.006,-4.65,3.25,.003,3.30,"b54c3a")
	# A brass pivot holds the tilted mirror directly below the moving prism.
	g.soft(0,.973,-2.551,.68,.362,.44,"a26e35",M)
	for x in [-.825,.825]:
		g.tube(x,1.141,-2.563,.121,.721,.13,GOLD,M)
		g.tube(x,1.371,-2.516,.222,.165,.231,"f1b958",S,SIDE)
	g.pose(0,1.394,-2.692,Vector3(-41,0,0))
	g.soft(0,0,0,1.585,.879,.112,GOLD,S)
	g.soft(0,0,.054,1.49,.751,.085,"243f4d",S)
	g.soft(0,0,.114,1.362,.659,.068,"6da6b4",K)
	g.box(-.341,0,.162,.122,.666,.013,"cce6dd",S,Vector3(0,0,-27))
	g.box(-.192,0,.163,.044,.667,.013,"b7deda",S,Vector3(0,0,-27))
	g.box(.498,0,.159,.072,.623,.014,"a7cfc6",S,Vector3(0,0,-27))
	g.pose()
	# Brass threshold and a real pile runner below the lift.
	g.box(6.2,.013,-2.114,3.58,.025,.37,"744c35",M)
	for j in 3:g.box(6.2,.028,-2.22+j*.106,3.456,.009,.049,"d7a765",S)
	_mat(g,6.2,-.99,3.397,1.946,"e0ae5a","973337")
	g.tube(6.2,.015,-.807,.773,.008,.498,"dfaf58",S)
	for j in 4:
		var u:float=(j-1.5)*.241
		g.tube(6.2+u,.015,-1.216+abs(u)*.283,.185,.008,.207,"dfaf58",S)
	for x in [-9.75,8.48]:
		for i in 7: g.box(x,.004,-1.71+i*.82,.73,.006,.104,"a28a52",S)
	for x in [-11.,10.07]: stage._lamp(Vector3(x,2.87,.54),"fdb267",2.23,4.95)

func _lobby(g:Geo,w:float,d:float,index:int) -> void:
	if index==2:
		# A gilded lucky cat in the circular lobby fountain.
		g.soft(0,.227,0,w,.45,d,"433436",M)
		g.tube(0,.582,0,w-.1,.34,d-.1,"c68c42",M)
		g.tube(0,.741,0,w-.35,.144,d-.35,"125d64",S)
		_rim(g,0,0,1.76,.056,"6bc9ae",.82,M)
		g.tube(0,.971,0,2.26,.433,2.26,"663536",S)
		g.tube(0,1.218,0,2.35,.111,2.35,"dd9c4b",M)
		g.orb(0,1.67,0,1.55,1.28,1.21,"e8a449",S)
		g.orb(0,2.25,.1,1.78,1.42,1.41,"f5c569",S)
		for s in [-1.,1.]:
			g.cone(s*.52,2.78,.21,.52,.91,.50,"f2ae4a",S,Vector3(0,0,-s*19))
			g.orb(s*.341,2.37,.745,.131,.234,.12,BLACK)
			g.soft(s*.41,2.15,.767,.22,.083,.072,CRIMSON)
		g.orb(0,2.22,.806,.17,.12,.084,BLACK)
		g.orb(.89,2.14,.61,.49,.88,.51,"f8bb57",S)
		g.tube(.89,2.09,.61,.52,.143,.54,"ce2935",S)
		g.tube(0,1.55,.68,.61,.142,.61,"b86132",M,FRONT)
		g.signboard("福",0,1.58,.782,.44,"ffeba7")
	else:
		g.soft(0,.37,0,w,.74,d,"432230")
		g.soft(0,.78,0,w,.155,d,trim,S)
		g.soft(0,.88,0,w-.13,.12,d-.18,"63263a")
		for j in 3:
			var z:float=-d*.31+j*d*.31
			g.soft(0,1.01,z,w*.87,.36,d*.29,"aa3c41",S)
			g.soft(0,1.33,z-.447,w*.85,.59,.24,"6d253b",S)
			for x in [-1.,1.]:
				g.soft(x*w*.352,1.268,z,.26,.25,.83,"b6763f",S)
		_palm(g,.05,.97,-d*.401,1.18)


# 04 · overnight airmail
func _airport(g:Geo) -> void:
	for x in [-12.38,12.35,-6.64,6.14]:
		g.box(x,.002,.3,.062,.004,14.87,"ead9b4",S)
		for j in 10:
			var z:float=-6.7+j*1.54
			g.box(x+.136,.003,z,.055,.004,.916,"c6cfd5",S)
			if abs(x)>11.:
				g.tube(x,.047,z,.179,.088,.179,"4aeaff",L)
				g.light(x,.099,z,.875,.875,"58ddff",.73)
	for x in [-11.,-.14,10.88]:
		for i in 8: g.box(x-1.27+i*.365,.006,7.28,.191,.007,1.16,"c6cad1",S)
	g.signboard("N",9.154,.013,4.93,2.31,"f2e8c3",TOP,0,.94,1)
	g.signboard("AIR MAIL",-.04,.014,5.88,.676,"d7cfa6",TOP,0,.94,1)
	for x in [-13.54,13.44]:
		g.box(x,.152,.32,1.48,.3,15.63,"354055",M)
		for z in [-6.,-2.,2.,6.]:
			g.soft(x,.528,z,1.17,.73,3.73,"303f55")
			g.soft(x,.883,z,1.12,.193,3.58,"47576a",M)
			g.box(x,.99,z,.93,.073,.16,"ff973b",L)
			g.box(x,.99,z+.45,.93,.073,.16,"ffeece",S)
	for x in range(-12,14,2):
		g.box(x,.55,-7.82,1.93,1.16,.63,"b43735" if x%4==0 else "d9cfb5")
		g.tube(x,1.2,-7.82,.27,.2,.27,"ff8754",L)
	for x in [-6.32,2.48,11.23]:
		g.tube(x,1.07,-7.67,.094,2.81,.094,GREY,M)
		for i in 3: g.soft(x+.35*i,2.32-.08*i,-7.56,.366,.44-.05*i,.4-.05*i,"dc452f" if i%2==0 else "eddfcd",S,Vector3(0,0,-12))
	# Large painted envelope on the sorting floor.
	g.pose(3.79 if vintage else 3.74,.002,-2.57 if vintage else -3.77)
	for x in [-1.,1.]:
		g.box(x*.979,0,0,.058,.007,1.28,"b5c8d5",S)
		g.box(x*.478,0,-.255,1.19,.007,.066,"b5c8d5",S,Vector3(0,x*38.,0))
		g.box(0,0,x*.608,1.96,.007,.058,"b5c8d5",S)
	g.pose()

func _airplane(g:Geo,w:float,d:float) -> void:
	g.soft(0,.134,0,w,.27,d,"263244",S)
	g.soft(0,.278,0,w-.21,.067,d-.224,"344a61",S)
	for x in [-1.69,1.69]: g.box(x,.325,0,.061,.018,d-.431,"f5ca65",S)
	g.orb(0,1.07,.09,1.35,1.34,5.23,"e4ebe4",S)
	g.orb(0,1.036,1.89,1.21,1.13,1.71,"f2e6cc",S)
	g.orb(0,1.365,1.918,1.09,.71,.97,"234467",S)
	g.box(0,1.689,1.93,.076,.053,.71,"dbe0de")
	g.box(0,1.71,.308,.186,.081,2.05,"e74733")
	g.soft(0,1.75,-1.88,.166,1.18,.79,"d13a34",S,Vector3(-21,0,0))
	for s in [-1.,1.]:
		g.soft(s*1.32,1.053,.04,1.94,.219,1.016,"dfeaf0",S,Vector3(0,s*13,0))
		g.soft(s*2.041,1.07,-.14,.29,.218,1.01,"ef493a",S,Vector3(0,s*13,0))
		g.soft(s*.71,1.35,-1.85,1.26,.136,.52,"f9d8ab",S,Vector3(0,s*18,0))
		g.tube(s*1.268,.768,.675,.695,1.24,.695,"d35633",S,FRONT)
		g.tube(s*1.268,.768,1.313,.591,.089,.59,NIGHT,M,FRONT)
		g.orb(s*1.268,.768,1.406,.232,.232,.30,GREY,M)
		for j in 6:g.orb(s*.6,1.311,1.066-j*.33,.094,.149,.194,"286186",S)
		g.tube(s*2.15,1.23,-.13,.142,.154,.142,"ff3535" if s>0 else "32ee9f",N)

# 05 · violet and gold jewelry salon
func _gemini(g:Geo) -> void:
	if vintage:
		_rim(g,9.54,-3.44,2.34,.059,trim)
		_rim(g,9.54,-3.44,2.19,.034,trim)
		g.signboard("GEMINI",9.54,.011,-3.57,1.12,"dcac65",TOP,0,1.,1)
		g.signboard("双 星 珠 宝",9.54,.012,-2.65,.36,"dfc693",TOP)
		for x in [-3.74,-1.07,1.6]:
			for s in [-1.,1.]:
				g.box(x+s*.379,.004,2.262,.057,.005,1.15,"9d774f",S,Vector3(0,-s*37,0))
				g.box(x+s*.53,.004,1.587,.059,.005,.535,"9d774f",S,Vector3(0,s*43,0))
			g.box(x,.004,1.38,.79,.005,.063,"9d774f",S)
			g.box(x,.004,1.809,1.43,.005,.045,"9d774f",S)
	else:
		_rim(g,10.43,.12,1.661,.052,trim)
		_rim(g,10.43,.12,1.534,.031,trim)
		g.signboard("GEMINI",10.43,.011,-.017,.818,"dcac65",TOP,0,1.,1)
		g.signboard("双 星 珠 宝",10.43,.012,.764,.31,"dfc693",TOP)
		for x in [-2.76,-.09,2.58]:
			for s in [-1.,1.]:
				g.box(x+s*.379,.004,5.512,.057,.005,1.15,"9d774f",S,Vector3(0,-s*37,0))
				g.box(x+s*.53,.004,4.837,.059,.005,.535,"9d774f",S,Vector3(0,s*43,0))
			g.box(x,.004,4.63,.79,.005,.063,"9d774f",S)
			g.box(x,.004,5.059,1.43,.005,.045,"9d774f",S)
	for x in [-12.98,12.83]:
		g.box(x,.57,.34,.78,1.201,15.92,"280e38")
		g.box(x,1.2,.34,.81,.191,15.93,trim,M)
		for j in 6:
			var z:float=-6.63+j*2.78
			g.tube(x,1.05,z,.98,2.11,.98,"48375a",S)
			g.tube(x,2.08,z,1.087,.22,1.087,trim,M)
			g.gem(x,2.5,z,.73,.65,.73,lamp,L)
			g.light(x,2.018,z,2.39,2.39,"d267fa",.31)
	g.box(.02,.93,-7.72,26.,1.86,.5,"321f4a")
	for i in 8:
		var x:float=-11.24+i*3.2
		g.soft(x,1.21,-7.53,3.03,1.94,.34,trim,M)
		g.soft(x,1.22,-7.42,2.87,1.72,.28,"311936",S)
		g.box(x,.665,-7.21,2.42,.11,.12,"aa7f4a",S)
		for j in [-1.,1.]: _jewel(g,x+j*.482,.702,-7.128,1.19,i)
		g.box(x,2.0,-7.27,1.934,.08,.13,"fbd692",L)
	for x in [-10.89,-1.,7.5]: _crosslight(g,x,-4.41,4.15,"a564df")

func _jewel(g:Geo,x,y,z,u,i) -> void:
	var c:String=["e061e8","ffd260","36eab4","f25c7a"][i%4]
	g.cone(x,y+.18*u,z,.55*u,.38*u,.41*u,"ded3bf",S)
	g.tube(x,y+.37*u,z,.223*u,.146*u,.22*u,"e5dbc1",S)
	g.gem(x,y+.542*u,z,.58*u,.32*u,.57*u,c,L,Vector3(180,0,0))
	g.gem(x,y+.769*u,z,.58*u,.126*u,.57*u,c,N)
	g.orb(x-.144*u,y+.75*u,z+.23*u,.104*u,.069*u,.071*u,"fffbef",L)

func _showcase(g:Geo,w:float,d:float,i:int) -> void:
	if i==3:
		g.soft(0,.326,0,w,.65,d,enamel,S)
		g.soft(0,.69,0,w+.057,.08,d+.057,trim,M)
		for z in [-.83,.83]:
			g.tube(0,.863,z,1.38,.33,1.38,"4d2545",S)
			_jewel(g,0,1.036,z,1.55,1 if z<0 else 0)
		return
	g.soft(0,.365,0,w,.73,d,enamel,S)
	g.soft(0,.732,0,w+.013,.062,d+.043,trim,S)
	g.box(0,1.17,0,w,.833,d,"b5d0f1",G)
	for k in range(-2,3): _jewel(g,k*.87,.78,0,.88,absi(k))
	for s in [-1.,1.]:
		g.box(0,1.584,s*d*.47,w,.048,.041,trim,L)
		g.box(s*w*.49,1.584,0,.054,.041,d,trim,L)
		for z in [-1.,1.]: g.box(s*w*.49,1.17,z*d*.47,.05,.851,.05,trim,M)

# 06 · mirrored gallery
func _salon(g:Geo) -> void:
	g.box(0,1.142,-7.708,25.98,2.28,.416,"72352a")
	for i in 10:
		var x:float=-11.396+i*2.54
		g.box(x,1.131,-7.57,2.46,2.251,.21,"eee0c3")
		stage._painting(g,x,1.23,-7.305,(i*5)%6)
		g.box(x,2.145,-7.01,1.12,.122,.20,"ffcd8a",L)
	for s in [-1.,1.]:
		var x:float=12.942*s
		g.box(x,.96,.33,.71,1.928,15.721,"6c433b")
		g.box(x,1.99,.33,.75,.17,15.803,trim,M)
		for j in 6:
			var z:float=-6.5+j*2.66
			g.box(x,2.127,z,.63,.17,2.46,"72b4c9",S)
			g.box(x,2.22,z+.359,.53,.028,.142,"cef7f4",L,Vector3(0,24,0))
			g.tube(x,2.183,z+1.297,.36,.36,.36,GOLD,M)
	for x in [-9.6,10.71]:
		for j in 12:
			var a:=TAU*j/12.
			g.box(x+cos(a)*1.01,.004,4.34+sin(a)*1.01,.858,.007,.075,"91564a",S,Vector3(0,-rad_to_deg(a)+35,0))
		g.tube(x,.004,4.34,1.12,.007,1.12,"d39c57",S)
	g.signboard("MIRROR HALL",7.93,.013,6.27,.856,"713f2d",TOP,0,1.,1)
	g.signboard("镜 厅 美 术 馆",7.93,.013,7.17,.394,"804636",TOP)
	for z in [.02,7.6]:
		g.box(0,.003,z,24.35,.006,.062,"835044",S)
	for x in [-12.26,12.18]:
		g.box(x,.003,.232,.062,.006,14.68,"835044",S)

func _sculpture(g:Geo,w:float,d:float,i:int) -> void:
	g.soft(0,.467,0,w,.928,d,"d6bd98",S)
	g.box(0,.2,0,w+.019,.172,d+.021,"583435",S)
	g.soft(0,.964,0,w+.043,.116,d+.029,"775344",S)
	if i==2:
		# Three suspended bronze rings on marble.
		g.tube(0,1.168,0,2.1,.34,2.1,"efe0cf")
		g.tube(0,1.396,0,1.9,.143,1.9,trim,M)
		for j in range(3):
			g.pose(0,1.997,0,Vector3(15+j*40,32+j*41,21))
			_rim(g,0,0,.98-j*.116,.147,GOLD,.0,M)
			for k in 20:
				var a:=k*TAU/20.
				g.soft((.98-j*.116)*cos(a),0,(.98-j*.116)*sin(a),.143,.149,.36,GOLD,M,Vector3(0,-rad_to_deg(a),0))
		g.pose()
		g.orb(0,2.036,0,.65,.65,.65,"ed7246",S)
	else:
		for j in range(-1,2):
			g.box(0,1.08,j*1.21,1.49,.111,1.116,"bf8741",M)
			g.box(0,1.177,j*1.21,1.37,.098,1.022,"6cadbd",S)
			g.box(.162,1.231,j*1.21,.12,.028,.97,"cef3ee",K,Vector3(0,35,0))
			g.box(.345,1.231,j*1.21,.048,.029,.98,"cef3ee",K,Vector3(0,35,0))


# 07 · midnight theatre
func _seat(g:Geo,x,y,z,u) -> void:
	g.soft(x,y+.109,z,u*.92,.21,.76,"521830",S)
	g.soft(x,y+.26,z+.133,u*.81,.19,.55,"b62939",S)
	g.soft(x,y+.412,z-.258,u*.82,.768,.267,"b62a44",S,Vector3(-9,0,0))
	g.soft(x,y+.693,z-.091,u*.62,.062,.062,"ff9060",S)
	for s in [-1.,1.]:
		g.soft(x+s*u*.45,y+.31,z,.08,.38,.74,"794128",M)
		g.soft(x+s*u*.45,y+.523,z,.1,.091,.68,trim,M)

func _theater(g:Geo) -> void:
	for i in 55:
		var x:float=-12.71+i*.47
		g.tube(x,1.28,-7.79,.59,2.57,.65,"b7253c" if i%2 else "821936",S)
	for i in range(-6,7):
		g.orb(i*2.,2.313,-7.469,2.74,.978,.74,"de3841",S)
		g.orb(i*2.,2.008,-7.329,2.31,.68,.51,"c46c34",S)
		g.orb(i*2.,2.13,-7.273,2.41,.731,.598,"b6233c",S)
	g.soft(0,1.232,-7.374,6.142,1.718,.32,"db9940",M)
	g.soft(0,1.228,-7.274,5.91,1.54,.28,"42162e",S)
	g.signboard("午 夜 大 剧 院",0,1.351,-7.022,.585,"ffdf93",Vector3(-17,0,0))
	g.signboard("MIDNIGHT",0,.773,-7.041,.269,"ffaa56",Vector3(-12,0,0),0,1.,1)
	for j in 13:
		for y in [.542,1.953]:
			g.orb(-2.826+j*.47,y,-7.029,.138,.133,.134,"ffd15c",N)
	for x in [-12.99,12.86]:
		g.box(x,.32,.391,.84,.66,15.712,"301224")
		for j in range(-2,6):
			var z:=j*1.39
			g.box(x,.96,z,.797,1.43,1.31,"5f162c",S)
			g.tube(x,1.02,z+.46,.42,1.76,.42,GOLD,M)
			g.orb(x,1.94,z+.46,.39,.38,.38,"ffcf73",L)
	for x in [-3.71,3.71]:
		stage._lamp(Vector3(x,3.02,-4.46),"ff435b",3.21,4.61)
		g.tube(x,.21,-7.62,.51,.52,.51,NIGHT)
		g.tube(x,.52,-7.58,.26,.19,.26,"ffc94a",N)
	for x in [-10.94,10.47]:
		for j in 3:
			g.box(x+j*.426,.003,5.312+j*.211,.097,.005,1.04,GOLD,S)
			g.orb(x+j*.426-.162,.005,5.813+j*.211,.41,.007,.229,GOLD,S)
		g.box(x+.431,.003,5.011,1.063,.004,.12,GOLD,S,Vector3(0,-26,0))
	# A musical stave set into the lobby mat. No notes encode a melody.
	_mat(g,.049,5.82,7.122,3.434,"ca8834","562039")
	g.signboard("MIDNIGHT",.07,.013,5.822,1.01,"d59855",TOP,0,1.,1)
	for z in [4.751,4.956,6.73,6.932]:
		g.box(.036,.009,z,5.74,.005,.038,trim,S)

func _box_seats(g:Geo,w:float,d:float,i:int) -> void:
	g.soft(0,.24,0,w,.47,d,"661934",S)
	g.box(0,.55,0,w,.137,d,"c38b43",M)
	g.soft(0,.719,0,w-.1,.198,d-.19,"361725")
	for row in 2:
		for col in 7:
			var x:float=-w*.411+col*w*.137
			var z:float=.67-row*1.364
			_seat(g,x,.811+row*.26,z,.997)
	for q in range(-7,8):
		g.tube(q*.482,.909,d*.459,.115,.112,.115,"ffc16a",N)
	for s in [-1.,1.]:
		g.tube(s*w*.468,1.336,0,.234,1.56,.227,GOLD,M)
		g.orb(s*w*.468,2.155,0,.368,.368,.368,"ffca75",L)

# 08 · freight district
func _canal(g:Geo,w:float,d:float,rect:Rect2) -> void:
	_pond(g,w,d,2)
	for s in [-1.,1.]:
		g.box(s*(w*.5-.109),.223,0,.27,.449,d,"3e5061",M)
		g.box(s*(w*.5-.109),.46,0,.246,.037,d,"ce7c33",S)
		for i in ceili(d/1.37):
			var z:float=-d*.5+.48+i*1.37
			g.tube(s*(w*.5-.222),.34,z,.44,.61,.44,"293443",M)
			g.tube(s*(w*.5-.222),.78,z,.347,.321,.347,"e88b35",S)
			g.tube(s*(w*.5-.222),.98,z,.268,.112,.268,"add3dc",L)
	if rect.position.y>0.:
		for i in 6:
			g.box(.25*cos(i*3.6),.028,-d*.37+i*1.22,.49,.043,.066,"9acfdc",G)
		for z in [1.73,3.414]:
			g.tube(0,.28,z,.17,2.38,.17,COPPER,M,SIDE)
			for x in [-.43,.43]: g.tube(x,.28,z,.209,.08,.214,GREY,M,SIDE)

func _freight(g:Geo,x,y,z,w,h,d,c) -> void:
	g.soft(x,y+h*.5,z,w,h,d,c)
	for s in [-1.,1.]:
		g.box(x+s*w*.487,y+h*.5,z,.117,h,d+.048,NIGHT,M)
		g.box(x,y+h*.98,z+d*s*.47,w+.02,.136,.094,NIGHT,M)
	for i in int(w/.31):
		var u:float=x-w*.5+.171+i*.31
		g.box(u,y+h+.041,z,.082,.087,d*.896,c,S)
		g.box(u,y+h*.511,z+d*.494,.077,h*.86,.066,c,S)

func _yard(g:Geo) -> void:
	# Water continues below the moving deck.
	_pond(g,2.51,3.88,2,Vector3(-.2,0,-1.75))
	g.box(-.197,.0004,-1.746,2.496,.001,3.823,"0b3449",M)
	for x in [-13.276,13.14]:
		g.box(x,.085,.402,.978,.17,16.11,"272f3a",M)
		for s in [-1.,1.]: g.box(x+s*.33,.165,.419,.074,.153,16.1,"78869a",M)
		for i in 28:
			var z:float=-7.16+i*.561
			g.box(x,.134,z,1.214,.121,.189,"603e28",S)
	for i in 5:
		var x:float=-10.702+i*5.238
		_freight(g,x,0,-8.22,5.2,1.786,1.46,["b65328","1d5b77","704345","37715d","c57922"][i])
		if i!=3:g.signboard(["C-71","X-36","A-08","","R-24"][i],x,.93,-7.386,.51,"e8ddc6",Vector3.ZERO,0,1.,1)
	for z in [-3.257,-.134]:
		g.box(.0,.003,z,24.17,.005,.06,"c09043",S)
		for i in 25:g.box(-11.96+i*1.,.003,z+.125,.592,.005,.054,"d8ae6a",S)
	for x in [-6.89,-3.71,3.94,7.84]:
		for s in [-1.,1.]:
			g.box(x,.005,-1.74+s*.627,1.972,.006,.143,"3f4651",S,Vector3(0,2.7,0))
	for x in [-2.24,1.89,4.68,6.58]:
		g.pose(x,0,-1.762,Vector3(0,90,0))
		_hazard(g,0,0,3.11,"ffad41")
		g.pose()
	for z in [2.76,7.553]:g.box(-6.12,.004,z,9.42,.007,.074,"dbc15b",S)
	g.signboard("BAY B",8.972,.011,5.807,1.403,"eba351",TOP,0,1.,1)
	for x in [-12.02,-2.93,5.93,11.56]:
		stage._lamp(Vector3(x,2.46,-6.278),"ff9917",1.527,4.692)
	for j in 8:
		g.box(2.06+j*.371,.003,6.614,.184,.006,2.004,"ad9c81",S,Vector3(0,23,0))

# 09 · underground mint
func _foundry(g:Geo) -> void:
	for s in [-1.,1.]:
		for z in [-6.52,-3.06,.4,3.86,7.32]:
			var x:float=s*12.95
			g.soft(x,.863,z,.844,1.742,3.31,NIGHT,M)
			g.box(x,1.782,z,.691,.12,3.07,"7d5342",M)
			for i in 4:
				g.box(x,1.86,z-.932+i*.611,.48,.066,.198,"ff5f18",N)
			g.tube(x,.541,z,.214,3.672,.214,"dc7633",M,FRONT)
	for x in [-12.47,-8.13,7.937,12.19]:
		stage._lamp(Vector3(x,2.463,2.688),"fe5721",3.372,4.641)
	_hazard(g,-.047,7.736,24.73,"ad7e41")
	for x in [-7.263,8.123]:
		for i in 6:
			g.box(x,.003,-3.4+i*1.04,.587,.006,.111,"d5772b",S)
	for x in [4.07,10.711]:
		g.tube(x,.004,5.82,2.636,.007,2.636,"272332",M)
		_spoke(g,x,.025,5.82,.994,.511,.199,"7b4f37",16,M)
		_rim(g,x,5.82,.791,.072,"875638",.009,M)
		g.tube(x,.009,5.82,.643,.008,.643,"d4924a",M)
	g.signboard("MINT",7.39,.013,5.68,1.121,"c8854b",TOP,0,1.,1)

func _mill(g:Geo,w:float,d:float,i:int) -> void:
	if i==0:
		g.box(0,.453,0,w,.891,d,"3a2d2a",M)
		for z in [-.35,.35]:
			g.tube(0,.907,z,.427,w,.427,COPPER,M,SIDE)
		for x in range(-12,13,2):
			if x==2:continue
			g.soft(x,1.226,0,.41,.982,d,NIGHT,M)
			g.box(x,1.775,0,.323,.163,.973,"faa035",L)
			g.box(x,1.177,d*.51,.163,.467,.132,"f67512",N)
		return
	# Steel beams cross a glowing furnace pit beneath two moving flywheels.
	_pond(g,w-.17,d-.17,9)
	for s in [-1.,1.]:
		g.box(s*w*.481,.371,0,.219,.749,d,NIGHT,M)
		g.box(0,.38,s*d*.477,w,.763,.256,NIGHT,M)
		g.box(s*w*.476,.836,0,.168,.193,d-.198,"905634",M)
		g.box(0,.811,s*d*.476,w-.18,.121,.155,"a76935",M)
		for j in 5:
			var x:float=-w*.422+j*w*.211
			_screw(g,x,.901,s*d*.476,.157,GREY)
	for z in [-1.39,0.,1.39]:
		g.tube(0,.578,z,.293,w,.293,"764533",M,SIDE)
		g.box(0,.812,z,w-.5,.11,.13,"ff7620",L)
	var scale:=minf(w,d)*.25
	for j in 2:
		var x:float=scale*(.745 if j==0 else -.732)
		var z:float=(1.025 if j==0 else -.86)
		var m:=_motor(g.parent,x,1.06,z,.38 if j==0 else -.51)
		_gear(m,0,0,0,scale*(.94 if j==0 else .78),"ae6830" if i==1 else "cc8946")
		m.flush()


# 10 · reserve bank
func _bank(g:Geo) -> void:
	g.box(0,1.063,-7.766,25.916,2.14,.621,"174c47")
	g.box(0,2.185,-7.703,25.71,.174,.744,"b28b55",M)
	for i in 6:
		var x:float=[-11.9,-7.1,-2.26,5.49,9.77,12.018][i]
		g.tube(x,1.01,-7.567,.72,2.489,.72,"d9caa8",S)
		g.tube(x,2.152,-7.567,.95,.211,.95,GOLD,M)
		g.tube(x,2.265,-7.567,1.041,.193,1.041,"dbc8a2",S)
		g.tube(x,.22,-7.567,.942,.457,.942,GOLD,M)
	g.soft(1.865,1.216,-7.454,5.729,1.609,.33,"ac874e",M)
	g.soft(1.865,1.224,-7.312,5.475,1.437,.23,"133737",S)
	g.signboard("中 央 银 行",1.865,1.33,-7.089,.711,"fff3c6",Vector3(-17,0,0))
	g.signboard("CENTRAL BANK",1.865,.77,-7.119,.271,"d1ad65",Vector3.ZERO,0,1.,1)
	# Two lanes of contrasting inlaid marble bound the old vault's truck shaft.
	g.box(-4.5,.005,-1.899,4.954,.009,10.979,"34615a",S)
	for x in [-6.331,-2.67]:
		g.box(x,.009,-1.929,.085,.006,10.828,"d1ab61",S)
		for i in 6:g.box(x+.126,.01,-6.431+i*1.835,.064,.005,1.003,"bf9f5d",S)
	_hazard(g,-4.5,3.72,4.547,"a09256")
	_rim(g,8.31,5.489,2.107,.092,"6d6e46")
	_rim(g,8.31,5.489,1.891,.048,"6d6e46")
	g.pose(8.31,.004,5.48)
	for j in 4:g.box(-.66+j*.44,0,0,.21,.005,1.12,"556648",S)
	for z in [.674,.882]:g.box(0,0,z,1.942,.005,.112,"526647",S)
	for s in [-1.,1.]:g.box(s*.484,.001,-.939,1.139,.005,.122,"526647",S,Vector3(0,-s*23.,0))
	g.box(0,0,-.671,2.079,.006,.111,"526647",S)
	g.pose()
	for x in [-12.965,12.869]:
		g.box(x,.369,.33,.663,.776,15.744,enamel)
		g.box(x,.831,.33,.691,.172,15.77,GOLD,M)
		for z in [-6.862,-3.573,-.284,3.005,6.294]:
			g.tube(x,1.044,z,.763,2.121,.763,"efe3bd",S)
			g.tube(x,2.091,z,.92,.276,.92,GOLD,M)
			g.tube(x,2.314,z,.741,.232,.741,"efe7c2",S)
	stage._lamp(Vector3(-9.72,3.77,-2.38),"ffd277",2.89,5.62)

func _vault(g:Geo,w:float,d:float,i:int) -> void:
	g.soft(0,.501,0,w,1.002,d,"213c3c",M)
	g.box(0,.118,0,w,.191,d+.058,trim,M)
	g.box(0,1.001,0,w,.126,d+.043,trim,M)
	if i==0:
		g.soft(0,1.128,0,w-.238,.161,d-.261,"42564e",S)
		g.tube(0,1.281,-.221,5.25,.29,5.25,"141d21",M)
		g.tube(0,1.443,-.221,4.962,.168,4.962,"b58b52",S)
		g.tube(0,1.594,-.221,4.64,.188,4.64,"536268",M)
		g.tube(0,1.733,-.221,4.19,.133,4.19,"21383d",M)
		_spoke(g,0,1.826,-.221,1.657,.543,.201,"ba9352",16,S)
		var wheel:=_motor(g.parent,0,1.891,-.221,-.127)
		wheel.tube(0,.034,0,2.592,.121,2.592,"846338",M)
		wheel.tube(0,.163,0,2.219,.124,2.219,"344950",M)
		for j in 4:wheel.soft(0,.273,0,2.711,.135,.141,"daad66",S,Vector3(0,j*45.,0))
		wheel.tube(0,.385,0,.941,.167,.941,GOLD,S)
		wheel.tube(0,.478,0,.646,.061,.646,"233241",M)
		wheel.flush()
		for s in [-1.,1.]:
			for xx in [-1.89,-.647,.647,1.89]:
				g.box(xx,1.273,s*3.527,1.181,.207,1.452,NIGHT,M)
				g.box(xx,1.373,s*3.527,1.113,.126,1.341,"94693d",M)
				g.box(xx,1.473,s*3.527,1.022,.078,1.161,"3d625d",S)
				g.box(xx,1.521,s*3.527,.49,.044,.17,trim,M)
		g.signboard("VAULT • AU",0,1.266,4.611,.41,"e7c98b",TOP,0,1.,1)
	else:
		for j in 6:
			var z:float=-d*.397+j*d*.159
			g.soft(0,1.148,z,w*.846,.236,d*.139,"497476",M)
			g.box(.0,1.272,z,w*.65,.05,.148,trim,S)
			for x in [-.672,.672]:
				g.tube(x,1.361,z,.263,.164,.263,"9c773d",S)

# 11 · observatory stacks
func _books(g:Geo,x,y,z,w,h,d) -> void:
	var count:=maxi(1,int(w/.171))
	var colors:=["935350","394857","98744b","386154","6e3c3c","90574c","495359","a48c53"]
	for i in count:
		var u:float=x+(i+.5)*w/count
		var a:float=h*(1.-(i*7%11)*.027)
		var c:String=colors[(i*5+roundi(absf(x)))%8]
		g.box(u,y+a*.5,z,w/count*.91,a,d,c)
		g.box(u,y+a*.91,z,w/count*.91,a*.063,d+.016,"cbad6e",S)
		g.box(u,y+a*.175,z,w/count*.91,a*.048,d+.014,"bb9258",S)
		g.box(u,y+a+.008,z,w/count*.66,.022,d*.87,"d7b784")

func _archives(g:Geo) -> void:
	g.box(0,1.144,-7.70,25.938,2.27,.461,"372135")
	for x in range(-12,13,3):
		for y in [.244,1.273]:
			g.box(x,y,-7.392,2.95,.166,.515,"966542",S)
			_books(g,x-1.407,y+.093,-7.383,2.818,.876,.421)
		g.box(x+1.46,1.17,-7.409,.145,2.416,.55,"5c3429",S)
		g.soft(x+1.46,1.46,-7.079,.328,.548,.261,"ffd275",L)
	g.box(0,2.384,-7.566,26.11,.203,.79,"ac7434",M)
	for x in [-13.635,13.577]:
		g.box(x,.146,.3,.982,.329,15.711,"452536")
		for i in 6:
			var z:float=-6.126+i*2.577
			var cog:=_motor(stage,x,.476,z,(-.283 if i%2 else .292))
			_gear(cog,0,0,0,.99,GOLD,.25)
			cog.flush()
	g.signboard("ARCHIVES",5.57,.013,6.117,1.022,"cb9a6a",TOP,0,1.,1)
	g.signboard("钟 塔 档 案 馆",5.57,.013,7.011,.379,"d4ac67",TOP)
	var c:=Vector2(-6.049,-.029)
	_rim(g,c.x,c.y,3.827,.073,"d79e63")
	_rim(g,c.x,c.y,3.564,.038,"c08959")
	_rim(g,c.x,c.y,2.587,.079,"442d24")
	for i in 60:
		var a:float=i*TAU/60.
		var major:bool=i%5==0
		g.box(c.x+3.289*cos(a),.006,c.y+3.289*sin(a),.41 if major else .237,.005,.121 if major else .063,"d7a45f",S,Vector3(0,-rad_to_deg(a),0))
	for i in 12:
		var a:float=(i-3)*TAU/12.
		g.signboard(str(i if i!=0 else 12),c.x+2.712*cos(a),.013,c.y+2.712*sin(a),.42,"dcb472",TOP,0,1.,1)
	for i in 2:
		if vintage:
			var pointer:=_motor(stage,c.x,.017+i*.006,c.y,.142 if i==0 else .03)
			pointer.box(-1.373 if i==0 else .94,0,0,2.946 if i==0 else 1.99,.003,.133 if i==0 else .214,"dac080" if i==0 else "b58743",S)
			pointer.flush()
			continue
		# The actual hands are geared to the escapement in the simulation.
		g.tube(c.x,.027+i*.003,c.y,.86-i*.277,.012,.86-i*.277,"efc584",S)
	for x in [3.379,10.601]:
		stage._lamp(Vector3(x,2.511,.13),"ec9759",2.911,4.623)

# 12 · suspended laboratory
func _lab(g:Geo) -> void:
	for i in range(-4,5):
		var x:=i*2.924
		g.soft(x,.873,-7.805,2.714,1.786,.614,"202b49",M)
		g.soft(x,1.834,-7.621,2.572,.193,.451,"536f98",M)
		g.box(x,1.956,-7.672,1.964,.074,.147,"5cdcff" if i%2 else "8b65fb",L)
		for j in 8:
			var xx:float=x-.971+j*.281
			g.box(xx,.984,-7.474,.173,1.361,.064,"101631",K)
			g.box(xx,1.03,-7.425,.072,.218+(j*3%7)*.114,.03,"66c5f5" if j%2 else "9c56eb",L)
	for x in [-13.07,12.924]:
		for z in [-6.49,-3.62,-.75,2.12,4.99,7.86]:
			g.soft(x,.191,z,.868,.389,2.646,"344d70",M)
			g.soft(x,.367,z,.594,.143,1.861,"71d9ff" if z<0. else "b38aff",L)
			g.soft(x,.58,z,.348,.264,1.212,"1a243a",M)
	for s in [-1.,1.]:
		g.box(0,.003,7.399+s*.083,23.71,.006,.047,"49728b",S)
		g.box(-5.446+s*1.327,.005,-5.07,.062,.006,2.677,"5d80ad",S)
		g.box(8.473+s*1.584,.004,-3.357,.071,.006,6.29,"4f77a1",S)
	for x in [-3.42,1.257,5.94,10.643]:
		for i in 6:g.box(x-.709+i*.288,.006,7.243,.112,.004,.333,"80a3c2",S,Vector3(0,33,0))
	for x in [-10.236,11.872]:
		stage._lamp(Vector3(x,2.289,-5.006),"a770fc",1.827,4.228)
	stage._lamp(Vector3(-.38,2.004,1.317),"32d4fa",1.288,4.677)

func _reactor(g:Geo,w:float,d:float,i:int) -> void:
	if i==4:
		g.soft(0,.291,0,w,.59,d,"283857",M)
		g.soft(0,.572,0,w-.031,.066,d-.042,"4cddff",L)
		g.soft(0,.737,0,w-.212,.297,d-.224,"1d253f",M)
		g.tube(0,.998,0,2.722,.231,2.722,"385483",M)
		g.tube(0,1.127,0,2.434,.066,2.434,"729fff",L)
		g.tube(0,1.178,0,2.351,.057,2.351,"152744",M)
		for j in 3:
			var rotor:=_motor(g.parent,0,1.984,0,.295*(j+1))
			rotor.pose(0,0,0,Vector3(15.+j*27.,7.*j,19.+j*4.))
			_rim(rotor,0,0,1.081-.18*j,.063,"4aebff" if j%2 else "9568fc",0.,N)
			for k in 4:
				var a:=k*TAU/4.
				rotor.orb(cos(a)*(1.081-.18*j),0,sin(a)*(1.081-.18*j),.158,.158,.158,"e6f6ff",L)
			rotor.flush()
		g.orb(0,1.983,0,.684,.674,.684,"7defff",N)
	else:
		# Energy pit on the east wing.
		_pond(g,w,d,12)
		for s in [-1.,1.]:
			g.box(s*w*.46,.356,0,.179,.717,d,"4e72a3",M)
			g.box(s*w*.46,.749,0,.117,.061,d,"a154f9",L)
		for j in range(5):
			var z:float=-d*.407+j*d*.203
			g.tube(0,.237,z,1.27,.29,1.27,"2d3555",M)
			g.tube(0,.693,z,.89,.724,.89,"905dfd" if j%2 else "4be2ff",L)
			g.tube(0,.764,z,1.11,.837,1.11,"8fcdff",G)
			g.tube(0,1.191,z,1.24,.186,1.24,"384570",M)
			g.tube(0,1.291,z,.696,.069,.696,"84ebfa",L)
