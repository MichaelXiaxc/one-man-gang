extends Node3D
## Case 1 doubles as the title storefront. Each subsequent case is a purpose-built set.
## Decorative geometry is batched and never participates in the simulation.

const Geo = preload("res://stage_geo.gd")
const SHOP = ["ff2880","19f3d6","c59d6c","8e7063","1b4752","f8bc58","9f8068","ffb748"]
const UP := Vector3(-90,0,0)
const FRONT := Vector3(90,0,0)
const SIDE := Vector3(0,0,90)
const M := Geo.METAL
const L := Geo.LAMP
const N := Geo.NEON
const B := Geo.BULB
const G := Geo.GLASS
const S := Geo.SATIN
const K := Geo.INK
const T := Geo.SMOKE
const NIGHT := "181c32"
const BLACK := "101223"
const STEEL := "778ba0"

var level := 1
var palette: Array
var neon: String
var accent: String
var enamel: String
var trim: String
var wall: String
var assets := {}
var roof: Node3D
var floor_fx:ShaderMaterial
var rain_fx:ShaderMaterial
var props: Array = []
var shelf_piles: Array = []
var cargo_doors:Array=[]
var tour

func scatter(broken:Dictionary,frame:int) -> void:
	for index in shelf_piles.size():
		var pile=shelf_piles[index]
		var elapsed=frame-int(broken.get(index,frame+1))
		pile[0].rotation.z=sin(maxi(0,elapsed)*0.75)*0.053*exp(-maxi(0,elapsed)*0.077)
		if pile.size()>1:pile[1].visible=elapsed<0
var rng := RandomNumberGenerator.new()
var rain_clock := 0.0
var last_t := -1.0
var blink: OmniLight3D
var shop_wash: OmniLight3D
var street_lights: Array = []
var alert := false
var canopy := -1.
var blackout := false
var banks: Array = []
var emergency: Array = []

func build(which:int, layout:Array, sim=null) -> void:
	if which > 1:
		if sim == null: sim = load("res://sim.gd").new(which)
		level = which
		rng.seed = 34706 + 479 * which
		if which>=49: tour=preload("res://reprise_tour.gd").new()
		elif which>=41: tour=preload("res://luna_tour.gd").new()
		elif which>=35: tour=preload("res://gale_tour.gd").new()
		elif which>=29: tour=preload("res://tide_tour.gd").new()
		elif which>=23: tour=preload("res://river_tour.gd").new()
		elif which>=17: tour=preload("res://expo_tour.gd").new()
		else: tour=preload("res://stage_tour.gd").new()
		_lighting()
		_van()
		tour.build(self,sim)
		return
	level = 1
	rng.seed = 221138
	palette = SHOP
	neon = palette[0]
	accent = palette[1]
	enamel = palette[4]
	trim = palette[5]
	wall = palette[6]
	_lighting()
	_surface()
	_rain()
	roof = Node3D.new()
	roof.name = "FlyingSet"
	add_child(roof)
	var street = Geo.new(self,assets)
	_road(street)
	_skyline(street)
	_booth(street)
	_van()
	_stores(street)
	street.flush()
	for rect in layout:
		_shelf(rect)
	var facade = Geo.new(roof,assets)
	_front(facade)
	facade.flush()
	set_roof(0.)

func _lamp(pos:Vector3, tint:String, watts:float, reach:float) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.position = pos
	lamp.light_color = Color.html(tint)
	lamp.light_energy = watts
	lamp.light_specular = .25
	lamp.omni_range = reach
	lamp.omni_attenuation = .67
	add_child(lamp)
	return lamp

func _lighting() -> void:
	var world := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("10172a")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("b0bbdf")
	e.ambient_light_energy = .43
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = .9
	e.tonemap_white = 4.2
	e.glow_enabled = true
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	e.glow_intensity = .58
	e.glow_strength = .96
	e.glow_bloom = .01
	e.glow_hdr_threshold = 1.18
	e.glow_hdr_scale = 1.3
	e.set_glow_level(1,.58)
	e.set_glow_level(2,.73)
	e.set_glow_level(3,.64)
	e.set_glow_level(4,.28)
	e.ssao_enabled = true
	e.ssao_radius = .93
	e.ssao_intensity = 2.1
	e.ssao_power = 1.8
	e.ssao_light_affect = .48
	e.ssao_detail = .58
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.10
	e.adjustment_saturation = 1.13
	world.environment = e
	add_child(world)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-53,-142,4)
	key.light_color = Color("94acdf")
	key.light_energy = 1.16
	key.light_specular = .25
	key.shadow_enabled = true
	key.shadow_blur = 1.5
	key.shadow_opacity = .74
	key.shadow_bias = .038
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	key.directional_shadow_max_distance = 58.
	add_child(key)
	if tour:
		tour.key = key
		tour.environment = e
		return
	for x in [-4.,2.,8.]:
		banks.append(_lamp(Vector3(x,3.17,-1.6),palette[7],3.36,6.95))
	_lamp(Vector3(-4.76,2.5,-5.45),"ffad44",2.66,4.25)
	_lamp(Vector3(6.8,2.2,-6.25),accent,1.7,5.5)
	_lamp(Vector3(-9.75,2.5,1.85),"459afa",2.9,4.6)
	_lamp(Vector3(-8.45,1.6,6.2),"2effbc",2.2,3.8)
	_lamp(Vector3(12.9,3.85,5.9),"ffa449",3.2,6.)
	_lamp(Vector3(-13.5,3.,-3.),"f70677",4.7,5.)
	blink = _lamp(Vector3(-9.,1.5,2.7),"2ca6ff",1.7,1.9)
	shop_wash = _lamp(Vector3(2.,2.3,3.8),neon,3.2,6.)
	for x in [-7.,9.5]:
		street_lights.append(_lamp(Vector3(x,2.55,3.55),accent,2.3,4.5))

