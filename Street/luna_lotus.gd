extends "res://luna_set.gd"

## The river of lanterns. Two cranes frame the full moon, painted barges
## carry lights along the quay, and the old brick flues on the east bank
## have been dressed for the festival. The playable lake stays empty.
const SKY=preload("res://luna_sky.gdshader")
const BRICKWORK=preload("res://luna_ceramic.gdshader")
const INDIGO:="182450"
const VIOLET:="2c2748"
const PURPLE:="43203e"
const SILK:="af2830"
const ROUGE:="e63527"
const GILT:="e7882e"
const WAX:="ffce76"
const VELLUM:="fff1c4"
const LOTUS:="e86779"
const POMELO:="ff7841"
const REED:="e6b054"
const PEACOCK:="105964"
const LAKE:="178188"
const ROOF:="1e4360"
const SANDAL:="591e28"
const CINNAMON:="8b3926"
const DUSK:="1a1529"
const MARBLE:="b99273"
const QUARTZ:="dfceb0"
const WING:="fff1d9"
const CRANE:="442839"
const MOON_X:=-1.47
var _sky:ShaderMaterial
var _brick:ShaderMaterial
var _ribbons:Array[OmniLight3D]=[]
var _gold:bool=false

func live(frame) -> void:
	var won:bool=frame.won
	if won==_gold:return
	_gold=won
	_sky.set_shader_parameter("finale",won)
	for band in _ribbons:band.light_energy=3.577 if won else 1.839

func edge(g:Geo) -> void:
	_palace(g)
	_riverwalk(g)
	var sun:=light(MOON_X,2.429,-6.918,"ffd66f",3.139,5.744)
	sun.omni_attenuation=1.446
	light(-9.48,1.657,-3.152,"ff7b42",1.937,3.924)
	light(9.846,2.263,4.983,"ff8d46",1.879,4.42)
	for sign_x:float in [-1.,1.]:
		var band:=light(MOON_X+sign_x*6.572,2.137,-6.577,"ff7844",1.839,5.434)
		_ribbons.append(band)
	motes(g,DUST,Vector3(.0,3.46,-7.673),Vector3(25.04,1.996,2.21),158,.018,.118,3.147)
	motes(g,DUST,Vector3(.0,2.541,8.639),Vector3(29.71,1.847,1.43),89,.023,.094,2.716)

func _chimney(g:Geo,index:int) -> void:
	# Until the first collar the cord touches a cylinder, just as it did
	# in the winter mill. The narrowing flue starts above the cord.
	const SIDES:=48
	const SHOULDER:=1.491
	var base:=Site.STACK_RADIUS
	var crown:=.731
	var h:=3.264 if index==0 else 3.037
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var courses:=[Vector2(base,.0),Vector2(base,SHOULDER),Vector2(crown,h)]
	for i in courses.size():
		var layer:Vector2=courses[i]
		var slope:=.0 if i==0 else (base-crown)/(h-SHOULDER)
		for j in SIDES+1:
			var a:=TAU*j/SIDES
			st.set_normal(Vector3(cos(a),slope,sin(a)).normalized())
			st.set_uv(Vector2(float(j)/SIDES,layer.y))
			st.add_vertex(Vector3(layer.x*cos(a),layer.y,layer.x*sin(a)))
			if i>0 and j>0:
				var k:=i*(SIDES+1)+j
				for t in [k-SIDES-2,k-SIDES-1,k,k,k-1,k-SIDES-2]:st.add_index(t)
	if not _brick:
		_brick=ShaderMaterial.new()
		_brick.shader=BRICKWORK
	var flue:=MeshInstance3D.new()
	flue.name="Masonry"
	flue.mesh=st.commit()
	flue.material_override=_brick
	g.parent.add_child(flue)
	g.shade(.0,.013,.0,3.554,3.591,.847)
	for y:float in [1.609,2.449,h-.133]:
		var r:=lerpf(base,crown,(y-SHOULDER)/(h-SHOULDER))
		g.tube(.0,y,.0,r*2.+.052,.104,r*2.+.052,CINNAMON,M)
		g.hoop(.0,y+.058,.0,r*2.+.057,.058,r*2.+.057,GILT,S,Vector3.ZERO,true)
		for j in 8:
			var a:float=TAU*j/8.
			g.gem((r+.021)*cos(a),y,(r+.021)*sin(a),.085,.093,.084,REED,S,FRONT)
	g.turned("furnace_cap",[[.588,-.231],[.741,-.086],[.854,-.022],[.871,.084],
		[.831,.146],[.61,.146],[.579,.097],[.557,-.194]],Vector3(.0,h,.0),Vector3.ONE,VIOLET,S)
	g.hoop(.0,h+.129,.0,1.691,.092,1.69,GILT,S,Vector3.ZERO,true)
	g.hoop(.0,h+.05,.0,1.788,.046,1.789,PEACOCK,S,Vector3.ZERO,true)
	g.tube(.0,h-.209,.0,1.263,.048,1.26,DUSK,S)
	for j in 16:
		var a:float=TAU*j/16.
		g.box(.724*cos(a),h+.154,.724*sin(a),.078,.021,.144,REED,S,Vector3(.0,90.-rad_to_deg(a),.0))
	var c:=Site.STACK_BASES[index] as Vector2
	light(c.x,h+.191,c.y,"ffc465",.264,1.37)

