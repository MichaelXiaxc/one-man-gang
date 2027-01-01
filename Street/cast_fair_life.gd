extends RefCounted
## Articulation for the night fair. The caller owns time, trajectories
## and visibility. Re-evaluating a frame yields the same local transforms.
const Fair = preload("res://cast_fair.gd")
const CACHE = &"_fair_rig"
var _meshes:Dictionary = {}
var _skin:Material
var _ink:ShaderMaterial

func _rig(root:Node3D,kind:String) -> Dictionary:
	if root.has_meta(CACHE):
		var existing:Dictionary=root.get_meta(CACHE)
		if existing.body.material_override:_skin=existing.body.material_override
		return existing
	var model:=root.get_node("Model") as MeshInstance3D
	if model.material_override: _skin=model.material_override
	var rig:={"body":model}
	for section in Fair.PARTS[kind]:
		var key:String=kind+"."+section
		if not _meshes.has(key):
			var clay:=Fair.Clay.new()
			Fair.part(clay,kind,section)
			_meshes[key]=clay.bake()
		if section=="body":
			model.mesh=_meshes[key]
			continue
		var piece:=MeshInstance3D.new()
		piece.name=section
		piece.mesh=_meshes[key]
		piece.material_override=model.material_override
		model.add_child(piece)
		rig[section]=piece
	root.set_meta(CACHE,rig)
	return rig

static func _turn(pivot:Vector3,angles:Vector3,offset:=Vector3.ZERO) -> Transform3D:
	var t:=Basis.from_euler(angles)
	return Transform3D(t,pivot-t*pivot+offset)


static func _about(pivot:Vector3,t:Basis) -> Transform3D:
	return Transform3D(t,pivot-t*pivot)

## The mantle is rigid. The paired lateral fins sweep in opposite local
## directions, with a second, lagging pulse down the two long arms.
func glow_squid(root:Node3D,tick:float,pace:=0.,look:=0.) -> void:
	var a:=_rig(root,"glow_squid")
	var swim:=clampf(pace,0.,1.)
	var t:=tick*.178
	var pulse:=sin(t)
	var bob:=.032+.019*swim+.031*sin(t*.5)*swim
	var pose:=Vector3(-.086*swim+.041*pulse,clampf(look,-.91,.91),.039*cos(t*.741))
	a.body.transform=_turn(Fair.SQUID,pose,Vector3.UP*bob)
	for key in ["fin_l","fin_r"]:
		var s:=-1. if key=="fin_l" else 1.
		var flap:=s*(.31+.328*swim)*cos(t)
		a[key].transform=_turn(Fair.fin(s),Vector3(-.102*pulse,0,flap))
	a.tentacles.transform=_turn(Fair.TIPS,Vector3(.141*sin(t-.842),.073*sin(t*.687),0))
	a.whips.transform=_turn(Fair.TIPS,Vector3(.183*sin(t-1.311),.142*sin(t*.687-.409),0))

## The bail remains in the hands as the lantern swings below it.
func handlamp(root:Node3D,tick:float,sway:=0.) -> void:
	var a:=_rig(root,"handlamp")
	var k:=clampf(sway,-1.,1.)
	var t:=tick*.167
	var swing:=_turn(Fair.BAIL,Vector3(k*.262*sin(t),0,k*.121*cos(t*.874)))
	a.body.transform=swing
	a.grip.transform=swing.affine_inverse()
	a.fringe.transform=_turn(Fair.FRINGE,Vector3(.336*k*sin(t-.658),0,.264*k*cos(.871*t-.517)))

func glider(root:Node3D,bank:=0.,pitch:=0.) -> void:
	var model:=root.get_node("Model") as Node3D
	model.transform=_turn(Fair.PLANE,Vector3(pitch,0,bank))

func _market(root:Node3D,kind:String,travel:float) -> Dictionary:
	var a:=_rig(root,kind)
	var angles:=Vector3(travel/Fair.CART_R,0,0)
	a.wheel_f.transform=_turn(Fair.axle(true),angles)
	a.wheel_b.transform=_turn(Fair.axle(false),angles)
	return a

