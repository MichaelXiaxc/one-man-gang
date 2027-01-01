extends RefCounted
## Shared mechanical details. All motion is a function of the stage clock,
## including reverse playback. No particles, timers or gameplay colliders.

const Geo = preload("res://expo_geo.gd")
const M = Geo.METAL
const L = Geo.LAMP
const N = Geo.NEON
const G = Geo.GLASS
const S = Geo.SATIN
const K = Geo.INK
const V = Geo.GLAZE
const C = Geo.CHROME
const A = Geo.MARQUEE
const P = Geo.CHINA
const F = Geo.FABRIC
const E = Geo.ENAMEL
const FRONT := Vector3(90,0,0)
const FACE := Vector3(-52,0,0)
const TOP := Vector3(-90,0,0)
const SIDE := Vector3(0,0,90)
const INK := "10152b"
const NIGHT := "1a2542"
const BONE := "ffedce"
const GOLD := "e9a348"
const MILK := "eaf5f9"
const STEEL := "7b95aa"
const BRASS := "b87037"
const LACQUER := "90242a"
const JADE := "217c72"
const DIGITS := [63,6,91,79,102,109,125,7,127,111]

var stage
var rng := RandomNumberGenerator.new()
var _motions: Array = []
var _materials: Array[ShaderMaterial] = []

func prepare(root:Node3D) -> void:
	stage=root
	rng.seed=481534+67*stage.level

func light(x:float,y:float,z:float,color:String,watts:float,reach:float) -> OmniLight3D:
	return stage._lamp(Vector3(x,y,z),color,watts,reach)

func group(g:Geo,label:String,position:=Vector3.ZERO,rotation:=Vector3.ZERO) -> Geo:
	var n:=Node3D.new()
	n.name=label
	g.parent.add_child(n)
	n.transform=Transform3D(g.frame*Basis.from_euler(rotation*PI/180.),g.offset+g.frame*position)
	return Geo.new(n,stage.assets)

func spin(g:Geo,axis:Vector3,speed:float) -> void:
	var n:=g.parent
	_motions.append([n,n.transform,axis,speed,0.,0.,Vector3.ZERO])

func sway(g:Geo,axis:Vector3,degrees:float,speed:float,phase:=0.,lift:=Vector3.ZERO) -> void:
	var n:=g.parent
	_motions.append([n,n.transform,axis,speed,deg_to_rad(degrees),phase,lift])

func bind_finishes() -> void:
	for finish in [Geo.LINEN,Geo.FIRE,Geo.EMBER,Geo.DISPLAY,Geo.STEAM]:
		var material=stage.assets.get("expo_finish_"+str(finish))
		if material: _materials.append(material)

func live(_frame) -> void: pass

func animate(t:float) -> void:
	for item in _motions:
		var angle:float=t*item[3]+item[5]
		var pose:Transform3D=item[1]
		if item[4]!=0.:
			var wave:=sin(angle)
			angle=wave*item[4]
			pose.origin+=item[6]*wave
		pose.basis=pose.basis*Basis(item[2],angle)
		item[0].transform=pose
	for mat in _materials: mat.set_shader_parameter("clock_time",t)

func edge(_g:Geo) -> void: pass
func solid(_g:Geo,_w:float,_d:float,_index:int,_rect:Rect2) -> void: pass
func stock(_g:Geo,_goods:Geo,_w:float,_d:float,_index:int) -> void: pass

func _bench(g:Geo,w:float,d:float,leg:String,top:String,rim:String,h:=.67) -> void:
	g.shade(0,.009,.04,w*1.35+.41,d*1.63+.4,.82)
	for s in [-1.,1.]:
		g.soft(s*w*.407,h*.47,0,minf(w*.148,.219),h*.94,d*.85,leg)
	g.box(0,h*.31,0,w*.81,h*.21,d*.38,leg)
	g.soft(0,h*.7,0,w-.026,h*.39,d-.042,leg,S)
	g.box(0,h*.756,0,w-.018,.045,d-.028,rim,S)
	g.soft(0,h-.052,0,w,.104,d,top,S)

func _digit(g:Geo,x:float,y:float,z:float,height:float,number:int,lit:String,dim:String,channel:=-1) -> void:
	# Seven pieces of cut acrylic, including the unlit segments.
	var bits:int=DIGITS[number%10]
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*height)
	for k in 7:
		var active:bool=(bits&(1<<k))!=0
		var col:=lit if active else dim
		var mat:=L if active else K
		if channel>=0:
			# Use the alpha byte to index a segment in the four-digit LED panel.
			col=lit+("%02x"%(channel*7+k))
			mat=Geo.DISPLAY
		if k in [0,3,6]:
			g.soft(0,.46 if k==0 else (-.46 if k==3 else 0.),0,.425,.088,.036,col,mat)
		else:
			g.soft(.236 if k<3 else -.236,.231 if k in [1,5] else -.231,0,.087,.369,.036,col,mat)
	g.pop()

func _bulbs(g:Geo,p:Vector3,q:Vector3,count:int,r:float,color:String,mat:=A) -> void:
	for i in count:
		var position:=p.lerp(q,(i+.5)/count)
		g.orb(position.x,position.y,position.z,r,r,r,color,mat)

