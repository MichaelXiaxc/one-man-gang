extends RefCounted
## Optional articulation for cast_river props. Call after placing each root.
## No advancing time, random poses, previous frames or simulation writes.
## Animal roots face local +Z. The scene owns heading and jump trajectory.
const River = preload("res://cast_river.gd")
const PART_CACHE = &"_river_rig"
var _meshes:Dictionary = {}

func _parent(section:String) -> String:
	if section.begins_with("tip_"): return "wing_"+section.right(1)
	if section.begins_with("fan_"): return "tail"
	if section in ["jaw","tongue","eyes"] or section.begins_with("ear_"): return "head"
	if section.begins_with("shin_"): return "leg_"+section.right(2)
	if section.begins_with("paw_"): return "shin_"+section.right(2)
	return "body"

func _mesh(kind:String,section:String) -> ArrayMesh:
	var key:=kind+"."+section
	if not _meshes.has(key):
		var clay:=River.Clay.new()
		River.part(clay,kind,section)
		_meshes[key]=clay.bake()
	return _meshes[key]

func _blink(rig:Dictionary,kind:String,closed:bool) -> void:
	var mesh:=_mesh(kind,"blink" if closed else "eyes")
	if rig.eyes.mesh!=mesh:
		rig.eyes.mesh=mesh

func _rig(root:Node3D,kind:String) -> Dictionary:
	if root.has_meta(PART_CACHE):
		return root.get_meta(PART_CACHE)
	var model:=root.get_node("Model") as MeshInstance3D
	var rig:={"body":model}
	for section in River.PARTS[kind]:
		var mesh:=_mesh(kind,section)
		if section=="body":
			model.mesh=mesh
			continue
		var node:=MeshInstance3D.new()
		node.name=section
		node.mesh=mesh
		node.material_override=model.material_override
		rig[_parent(section)].add_child(node)
		rig[section]=node
	root.set_meta(PART_CACHE,rig)
	return rig

static func _pose(node:Node3D,pivot:Vector3,pitch:float,yaw:=0.,roll:=0.,lift:=0.) -> void:
	var b:=Basis.from_euler(Vector3(pitch,yaw,roll))
	node.transform=Transform3D(b,pivot-b*pivot+Vector3.UP*lift)

## Returns the grip point at the bill in the parent's coordinates. Pass
## normalized dive and bill opening, with a signed bank angle in radians.
func magpie(root:Node3D,tick:float,dive:=0.,open:=0.,bank:=0.,glance:=0.,nod:=0.) -> Vector3:
	var a:=_rig(root,"magpie")
	var tuck:=smoothstep(0.,1.,dive)
	var lean:=clampf(bank,-1.12,1.12)
	var beat:=TAU*tick/18.8+.129*sin(tick*.097)
	var glide_time:=fposmod(tick,186.)
	var glide:=smoothstep(117.,130.,glide_time)*(1.-smoothstep(149.,166.,glide_time))
	var flap:=(1.-.677*tuck)*(1.-.841*glide)
	var pitch:=.449*tuck-.038*sin(beat-.603)*flap
	_pose(a.body,Vector3.ZERO,pitch,0.,lean,.052*cos(beat-.353)*flap)
	_pose(a.head,River.NECK,-.122+.241*tuck-.614*(pitch-.449*tuck)+nod,
		-.111*lean+.037*sin(tick*.041)+glance,-.61*lean)
	_blink(a,"magpie",fposmod(tick+42.,179.)<4. and dive<.471 and open<.135)
	_pose(a.jaw,River.JAW,.034+.704*clampf(open,0.,1.))
	_pose(a.tail,River.RUMP,.117*sin(beat-.872)-.153*tuck,
		.242*lean+.053*sin(beat*.51),-.267*lean)
	for side in ["l","r"]:
		var s:=-1. if side=="l" else 1.
		var phase:=beat+.112*s*lean
		var spread:=.021+.106*tuck+.042*glide+.028*cos(phase-.862)
		_pose(a["fan_"+side],River.RUMP,-.038*tuck,-s*spread)
		var lift:=.062+.651*sin(phase)*flap+.195*tuck
		var sweep:=.055+.076*(1.-cos(phase))+.617*tuck
		_pose(a["wing_"+side],Vector3(.177*s,.104,.033),.073*cos(phase),s*sweep,s*lift)
		# Flex at the wrist lags the shoulder. Primaries fold closer on
		# the return stroke, then fan into the air on the downstroke.
		var curl:=-.113+.337*sin(phase-.89)*flap-.343*tuck
		_pose(a["tip_"+side],Vector3(.566*s,.106,-.021),
			-.118*cos(phase)*flap,s*(.111*cos(phase)+.334*tuck),s*curl)
	return root.transform*a.body.transform*a.head.transform*River.BEAK