func brewcart(root:Node3D,travel:float,tick:=0.,steam:=0.) -> void:
	var a:=_market(root,"brewcart",travel)
	for key in ["lid_l","lid_r"]:
		var shift:=.0 if key=="lid_l" else 1.941
		var s:=-1. if key=="lid_l" else 1.
		var up:=clampf(steam,0.,1.)*pow(maxf(0.,sin(tick*.41+shift)),2.)
		a[key].transform=_turn(Fair.SPOUT*Vector3(s,1,1),Vector3(0,0,.116*s*up),Vector3.UP*.039*up)

## The opposite edge of the brim stays planted. Angle is in radians.
func trickhat(root:Node3D,angle:=0.,toward:=Vector2.DOWN) -> void:
	var v:=Vector3(toward.x,0,toward.y).normalized()
	if v.length_squared()<.5:v=Vector3.BACK
	var tilt:=Basis(v.cross(Vector3.UP),angle)
	var pivot:=Vector3.UP*.039-v*Fair.BRIM
	var model:=root.get_node("Model") as Node3D
	model.transform=_about(pivot,tilt)

func pocketwatch(root:Node3D,tick:float,angle:=0.,held:=false) -> void:
	var a:=_rig(root,"pocketwatch")
	var t:=tick*.161
	var pitch:=.581+.131*sin(t) if held else 0.
	var trail:=_turn(Fair.STEM,Vector3(pitch,angle,0))
	a.chain.transform=trail
	var bend:=.683+.166*sin(t-.763) if held else 0.
	a.fob.transform=trail*_turn(Fair.link(.5),Vector3(bend,.138*sin(t*.425),0))
	var normal:=Basis.from_euler(Fair.DIAL).y
	a.hand.transform=_about(Fair.WATCH,Basis(normal,tick*TAU/3600.))

func dragonhead(root:Node3D,tick:float,yaw:=0.,pitch:=0.) -> void:
	var a:=_rig(root,"dragonhead")
	var t:=tick*.158
	var breath:=.031*sin(t*.453)
	var lift:=Vector3(pitch+breath,yaw,.046*sin(t*.703))
	var open:=.066+.239*pow(maxf(0.,sin(t-.794)),2.)
	var face:=_turn(Fair.YOKE,lift)
	var jaw:=face*_turn(Fair.JAW,Vector3(open,0,0))
	a.mask.transform=face
	a.jaw.transform=jaw
	a.beard.transform=jaw*_turn(Fair.CHIN,Vector3(-.671*open+.132*cos(t-.545),0,.162*sin(t*.706-.971)))

func dragontail(root:Node3D,tick:float,yaw:=0.,pitch:=0.) -> void:
	var a:=_rig(root,"dragontail")
	var t:=tick*.143
	var tail:=_turn(Fair.YOKE,Vector3(pitch+.055*sin(t),yaw,.131*sin(t*.62)))
	a.fin.transform=tail
	a.fringe.transform=tail*_turn(Fair.TAIL_TRIM,Vector3(-pitch+.224*sin(t-1.596),0,.29*sin(t*.62-.699)))

## Return the actual world-space attachment after turning the mask or fin.
func dragon_joint(root:Node3D) -> Vector3:
	if root.has_meta(CACHE):
		var a:Dictionary=root.get_meta(CACHE)
		if a.has("mask"):return a.mask.to_global(Fair.BACK_RING)
		if a.has("fin"):return a.fin.to_global(Fair.TAIL_RING)
	return root.to_global(Fair.YOKE)


# Preserve bends around pillars and rings. Long straight spans are divided
# into regular sections. Dense samples on a smooth curve share sections.
const SILK = &"_fair_silk"
static func _sample(points:PackedVector3Array) -> PackedVector3Array:
	var result:=PackedVector3Array()
	if points.is_empty():return result
	result.append(points[0])
	var carry:=0.
	for i in range(1,points.size()):
		var delta:=points[i]-points[i-1]
		var span:=delta.length()
		if span<.0005:continue
		var tangent:=delta/span
		var d:=Fair.SECTION-carry
		while d<span:
			var mark:=points[i-1]+tangent*d
			if result[-1].distance_squared_to(mark)>.004:
				result.append(mark)
			d+=Fair.SECTION
		carry=span-d+Fair.SECTION
		var stop:=i==points.size()-1
		if not stop:
			var next:=points[i+1]-points[i]
			stop=next.length_squared()>.0001 and tangent.dot(next.normalized())<.804
		if stop:
			if result.size()>1 and points[i].distance_squared_to(result[-1])<.004:
				result[result.size()-1]=points[i]
			else:result.append(points[i])
	if result[-1].distance_squared_to(points[-1])>.000001:result.append(points[-1])
	return result

