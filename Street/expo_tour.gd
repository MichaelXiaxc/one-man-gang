extends RefCounted
## Sets built for cases 17–22. Simulation rectangles remain the source of
## all walkable boundaries. The stage owns lighting and the getaway van.

const Geo = preload("res://expo_geo.gd")
const Surface = preload("res://expo_surface.gdshader")
const SETS = {
	17:preload("res://expo_rink.gd"),
	18:preload("res://expo_circus.gd"),
	19:preload("res://expo_roof.gd"),
	20:preload("res://expo_kiln.gd"),
	21:preload("res://expo_pinball.gd"),
	22:preload("res://expo_teahouse.gd")
}
# Ground, inlay, trim, practical light, base, siding, skylight, fill, rim.
const PALETTES = {
	17:["b1d9e8","305783","f9bb44","72edff","163157","648cb0","b0d6ff","d4f4ff","459cff"],
	18:["d9a159","a13a35","f6bc57","ffc462","472039","b83a3c","f3cfbc","ffe2ac","6bbdff"],
	19:["526687","566d8f","f5b561","70ecff","22283d","5d7394","b8ccfc","a7d9fa","fe9163"],
	20:["665568","85584a","cf9354","fc7f37","3f2935","93513a","a9b6ed","ffd698","70e9dc"],
	21:["393562","6f3883","ffb73c","ff4587","211435","753482","b9a4ff","b8b9ff","fe4a91"],
	22:["cb905f","a34a33","e4b255","ffb551","54212b","9d382f","dfd2c1","ffe7b5","f4693a"]
}
var stage
var key: DirectionalLight3D
var environment: Environment
var chapter:int
var palette:Array
var dress
var outer:ShaderMaterial
var ticker:ShaderMaterial

func build(root:Node3D,sim) -> void:
	stage=root
	chapter=root.level
	palette=PALETTES[chapter]
	stage.palette=palette
	stage.trim=palette[2]
	stage.accent=palette[3]
	stage.enamel=palette[4]
	stage.wall=palette[5]
	stage.neon=palette[8]
	dress=SETS[chapter].new()
	dress.prepare(stage)
	_lighting(sim.items.loot.p)
	var g:=Geo.new(stage,stage.assets)
	_deck(g)
	if sim.booth: stage._booth(g)
	dress.edge(g)
	g.flush()
	for i in sim.blocks.size(): _feature(sim.blocks[i],i,false)
	for i in sim.shelves.size(): _feature(sim.shelves[i],i,true)
	ticker=stage.assets.get("expo_finish_"+str(Geo.MARQUEE))
	dress.bind_finishes()

func _lighting(loot:Vector2) -> void:
	var sky:=Color.html(palette[6])
	key.light_color=sky
	key.rotation_degrees=Vector3(-54.,-139.,0.)
	key.light_energy=.93
	environment.ambient_light_color=sky
	environment.ambient_light_energy=.44
	environment.glow_intensity=.55
	environment.adjustment_saturation=1.08
	var fill:=2.63
	match chapter:
		17:
			key.rotation_degrees=Vector3(-57.,132.,0.)
			key.light_energy=.84
			fill=2.14
		18:
			environment.ambient_light_color=Color("cdb1da")
			key.light_energy=.83
			fill=2.46
		19:
			key.rotation_degrees=Vector3(-38.,116.,0.)
			key.light_color=Color("ffd3a6")
			key.light_energy=1.06
			environment.ambient_light_color=Color("abaaf8")
		20:
			key.light_energy=.78
			environment.ambient_light_energy=.395
			environment.glow_intensity=.704
			fill=2.35
		21:
			environment.glow_intensity=.7
			key.light_energy=.91
			fill=2.58
		22:
			key.rotation_degrees=Vector3(-51.,126.,0.)
			key.light_energy=.91
			fill=2.11
	if RenderingServer.get_current_rendering_method()=="gl_compatibility":
		environment.adjustment_contrast=.984
		environment.adjustment_saturation=.93
		environment.ambient_light_energy*=1.09
	for p in [Vector2(-8.2,-3.92),Vector2(-.2,-3.6),Vector2(8.4,-3.95),Vector2(-4.5,3.74),Vector2(3.8,3.8),Vector2(10.2,4.56)]:
		var col:String=palette[7]
		match chapter:
			17: col="95e9ff" if p.x<0. else "f3f1ff"
			18:
				if absf(p.x)>7.: col="ff9868" if p.x<0. else "a7c4ff"
			19:
				if p.x>0.: col="ffb287"
			20:
				if p.x<0.: col="ace0df" if p.y<0. else "a3d4fb"
			21: col="ff75bf" if p.x>1. else "70cfff"
			22:
				if p.y>0.: col="ffd497"
		stage.banks.append(stage._lamp(Vector3(p.x,4.26,p.y),col,fill,8.62))
	stage._lamp(Vector3(loot.x-.17,2.47,loot.y-.27),"ffdc91",1.727 if chapter==22 else 2.14,4.21)
	stage._lamp(Vector3(-8.45,1.65,6.2),"35efba",2.18,3.81)
	stage._lamp(Vector3(-10.64,3.,6.64),"789ee3",1.62,5.)
	stage.blink=stage._lamp(Vector3(-9.,1.5,2.7),"2ca6ff",1.7,1.9)

