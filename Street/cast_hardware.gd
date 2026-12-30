extends RefCounted
## The physical units share signal wiring, but not the same silhouette.
const Clay=preload("res://cast_mesh.gd")
const INK=Color("15172d")
const METAL=Color("465669")
const SILVER=Color("b3c4d2")
const GOLD=Color("ffa628")
const HONEY=Color("ffe08a")
const BRONZE=Color("a94d20")
const RED=Color("e32d42")
const WINE=Color("752738")
const LEMON=Color("ffd157")
const MINT=Color("57f8d4")
const IVORY=Color("ffeecc")
var factory

func construct(builder,d,index,level):
	factory=builder
	var root=factory._node(factory,factory.view.pos(d.p))
	var unit={"index":index,"kind":d.kind,"base":root,"lit":[],"wire":[],"moving":null,"glow":null}
	var frame=Clay.new()
	match d.kind:
		"pad":_plate(unit,frame)
		"hold":_lever(unit,frame,level)
		"bell","bumper":
			if d.kind=="bell" or level==7:_gong(unit,frame,level)
			else:_bumper(unit,frame)
	factory._batch(root,frame)
	unit.glow=factory.view._light(root,Vector3(0,1.05,-.05),GOLD,.28,1.83)
	return unit

func _lamp(unit,p,size,parent=null):
	var lamp=factory._box(parent if parent else unit.base,p,size,GOLD,true)
	unit.lit.append(lamp)

func _plate(unit,frame):
	frame.box(Vector3(0,.086,0),Vector3(1.962,.156,1.925),INK,.057)
	frame.box(Vector3(0,.144,0),Vector3(1.9,.109,1.856),METAL,.044)
	frame.box(Vector3(0,.175,0),Vector3(1.636,.054,1.607),INK,.021)
	for s in [-1.,1.]:
		for t in [-1.,1.]:
			var bolt=Vector3(.852*s,.203,.811*t)
			frame.rod(bolt,bolt+Vector3.UP*.029,.066,SILVER,-1.,6)
			frame.box(bolt+Vector3.UP*.029,Vector3(.066,.012,.013),INK)
		_lamp(unit,Vector3(.886*s,.204,.0),Vector3(.073,.032,1.091))
		_lamp(unit,Vector3(0,.204,.871*s),Vector3(1.209,.033,.07))
	var pad=Clay.new()
	pad.box(Vector3(0,.0,.0),Vector3(1.574,.162,1.527),BRONZE,.046)
	pad.box(Vector3(0,.082,.0),Vector3(1.525,.063,1.488),GOLD,.026)
	pad.box(Vector3(0,.109,.0),Vector3(1.238,.045,1.198),LEMON,.018)
	for j in 5:
		pad.box(Vector3(.0,.135,(j-2)*.22),Vector3(1.012,.016,.044),BRONZE,.006)
		for k in 5:
			pad.box(Vector3((k-2)*.182,.142,(j-2)*.22),Vector3(.149,.019,.042),HONEY,.008)
	unit.moving=factory._batch(unit.base,pad)

func _lever(unit,frame,level):
	# A sprung, red-handled isolation switch with a brass slotted quadrant.
	var housing=Color("275783") if level==12 else (Color("63414c") if level==5 else Color("2e6971"))
	frame.box(Vector3(0,.091,0),Vector3(1.329,.172,1.092),INK,.063)
	frame.box(Vector3(0,.244,-.01),Vector3(1.214,.282,.989),housing,.054)
	frame.box(Vector3(0,.391,-.01),Vector3(1.137,.091,.902),LEMON,.035)
	frame.box(Vector3(0,.441,-.008),Vector3(.696,.046,.758),METAL,.02)
	frame.box(Vector3(0,.468,-.008),Vector3(.245,.026,.714),INK,.011)
	for s in [-1.,1.]:
		var center=Vector3(s*.203,.514,-.01)
		frame.rod(center-Vector3.RIGHT*.084,center+Vector3.RIGHT*.084,.177,INK,-1.,12)
		frame.rod(center-Vector3.RIGHT*.106,center+Vector3.RIGHT*.106,.098,SILVER,-1.,8)
		for t in [-1.,1.]:
			var bolt=Vector3(.461*s,.435,.338*t)
			frame.rod(bolt,bolt+Vector3.UP*.029,.052,BRONZE,-1.,6)
		for k in range(-1,2):
			frame.box(Vector3(.44*s,.448,.13*k),Vector3(.118,.013,.033),INK,.005)
		_lamp(unit,Vector3(.597*s,.273,-.023),Vector3(.047,.058,.67))
	frame.box(Vector3(0,.244,.494),Vector3(.621,.18,.065),INK,.021)
	_lamp(unit,Vector3(0,.25,.537),Vector3(.493,.096,.039))
	var handle=Clay.new()
	handle.rod(Vector3(0,0,0),Vector3(0,.662,0),.071,SILVER,-1.,12)
	handle.rod(Vector3(0,.522,0),Vector3(0,.653,0),.101,INK,-1.,10)
	handle.rod(Vector3(-.469,.701,0),Vector3(.469,.701,0),.13,RED,-1.,14)
	for s in [-1.,1.]:
		var p=Vector3(s*.469,.701,.0)
		handle.oval(p,Vector3(.101,.131,.131),WINE)
		handle.rod(p-Vector3.RIGHT*.065*s,p-Vector3.RIGHT*.012*s,.14,IVORY,-1.,14)
		for i in 3:
			var point=Vector3((.166+i*.06)*s,.702,.0)
			handle.rod(point,point+Vector3.RIGHT*.016,.133,Color("ac1c35"),-1.,12)
	unit.moving=factory._batch(unit.base,handle)
	unit.moving.position=Vector3(0,.519,-.01)

