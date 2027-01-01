extends "res://expo_tour.gd"
## Upper city, cases 35 through 40. The game supplies ramps, cables and
## movers above the common walking datum. Art shares the replay clock.
const Site=preload("res://atlas_gale.gd")
const Paving=preload("res://gale_paving.gdshader")
const Horizon=preload("res://gale_horizon.gdshader")
const VENUES={
	35:preload("res://gale_alley.gd"),
	36:preload("res://gale_auction.gd"),
	37:preload("res://gale_roost.gd"),
	38:preload("res://gale_stacks.gd"),
	39:preload("res://gale_tulips.gd"),
	40:preload("res://gale_terminal.gd")
}
# Ground, inlay, trim, practical light, base, siding, skylight, fill, rim.
const TONES={
	35:["526380","1d3446","e76036","ed528c","1c253c","2e8386","8c9cee","bce4f5","ff5d79"],
	36:["af6451","621e37","e7a55a","ffd886","331524","682e3b","b7abe2","ffdfba","ff9b55"],
	37:["827886","302b5c","ff7646","ff6344","2a3158","4879a4","a8ceff","fff2de","ff9745"],
	38:["939fc1","294565","d5593a","f88932","193745","326470","acc9fe","e9f4ff","ffc061"],
	39:["d39665","395540","e5a053","ffd643","3a4536","369780","bfe4fa","ffebac","ed6252"],
	40:["7295a7","205a76","f69335","efc459","16355a","3e6587","b3d3ff","d8f6ff","f38f5b"]
}

func build(root:Node3D,sim) -> void:
	stage=root
	chapter=root.level
	palette=TONES[chapter]
	stage.palette=palette
	stage.trim=palette[2]
	stage.accent=palette[3]
	stage.enamel=palette[4]
	stage.wall=palette[5]
	stage.neon=palette[8]
	dress=VENUES[chapter].new()
	dress.prepare(stage)
	_lighting(sim.items.loot.p)
	var g:=Geo.new(stage,stage.assets)
	_deck(g)
	if sim.booth:stage._booth(g)
	dress.edge(g)
	g.flush()
	for i in sim.blocks.size():
		_feature(sim.blocks[i],i,false)
	if chapter==38:
		var r:=Vector2.ONE*Site.STACK_RADIUS
		for i in Site.STACK_BASES.size():
			_feature(Rect2(Site.STACK_BASES[i]-r,2.*r),100+i,false)
			var mask:Rect2=stage.props[-1][0]
			stage.props[-1][0]=mask.grow_side(SIDE_TOP,1.62)
	for i in sim.shelves.size():_feature(sim.shelves[i],i,true)
	ticker=stage.assets.get("expo_finish_"+str(Geo.MARQUEE))
	dress.bind_finishes()

func _lighting(loot:Vector2) -> void:
	super._lighting(loot)
	match chapter:
		35:
			key.rotation_degrees=Vector3(-47.,-127.,0.)
			key.light_color=Color("9dbdef")
			key.light_energy=.871
			environment.glow_intensity=.665
		36:
			key.rotation_degrees=Vector3(-58.,134.,0.)
			key.light_color=Color("ffdc9e")
			key.light_energy=1.028
			environment.glow_intensity=.681
		37:
			key.rotation_degrees=Vector3(-34.,116.,0.)
			key.light_color=Color("ffbe87")
			key.light_energy=1.013
			key.shadow_opacity=.618
		38:
			key.rotation_degrees=Vector3(-43.,-121.,0.)
			key.light_color=Color("e5f3ff")
			key.light_energy=1.061
			key.shadow_opacity=.666
		39:
			key.rotation_degrees=Vector3(-62.,135.,0.)
			key.light_color=Color("ffdeb4")
			key.light_energy=1.132
			key.shadow_opacity=.613
		40:
			key.rotation_degrees=Vector3(-51.,-139.,0.)
			key.light_color=Color("ffe8cc")
			key.light_energy=1.054
			key.shadow_opacity=.579

func _deck(g:Geo) -> void:
	var floor_mat:=ShaderMaterial.new()
	floor_mat.shader=Paving
	floor_mat.set_shader_parameter("chapter",chapter)
	stage.floor_fx=floor_mat
	_plane(floor_mat,Vector3(-.05,0,.345),Vector2(25.2,15.55))
	outer=ShaderMaterial.new()
	outer.shader=Horizon
	outer.set_shader_parameter("chapter",chapter)
	var depth:float={35:-1.84,36:-.917,37:-14.7,38:-3.26,39:-.643,40:-1.231}[chapter]
	_plane(outer,Vector3(0.,depth,0.),Vector2(86.,74.))
	g.box(-.05,-.39,.345,25.2,.767,15.55,palette[4])