func _surface() -> void:
	var pavement := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(64.,64.)
	pavement.mesh = plane
	pavement.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	floor_fx = ShaderMaterial.new()
	floor_fx.shader = preload("res://stage_floor.gdshader")
	floor_fx.set_shader_parameter("site",level)
	floor_fx.set_shader_parameter("neon",Color.html(neon))
	floor_fx.set_shader_parameter("accent",Color.html(accent))
	floor_fx.set_shader_parameter("tiles",Color.html(palette[2]))
	floor_fx.set_shader_parameter("vault",Color.html(palette[3]))
	pavement.material_override = floor_fx
	add_child(pavement)

func _rain() -> void:
	var rainfall := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = 760
	for i in mm.instance_count:
		mm.set_instance_transform(i,Transform3D.IDENTITY)
		mm.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	rainfall.multimesh = mm
	rain_fx = ShaderMaterial.new()
	rain_fx.shader = preload("res://stage_rain.gdshader")
	rainfall.material_override = rain_fx
	rainfall.custom_aabb = AABB(Vector3(-21,-1,-17),Vector3(42,12,34))
	rainfall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rainfall)

func animate(t:float, reverse:bool) -> void:
	var dt := minf(absf(t-last_t),.1)
	last_t = t
	rain_clock += dt*(-3.5 if reverse else 1.)
	if tour:
		tour.animate(rain_clock)
	else:
		rain_fx.set_shader_parameter("clock_time",rain_clock)
	floor_fx.set_shader_parameter("clock_time",rain_clock)
	blink.light_energy = (5.6+3.5*sin(t*19.)) if alert else 1.2+1.46*pow(maxf(sin(t*6.2),0.),7.)
	for slot in props:
		if slot[2] != slot[3]:
			slot[2] = move_toward(slot[2],slot[3],dt*6.8)
			for geo in slot[1]:
				geo.transparency = slot[2]

	blink.light_color = Color("ff2147") if alert and sin(t*15.)>0. else Color("2ca6ff")
	for lamp in emergency:
		lamp.light_energy = (3.25+1.9*sin(t*5.0)) if blackout else 0.0

func set_blackout(value:bool) -> void:
	if level != 12 or blackout == value: return
	blackout = value
	for lamp in banks:
		lamp.light_energy = .16 if value else 2.62
	for finish in [L,N,B]:
		var key := "material" + str(finish)
		if assets.has(key):
			assets[key].set_shader_parameter("voltage", .12 if value else 1.)
	floor_fx.set_shader_parameter("backup", 1. if value else 0.)

func set_alert(value:bool) -> void:
	if alert == value: return
	floor_fx.set_shader_parameter("warning", 1. if value else 0.)
	alert = value
	blink.omni_range = 4.9 if value else 2.4

func set_roof(amount:float) -> void:
	if tour: return
	var f := clampf(amount,0.,1.)
	if f == canopy:
		return
	canopy = f
	if canopy>=.999:
		set_actors([])
	roof.visible = f>.001
	roof.position.y = (1.-f)*16.
	rain_fx.set_shader_parameter("canopy",f)
	floor_fx.set_shader_parameter("canopy",f)
	shop_wash.light_energy = .25+3.95*f
	for lamp in street_lights:
		lamp.light_energy = .9+1.7*f

func set_actors(points:Array) -> void:
	for slot in props:
		var hidden := false
		for p in points:
			if slot[0].has_point(p):
				hidden = true
				break
		slot[3] = .76 if hidden else 0.

