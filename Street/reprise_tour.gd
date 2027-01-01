extends "res://expo_tour.gd"
## A new time of day and a new arrangement of familiar scenery.
const Atlas=preload("res://atlas_reprise.gd")
const Deck=preload("res://reprise_ground.gd")
const Floor=preload("res://reprise_paving.gdshader")
const Backdrop=preload("res://reprise_backdrop.gdshader")
const VENUES={
	49:preload("res://reprise_aerial.gd"),
	50:preload("res://reprise_watermill.gd"),
	51:preload("res://reprise_glaze.gd"),
	52:preload("res://reprise_studio.gd"),
	53:preload("res://reprise_vault.gd"),
	54:preload("res://reprise_porter.gd"),
	55:preload("res://reprise_shipyard.gd"),
	56:preload("res://reprise_pageant.gd")
}
const TONES={
	49:["a35437","731b36","ecbd62","ff896f","45243a","cc5155","ffdcdd","ffcc9a","ffedbf"],
	50:["8b5735","25334b","d28433","fca52e","172b46","335566","a5c7ff","ffddaf","6ddfc9"],
	51:["577882","203349","db984f","ffc247","233544","147e97","ffd5ac","b1d4fa","66d4ee"],
	52:["473042","311a2f","ad793e","fb4381","160f28","772051","c9b9f7","ddb6bb","efa147"],
	53:["396962","16293e","f2b768","ef9549","102133","278494","a1e2ea","b2e3f3","6aa7ff"],
	54:["a57453","3e1e31","d5904b","ffdf91","2f213f","146467","ffe4cb","e2ccff","ba4c65"],
	55:["324975","322341","b97538","fea247","20203c","5f6bb7","b7cffa","a9dafa","f8884c"],
	56:["3d4d56","133e4a","edb556","ff6146","291d33","bb3439","aec7f9","fbe4bf","ffc053"]
}
const LIGHTS={
	49:[-50.,-132.,"ffe7be",1.052,.649,.641],
	50:[-45.,124.,"e7bba6",.963,.693,.641],
	51:[-56.,-127.,"ffd2bf",1.082,.632,.671],
	52:[-60.,124.,"afa2ef",.724,.777,.677],
	53:[-49.,126.,"bee8ff",1.054,.654,.612],
	54:[-43.,-134.,"ffe2b5",1.022,.731,.655],
	55:[-45.,-128.,"c7d9ff",.972,.715,.732],
	56:[-56.,137.,"d7daff",.957,.671,.674]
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
	for i in sim.shelves.size():_feature(sim.shelves[i],i,true)
	ticker=stage.assets.get("expo_finish_"+str(Geo.MARQUEE))
	dress.bind_finishes()

func _feature(rect:Rect2,index:int,breakable:bool) -> void:
	super._feature(rect,index,breakable)
	if chapter==55 and index==1 and not breakable:
		# A black key is only 70 cm tall. Retain the keyboard when
		# walking past it, and cut away just at the edge of the rail.
		var slot:Array=stage.props.back()
		slot[0]=Rect2(rect.position.x-.27,rect.position.y-.484,rect.size.x+.54,.724)

func _lighting(loot:Vector2) -> void:
	super._lighting(loot)
	var terms:Array=LIGHTS[chapter]
	key.rotation_degrees=Vector3(terms[0],terms[1],0.)
	key.light_color=Color.html(terms[2])
	key.light_energy=terms[3]
	key.shadow_opacity=terms[4]
	environment.glow_intensity=terms[5]
	if chapter==52:
		for bank in stage.banks:bank.light_energy*=.66

func _deck(_g:Geo) -> void:
	var material:=ShaderMaterial.new()
	material.shader=Floor
	material.set_shader_parameter("chapter",chapter)
	stage.floor_fx=material
	Deck.new().bake(stage,chapter,material)
	outer=ShaderMaterial.new()
	outer.shader=Backdrop
	outer.set_shader_parameter("chapter",chapter)
	var y:float={49:Atlas.SOUP_Y,50:Atlas.MILL_Y,55:Atlas.PIANO_Y}.get(chapter,-1.882)
	_plane(outer,Vector3(0.,y,0.),Vector2(62.,62.))

