extends "res://stage_geo.gd"
## Small workshop for the touring sets. A nested pose is still baked into
## the original Geo multimesh batch, as are pipe bends and turned profiles.

const GLAZE := 11
const CHROME := 12
const MARQUEE := 13
const CHINA := 14
const FABRIC := 15
const ENAMEL := 16
const DISPLAY := 17
const SWAG := 18
const BALL := 19
const LINEN := 20
const FIRE := 21
const EMBER := 22
const STEAM := 23
const HAZE = preload("res://expo_steam.gdshader")
const HEAT = preload("res://expo_heat.gdshader")
const CINDERS = preload("res://expo_cinders.gdshader")
const WIND = preload("res://expo_linen.gdshader")
const POLISH = preload("res://expo_polish.gdshader")
var _poses: Array[Transform3D] = []
var _compat := RenderingServer.get_current_rendering_method()=="gl_compatibility"

func _put(primitive:String, finish:int, origin:Vector3, size:Vector3, tint:String, r:Vector3) -> void:
	super._put(primitive,finish,origin,size,tint,r)
	if _compat:
		# GL reads instance colours in display space. Keep the alpha byte
		# untouched as the digits and laundry meshes use it for animation.
		var raw:Color=assets[tint]
		batches[primitive+str(finish)][3][-1]=raw.lerp(raw.linear_to_srgb(),.78)

func push(x:float, y:float, z:float, r:=Vector3.ZERO, size:=Vector3.ONE) -> void:
	_poses.append(Transform3D(frame,offset))
	offset += frame * Vector3(x,y,z)
	frame = frame * Basis.from_euler(r * (PI/180.)) * Basis.from_scale(size)

func pop() -> void:
	var previous:Transform3D = _poses.pop_back()
	offset = previous.origin
	frame = previous.basis

func rod(a:Vector3, b:Vector3, diameter:float, color:String, finish:=METAL) -> void:
	var v := b-a
	var length := v.length()
	if length<.0001: return
	var rot := Basis(Quaternion(Vector3.UP,v/length))
	if not assets.has("expo_pipe"):
		var pipe:=CylinderMesh.new()
		pipe.radial_segments=8
		pipe.height=1.
		pipe.rings=0
		assets["expo_pipe"]=pipe
	_put("expo_pipe",finish,(a+b)*.5,Vector3(diameter,length+.005,diameter),color,rot.get_euler()*180./PI)

func bend(center:Vector3, u:Vector3, v:Vector3, start:float, end:float, diameter:float, color:String, finish:=METAL, steps:=12) -> void:
	var last := center + u*cos(start) + v*sin(start)
	for i in range(1,steps+1):
		var a := lerpf(start,end,float(i)/steps)
		var point := center + u*cos(a) + v*sin(a)
		rod(last,point,diameter,color,finish)
		last = point

func wire(points:PackedVector3Array, diameter:float, color:String, finish:=METAL, steps:=18) -> void:
	var last := points[0]
	for i in range(1,steps+1):
		var point := points[0].bezier_interpolate(points[1],points[2],points[3],float(i)/steps)
		rod(last,point,diameter,color,finish)
		last = point

func hoop(x:float,y:float,z:float,w:float,h:float,d:float,color:String,finish:=SATIN,r:=Vector3.ZERO,thin:=false) -> void:
	# Outer diameter one. Ring thickness is one eighth or one sixteenth.
	var kind := "expo_fine" if thin else "expo_hoop"
	if not assets.has(kind):
		var shape := TorusMesh.new()
		shape.inner_radius = .4375 if thin else .375
		shape.outer_radius = .5
		shape.rings = 20
		shape.ring_segments = 6
		assets[kind]=shape
	_put(kind,finish,Vector3(x,y,z),Vector3(w,h*(16. if thin else 8.),d),color,r)

