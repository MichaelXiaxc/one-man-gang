extends Node3D
## Physical props for the mechanisms. Their only clock is a simulation/photo tick.
const Clay=preload("res://cast_mesh.gd")
const Signals=preload("res://cast_wayfinding.gd")
const Hardware=preload("res://cast_hardware.gd")
const Stunts=preload("res://cast_stunts.gd")
const INK=Color("15172a")
const MINT=Color("2affc4")
const YELLOW=Color("ffcc2b")
const RED=Color("ff2559")
const SILVER=Color("adcadb")
const METAL=Color("48576f")
const BRASS=Color("bc7232")
const ORANGE=Color("ff792c")
const CREAM=Color("ffeab1")
const VIOLET=Color("b078ff")
const SKY=Color("43dafa")
const PI2=PI/2.
var view
var devices=[]
var gates=[]
var belts=[]
var cues=Signals.new()
var hardware=Hardware.new()
var stunts
var power=[]
var contacts=[]
var current=[]
var belt_shader:Shader

func _node(parent,where=Vector3.ZERO):
	var node=Node3D.new()
	parent.add_child(node)
	node.position=where
	return node

func _box(parent,pos,size,color,lit=false):
	return view._box(parent,pos,size,color,lit)

func _batch(parent,clay):
	var mesh=MeshInstance3D.new()
	mesh.mesh=clay.bake()
	mesh.material_override=view.cast._paint
	parent.add_child(mesh)
	return mesh

func _cyl(parent,pos,r,h,c,lit=false,top=-1.):
	var tube=CylinderMesh.new()
	tube.top_radius=r if top<0. else top
	tube.bottom_radius=r
	tube.radial_segments=24
	tube.height=h
	return view._mesh(parent,tube,pos,c,lit)

func _tint(a,c,lit=true):
	var mat=view._mat(c,lit)
	if a.material_override!=mat:a.material_override=mat

func setup(director,s):
	view=director
	belt_shader=Shader.new()
	belt_shader.code="""
shader_type spatial;
render_mode unshaded;
uniform float phase;
uniform float repeat_x;
uniform vec4 base : source_color;
uniform vec4 paint : source_color;
void fragment(){
	vec2 p=UV-vec2(0.,0.5);
	float u=p.x*repeat_x-phase;
	float edge=abs(p.y);
	float seam=step(.945,fract(3.0*u));
	float bar=step(.909,fract(u*2.))*step(edge,.304);
	float side=step(.371,edge)*step(edge,.416)*step(.45,fract(u*1.5));
	vec3 tread=base.rgb*mix(1.0,.45,seam)*(1.0+0.1*cos(UV.y*180.0));
	ALBEDO=mix(tread,paint.rgb,max(.42*bar,side));
}
"""
	for i in s.belts.size():_belt(s.belts[i],i,s.level)
	for g in s.gates:_gate(g,s.level)
	cues.setup(self,s)
	for i in s.devices.size():
		var d=s.devices[i]
		if d.kind in ["hold","pad","bell","bumper"]:_device(d,s,i)
	if s.level==1:
		for i in s.pads.size():
			var d={"p":s.pads[i],"kind":"pad","gate":-1}
			_device(d,s,i)
	if s.level in [13,14]:
		stunts=Stunts.new()
		stunts.setup(self,s.level)
	if s.level==12:
		var a=s.items.socket.p
		var b=s.items.loot.p
		power=_wire([a,Vector2(a.x,-4.02),Vector2(b.x,-4.02),b],.013)
		for side in [-1.,1.]:
			var post=Clay.new()
			post.box(Vector3(0,.1,0),Vector3(.33,.2,.68),INK,.052)
			post.rod(Vector3.UP*.12,Vector3.UP*1.06,.066,BRASS)
			for j in 4:
				var q=Vector3.UP*(.224+j*.152)
				post.rod(q,q+Vector3.UP*.094,.148,CREAM,.11,12)
			post.oval(Vector3.UP*1.051,Vector3.ONE*.154,YELLOW)
			var stem=_batch(self,post)
			stem.position=view.pos(b+Vector2(side*.803,.371))
			contacts.append(stem)
		for i in 9:
			var segment=_box(self,Vector3.ZERO,Vector3.ONE,Color("e1c8ff") if i%2 else VIOLET,true)
			segment.cast_shadow=0
			current.append(segment)