func _palace(g:Geo) -> void:
	g.box(.0,.437,-9.717,28.531,1.349,3.325,VIOLET,S)
	g.box(.0,.136,-7.56,26.406,.336,.311,SANDAL,S)
	g.tube(.0,.276,-7.47,.073,26.119,.077,REED,S,SIDE)
	g.push(MOON_X,1.927,-7.671,Vector3(-4.,.0,.0),Vector3(1.,1.489,1.))
	_sky=card(g,SKY,"Sky of lanterns",Vector3(.0,.0,-.067),Vector3.ZERO,Vector2(11.693,2.621))
	moon(g,Vector3(.0,.0,.063),2.282,Vector3.ZERO,"ffe19b","4a2037",1.734)
	g.pop()
	for sign_x:float in [-1.,1.]:
		g.push(MOON_X+sign_x*3.241,1.939,-7.554,Vector3(-6.,.0,.0),Vector3(1.,1.119,1.))
		_crane(g,sign_x)
		g.pop()
		g.push(MOON_X+sign_x*8.377,.0,-8.506)
		_pavilion(g,sign_x)
		g.pop()
	for j in 21:
		var x:float=MOON_X+(j-10)*.536
		g.box(x,.179,-7.52,.461,.166,.193,LIQUOR,S)
		g.gem(x,.207,-7.405,.107,.117,.092,GILT,S,FRONT)

func _pavilion(g:Geo,sign_x:float) -> void:
	var w:=5.836
	g.box(.0,1.036,.0,w,1.673,1.714,SANDAL,S)
	g.box(.0,1.157,.843,w-.161,1.166,.097,POMELO,L)
	for i in 21:
		var x:float=(i-10)*.271
		g.box(x,1.146,.961,.052,1.373,.086,SANDAL,S)
		if i%2:g.box(x,1.403,.991,.243,.243,.065,SILK,S,Vector3(.0,.0,45.))
	for y in [.576,1.19,1.681]:g.box(.0,y,.973,w,.073,.108,CINNAMON,S)
	for i in 5:
		var x:float=(i-2)*1.404
		g.tube(x,1.122,.986,.177,1.688,.178,SILK,S)
		g.tube(x,.439,.986,.222,.129,.221,GILT,S)
		g.tube(x,1.834,.986,.227,.104,.225,REED,S)
	g.push(.0,1.991,.0)
	eave(g,w+.157,2.127,.389,ROOF,GILT,SANDAL)
	g.pop()
	g.push(.0,2.414,-.217)
	eave(g,w*.641,1.48,.437,PEACOCK,REED,SANDAL)
	g.pop()
	for k in 4:
		var x:float=(k-1.5)*1.413
		var pennant:=group(g,"Palace lights",Vector3(x,1.914,1.063))
		lantern(pennant,.0,-.448,.0,.641,.724,WAX if k%2 else ROUGE,CINNAMON)
		tassel(pennant,.0,-.799,.0,.61,SILK,GILT)
		pennant.flush()
		sway(pennant,Vector3.BACK,4.267,1.937,sign_x*x*.412)