func _fabric(root:Node3D,paint:Material) -> Array:
	if root.has_meta(SILK): return root.get_meta(SILK)
	var loom:=[]
	for i in 6:
		var key:="silk."+str(i)
		if not _meshes.has(key):
			var clay:=Fair.Clay.new()
			Fair.dragon_section(clay,i)
			_meshes[key]=clay.bake()
		var batch:=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=_meshes[key]
		batch.instance_count=16
		batch.visible_instance_count=0
		var holder:=MultiMeshInstance3D.new()
		holder.name="Silk"+str(i)
		holder.material_override=paint
		holder.multimesh=batch
		root.add_child(holder)
		loom.append(holder)
	root.set_meta(SILK,loom)
	return loom

## Give the ordered world-space points from head to tail, including all
## corner knots. An empty path hides the cloth. Render the head first, or
## supply the cast paint in the last argument when drawing standalone.
func dragon(root:Node3D,points:PackedVector3Array,tick:float,tension:=0.,paint:Material=null) -> void:
	var path:=_sample(points)
	var pigment:=paint if paint else _skin
	var loom:=_fabric(root,pigment)
	var inverse:=root.global_transform.affine_inverse()
	var slack:=1.-clampf(tension,0.,1.)
	var n:=maxi(0,path.size()-1)
	var used:=[0,0,0,0,0,0]
	for j in 6:
		var holder:=loom[j] as MultiMeshInstance3D
		if holder.material_override!=pigment:holder.material_override=pigment
		if holder.multimesh.instance_count<n:
			holder.multimesh.instance_count=ceili(n/8.)*8
	# A bend can split a section. Use the total arc length for its
	# embroidery and motion so adding a corner never rephases the tail.
	var arc:=PackedFloat32Array([0.])
	for i in n:
		arc.append(arc[i]+path[i+1].distance_to(path[i])/Fair.SECTION)
	for i in range(1,n):
		path[i].y+=(.038+.033*sin(.681*arc[i]-.092*tick))*slack
	var prior:=Vector3.RIGHT
	for i in n:
		var delta:=path[i+1]-path[i]
		var length:=delta.length()
		if length<.002:continue
		var z:=delta/length
		var x:=Vector3.UP.cross(z)
		if x.length_squared()<.001:
			x=prior.slide(z)
			if x.length_squared()<.001:x=Vector3.RIGHT.slide(z)
		x=x.normalized()
		prior=x
		var twist:=slack*.134*sin(.847*arc[i]-.106*tick)
		var t:=Basis(x,z.cross(x),z)*Basis(Vector3.BACK,twist)
		t.z*=length/Fair.SECTION
		var pose:=Transform3D(t,path[i].lerp(path[i+1],.5))
		var j:=floori((arc[i]+arc[i+1])*.5)%6
		var batch:MultiMesh=loom[j].multimesh
		batch.set_instance_transform(used[j],inverse*pose)
		used[j]+=1
	for j in 6:loom[j].multimesh.visible_instance_count=used[j]


static func _segment(a:Vector3,b:Vector3,start:Vector3,end:Vector3) -> Transform3D:
	var rotation:=Basis(Quaternion((b-a).normalized(),(end-start).normalized()))
	return Transform3D(rotation,start-rotation*a)

