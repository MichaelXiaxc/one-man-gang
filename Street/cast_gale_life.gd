extends RefCounted
## Optional rooftop articulation. Roots remain under the scene's control.
## All poses are direct functions of the current frame, even on rewind.
const Gale = preload("res://cast_gale.gd")
const CACHE = &"_gale_rig"
var _meshes:Dictionary = {}
var _glass:StandardMaterial3D

## Transparent glass over the three spiral ribbons.
func orb(root:Node3D) -> void:
	var model:=root.get_node_or_null("Model")
	if model==null or model.has_node("Glass"): return
	if _glass==null:
		_glass=StandardMaterial3D.new()
		_glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		_glass.albedo_color=Color(.407,.889,.983,.152)
		_glass.roughness=.136
		_glass.metallic_specular=.773
		var clay:=Gale.Clay.new()
		clay.oval(Gale.ORB_CENTER,Vector3.ONE*Gale.ORB_RADIUS,Color.WHITE,Vector3.ZERO,1.,28)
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
	for section in Gale.PARTS[kind]:
		var key:String=kind+"."+section
		if not _meshes.has(key):
			var clay:=Gale.Clay.new()
			Gale.part(clay,kind,section)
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

## Scalar poses take absolute inputs. Rewind, scrubbing and camera cuts
## therefore work without resetting an animation clock or a stored velocity.
func piggy(root:Node3D,tick:float,rattle:=0.) -> void:
	var a:=_rig(root,"piggy")
	a.body.visible=true
	if root.has_meta(CHINA):
		var bits:Node3D=root.get_meta(CHINA)
		bits.visible=false
	var k:=clampf(rattle,0.,1.)
	var t:=tick*.628
	var tilt:=.077*k*sin(t)
	var pitch:=.028*k*sin(t*2.-.882)
	# Hop between the brass feet, then let the spring tail catch up.
	var rise:=.251*absf(sin(tilt))+.275*absf(sin(pitch))
	a.body.transform=_turn(Vector3.ZERO,Vector3(pitch,0,tilt),Vector3.UP*rise)
	for s in [-1.,1.]:
		var ear:Node3D=a.ear_l if s<0. else a.ear_r
		var fold:=.255*k*sin(t-1.337+s*.37)
		ear.transform=_turn(Gale.pig_ear(s),Vector3(fold,0,-fold*s*.737))
	a.tail.transform=_turn(Gale.CURL,Vector3(.226*k*cos(t),-.448*k*sin(t-1.544),0))

# Fragments travel from the intact shell to a known resting orientation.
# Calculate the landing height from actual vertices once per unique mesh.
const CHINA = &"_pig_china"
const PIVOTS = [Vector3(0,.388,.206),Vector3(-.187,.386,-.184),
	Vector3(.194,.386,-.176),Vector3(.031,.463,-.451)]
const SPINS = [Vector3(1.785,.632,.296),Vector3(-.461,-1.116,1.63),
	Vector3(.357,1.082,-1.814),Vector3(7.035,.614,4.783)]
const SCATTER = [Vector3(.034,0,.664),Vector3(-.726,0,-.312),
	Vector3(.691,0,-.269),Vector3(.507,0,-.969)]
const LAUNCH = [Vector3(0,16,.357),Vector3(.616,18,.473),
	Vector3(0,17,.409),Vector3(3.55,22,1.291)]

func _china(root:Node3D,model:MeshInstance3D) -> Node3D:
	if root.has_meta(CHINA): return root.get_meta(CHINA)
	var bits:=Node3D.new()
	bits.name="China"
	root.add_child(bits)
	for i in PIVOTS.size():
		var key:="fragment."+str(i)
		if not _meshes.has(key):
			var clay:=Gale.Clay.new()
			Gale.fragment(clay,i)
			var t:=Basis.from_euler(SPINS[i])
			var low:=0.
			for point in clay._v:
				low=minf(low,(t*(point-PIVOTS[i])).y)
			_meshes[key]=clay.bake()
			_meshes[key].set_meta(&"rest_y",.007-low)
		var piece:=MeshInstance3D.new()
		piece.name="Shard"+str(i)
		piece.mesh=_meshes[key]
		piece.material_override=model.material_override
		bits.add_child(piece)
	root.set_meta(CHINA,bits)
	return bits

