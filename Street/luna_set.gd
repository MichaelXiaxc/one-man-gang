extends "res://gale_set.gd"
## Festival fittings and lunar phases. The same moon starts as a slim
## crescent on the river and grows across the eight final sets.
const Site=preload("res://atlas_luna.gd")
const MOON=preload("res://luna_moon.gdshader")
const FRACTION:=[.158,.25,.366,.504,.633,.753,.887,1.]
const MIDNIGHT:="142143"
const AZURITE:="263964"
const PORCELAIN:="e2f7ff"
const PARCHMENT:="ffe5ae"
const FRUIT:="ffad4b"
const JUJUBE:="a02932"
const CINNABAR:="e13d2e"
const LIQUOR:="5d202a"
const BRIGHT:="ffc44a"
const PEARL:="ffe8b3"
const BARK:="583036"
const FOREST:="155048"
const KINGFISHER:="199889"

func moon(g:Geo,at:Vector3,diameter:float,rotation:=FACE,lit:="ffdfa1",shade:="263759",power:=1.552) -> void:
	var mat:=card(g,MOON,"Moon",at,rotation,Vector2.ONE*diameter)
	mat.set_shader_parameter("phase",FRACTION[stage.level-41])
	mat.set_shader_parameter("sunny",Color.html(lit))
	mat.set_shader_parameter("dark",Color.html(shade))
	mat.set_shader_parameter("brightness",power)

func tassel(g:Geo,x:float,y:float,z:float,h:float,hue:String,cap:=GOLD) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*h)
	g.tube(0,-.196,0,.042,.407,.043,cap,S)
	g.orb(0,-.465,0,.143,.163,.147,hue,S)
	g.tube(0,-.539,0,.143,.059,.142,cap,S)
	g.cone(0,-.746,0,.179,.397,.181,hue,F)
	for k in [-1.,1.]:g.tube(.059*k,-.751,.053,.026,.424,.026,cap,F,Vector3(0.,0.,k*7.))
	g.pop()

func lantern(g:Geo,x:float,y:float,z:float,d:float,h:float,hue:String,trim:=BRASS,mat:=L) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3(d,h,d))
	g.turned("festival_lamp",[[0.,-.454],[.246,-.454],[.369,-.363],[.481,-.174],[.491,.0],[.481,.174],
		[.369,.363],[.246,.454],[.0,.454]],Vector3.ZERO,Vector3.ONE,hue,mat)
	for side in [-1.,1.]:
		g.tube(0,.448*side,.0,.546,.102,.549,trim,S)
		g.hoop(0,.345*side,0,.826,.031,.828,trim,S,Vector3.ZERO,true)
	for i in 6:
		var a:float=TAU*i/6.
		g.push(.0,.0,.0,Vector3(.0,rad_to_deg(a),.0))
		g.wire(PackedVector3Array([Vector3(.238,-.454,.0),Vector3(.576,-.221,.0),
			Vector3(.576,.221,.0),Vector3(.238,.454,.0)]),.023,trim,S,8)
		g.pop()
	g.pop()

func eave(g:Geo,w:float,d:float,h:float,tiles:String,ridge:String,rafters:String) -> void:
	# Concave sweep with kicked corners. Split the roof into narrow bays
	# across the width so both ridge and gutter follow the same curve.
	const PANELS:=8
	var dx:=w/PANELS
	for sign_z:float in [-1.,1.]:
		for i in PANELS:
			var a:float=i*2./PANELS-1.
			var b:float=(i+1)*2./PANELS-1.
			var x:float=(a+b)*w*.25
			var y0:=h*.63*pow(absf(a),3.2)
			var y1:=h*.63*pow(absf(b),3.2)
			var w0:=sqrt(dx*dx+(y1-y0)*(y1-y0))
			g.push(x,(y1+y0)*.5,.0,Vector3(0,0,rad_to_deg(atan2(y1-y0,dx))))
			var pitch:=atan2(h,d*.5)
			var span:=sqrt(h*h+d*d*.25)
			g.push(0,h*.5,d*.25*sign_z,Vector3(sign_z*rad_to_deg(pitch),.0,.0))
			g.box(.0,-.057,.0,w0+.046,.156,span+.124,rafters,S)
			g.box(.0,.046,.0,w0+.041,.099,span+.127,tiles,S)
			var n:=maxi(1,roundi(w0/.187))
			for k in n:
				var u:=((k+.5)/n-.5)*w0
				g.tube(u,.104,.0,.087,span+.161,.089,tiles,S,FRONT)
				g.tube(u,.096,.5*sign_z*(span+.156),.094,.034,.094,ridge,S,FRONT)
			g.pop()
			g.tube(.0,.0,.5*d*sign_z,.087,w0+.041,.089,ridge,S,SIDE)
			if sign_z>0.:g.tube(.0,h+.117,.0,.217,w0+.07,.214,ridge,S,SIDE)
			g.pop()
	for side:float in [-1.,1.]:
		g.gem(.5*side*w,h*1.677+.118,.0,.249,.287,.248,ridge,S)
		g.orb(.5*side*w,h*1.677+.277,.0,.135,.146,.133,PEARL,S)

