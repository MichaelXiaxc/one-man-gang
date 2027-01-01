extends "res://reprise_set.gd"

## Midnight photo studio. Sprocket holes frame the old dog track and
## both edges of the deep blue negative protecting the moving camera.
const Track=preload("res://river_track.gd")
const Opera=preload("res://stage_dress.gd")
const VEIL=preload("res://reprise_veil.gdshader")
const HOUSE:="371331"
const PROSCENIUM:="58183b"
const DAMASK:="8b1c46"
const VELVET:="ba263f"
const ASPHALT:="162236"
const FILM:="22293d"
const RIM:="c88247"
const AMETHYST:="7760b8"
const SKY:="6dc3ed"
const LEMON:="ffdb7b"
const GALA:="ffaf53"
var _track
var _opera
var _sprockets:Array=[]
var _audience:Array=[]
var _photograph:=.0
var _celebrate:=false

func live(frame) -> void:
	super.live(frame)
	_photograph=clampf(float(frame.show.get("exposure",.0)),.0,1.)
	_celebrate=frame.won

func animate(t:float) -> void:
	super.animate(t)
	for pair in _sprockets:
		var pose:Transform3D=pair[1]
		pose.basis=pose.basis*Basis(Vector3.BACK,t*.786+_photograph*TAU*1.251)
		pair[0].transform=pose
	for row in _audience:
		var pose:Transform3D=row[1]
		var k:float=row[2]
		pose.origin.y+=absf(sin(t*6.67+k))*(.297 if _celebrate else .018)
		pose.basis=pose.basis*Basis(Vector3.UP,.082*sin(t*1.682+k))
		row[0].transform=pose

func edge(g:Geo) -> void:
	_track=borrow(Track)
	_opera=Opera.new()
	_opera.trim=GALA
	_marquee(g)
	_canopy(g)
	_footlights(g)
	for side:float in [-1.,1.]:
		g.push(-.054+side*13.638,.0,.351,Vector3(.0,-90.*side,.0))
		_pulleys(g,side)
		g.pop()
		light(side*8.753,2.162,-6.682,"fa4275",2.743,5.346)
		light(side*11.092,2.616,1.223,"734cdb",3.374,4.911)
	light(.0,2.837,-6.96,"ffbf72",1.716,3.117)
	light(6.322,2.817,5.727,"ff7a33",2.586,4.627)
	light(-7.661,2.061,1.737,"4f9ddb",1.271,3.471)
	motes(g,DUST,Vector3(.0,2.774,-7.639),Vector3(22.572,.386,.77),67,.013,.068,2.261)

func _marquee(g:Geo) -> void:
	g.box(-.05,.363,-9.393,25.644,1.651,3.147,HOUSE,S)
	g.box(.0,.333,-7.608,24.213,.772,.294,PROSCENIUM,S)
	g.box(.0,.713,-7.546,24.247,.033,.181,GOLD,M)
	for k in 42:
		var x:float=(k-20.5)*.531
		g.tube(x,1.947,-9.226,.719,2.393,.744,VELVET if k%2 else DAMASK,F)
	for s:float in [-1.,1.]:
		var x:float=s*7.432
		g.box(x,.879,-8.271,5.788,.244,1.441,PROSCENIUM,S)
		var section:=group(g,"First balcony",Vector3(x,.997,-8.223))
		for i in 5:
			var u:float=(i-2)*1.098
			_opera._seat(g,x+u,.933,-8.321,1.063)
			section.push(u,.287,.039,Vector3(-27.,-s*9.,.0))
			_track._fan(section,(i+int(s)+1)%5,i%2==1)
			section.pop()
		section.flush()
		_audience.append([section.parent,section.parent.transform,s*1.662])
		g.box(x,1.115,-7.684,5.742,.301,.111,DAMASK,S)
		g.tube(x,1.279,-7.666,.094,5.848,.096,GOLD,M,SIDE)
		for k in 6:
			var u:float=x+(k-2.5)*.982
			g.tube(u,.977,-7.677,.082,.589,.081,GOLD,M)
			g.orb(u,.816,-7.552,.133,.143,.133,LEMON,L)
			if k<5:g.valance(u+.493,.846,-7.587,.986,.511,.214,VELVET)
	g.push(.0,1.391,-7.983,Vector3(-19.,.0,.0))
	g.soft(.0,.0,.0,8.666,2.691,.319,HOUSE,S)
	g.soft(.0,.0,.135,8.537,2.476,.244,RIM,S)
	g.soft(.0,.0,.236,8.268,2.267,.217,PROSCENIUM,S)
	# The old silhouette reel runs independently of the real photograph.
	card(g,Track.CONTACT,"Archive strip",Vector3(.0,.0,.377),Vector3.ZERO,Vector2(5.226,1.455))
	for s:float in [-1.,1.]:
		g.box(.0,s*.836,.331,5.778,.103,.148,HONEY,S)
		_bulbs(g,Vector3(-3.887,s*1.11,.366),Vector3(3.887,s*1.11,.366),22,.117,LEMON)
		_reel(g,s*3.349,.0,.442,1.258)
	g.pop()

