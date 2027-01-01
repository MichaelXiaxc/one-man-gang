extends "res://river_set.gd"

## Vintage dog-cup enclosure. Cut film is reeled above the sand track.
## A fully exposed negative freezes all five frames and lifts the crowd.
const CONTACT=preload("res://river_contact.gdshader")
const BOTTLE:="16513d"
const RACING:="0e6a49"
const LAWN:="4c8f4b"
const VANILLA:="ffe6ac"
const AMBER:="f4a338"
const PLUM:="712339"
const SKY:="56b9df"
const BLUE:="165877"
const COCOA:="6a3525"
const CORK:="b8753f"
const FILM:="1b2632"
const DYES:=["c97533","ead2a1","7b4d34","e9ae5d","67515b"]
const RIBBONS:=[SCARLET,SKY,ROSE,BLUE,AMBER]
var _screen:ShaderMaterial
var _crowd:Array=[]
var _reels:Array=[]
var _celebrate:=false

func live(frame) -> void:
	var value:=clampf(float(frame.show.get("exposure",0.)),0.,1.)
	_celebrate=value>=1. or frame.won
	if _screen:_screen.set_shader_parameter("exposure",1. if _celebrate else value)

func animate(t:float) -> void:
	super.animate(t)
	for row in _crowd:
		var offset:float=row[2]
		var xf:Transform3D=row[1]
		if _celebrate:
			var jump:=absf(sin(t*7.1+offset))
			xf.origin.y+=jump*.462
			xf.basis=xf.basis*Basis(Vector3.BACK,.097*cos(t*7.1+offset))
		else:
			xf.origin.y+=.029*sin(t*2.617+offset)
			xf.basis=xf.basis*Basis(Vector3.UP,.084*sin(t*2.161+offset))
		row[0].transform=xf
	for reel in _reels:
		var xf:Transform3D=reel[1]
		xf.basis=xf.basis*Basis(Vector3.BACK,.0 if _celebrate else -t*2.177)
		reel[0].transform=xf

func edge(g:Geo) -> void:
	# Racing box seats and spectators are in three independently moving rows.
	for side:float in [-1.,1.]:
		var x:=side*7.769
		g.soft(side*12.793,.071,-8.912,4.084,.991,3.417,BOTTLE)
		for j in 10:
			var a:=float(j)*2.399
			var u:float=side*(12.663+1.537*cos(a))
			var z:float=-8.899+.65*sin(a)
			g.orb(u,.606+.68*absf(sin(a)),z,1.15,1.58+.66*cos(a),1.371,MOSS if j%2==0 else LAWN)
			if j%2==0:
				sprig(g,u,.723,z+.786,.839,FERN,LEAF,9)
				blossom(g,u,1.247,z+.964,.483,ROSE,HONEY)
		_balloons(g,side*12.994,.429,-7.694,side>0.)
		for k in 3:
			var z:=-7.884-k*.852
			var y:=.252+.488*k
			g.box(x,y-.34,z,6.067,.732,.906,RACING if k%2==0 else BOTTLE)
			g.box(x,y+.048,z+.311,6.049,.096,.238,IVORY,S)
			g.box(x,y+.181,z-.227,6.074,.266,.259,COCOA)
			if k==2:continue
			for j in 3:
				var spectators:=group(g,"Grandstand",Vector3(x+(j-1)*1.99,y+.069,z-.023))
				for m in 2:
					var breed:=(k*5+j*2+m+int(side+1))%5
					spectators.push((m-.5)*.951,0,0,Vector3(-21.,-side*6.+m*9.,0))
					_fan(spectators,breed,((j+k+m)%3)==0)
					spectators.pop()
				spectators.flush()
				_crowd.append([spectators.parent,spectators.parent.transform,j*1.69+k*.947+side*.83])
		g.push(x,0,-7.579)
		_front_rail(g,6.11,7)
		g.pop()
		# Dog-ear rosettes on the two short ends of the course.
		g.push(side*13.596,-.154,.373,Vector3(0,-90.*side,0))
		g.box(0,-.073,0,16.369,.522,1.998,BOTTLE)
		g.box(0,.103,.789,16.364,.292,.422,VANILLA)
		g.box(0,.313,.837,16.436,.165,.227,RACING)
		for i in 8:
			var u:float=(i-3.5)*2.045
			g.soft(u,.458,-.065,2.017,.671,1.327,LAWN if i%2==0 else MOSS)
			g.soft(u,.678,-.065,1.913,.431,1.25,LEAF if i%2==0 else LAWN)
			if i%2==1:
				g.push(u,.979,-.057,Vector3(-55.,0,0))
				_rosette(g,1.027,RIBBONS[i%5])
				g.pop()
			else:
				flowerbox(g,u,.839,-.136,1.793,.491,TIMBER,[AMBER,IVORY,ROSE])
			g.box(u,.419,.914,.094,.417,.132,IVORY)
		g.pop()
		var z:=side*2.226+.697
		_flag(g,side*12.972,.419,z,side,SCARLET if side<0. else SKY)
		_flag(g,side*12.944,.419,-4.531,side,AMBER if side<0. else BLUE)
	_near_stands(g)
	# A low-profile skirt with the traditional chequerboard running board.
	g.box(0,-.367,-7.739,25.72,.943,.443,BOTTLE)
	g.box(0,.044,-7.489,25.64,.197,.177,IVORY)
	motes(g,DUST,Vector3(.03,1.028,-4.229),Vector3(20.,1.061,2.868),35,.018,.052,.778)
	light(0.,2.559,-5.787,"ffb574",1.95,5.37)