## A greyhound has two suspended phases. Front feet gather beneath the
## chest while the hind feet sweep forward, then the whole dog stretches.
## Values in each row are cycle phase, foot height and distance ahead of hip.
const FRONT = [
	[0.,.089,.271],[.222,.089,-.271],[.296,.154,-.374],[.396,.246,-.318],
	[.501,.225,-.077],[.596,.315,.148],[.66,.426,.319],[.789,.421,.616],[.876,.304,.529],
	[.949,.153,.391],[1.,.089,.271]
]
const REAR = [
	[0.,.089,.271],[.222,.089,-.271],[.317,.251,-.53],[.399,.458,-.629],
	[.519,.414,-.506],[.632,.292,-.216],[.748,.293,.103],[.859,.264,.418],
	[.946,.141,.389],[1.,.089,.271]
]
const STRIDE = 2.44144

static func _contact(track:Array,u:float) -> Vector2:
	# Keep constant speed in stance to cancel forward translation. In air
	# only the swing path is eased, keeping heel strike brief and distinct.
	if u<=.222:
		return Vector2(.089,.271-u*STRIDE)
	for i in range(2,track.size()):
		var b:Array=track[i]
		if u<=b[0]:
			var a:Array=track[i-1]
			var from:=Vector2(a[1],a[2])
			var to:=Vector2(b[1],b[2])
			var before:Array=track[i-2]
			var after:Array=track[(i+1)%track.size()] if i<track.size()-1 else track[1]
			var q:float=(u-a[0])/(b[0]-a[0])
			var p0:=Vector2(before[1],before[2])
			var p3:=Vector2(after[1],after[2])
			var v:=from.cubic_interpolate(to,p0,p3,q)
			if i==2 or i==track.size()-1:
				v.y=lerpf(from.y,to.y,q)
			return v
	return Vector2(.089,.271)

static func _leg(rig:Dictionary,key:String,point:Vector3,toe:float,pitch:float) -> void:
	# Analytic sagittal two-link IK. A straight stride reaches the physical
	# limit without stretching the painted socks or detaching the paws.
	var hip:=River.hip(key)
	var knee:=River.knee(key)
	var foot:=River.foot(key)
	var thigh:=knee-hip
	var shin:=foot-knee
	var a:=thigh.length()
	var b:=shin.length()
	var v:Vector3=rig.body.transform.affine_inverse()*point-hip
	var d:=clampf(v.length(),absf(a-b)+.0001,a+b-.0005)
	var sign_side:=1. if key.begins_with("f") else -1.
	var angle:=atan2(-v.z,-v.y)
	var first:=angle+sign_side*acos(clampf((a*a+d*d-b*b)/(2.*a*d),-1.,1.))
	var next:=angle-sign_side*acos(clampf((b*b+d*d-a*a)/(2.*b*d),-1.,1.))
	var thigh_turn:=first-atan2(-thigh.z,-thigh.y)
	var shin_turn:=next-atan2(-shin.z,-shin.y)-thigh_turn
	_pose(rig["leg_"+key],hip,thigh_turn)
	_pose(rig["shin_"+key],knee,shin_turn)
	_pose(rig["paw_"+key],foot,toe-thigh_turn-shin_turn-pitch)