func _crane(g:Geo,side:float) -> void:
	var dir:=-side
	var phase:=1.983 if dir>.0 else .0
	cloud_scroll(g,side*.604,-.912,.081,.947,GILT)
	cloud_scroll(g,dir*.839,-.481,.083,.617,REED)
	cloud_scroll(g,side*1.047,.957,.084,.721,REED)
	var bird:=group(g,"Red-crowned crane",Vector3(.0,.0,.119))
	# Long outstretched legs, red toes and a fan of black primary feathers.
	for step:float in [-1.,1.]:
		var ankle:=Vector3(-dir*1.377,.0+step*.084,.0)
		bird.rod(Vector3(-dir*.224,-.114,.0),ankle,.042,REED,S)
		bird.rod(ankle,ankle+Vector3(-dir*.279,.034,.0),.038,ROUGE,S)
		bird.rod(ankle,ankle+Vector3(-dir*.189,-.049,.0),.031,ROUGE,S)
	for k in 4:
		var y:float=-.144+k*.077
		leaf(bird,side*.618,y,.029,.141,.724,.089,CRANE,Vector3(.0,.0,dir*(79.-k*9.)),S)
	_wing(bird,dir,-1.,phase)
	bird.orb(.0,-.031,.03,1.198,.417,.322,WING,S,Vector3(.0,.0,6.*dir))
	taper(bird,"crane"+str(dir),PackedVector3Array([Vector3(dir*.283,.0,.0),Vector3(dir*.854,.107,.0),
		Vector3(dir*.569,.547,.0),Vector3(dir*1.026,.582,.0)]),.137,.069,WING,S,14)
	bird.orb(dir*1.037,.593,.013,.404,.277,.24,WING,S)
	bird.orb(dir*1.039,.707,.042,.217,.098,.137,ROUGE,S)
	bird.orb(dir*.977,.565,.104,.211,.127,.072,CRANE,S)
	bird.orb(dir*1.049,.601,.14,.053,.059,.039,DUSK,S)
	bird.cone(dir*1.445,.548,.011,.126,.557,.097,REED,S,Vector3(.0,.0,-dir*97.))
	_wing(bird,dir,1.,phase)
	bird.flush()
	sway(bird,Vector3.BACK,3.132,1.279,phase,Vector3(.0,.081,.0))

func _wing(g:Geo,dir:float,up:float,phase:float) -> void:
	# Rotate each layer about the actual shoulder, so the carved flight
	# feathers separate and close in silhouette on the upstroke.
	var wing:=group(g,"Wing",Vector3(dir*.123,.0,.132*up))
	for i in 7:
		var f:=float(i)/6.
		var a:=lerpf(.16,1.194,f)
		var u:=Vector3(-dir*sin(a),up*cos(a),.0)
		var span:=1.132+.177*sin(f*PI)
		var root:=u*span*.396
		var tip:=u*span*.758
		var pitch:=Vector3(.0,.0,rad_to_deg(a)*dir*up)
		leaf(wing,tip.x,tip.y,.019*i,.17,span*.503,.079,CRANE,pitch,S)
		leaf(wing,root.x,root.y,.044+.019*i,.247,span*.846,.086,WING if i%2 else QUARTZ,pitch,S)
	wing.orb(-dir*.11,up*.16,.107,.563,.507,.174,WING,S)
	wing.flush()
	sway(wing,Vector3.RIGHT,23.27,1.743,phase+.127*up)

