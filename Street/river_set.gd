extends "res://expo_set.gd"
## Reusable scenery details. All the moving effects are sampled from the
## same stage clock as the characters so a rewind retraces them exactly.
const PARTICLES=preload("res://river_motes.gdshader")
const BUBBLE:=0
const PETAL:=1
const SNOW:=2
const SPRAY:=3
const DUST:=4
const IVORY:="ffefd2"
const CLAY:="bc5e42"
const MOSS:="477747"
const LEAF:="6b9e51"
const FERN:="28604c"
const TIMBER:="704030"
const MAPLE:="c98742"
const HONEY:="f0b956"
const CLOUD:="f5f6ee"
const TEAL:="107e81"
const ROSE:="e64459"
const SCARLET:="d13c32"

func motes(g:Geo,kind:int,center:Vector3,area:Vector3,count:int,small:float,large:float,rise:=1.) -> void:
	var node:=MultiMeshInstance3D.new()
	node.name="Motes"
	var dots:=MultiMesh.new()
	var quad:=QuadMesh.new()
	quad.size=Vector2.ONE
	dots.transform_format=MultiMesh.TRANSFORM_3D
	dots.mesh=quad
	dots.use_custom_data=true
	dots.instance_count=count
	for i in count:
		var p:=Vector3(rng.randf()-.5,rng.randf()-.5,rng.randf()-.5)*area+center
		dots.set_instance_transform(i,Transform3D(Basis.IDENTITY,g.offset+g.frame*p))
		dots.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf_range(small,large)))
	var mat:=ShaderMaterial.new()
	mat.shader=PARTICLES
	mat.set_shader_parameter("kind",kind)
	mat.set_shader_parameter("rise",rise)
	_materials.append(mat)
	node.multimesh=dots
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin=rise+1.4
	g.parent.add_child(node)

func leaf(g:Geo,x:float,y:float,z:float,w:float,h:float,d:float,c:String,r:=Vector3.ZERO,m:=0) -> void:
	# A folded double-sided leaf. Uses the same mesh for petals and feathers.
	if not g.assets.has("river_leaf"):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var contour:=[Vector3(.0,-.5,.01),Vector3(.418,-.266,.08),Vector3(.495,.046,.12),
			Vector3(.34,.302,.23),Vector3(0,.5,.34),Vector3(-.34,.302,.23),
			Vector3(-.495,.046,.12),Vector3(-.418,-.266,.08)]
		for i in contour.size():
			var a:Vector3=contour[i]
			var b:Vector3=contour[(i+1)%contour.size()]
			g._polygon(st,Vector3(0,0,.44),a,b)
			g._polygon(st,Vector3(0,0,-.46),a,b)
		g.assets["river_leaf"]=st.commit()
	g._put("river_leaf",m,Vector3(x,y,z),Vector3(w,h,d),c,r)

func blossom(g:Geo,x:float,y:float,z:float,diameter:float,c:String,core:String,r:=FACE,count:=5) -> void:
	g.push(x,y,z,r,Vector3.ONE*diameter)
	for k in count:
		var a:=TAU*k/count
		leaf(g,sin(a)*.262,cos(a)*.262,0,.455,.543,.237,c,Vector3(0,0,-rad_to_deg(a)),S)
	g.orb(0,0,.14,.311,.307,.193,core,S)
	g.pop()

func sprig(g:Geo,x:float,y:float,z:float,radius:float,c1:String,c2:String,count:=7) -> void:
	g.push(x,y,z)
	for i in count:
		var t:=TAU*i/count
		var length:=rng.randf_range(.769,1.19)*radius
		var tilt:=rng.randf_range(16.,63.)
		g.push(0,0,0,Vector3(tilt,rad_to_deg(t),0))
		leaf(g,0,.414*length,0,.47*length,length,.24*length,c1 if i%2==0 else c2)
		g.pop()
	g.pop()

