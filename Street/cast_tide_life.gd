extends RefCounted
## Optional harbour articulation. Roots remain under the scene's control.
## All poses are direct functions of the current frame, even on rewind.
const Tide = preload("res://cast_tide.gd")
const CACHE = &"_tide_rig"
var _meshes:Dictionary = {}
var _glass:StandardMaterial3D

## The viewing wall is a separate transparent surface. Opaque details,
## including the sailboat and its rigging, keep the normal cast shader.
func shipbottle(root:Node3D) -> void:
	var model:=root.get_node_or_null("Model")
	if model==null or model.has_node("Glass"): return
	if _glass==null:
		_glass=StandardMaterial3D.new()
		_glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		_glass.albedo_color=Color(.407,.889,.983,.152)
		_glass.roughness=.136
		_glass.metallic_specular=.773
		var clay:=Tide.Clay.new()
		Tide.glass(clay)
		_meshes["glass"]=clay.bake()
	var wall:=MeshInstance3D.new()
	wall.name="Glass"
	wall.mesh=_meshes["glass"]
	wall.material_override=_glass
	wall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.add_child(wall)

func _rig(root:Node3D,kind:String) -> Dictionary:
	if root.has_meta(CACHE):
		return root.get_meta(CACHE)
	var model:=root.get_node("Model") as MeshInstance3D
	var rig:={"body":model}
	for section in Tide.PARTS[kind]:
		var key:String=kind+"."+section
		if not _meshes.has(key):
			var clay:=Tide.Clay.new()
			Tide.part(clay,kind,section)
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

## Feed cumulative travel in metres. Both paddles share a single axle.
func duckboat(root:Node3D,travel:float) -> void:
	var a:=_rig(root,"duckboat")
	a.wheel.transform=_turn(Tide.WHEEL,Vector3(travel/Tide.WHEEL_RADIUS,0,0))

## Count is zero through three. Fractional counts raise the newest head
## through the open basket, e.g. 2.5 for the last duck half-way in.
func wicker(root:Node3D,count:float,tick:=0.) -> void:
	var a:=_rig(root,"wicker")
	for i in 3:
		var chick:Node3D=a["chick_"+str(i)]
		var nest:Node3D=a["nest_"+str(i)]
		var fill:=smoothstep(0.,1.,count-i)
		var wave:=tick*.112+i*2.19
		var peep:=sin(wave)
		var p:Vector3=Tide.SLOTS[i]
		var angles:=Vector3(-.083+.084*peep,.256*(i-1)+.179*sin(.712*wave),.09*cos(wave*.56))
		var lift:=.014*peep-.332*(1.-fill)
		chick.transform=_turn(p-Vector3.UP*.113,angles,Vector3.UP*lift)
		chick.visible=fill>.001
		nest.visible=chick.visible
		nest.position.y=-.102*(1.-fill)

## Set pace in [0,1], look in local radians, index from 0 to 2. Passing
## distance in metres also locks the alternate steps to the actual track.
func duckling(root:Node3D,tick:float,pace:=0.,look:=0.,index:=0,travel:=-1.) -> void:
	var a:=_rig(root,"duckling")
	var walk:=clampf(pace,0.,1.)
	var u:=fposmod((travel/.362 if travel>=0. else tick/19.2)+.167*index,1.)
	var phase:=TAU*u
	var t:=tick+index*27.
	var idle:=fposmod(t,153.)
	var dip:=smoothstep(44.,50.,idle)*(1.-smoothstep(51.,59.,idle))*(1.-walk)
	var search:=smoothstep(78.,91.,idle)*(1.-smoothstep(111.,129.,idle))*(1.-walk)
	var lean:=walk*.118*sin(phase)
	var bob:=.017*walk*absf(cos(phase))+.004*sin(t*.116)
	var body:=_turn(Vector3(0,.139,0),Vector3(.138*dip+.036*walk,.076*cos(phase)*walk,lean),Vector3.UP*bob)
	a.body.transform=body
	var yaw:=clampf(look+.542*search*sin(t*.129),-.918,.918)
	var nod:=-.064+.928*dip+.121*walk+.081*sin(phase*2.-.67)*walk-.147*search
	a.head.transform=_turn(Vector3(0,.316,.081),Vector3(nod,yaw,-.671*lean-.195*search))
	# Compute each foot in the root's space. The body can rock side to
	# side while a planted, webbed foot stays square on the deck.
	for side in ["l","r"]:
		var s:=-1. if side=="l" else 1.
		var f:=fposmod(u+(.5 if side=="r" else 0.),1.)
		var swing:=maxf(0.,-sin(f*TAU))*walk
		var z:=.091*(1.-4.*f) if f<.5 else .091*cos(f*TAU)
		var step:=Vector3(0,.057*swing,z*walk)
		var foot:=_turn(Tide.toe(s),Vector3(-.178*swing,0,0),step)
		a["foot_"+side].transform=body.affine_inverse()*foot

