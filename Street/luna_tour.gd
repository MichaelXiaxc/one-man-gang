extends "res://expo_tour.gd"
## A waxing moon recurs across the last eight venues. All material clocks
## and scenic movements are sampled on the same timeline as the chase.
const Site=preload("res://atlas_luna.gd")
const FloorPlan=preload("res://luna_ground.gd")
const Street=preload("res://luna_paving.gdshader")
const Beyond=preload("res://luna_shore.gdshader")
const VENUES={
	41:preload("res://luna_lanterns.gd"),
	42:preload("res://luna_glider.gd"),
	43:preload("res://luna_magic.gd"),
	44:preload("res://luna_dragon.gd"),
	45:preload("res://luna_market.gd"),
	46:preload("res://luna_print.gd"),
	47:preload("res://luna_parade.gd"),
	48:preload("res://luna_lotus.gd")
}
# Ground, inlay, trim, practical light, base, siding, skylight, fill, rim.
const TONES={
	41:["446cad","192d59","c89147","f8ac56","17274d","385c70","92b5ff","b0d7ff","f9625d"],
	42:["c38e6a","386875","fb7e42","ffc956","143e62","3693ae","c4d9ff","fff0be","e4423c"],
	43:["58377b","24214b","d89e44","ffa44b","24103d","5b367f","ac9def","f9bdf7","ef3c9c"],
	44:["a65c44","612234","d68937","ffa335","341f33","ac2e2c","aeaeff","ffd9af","ff683c"],
	45:["c78a61","563848","efaf47","ffe886","494558","ca6941","afc8e9","fff2bc","da5851"],
	46:["8b6858","324039","ae6a37","f2d898","213332","a4493d","b1cad9","ffeda9","cc5748"],
	47:["cd8195","925075","ffba52","ff6e89","61335c","d36381","cdb6f1","fce2cd","5ed4ce"],
	48:["45476c","262144","e59944","ffc66e","1b1e3e","933044","a1abff","ffe9bd","f96355"]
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
	for i in sim.blocks.size():_feature(sim.blocks[i],i,false)
	if chapter==44:
		_round_posts(Site.ARCH_POSTS,Site.ARCH_RADIUS,2.473)
	if chapter==48:
		_round_posts(Site.STACK_BASES,Site.STACK_RADIUS,1.692)
	for i in sim.shelves.size():_feature(sim.shelves[i],i,true)
	ticker=stage.assets.get("expo_finish_"+str(Geo.MARQUEE))
	dress.bind_finishes()

func _round_posts(centres:Array,radius:float,extension:float) -> void:
	var r:=Vector2.ONE*radius
	for i in centres.size():
		_feature(Rect2(centres[i]-r,2.*r),100+i,false)
		var mask:Rect2=stage.props[-1][0]
		stage.props[-1][0]=mask.grow_side(SIDE_TOP,extension)

func _lighting(loot:Vector2) -> void:
	super._lighting(loot)
	var look:Dictionary={
		41:[-49.,-128.,"90c1ff",.831,.693,.717],
		42:[-42.,126.,"ffe9a7",1.105,.623,.564],
		43:[-57.,-131.,"ce9fec",.964,.677,.664],
		44:[-48.,131.,"ffd3a2",.991,.644,.685],
		45:[-39.,-128.,"ffdb9c",1.109,.636,.541],
		46:[-52.,-142.,"ffe4af",1.012,.612,.61],
		47:[-49.,136.,"ffe4dc",1.061,.614,.648],
		48:[-51.,-132.,"bfc7fe",.929,.706,.744]
	}
	var terms:Array=look[chapter]
	key.rotation_degrees=Vector3(terms[0],terms[1],0.)
	key.light_color=Color.html(terms[2])
	key.light_energy=terms[3]
	key.shadow_opacity=terms[4]
	environment.glow_intensity=terms[5]

func _deck(_g:Geo) -> void:
	var surface:=ShaderMaterial.new()
	surface.shader=Street
	surface.set_shader_parameter("chapter",chapter)
	stage.floor_fx=surface
	FloorPlan.new().bake(stage,chapter,surface)
	outer=ShaderMaterial.new()
	outer.shader=Beyond
	outer.set_shader_parameter("chapter",chapter)
	var y:=Site.WATER_Y if chapter in [41,48] else -1.827
	_plane(outer,Vector3(0.,y,0.),Vector2(66.,66.))

func live(frame) -> void:
	super.live(frame)
	if chapter==41:
		outer.set_shader_parameter("moon_pos",frame.show.get("moon",Vector2(.0,-3.34)))

		var at:Vector2=frame.show.get("beam",Vector2.ZERO)
		outer.set_shader_parameter("paper_reflex",Vector3(at.x,at.y,frame.show.get("light",0.)))
		var o=frame.items.loot
		outer.set_shader_parameter("fin_light",Vector3(o.p.x,o.p.y,1. if o.get("fixed",false) else .0))