func star(x:float,y:float,z:float,w:float,h:float,d:float,color:String,finish:=SATIN,r:=Vector3.ZERO) -> void:
	# Ten outlines around the bevel, a metalled raised centre and folded sides.
	if not assets.has("expo_star"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 10:
			var a := Vector2.from_angle(PI*.5+i*PI*.2)*(.5 if i%2==0 else .238)
			var b := Vector2.from_angle(PI*.5+(i+1)*PI*.2)*(.238 if i%2==0 else .5)
			var first := Vector3(a.x,a.y,-.25)
			var next := Vector3(b.x,b.y,-.25)
			_polygon(st,Vector3(0,0,-.5),first,next)
			_quad(st,first,next,next+Vector3(0,0,.43),first+Vector3(0,0,.43))
			_polygon(st,Vector3(0,0,.5),first+Vector3(0,0,.43),next+Vector3(0,0,.43))
		assets["expo_star"]=st.commit()
	_put("expo_star",finish,Vector3(x,y,z),Vector3(w,h,d),color,r)

func turned(tag:String,profile:Array,position:Vector3,size:Vector3,color:String,finish:=SATIN,r:=Vector3.ZERO) -> void:
	# Profiles are radius/height pairs. They continue over the lip and down
	# into the vessel, so bowls stay hollow at the overhead camera angle.
	var kind := "expo_turn_"+tag+"_"
	if not assets.has(kind):
		var points := PackedVector2Array()
		for entry in profile: points.append(Vector2(entry[0],entry[1]))
		assets[kind]=_turn_mesh(points)
	_put(kind,finish,position,size,color,r)

func _turn_mesh(profile:PackedVector2Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const STEPS:=20
	for i in range(profile.size()):
		var p := profile[i]
		var tangent:Vector2 = profile[mini(i+1,profile.size()-1)]-profile[maxi(i-1,0)]
		var n := Vector2(tangent.y,-tangent.x).normalized()
		for j in range(STEPS+1):
			var a := TAU*j/STEPS
			var radial := Vector3(cos(a),0,sin(a))
			st.set_normal(radial*n.x + Vector3.UP*n.y)
			st.set_uv(Vector2(float(j)/STEPS,p.y))
			st.add_vertex(radial*p.x+Vector3.UP*p.y)
			if j>0 and i>0:
				var k := i*(STEPS+1)+j
				for vertex in [k-STEPS-2,k-STEPS-1,k,k,k-1,k-STEPS-2]:
					st.add_index(vertex)
	return st.commit()

func _material(m:int) -> ShaderMaterial:
	if m<GLAZE: return super._material(m)
	var tag := "expo_finish_"+str(m)
	if not assets.has(tag):
		var mat := ShaderMaterial.new()
		match m:
			LINEN: mat.shader=WIND
			FIRE: mat.shader=HEAT
			EMBER: mat.shader=CINDERS
			STEAM: mat.shader=HAZE
			_:
				mat.shader=POLISH
				mat.set_shader_parameter("finish",m)
		assets[tag] = mat
	return assets[tag]

func pennant(x:float,y:float,z:float,w:float,h:float,d:float,color:String,finish:=FABRIC,r:=Vector3.ZERO) -> void:
	if not assets.has("expo_flag"):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var a:=Vector3(-.5,.5,-.5)
		var b:=Vector3(.5,.5,-.5)
		var c:=Vector3(0,-.5,-.5)
		_polygon(st,a,b,c)
		_polygon(st,a+Vector3.BACK,b+Vector3.BACK,c+Vector3.BACK)
		for pair in [[a,b],[b,c],[c,a]]:
			_quad(st,pair[0],pair[1],pair[1]+Vector3.BACK,pair[0]+Vector3.BACK)
		assets["expo_flag"]=st.commit()
	_put("expo_flag",finish,Vector3(x,y,z),Vector3(w,h,d),color,r)

func valance(x:float,y:float,z:float,w:float,h:float,d:float,color:String,r:=Vector3.ZERO) -> void:
	# A draped panel with a curved cut hem. UV follows the cloth folds.
	if not assets.has("expo_valance"):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var cols:=20
		var rows:=5
		for j in range(rows+1):
			var v:=float(j)/rows
			for i in range(cols+1):
				var u:=float(i)/cols
				var edge:=pow(absf(u*2.-1.),2.8)
				var fold:=cos(u*TAU)*(.31+.17*v)+cos(u*TAU*2.)*.11
				st.set_uv(Vector2(u,v))
				st.add_vertex(Vector3(u-.5,.5-v*(1.-.237*edge),-fold*(.6+.4*v)+.23*v))
				if i>0 and j>0:
					var k:=j*(cols+1)+i
					for pt in [k-cols-2,k-cols-1,k,k,k-1,k-cols-2]: st.add_index(pt)
		st.generate_normals()
		assets["expo_valance"]=st.commit()
	_put("expo_valance",SWAG,Vector3(x,y,z),Vector3(w,h,d),color,r)

func linen(x:float,y:float,z:float,w:float,h:float,color:String,cut:int,design:int,r:=Vector3.ZERO) -> void:
	var kind:="expo_linen_"+str(cut)+"_"
	if not assets.has(kind): assets[kind]=_linen_mesh(cut)
	_put(kind,LINEN,Vector3(x,y,z),Vector3(w,h,h),color+("%02x"%design),r)

func _linen_mesh(cut:int) -> ArrayMesh:
	# Separate legs and sleeves. The top edge is pinned to the line, with
	# a lower neckline and shoulder seams on each shirt.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const COLS:=16
	const ROWS:=12
	for j in range(ROWS+1):
		var v:=float(j)/ROWS
		for i in range(COLS+1):
			var u:=float(i)/COLS
			var dx:=u-.5
			var dy:=v
			if cut==1:
				dy+=maxf(0.,absf(dx)-.25)*.461*(1.-v)
				dy+=maxf(0.,1.-absf(dx)*7.)*.132*(1.-v)
			if cut==2:
				dx*=1.+.121*v
			if cut==3:
				dx*=.596+.457*smoothstep(.69,.89,v)
				dx+=.219*smoothstep(.61,.87,v)
			var crease:=.041*sin((u*3.+.24)*TAU+v*.763)*(.46+.53*v)
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3(dx,-dy,crease))
			if i>0 and j>0:
				if cut==1 and (i<=3 or i>13) and j>5: continue
				if cut==2 and i in [8,9] and j>4: continue
				var k:=j*(COLS+1)+i
				for pt in [k-COLS-2,k-COLS-1,k,k,k-1,k-COLS-2]:st.add_index(pt)
	st.generate_normals()
	return st.commit()

func steam(x:float,y:float,z:float,w:float,h:float) -> void:
	if not assets.has("expo_wisp"):
		var ribbon:=QuadMesh.new()
		ribbon.size=Vector2.ONE
		ribbon.subdivide_depth=11
		ribbon.subdivide_width=4
		assets["expo_wisp"]=ribbon
	_put("expo_wisp",STEAM,Vector3(x,y+h*.44,z-h*.22),Vector3(w,h,w),"ffeecf",Vector3(-29.,0,0))

func flush() -> void:
	var first:=parent.get_child_count()
	super.flush()
	for i in range(first,parent.get_child_count()):
		var mesh:=parent.get_child(i) as MultiMeshInstance3D
		if not mesh: continue
		var finish:=mesh.material_override as ShaderMaterial
		if finish and finish.shader in [HAZE,CINDERS,HEAT]:
			mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF




