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
var crossing=[]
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
	if sim.level in [15,16]:
		for i in 4:
			var shard=factory._box(preview,Vector3.ZERO,Vector3.ONE,BRASS,true)
			shard.cast_shadow=0
			crossing.append(shard)
	for i in sim.devices.size():
		if sim.devices[i].kind=="pulse":
			pulse=i
			_signal(sim.level)
			break

func _signal(n):
	# A caged relay light on the parapet, aimed out into the room.
	var mount_point=Vector3(6.2,1.39,-5.19) if n==3 else Vector3(MOUNTS[n] if n<MOUNTS.size() else 0.,1.34,-6.86)
	if n==12:
		_soundbox()
		return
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

func _soundbox():
	board=factory._node(factory,Vector3(8.24,1.51,-.136))
	board.rotation.x=-.73
	var casework=Clay.new()
	casework.box(Vector3(0.,0.,-.091),Vector3(1.943,.588,.287),BRASS,.091)
	casework.box(Vector3.ZERO,Vector3(1.882,.525,.232),DARK,.061)
	for s in [-1.,1.]:
		var p=Vector3(.843*s,.0,.114)
		casework.rod(p,p+Vector3.BACK*.046,.047,TRIM,-1.,8)
		casework.rod(p+Vector3.FORWARD*.23,p+Vector3(0.,-.941,.014),.045,BRASS)
	factory._batch(board,casework)
	for i in 11:
		var bar=factory._box(board,Vector3((i-5)*.137,.0,.123),Vector3(.087,.316,.035),BLUE)
		bar.cast_shadow=0
		bulbs.append(bar)
	spill=view._light(board,Vector3(0.,0.,.427),Color("ffcc44"),.0,2.146)

func _vibrate(f):
	var d=f.devices[pulse]
	var volume=clampf(float(d.time)/320.,0.,1.) if d.lit else .0
	for i in 11:
		var lit=volume>.0 and absf(i-5)<5.01*volume+.18
		var wave=absf(sin(.245*f.tick+2.36*i))
		bulbs[i].scale.y=.23+(.4+.62*wave)*sqrt(volume) if lit else .21
		factory._tint(bulbs[i],Color("ffda55") if lit else BLUE,lit)
	spill.light_energy=volume*(.51+.41*cos(f.tick*.416))
	board.rotation.z=.051*smoothstep(.86,1.,volume)*sin(f.tick*.876)

func _rim(p,h,rebound,t):
	# A red ricochet or a white glint is attached to the surface of the
	# partition. Its position and angle use the actual throw height.
	var rate=.5+.5*cos(t*.267)
	for i in crossing.size():
		var n=crossing[i]
		n.visible=true
		var angle=(i*.5+.25)*PI if rebound else (PI*.5*i)
		var extent=(.19+.047*rate) if rebound else (.166 if i%2 else .23)
		var axis=Vector3(sin(angle),cos(angle)*.625,-cos(angle)*.781)
		n.position=view.pos(p,h)+axis*(extent*.69)
		n.scale=Vector3(.069 if rebound else .041,extent,.055)
		n.rotation=Vector3(-.896,.0,-angle)
		factory._tint(n,Color("ff3e21") if rebound else Color("fffac4"),true)

func animate(f,hide):
	if pulse>=0 and f.level==12:
		_vibrate(f)
	elif pulse>=0:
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
	if hide or f.won or view.sim.level in [10,14]:return
	var a=f.actors.back()
	if a.get("paused",false) or a.hand=="" or a.ride or a.fallen>0 or a.caught or a.escaped or a.get("vault",0.)>0.:return
	if a.hand=="laser" or view.sim.at_van(a) or (view.sim.level in [17,21] and a.hand=="loot"):return
	var step=view.sim.throw_velocity(a,a.hand)/60.
	var p=a.p
	var count=0
	var contact=false
	var rebound=false
	for n in crossing:n.visible=false
	var may_pass=a.hand=="loot" and f.level in [4,5,15,16]
	for k in range(1,30):
		if view.sim.level==11 and k>preload("res://chronometer.gd").BEAT-f.tick%preload("res://chronometer.gd").BEAT+1:break
		var old=p
		p=view.sim.airborne(p,step)
		if a.hand=="loot" and f.level in [15,16]:
			var beam=preload("res://tempo.gd")
			if beam.scan(f.gates,old,p):
				var height=.72*(1.-k/32.)+sin(PI*k/32.)*1.4
				rebound=height<=beam.SCAN
				_rim(p,height,rebound,f.tick)
				if rebound:
					p.x=old.x
					step.x*=-.61
		if view.sim.level==19 and a.hand=="loot":step+=preload("res://updraft.gd").air_push(view.sim,p)/3600.
		if p.distance_to(old)<.004 and not rebound:break
		if k>=5 and (k-5)%3==0:
			var u=k/32.
			var h=.72*(1.-u)+sin(PI*u)*1.4
			if may_pass:
				for b in f.actors:
					if b.id==a.id or b.escaped or b.caught or b.fallen>0 or b.ride or b.hand!="" or b.vault>0. or b.get("draw",-1)>=0:continue
					if b.p.distance_to(p)>1.31:continue
					var arc={"kind":f.items.loot.kind,"p":p,"height":h,"vel":step*60.}
					if view.sim.can_catch(b.p,arc,1.29 if b.brace or b.ready>0 else 1.04):
						contact=true
						break
			points[count].position=view.pos(p,h)
			if may_pass:
				factory._tint(points[count],Color("52ffc6") if contact else Color("ff6749") if rebound else Color("ffeabb"),true)
				points[count].scale=Vector3.ONE*(1.82 if contact else 1.14-count*.059)
			count+=1
			if contact:break
	for i in points.size():points[i].visible=i<count
	preview.visible=count>0 or (not crossing.is_empty() and crossing[0].visible)