## Age is in 60 Hz ticks since impact. Supply the world direction of the
## hit. Keep the root at the point of impact until tick 38. The caller
## handles the separate medal. Negative ages restore the unbroken bank.
func pig_break(root:Node3D,age:float,seed_dir:=Vector2.RIGHT) -> void:
	piggy(root,0.)
	var model:=root.get_node("Model") as MeshInstance3D
	var bits:=_china(root,model)
	model.visible=age<=.001
	bits.visible=not model.visible and age<38.
	var basis:=root.global_basis if root.is_inside_tree() else root.basis
	var direction:=basis.inverse()*Vector3(seed_dir.x,0,seed_dir.y)
	var drift:=Vector3(direction.x,0,direction.z).normalized()*.176
	for i in PIVOTS.size():
		var start:Vector3=PIVOTS[i]
		var flight:Vector3=LAUNCH[i]
		var t:=maxf(0.,age-flight.x)
		var u:=clampf(t/flight.y,0.,1.)
		var v:=clampf((t-flight.y)/7.63,0.,1.)
		var w:=clampf((t-flight.y-7.63)/4.78,0.,1.)
		var turn:=u+.037*sin(v*PI)+.012*sin(w*PI)
		var rotation:Vector3=SPINS[i]*turn
		if i==3:
			# The loose spring winds against the rump for four frames.
			rotation.z-=.863*sin(PI*clampf(age/flight.x,0.,1.))
		var d:Vector3=(SCATTER[i]+drift)*(.836*u+.127*v+.037*w)
		var piece:=bits.get_child(i) as MeshInstance3D
		var landing:float=piece.mesh.get_meta(&"rest_y")
		d.y=(landing-start.y)*u+4.*flight.z*u*(1.-u)
		d.y+=(.907 if i==3 else .407)*v*(1.-v)+.101*w*(1.-w)
		piece.transform=_turn(start,rotation,d)
		piece.transparency=smoothstep(31.+i,38.,age)

## Swing and twist are radians about the bronze figure's hanging loop.
func hart(root:Node3D,swing:=0.,twist:=0.,pitch:=0.) -> void:
	var model:=root.get_node("Model") as Node3D
	model.transform=_turn(Gale.HART_EYE,Vector3(pitch,twist,swing))

## The two grips and guide are fixed. Feed paid-out line in metres.
func spool(root:Node3D,travel:float) -> void:
	var a:=_rig(root,"spool")
	a.reel.transform=_turn(Gale.SPOOL_AXIS,Vector3(travel/.218,0,0))

func cicada(root:Node3D,tick:float,wind:=0.) -> void:
	var a:=_rig(root,"cicada")
	var k:=clampf(wind,-1.,1.)
	var t:=tick*.177
	var turn:=.204+.24*sin(t*.493)
	a.body.transform=_turn(Gale.CICADA_LOOP,Vector3(k*.064*cos(t*.733),k*turn,k*.134*cos(t)))
	a.silk.transform=_turn(Gale.TASSEL,Vector3(.191*k*sin(t-.661),.679*k*cos(t*.493-1.153),0))

## Alpha affects only the canopy. The post, grips and wheels stay solid.
func parasol(root:Node3D,alpha:=1.,travel:=0.) -> void:
	var a:=_rig(root,"parasol")
	a.canopy.visible=alpha>.001
	a.canopy.transparency=1.-clampf(alpha,0.,1.)
	var angles:=Vector3(travel/Gale.HUB_RADIUS,0,0)
	a.wheel_f.transform=_turn(Gale.hub(true),angles)
	a.wheel_b.transform=_turn(Gale.hub(false),angles)

## Ice fraction is 1 at full size and 0 for just the flower. The outer
## crystals melt first. The heart and mounting foot never change scale.
func frostbloom(root:Node3D,ice:float) -> void:
	var a:=_rig(root,"frostbloom")
	_shrink(a.outer,smoothstep(.192,1.,ice))
	_shrink(a.inner,smoothstep(0.,.782,ice))