## Run intensity and jump phase are both 0..1. A zero jump means grounded.
## Optional stride is cumulative travel in metres. Omit it to use the clock.
## Look is additional head yaw in radians, positive toward local +X.
func hound(root:Node3D,tick:float,run:=1.,jump:=0.,look:=0.,stride:=-1.) -> void:
	var a:=_rig(root,"hound")
	var speed:=clampf(run,0.,1.)
	var u:=fposmod(stride/STRIDE if stride>=0. else tick/21.6,1.)
	var phase:=TAU*(u-.111)
	var j:=clampf(jump,0.,1.)
	var flying:=smoothstep(0.,.178,j)*(1.-smoothstep(.821,1.,j))
	var wag:=sin(.204*tick)
	var pitch:=lerpf(-.126*cos(phase)*speed,-.239+.524*smoothstep(.122,.909,j),flying)
	var bob:=lerpf(.011*sin(.126*tick),-.019-.118*cos(phase*2.),speed)
	_pose(a.body,Vector3(0,.728,0),pitch,0.,0.,lerpf(bob,.029,flying))
	var neck:=-.071+.153*speed-.693*pitch+.041*sin(.123*tick)
	var glance:=clampf(look,-.976,.976)
	_pose(a.head,River.POLL,neck,glance,.043*wag-(.239-.117*speed)*glance)
	_blink(a,"hound",fposmod(tick+101.,213.)<4. and flying<.01)
	for side in ["l","r"]:
		var s:=-1. if side=="l" else 1.
		var ear:=-.136*speed+.213*sin(phase*2.-.393+s*.325)*speed
		_pose(a["ear_"+side],Vector3(.139*s,1.178,.604),
			ear-.139*flying+.086*wag,0.,s*(.091+.069*wag))
	_pose(a.tongue,River.TONGUE,.127+.224*speed*(1.+sin(phase*2.-1.11)),0.,.092*wag)
	_pose(a.tail,River.STERN,.127+.189*cos(phase-.711)*speed-.151*flying,
		(.353-.238*speed)*wag-.174*glance,.147*sin(.276*tick))
	for key in ["fl","fr","bl","br"]:
		var front:bool=key.begins_with("f")
		var lead:=-1. if key.ends_with("l") else 1.
		var offset:=.039*lead
		var cycle:=fposmod(u-(.5 if front else 0.)-offset,1.)
		var p:=_contact(FRONT if front else REAR,cycle)
		var hip:=River.hip(key)
		var pos:=River.foot(key).lerp(Vector3(hip.x,p.x,hip.z+p.y),speed)
		var tuck:=smoothstep(.113,.26,pos.y)
		var toe:=tuck*clampf(-p.y*1.741+.329,-.37,1.387)
		if flying>0.:
			var crest:=sin(PI*j)
			var y:=.509-.388*smoothstep(.449,.961,j) if front else .153+.374*crest
			var z:=.64-.415*smoothstep(.473,1.,j) if front else -.191-.498*crest
			pos=pos.lerp(Vector3(hip.x,y+lead*.042,hip.z+z+lead*.047),flying)
			toe=lerpf(toe,-.253 if front else 1.36,flying)
		_leg(a,key,pos,toe,pitch)

func luckycat(root:Node3D,tick:float) -> void:
	var a:=_rig(root,"luckycat")
	var wave:=TAU*tick/67.
	_pose(a.paw,River.ELBOW,.23+.369*sin(wave),0.,.101*sin(wave-.877))

func camera_cart(root:Node3D,tick:float) -> void:
	var a:=_rig(root,"camera_cart")
	_pose(a.reel_f,River.reel(true),tick*.054)
	_pose(a.reel_b,River.reel(false),tick*.062)

# Distances from the carrier, followed by section radius and height at the
# glove. The small coin needs converging arms. A tall statue rides lower
# than a tray to keep both pairs of eyes visible in the wide frame.
const HANDS = {
	"goldbutton": [Vector2(.854,.424),Vector3(.49,.303,.457)],
	"silvercoin": [Vector2(.599,.574),Vector3(.279,.174,.271)],
	"luckycat": [Vector2(.752,.348),Vector3(.317,.39,.274)],
	"china_bunny": [Vector2(.719,.381),Vector3(.263,.348,.228)],
	"hose": [Vector2(.782,.298),Vector3.ZERO],
	"pillow": [Vector2(.792,.512),Vector3(.483,.194,.323)],
	"film": [Vector2(.814,.451),Vector3(.521,.291,.358)],
	"silver_plate": [Vector2(.857,.492),Vector3(.621,.254,.441)],
	"linen": [Vector2(.818,.545),Vector3(.514,.194,.339)],
	"ivory": [Vector2(.711,.528),Vector3(.603,.136,.301)],
}
const PALM = Vector3(0,-.467,.019)

## After normal acting and before emitting water from the gun. No changes to
## collision, owner, aim or toss. During a catch the relay takes precedence.
func carry(f,burglars:Array,props:Dictionary) -> void:
	if (f.level<23 or f.level>28) and f.level not in [49,51,52,54]: return
	for a in f.actors:
		var k:String=a.hand
		if k.is_empty() or not f.items.has(k) or not props.has(k): continue
		var item=f.items[k]
		if item.owner!=a.id or item.air>0 or not HANDS.has(item.kind): continue
		if a.caught or a.escaped or a.ride or a.fallen>0 or a.strike>0 or a.vault>0.: continue
		var weight:=1.-smoothstep(.001,.785,maxf(a.tension,.77 if a.aiming else 0.))
		if a.give.length_squared()>.0001:
			weight*=smoothstep(5.,18.,float(f.tick-a.received))
		var b=burglars[a.id]
		if item.kind=="hose":
			# Spraying continues while a throw is being lined up. The hose
			# stays in the hands until the actual release photograph.
			var draw:float=maxf(a.tension,.77+.047*sin(f.tick*.2) if a.aiming else 0.)
			b.pivot.position.y+=.12*draw
			b.trunk.rotation.x+=.4*draw
			b.trunk.rotation.y-=.31*draw
			b.mask.rotation.x-=.38*draw
			b.mask.rotation.z-=.11*draw
			for arm in b.arms: arm.position.z+=.13*draw
			weight=1.
		if weight>.0001:
			_hold(b,a,props[k],item.kind,weight)