func pot(g:Geo,x:float,y:float,z:float,diameter:float,h:float,c:String,lip:String) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3(diameter,h,diameter))
	g.turned("planter",[[0.,0.],[.31,0.],[.34,.08],[.397,.46],[.46,.775],[.48,.995],[.394,1.],[.344,.69],[0.,.655]],Vector3.ZERO,Vector3.ONE,c,S)
	g.tube(0,.75,0,.79,.12,.79,"44352b")
	g.hoop(0,.935,0,1.,.119,1.,lip,S)
	g.hoop(0,.103,0,.717,.083,.717,lip,S)
	g.pop()

func flowerbox(g:Geo,x:float,y:float,z:float,w:float,d:float,c:String,petals:Array,full:=false) -> void:
	g.push(x,y,z)
	g.soft(0,.18,0,w*.93,.31,d*.918,c)
	g.soft(0,.328,0,w,.091,d,c,S)
	g.box(0,.374,0,w-.11,.044,d-.102,"483739")
	var n:=maxi(2,roundi(w/.38))
	for i in n:
		var u:=(i+.5)*w/n-w*.5
		sprig(g,u,.35,-d*.06,rng.randf_range(.28,.44),FERN,LEAF,5)
		blossom(g,u,rng.randf_range(.456,.636),d*.213,rng.randf_range(.211,.347),petals[i%petals.size()],HONEY,Vector3(-rng.randf_range(32.,67.),0,rng.randf_range(0.,60.)))
		if full:
			blossom(g,u-.12,.598,-d*.264,.236,petals[(i+1)%petals.size()],IVORY,Vector3(-72.,0,float(i)*58.))
	g.pop()

func striped_awning(g:Geo,x:float,y:float,z:float,w:float,reach:float,bands:int,c1:String,c2:String,angle:=-23.) -> void:
	# The lip and its scallops are separate from the sloping canvas.
	g.push(x,y,z)
	var drop:=tan(deg_to_rad(angle))*reach
	g.rod(Vector3(-w*.504,0,0),Vector3(w*.504,0,0),.077,TIMBER)
	g.rod(Vector3(-w*.504,drop,reach),Vector3(w*.504,drop,reach),.076,TIMBER)
	for s in [-1.,1.]:
		g.rod(Vector3(s*w*.474,-.37+drop,0),Vector3(s*w*.474,drop,reach),.057,BRASS)
	for k in bands:
		var c:=c1 if k%2==0 else c2
		var band:=w/bands
		var u:=(k+.5)*band-w*.5
		g.box(u,drop*.5,reach*.5,band+.001,.066,reach/cos(deg_to_rad(angle)),c,F,Vector3(-angle,0,0))
		g.box(u,drop-.085,reach,band,.19,.073,c,F)
		g.tube(u,drop-.151,reach,band,.075,minf(.38,band),c,F,FRONT)
	g.pop()

func baluster(g:Geo,x:float,y:float,z:float,w:float,h:float,c:String) -> void:
	g.turned("baluster",[[.0,.0],[.46,.0],[.5,.097],[.27,.175],[.319,.328],[.47,.481],[.467,.58],[.269,.69],[.24,.811],[.475,.912],[.484,1.],[.0,1.]],Vector3(x,y,z),Vector3(w,h,w),c)

func crate(g:Geo,x:float,y:float,z:float,w:float,h:float,d:float,c:String,trim:String,r:=Vector3.ZERO) -> void:
	g.push(x,y,z,r)
	g.box(0,h*.12,0,w,h*.234,d,c)
	for s in [-1.,1.]:
		for k in 3:
			g.box(0,h*(.205+k*.311),s*d*.469,w,h*.253,d*.064,c)
			g.box(s*w*.468,h*(.205+k*.311),0,w*.067,h*.253,d*.88,c)
		for side in [-1.,1.]:g.box(s*w*.443,h*.5,side*d*.468,.098,h,.102,trim)
	g.pop()