func _reel(g:Geo,x:float,y:float,z:float,d:float) -> void:
	g.tube(x,y,z,1.073*d,.193,1.073*d,ASPHALT,M,FRONT)
	var roller:=group(g,"Sprocket",Vector3(x,y,z+.107))
	roller.tube(.0,.0,.0,d,.089,d,STEEL,C,FRONT)
	roller.tube(.0,.0,.063,d*.909,.036,d*.908,GOLD,S,FRONT)
	for i in 6:
		var a:float=i*TAU/6.
		roller.tube(.298*d*cos(a),.298*d*sin(a),.102,.187*d,.057,.187*d,FILM,S,FRONT)
	roller.tube(.0,.0,.113,.327*d,.109,.328*d,ASPHALT,M,FRONT)
	roller.gem(.0,.0,.173,d*.158,.112,d*.157,CHAMPAGNE,M,FRONT)
	roller.flush()
	_sprockets.append([roller.parent,roller.parent.transform])

func _canopy(g:Geo) -> void:
	var r:=Atlas.SHADE_ZONE
	var q:=r.get_center()
	var h:=Atlas.SHADE_Y
	var awning:=group(g,"Darkroom canopy",Vector3(q.x,h,q.y))
	card(awning,VEIL,"Perforated cloth",Vector3.ZERO,TOP,r.size)
	for s:float in [-1.,1.]:
		var z:=r.size.y*.5*s
		awning.tube(-.238,.0,z,.079,r.size.x+.476,.083,STEEL,S,SIDE)
		awning.box(-.234,.056,z,r.size.x+.462,.051,.056,ASPHALT,S)
		awning.tube(2.583,.0,z,.133,.223,.133,RIM,S,SIDE)
		awning.rod(Vector3(-3.397,.479,z),Vector3(-1.656,.061,z),.048,RIM,M)
	for i in 4:
		var x:float=r.size.x*(i*.25-.5)
		awning.box(x,.012,.0,.043,.053,2.604,STEEL,S)
	awning.tube(2.634,.0,.0,.086,r.size.y+.19,.084,RIM,M,FRONT)
	for j in 8:
		var u:float=(j-3.5)*.312
		awning.box(2.642,-.119,u,.031,.227,.273,FILM,F)
		awning.box(2.666,-.133,u,.024,.091,.157,SKY,S)
	awning.flush()
	fade(awning.parent,r.grow_side(SIDE_TOP,2.213).grow_side(SIDE_RIGHT,.38))