static func _hold(b,a,node:Node3D,kind:String,weight:float) -> void:
	var front:=Vector3(a.dir.x,0,a.dir.y).normalized()
	var right:=Vector3(front.z,0,-front.x)
	var toward:=maxf(front.z,0.)
	var tall:=kind in ["luckycat","china_bunny"]
	var rect:=kind in ["pillow","film","linen","ivory"]
	var offset:Vector2=HANDS[kind][0]
	var size:Vector3=HANDS[kind][1]
	var shift:=0.
	var drive:=clampf(a.pace,0.,1.36)
	var long_muzzle:bool=b.index in [2,3,5]
	var bulky:=tall or kind=="hose"
	var counter:=.218+.136*drive if bulky else .051+.111*drive
	# Absorb a sudden stop through the shoulders before the chin catches
	# up with the load. Leave the small rebound visible in the knees.
	var brake:=clampf(b.trunk.rotation.x-.065-.136*drive,0.,.133) if a.rest>0 else 0.
	counter+=.925*brake
	b.mask.rotation.x-=2.*brake*weight
	if long_muzzle: counter+=.049
	b.trunk.rotation.x-=counter*weight
	b.mask.rotation.x+=(.129 if bulky else -.072)*weight
	b.mask.position.y+=(.069 if b.index==2 else .018)*weight
	b.mask.position.z-=(.109 if bulky else .032)*weight
	if b.index==2:
		b.mask.position.z-=.052*weight
		b.mask.rotation.x-=.125*(1.-toward)*weight
	if b.index==5: b.mask.rotation.y+=(.273 if bulky else .115)*weight
	var reach_out:=.134 if bulky or kind=="ivory" else .072
	for arm in b.arms: arm.position.z+=reach_out*weight
	if not bulky:
		offset.y-=.039 if b.index==2 else .013
	if tall or kind in ["goldbutton","film","ivory","silver_plate"]:
		# Look slightly toward the audience without swinging the far corner
		# into the mask or snapping through a half turn on the back heading.
		var view_yaw:=atan2(front.x,front.z+(.268 if kind=="ivory" else .53))
		node.rotation.y=lerp_angle(node.rotation.y,view_yaw,weight)
	if tall:
		shift=.086*toward
		offset.y+=.067*(1.-toward)
		node.basis=Basis(right,.113*weight)*node.basis
	elif kind=="hose":
		shift=.074
		node.rotation=Vector3(0.,atan2(front.x,front.z),0.)
	elif rect or kind=="silver_plate":
		# Clear the corner that turns toward the coat when a tray rotates.
		var turn:=absf(front.dot(node.basis.x))
		offset.x+=.072*turn
	var bounce:=.033*cos(a.step*9.)*clampf(a.pace,0.,1.)
	var target:Vector3=b.position+front*offset.x+right*shift+Vector3.UP*(offset.y+bounce)
	node.position=node.position.lerp(target,weight)
	for i in 2:
		if i==0 and a.holding>=0: continue
		var side:=2.*i-1.
		var grip:Vector3
		if kind=="hose":
			grip=Vector3(-.098,.419,-.234) if i==0 else Vector3(.076,.369,-.272)
		else:
			# Intersect a ray from the prop centre with an ellipse or a
			# rounded rectangular edge. Hands stay outside the top surface.
			var near:Vector3=b.position+front*.433+right*side*(.226 if tall else .336)
			var delta:Vector3=node.transform.affine_inverse()*near
			var x:=absf(delta.x/size.x)
			var z:=absf(delta.z/size.z)
			var reach:=pow(pow(x,6.)+pow(z,6.),1./6.) if rect else sqrt(x*x+z*z)
			var inv:=1./maxf(.01,reach)
			grip=Vector3(delta.x*inv,size.y,delta.z*inv)
		var arm=b.arms[i]
		var direction:Vector3=b.trunk.to_local(node.to_global(grip))-arm.position
		if direction.length_squared()>.0001:
			var pose:=Quaternion(PALM.normalized(),direction.normalized())
			arm.quaternion=arm.quaternion.slerp(pose,weight)