func _belt(b,idx,level):
	var rect:Rect2=b.rect
	var wide=abs(b.d.x)>.5
	var len_m=rect.size.x if wide else rect.size.y
	var depth=rect.size.y if wide else rect.size.x
	var cargo=level in [2,9]
	var base=_node(self,view.pos(rect.get_center(),.025+idx*.007))
	base.rotation.y=atan2(-b.d.y,b.d.x)
	var deck=PlaneMesh.new()
	deck.size=Vector2(len_m,depth)
	var belt=MeshInstance3D.new()
	belt.mesh=deck
	var mat=ShaderMaterial.new()
	mat.shader=belt_shader
	mat.set_shader_parameter("repeat_x",len_m/(1.46 if cargo else 1.16))
	mat.set_shader_parameter("base",Color("424a5d") if cargo else Color("164b89"))
	mat.set_shader_parameter("paint",Color("ddac49") if cargo else Color("65dbff"))
	var brass=level==11 and not view.sim.vintage
	if brass:
		mat.set_shader_parameter("base",Color("18535a"))
		mat.set_shader_parameter("paint",Color("e7b753"))
	belt.material_override=mat
	base.add_child(belt)
	belt.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var frame=Clay.new()
	for s in [-1.,1.]:
		frame.box(Vector3(0,.0,s*(depth*.5-.051)),Vector3(len_m,.057,.135),INK)
		frame.box(Vector3(0,.034,s*(depth*.5-.049)),Vector3(len_m,.021,.055),Color("fed990") if brass else SILVER if cargo else SKY)
		for i in range(ceili(len_m*.68)):
			frame.box(Vector3(-len_m*.5+.11+i*1.46,.052,s*(depth*.5-.051)),Vector3(.129,.019,.152),METAL)
		if not cargo or b.d.x!=0:
			frame.rod(Vector3(s*(len_m*.5-.021),0,-depth*.45),Vector3(s*(len_m*.5-.021),0,depth*.45),.057,METAL)
	_batch(base,frame)
	belts.append({"mat":mat,"cargo":cargo})