func _footlights(g:Geo) -> void:
	g.box(-.05,-.039,8.922,28.349,.609,1.661,HOUSE,S)
	g.box(-.05,.321,8.914,28.176,.101,1.664,RIM,S)
	g.box(-.05,.397,8.962,28.088,.101,1.549,VELVET,F)
	g.box(-.05,.417,9.026,28.079,.086,1.181,PROSCENIUM,F)
	for i in 23:
		var x:float=(i-11)*1.207
		g.valance(x,.493,9.392,1.227,1.467,.249,DAMASK if i%2 else VELVET,Vector3(-73.,.0,.0))
		g.rod(Vector3(x,.172,8.411),Vector3(x,.556,8.672),.147,FILM,M)
		g.tube(x,.511,8.728,.459,.433,.461,FILM,S,Vector3(-41.,.0,.0))
		g.tube(x,.663,8.584,.449,.062,.449,RIM,S,Vector3(-41.,.0,.0))
		g.orb(x,.699,8.551,.327,.148,.308,LEMON if i%3 else SKY,L,Vector3(-41.,.0,.0))
	# A single broad sweep of the brass edge repeats the film arch on the floor.
	for side:float in [-1.,1.]:
		g.tube(13.109*side,.47,8.823,.578,1.104,.57,BRONZE,M)
		g.orb(13.109*side,1.061,8.829,.667,.652,.656,GALA,S)

func _pulleys(g:Geo,s:float) -> void:
	g.box(.0,-.026,.0,16.895,.504,2.031,ASPHALT)
	g.box(.0,.272,.0,16.831,.131,1.921,PROSCENIUM)
	for k in 23:
		var x:float=(k-11)*.707
		g.tube(x,.41,.0,.872,1.634,.879,DAMASK if k%2 else VELVET,F,FRONT)
	g.tube(.0,.897,.779,.164,16.085,.168,GOLD,S,SIDE)
	g.tube(.0,.867,-.461,.061,16.085,.066,RIM,S,SIDE)
	for i in 5:
		var x:float=(i-2)*3.756
		g.tube(x,.877,.0,1.236,.187,1.244,ASPHALT,S)
		g.tube(x,.995,.0,1.041,.107,1.047,RIM,S)
		g.push(x,1.057,-.044,Vector3(-71.,0,.0))
		_track._rosette(g,.983,VELVET if s<0 else AMETHYST)
		g.pop()
		if i<4:
			g.rod(Vector3(x+.36,.907,.051),Vector3(x+3.398,.907,.051),.052,HONEY,S)
			for j in 5:
				g.orb(x+.65+j*.613,.914,.074,.137,.138,.143,GALA,A)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	match index:
		0,1:_velvet(g,w,d,index==0)
		2:_orchestra(g,w,d)
		3:_boxes(g,w,d)

func _velvet(g:Geo,w:float,d:float,west:bool) -> void:
	var s:float=1. if west else -1.
	plinth(g,w,d,.467,HOUSE,PROSCENIUM,RIM)
	var panel:=d*.5
	for j in 2:
		var z:float=(j-.5)*panel
		g.push(.0,.426,z,Vector3(.0,90.*s,0.))
		g.box(.0,.896,-.463,panel-.073,1.819,.891,HOUSE,F)
		for i in 10:
			var x:float=(i-4.5)*panel*.1
			g.tube(x,.862,.112,.644,1.974,.579,VELVET if i%2 else DAMASK,F)
		for k in 2:
			var x:float=(k-.5)*panel*.49
			g.valance(x,1.771,.34,panel*.529,1.321,.739,VELVET,Vector3(-39.,0.,0.))
			g.valance(x,1.993,.221,panel*.535,.912,.621,"e24247",Vector3(-44.,0.,0.))
		for h:float in [.289,1.147,2.159]:
			g.box(.0,h,.411,panel-.029,.076,.109,GOLD,M)
		for u:float in [-1.,1.]:
			var x:=u*(panel*.5-.18)
			g.tube(x,1.062,.312,.274,2.289,.278,RIM,M)
			g.orb(x,2.287,.306,.39,.397,.396,GALA,S)
		g.soft(.0,.441,.729,panel*.772,.322,.49,PROSCENIUM,S)
		g.tube(.0,.683,.895,.076,panel*.793,.071,GOLD,M,SIDE)
		g.pop()
		for k in 3:
			var z0:float=z+(k-1)*.557
			g.push(-s*.331,2.381,z0,Vector3(-63.,s*14.,.0))
			g.star(.0,.0,.0,.489,.493,.09,GOLD,S,Vector3(.0,.0,19.))
			g.pop()
		if (west and j==0) or (not west and j==1):
			g.tube(-s*.34,1.832,z+.573,.127,2.212,.125,RIM,M)
			g.push(-s*.363,2.961,z+.53,Vector3(-58.,12.*s,.0))
			_reel(g,.0,.0,.0,1.423)
			g.pop()
		else:
			g.tube(-s*.362,1.782,z+.537,.127,2.122,.126,GOLD,M)
			g.push(-s*.372,2.88,z+.483,Vector3(-58.,12.*s,.0))
			g.tube(.0,.0,.0,1.551,.188,1.547,HOUSE,S,FRONT)
			_track._rosette(g,1.478,AMETHYST if west else SKY)
			g.pop()

