extends RefCounted
## Static model assembler for the sets. Instances are batched by finish and primitive.

const MATTE = 0
const METAL = 1
const LAMP = 2
const NEON = 3
const GLASS = 4
const SHADE = 5
const BULB = 6
const SATIN = 7
const INK = 8
const SMOKE = 9
const SPLASH = 10

# Reuse the OS typefaces across sets while avoiding cross-scene material state.
static var fonts: Dictionary = {}
var parent: Node3D
var assets: Dictionary
var batches: Dictionary = {}
var offset := Vector3.ZERO
var frame := Basis.IDENTITY

func _init(p: Node3D, cache: Dictionary) -> void:
	parent = p
	assets = cache

func pose(x := 0.0, y := 0.0, z := 0.0, r := Vector3.ZERO) -> void:
	offset = Vector3(x, y, z)
	frame = Basis.from_euler(r * (PI / 180.0))

func _put(primitive: String, finish: int, origin: Vector3, size: Vector3, tint: String, r: Vector3) -> void:
	var tag := primitive + str(finish)
	if not batches.has(tag):
		batches[tag] = [primitive, finish, [], []]
	if not assets.has(tint):
		assets[tint] = Color.html(tint).srgb_to_linear()
	var batch: Array = batches[tag]
	var rot := Basis.IDENTITY if r == Vector3.ZERO else Basis.from_euler(r * (PI / 180.0))
	batch[2].append(Transform3D(frame * rot * Basis.from_scale(size), offset + frame * origin))
	batch[3].append(assets[tint])

func box(x, y, z, w, h, d, c, m := 0, r := Vector3.ZERO) -> void:
	_put("box", m, Vector3(x,y,z), Vector3(w,h,d), c,r)

func soft(x, y, z, w, h, d, c, m := 0, r := Vector3.ZERO) -> void:
	_put("bevel", m, Vector3(x,y,z), Vector3(w,h,d), c,r)

func tube(x, y, z, w, h, d, c, m := 0, r := Vector3.ZERO) -> void:
	_put("cylinder", m, Vector3(x,y,z), Vector3(w,h,d), c,r)

func cone(x, y, z, w, h, d, c, m := 0, r := Vector3.ZERO) -> void:
	_put("cone", m, Vector3(x,y,z), Vector3(w,h,d), c,r)

func orb(x, y, z, w, h, d, c, m := 0, r := Vector3.ZERO) -> void:
	_put("orb", m, Vector3(x,y,z), Vector3(w,h,d), c,r)

func gem(x, y, z, w, h, d, c, m := 0, r := Vector3.ZERO) -> void:
	_put("gem", m, Vector3(x,y,z), Vector3(w,h,d), c,r)

func shade(x, y, z, w, d, a:=0.45) -> void:
	_put("flat", SHADE, Vector3(x,y,z), Vector3(w,1,d), "0c0a1a"+("%02x" % roundi(a*255)),Vector3.ZERO)

func light(x, y, z, w, d, c, a:=0.5, r:=Vector3.ZERO) -> void:
	_put("flat", SPLASH, Vector3(x,y,z), Vector3(w,1,d), c+("%02x" % roundi(a*255)),r)

func signboard(text:String, x, y, z, height, tint:String, r := Vector3.ZERO, edge := 0, wide := 1.0, face := 0) -> Label3D:
	var label := Label3D.new()
	var font_key := "font"+str(face)
	if not fonts.has(font_key):
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Microsoft YaHei", "Noto Sans CJK SC", "Source Han Sans SC", "SimHei"]) if face == 0 else PackedStringArray(["Impact","Arial","DIN Alternate","Microsoft YaHei"])
		f.font_weight = 900
		fonts[font_key] = f
	label.font = fonts[font_key]
	label.text = text
	label.font_size = 96 if height > 0.45 else 48
	label.pixel_size = height / label.font_size
	label.outline_size = edge
	label.outline_modulate = Color("14132a")
	label.modulate = Color.html(tint)
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label.transform = Transform3D(frame * Basis.from_euler(r * (PI/180.0)) * Basis.from_scale(Vector3(wide,1,1)),offset + frame * Vector3(x,y,z))
	parent.add_child(label)
	return label