func _front(g:Geo) -> void:
	# Full-height glass front and folded enamel roof lifted on entry.
	g.box(1.5,3.85,-2.2,19.95,.4,11.8,"19223a",M)
	g.box(1.5,4.11,-2.2,19.61,.19,11.54,"3a4f68",M)
	for z in [-7.95,3.44]:
		g.box(1.5,4.3,z,19.92,.37,.20,"6f8197",M)
	for x in [-8.35,11.35]:
		g.box(x,4.31,-2.2,.21,.38,11.65,"708193",M)
		g.box(x,2.0,-2.25,.25,3.95,10.95,enamel)
		g.box(x+(-.18 if x<0 else .18),3.62,-2.25,.12,.24,11.56,neon,N)
	for i in 15:
		g.box(-7.6+i*1.29,4.219,-2.5,.045,.035,10.6,"576c7e",M)
	for x in [-8.1,-4.45,-1.15,1.3,3.75,7.42,11.1]:
		g.box(x,1.63,3.05,.16,3.26,.22,"1a2738",M)
		g.box(x,1.6,3.18,.042,3.19,.048,trim,S)
	g.box(1.5,1.5,3.,19.12,3.,.03,"7eb7d4",G)
	_front_window(g)
	for x in [-4.6,7.45]:
		g.box(x,.25,3.03,6.95,.50,.32,enamel)
		for h in [.55,1.6,2.72]:
			g.box(x,h,3.14,6.95,.08,.12,"10243b",M)
		g.box(x,1.52,3.16,6.95,.12,.09,accent,L)
		g.box(x,1.38,3.16,6.95,.07,.09,neon,L)
		for i in 2:
			g.box(x+1.5+i*.31,2.12,3.105,.16,.96,.01,"9bdae7",G,Vector3(0,0,-28))
	for sign_x in [-6.35,5.7,9.22]:
		_poster(g,sign_x,1.18,3.24,1.08,1.46,2 if sign_x>8. else (1 if sign_x>0. else 0))
	for x in [1.08,1.5]:
		g.tube(x,1.45,3.26,.09,.86,.09,"dce7e6",M)
	g.box(1.32,.034,3.53,4.86,.055,.83,"24394c")
	g.box(1.32,.068,3.8,4.74,.017,.06,accent,L)
	g.box(1.5,3.72,3.45,20.16,1.69,1.02,NIGHT)
	g.soft(1.5,3.75,4.02,19.94,1.33,.29,enamel)
	for h in [3.04,4.47]:
		g.box(1.5,h,4.064,20.06,.14,.15,accent,N)
		g.box(1.5,h,4.154,20.03,.044,.05,"f2ffe9",L)
	for x in [-5.72,8.72]:
		for h in [3.86,3.57]:
			g.box(x,h,4.184,5.42,.134,.08,neon,N)
	g.soft(1.5,3.77,4.22,8.82,1.44,.18,neon,L)
	g.soft(1.5,3.77,4.34,8.44,1.32,.16,"4c1837",K)
	g.signboard("夜猫便利",2.05,3.78,4.455,1.05,"fff7e9",Vector3.ZERO,4,1.22)
	_cat(g,-1.53,3.79,4.51,1.16)
	g.soft(8.6,3.76,4.36,2.6,1.15,.19,BLACK)
	g.signboard("24 H",8.62,3.78,4.48,.86,accent,Vector3.ZERO,0,1.,1)
	g.soft(-6.16,3.79,4.24,3.39,.90,.18,enamel)
	g.signboard("NIGHT CAT",-6.16,3.79,4.39,.54,"fff0d2",Vector3.ZERO,0,1.,1)
	for x in [-6.2,-2.,2.,6.5,9.2]:
		g.box(x,2.868,3.48,1.6,.055,.21,"ffca79",B)
		g.light(x,.008,3.46,3.6,1.55,"ffbc66",.48)
	# Lit vertical projecting blade at the corner.
	g.box(-8.58,3.43,2.83,.14,4.5,.15,"757583",M)
	for y in [3.,5.58]: g.box(-8.58,y,3.34,.16,.19,1.28,STEEL,M)
	g.pose(-8.6,4.29,3.89,Vector3(0,-31,0))
	g.soft(0,0,0,1.7,3.7,.34,neon,N)
	g.soft(0,0,.13,1.56,3.53,.19,"551738",K)
	_cat(g,0,1.,.29,1.0)
	g.signboard("24",0,-.12,.295,1.05,"fff3c7",Vector3.ZERO,0,1.,1)
	g.signboard("营业中",0,-1.04,.295,.39,accent)
	g.pose()
	for x in [4.85,7.6]:
		_ac(g,x,4.22,-3.62)
	_ac(g,-5.75,4.22,-.68)
	for z in [-5.68,-5.22]:
		g.tube(.31,4.36,z,.23,14.,.23,STEEL,M,SIDE)
		for x in [-6.41,-3.,2.6,7.28]:
			g.tube(x,4.36,z,.28,.12,.28,NIGHT,M,SIDE)
	for x in [-7.3,10.3]:
		g.tube(x,5.45,-6.85,.075,3.1,.075,"7c9db0",M)
		for y in [6.5,6.24,5.96]: g.tube(x,y,-6.85,.043,1.55,.043,STEEL,M,SIDE)
		g.orb(x,7.07,-6.85,.19,.22,.19,"ff3754",N)

func _cat(g:Geo,x:float,y:float,z:float,scale:float) -> void:
	var u := scale
	g.tube(x,y,z,1.1*u,.07*u,1.1*u,"ffa626",N,FRONT)
	g.tube(x,y,z+.06*u,1.*u,.07*u,1.*u,BLACK,K,FRONT)
	g.orb(x,y-.035*u,z+.14*u,.80*u,.59*u,.12*u,"fff0c2",L)
	for i in [-1.,1.]:
		g.cone(x+i*.26*u,y+.20*u,z+.12*u,.22*u,.33*u,.08*u,"fff0c2",L,Vector3(0,0,-i*23))
		g.orb(x+i*.175*u,y-.002*u,z+.21*u,.096*u,.147*u,.052*u,BLACK,K)
		g.soft(x+i*.24*u,y-.116*u,z+.21*u,.10*u,.039*u,.042*u,neon,K)
	g.orb(x,y-.087*u,z+.21*u,.091*u,.067*u,.028*u,BLACK,K)

func _ac(g:Geo,x:float,y:float,z:float) -> void:
	g.soft(x,y+.51,z,2.32,1.02,1.84,"8ea5b8",M)
	g.soft(x,y+1.034,z,2.27,.09,1.79,"acb8c2",M)
	g.tube(x,y+1.113,z,1.56,.096,1.56,NIGHT,M)
	for i in 6:
		g.soft(x,y+1.19,z,1.36,.04,.11,"53647b",M,Vector3(0,i*30,0))
	g.tube(x,y+1.212,z,.27,.08,.27,STEEL,M)
	for i in 6:
		g.box(x-.19,y+.24+i*.11,z+.925,1.48,.051,.028,"263447",M)
	g.box(x+.88,y+.75,z+.925,.17,.088,.04,"ff9544",L)

