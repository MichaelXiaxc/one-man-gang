extends "res://river_set.gd"
const Plan=preload("res://atlas_tide.gd")

## Pointed arms, bird necks and curved fins all use a section travelling
## along a spline. Preserve the frame at inflections to avoid twisted seams.
const EBONY:="141e30"
const GRAPHITE:="273448"
const COBALT:="255582"
const IVY:="236255"
const CHAMPAGNE:="ffdc8c"
const AMBER:="f5ab4a"
const COPPER:="b56b37"
const BRONZE:="825235"
const VERMILION:="d43e2d"
const CORAL:="ff6846"
const APRICOT:="ffbe58"
const COTTON:="fff7dd"
const TURQUOISE:="3ed5ce"
const CELADON:="88d7ae"

func taper(g:Geo,tag:String,controls:PackedVector3Array,root:float,tip:float,c:String,finish:=S,steps:=16) -> void:
	var kind:="tide_spline_"+tag
	if not g.assets.has(kind):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		const SIDES:=10
		var u:=Vector3.ZERO
		for j in range(steps+1):
			var t:=float(j)/steps
			var p:=controls[0].bezier_interpolate(controls[1],controls[2],controls[3],t)
			var tangent:=controls[0].bezier_derivative(controls[1],controls[2],controls[3],t)
			var speed:=maxf(.001,tangent.length())
			tangent=tangent.normalized()
			if j==0:u=Vector3.BACK if absf(tangent.z)<.939 else Vector3.RIGHT
			u=(u-tangent*u.dot(tangent)).normalized()
			var v:=u.cross(tangent).normalized()
			var radius:=lerpf(root,tip,t)
			for k in range(SIDES+1):
				var a:=TAU*k/SIDES
				var radial:=u*cos(a)+v*sin(a)
				st.set_uv(Vector2(float(k)/SIDES,t))
				st.set_normal((radial+tangent*((root-tip)/speed)).normalized())
				st.add_vertex(p+radial*radius)
				if j>0 and k>0:
					var idx:=j*(SIDES+1)+k
					for i in [idx-SIDES-2,idx-SIDES-1,idx,idx,idx-1,idx-SIDES-2]:
						st.add_index(i)
		g.assets[kind]=st.commit()
	g._put(kind,finish,Vector3.ZERO,Vector3.ONE,c,Vector3.ZERO)

func plinth(g:Geo,w:float,d:float,h:float,base:String,top:String,trim:String) -> void:
	g.shade(0,.011,.021,w*1.316+.22,d*1.421+.293,.744)
	g.soft(0,h*.369,0,w,h*.737,d,base,S)
	g.soft(0,h*.691,0,w-.038,h*.178,d-.05,trim,S)
	g.soft(0,h*.844,0,w-.118,h*.326,d-.127,top,S)

func wheel(g:Geo,x:float,y:float,z:float,d:float,c:String,axis:=FRONT,spokes:=6) -> void:
	g.push(x,y,z,axis,Vector3.ONE*d)
	g.hoop(0,0,0,1.,.117,1.,c,S)
	for i in spokes:
		var a:=TAU*i/spokes
		g.box(.255*cos(a),0,.255*sin(a),.39,.081,.06,c,S,Vector3(0,-rad_to_deg(a),0))
	g.tube(0,0,0,.269,.172,.272,c,S)
	g.gem(0,.085,0,.164,.093,.169,STEEL,M)
	g.pop()

func gear(g:Geo,x:float,y:float,z:float,d:float,teeth:int,hue:String,axis:=FRONT) -> void:
	g.push(x,y,z,axis,Vector3.ONE*d)
	g.hoop(0,0,0,.867,.132,.867,hue,S)
	for i in teeth:
		var a:=TAU*i/teeth
		g.box(.439*cos(a),0,.439*sin(a),.122,.114,1.563/teeth,hue,S,Vector3(0,-rad_to_deg(a),0))
	for j in 5:
		var a:=TAU*j/5
		g.box(.226*cos(a),0,.226*sin(a),.336,.103,.075,hue,S,Vector3(0,-rad_to_deg(a),0))
	g.tube(0,0,0,.25,.177,.251,hue,S)
	g.tube(0,.037,0,.143,.21,.143,EBONY,M)
	g.pop()

func portal(g:Geo,x:float,y:float,z:float,d:float,hue:String,glass:String,axis:=Vector3.ZERO) -> void:
	g.push(x,y,z,axis,Vector3.ONE*d)
	g.tube(0,0,0,1.,.178,1.,hue,S,FRONT)
	g.tube(0,0,.097,.827,.161,.827,EBONY,M,FRONT)
	g.orb(0,0,.137,.752,.757,.243,glass,V)
	g.hoop(0,0,.146,.787,.062,.789,CHAMPAGNE,S,FRONT,true)
	for k in 8:
		var a:float=TAU*k/8
		g.gem(.446*cos(a),.446*sin(a),.114,.061,.061,.061,STEEL,M,FRONT)
	g.pop()

func card(g:Geo,shader:Shader,label:String,at:Vector3,rot:Vector3,size:Vector2) -> ShaderMaterial:
	var mesh:=QuadMesh.new()
	mesh.size=size
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	node.name=label
	node.transform=Transform3D(g.frame*Basis.from_euler(rot*PI/180.),g.offset+g.frame*at)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=ShaderMaterial.new()
	mat.shader=shader
	node.material_override=mat
	_materials.append(mat)
	g.parent.add_child(node)
	return mat

func flagline(g:Geo,p:Vector3,q:Vector3,n:int,dip:float,palette:Array) -> void:
	var prev:=p
	for k in n:
		var t:=float(k+1)/n
		var next:=p.lerp(q,t)-Vector3.UP*dip*sin(t*PI)
		g.rod(prev,next,.037,TIMBER)
		var mid:=(prev+next)*.5
		var angle:=rad_to_deg(atan2(next.y-prev.y,next.x-prev.x))
		g.pennant(mid.x,mid.y-.191,mid.z,.382,.423,.041,palette[k%palette.size()],F,Vector3(0,0,angle))
		prev=next