# Two rigid segments meet at a solved knee or hock. The hoof has its own
# transform so a planted foot does not tilt when the shoulder moves.
static func _leg(a:Dictionary,id:String,body:Transform3D,phase:float,pace:float,probe:float,jump:float) -> void:
	var fore:=id.begins_with("f")
	var test:=probe if id=="fl" else 0.
	var up:=maxf(0.,-sin(TAU*phase))*pace
	var step:=.129*(1.-4.*phase) if phase<.5 else .129*cos(TAU*phase)
	var shift:=Vector3(0,.111*up+.135*test+.117*jump,
		step*pace+.164*test+(.129 if fore else -.092)*jump)
	var shoulder:=Fair.shoulder(id)
	var knee:=Fair.knee(id)
	var hoof:=Fair.hoof(id)
	var hip:=body*shoulder
	var foot:=hoof+shift
	var upper:=shoulder.distance_to(knee)
	var lower:=knee.distance_to(hoof)
	var axis:=(foot-hip).normalized()
	var reach:=clampf(foot.distance_to(hip),.051,upper+lower-.0001)
	var along:=(upper*upper-lower*lower+reach*reach)/(2.*reach)
	var amount:=sqrt(maxf(.0,upper*upper-along*along))
	var perpendicular:=Vector3.BACK.slide(axis).normalized()*(1. if fore else -1.)
	var joint:=hip+axis*along+perpendicular*amount
	var neutral:=body.affine_inverse()
	a[id].transform=neutral*_segment(shoulder,knee,hip,joint)
	a["shin_"+id].transform=neutral*_segment(knee,hoof,joint,foot)
	a["pad_"+id].transform=neutral*_turn(hoof,Vector3(-.31*up-.286*jump+.187*test,0,0),shift)

## Pace, probing and tucked jump are independent 0..1 controls. Look is a
## local yaw in radians. Travel in metres locks the gait to the terrain.
func kidgoat(root:Node3D,tick:float,pace:=0.,probe:=0.,look:=0.,jump:=0.,travel:=-1.) -> void:
	var a:=_rig(root,"kidgoat")
	var walk:=clampf(pace,0.,1.)
	var test:=clampf(probe,0.,1.)
	var leap:=clampf(jump,0.,1.)
	var u:=fposmod(travel/.516 if travel>=0. else tick/21.,1.)
	var t:=u*TAU
	var step:=sin(t)
	var bounce:=walk*(.017*absf(step)-.022)
	var lean:=.051*test+.022*cos(t*2.)*walk-.104*leap
	var pose:=Vector3(lean,0,.043*step*walk-.043*test)
	var shift:=Vector3(.018*test,bounce-.008*test,-.026*test)
	var body:=_turn(Fair.CHEST,pose,shift)
	a.body.transform=body
	var sniff:=smoothstep(.458,1.,sin(tick*.074))*(1.-walk)
	var pitch:=.247*sniff+.218*test-.123*leap+.063*walk*sin(t*2.-.591)
	a.head.transform=_turn(Fair.NECK,Vector3(pitch,clampf(look,-.863,.863),-.107*test+.068*sniff))
	a.tail.transform=_turn(Fair.TUFT,Vector3(.162*sin(tick*.24),.517*sin(tick*.317),0))
	var bell:=Vector3(.319*walk*cos(t-.261)+.161*test,.0,.173*sin(tick*.131))
	a.bell.transform=_turn(Fair.BELL,bell)
	for j in 4:
		var phase:=fposmod(u+float([0.,.5,.57,.07][j]),1.)
		_leg(a,["fl","fr","bl","br"][j],body,phase,walk*(1.-leap),test,leap)

func greencart(root:Node3D,travel:float,tick:=0.,rattle:=0.) -> void:
	var a:=_market(root,"greencart",travel)
	var shake:=clampf(rattle,0.,1.)
	var angles:=Vector3(.053*sin(tick*.266),0,.043*cos(tick*.317))*shake
	a.greens.transform=_turn(Vector3(0,.791,0),angles,Vector3.UP*.024*shake*absf(sin(tick*.327)))

func inkroller(root:Node3D,travel:float) -> void:
	var a:=_rig(root,"inkroller")
	a.roll.transform=_turn(Fair.ROLLER,Vector3(travel/Fair.ROLLER_R,0,0))