func _road(g:Geo) -> void:
	# Hand painted curb, parking bays, loading ramp and worn crossing.
	for n in range(-10,11):
		var x := n*2.45
		if x < -11.9 || x > 11.8:
			g.box(x,.005,4.24,1.84,.008,.09,"98b4c6",S)
		g.box(x,.005,9.43,1.32,.008,.14,"c3c1ae",S)
	for i in 22:
		var x := -9.12+i*.98
		if x > -8.3:
			g.box(x,.002,4.34,.952,.006,.17,"798ba2",M)
			if i%2==0: g.box(x,.006,4.27,.73,.004,.063,"f5bc63",K)
	for i in 11:
		g.box(2.57,.004,4.89+i*.62,2.91,.008,.34,"adb9c3",S)
	for x in [-13.58,-7.92,-3.91,.16,5.,9.1,13.11]:
		g.box(x,.004,6.23,.073,.008,3.16,"8895a2")
		g.box(x,.004,7.81,.62,.008,.07,"a4acbd")
		g.box(x,.004,4.65,.62,.008,.07,"a4acbd")
	for z in [8.67,8.89]:
		g.box(0,.004,z,42.,.008,.075,"f0a749")
	for z in [-6.3,-3.4,-.5,2.4,5.3]:
		for x in [-12.32,12.31]:
			g.box(x,.003,z,.12,.006,1.88,"a5b7c2")
	for x in [-14.,14.]:
		g.box(x,.004,-.3,.093,.008,18.,"ddb059")
	for x in [-1.78,7.04,11.04]:
		g.box(x,.003,4.16,1.26,.006,.45,"101623",M)
		for i in 10:
			g.box(x-.55+i*.12,.006,4.16,.041,.006,.39,"536376",M)
	for p in [Vector2(-10.55,-3.),Vector2(.1,5.4),Vector2(11.93,-.65),Vector2(8.75,9.55)]:
		g.tube(p.x,.002,p.y,.94,.005,.94,"647589",M)
		g.tube(p.x,.005,p.y,.82,.005,.82,"263950",M)
		for i in 3: g.box(p.x,.007,p.y-.18+i*.17,.58,.004,.047,"53617a",M)
	for i in 70:
		var x := rng.randf_range(-14.9,14.9)
		var z := rng.randf_range(4.57,10.4)
		var len1 := rng.randf_range(.09,.56)
		if i%10==0:
			g.box(x,.009,z,.17,.007,.19,["bb997a","516e8e","d5c5a5"][i%3],S,Vector3(0,rng.randi_range(-43,43),0))
		else:
			g.box(x,.006,z,len1,.003,.021,"92bacc52",G)
	for pos in [Vector2(-13.33,-5.3),Vector2(13.12,1.95),Vector2(13.3,8.9),Vector2(-13.4,1.3)]:
		_streetlamp(g,pos.x,pos.y)
	for i in 5:
		g.tube(13.02,.43,-5.95+i*1.24,.20,.86,.20,"ff8444",M)
		g.tube(13.02,.68,-5.95+i*1.24,.219,.16,.219,"ebdbba",K)

func _streetlamp(g:Geo,x:float,z:float) -> void:
	var s := -signf(x)
	g.tube(x,.46,z,.46,.92,.46,NIGHT,M)
	g.tube(x,2.5,z,.139,5.,.139,"40536a",M)
	g.tube(x,.74,z,.48,.12,.48,"f3a941",K)
	g.tube(x+s*.56,4.95,z,.135,1.27,.135,"778aa6",M,SIDE)
	g.soft(x+s*1.19,4.87,z,.95,.28,.55,"3e5266",M)
	g.soft(x+s*1.19,4.71,z,.85,.12,.49,"ffe0a8",B)
	g.light(x+s*1.19,4.64,z,2.25,1.44,"ffc483",.88)
	g.light(x+s*1.19,.011,z,5.6,4.85,"ffab55",.22)
	g.soft(x,2.77,z+.102,.65,.75,.07,"2a689c",K)
	g.signboard("P",x,2.806,z+.152,.56,"f9ece5",Vector3.ZERO,0,1.,1)

func _skyline(g:Geo) -> void:
	# The wider neighborhood is visible in the low opening shot.
	for i in range(-7,8):
		var x := i*4.92
		var d := rng.randf_range(3.2,5.7)
		var z := -12.4-d*.5
		var h := rng.randf_range(2.,8.9)
		_block(g,x,z,4.83,d,h)
		if i>0:
			_block(g,x+2.,z-5.8,5.11,5.,rng.randf_range(7.,14.))
	for x in [-17.6,17.6]:
		for z in [-10.3,-5.7,-1.1,3.5,8.1]:
			var y := rng.randf_range(2.1,5.1) if x>0 else 1.38
			_block(g,x,z,6.7,4.42,y)
			g.box(x-signf(x)*3.37,y*.85,z,.11,.21,3.91,neon if z<0. else accent,L)
	for x in [-14.12,14.12]:
		for z in [-7.5,-3.5,1.2,4.1,7.4]:
			g.soft(x,.51,z,1.32,1.03,1.38,"193746",M)
			g.soft(x,1.06,z,1.4,.15,1.49,"355764",S)
			for i in 3: g.box(x-.41+i*.41,1.19,z,.07,.07,1.35,"345463",M)
			g.box(x,.67,z+.703,.31,.22,.04,"ffc979",K)
	for i in 36:
		var x := -17.6+i*1.006
		g.box(x,.05,-9.,.99,.09,.17,"627080")
		if i%3==0: g.box(x,.16,-9.,.87,.15,.17,"f8ac37",K)
	for x in [-12.45,12.55]:
		g.tube(x,1.45,-8.5,.29,2.9,.29,"607088",M)
		g.soft(x,2.76,-8.5,1.56,.92,.13,"275171",K)
		g.signboard("深夜街",x,2.8,-8.4,.38,"eef6df")
	for z in [-7.8,3.0]:
		g.box(-13.5,.52,z,1.22,1.04,1.4,"5f616b",M)
		g.box(-13.5,.55,z+.71,.82,.81,.07,"303844",M)
		for i in 6: g.box(-13.5,.38+i*.061,z+.765,.61,.022,.036,"7a8c9c",M)

