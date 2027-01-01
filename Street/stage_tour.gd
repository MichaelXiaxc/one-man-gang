extends RefCounted
## Physical sets for the roadshow, cases 02–16.
## Sim geometry is the sole source of playable walls, fences and shelving.
const Geo = preload("res://stage_geo.gd")
const Artisan = preload("res://stage_dress.gd")
const Encore = preload("res://stage_encore.gd")
const Ground = preload("res://stage_ground.gdshader")
const Venue = preload("res://stage_venue.gdshader")
# deck A, deck B, edge, light, dark enamel, housing, moonlight, local key, rim light
const FINISHES = {
	2: ["698792","829597","d99447","76edff","13435c","467289","9ecbff","a5e4ff","ffa555"],
	3: ["ab3944","397161","daa750","ffb448","501e31","a6654c","efb9aa","ffd692","ff9162"],
	4: ["4a6c89","59799a","cbd9dc","ff8b43","243553","cb493c","99c4ff","ffd19b","72cfff"],
	5: ["624770","4e426a","d6ae6d","cf57ff","2d2148","845697","a697ff","ffb7e1","ffb765"],
	6: ["b37c59","dba377","b16c40","49e2f6","562f31","e3cbac","c3d7f3","ffdcac","6fddff"],
	7: ["a76147","781e40","efaf51","ff796b","380d2a","a21f3e","ba9cde","ffd689","ff6cab"],
	8: ["485463","404d55","f79438","ff802f","293644","82766e","91a9ea","fea55f","41e1ff"],
	9: ["513f3f","464048","d08948","ff651c","241d29","674443","b4a0b8","ffaf66","fa5727"],
	10:["86a998","b7c0ab","c3914c","45d4a1","123636","43605b","bedadd","fcdb9a","49e2bf"],
	11:["78402d","724637","c18e4f","ffc165","37212c","724125","dbb4a3","ffcc8a","94c8cc"],
	12:["273c5f","395478","6a98c9","49d6ff","101d37","485f86","93a3ff","83c5ff","ab46ff"],
	13:["384763","464b67","859faf","4ffdca","142442","3d5376","93aaff","84d1fa","ff4084"],
	14:["dcbb9d","9e4f4d","efb95c","ffb973","3f1c36","8a3140","bba5ce","ffe4bf","ff9378"],
	15:["655553","a57861","ffb952","ff6b3a","332c41","8f4732","ffb89e","ffcc91","ff7132"],
	16:["337071","62868a","e0ac5d","ffe36c","092937","346467","97b7de","a8e3d7","ffba53"]
}
var stage
var key:DirectionalLight3D
var environment:Environment
var chapter:int
var palette:Array
var centre := Vector2.ZERO
var split := 0.
var dress: Artisan
var sea: ShaderMaterial

func build(root:Node3D, sim) -> void:
	stage=root
	chapter=root.level
	palette=FINISHES[chapter]
	stage.palette=palette
	stage.trim=palette[2]
	stage.accent=palette[3]
	stage.enamel=palette[4]
	stage.wall=palette[5]
	stage.neon=palette[8]
	dress=Encore.new() if chapter>=13 else Artisan.new()
	dress.prepare(self, sim)
	_lighting(sim.items.loot.p)
	_deck()
	var g=Geo.new(stage,stage.assets)
	g.box(-.05,-.327,.345,25.18,.636,15.51,palette[4])
	for z in [-7.48,8.17]:
		g.box(-.05,-.087,z,25.37,.176,.11,palette[2],Geo.SATIN)
	for x in [-12.69,12.59]:
		g.box(x,-.087,.34,.11,.176,15.65,palette[2],Geo.SATIN)
	if sim.booth: stage._booth(g)
	dress.edge(g)
	for rect in sim.fences: _rail(g,rect)
	g.flush()
	for i in sim.blocks.size(): _feature(sim.blocks[i],i,false)
	for i in sim.shelves.size(): _feature(sim.shelves[i],i,true)