# Clip only the ink, preserving the cast material and the scale of the
# illustration. The paper and two turned-wood reels remain opaque.
func _printing_plate(material:Material) -> ShaderMaterial:
	if _ink:return _ink
	var base:=material as ShaderMaterial
	if not base or not base.shader:return null
	var source:=base.shader.code
	var entry:="void fragment() {"
	if not source.contains(entry) or source.contains("void vertex()"):return null
	var replace:="""
instance uniform vec2 printed_area = vec2(-1.0,1.0);
varying float paper_x;
void vertex() { paper_x=VERTEX.x; }
void fragment() {
	if (paper_x<printed_area.x || paper_x>printed_area.y) discard;
"""
	_ink=base.duplicate() as ShaderMaterial
	var shader:=Shader.new()
	shader.code=source.replace(entry,replace)
	_ink.shader=shader
	return _ink

## Both inputs are absolute fractions. Roll the ends in independently
## of how far a single impression has progressed across the paper.
func woodprint(root:Node3D,printed:=1.,opened:=1.) -> void:
	var a:=_rig(root,"woodprint")
	var width:=lerpf(.312,1.,clampf(opened,0.,1.))
	var half:=Fair.PAPER_HALF*width
	var high:=minf(half,lerpf(-Fair.PAPER_HALF,Fair.PAPER_HALF,clampf(printed,0.,1.)))
	var sheet:=Transform3D(Basis.IDENTITY.scaled(Vector3(width,1,1)),Vector3.ZERO)
	var neutral:=sheet.affine_inverse()
	a.body.transform=sheet
	a.ink.transform=neutral
	var plate:=_printing_plate(a.body.material_override)
	if plate:
		a.ink.material_override=plate
		a.ink.set_instance_shader_parameter(&"printed_area",Vector2(-half,high))
		a.ink.visible=high> -half
	else:a.ink.visible=width>.999 and printed>.999
	for key in ["reel_l","reel_r"]:
		var center:=Fair.reel(key=="reel_l")
		var shift:=center.x*(width-1.)
		var rotation:=Vector3(0,0,-shift/Fair.ROLL_R)
		a[key].transform=neutral*_turn(center,rotation,Vector3.RIGHT*shift)

func cakefloat(root:Node3D,travel:float,steer:=0.) -> void:
	var a:=_rig(root,"cakefloat")
	var angles:=Vector3(travel/Fair.TYRE,0,0)
	a.wheel_f.transform=_turn(Fair.wheel(true),angles)
	a.wheel_b.transform=_turn(Fair.wheel(false),angles)
	var axis:=Basis(Vector3.RIGHT,Fair.HELM_TILT).y
	a.helm.transform=_about(Fair.HELM,Basis(axis,clampf(steer,-1.,1.)*.618))

## Optional after the regular driver pass. Pivot, weight shift and gaze
## are inherited. Only the seat location and two grips are replaced.
func driver(root:Node3D,b,steer:=0.) -> void:
	b.position=root.transform*Fair.DRIVER
	b.pivot.rotation.y=root.rotation.y
	if b.index==2:
		# Lift the long lower jaw clear of the rim during braking.
		var dip:=smoothstep(.159,.339,b.trunk.rotation.x)
		b.mask.rotation.x-=.058+.221*dip
		b.mask.position.y+=.039+.054*dip
		b.mask.position.z-=.026+.082*dip
	var wheel:=Basis(Vector3.RIGHT,Fair.HELM_TILT)*Basis(Vector3.UP,clampf(steer,-1.,1.)*.261)
	for i in 2:
		var point:=Fair.HELM+wheel.x*(.177*(2.*i-1.))
		var arm=b.arms[i]
		var d:Vector3=b.trunk.to_local(root.to_global(point))-arm.position
		if d.length_squared()>.0001: arm.quaternion=Quaternion(PALM.normalized(),d.normalized())

static func _cherry(origin:Vector3,shift:Vector2) -> Transform3D:
	var d:=shift.limit_length(1.)
	return _turn(origin,Vector3(.467*d.y,0,-.467*d.x),Vector3(d.x,0,d.y)*.094)

