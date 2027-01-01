extends RefCounted
## Procedural, articulated gang. All geometry is cached by costume/prop.
## The caller owns movement in the world and the simulation clock.

const Clay = preload("res://cast_mesh.gd")
const Masks = preload("res://cast_masks.gd")
const Items = preload("res://cast_items.gd")
const Evidence = preload("res://cast_evidence.gd")

const INK = Color("111329")
const SHOE = Color("202138")
const COAT = Color("242640")
const LAPEL = Color("414565")
const SHIRT = Color("f4ffff")
const BADGE = Color("ffcb43")
const BLUE = Color("274f9e")
const BELT = Color("14172d")

class Doll extends Node3D:
	var pivot:Node3D
	var trunk:Node3D
	var mask:Node3D
	var arms:Array[Node3D] = []
	var legs:Array[Node3D] = []
	var index := 0
	var phase := 0.

var _cache := {}
var _paint := ShaderMaterial.new()
var _cover_paint := ShaderMaterial.new()
var _soft := ShaderMaterial.new()

func _init() -> void:
	var paint := Shader.new()
	paint.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform float portrait_light = 0.0;
void fragment() {
	vec3 pigment=pow(COLOR.rgb,vec3(2.14));
	float lit=1.0-COLOR.a;
	float edge=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.35);
	float facing=clamp(dot(NORMAL,vec3(-0.4,0.45,0.79)),0.0,1.0);
	vec3 rim=mix(vec3(0.98,0.19,0.58),vec3(0.11,0.77,1.0),smoothstep(-0.7,0.7,NORMAL.x));
	ALBEDO=pigment*(1.0-0.27*smoothstep(0.18,0.72,max(max(pigment.r,pigment.g),pigment.b)));
	ROUGHNESS=0.55;
	SPECULAR=0.29;
	EMISSION=pigment*(0.24+2.8*lit) + (vec3(0.028,0.069,0.11)+pigment*0.18)*edge;
	EMISSION+=portrait_light*(vec3(1.0,0.89,0.75)*pigment*(0.18+0.22*facing)+rim*edge*0.29);
}"""
	_paint.shader = paint
	_cover_paint.shader = paint
	_cover_paint.set_shader_parameter("portrait_light",1.)
	var soft := Shader.new()
	soft.code = """