func _lighting(goal:Vector2) -> void:
	key.light_color=Color.html(palette[6])
	key.rotation_degrees=Vector3(-51,-139,1)
	key.light_energy=.97
	environment.ambient_light_energy=.41
	environment.ambient_light_color=Color.html(palette[6])
	environment.adjustment_saturation=1.08
	environment.glow_intensity=.55
	if chapter==13:
		environment.glow_intensity=.72
		key.light_energy=.88
	if chapter==15:
		key.rotation_degrees=Vector3(-36,115,0)
		key.light_energy=1.37
		environment.ambient_light_color=Color("b486ba")
		environment.ambient_light_energy=.52
	for p in [Vector2(-8.,-3.9),Vector2(-.4,-3.6),Vector2(7.9,-3.9),Vector2(-4.,3.95),Vector2(4.03,3.56),Vector2(10.62,4.76)]:
		var col:String=palette[7]
		var strength:=2.94
		if chapter==3 and p.y>0.: col="bfffe8"
		if chapter==5:
			if p.x<0.: col="c7a1fd"
			if p.y>0.: col="fbb76e"
		if chapter==7 and p.y>0.: col="ff6296"
		if chapter==9: col="ffb876"
		if chapter==12: col="698aff" if p.x<1 else "7cefff"
		if chapter==13:
			col="73deff" if p.x<5 else "ff5ba8"
			strength=2.57
		if chapter==14:
			strength=2.3
			if p.x>6:col="ffc8a3"
		if chapter==15:
			strength=2.1
			col="f6c99e" if p.x<1 else "ff9265"
		if chapter==16 and p.y>0.: col="ffc87a"
		if chapter in [8,11,12]: strength=2.62
		stage.banks.append(stage._lamp(Vector3(p.x,4.1,p.y),col,strength,8.37))
	for p in [Vector2(-12.7,-4.1),Vector2(12.13,-.33),Vector2(2.5,-7.43)]:
		stage._lamp(Vector3(p.x,1.85,p.y),palette[8],2.1,5.3)
	stage._lamp(Vector3(goal.x-.08,2.34,goal.y-.17),"ffd581",2.27,4.11)
	stage._lamp(Vector3(-8.45,1.6,6.2),"2effbc",2.2,3.8)
	stage._lamp(Vector3(-10.6,3.,6.72),"779eda",1.36,5.1)
	stage.blink=stage._lamp(Vector3(-9.,1.5,2.7),"2ca6ff",1.7,1.9)
	if chapter==12:
		stage._lamp(Vector3(-9.75,2.5,1.85),"459afa",2.9,4.6)
		for x in [-6.8,.9,8.]:
			stage.emergency.append(stage._lamp(Vector3(x,2.48,-.43),"ff2045",0.,6.9))

func _deck() -> void:
	stage.floor_fx=ShaderMaterial.new()
	var mat:ShaderMaterial=stage.floor_fx
	mat.shader=Venue if chapter>=13 else Ground
	mat.set_shader_parameter("chapter",chapter)
	mat.set_shader_parameter("primary",Color.html(palette[0]))
	mat.set_shader_parameter("secondary",Color.html(palette[1]))
	mat.set_shader_parameter("trim",Color.html(palette[2]))
	mat.set_shader_parameter("ticker",Color.html(palette[3]))
	mat.set_shader_parameter("centre",centre)
	mat.set_shader_parameter("split",split)
	sea=mat.duplicate()
	dress.sea=sea
	sea.set_shader_parameter("outside",true)
	for outer in [false,true]:
		var n:=MeshInstance3D.new()
		var plane:=PlaneMesh.new()
		plane.size=Vector2(60.,62.) if outer else Vector2(25.2,15.55)
		n.position=Vector3(-.05,-.698 if outer else 0.,.345)
		n.mesh=plane
		n.material_override=sea if outer else mat
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.add_child(n)

func animate(t:float) -> void:
	sea.set_shader_parameter("clock_time",t)
	dress.animate(t)

