extends RefCounted
## Acting accents for the cat and piano players.
const Clay=preload("res://cast_mesh.gd")
const MINT=Color("41ffd2")
const SKY=Color("6ae6ff")
const SUN=Color("ffce39")
const RED=Color("ff2254")
const PLUM=Color("352545")
var view
var factory
var level
var badge
var alert
var drops=[]
var dots=[]

func setup(stage,n):
	factory=stage
	view=factory.view
	level=n
	badge=factory._node(factory)
	if level==13:
		alert=factory._node(badge)
		factory._box(alert,Vector3(0,1.81,0),Vector3(.246,.61,.105),PLUM)
		factory._box(alert,Vector3(0,1.81,.064),Vector3(.173,.55,.068),SUN,true)
		factory._box(alert,Vector3(0,1.315,.042),Vector3(.169,.16,.181),SUN,true)
		alert.rotation.z=-.296
		for j in 3:
			var clay=Clay.new()
			clay.loft(Vector3.ZERO,[[-.15,.038,.041],[-.117,.092,.089],[-.025,.111,.09],[.174,.014,.015]],Color("45cbffca"))
			clay.oval(Vector3(.031,.013,.081),Vector3(.026,.033,.016),Color.WHITE)
			drops.append(factory._batch(badge,clay))
	elif level==14:
		# Tiny bouncing eighth notes mark a helper's successful contact.
		for j in 3:
			var note=Clay.new()
			var c=Color("34ffd4ac") if j!=1 else Color("ffdf4d99")
			note.oval(Vector3.ZERO,Vector3(.136,.103,.087),c,Vector3(0,0,.36))
			note.rod(Vector3(.105,0,0),Vector3(.105,.377,0),.03,c)
			note.rod(Vector3(.105,.345,0),Vector3(.237,.241,0),.058,c,.023)
			dots.append(factory._batch(factory,note))

func animate(f,time):
	var st=f.show
	var loot=f.items.loot
	badge.position=view.pos(loot.p)
	if level==13:
		alert.visible=st.cat==1
		alert.scale=Vector3.ONE*(1.08+.147*sin(time*18.))
		for j in 3:
			var drop=drops[j]
			drop.visible=st.cat in [1,2,3,4,5,6] and loot.owner==-1
			if drop.visible:
				var u=fmod(time*2.8+j*.39,1.)
				var side=1. if j%2 else -1.
				drop.position=Vector3(side*(.367+.41*u),.969+u*.804,-.126*u)
				drop.rotation.z=-side*.634
				drop.scale=Vector3.ONE*maxf(.046,sin(u*PI))
	elif level==14:
		var supported=st.held_by>=0 and loot.owner>=0
		for j in 3:
			var note=dots[j]
			note.visible=supported
			if note.visible:
				var u=fmod(time*1.56+j*.29,1.)
				var helper=f.actors[st.held_by]
				var base=helper.p+view.sidestep(f,helper)
				note.position=view.pos(base,1.41+1.21*u)+Vector3((j-1)*.456+.179*sin(u*TAU),0,0)
				note.rotation=Vector3(-.424,.21,.227*sin(j+u*TAU))
				note.scale=Vector3.ONE*maxf(.03,sin(u*PI))