func _orchestra(g:Geo,w:float,d:float) -> void:
	# A compact theatre organ rises from the east orchestra pit.
	plinth(g,w,d,.481,HOUSE,PROSCENIUM,HONEY)
	g.soft(.0,.58,.0,w-.19,.237,d-.263,DAMASK,F)
	g.soft(.0,.832,.396,w-.571,.476,2.453,ASPHALT,S)
	for j in 17:
		var x:float=(j-8)*.288
		var height:float=.679+pow(absf(x/2.304),1.517)*1.573
		var y:=.67+height*.5
		g.tube(x,y,.624,.244,height,.247,RIM,M)
		g.tube(x,.657+height,.624,.287,.082,.284,GOLD,S)
		g.tube(x,.703+height,.624,.206,.034,.207,ASPHALT,S)
		g.box(x,.566+height,.763,.131,.091,.039,BRONZE,M)
	for side:float in [-1.,1.]:
		g.push(side*2.138,1.163,-.438,Vector3(-31.,23.*side,.0))
		g.turned("pit_horn",[[.075,.0],[.102,.321],[.196,.621],[.339,.753],[.587,.862],
			[.617,.919],[.579,.973],[.477,.875],[.227,.693],[.116,.537],[.0,.501]],Vector3.ZERO,Vector3.ONE,GOLD,S)
		g.hoop(.0,.927,.0,1.243,.093,1.244,GALA,S)
		g.tube(.0,.621,.0,.318,.076,.32,BRONZE,S)
		g.pop()
	g.push(.0,1.293,1.384,Vector3(-42.,.0,.0))
	g.soft(.0,.0,.0,4.313,.877,.192,HOUSE,S)
	g.soft(.0,.0,.097,4.248,.768,.112,RIM,S)
	for j in 22:
		var x:float=(j-10.5)*.182
		g.soft(x,.012,.201,.175,.588,.093,BONE,S)
		if j<21 and j%7 in [0,1,3,4,5]:g.box(x+.091,.154,.252,.107,.327,.093,INK,S)
	g.pop()
	for j in 5:
		var x:float=(j-2)*.993
		_opera._seat(g,x,.693,-1.443,1.)
		if j==1 or j==3:
			g.push(x,1.017,-1.34,Vector3(-19.,0.,0.))
			_track._fan(g,j,true)
			g.pop()

func _boxes(g:Geo,w:float,d:float) -> void:
	plinth(g,w,d,.425,HOUSE,PROSCENIUM,RIM)
	for j in 2:
		var z:float=.636-j*1.234
		var y:float=.469+j*.197
		g.box(.0,y-.134,z,w-.316,.267,1.301,HOUSE,F)
		var pair:=group(g,"Critics",Vector3(.0,y+.372,z))
		for k in 3:
			var x:float=(k-1)*1.013
			_opera._seat(g,x,y,z,1.046)
			if (k+j)%3!=0:
				pair.push(x,.0,.073,Vector3(-21.,-11.,.0))
				_track._fan(pair,(k*2+j)%5,j==1)
				pair.pop()
		pair.flush()
		_audience.append([pair.parent,pair.parent.transform,j*2.713])
	g.box(.0,.623,d*.46,w-.116,.261,.118,DAMASK,F)
	_bulbs(g,Vector3(-w*.46,.814,d*.468),Vector3(w*.46,.814,d*.468),10,.117,GALA)