func _deck(g:Geo) -> void:
	var ground:=ShaderMaterial.new()
	ground.shader=Surface
	ground.set_shader_parameter("chapter",chapter)
	ground.set_shader_parameter("primary",Color.html(palette[0]))
	ground.set_shader_parameter("secondary",Color.html(palette[1]))
	ground.set_shader_parameter("trim",Color.html(palette[2]))
	stage.floor_fx=ground
	outer=ground.duplicate()
	outer.set_shader_parameter("outside",true)
	_plane(outer,Vector3(0,-11.2 if chapter in [19,22] else -1.08,0),Vector2(73,68))
	var spans:=[Vector2(-12.65,12.55)]
	if chapter==22:
		# This case looks down through a real opening onto a lower dining room.
		spans=[Vector2(-12.65,-5.),Vector2(5.,12.55)]
		_plane(ground,Vector3(0,-3.72,-1.29),Vector2(10.03,20.06))
	for span in spans:
		var width:float=span.y-span.x
		var x:float=(span.x+span.y)*.5
		_plane(ground,Vector3(x,0,.345),Vector2(width,15.55))
		g.box(x,-.347,.345,width,.678,15.55,palette[4])

func _plane(material:ShaderMaterial,position:Vector3,size:Vector2) -> void:
	var node:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=size
	node.position=position
	node.mesh=plane
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(node)

func _feature(rect:Rect2,index:int,breakable:bool) -> void:
	var group:=Node3D.new()
	var c:=rect.get_center()
	var across:=rect.size.y>rect.size.x and (breakable or rect.size.x<1.38)
	var w:=rect.size.y if across else rect.size.x
	var d:=rect.size.x if across else rect.size.y
	group.position=Vector3(c.x,0,c.y)
	group.rotation_degrees.y=-90 if across else 0
	group.name=("Stock_" if breakable else "Wall_")+str(index)
	stage.add_child(group)
	var g:=Geo.new(group,stage.assets)
	if breakable:
		var stock:=Node3D.new()
		group.add_child(stock)
		var goods:=Geo.new(stock,stage.assets)
		dress.stock(g,goods,w,d,index)
		goods.flush()
		stage.shelf_piles.append([group,stock])
	else:
		dress.solid(g,w,d,index,rect)
	g.flush()
	# The atrium lies below the players. Fading an entire floor from a
	# bridge step would momentarily expose the back of the diorama.
	if chapter==22 and not breakable and index<2: return
	var meshes:=group.find_children("*","GeometryInstance3D",true,false)
	var footprint:=Rect2(rect.position.x-.27,rect.position.y-1.33,rect.size.x+.54,1.57)
	# The spring stars, laundry posts and spout reach farther behind
	# their bases than the low benches used elsewhere.
	if not breakable:
		if chapter==18 and index==5:footprint=footprint.grow_side(SIDE_TOP,.943)
		elif chapter==19 and index in [2,3,4]:footprint=footprint.grow_side(SIDE_TOP,.263)
		elif chapter==24 and index==0:footprint=footprint.grow_side(SIDE_TOP,.713)
	stage.props.append([footprint,meshes,0.,0.])

func animate(t:float) -> void:
	outer.set_shader_parameter("clock_time",t)
	if ticker: ticker.set_shader_parameter("clock_time",t)
	dress.animate(t)

func live(frame) -> void:
	dress.live(frame)