func _gate(g,level):
	var rect:Rect2=g.rect
	var wide=rect.size.x>rect.size.y
	var span=maxf(rect.size.x,rect.size.y)
	var depth=minf(rect.size.x,rect.size.y)
	var base=_node(self,view.pos(rect.get_center()))
	if not wide:base.rotation.y=-PI2
	var row={"base":base,"kind":g.kind,"lit":[],"span":span,"panels":[],"width":depth}
	if level in [15,16]:
		_bollards(row)
		gates.append(row)
		return
	if level==8 and g.kind=="glass":
		_bridge(row)
		gates.append(row)
		return
	var static_part=Clay.new()
	var laser=g.kind=="laser"
	var post=1.04 if laser else 1.19
	for s in [-1.,1.]:
		var x=s*(span*.5-.025)
		static_part.box(Vector3(x,post*.5,0),Vector3(.226,post,depth+.066),INK,.032)
		static_part.box(Vector3(x,post*.41,.0),Vector3(.23,post*.681,depth+.08),METAL if laser or g.kind=="shutter" else BRASS,.026)
		for k in 3:
			static_part.box(Vector3(x,post*.206+.166*k,depth*.5+.049),Vector3(.197,.056,.025),CREAM,.004,Vector3(0,0,-.31))
		row.lit.append(_box(base,Vector3(x,post-.074,0),Vector3(.237,.178,depth+.087),RED,true))
	_batch(base,static_part)
	row.lit.append(_box(base,Vector3(0,.051,depth*.5+.035),Vector3(span,.055,.085),RED,true))
	match g.kind:
		"laser":
			var beams=_node(base)
			for h in [.21,.559,.907]:
				_box(beams,Vector3(0,h,.0),Vector3(span-.15,.057,.044),RED,true)
				_box(beams,Vector3(0,h+.008,.021),Vector3(span-.15,.021,.017),Color("ffc9cd"),true)
			row.panels.append(beams)
		"glass","lift":
			for s in [-1.,1.]:
				var pane=_node(base,Vector3(span*.5*s,0,0))
				var metal=Clay.new()
				var x=-s*span*.25
				var end=-s*(span*.5-.06)
				if g.kind=="glass":
					var window=_box(pane,Vector3(x,.547,.0),Vector3(span*.5-.08,.97,depth*.45),SKY)
					var glass=StandardMaterial3D.new()
					glass.albedo_color=Color("60c5deb9")
					glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
					glass.roughness=.2
					glass.metallic=.22
					window.material_override=glass
					for j in 2:
						metal.box(Vector3(x+.17*j-.09,.59,depth*.236),Vector3(.052,.42-.117*j,.024),Color.WHITE,.004,Vector3(0.,0.,-.591))
				else:
					metal.box(Vector3(x,.627,.0),Vector3(span*.5-.077,1.244,depth*.68),BRASS,.035)
					for j in 7:
						metal.box(Vector3((-s*.5*span)*(j+.5)/7.,.57,depth*.34),Vector3(.047,1.089,.043),YELLOW)
				for h in [.09,1.043 if g.kind=="glass" else 1.226]:
					metal.box(Vector3(x,h,0),Vector3(span*.5,.103,depth*.75),SILVER if g.kind=="glass" else YELLOW,.022)
				metal.box(Vector3(end,.584,.0),Vector3(.105,1.128,depth*.77),INK,.012)
				metal.box(Vector3(end,.6,depth*.388),Vector3(.077,.32,.047),YELLOW,.008)
				_batch(pane,metal)
				row.panels.append(pane)
		"brick":
			var clay=Clay.new()
			for i in 4:
				for j in 6:
					var tone=[Color("d88150"),Color("bd6841"),Color("ea996e")][(i+3*j+j)%3]
					clay.box(Vector3(span*(j-2.5)/6.,.148+i*.294,0),Vector3(span/6.-.015,.275,depth*.91),tone,.013)
			for s in [-1.,1.]:
				for j in [-1.,1.]:
					clay.box(Vector3(0,.624,s*depth*.471),Vector3(1.566,.156,.035),INK,.008,Vector3(0,0,j*.521))
					clay.box(Vector3(0,.624,s*depth*.522),Vector3(1.51,.081,.038),YELLOW,.007,Vector3(0,0,j*.521))
			# The face of a wall perpendicular to the camera is edge-on.
			if not wide:
				clay.box(Vector3(0,1.201,0),Vector3(span*.84,.07,depth*.955),INK,.017)
				for k in 11:
					clay.box(Vector3((k-5)*span*.074,1.244,0),Vector3(.131,.045,depth*.989),YELLOW,.009,Vector3(0.,.422,.0))
			row.panels.append(_batch(base,clay))
		_:
			var panel=Clay.new()
			panel.box(Vector3(0,.588,0),Vector3(span,1.171,depth*.8),INK if level!=7 else Color("83102c"),.021)
			if level==7:
				for i in 13:
					panel.rod(Vector3(span*(i-6)/13.,.066,.16),Vector3(span*(i-6)/13.,1.202,.16),.159,Color("ac2041") if i%2 else Color("e52b50"),.135,10)
				panel.box(Vector3(0,1.166,0),Vector3(span,.093,.693),YELLOW,.011)
				panel.box(Vector3(0,.184,0),Vector3(span,.087,.692),YELLOW,.011)
			else:
				for i in 7:
					panel.box(Vector3(0,.1+i*.17,.0),Vector3(span,.141,depth*.94),METAL,.015)
				for i in 10:
					panel.box(Vector3((i-4.5)*span*.096,.194,depth*.482),Vector3(.112,.184,.031),YELLOW,.006,Vector3(0,0,-.419))
			row.panels.append(_batch(base,panel))
	gates.append(row)

func _bollards(row):
	# A lane of retracting posts stops a car but leaves room for pedestrians.
	var span=row.span
	var count=roundi(span/1.44)+1
	var root=row.base
	row.kind="bollards"
	var rail=Clay.new()
	rail.box(Vector3(0,.046,0),Vector3(span,.089,.377),INK,.016)
	var posts=_node(root)
	var body=Clay.new()
	for i in count:
		var x=span*(float(i)/(count-1)-.5)
		var floor_pos=Vector3(x,.088,.0)
		rail.rod(floor_pos,floor_pos+Vector3.UP*.02,.212,METAL,-1.,12)
		rail.loop(floor_pos+Vector3.UP*.023,.163,.017,SILVER)
		body.rod(floor_pos,floor_pos+Vector3.UP*.616,.141,INK,-1.,12)
		for j in 2:
			var band=floor_pos+Vector3.UP*(j*.174+.059)
			body.rod(band,band+Vector3.UP*.095,.146,YELLOW,-1.,12)
		row.lit.append(_cyl(posts,floor_pos+Vector3.UP*.55,.151,.137,RED,true))
	for s in [-1.,1.]:
		row.lit.append(_box(root,Vector3(0,.104,.176*s),Vector3(span,.033,.054),RED,true))
	_batch(root,rail)
	_batch(posts,body)
	row.panels.append(posts)