func _block(g:Geo,x:float,z:float,w:float,d:float,h:float) -> void:
	var c: String = ["263852","263454","132641","293c55"][rng.randi_range(0,3)]
	g.box(x,h*.5,z,w,h,d,c)
	g.box(x,h,z,w+.18,.16,d+.18,"354c64")
	g.box(x,h+.19,z,w*.38,.58,d*.5,NIGHT,M)
	for i in int(h/1.9):
		for j in 4:
			if rng.randf()<.74:
				var tint: String = ["3485b5","354d6e","d88155","456080"][rng.randi_range(0,3)]
				g.box(x-w*.36+j*w*.24,1.18+i*1.9,z+d*.5+.01,w*.14,.69,.071,tint,K)
	if x>0 && rng.randf()>.5:
		g.box(x-w*.42,h*.56,z+d*.5+.25,.23,h*.75,.25,neon,N)

func _booth(g:Geo) -> void:
	g.pose(-10.,0,1.47)
	g.shade(0,.012,0,5.6,4.9,.78)
	g.soft(0,.06,0,3.1,.14,2.76,"263955",M)
	g.box(0,.15,0,2.69,.08,2.45,"445671",S)
	g.box(0,1.24,-1.25,3.02,2.48,.17,"1b3656")
	g.box(0,1.30,-1.10,2.81,1.47,.09,"162135")
	g.box(0,2.65,-1.21,3.21,.63,.56,"194e96",K)
	g.signboard("保　安",0,2.66,-.884,.44,"e9f6fa")
	g.box(0,2.984,-1.21,3.22,.073,.56,"5699dc",L)
	for i in [-1.,1.]:
		g.box(i*1.388,.59,0,.20,1.14,2.67,"275285")
		g.box(i*1.37,1.62,-.48,.09,1.16,1.55,"4aa7ec",G)
		g.box(i*1.37,2.23,-.48,.16,.12,1.71,"456486",M)
		g.box(i*1.37,.76,0,.24,.17,2.63,"8db4db",K)
		g.box(i*1.37,1.16,0,.25,.071,2.68,NIGHT)
		g.tube(i*1.37,.74,1.29,.31,1.49,.31,"253a58",M)
		g.tube(i*1.37,1.57,1.29,.31,.19,.31,"4ab0ff",N)
	g.box(-.69,1.44,-1.016,1.12,.73,.12,"2a6083",K)
	for i in 4: g.box(-.72,1.21+i*.12,-.94,.82,.022,.033,"8fbcd6",K)
	g.tube(.82,1.56,-1.05,.69,.12,.69,"f7e6ce",K,FRONT)
	g.box(.82,1.70,-.96,.049,.29,.03,NIGHT)
	g.box(.94,1.56,-.96,.26,.049,.03,NIGHT)
	g.soft(0,.91,-.79,2.51,.13,.61,"737980")
	g.tube(-.98,1.14,-.59,.195,.31,.195,"eee5cf",S)
	g.pose()