shader_type spatial;
render_mode unshaded,depth_draw_never,cull_disabled;
void fragment() {
	float r=length(UV*2.0-1.0);
	ALBEDO=vec3(0.007,0.009,0.037);
	ALPHA=(1.0-smoothstep(0.25,1.0,r))*0.55;
}"""
	_soft.shader = soft

func _shadow(node:Node3D, diameter:Vector2) -> void:
	var sh := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = diameter
	sh.mesh = mesh
	sh.name = "Contact"
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sh.material_override = _soft
	node.add_child(sh)
	sh.position.y = .038

func shadow(node:Node3D, show:bool, ground_y:float=0.) -> void:
	var sh := node.get_node_or_null("Contact") as MeshInstance3D
	if sh:
		sh.visible = show
		sh.position.y = ground_y+.038

func _piece(parent:Node3D, key:String, generate:Callable) -> MeshInstance3D:
	if not _cache.has(key):
		var m := Clay.new()
		generate.call(m)
		_cache[key] = m.bake()
	var chunk := MeshInstance3D.new()
	chunk.mesh = _cache[key]
	chunk.material_override = _paint
	parent.add_child(chunk)
	return chunk

func actor(index:int, tint:Color) -> Node3D:
	var a := Doll.new()
	var id := index%6
	var swatch := str(id)+"."+tint.to_html(false)
	a.index = id
	a.phase = index*2.67
	_shadow(a,Vector2(1.46,1.12))
	a.pivot = Node3D.new()
	a.add_child(a.pivot)
	a.trunk = _piece(a.pivot,"body."+swatch,_jacket.bind(id,tint))
	a.mask = _piece(a.trunk,"mask."+swatch,Masks.build.bind(id,tint))
	for side in [-1,1]:
		var code := str(side)+("g" if index < 0 else "")
		a.arms.append(_piece(a.trunk,"arm."+code,_sleeve.bind(side,index < 0)))
		a.legs.append(_piece(a.pivot,"leg."+code,_trouser.bind(side,index < 0)))
	pose(a,Vector2.DOWN,0.,0.,false,0.,0.)
	return a

func pose(node:Node3D, dir:Vector2, stride:float, pace:float, carrying:bool, fallen:float, t:float, rest_ticks:int=0) -> void:
	var a := node as Doll
	if not a:
		return
	var recoil_t := (rest_ticks-1)/60.
	var bounce := sin(recoil_t*24.)*exp(-recoil_t*9.) if recoil_t>0. and recoil_t<.6 else 0.
	var step := stride*(5.8 if carrying else 4.35)
	var swing := sin(step)
	var run := clampf(pace,0.,1.5)*(1.-fallen)
	var walk := minf(run,1.)
	var rest := sin(t*3.8+a.phase)*(1.-walk)
	var bob := absf(cos(step))*.07*run+.016*rest
	var fall := smoothstep(0.,1.,fallen)
	var lean := run*.136+(.065 if carrying else 0.)+.16*bounce
	if dir.length_squared()>.01:
		a.pivot.rotation.y = atan2(dir.x,dir.y)
	a.pivot.position = Vector3(0,.48+bob-.18*fall,.46*fall)
	a.pivot.rotation.x = -1.49*fall
	a.pivot.rotation.z = .22*fall
	a.trunk.position = Vector3.ZERO
	a.trunk.rotation = Vector3(lean, .16*run*swing*(.3 if carrying else 1.), .09*swing*walk)
	a.mask.position = Vector3(0,.86+rest*.01-.035*run,.025+.15*fall)
	a.mask.rotation = Vector3(-.17-.28*dir.y-.09*run+.04*rest+.35*bounce+.94*fall, -.20*run*swing+.088*sin(t*2.+a.phase)*(1.-walk),-.11*swing*walk+.04*rest-.32*fall)
	for j in 2:
		var s := j*2.-1.
		var arm := a.arms[j]
		var leg := a.legs[j]
		var side_step := s*swing*run
		arm.position = Vector3(s*.291,.45,.008)
		arm.rotation = Vector3(-1.23 if carrying else -side_step*.84-.04*rest-fall*1.24,0.,s*(.14+.045*rest+fall*.89))
		leg.position = Vector3(.14*s,.03+maxf(0.,cos(step)*s)*run*.105-bob*.48,0)
		leg.rotation = Vector3(side_step*(.39 if carrying else .68)-fall*(.62+.25*s),s*.12,s*(.045+.31*fall))

func prop(kind:String) -> Node3D:
	var root := Node3D.new()
	# Rolling debris uses a centre pivot, so its shadow comes from the scene.
	if not kind.begins_with("can"):
		_shadow(root,Items.footprint(kind))
	var catalog = Evidence if kind in Evidence.TYPES else Items
	if kind in preload("res://cast_expo.gd").TYPES:catalog=preload("res://cast_expo.gd")
	if kind in preload("res://cast_river.gd").TYPES:catalog=preload("res://cast_river.gd")
	if kind in preload("res://cast_fair.gd").TYPES:catalog=preload("res://cast_fair.gd")
	if kind in preload("res://cast_gale.gd").TYPES:catalog=preload("res://cast_gale.gd")
	if kind in preload("res://cast_tide.gd").TYPES:catalog=preload("res://cast_tide.gd")
	if kind=="bouquet":catalog=preload("res://banquet_props.gd").Flowers
	if kind=="tennis":catalog=preload("res://photo_props.gd").Ball
	if kind=="glass":catalog=preload("res://magpie_props.gd").Mirror
	var model := _piece(root,"prop."+kind,catalog.build.bind(kind))
	model.name = "Model"
	return root

# Additive body language for the late-game stunts. The normal walk cycle has
# already placed these limbs, so the pose remains reversible in film mode.
func stunt(node:Node3D, state, t:float, piano:bool, push:float) -> void:
	var a=node as Doll
	if state.caught or state.fallen>0 or state.ride:return
	var phase=state.get("vault",0.)
	var vault=sin(PI*phase)
	if vault>.001:
		node.position.y+=vault*1.87
		a.trunk.rotation.x+=.44*sin(phase*TAU)
		a.mask.rotation.x-=.46*vault
		for j in 2:
			var s=j*2.-1.
			a.arms[j].rotation.z+=s*vault*1.79
			a.arms[j].rotation.x+=s*vault*1.34
			a.legs[j].rotation.x+=s*vault*1.28
			a.legs[j].position.y+=.14*vault
		shadow(node,true,-vault*1.87)
	elif state.get("brace",false):
		var dip=.179-push*.239+.018*sin(t*8.)
		a.pivot.position.y-=dip
		a.trunk.rotation.x=.31-.39*push
		a.mask.rotation.x=-.381-.221*push
		for j in 2:
			var s=j*2.-1.
			a.arms[j].rotation=Vector3(-1.21-.92*push,s*.26,s*.45)
			a.legs[j].rotation.x=s*(.86-push*.52)
			a.legs[j].position.y+=.061
	elif piano or state.get("helping",false):
		var strain=state.get("lift",0.)
		var sway=sin(t*11.4)
		a.trunk.rotation.x=-.129 if piano else .223
		a.trunk.rotation.z+=sway*.132*strain
		a.pivot.position.y-=.027+.035*strain*(1.+sway)
		a.mask.rotation.x-=.28
		for j in 2:
			var s=j*2.-1.
			a.arms[j].rotation=Vector3(-1.57-.25*strain*sway*s,.32*s,.058*s)
			a.legs[j].position.x*=1.21

func _jacket(m:Clay, id:int, tint:Color) -> void:
	var guard := id < 0
	var color := BLUE if guard else COAT
	m.loft(Vector3.ZERO,[[-.083,.27,.194],[-.044,.32,.222],[.12,.294,.206],[.36,.306,.196],[.462,.326,.172],[.538,.167,.145]],color,Vector3.ZERO,.68)
	m.oval(Vector3(0,.428,0),Vector3(.24,.136,.206),SHIRT)
	m.face([Vector3(-.166,.47,.188),Vector3(0,.129,.224),Vector3(.166,.47,.188)],SHIRT,Vector3(0,.1,1).normalized())
	for side in [-1.,1.]:
		var s:float = side
		var cloth := Color("547ac1") if guard else LAPEL
		m.face([Vector3(s*.219,.461,.174),Vector3(s*.155,.487,.199),Vector3(0,.128,.231),Vector3(s*.215,.322,.20),Vector3(s*.157,.365,.199)],cloth,Vector3(0,.1,1).normalized())
		m.box(Vector3(s*.179,.055,.206),Vector3(.134,.033,.022),BELT,.008,Vector3(0,.21*s,.08*s))
		m.box(Vector3(s*.18,.098,-.19),Vector3(.018,.29,.028),BELT,.004,Vector3(0,0,-.09*s))
	if guard:
		m.box(Vector3(0,.024,0),Vector3(.652,.122,.462),BELT,.044)
		m.box(Vector3(0,.028,.232),Vector3(.137,.088,.045),BADGE,.016)
		m.box(Vector3(-.175,.312,.224),Vector3(.131,.104,.029),BADGE,.023,Vector3(0,-.16,0))
		m.box(Vector3(.19,.31,.212),Vector3(.146,.05,.04),SHIRT,.012)
		m.box(Vector3(0,.28,-.204),Vector3(.46,.15,.06),Color("fed749"),.018)
		m.box(Vector3(0,.28,-.24),Vector3(.34,.054,.017),INK,.002)
		m.box(Vector3(-.32,.048,-.03),Vector3(.13,.229,.138),INK,.025)
		m.rod(Vector3(-.341,.142,-.067),Vector3(-.368,.375,-.067),.022,BELT)
	else:
		# The tie stripe repeats at the back collar and on the mask.
		var silk := Color(tint.r,tint.g,tint.b,.84)
		m.box(Vector3(0,.395,.23),Vector3(.10,.095,.05),silk,.012,Vector3(0,0,.78))
		m.loft(Vector3(0,0,.24),[[.094,.007,.01],[.173,.071,.022],[.368,.033,.02]],silk,Vector3.ZERO,.65,8)
		m.box(Vector3(-.152,.304,.207),Vector3(.092,.046,.043),silk,.006,Vector3(0,-.18,-.13))
		m.box(Vector3(0,.379,-.197),Vector3(.302,.091,.044),silk,.018)
		if id == 0:
			m.oval(Vector3(0,.008,-.244),Vector3(.137,.141,.137),SHIRT)
		if id == 1:
			m.loft(Vector3(.06,.005,-.246),[[-.071,.048,.033],[.02,.123,.11,.04,-.048],[.205,.14,.124,.112,-.169],[.296,.102,.088,.133,-.204]],Color("ff6524"))
			m.loft(Vector3(.06,.005,-.246),[[.287,.109,.098,.133,-.204],[.376,.078,.071,.103,-.238],[.46,.008,.011,.045,-.287]],SHIRT)

func _sleeve(m:Clay, s:int, guard:bool) -> void:
	m.loft(Vector3.ZERO,[[-.351,.109,.116],[-.25,.103,.112],[-.022,.123,.138],[.043,.094,.108],[.072,.054,.075]],BLUE if guard else COAT)
	if guard:
		m.box(Vector3(0,.046,0),Vector3(.201,.056,.21),BADGE,.018)
		m.box(Vector3(s*.114,-.123,0),Vector3(.048,.129,.143),BADGE,.018)
	m.rod(Vector3(0,-.345,0),Vector3(0,-.421,0),.106,SHIRT)
	m.oval(Vector3(0,-.467,.019),Vector3(.112,.123,.122),SHOE,Vector3.ZERO,.68,10)
	m.oval(Vector3(-.066*s,-.451,.106),Vector3(.06,.075,.054),INK,Vector3.ZERO,.85,8)

func _trouser(m:Clay, s:int, guard:bool) -> void:
	m.loft(Vector3.ZERO,[[-.381,.13,.125],[-.307,.119,.113],[-.16,.13,.144],[0,.137,.171],[.051,.114,.141]],Color("243357") if guard else COAT,Vector3.ZERO,.73,10)
	m.oval(Vector3(0,-.414,.057),Vector3(.143,.101,.223),SHOE,Vector3.ZERO,.62,10)
	m.box(Vector3(0,-.488,.048),Vector3(.28,.057,.419),INK,.027)
	m.box(Vector3(s*.005,-.376,.169),Vector3(.215,.053,.082),LAPEL,.023)




func _light_cover(parent:Node3D) -> void:
	for child in parent.get_children():
		if child is MeshInstance3D and child.material_override == _paint:
			child.material_override = _cover_paint
		_light_cover(child)

## Title portrait. Call once, or pass a time in seconds each frame for subtle
## breathing. Rotation/scale on the root stay available to the scene director.
func poster(node:Node3D,index:int,t:float=0.) -> void:
	var a := node as Doll
	if not a:
		return
	var id := posmod(index,3)
	var extra := a.trunk.get_node_or_null("PosterProp") as MeshInstance3D
	if not extra:
		extra = _piece(a.trunk,"poster."+str(id),Items.poster.bind(id))
		extra.name = "PosterProp"
		_light_cover(a)
	var beat := sin(t*2.51+id*1.91)
	var look := sin(t*1.76+id*2.75)
	a.pivot.position = Vector3(0,.472,0)
	a.pivot.rotation = Vector3.ZERO
	a.trunk.position = Vector3(0,.012*beat,0)
	a.mask.position = Vector3(0,.873+beat*.008,.027)
	for j in 2:
		var s := j*2.-1.
		a.arms[j].position = Vector3(s*.294,.45,.008)
		a.legs[j].position = Vector3(.159*s,.03,0)
		a.legs[j].rotation = Vector3(.081*s,.21*s,.161*s)
	match id:
		0:
			a.trunk.rotation = Vector3(.032,.042,-.071)
			a.mask.rotation = Vector3(-.143+.018*beat,.051*look,.146)
			a.arms[0].rotation = Vector3(-.885,-.217,-1.174-.019*beat)
			a.arms[1].rotation = Vector3(-.417,-.142,.156)
			extra.rotation = Vector3(.049,-.118,-.053-.052*look)
		1:
			a.trunk.rotation = Vector3(.036,.199,.046)
			a.mask.rotation = Vector3(-.164+.022*beat,.033+.051*look,-.088)
			a.arms[0].rotation = Vector3(.122,-.06,-.176)
			a.arms[1].rotation = Vector3(-1.458,.342,.279+.035*beat)
			extra.rotation = Vector3(-.352+.031*beat,.031,-.049-.024*beat)
		2:
			a.trunk.rotation = Vector3(-.059,-.183,-.074)
			a.mask.rotation = Vector3(-.211+.048*beat,.294+.085*look,.164)
			a.arms[0].rotation = Vector3(-.811,-.131,-.461)
			a.arms[1].rotation = Vector3(-.44,.36,.424+.055*beat)
			extra.rotation = Vector3(-.121,.172,.049+.069*beat)
	var hand := a.arms[1 if id==1 else 0]
	extra.position = hand.transform*Vector3(0,-.471,.021)


