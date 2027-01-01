extends "res://expo_tour.gd"
## Six miniature sets sharing a walkable datum. The two waterside
## chapters use real openings in the deck, including the canal bridge.
const PAVING = preload("res://river_paving.gdshader")
const WATER = preload("res://river_water.gdshader")
const LOCATIONS = {
	23:preload("res://river_birdmarket.gd"),
	24:preload("res://river_autowash.gd"),
	25:preload("res://river_sheets.gd"),
	26:preload("res://river_track.gd"),
	27:preload("res://river_wedding.gd"),
	28:preload("res://river_harbour.gd")
}
# Ground, inlay, trim, practical light, base, siding, skylight, fill, rim.
const COLOURS = {
	23:["d7b996","876558","e4a049","66e7d1","6e4949","c67a58","c1c9ff","fff1bc","ff7846"],
	24:["54727c","416477","ffb332","28e5fa","183e53","2775a3","9bcfff","cceaf6","ff6e39"],
	25:["ebc787","944838","46a994","fca561","945d41","c7774b","bdcbf4","ffdfa4","4ac8e8"],
	26:["699f59","554638","ffd25f","d9f6b2","394239","ce7747","bcd0f1","fff0e1","ff634a"],
	27:["c78f87","834c65","eab367","ffa87e","633e51","edc0a9","b6a4df","ffdbae","ff6976"],
	28:["758e9c","486c8c","ffa82d","7be9fa","1c3649","407590","82b9f4","addcfb","ff6437"]
}

func build(root:Node3D,sim) -> void:
	stage=root
	chapter=root.level
	palette=COLOURS[chapter]
	stage.palette=palette
	stage.trim=palette[2]
	stage.accent=palette[3]
	stage.enamel=palette[4]
	stage.wall=palette[5]
	stage.neon=palette[8]
	dress=LOCATIONS[chapter].new()
	dress.prepare(stage)
	_lighting(sim.items.loot.p)
	var g:=Geo.new(stage,stage.assets)
	_deck(g)
	if sim.booth: stage._booth(g)
	dress.edge(g)
	g.flush()
	for i in sim.blocks.size():
		_feature(sim.blocks[i],i,false)
		if chapter==23 and i<2:
			# These are waterways under the bridge, never foreground props.
			stage.props.pop_back()
		else:
			# The camera foreshortens height onto the approach. Allow extra
			# clearance behind the tall cage, whale spout and gramophone horn.
			var reach:=0.
			if chapter==23 and i==5: reach=.536
			elif chapter==24 and i==0: reach=.217
			elif chapter==27 and i==3: reach=.407
			if reach>0.:
				var cover:Rect2=stage.props[-1][0]
				stage.props[-1][0]=cover.grow_side(SIDE_TOP,reach)
	for i in sim.shelves.size(): _feature(sim.shelves[i],i,true)
	ticker=stage.assets.get("expo_finish_"+str(Geo.MARQUEE))
	dress.bind_finishes()

func _lighting(loot:Vector2) -> void:
	super._lighting(loot)
	match chapter:
		23:
			key.rotation_degrees=Vector3(-42.,138.,0.)
			key.light_color=Color("ffddaa")
			key.light_energy=1.24
			key.shadow_opacity=.61
		24:
			key.rotation_degrees=Vector3(-60.,-131.,0.)
			key.light_color=Color("c9e5fd")
			key.light_energy=.94
			environment.glow_intensity=.585
		25:
			key.rotation_degrees=Vector3(-48.,-132.,0.)
			key.light_color=Color("ffe7ba")
			key.light_energy=1.09
			key.shadow_opacity=.67
		26:
			key.rotation_degrees=Vector3(-51.,132.,0.)
			key.light_color=Color("fae8bd")
			key.light_energy=1.12
			environment.ambient_light_energy=.495
		27:
			key.rotation_degrees=Vector3(-37.,-106.,0.)
			key.light_color=Color("ffb18c")
			key.light_energy=.97
			environment.glow_intensity=.733
		28:
			key.rotation_degrees=Vector3(-47.,129.,0.)
			key.light_color=Color("92d7ff")
			key.light_energy=.92
			environment.glow_intensity=.695

func _deck(g:Geo) -> void:
	var ground:=ShaderMaterial.new()
	ground.shader=PAVING
	ground.set_shader_parameter("chapter",chapter)
	ground.set_shader_parameter("primary",Color.html(palette[0]))
	ground.set_shader_parameter("secondary",Color.html(palette[1]))
	ground.set_shader_parameter("trim",Color.html(palette[2]))
	stage.floor_fx=ground
	outer=ground.duplicate()
	var spans:=[Rect2(-12.65,-7.43,25.2,15.55)]
	var sea:=-1.04
	if chapter in [23,28]:
		outer.shader=WATER
		outer.set_shader_parameter("polar",chapter==28)
		if chapter==23:
			sea=-1.25
			spans=[Rect2(-12.65,-7.43,7.05,4.73),Rect2(6.9,-7.43,5.65,10.98),
				Rect2(-12.65,-2.7,19.55,3.7),Rect2(-12.65,1.,8.35,2.55),
				Rect2(-12.65,3.55,25.2,4.57)]
		else:
			sea=-.30
			spans=[Rect2(-12.65,-7.43,25.2,2.23),Rect2(-12.65,-5.2,4.65,9.65),
				Rect2(9.,-5.2,3.55,9.65),Rect2(-12.65,4.45,25.2,3.67)]
	else: outer.set_shader_parameter("outside",true)
	_plane(outer,Vector3(0,sea,0),Vector2(64.,64.))
	for span in spans:
		var c:Vector2=span.get_center()
		_plane(ground,Vector3(c.x,0,c.y),span.size)
		var depth:=.22 if chapter==23 and is_equal_approx(span.position.y,-2.7) else -sea+.17
		g.box(c.x,-.008-depth*.5,c.y,span.size.x,depth,span.size.y,palette[4])