## Lean and cherry shift are unit vectors in the cake's local XZ plane.
func tallcake(root:Node3D,lean:=Vector2.ZERO,shown:=true,cherry_shift:=Vector2.ZERO) -> void:
	var a:=_rig(root,"tallcake")
	var v:=lean.limit_length(1.)
	var d:=Vector3(v.x,0,v.y)
	var turn:=Vector3(v.y,0,-v.x)*.172
	var lift:=d*.061+Vector3.UP*(.047*v.length())
	var top:=_turn(Fair.TIER,turn,lift)
	a.top.transform=top
	a.cherry.transform=top*_cherry(Fair.TIER+Fair.BERRY,cherry_shift)
	a.top.visible=shown
	a.cherry.visible=shown

func caketop(root:Node3D,cherry_shift:=Vector2.ZERO) -> void:
	var a:=_rig(root,"caketop")
	a.cherry.transform=_cherry(Fair.BERRY,cherry_shift)

## Wings and bloom are separate fractions, 0 furled and 1 fully open.
## The knot and bowl stay fixed for the scene's rope and water contact.
func moonlotus(root:Node3D,tick:float,wings:=0.,bloom:=1.) -> void:
	var a:=_rig(root,"moonlotus")
	var opening:=smoothstep(0.,1.,wings)
	for key in ["wing_l","wing_r"]:
		var s:=-1. if key=="wing_l" else 1.
		var beat:=.139+.091*sin(tick*.169)
		var t:=Basis(Vector3.BACK,beat*opening*s)*Fair.fold(s,1.-opening)
		var inner:=_about(Fair.hinge(s),t*Fair.fold(s,1.).inverse())
		var angle:=-s*Fair.FAN_BEND*smoothstep(.154,.935,wings)
		var crease:=Basis(Fair.fold(s,1.).z,angle)
		a[key].transform=inner
		a["tip_l" if s<0. else "tip_r"].transform=inner*_about(Fair.crease(s),crease)
	for i in 16:
		var u:=Fair.petal_angle(i)
		var spread:=smoothstep(.16,1.,bloom) if i>=8 else smoothstep(0.,.87,bloom)
		var roll:=(-.143 if i>=8 else -.548)*(1.-spread)
		var axis:=Basis(Vector3.UP,u).x
		a["petal"+str(i)].transform=_about(Fair.bud(i),Basis(axis,roll))

const PALM = Vector3(0,-.467,.019)


# Distances to the carrier and grip positions on handles or rounded rims.
const HANDS = {
	"glow_squid": [Vector2(.788,.437),Vector3(.231,.255,-.218)],
	"handlamp": [Vector2(.591,.193),Vector3(.271,.623,0.)],
	"glider": [Vector2(.831,.578),Vector3(.293,.197,-.334)],
	"pocketwatch": [Vector2(.847,.639),Vector3(.227,.112,-.296)],
	"dragonhead": [Vector2(.742,.472),Vector3(.208,.269,-.171)],
	"dragontail": [Vector2(.722,.465),Vector3.ZERO],
	"dragonroll": [Vector2(.741,.431),Vector3(.356,.302,.351)],
	"kidgoat": [Vector2(.708,.269),Vector3.ZERO],
	"cabbage": [Vector2(.719,.422),Vector3(.326,.273,.318)],
	"inkroller": [Vector2(.903,.296),Vector3(.29,.479,-.448)],
	"woodprint": [Vector2(.812,.593),Vector3(.307,.144,-.333)],
	"tallcake": [Vector2(.822,.516),Vector3(.471,.099,.471)],
	"caketop": [Vector2(.721,.442),Vector3(.319,.236,.31)],
	"cakebase": [Vector2(.796,.472),Vector3(.439,.229,.422)],
	"moonlotus": [Vector2(.881,.498),Vector3(.414,.161,.414)]
}
## Call after the regular carry / catch pass. Character nodes are siblings
## of the props, as in scene.gd. Items on deck or in midair are untouched.
func carry(f,burglars:Array,props:Dictionary) -> void:
	if f.level<41 or f.level>48:return
	for a in f.actors:
		var k:String=a.hand
		if k.is_empty() or not f.items.has(k) or not props.has(k): continue
		var item=f.items[k]
		if item.owner!=a.id or item.air>0 or not HANDS.has(item.kind): continue
		if a.caught or a.escaped or a.ride or a.fallen>0 or a.strike>0 or a.vault>0.: continue
		var weight:=1.-smoothstep(.001,.785,maxf(a.tension,.77 if a.aiming else 0.))
		if a.give.length_squared()>.0001:
			weight*=smoothstep(5.,18.,float(f.tick-a.received))
		if weight>.0001:
			_hold(burglars[a.id],a,props[k],item.kind,weight)