func _front_rail(g:Geo,w:float,n:int) -> void:
	g.box(0,.329,.049,w,.621,.118,BOTTLE)
	g.box(0,.652,.041,w+.056,.104,.198,IVORY)
	for j in n:
		var x:=(j+.5)*w/n-w*.5
		g.pennant(x,.436,.149,w*.824/n,.404,.056,RIBBONS[j%5],F)
		g.tube(x,.528,.181,.124,.037,.124,VANILLA,S,FRONT)

func _fan(g:Geo,breed:int,hat:bool) -> void:
	# Spaniels, terriers and floppy-eared hounds facing the tilted camera.
	var fur:String=DYES[breed] if rng.randf()>.27 else "f3e8c9"
	var ears:=COCOA if breed%2==0 else "ae613c"
	var vest:String=RIBBONS[(breed+2+rng.randi_range(0,2))%5]
	g.orb(0,.299,0,.601,.659,.548,vest)
	g.orb(0,.67,.066,.698,.633,.657,fur)
	if breed%2==0:g.orb(.151,.712,.289,.266,.283,.157,ears)
	for s in [-1.,1.]:
		g.orb(s*.283,.27,.122,.219,.283,.28,fur)
		if breed in [0,2]:
			g.cone(s*.249,.939,.055,.247,.331,.219,ears,0,Vector3(-15.,0,-16.*s))
		else:
			g.orb(s*.357,.659,.031,.228,.56,.268,ears,0,Vector3(-12.,0,17.*s))
		g.orb(.128*s,.712,.361,.087,.102,.066,INK,S)
		g.orb(.128*s-.009,.728,.391,.019,.023,.02,IVORY,L)
	g.orb(0,.596,.373,.362,.249,.236,IVORY)
	g.orb(0,.638,.481,.136,.089,.091,INK,S)
	g.orb(0,.486,.432,.091,.097,.079,ROSE)
	if hat:
		g.tube(0,.948,.053,.731,.068,.665,VANILLA,S)
		g.tube(0,1.052,.024,.498,.195,.507,VANILLA)
		g.tube(0,1.008,.024,.514,.076,.518,vest,S)
	else:
		g.box(-.294,.451,.36,.034,.794,.031,TIMBER,0,Vector3(-12.,0,23.))
		g.pennant(-.401,.759,.372,.229,.27,.041,vest,F,Vector3(0,0,-61.))

func _rosette(g:Geo,d:float,c:String) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*d)
	for s in [-1.,1.]:
		g.box(s*.119,-.493,-.049,.239,.603,.079,c,F,Vector3(0,0,17.*s))
		g.box(s*.147,-.65,.009,.228,.063,.052,IVORY,F,Vector3(0,0,17.*s))
	for i in 14:
		var a:float=TAU*i/14
		g.orb(.357*cos(a),.357*sin(a),0,.288,.174,.132,c,F,Vector3(0,0,rad_to_deg(a)))
	g.tube(0,0,.048,.731,.13,.731,HONEY,S,FRONT)
	g.tube(0,0,.127,.615,.053,.611,VANILLA,S,FRONT)
	g.orb(0,-.068,.168,.336,.207,.062,COCOA)
	for j in 3:g.orb((j-1)*.139,.105-.033*absf(float(j)-1.),.162,.105,.129,.063,COCOA)
	g.pop()