func _gong(unit,frame,level):
	var enamel=Color("cc2940") if level==7 or level==16 else Color("ba5727")
	frame.box(Vector3(0,.105,-.148),Vector3(1.812,.208,.702),INK,.064)
	frame.box(Vector3(0,.194,-.14),Vector3(1.692,.065,.578),BRONZE,.024)
	for side in [-1.,1.]:
		frame.box(Vector3(side*.724,.808,-.123),Vector3(.128,1.383,.147),enamel,.039)
		for y in [.336,1.316]:
			frame.rod(Vector3(side*.724,y,-.123),Vector3(side*.724,y+.124,-.123),.121,GOLD,-1.,10)
		frame.oval(Vector3(side*.722,1.624,-.123),Vector3(.094,.113,.095),LEMON)
		frame.rod(Vector3(side*.298,1.456,-.124),Vector3(side*.228,1.211,.024),.023,INK)
	frame.box(Vector3(0,1.484,-.126),Vector3(1.836,.174,.218),enamel,.053)
	frame.box(Vector3(0,1.553,-.114),Vector3(1.193,.088,.223),INK,.025)
	_lamp(unit,Vector3(0,1.602,-.102),Vector3(1.011,.036,.141))
	var disk=Clay.new()
	var c=Vector3(0,-.624,.174)
	disk.rod(c-Vector3.BACK*.099,c+Vector3.BACK*.06,.597,BRONZE,-1.,28)
	disk.rod(c+Vector3.BACK*.049,c+Vector3.BACK*.088,.548,GOLD,-1.,28)
	disk.loop(c+Vector3.BACK*.085,.504,.029,HONEY,Vector3(PI*.5,0,0),24)
	disk.loop(c+Vector3.BACK*.093,.37,.013,BRONZE,Vector3(PI*.5,0,0),24)
	disk.oval(c+Vector3.BACK*.116,Vector3(.239,.237,.092),INK)
	disk.oval(c+Vector3.BACK*.132,Vector3(.193,.191,.101),BRONZE)
	for j in 12:
		var a=j*TAU/12.
		disk.oval(c+Vector3(.432*cos(a),.432*sin(a),.087),Vector3(.021,.021,.023),IVORY)
	unit.moving=factory._node(unit.base,Vector3(.0,1.447,-.129))
	factory._batch(unit.moving,disk)
	unit.gong=true

func _bumper(unit,frame):
	frame.box(Vector3(0,.096,-.186),Vector3(1.673,.192,.856),INK,.043)
	for s in [-1.,1.]:
		frame.box(Vector3(s*.684,.509,-.25),Vector3(.222,.994,.52),METAL,.065)
		frame.box(Vector3(s*.684,.95,-.25),Vector3(.24,.153,.528),INK,.026)
		_lamp(unit,Vector3(s*.684,1.044,-.25),Vector3(.171,.048,.348))
		var rail=Vector3(s*.462,.57,-.514)
		frame.rod(rail,rail+Vector3.BACK*.748,.084,SILVER,-1.,12)
		for i in 5:
			frame.loop(rail+Vector3.BACK*(i*.1+.11),.111,.029,INK,Vector3(PI*.5,0,0),12)
	var target=Clay.new()
	target.box(Vector3(0,0,0),Vector3(1.551,.743,.29),GOLD,.071)
	target.box(Vector3(0,0,.135),Vector3(1.324,.548,.077),INK,.028)
	for j in 6:
		target.box(Vector3((j-2.5)*.196,0,.186),Vector3(.107,.452,.037),LEMON,.006,Vector3(0,0,-.387))
	for s in [-1.,1.]:
		var point=Vector3(.731*s,.0,.125)
		target.rod(point,point+Vector3.BACK*.053,.041,SILVER,-1.,6)
	unit.moving=factory._batch(unit.base,target)
	unit.moving.position=Vector3(0,.598,.164)

func animate(unit,d,time):
	var live=d.lit
	var left=d.get("time",0)
	var urgent=left>0 and left<78
	var light=(RED if urgent and sin(time*13.)>.0 else MINT) if live else GOLD
	for piece in unit.lit:factory._tint(piece,light)
	for wire in unit.wire:factory._tint(wire,light if live else Color("bb702f"),live)
	var part=unit.moving
	match unit.kind:
		"hold":part.rotation.x=.701 if live else -.691
		"pad":part.position.y=.121 if live else .253
		_:
			var t=maxf(0.,(d.cap-left)/60.)
			var force=exp(-t*3.45) if live else 0.
			if unit.has("gong"):part.rotation.x=-.51+force*.607*sin(t*24.)
			else:part.position.z=.164-.31*force*absf(sin(t*17.))
	if unit.has("cover"):
		var unlocked=live or d.get("stolen",false)
		unit.cover.visible=not unlocked
		factory._tint(unit.latch,MINT if unlocked else RED)
	unit.glow.light_color=light
	unit.glow.light_energy=.62 if live else .16