# Offset (reach, height) and grip section (X radius, contact height,
# Z radius). The key and magnet use explicit handles instead of a section.
const HANDS = {
	"shipbottle": [Vector2(.782,.407),Vector3(.49,.319,.343)],
	"ballast": [Vector2(.785,.417),Vector3(.372,.312,.372)],
	"postbag": [Vector2(.739,.385),Vector3(.456,.347,.258)],
	"urchin": [Vector2(.761,.384),Vector3(.381,.299,.381)],
	"melon": [Vector2(.741,.444),Vector3(.324,.229,.324)],
	"duckling": [Vector2(.661,.456),Vector3(.202,.231,.217)],
	"wicker": [Vector2(.821,.367),Vector3(.536,.326,.352)],
	"subkey": [Vector2(.582,.58),Vector3.ZERO],
	"horseshoe": [Vector2(.682,.608),Vector3.ZERO],
	"steelpan": [Vector2(.794,.565),Vector3(.43,.133,.43)],
	"moonball": [Vector2(.863,.36),Vector3(.422,.377,.422)],
	"oakbarrel": [Vector2(.857,.336),Vector3(.425,.359,.425)]
}
const PALM = Vector3(0,-.467,.019)

## Call after the regular carry / catch pass. Character nodes are siblings
## of the props, as in scene.gd. Items on deck or in midair are untouched.
func carry(f,burglars:Array,props:Dictionary) -> void:
	if (f.level<29 or f.level>34) and f.level not in [50,53]:return
	if f.level in [29,53] and props.has("loot") and f.items.loot.kind=="shipbottle":
		shipbottle(props.loot)
	for a in f.actors:
		if a.ride and f.level in [30,34] and a.id==f.car.driver:
			_helm(burglars[a.id])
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

# Keep the driver looking over the raised prow even when the tug's braking
# pose tips the torso forward. Wheel grips, seat and passenger stay fixed.
static func _helm(b) -> void:
	var dip:=smoothstep(.159,.339,b.trunk.rotation.x)
	var long:=1. if b.index==2 else .638
	b.mask.rotation.x-=(.046+.224*dip)*long
	b.mask.position.y+=(.026+.05*dip)*long
	b.mask.position.z-=(.018+.083*dip)*long

static func _hold(b,a,node:Node3D,kind:String,weight:float) -> void:
	var front:=Vector3(a.dir.x,0,a.dir.y).normalized()
	var right:=Vector3(front.z,0,-front.x)
	var offset:Vector2=HANDS[kind][0]
	var radii:Vector3=HANDS[kind][1]
	var bulky:=kind in ["shipbottle","postbag","wicker","moonball","ballast","oakbarrel","urchin","duckling"]
	var box:=kind in ["shipbottle","wicker","postbag"]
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
	for arm in b.arms: arm.position.z+=(.13 if bulky else .073)*weight
	if not bulky: offset.y-=.039 if b.index==2 else .013
	var bias:=.149 if kind=="shipbottle" else (.342 if box else 0.)
	var yaw:=atan2(front.x,front.z+bias)
	node.rotation.y=lerp_angle(node.rotation.y,yaw,weight)
	if bulky: node.basis=Basis(right,.102*weight)*node.basis
	var bounce:=.031*cos(a.step*9.)*clampf(a.pace,0.,1.)
	var target:Vector3=b.position+front*offset.x+Vector3.UP*(offset.y+bounce)
	node.position=node.position.lerp(target,weight)
	for i in 2:
		if i==0 and a.holding>=0: continue
		var side:=2.*i-1.
		var grip:Vector3
		if kind=="subkey":
			grip=Vector3(-.381,.211,-.205) if i==0 else Vector3(.313,.19,-.052)
		elif kind=="horseshoe":
			grip=Vector3(.269*side,.132,-.196)
		else:
			var near:Vector3=b.position+front*.441+right*side*(.307 if box else .244)
			var q:Vector3=node.transform.affine_inverse()*near
			var x:=absf(q.x/radii.x)
			var z:=absf(q.z/radii.z)
			var r:=pow(pow(x,5.)+pow(z,5.),.2) if box else sqrt(x*x+z*z)
			var inv:=1./maxf(.01,r)
			grip=Vector3(q.x*inv,radii.y,q.z*inv)
		var arm=b.arms[i]
		var direction:Vector3=b.trunk.to_local(node.to_global(grip))-arm.position
		if direction.length_squared()>.0001:
			var pose:=Quaternion(PALM.normalized(),direction.normalized())
			arm.quaternion=arm.quaternion.slerp(pose,weight)