func _van() -> void:
	var group := Node3D.new()
	group.name = "RunawayVan"
	add_child(group)
	var g := Geo.new(group,assets)
	# The handles and taillights stay visible when the bodywork cuts away.
	g.pose(-10.75,0,6.25)
	var top := Node3D.new()
	top.name = "CutawayRoof"
	add_child(top)
	var roof_geo := Geo.new(top,assets)
	roof_geo.pose(-10.75,0,6.25)
	var ivory := "d2dfd1"
	var jade := "13aa9c"
	var glass := "182e46"
	g.shade(0,.018,0,7.9,4.9,.94)
	g.soft(0,.42,0,4.48,.37,2.38,NIGHT,M)
	for s in [-1.,1.]:
		for x in [-1.52,1.39]:
			var z: float = s*1.125
			g.tube(x,.44,z,.93,.41,.93,"121528",0,FRONT)
			g.tube(x,.44,z+s*.223,.57,.07,.57,STEEL,M,FRONT)
			g.tube(x,.44,z+s*.268,.32,.057,.32,"23283c",M,FRONT)
	g.soft(-1.32,.92,0,1.87,.72,2.51,ivory,S)
	roof_geo.soft(-1.38,1.54,0,1.34,1.34,2.33,ivory,S)
	roof_geo.soft(-1.39,1.69,0,1.41,.88,2.4,glass,M)
	roof_geo.soft(-2.07,1.655,0,.13,.98,2.23,"28506b",S,Vector3(0,0,-14))
	for z in [-.54,.54]:
		roof_geo.box(-2.16,1.83,z,.08,.26,.55,"5c91a0",G,Vector3(0,0,-14))
	roof_geo.soft(-1.25,2.17,0,1.46,.17,2.44,ivory,S)
	g.soft(-2.22,.68,0,.20,.35,2.53,NIGHT)
	g.box(-2.25,.99,0,.16,.33,1.18,NIGHT)
	for z in [-.89,.89]:
		g.soft(-2.24,1.03,z,.19,.24,.59,"fff7b7",B)
		g.light(-2.38,.024,z,2.9,1.66,"ffdd97",.9)
	roof_geo.soft(.79,2.28,0,2.99,.25,2.53,ivory,S)
	g.soft(.79,.61,0,2.99,.31,2.52,"20343d",S)
	g.box(.82,.83,0,2.71,.08,2.22,"264556",M)
	for z in [-.69,-.34,0.,.34,.69]:
		g.box(.95,.93,z,2.28,.058,.087,"618687",M)
	g.soft(.66,1.12,.2,.71,.48,.67,"d79859")
	g.box(.65,1.37,.2,.11,.026,.68,"ffe1a1")
	g.box(.064,1.41,0,.15,1.69,2.33,NIGHT)
	for i in 6: roof_geo.soft(.84,2.433,-.86+i*.34,2.36,.053,.094,"99b6ba",S)
	for s in [-1.,1.]:
		var side:Geo = roof_geo if s<0. else g
		side.soft(.79,1.53,1.153*s,2.95,1.62,.23,ivory,S)
		side.box(.79,1.28,1.271*s,2.82,.38,.036,jade)
		g.box(-1.41,1.12,1.26*s,1.49,.11,.08,jade)
		g.box(-.74,1.53,1.231*s,.105,1.17,.06,NIGHT)
		g.box(-1.99,1.65,1.385*s,.26,.32,.23,NIGHT)
		side.box(.79,1.06,1.284*s,2.82,.053,.033,"ffb329",K)
		g.soft(2.21,1.,1.128*s,.14,.49,.24,"ed3046",N)
		side.box(2.26,1.66,1.08*s,.08,.87,.088,"c4ebdc",M)
		var hinge:=Node3D.new()
		hinge.position=Vector3(-8.534,0,6.25+1.16*s)
		add_child(hinge)
		hinge.rotation_degrees.y=-s*42.
		var flap:=Geo.new(hinge,assets)
		flap.soft(.473,1.46,0,1.045,1.66,.115,ivory,S)
		flap.soft(.478,1.746,0,.776,.602,.151,"293e54",M)
		flap.soft(.478,1.746,0,.693,.524,.165,glass,M)
		flap.box(.487,1.109,0,.962,.134,.128,jade,K)
		flap.box(.882,1.277,-s*.069,.06,.201,.055,NIGHT,M)
		flap.box(.964,.794,0,.083,.183,.158,"ff8825",N)
		flap.flush()
		cargo_doors.append([s,hinge])
	roof_geo.box(2.21,2.245,0,.12,.154,1.99,"b6ddd9",M)
	g.box(2.29,.57,0,.27,.12,2.13,"203040",M)
	for j in 7:g.box(2.29,.647,(j-3)*.296,.239,.027,.144,"c0cdd2",M)
	g.light(2.51,.024,0,2.6,2.3,"ffe5ae",.15)
	g.box(.6,1.71,1.27,.72,.46,.033,"1c5a5f",K)
	g.signboard("EXPRESS",.6,1.71,1.3,.19,"d2fff1",Vector3.ZERO,0,.74,1)
	g.flush()
	roof_geo.flush()
	props.append([Rect2(-13.4,2.74,5.48,2.23),top.get_children(),0.,0.])
	g.pose()

func open_cargo(amount:float) -> void:
	for leaf in cargo_doors:
		leaf[1].rotation_degrees.y=leaf[0]*(85.-amount*208.)

func _stores(g:Geo) -> void:
	# Trim and continuous skirt make the cutaway read as a model, leaving the front open.
	g.box(1.5,.009,3.012,19.29,.012,.171,NIGHT,M)
	g.box(1.5,.019,3.061,19.22,.012,.054,accent,L)
	g.box(1.5,1.39,-7.67,19.53,2.78,.33,wall)
	g.box(1.5,.27,-7.47,19.18,.54,.09,enamel)
	g.box(1.5,2.74,-7.59,19.78,.24,.58,enamel)
	g.box(1.5,2.85,-7.39,19.74,.13,.14,trim,M)
	g.box(1.5,2.56,-7.40,19.47,.067,.13,palette[7],N)
	for x in [-8.05,11.03]:
		g.box(x,.52,-2.28,.30,1.04,10.57,enamel)
		g.box(x,.69,-2.28,.33,.17,10.56,trim,S)
		g.box(x,1.06,-2.28,.36,.11,10.62,"bdb4a1",M)
		g.box(x,1.11,-2.28,.13,.045,10.63,accent,L)
		g.box(x,1.74,-7.29,.46,2.13,.51,enamel)
		g.box(x,.72,2.76,.52,1.47,.54,enamel)
		g.box(x,1.49,2.76,.53,.10,.55,neon,N)
	for slot in [Vector2(-7.125,1.75),Vector2(4.125,13.75)]:
		var x:float = slot.x
		var w:float = slot.y
		g.box(x,.34,-2.6,w,.68,.31,enamel)
		g.box(x,.51,-2.425,w,.09,.055,trim,S)
		g.box(x,1.02,-2.6,w,.77,.085,"9dd0d7",G)
		g.box(x,.71,-2.6,w,.103,.35,"283041",M)
		g.box(x,1.41,-2.6,w,.083,.151,"384a56",M)
		g.box(x,1.46,-2.6,w,.022,.095,"cddbd8",S)
		var num := ceili(w/2.94)
		for i in range(num+1):
			var xx := x-w*.5+i*w/num
			g.box(xx,.99,-2.6,.093,.88,.143,"34434e",M)
			if i < num: g.box(xx+.54,1.03,-2.54,.11,.58,.019,"cae4e5",G,Vector3(0,0,-28.))
	for x in [-6.42,-2.60]:
		g.soft(x,.77,-2.6,.28,1.56,.48,NIGHT,M)
		g.box(x,1.59,-2.6,.29,.11,.5,trim,L)
		for i in 3: g.box(x,.43+i*.28,-2.348,.24,.098,.026,trim,K,Vector3(0,0,19))
	_backdrop(g)
	_details(g)