func _barge(g:Geo,size:float,color:String,mark:int) -> void:
	# Three planks on each side climb to two pointed prows. The uppermost
	# plank leans outward, giving the sampan a hollow lantern-lit hull.
	g.push(.0,.0,.0,Vector3.ZERO,Vector3.ONE*size)
	var stations:=[Vector3(-1.697,.562,.037),Vector3(-1.194,.174,.371),
		Vector3(-.671,.079,.501),Vector3(.631,.079,.496),
		Vector3(1.189,.207,.359),Vector3(1.681,.621,.035)]
	for s:float in [-1.,1.]:
		for j in stations.size()-1:
			var a:Vector3=stations[j]
			var b:Vector3=stations[j+1]
			for k in 3:
				var t:float=k*.131
				var angle:=atan2((a.z-b.z)*s,b.x-a.x)
				var rise:=atan2(b.y-a.y,Vector2(b.x-a.x,b.z-a.z).length())
				var pitch:=Vector3(.0,rad_to_deg(angle),rad_to_deg(rise))
				var p:=a.lerp(b,.5)
				g.box(p.x,p.y+t,s*(p.z+t*.181),a.distance_to(b)+.062,.148,.072,
					[SANDAL,color,GILT][k],S,pitch)
			g.rod(Vector3(a.x,a.y+.347,s*(a.z+.054)),Vector3(b.x,b.y+.347,s*(b.z+.054)),.041,WAX,S)
	g.soft(.0,.067,.0,2.214,.167,.703,SANDAL,S)
	g.soft(.0,.167,.0,1.947,.089,.874,REED,S)
	for i in 5:g.box((i-2)*.337,.219,.0,.263,.043,.872,CINNAMON,S)
	for s in [-1.,1.]:
		g.orb(1.672*s,.939,.0,.137,.127,.141,POMELO,L)
	match mark:
		0:
			g.tube(.0,.269,.0,.937,.115,.919,PURPLE,S)
			lantern(g,.0,.742,.0,.794,.883,POMELO,SANDAL)
			for s in [-1.,1.]:lotus(g,.849*s,.237,.0,.659,LOTUS,true)
		1:
			for s in [-1.,1.]:
				lantern(g,.862*s,.509,.0,.579,.559,ROUGE,SANDAL)
			lotus(g,.0,.237,.0,1.108,VELLUM,true)
		_:
			for j in 3:
				lotus(g,(j-1)*.83,.224,.0,.861,LOTUS if j%2 else VELLUM,true)
	g.pop()

func _riverwalk(g:Geo) -> void:
	for side:float in [-1.,1.]:
		var x:=13.758*side-.051
		g.push(x,.0,.336,Vector3(.0,-90.*side,.0))
		_balustrade(g,15.766,1.096,9)
		for j in 4:
			var u:float=(j-1.5)*3.916
			var ferry:=group(g,"Lantern boat",Vector3(u,-.164,.005),Vector3(.0,sin(j*4.63)*9.,.0))
			_barge(ferry,1.057,SILK if j%2 else LAKE,(j+1)%3)
			ferry.flush()
			sway(ferry,Vector3.RIGHT,4.753,1.511,u*.63+side*2.4,Vector3(.084*side,.027,.079))
		for j in 23:
			var u:float=(j-11)*.811
			var v:float=.714 if j%2 else -.814
			_candle(g,Vector3(u,-.137,v),j)
		g.pop()
		motes(g,DUST,Vector3(x,2.146,.436),Vector3(1.319,1.069,15.852),73,.026,.096,2.357)
	g.push(.0,.0,8.411)
	_balustrade(g,25.632,.0,13)
	g.pop()
	for j in 6:
		var x:float=(j-2.5)*4.527
		var boat:=group(g,"Lamp procession",Vector3(x,-.159,9.679+.166*sin(x)),Vector3(.0,11.*sin(j*4.671),.0))
		_barge(boat,1.14,SILK if j%2 else LAKE,j%3)
		boat.flush()
		sway(boat,Vector3.BACK,3.697,1.217,x*.9,Vector3(.136,.033,.041))
	for k in 37:
		var x:float=(k-18)*.728
		_candle(g,Vector3(x,-.148,8.831+.08*sin(x)),k)
	for j in 7:
		var x:float=(j-3)*4.527
		lotus(g,x,-.148,9.719,.777,LOTUS,true)

func _balustrade(g:Geo,w:float,z:float,n:int) -> void:
	g.box(.0,-.198,z,w,.533,.323,INDIGO,S)
	g.box(.0,.093,z,w,.103,.309,SILK,S)
	g.box(.0,.172,z,w,.046,.291,REED,S)
	var length:=w/n
	for i in n+1:
		var x:float=(i-n*.5)*length
		g.tube(x,.317,z,.238,.516,.244,CINNAMON,S)
		g.tube(x,.591,z,.299,.117,.301,REED,S)
		g.orb(x,.717,z,.21,.244,.214,POMELO if i%2 else WAX,L)
		if i<n:
			g.tube(x+length*.5,.436,z,.089,length,.091,GILT,S,SIDE)
			g.tube(x+length*.5,.249,z,.039,length,.042,REED,S,SIDE)
			for k in 4:
				var u:float=x+(k+.5)*length*.25
				g.box(u,.339,z,.11,.118,.089,SILK,S,Vector3(.0,.0,45.))