func _bridge(row):
	var span=row.span
	var width=row.width
	row.kind="bridge"
	var frame=Clay.new()
	var root=row.base
	var y=.042
	for s in [-1.,1.]:
		var x=span*.5*s
		for edge in [-1.,1.]:
			frame.box(Vector3(x,.27,.5*width*edge),Vector3(.28,.55,.26),INK,.032)
			frame.box(Vector3(x,.36,.5*width*edge),Vector3(.291,.162,.271),ORANGE,.024)
			row.lit.append(_box(root,Vector3(x,.585,.5*width*edge),Vector3(.251,.137,.257),RED,true))
		# A pair of barrier arms rise while the deck unrolls.
		var hinge=_node(root,Vector3(-span*.5,.386,s*width*.5))
		var arm=Clay.new()
		arm.box(Vector3(span*.5,.0,.0),Vector3(span-.283,.187,.123),INK,.018)
		for j in 9:
			arm.box(Vector3(span*(j+.79)/9.55,0,0),Vector3(.175,.187,.135),YELLOW,.004,Vector3(0,0,-.343))
		_batch(hinge,arm)
		row.panels.append(hinge)
	var deck=_node(root,Vector3(0,0,-width*.5))
	var slats=Clay.new()
	for j in 9:
		slats.box(Vector3(0,y,width*(j+.5)/9.),Vector3(span,.047,width/9.-.021),METAL)
	for s in [-1.,1.]:
		slats.box(Vector3(span*.415*s,y+.045,width*.5),Vector3(.12,.042,width*.986),YELLOW)
		for j in 3:
			slats.box(Vector3(s*span*.32,y+.046,width*(.231+.258*j)),Vector3(.104,.038,.246),SILVER,.013)
	_batch(deck,slats)
	_batch(root,frame)
	row.deck=deck

func _wire(points,offset):
	var lines=[]
	for j in points.size()-1:
		var a=points[j]
		var b=points[j+1]
		if a.distance_to(b)<.01:continue
		var base=_box(self,Vector3.ZERO,Vector3.ONE,INK)
		view._line(base,view.pos(a,.033+offset),view.pos(b,.033+offset),.132)
		var lit=_box(self,Vector3.ZERO,Vector3.ONE,YELLOW,true)
		view._line(lit,view.pos(a,.102+offset),view.pos(b,.102+offset),.057)
		var count=floori(a.distance_to(b)/2.4)
		for k in count:
			var clip=a.lerp(b,(k+.5)/count)
			var shell=_box(self,view.pos(clip,.067+offset),Vector3(.095,.146,.184),METAL)
			shell.rotation.y=base.rotation.y
		lines.append(lit)
	return lines

func _device(d,s,idx):
	var row=hardware.construct(self,d,idx,s.level)
	var dk=d.kind
	if s.level==1:
		var p=d.p
		row.wire=_wire([p,Vector2(p.x,-1.82),Vector2(-4.5,-1.82),Vector2(-4.5,-2.39)],.007)
	elif d.gate>=0 and d.gate<s.gates.size():
		var rect=s.gates[d.gate].rect
		var dest=rect.get_center()
		var p=d.p
		var route=[p,Vector2(p.x,dest.y+signf(p.y-dest.y)*.6),Vector2(dest.x,dest.y+signf(p.y-dest.y)*.6),dest]
		if rect.size.y>rect.size.x:
			var crease=dest.x+signf(p.x-dest.x)*.591
			route=[p,Vector2(crease,p.y),Vector2(crease,dest.y),dest]
		if s.level==7:route=[p,Vector2(p.x,1.037),Vector2(dest.x,1.037),dest]
		if s.level==8:route=[p,Vector2(rect.position.x-.33,p.y),Vector2(rect.position.x-.33,rect.position.y),rect.position]
		if s.level==10:route=[p,Vector2(dest.x,p.y),dest]
		if s.level==12:
			if idx==0:route=[p,Vector2(8.47,-1.487),Vector2(-4.5,-1.487),dest]
			else:route=[p,Vector2(2.014,p.y),Vector2(2.014,-1.134),Vector2(-4.5,-1.134),dest]
		row.wire=_wire(route,.004*idx)
	elif s.level==5 and dk=="hold" and idx==0:
		var pos=s.items.loot.p
		var corner=Vector2(pos.x-.722,d.p.y)
		row.wire=_wire([d.p,corner,Vector2(corner.x,pos.y),pos],.003)
		_display_case(row,pos)
	devices.append(row)