func _backdrop(g:Geo) -> void:
	for x in [-7.42,-2.45,2.51,7.62,10.66]:
		g.box(x,1.37,-7.45,.12,2.59,.15,enamel,M)
	for x in [-4.5,1.52,7.65]:
		g.box(x,2.46,-7.23,2.82,.17,.19,"ffcc86",L)
		g.light(x,1.68,-7.19,4.7,3.1,palette[7],.34,FRONT)
	for x in [-6.54,-2.44,.10,9.83]:
		_poster(g,x,1.46,-7.33,1.24,1.68,rng.randi_range(0,2))
	for i in 4:
		_cooler(g,2.46+i*1.61,-7.62,i)
	g.soft(-4.5,1.54,-7.36,2.44,1.26,.21,enamel)
	g.signboard("后 仓",-4.5,1.67,-7.17,.54,"fff0c4",Vector3(-13,0,0))
	g.signboard("STAFF ONLY",-4.5,1.153,-7.213,.21,"75ffe5",Vector3.ZERO,0,1.,1)

func _cooler(g:Geo,x:float,z:float,tone:int) -> void:
	var hot := tone==3
	var lamp := "ffbb54" if hot else "9cefff"
	g.soft(x,1.23,z,1.58,2.46,.65,"333f48",M)
	g.box(x,1.24,z+.27,1.39,1.87,.18,"653523" if hot else "184558",K)
	g.box(x,2.23,z+.34,1.36,.18,.12,lamp,L)
	for i in 4:
		var y := .44+i*.414
		g.box(x,y,z+.401,1.31,.043,.26,"a1caca",L)
		for j in 5:
			var tint: String = ["e84734","d3efec","55be9a","ff9d38","8251ae"][(tone+i)%5]
			var u := x-.498+j*.251
			if hot:
				g.orb(u,y+.135,z+.403,.24,.16,.20,"ffac50",L)
			else:
				g.tube(u,y+.175,z+.402,.153,.28,.15,tint,K)
				g.tube(u,y+.189,z+.402,.158,.055,.16,"faf2de",K)
	g.box(x,1.24,z+.534,1.34,1.88,.018,lamp,G)
	for s in [-1.,1.]: g.box(x+s*.714,1.24,z+.55,.062,1.92,.076,"182039",M)
	g.box(x+.56,1.26,z+.582,.056,.49,.077,"c2d7db",M)

func _poster(g:Geo,x:float,y:float,z:float,w:float,h:float,which:int) -> void:
	var id := absi(which)%3
	var c:String = ["ed6933","338aa6","e53962"][id]
	g.box(x,y,z,w,h,.04,"fff0bd",K)
	g.box(x,y,z+.028,w*.93,h*.95,.021,c,K)
	g.tube(x,y+h*.055,z+.052,w*.74,.038,w*.74,"ffd77e",K,FRONT)
	if id == 0:
		g.tube(x,y+h*.08,z+.091,w*.45,.037,w*.45,"f78e2f",K,FRONT)
		g.tube(x,y+h*.08,z+.146,w*.24,.05,w*.24,"ffe2a2",K,FRONT)
		g.soft(x+w*.13,y+h*.27,z+.156,w*.27,h*.067,.03,"2e785c",K,Vector3(0,0,24))
	elif id == 1:
		g.soft(x,y+h*.09,z+.133,w*.32,h*.38,.065,"236572",K,Vector3(0,0,-17.))
		g.soft(x,y+h*.096,z+.176,w*.35,h*.137,.061,"f5ead8",K,Vector3(0,0,-17.))
	else:
		_cat(g,x,y+h*.083,z+.08,w*.55)
	g.signboard(["橙  汁","冰  饮","半  价"][id],x,y-h*.336,z+.064,w*.244,"fff3d7")

func _shelf(rect:Rect2) -> void:
	var group := Node3D.new()
	group.position = Vector3(rect.get_center().x,0,rect.get_center().y)
	add_child(group)
	var g := Geo.new(group,assets)
	var w := rect.size.x
	var d := rect.size.y
	g.shade(.0,.018,.02,w*1.65,d*2.4,.94)
	g.soft(0,.18,0,w,.36,d,enamel)
	g.box(0,.35,0,w+.032,.084,d+.03,trim,S)
	var stock := Node3D.new()
	group.add_child(stock)
	var goods := Geo.new(stock,assets)
	_market(g,w,d,goods)
	goods.flush()
	shelf_piles.append([group,stock])

	g.flush()
	var footprint := Rect2(rect.position.x-.34,rect.position.y-1.26,w+.68,1.61)
	props.append([footprint,group.find_children("*","MeshInstance3D",true,false),0.,0.])