static func _shrink(piece:Node3D,fraction:float) -> void:
	piece.visible=fraction>.014
	var t:=Basis.IDENTITY.scaled(Vector3.ONE*maxf(.014,fraction))
	piece.transform=Transform3D(t,Gale.HEART-t*Gale.HEART)

## The crown can lift out, then be replaced by a royal_crown prop.
## A transfer of 1 puts the matching, full-size crown .44 m above its seat.
func regalia(root:Node3D,shown:=true,transfer:=0.) -> void:
	var a:=_rig(root,"regalia")
	var k:=clampf(transfer,0.,1.)
	a.lid.transform=_turn(Gale.LID_HINGE,Vector3(-.307*smoothstep(0.,.582,k),0,0))
	var t:=Basis.IDENTITY.scaled(Vector3.ONE*(1.+(1./.754-1.)*smoothstep(.337,1.,k)))
	a.crown.visible=shown
	a.crown.transform=Transform3D(t,Gale.CROWN_SEAT-t*Gale.CROWN_SEAT+Vector3.UP*(.44*k))

# Offset (reach, height) and grip section (lateral radius, contact height,
# depth). The reel and folded umbrella use their handles directly.
const HANDS = {
	"orb": [Vector2(.788,.373),Vector3(.39,.314,.39)],
	"rainbrolly": [Vector2(.571,.572),Vector3.ZERO],
	"piggy": [Vector2(.808,.373),Vector3(.352,.32,.381)],
	"medal": [Vector2(.794,.453),Vector3(.376,.266,.355)],
	"hart": [Vector2(.787,.519),Vector3(.318,.142,.402)],
	"spool": [Vector2(.724,.412),Vector3.ZERO],
	"cicada": [Vector2(.792,.535),Vector3(.371,.172,.313)],
	"frostbloom": [Vector2(.733,.551),Vector3(.246,.143,.237)],
	"suitcase": [Vector2(.757,.423),Vector3(.484,.29,.312)],
	"regalia": [Vector2(.814,.421),Vector3(.483,.28,.315)],
	"royal_crown": [Vector2(.734,.432),Vector3(.319,.179,.319)]
}
const PALM = Vector3(0,-.467,.019)

## Call after the regular carry / catch pass. Character nodes are siblings
## of the props, as in scene.gd. Items on deck or in midair are untouched.
func carry(f,burglars:Array,props:Dictionary) -> void:
	if f.level<35 or f.level>40: return
	if f.level==35 and f.items.has("loot") and props.has("loot") and f.items.loot.kind=="orb":
		orb(props.loot)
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
	var bulky:=kind in ["orb","piggy","hart","spool","frostbloom","suitcase","regalia","royal_crown"]
	var box:=kind in ["rainbrolly","hart","spool","suitcase","regalia"]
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
	if kind in ["regalia","hart","frostbloom"]: b.mask.position.z-=.045*weight
	for arm in b.arms:
		arm.position.z+=(.13 if bulky else .073)*weight
		if kind in ["regalia","hart","suitcase"]: arm.position.y-=.047*weight
		if kind in ["hart","frostbloom"]: arm.position.z+=.035*weight
	if not bulky: offset.y-=.039 if b.index==2 else .013
	var bias:=.125 if kind in ["rainbrolly","spool"] else (.055 if box else 0.)
	var yaw:=atan2(front.x,front.z+bias)
	node.rotation.y=lerp_angle(node.rotation.y,yaw,weight)
	if bulky: node.basis=Basis(right,(.183 if kind in ["regalia","hart"] else .102)*weight)*node.basis
	var bounce:=.031*cos(a.step*9.)*clampf(a.pace,0.,1.)
	var target:Vector3=b.position+front*offset.x+Vector3.UP*(offset.y+bounce)
	node.position=node.position.lerp(target,weight)
	for i in 2:
		if i==0 and a.holding>=0: continue
		var side:=2.*i-1.
		var grip:Vector3
		if kind=="rainbrolly":
			grip=Vector3(.291*side,.153,-.062)
		elif kind=="spool":
			grip=Vector3(.401*side,.315,-.033)
		else:
			var near:Vector3=b.position+front*.441+right*side*(.307 if box or kind=="frostbloom" else .244)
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