func _flag(g:Geo,x:float,y:float,z:float,side:float,c:String) -> void:
	g.tube(x,y+1.192,z,.069,2.361,.072,IVORY,S)
	g.orb(x,y+2.441,z,.149,.161,.148,HONEY,S)
	var banner:=group(g,"Race flag",Vector3(x,y+2.017,z),Vector3(0,side*-21.,0))
	for i in 4:
		for j in 3:
			banner.soft(side*(i+.5)*.261,(j-1)*.221,.091*sin(i*1.74),.277,.231,.061,c if (i+j)%2==0 else IVORY,F)
	banner.flush()
	sway(banner,Vector3.UP,11.,2.63,z)

func _near_stands(g:Geo) -> void:
	g.box(-.05,-.39,8.877,25.649,1.019,1.555,BOTTLE)
	g.box(-.05,.092,8.214,25.676,.151,.184,IVORY)
	g.box(-.05,.112,9.514,25.632,.452,.186,COCOA)
	for k in 64:
		var x:float=(k-31.5)*.397
		for j in 2:g.box(x,.127,8.551+.394*j,.395,.09,.391,IVORY if (k+j)%2==0 else BOTTLE,S)
	for i in 8:
		var x:float=(i-3.5)*3.172
		g.soft(x,.114,9.458,2.051,.376,.476,RACING)
		g.box(x,.306,9.463,1.849,.106,.374,VANILLA)
		g.push(x+1.569,.232,8.971,Vector3(-51.,0,0))
		_rosette(g,.814,RIBBONS[i%5])
		g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	g.shade(0,.01,.03,w*1.41+.22,d*1.41+.31,.814)
	match index:
		0,1:
			var c:=BLUE if index==0 else SCARLET
			g.soft(0,.226,0,w,.448,d,BOTTLE)
			g.soft(0,.456,0,w-.047,.177,d-.09,IVORY)
			g.soft(0,.661,0,w-.292,.298,d-.351,c,S)
			for s in [-1.,1.]:
				g.box(s*w*.376,.642,d*.431,.084,.241,.123,HONEY,S)
			_trophy(g,0,.842,-.062,1.661,c)
			for s in [-1.,1.]:
				blossom(g,s*w*.323,.884,d*.326,.523,c,HONEY)
				sprig(g,s*w*.327,.712,d*.324,.478,FERN,LEAF,5)
			light(-11.71 if index==0 else 11.751,2.797,-5.391,"ffe5a5",1.662,3.441)
		2:
			_projector(g,w,d)
		3:
			g.soft(0,.231,0,w,.46,d,COCOA)
			g.soft(0,.494,0,w-.046,.19,d-.132,IVORY)
			g.soft(0,.684,0,w-.213,.283,d-.34,RACING)
			for side in [-1.,1.]:
				g.push(.013,.812,side*1.167,Vector3(-12.,-(37.+side*16.),0))
				_press_box(g,side)
				g.pop()

func _trophy(g:Geo,x:float,y:float,z:float,d:float,c:String) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	g.tube(0,.053,0,.794,.121,.794,TIMBER,S)
	g.tube(0,.133,0,.662,.073,.662,HONEY,S)
	g.turned("river_cup",[[0.,.132],[.25,.132],[.258,.17],[.131,.241],[.086,.329],[.171,.391],
		[.292,.471],[.358,.632],[.388,.872],[.349,.859],[.317,.628],[.24,.526],[.147,.486],[.0,.473]],
		Vector3.ZERO,Vector3.ONE,"e5a134",S)
	g.hoop(0,.859,0,.797,.059,.797,"ffcf68",S,Vector3.ZERO,true)
	for s in [-1.,1.]:
		g.bend(Vector3(s*.354,.661,0),Vector3(s*.182,0,0),Vector3(0,.176,0),-PI*.6,PI*.6,.052,HONEY,S,13)
		g.box(s*.489,.419,.061,.117,.404,.047,c,F,Vector3(0,0,s*18.))
		g.box(s*.464,.362,.094,.114,.034,.034,IVORY,F,Vector3(0,0,s*18.))
	g.push(.0,.58,.347,Vector3(-21.,0,0))
	_rosette(g,.384,c)
	g.pop()
	g.pop()