static func _hold(b,a,node:Node3D,kind:String,weight:float) -> void:
	var front:=Vector3(a.dir.x,0,a.dir.y).normalized()
	var right:=Vector3(front.z,0,-front.x)
	var offset:Vector2=HANDS[kind][0]
	var radii:Vector3=HANDS[kind][1]
	var bulky:=kind not in ["glider","pocketwatch","woodprint","inkroller"]
	var tall:=kind in ["dragonhead","dragontail","kidgoat","tallcake","moonlotus"]
	var drive:=clampf(a.pace,0.,1.36)
	# Counterbalance the load at the hip, with extra clearance for the
	# shark's teeth, the pigeon's beak and the panda's bamboo stalk.
	var counter:=.208+.136*drive if bulky else .053+.109*drive
	if b.index in [2,3,5]: counter+=.049
	var brake:=clampf(b.trunk.rotation.x-.065-.136*drive,0.,.133) if a.rest>0 else 0.
	b.trunk.rotation.x-=(counter+.923*brake)*weight
	b.mask.rotation.x+=((.119 if bulky else -.071)-2.*brake)*weight
	b.mask.position.y+=(.069 if b.index==2 else .018)*weight
	b.mask.position.z-=(.119 if bulky else .032)*weight
	if b.index==2:
		b.mask.position.z-=.052*weight
		b.mask.rotation.x-=.125*(1.-maxf(front.z,0.))*weight
	if b.index==5: b.mask.rotation.y+=(.273 if bulky else .115)*weight
	if tall: b.mask.position.z-=.051*weight
	if kind=="dragonhead": b.mask.position.z-=.026*weight
	if kind=="moonlotus" and b.index==5:
		b.mask.rotation.y+=.264*weight
		b.mask.position.y+=.037*weight
	for arm in b.arms:
		arm.position.z+=(.131 if bulky else .074)*weight
		if tall:arm.position.z+=.036*weight
		if kind in ["tallcake","moonlotus","glider"]:arm.position.y-=.042*weight
	if not bulky: offset.y-=.039 if b.index==2 else .013
	var yaw:=atan2(front.x,front.z)
	if kind=="kidgoat":yaw+=PI*.5
	if kind=="dragontail":yaw+=PI
	node.rotation.y=lerp_angle(node.rotation.y,yaw,weight)
	if bulky:node.basis=Basis(right,(.161 if tall else .091)*weight)*node.basis
	var bounce:=.031*cos(a.step*9.)*clampf(a.pace,0.,1.)
	var target:Vector3=b.position+front*offset.x+Vector3.UP*(offset.y+bounce)
	node.position=node.position.lerp(target,weight)
	for i in 2:
		if i==0 and a.holding>=0: continue
		var side:=2.*i-1.
		var grip:Vector3
		if kind=="kidgoat":
			grip=Vector3(.193,.48,.223*side)
		elif kind=="dragontail":
			grip=Vector3(-.21*side,.269,.171)
		elif kind in ["handlamp","dragonhead","glider","pocketwatch","inkroller","woodprint","glow_squid"]:
			grip=Vector3(radii.x*side,radii.y,radii.z)
		else:
			var near:Vector3=b.position+front*.441+right*side*.266
			var q:Vector3=node.transform.affine_inverse()*near
			var x:=absf(q.x/radii.x)
			var z:=absf(q.z/radii.z)
			var inv:=1./maxf(.01,sqrt(x*x+z*z))
			grip=Vector3(q.x*inv,radii.y,q.z*inv)
		var arm=b.arms[i]
		var direction:Vector3=b.trunk.to_local(node.to_global(grip))-arm.position
		if direction.length_squared()>.0001:
			var pose:=Quaternion(PALM.normalized(),direction.normalized())
			arm.quaternion=arm.quaternion.slerp(pose,weight)
