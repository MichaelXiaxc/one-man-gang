extends RefCounted
## In-world traffic lights and a thrower's short sight line.
const Clay=preload("res://cast_mesh.gd")
const MOUNTS=[0.,0.,-7.5,6.3,-2.,-5.2,-5.7,3.37,3.9,2.7,6.,-2.1,-2.6,0.,-3.45,-1.,-4.53]
const DARK=Color("141728")
const BLUE=Color("414c61")
const TRIM=Color("aabed2")
const BRASS=Color("ad6937")
const LENS=[Color("ef2940"),Color("ffbe24"),Color("34efac")]
const OFF=[Color("73333a"),Color("835121"),Color("206452")]
var board
var bulbs=[]
var spill
var factory
var points=[]
var preview
var pulse=-1
var view

func setup(stage,sim):
	factory=stage
	view=stage.view
	preview=factory._node(stage)
	var sphere=SphereMesh.new()
	sphere.radius=.057
	sphere.height=.114
	sphere.radial_segments=8
	sphere.rings=4
	for i in 9:
		var dot=view._mesh(preview,sphere,Vector3.ZERO,Color("ffeabb"),true)
		dot.scale=Vector3.ONE*(1.14-i*.059)
		points.append(dot)
	for i in sim.devices.size():
		if sim.devices[i].kind=="pulse":
			pulse=i
			_signal(sim.level)
			break

func _signal(n):
	# A caged relay light on the parapet, aimed out into the room.
	var mount_point=Vector3(6.2,1.39,-5.19) if n==3 else Vector3(MOUNTS[n],1.34,-6.86)
	var base=factory._node(factory,mount_point)
	var mount=Clay.new()
	var enamel=BRASS if n in [3,5,6,7,10,11,14,16] else BLUE
	for side in [-1.,1.]:
		var support=1.325 if n==3 else .801
		mount.box(Vector3(side*.499,-support*.5,-.14),Vector3(.09,support,.139),DARK,.022)
		mount.box(Vector3(side*.499,-support,-.077),Vector3(.324,.094,.42),enamel,.019)
		mount.rod(Vector3(side*.494,-.264,-.142),Vector3(side*.494,-.146,.223),.038,TRIM)
	factory._batch(base,mount)
	board=factory._node(base)
	board.rotation.x=-.764
	var m=Clay.new()
	m.box(Vector3(0,0,-.105),Vector3(1.901,.791,.341),DARK,.116)
	m.box(Vector3(0,0,-.036),Vector3(1.865,.754,.292),enamel,.088)
	m.box(Vector3(0,0,.079),Vector3(1.771,.657,.113),DARK,.045)
	m.box(Vector3(0,.36,.117),Vector3(1.844,.061,.324),enamel,.024)
	for side in [-1.,1.]:
		for top in [-1.,1.]:
			var p=Vector3(side*.823,top*.257,.135)
			m.rod(p,p+Vector3.BACK*.03,.037,TRIM)
	for i in 3:
		var p=Vector3((i-1)*.556,.0,.126)
		m.rod(p,p+Vector3.BACK*.108,.277,BLUE,-1.,20)
		m.rod(p+Vector3.BACK*.084,p+Vector3.BACK*.135,.243,DARK,-1.,20)
		m.loop(p+Vector3.BACK*.137,.224,.016,TRIM,Vector3(PI*.5,0,0),18)
		var lens=factory._cyl(board,p+Vector3.BACK*.157,.213,.069,OFF[i],false,.183)
		lens.rotation.x=PI*.5
		lens.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bulbs.append(lens)
		m.oval(p+Vector3(-.054,.111,.193),Vector3(.048,.021,.021),Color("ede3b0"),Vector3(0,0,.216))
	factory._batch(board,m)
	spill=view._light(board,Vector3(0,.143,.489),LENS[0],.361,1.99)

func animate(f,hide):
	if pulse>=0:
		var d=f.devices[pulse]
		var amber=d.time>0 and d.time<=120
		var selected=2 if d.lit else (1 if amber else 0)
		var warning=(selected==1 or selected==2 and d.time<=45)
		var flash=.5+.5*cos(float(f.tick)*.31416)
		for i in 3:
			var on=i==selected
			factory._tint(bulbs[i],LENS[i] if on else OFF[i],on)
		spill.position.x=(selected-1)*.557
		spill.light_color=LENS[selected]
		spill.light_energy=(.46+flash*.846 if warning else (.65 if selected==2 else .24))
	preview.visible=false
	if hide or f.won or view.sim.level==14:return
	var a=f.actors.back()
	if a.hand=="" or a.ride or a.fallen>0 or a.caught or a.escaped or a.get("vault",0.)>0.:return
	if a.hand=="laser" or view.sim.at_van(a):return
	var step=view.sim.throw_velocity(a,a.hand)/60.
	var p=a.p
	var count=0
	for k in range(1,30):
		var old=p
		p=view.sim.airborne(p,step)
		if p.distance_to(old)<.004:break
		if k>=5 and (k-5)%3==0:
			var u=k/32.
			points[count].position=view.pos(p,.72*(1.-u)+sin(PI*u)*1.4)
			count+=1
	for i in points.size():points[i].visible=i<count
	preview.visible=count>0