func _rail(g:Geo,rect:Rect2) -> void:
	var long_z:=rect.size.y>rect.size.x
	var h:=maxf(rect.size.x,rect.size.y)
	var c:=rect.get_center()
	g.pose(c.x,0,c.y,Vector3(0,-90 if long_z else 0,0))
	if not long_z and chapter in [4,11,13,15,16] and (chapter>=13 or not dress.vintage):
		_worn_fence(g,h)
		g.pose()
		return
	g.box(0,.047,0,h,.09,.21,"192337",Geo.METAL)
	g.box(0,.47,0,h,.098,.095,"f7fbff",Geo.INK)
	g.box(0,.265,0,h,.044,.07,"92a8bd",Geo.METAL)
	g.box(0,.347,0,h,.20,.024,"d1dfe4",Geo.GLASS)
	var num:=ceili(h/.38)
	for i in num:
		var x:float=-h*.5+(i+.5)*h/num
		g.box(x,.468,0,h/num*.41,.11,.107,"40556a",Geo.MATTE,Vector3(0,0,-18))
		g.box(x,.24,0,.018,.42,.019,"dde6ed",Geo.SATIN)
	num=ceili(h/2.11)
	for i in range(num+1):
		var x:float=-h*.5+i*h/num
		g.tube(x,.293,0,.14,.586,.14,"24374a",Geo.METAL)
		g.tube(x,.579,0,.15,.094,.15,"eefaff",Geo.INK)
		g.tube(x,.061,0,.27,.11,.27,"586b77",Geo.METAL)
	g.pose()

func _worn_fence(g:Geo,w:float) -> void:
	# The whole stretch between end posts has the same frayed, climbable mesh.
	# A dull top rail and bits of worn fabric catch light above the grid.
	var steel:="a6cad1" if chapter!=15 else "d2c3b6"
	var post:="566478" if chapter!=15 else "765442"
	var strip:="c15232" if chapter==13 else "2a7689" if chapter==15 else "9e402e"
	g.box(0,.045,0,w,.089,.228,"152332",Geo.METAL)
	g.box(0,.496,0,w,.075,.106,"263849",Geo.METAL)
	g.tube(0,.556,0,.079,w,.079,steel,Geo.SATIN,Vector3(0,0,90))
	var bins:=ceili(w/.216)
	for i in bins-1:
		var x:float=-w*.5+(i+1)*w/bins
		for side in [-1.,1.]:
			g.box(x,.278,0,.025,.513,.029,steel,Geo.SATIN,Vector3(0,0,side*36.))
	for side in [-1.,1.]:
		var x:float=side*(w*.5-.046)
		g.soft(x,.331,0,.148,.66,.197,post,Geo.METAL)
		g.box(x,.666,0,.175,.075,.219,steel,Geo.SATIN)
		g.tube(x,.076,0,.265,.15,.263,"384051",Geo.METAL)
		for y in [.179,.436]:
			g.tube(x,y,0,.104,.229,.104,"d8d8c2",Geo.METAL,Vector3(90,0,0))
	for piece in [[-.32,.19],[.294,.122]]:
		g.soft(w*piece[0],.562,0,w*piece[1],.102,.17,strip,Geo.SATIN)
		g.box(w*(piece[0]+piece[1]*.4),.565,0,.035,.117,.186,"d1af86",Geo.SATIN)
	g.box(w*.244,.424,.087,.104,.33,.036,strip,Geo.SATIN,Vector3(15,0,9))
	for j in 4:
		var x:float=-.28+w*.029*j
		g.box(x,.594,.015,.035,.021,.081,post,Geo.SATIN,Vector3(0,19,0))

func _feature(rect:Rect2,index:int,breakable:bool) -> void:
	var group:=Node3D.new()
	var c:=rect.get_center()
	var long_z:=rect.size.y>rect.size.x and (breakable or rect.size.x<1.3)
	var w:=rect.size.y if long_z else rect.size.x
	var d:=rect.size.x if long_z else rect.size.y
	group.position=Vector3(c.x,0,c.y)
	group.rotation_degrees.y=-90 if long_z else 0
	group.name=("Stock_" if breakable else "Wall_")+str(index)
	stage.add_child(group)
	var g:=Geo.new(group,stage.assets)
	if breakable:
		var stock:=Node3D.new()
		group.add_child(stock)
		var loose:=Geo.new(stock,stage.assets)
		dress.stock(g,loose,w,d,index)
		loose.flush()
		stage.shelf_piles.append([group,stock])
	else:
		dress.solid(g,w,d,index,rect)
	g.flush()
	var silhouettes=group.find_children("*","GeometryInstance3D",true,false)
	stage.props.append([Rect2(rect.position.x-.25,rect.position.y-1.28,rect.size.x+.5,1.5),silhouettes,0.,0.])


