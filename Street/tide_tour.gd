extends "res://expo_tour.gd"
## Chapters 29–34 share the stage clock and actor masking used by the
## preceding tour. Each shoreline is built from the simulation dimensions.
const Ground=preload("res://tide_ground.gd")
const Deck=preload("res://tide_deck.gdshader")
const Water=preload("res://tide_water.gdshader")
const VENUES={
	29:preload("res://tide_aquarium.gd"),
	30:preload("res://tide_post.gd"),
	31:preload("res://tide_palace.gd"),
	32:preload("res://tide_farm.gd"),
	33:preload("res://tide_yard.gd"),
	34:preload("res://tide_observatory.gd")
}
# Ground, inlay, trim, practical light, base, siding, skylight, fill, rim.
const TONES={
	29:["59666b","283c47","c88a40","45efd8","192f39","a15c2f","86b4cb","eed19b","38d9eb"],
	30:["cf9562","2b8fa0","f7ac19","ffd156","245668","df5637","c4dfff","ffe6bd","ed4332"],
	31:["5f4248","292237","e6b05d","fe533b","39182d","921e32","969fee","ffc58c","ec4265"],
	32:["b49054","95603e","d59843","f4db89","593329","be512c","bbcff3","fff1c2","52b5b6"],
	33:["535975","27304c","f09037","5de5fb","142239","395271","859dc7","bfdeed","ff6c33"],
	34:["555193","342953","dfab50","ffb055","181a42","514787","9398f2","c5adff","73e5fc"]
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
		# Raised accents on the apron reach back beyond the standard
		# cover mask when projected through the fixed 52-degree camera.
		if i==2 and chapter in [29,30,31,34]:
			var mask:Rect2=stage.props[-1][0]
			var extra:float={29:.64,30:.66,31:1.073,34:.48}[chapter]
			stage.props[-1][0]=mask.grow_side(SIDE_TOP,extra)
	for i in sim.shelves.size():_feature(sim.shelves[i],i,true)
	ticker=stage.assets.get("expo_finish_"+str(Geo.MARQUEE))
	dress.bind_finishes()

func _lighting(loot:Vector2) -> void:
	super._lighting(loot)
	match chapter:
		29:
			key.rotation_degrees=Vector3(-46.,128.,0.)
			key.light_color=Color("92d8e7")
			key.light_energy=.91
			environment.glow_intensity=.632
		30:
			key.rotation_degrees=Vector3(-51.,-122.,0.)
			key.light_color=Color("ffebb7")
			key.light_energy=1.147
			key.shadow_opacity=.648
		31:
			key.rotation_degrees=Vector3(-53.,-142.,0.)
			key.light_color=Color("b2bdff")
			key.light_energy=.967
			environment.glow_intensity=.714
		32:
			key.rotation_degrees=Vector3(-43.,139.,0.)
			key.light_color=Color("ffdea2")
			key.light_energy=1.163
			key.shadow_opacity=.652
		33:
			key.rotation_degrees=Vector3(-56.,131.,0.)
			key.light_color=Color("a6c9ed")
			key.light_energy=.981
			environment.glow_intensity=.61
		34:
			key.rotation_degrees=Vector3(-49.,-124.,0.)
			key.light_color=Color("b5c9ff")
			key.light_energy=.874
			environment.glow_intensity=.731

func _deck(_g:Geo) -> void:
	var ground:=ShaderMaterial.new()
	ground.shader=Deck
	ground.set_shader_parameter("chapter",chapter)
	stage.floor_fx=ground
	Ground.new().bake(stage,chapter,ground)
	outer=ShaderMaterial.new()
	outer.shader=Water
	outer.set_shader_parameter("chapter",chapter)
	var level:float=-1.531 if chapter in [29,33] else (-.045 if chapter==32 else -.16)
	_plane(outer,Vector3(0,level,0),Vector2(64.,64.))