func _material(m:int) -> ShaderMaterial:
	var key := "material"+str(m)
	if not assets.has(key):
		var mat := ShaderMaterial.new()
		var sh := Shader.new()
		var frag := [
			"ROUGHNESS = 0.8;",
			"ROUGHNESS = 0.41; METALLIC = 0.55;",
			"EMISSION = paint.rgb * 1.4; ALBEDO *= 0.2;",
			"EMISSION = paint.rgb * 4.1; ALBEDO *= 0.25;",
			"ROUGHNESS = 0.1; METALLIC = 0.25; EMISSION = paint.rgb * 0.65; ALPHA = paint.a * 0.35;",
			"ALPHA = paint.a * (1.-smoothstep(.31,.96,length((UV*2.-1.)*vec2(.93,1.))));",
			"EMISSION = paint.rgb * 7.0;",
			"METALLIC = 0.10; ROUGHNESS = 0.34;",
			"EMISSION = paint.rgb * 0.94; ALBEDO *= 0.02;",
			"EMISSION = paint.rgb * 0.35; ALPHA = paint.a * 0.72;",
			"ALPHA = paint.a * pow(max(0.,1.-length(UV*2.-1.)),2.5);",
		][m] as String
		var mode := "cull_back"
		if m in [SHADE,SPLASH]:
			mode = "cull_disabled, unshaded, depth_draw_never"
			if m == SPLASH:
				mode += ", blend_add"
		sh.code = "shader_type spatial; render_mode " + mode + """;
uniform float voltage = 1.0;
varying vec4 paint;
void vertex() {
	paint = INSTANCE_CUSTOM;
}
void fragment() {
	ALBEDO = paint.rgb;
	""" + frag + "\n EMISSION *= voltage; \n}"
		mat.shader = sh
		assets[key] = mat
	return assets[key]

func _mesh(kind:String) -> Mesh:
	if assets.has(kind):
		return assets[kind]
	var shape: Mesh
	match kind:
		"box":
			shape = BoxMesh.new()
		"flat":
			shape = PlaneMesh.new()
			shape.size = Vector2.ONE
		"bevel":
			shape = _chamfer()
		"orb":
			shape = SphereMesh.new()
			shape.radial_segments = 12
			shape.rings = 6
		_:
			shape = CylinderMesh.new()
			shape.radial_segments = 6 if kind == "gem" else 16
			shape.rings = 1
			shape.height = 1.0
			if kind == "cone":
				shape.top_radius = 0.12
			if kind == "gem":
				shape.top_radius = 0.32
	assets[kind] = shape
	return shape

func _polygon(st:SurfaceTool, a:Vector3,b:Vector3,c:Vector3) -> void:
	var n := (b-a).cross(c-a).normalized()
	if n.dot(a)<0:
		n = -n
		var swap := b
		b = c
		c = swap
	st.set_normal(n)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)

func _quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3) -> void:
	_polygon(st,a,b,c)
	_polygon(st,a,c,d)

func _chamfer() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := 0.422
	for i in 3:
		var a: Vector3 = Basis.IDENTITY[i]
		var b: Vector3 = Basis.IDENTITY[(i+1)%3]
		var c: Vector3 = Basis.IDENTITY[(i+2)%3]
		for sign_a in [-1.0,1.0]:
			var p: Vector3 = a*0.5*sign_a
			_quad(st,p+(b+c)*r,p+(b-c)*r,p-(b+c)*r,p-(b-c)*r)
			for sign_b in [-1.0,1.0]:
				var q: Vector3 = p + b*r*sign_b
				var h: Vector3 = a*r*sign_a+b*0.5*sign_b
				_quad(st,q-c*r,q+c*r,h+c*r,h-c*r)
				if i == 0:
					for sign_c in [-1.0,1.0]:
						_polygon(st,q+c*r*sign_c,h+c*r*sign_c,a*r*sign_a+b*r*sign_b+c*0.5*sign_c)
	return st.commit()

func flush() -> void:
	for batch in batches.values():
		var m: int = batch[1]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = _mesh(batch[0])
		mm.instance_count = batch[2].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batch[2][i])
			mm.set_instance_custom_data(i,batch[3][i])
		var item := MultiMeshInstance3D.new()
		item.multimesh = mm
		item.material_override = _material(m)
		if m in [LAMP,NEON,GLASS,SHADE,SPLASH,BULB,INK,SMOKE]:
			item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(item)
	batches.clear()