func _market(g:Geo,w:float,d:float,stock:Geo) -> void:
	var colors := ["c3433f","ff9035","f5b73f","35b679","4b83cf","883795"]
	g.box(0,.78,-d*.29,w,1.06,d*.35,"343944")
	for i in 4:
		g.soft(-w*.496+w*.331*i,.94,-.025,.091,1.24,d-.04,"ece1ba")
	for row in 3:
		var y := .39+row*.446
		g.box(0,y,0,w,.083,d,"e8d8bc")
		g.box(0,y,.5*d,w,.098,.055,"336873")
		for segment in 6:
			var left := -w*.5+w*(segment+.5)/6.
			g.box(left,y,d*.5+.051,.51,.094,.03,"ffcd5f" if segment%2 else "f9e9cd",K)
			for j in 4:
				var x := left+(j-1.5)*.218
				var tint: String = colors[(segment+row)%6]
				if segment==3 || (segment==0 && row==2):
					g.soft(x,y+.231,.41,.192,.304,.347,tint,S)
					g.box(x,y+.297,.59,.17,.067,.025,"fefed9",K)
					g.box(x,y+.401,.41,.194,.042,.355,"e4d3b9")
				else:
					g.tube(x,y+.215,.44,.193,.318,.193,tint,S)
					g.tube(x,y+.366,.44,.201,.031,.201,"c7d3c5",M)
					g.tube(x,y+.22,.44,.196,.069,.196,"f4dbc0")
				if row==2:
					for j2 in 3:
						stock.tube(x,y+.212,.16-j2*.24,.19,.308,.19,tint,S)
						stock.tube(x,y+.369,.16-j2*.24,.195,.022,.195,tint,S)




func _front_window(g:Geo) -> void:
	# Counter visible behind the menu glass.
	for x in [-7.44,-5.95,-4.46,6.60,8.08,9.56]:
		_cooler(g,x,1.94,3 if x>9. else floori(abs(x))%3)
	for x in [-2.53,5.02]:
		g.soft(x,.56,2.13,1.71,1.12,.73,enamel)
		g.soft(x,1.13,2.13,1.86,.093,.76,"d3c2ac",S)
		g.box(x,.73,2.52,1.39,.17,.06,trim,L)
		g.soft(x-.27,1.33,2.12,.79,.32,.46,"dfddd2")
		g.soft(x-.23,1.57,2.10,.82,.42,.25,NIGHT,M,Vector3(-13,0,0))
		g.box(x-.23,1.59,2.248,.62,.20,.019,"70deb7",L,Vector3(-13,0,0))
	for i in 5:
		g.box(.29+i*.48,.042,2.79,.34,.024,.33,"ebb05f",L)
	# Warm reflection of the interior in the threshold.
	for x in [-6.3,1.4,7.1]:
		g.light(x,.033,3.8,5.4,2.4,"ffac61",.33)
	for x in [-4.6,7.45]:
		g.box(x-.28,2.14,3.1,.32,.93,.021,"fff0db",G,Vector3(0,0,-31))
		g.box(x-.56,2.14,3.1,.092,.93,.021,"fff0db",G,Vector3(0,0,-31))

func _painting(g:Geo,x:float,y:float,z:float,i:int) -> void:
	var sky:String = ["345988","d27656","72b3b5","7b5268","354987","ca8140"][i]
	g.box(x,y,z,1.84,1.83,.14,"553818")
	g.box(x,y,z+.08,1.78,1.75,.11,trim,S)
	g.box(x,y,z+.16,1.62,1.58,.08,"ede0c0",K)
	g.box(x,y,z+.21,1.42,1.38,.065,sky,K)
	if i%2==0:
		g.tube(x+.28,y+.27,z+.253,.45,.029,.45,"ffcc65",K,FRONT)
		g.box(x,y-.37,z+.268,1.43,.61,.025,"315669",K)
		for j in 3:
			g.box(x-.41+j*.35,y-.18,z+.293,.40,.40,.03,"233d56",K,Vector3(0.,0.,45))
		for j in 3: g.box(x-.28+j*.18,y-.45-j*.08,z+.298,.41,.034,.021,"849a91",K)
	else:
		g.tube(x-.18,y+.04,z+.25,.91,.037,.91,"ffc96a",K,FRONT)
		g.box(x+.17,y-.22,z+.285,.48,.75,.035,"18304c",K,Vector3(0.,0.,-25.))
		g.box(x+.03,y+.23,z+.317,.85,.23,.035,"96342b",K,Vector3(0.,0.,22.))

func _details(g:Geo) -> void:
	# Low-contrast inlays double as landmarks without adding invisible obstacles.
	for i in 5:
		g.pose(-5.7+i*.36,.003,2.75-i*.37,Vector3(0,-22.,0))
		var right := 1. if i%2==0 else -1.
		g.tube(right*.12,.002,0,.113,.003,.19,"806c65",T)
		g.tube(right*.12,.002,.148,.112,.003,.073,"806c65",T)
	g.pose()
	for x in [-6.97,-.22,9.86]:
		g.box(x,.004,-4.05,.61,.005,.41,"665b58",M)
		for i in 5:
			g.box(x-.22+i*.104,.007,-4.05,.053,.003,.35,"363648",M)
	# Boxes seen through the window, price cards projected toward the aisle.
	for x in [2.47,4.07,5.69,7.28]:
		g.box(x,.005,-6.44,1.16,.004,.048,"f9b35b",S)
	for x in [2.4,5.5,8.66]:
		g.soft(x,1.25,-2.42,1.14,.38,.048,enamel,S)
		g.box(x,1.26,-2.388,.73,.08,.03,"ffce87",S)
		g.box(x,1.17,-2.388,.41,.03,.028,"ffce87",S)