func _projector(g:Geo,w:float,d:float) -> void:
	g.soft(0,.203,0,w,.427,d,BOTTLE)
	g.soft(0,.419,0,w-.092,.149,d-.111,HONEY,S)
	for s in [-1.,1.]:
		g.box(s*w*.368,1.218,-.113,.266,1.731,.444,COCOA)
		g.box(s*w*.368,.746,-.087,.324,.174,.551,STEEL,M)
	g.push(0,1.686,-.016,Vector3(-29.,0,0))
	g.soft(0,0,0,w-.084,2.289,.697,FILM,S)
	g.soft(0,0,.25,w-.257,2.038,.346,HONEY,S)
	g.soft(0,0,.364,w-.389,1.885,.233,BOTTLE,S)
	# A real film aperture inside the cast-metal clockwork frame.
	var contact:=MeshInstance3D.new()
	var panel:=QuadMesh.new()
	panel.size=Vector2(6.678,1.568)
	contact.name="Photo finish"
	contact.mesh=panel
	contact.transform=Transform3D(g.frame,g.offset+g.frame*Vector3(0,0,.513))
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_screen=ShaderMaterial.new()
	_screen.shader=CONTACT
	contact.material_override=_screen
	_materials.append(_screen)
	g.parent.add_child(contact)
	for side in [-1.,1.]:
		g.box(0,side*.869,.448,6.818,.069,.108,IVORY,S)
		var x:float=side*3.911
		g.tube(x,0,.489,1.127,.243,1.128,FILM,M,FRONT)
		var reel:=group(g,"Sprocket",Vector3(x,0,.646))
		reel.tube(0,0,0,.973,.14,.976,STEEL,C,FRONT)
		for j in 6:
			var a:float=TAU*j/6
			reel.tube(.329*cos(a),.329*sin(a),.079,.202,.031,.202,FILM,S,FRONT)
		reel.tube(0,0,.117,.288,.238,.288,HONEY,S,FRONT)
		reel.box(0,0,.254,.038,.178,.028,COCOA,S)
		reel.flush()
		_reels.append([reel.parent,reel.parent.transform])
		for s in [-1.,1.]:
			g.orb(x,s*.759,.526,.11,.112,.117,AMBER,A)
	g.pop()

func _press_box(g:Geo,side:float) -> void:
	for j in 3:
		var a:float=j*TAU/3
		g.rod(Vector3(.59*cos(a),.003,.59*sin(a)),Vector3(0,.754,0),.087,CORK,S)
	g.tube(0,.773,0,.53,.184,.546,FILM,M)
	g.soft(0,1.147,-.16,.892,.728,.799,FILM,S)
	g.box(0,1.127,.231,.834,.687,.093,COCOA)
	g.tube(0,1.132,.397,.568,.298,.571,STEEL,C,FRONT)
	g.tube(0,1.132,.597,.667,.239,.674,FILM,S,FRONT)
	g.tube(0,1.132,.738,.587,.074,.584,BLUE,V,FRONT)
	g.orb(0,1.132,.783,.459,.451,.137,"2c8bb8",V)
	g.orb(.076,1.213,.844,.117,.094,.043,IVORY,L)
	g.box(-.061,1.563,-.208,.379,.144,.197,STEEL,M)
	if side>0:
		g.tube(-.097,1.842,-.126,.576,.187,.578,STEEL,M,FRONT)
		g.orb(-.099,1.842,.022,.429,.421,.236,VANILLA,L)
	else:
		for i in 2:
			g.tube(-.24+i*.491,1.657,-.082,.484,.124,.488,STEEL,M,FRONT)
			g.tube(-.24+i*.491,1.657,.014,.126,.072,.126,FILM,M,FRONT)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,BOTTLE,CORK,VANILLA,.684)
	if index==0:
		for k in 3:
			var x:float=(k-1)*.922
			goods.tube(x,.961,0,.586,.526,.586,BLUE if k!=1 else SCARLET,S)
			goods.hoop(x,1.225,0,.623,.048,.623,VANILLA,S,Vector3.ZERO,true)
			for i in 3:goods.orb(x+.126*cos(i*2.094),1.293,.129*sin(i*2.094),.296,.29,.287,"ceef55",F)
	else:
		for i in 4:
			var x:float=(i-1.5)*w*.243
			_trophy(goods,x,.683,0,w*.196,RIBBONS[i])

func _balloons(g:Geo,x:float,y:float,z:float,blue:bool) -> void:
	var bunch:=group(g,"Pavilion balloons",Vector3(x,y,z))
	for j in 4:
		var u:float=.466*cos(j*2.341)
		var h:float=1.017+.317*j
		var v:float=.471*sin(j*2.341)
		var dye:String=[SKY if blue else SCARLET,AMBER,IVORY,BLUE if blue else ROSE][j]
		bunch.rod(Vector3.ZERO,Vector3(u,h,v),.016,IVORY,S)
		bunch.orb(u,h,v,.677,.88,.684,dye,V)
		bunch.cone(u,h-.441,v,.093,.114,.087,dye,S)
		bunch.orb(u-.104,h+.273,v+.199,.124,.149,.067,IVORY,L)
	bunch.flush()
	sway(bunch,Vector3.BACK,6.59,1.81,z+float(blue))