func _display_case(row,pos):
	var base=_node(self,view.pos(pos))
	_cyl(base,Vector3.UP*.101,.747,.202,INK,false,.715)
	_cyl(base,Vector3.UP*.204,.699,.052,BRASS)
	row.latch=_box(base,Vector3(.0,.197,.703),Vector3(.456,.107,.064),RED,true)
	var cover=_node(base)
	var frame=Clay.new()
	for j in [-1.,1.]:
		for k in [-1.,1.]:
			var leg=Vector3(.586*j,.218,.586*k)
			frame.rod(leg,leg+Vector3.UP*1.015,.032,BRASS)
		frame.box(Vector3(0,1.234,j*.583),Vector3(1.215,.044,.052),YELLOW)
		frame.box(Vector3(j*.583,1.234,0),Vector3(.051,.044,1.175),YELLOW)
	_batch(cover,frame)
	var shell=_box(cover,Vector3(0,.697,.0),Vector3(1.173,1.048,1.173),SKY)
	var glass=StandardMaterial3D.new()
	glass.albedo_color=Color("66d6fb33")
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness=.16
	glass.metallic=.15
	shell.material_override=glass
	shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	row.cover=cover

func animate(f,hide):
	var time=f.tick/60.
	if stunts:stunts.animate(f,time)
	for i in gates.size():
		var row=gates[i]
		var gate=f.gates[i]
		var k=clampf(gate.v,0.,1.)
		var active=k>=.72
		var warning=gate.live and not active
		var tint=MINT if active else (YELLOW if warning else RED)
		for bit in row.lit:_tint(bit,tint)
		match row.kind:
			"bollards":
				var contact=f.show.get("scan_p",Vector2.ZERO)
				var knock=f.tick-f.show.get("scan_hit",-124)
				var impulse=1.-smoothstep(1.,22.,knock) if absf(gate.rect.get_center().x-contact.x)<1.32 else 0.
				row.panels[0].position.y=-k*.748+.18*impulse*sin(knock*.61)
				row.panels[0].rotation.x=.221*impulse*sin(knock*.592)
				if impulse>.16 and knock%6<4:
					for bit in row.lit:_tint(bit,CREAM)
				row.panels[0].visible=k<.938
			"bridge":
				row.deck.visible=k>.015
				row.deck.scale.z=maxf(.001,k)
				row.deck.position.z=row.width*(.5-k)
				for a in row.panels:a.rotation.z=k*1.549
			"lift","glass":
				for pane in row.panels:
					pane.visible=k<.963
					pane.scale.x=maxf(.01,1.-k)
			"laser":
				row.panels[0].visible=not active
				row.panels[0].scale.y=maxf(.015,1.-k+.034*sin(time*7.))
			_:
				row.panels[0].visible=k<.98
				row.panels[0].position.y=-k*1.264
	cues.animate(f,hide)
	for row in devices:
		var d={"lit":f.pressed[row.index]} if view.level==1 else f.devices[row.index]
		if row.has("cover"):
			d=d.duplicate()
			d.stolen=f.items.loot.src>=0 or f.items.loot.owner!=-1
		hardware.animate(row,d,time)
	var clock_turn=minf(f.tick,1112.-f.tick)/60. if view.level==11 and view.sim.vintage else time
	for belt in belts:belt.mat.set_shader_parameter("phase",clock_turn*(1.71 if belt.cargo else 2.84))
	for bit in power:_tint(bit,INK if f.locked else VIOLET,not f.locked)
	if not current.is_empty():
		for post in contacts:post.scale.y=.23 if f.locked else 1.
		var left=contacts[0].position+Vector3.UP*1.051
		var right=contacts[1].position+Vector3.UP*1.051
		var a=left
		var frame=floorf(f.tick/4.)
		var reach=1.-smoothstep(0.,13.,f.tick-f.show.get("spark",-100))
		for i in 9:
			var t=(i+1)/9.
			var v=sin(t*PI)
			var b=left.lerp(right,t)+v*Vector3(0.,.15*sin(i*2.68+frame*3.21)+.43*reach,.136*cos(frame*2.+i*2.87))
			var strand=current[i]
			strand.visible=not f.locked
			if strand.visible:view._line(strand,a,b,.041+.037*reach)
			a=b