func cloud_scroll(g:Geo,x:float,y:float,z:float,scale:float,hue:String) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*scale)
	for item in [[-.536,.0,.294],[-.046,.134,.398],[.484,.0,.238]]:
		g.bend(Vector3(item[0],item[1],.0),Vector3(item[2],.0,.0),Vector3(.0,item[2],.0),.0,PI,.062,hue,S,10)
	g.rod(Vector3(-.832,.0,.0),Vector3(.72,.0,.0),.053,hue,S)
	g.rod(Vector3(-.351,-.151,.0),Vector3(1.129,-.151,.0),.043,hue,S)
	g.bend(Vector3(.196,.212,.0),Vector3(.131,0,0),Vector3(0,.124,0),-.66,PI*1.25,.049,hue,S,8)
	g.pop()

func paper_carp(g:Geo,x:float,y:float,z:float,size:float,hue:String,fin:String,flip:=false) -> void:
	var fish:=group(g,"Carp lantern",Vector3(x,y,z),Vector3(-34.,0.,-4.))
	fish.push(.0,.0,.0,Vector3(0,180. if flip else .0,.0),Vector3.ONE*size)
	fish.turned("carp",[[.0,-.983],[.147,-.938],[.339,-.816],[.521,-.534],[.571,-.164],
		[.523,.184],[.37,.591],[.174,.893],[.115,1.012],[.0,1.051]],
		Vector3.ZERO,Vector3(1.,1.,.753),hue,L,Vector3(0.,.0,-90.))
	for rib in [[-.827,.713],[-.548,1.101],[-.18,1.184],[.181,1.099],[.49,.904],[.754,.584],[.922,.339]]:
		var diameter:float=rib[1]
		fish.hoop(rib[0],.0,.0,diameter,.022,diameter*.771,fin,S,SIDE,true)
	for sign_z:float in [-1.,1.]:
		fish.orb(-.551,.112,sign_z*.372,.356,.357,.118,PEARL,S)
		fish.orb(-.586,.113,sign_z*.428,.216,.223,.088,MIDNIGHT,S)
		fish.orb(-.629,.178,sign_z*.466,.068,.072,.029,IVORY,L)
		leaf(fish,.056,-.273,sign_z*.372,.284,.557,.117,fin,Vector3(.0,.0,53.),S)
		for k in 3:
			var sx:float=.012+.202*k
			fish.bend(Vector3(sx,.106,sign_z*(.451-.037*k)),Vector3(.102,.0,.0),Vector3(.0,.156,.0),PI*.5,PI*1.5,.033,fin,S,7)
	leaf(fish,-.061,.561,.0,.298,.684,.137,fin,Vector3(.0,.0,63.),S)
	fish.hoop(-.943,-.044,.0,.327,.064,.311,fin,S,SIDE)
	var tail:=group(fish,"Paper tail",Vector3(.881,.0,.0))
	for s in [-1.,1.]:
		leaf(tail,.194,s*.253,.0,.36,.777,.176,fin,Vector3(.0,.0,-s*41.),S)
		tail.rod(Vector3(.0,.0,.043),Vector3(.416,s*.49,.045),.021,GOLD,S)
	tail.flush()
	sway(tail,Vector3.UP,18.622,2.164,x)
	fish.pop()
	fish.flush()
	sway(fish,Vector3.BACK,4.731,1.649,x,Vector3(.0,.068,.0))

func lotus(g:Geo,x:float,y:float,z:float,diameter:float,hue:String,lit:bool) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*diameter)
	g.tube(.0,.044,.0,.73,.091,.722,FOREST,S)
	for k in 7:
		g.push(.0,.0,.0,Vector3(.0,k*(360./7.),.0))
		leaf(g,.0,.151,.254,.349,.519,.122,hue,Vector3(63.,.0,.0),S)
		leaf(g,.0,.246,.139,.286,.487,.143,PEARL if lit else hue,Vector3(34.,21.,.0),S)
		g.pop()
	g.tube(.0,.306,.0,.241,.277,.242,FRUIT,L if lit else S)
	if lit:g.orb(.0,.471,.0,.11,.211,.111,PEARL,N)
	g.pop()