func _candle(g:Geo,p:Vector3,k:int) -> void:
	g.push(p.x,p.y,p.z,Vector3(.0,float(k)*29.,.0))
	g.tube(.0,.096,.0,.326,.184,.331,SILK,S)
	g.tube(.0,.192,.0,.343,.051,.337,GILT,S)
	g.orb(.0,.262,.0,.239,.179,.241,WAX if k%3 else POMELO,L)
	if k%2:g.orb(.0,.347,.0,.096,.202,.092,VELLUM,N)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index>=100:
		_chimney(g,index-100)
		return
	plinth(g,w,d,.41,VIOLET,SANDAL,MARBLE)
	match index:
		0:
			# A narrow row of pole lanterns above the western railing.
			for i in 3:
				var x:float=(i-1)*w*.318
				var h:float=1.482 if i%2 else 1.149
				g.tube(x,.637,.0,.478,.449,.476,SILK,S)
				g.tube(x,.448,.0,.608,.111,.601,REED,S)
				g.tube(x,h*.5+.58,.0,.116,h,.115,SANDAL,S)
				g.tube(x,h+.322,.0,.684,.11,.683,GILT,S)
				lantern(g,x,h+.763,.0,.827,.892,WAX if i%2 else POMELO,SANDAL)
				g.tube(x,h+1.231,.0,.639,.121,.64,PEACOCK,S)
				g.gem(x,h+1.339,.0,.191,.276,.193,REED,S)
		1:
			g.box(.0,.483,.0,w*.897,.167,d*.881,SILK,S)
			g.box(.0,1.431,.0,w*.654,1.897,d*.643,CINNAMON,S)
			for turn in 4:
				g.push(.0,1.468,.0,Vector3(.0,turn*90.,.0))
				g.box(.0,.0,.924,1.777,1.647,.088,POMELO,L)
				for j in 7:g.box((j-3)*.277,.0,.974,.053,1.711,.043,SANDAL,S)
				for y in [-.523,.523]:g.box(.0,y,.986,1.867,.059,.048,SANDAL,S)
				g.pop()
			for x in [-1.,1.]:
				for z in [-1.,1.]:
					g.tube(x,1.46,z,.229,1.831,.233,SILK,S)
					g.tube(x,.691,z,.269,.26,.264,GILT,S)
			g.push(.0,2.331,.0)
			eave(g,w+.034,d-.017,.583,PEACOCK,GILT,SANDAL)
			g.pop()
			g.push(.0,2.881,-.17)
			eave(g,w*.683,d*.601,.471,ROOF,REED,SANDAL)
			g.pop()
		2:
			g.soft(.0,.489,.0,w-.163,.178,d-.147,INDIGO,S)
			for sign_x:float in [-1.,1.]:
				g.tube(1.579*sign_x,1.22,.0,.149,1.513,.15,SILK,S)
				g.tube(1.579*sign_x,.712,.0,.274,.37,.276,REED,S)
				g.tube(1.579*sign_x,1.913,.0,.271,.081,.274,GILT,S)
				g.orb(1.579*sign_x,2.041,.0,.206,.257,.201,WAX,L)
				lotus(g,sign_x*1.283,.574,.699,.662,LOTUS,true)
			g.tube(.0,1.96,.0,.072,3.481,.076,REED,S,SIDE)
			for u in [-.553,.447]:g.tube(u,1.726,.0,.031,.506,.032,REED,S)
			paper_carp(g,.0,1.373,.267,1.149,POMELO,SILK)
			g.push(.0,.567,.709,TOP)
			cloud_scroll(g,.0,.0,.012,.707,GILT)
			g.pop()

func stock(g:Geo,goods:Geo,w:float,d:float,_index:int) -> void:
	_bench(g,w,d,SANDAL,SILK,GILT,.563)
	for i in 4:
		var x:float=(i-1.5)*w*.238
		goods.tube(x,.626,.0,.729,.122,.733,INDIGO,S)
		lantern(goods,x,1.051,.0,.677,.773,ROUGE if i%2 else WAX,SANDAL)
		goods.hoop(x,1.473,.0,.291,.046,.288,GILT,S,FRONT)
		goods.orb(x,1.619,.0,.083,.123,.084,REED,S)
