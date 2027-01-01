extends "res://reprise_set.gd"

## The two parade gates have been joined over the audience. Silk and
## lanterns are kept beyond the rail, leaving the whole cast free to
## carry the five poles. The two lions salute only after the hand-off.
const Gate=preload("res://luna_dragon.gd")
const DimSum=preload("res://expo_teahouse.gd")
const SILK=preload("res://reprise_brocade.gdshader")
const LIGHTS=preload("res://reprise_lanterns.gdshader")
const RED_TILE:="a53230"
const TEMPLE:="123f52"
const LAC:="781e2c"
const TILES:="156276"
const BORDER:="441837"
const POMELO:="faac35"
const CORN:="ffe292"
const VELVET:="bb2430"
const MINT:="3fbaa4"
const SAPPHIRE:="159295"
const PATINA:="116866"
const DARK_GOLD:="a85a24"
const CAP:="dd8730"
var _arch
var _tea
var _heads:Array=[]
var _guests:Array=[]
var _flames:Array=[]
var _pennants:ShaderMaterial
var _lamps:ShaderMaterial
var _cheering:=false
var _lit_at:float=INF

func live(frame) -> void:
	super.live(frame)
	_cheering=frame.won
	if not _cheering:_lit_at=INF

func animate(t:float) -> void:
	super.animate(t)
	if _cheering and is_inf(_lit_at):_lit_at=t
	var age:=maxf(-1.,t-_lit_at)
	_pennants.set_shader_parameter("ovation",age)
	_lamps.set_shader_parameter("ovation",age)
	for entry in _heads:
		var pose:Transform3D=entry[1]
		var s:float=entry[2]
		var u:float=age-(.134 if s<.0 else .0)
		var lift:=smoothstep(.0,.193,u)
		var bounce:=sin(9.82*u)*exp(-1.877*maxf(.0,u))*lift
		pose.origin.y+=.046*sin(t*1.4+s)+.366*lift+.347*bounce
		pose.origin.z-=.087*lift
		pose.basis=pose.basis*Basis(Vector3.BACK,.061*sin(1.549*t+s)+s*(.104*bounce-.092*lift))
		pose.basis=pose.basis*Basis(Vector3.RIGHT,-.187*lift-.068*bounce)
		entry[0].transform=pose
	for entry in _guests:
		var pose:Transform3D=entry[1]
		var k:float=entry[2]
		var leap:=smoothstep(.0,.154,age-entry[3])
		pose.origin.y+=.019*sin(2.31*t+k)+.167*leap*absf(sin(6.387*t+k))
		pose.basis=pose.basis*Basis(Vector3.BACK,(.061+.14*leap)*sin(2.424*t+k))
		entry[0].transform=pose
	for item in _flames:
		var u:float=age-item[2]
		var strike:=smoothstep(.0,.169,u)
		item[0].light_energy=item[1]+item[3]*strike*(1.979+.412*sin(t*6.187))

func edge(g:Geo) -> void:
	_arch=borrow(Gate)
	_tea=borrow(DimSum)
	_edges(g)
	_theatre(g)
	_silks(g)
	_east_box(g)
	_front_rail(g)
	light(-11.721,2.251,-4.162,"ffb13d",2.336,4.338)
	light(-10.642,2.496,.167,"ff733d",1.663,4.091)
	light(11.988,2.496,.311,"55e4d9",2.183,3.964)
	for x:float in [-8.006,-.25,8.124]:
		var strength:=.52 if absf(x)<1. else 1.
		var glow:=light(x,1.566,-6.844,"ff9825",2.119*strength,4.377)
		_flames.append([glow,glow.light_energy,(12.71-x)*.032,strength])
	motes(g,DUST,Vector3(-.15,1.681,-7.692),Vector3(25.76,1.527,.511),126,.016,.059,1.783)
	for s:float in [-1.,1.]:
		motes(g,DUST,Vector3(13.146*s,1.184,-.032),Vector3(1.823,.914,16.307),73,.021,.061,2.013)

func _edges(g:Geo) -> void:
	# Recess the bronze seats around the cut-outs. The glass cover and
	# the lower return channel are separate moving components.
	for r:Rect2 in [Atlas.ORCHESTRA,Atlas.EAST_WELL,Atlas.GLASS_STREET]:
		var center:=r.get_center()
		pipe_rect(g,r.grow(.099),-.077,.169,LAC)
		pipe_rect(g,r.grow(.043),-.021,.068,CAP)
		pipe_rect(g,r.grow(.171),-.014,.053,DARK_GOLD)
		rim_studs(g,r.grow(.113),.004,.461,.056,CORN)
		for dx:float in [-.5,.5]:
			for dz:float in [-.5,.5]:
				g.box(center.x+dx*(r.size.x+.226),.009,center.y+dz*(r.size.y+.226),.134,.016,.134,POMELO,S,Vector3(.0,45.,.0))

func _theatre(g:Geo) -> void:
	g.box(-.05,-.096,-8.84,27.227,.766,2.747,BORDER,S)
	g.box(-.05,.283,-7.895,27.445,.279,.862,LAC,S)
	g.box(-.05,.411,-7.808,27.693,.055,.654,LAC,S)
	g.box(-.05,.443,-7.545,27.691,.024,.113,POMELO,S)
	g.box(-.05,.897,-8.639,27.887,1.563,.684,BORDER,S)
	for s:float in [-1.,1.]:
		var tile:=TILES if s<0. else RED_TILE
		var post:=TEMPLE if s<0. else LAC
		var curtain:=PATINA if s<0. else VELVET
		g.push(-.05+s*7.643,.0,-8.323)
		for i in 3:
			var x:=3.847*(i-1)
			g.box(x,.905,.059,3.783,1.051,.342,post,S)
			g.box(x,1.012,.197,3.622,.757,.152,curtain,S)
			for j in 9:
				var dx:=x+(j-4)*.395
				g.box(dx,.69,.289,.343,.246,.067,CAP,S,Vector3(.0,.0,45.))
				g.box(dx,.69,.337,.179,.142,.067,BORDER,S,Vector3(.0,.0,45.))
			g.box(x,1.496,.121,3.939,.141,.587,post,S)
			g.box(x,1.417,.261,3.894,.048,.396,POMELO,S)
		for i in 4:
			var dx:=3.847*(i-1.5)
			g.tube(dx,.827,.197,.323,1.511,.326,post,S)
			for y:float in [.484,1.318]:
				g.tube(dx,y,.196,.426,.134,.423,POMELO,S)
			g.box(dx,1.437,.212,.561,.127,.613,post,S)
		for i in 2:
			g.push(-3.779 if i==0 else 3.779,1.713,-.177)
			eave(g,3.839,1.096,.397,tile,POMELO,post)
			g.pop()
		g.push(.0,2.051,-.572)
		eave(g,3.729,.683,.189,tile,POMELO,post)
		g.pop()
		for j in 3:
			var x:=.971*(j-1)
			var palette:=[CORN,"e0e8ea",POMELO] if s<0 else ["e79577",CORN,"e0e8ea"]
			_guest(g,x,palette[j],j,s)
		g.soft(.0,1.131,.497,3.491,.193,.214,LAC,S)
		g.box(.0,1.233,.517,3.612,.052,.231,POMELO,S)
		g.pop()
	# The centre span is open behind a carved, gilt phoenix crest.
	g.push(-.05,1.13,-8.369,FACE)
	_phoenix(g)
	g.pop()
	_fire(g)

func _fire(g:Geo) -> void:
	var bulbs:=group(g,"Opening lanterns")
	var profile:=[[.0,-.454],[.246,-.454],[.369,-.363],[.481,-.174],[.491,.0],[.481,.174],[.369,.363],[.246,.454],[.0,.454]]
	for i in 28:
		var x:float=(i-13.5)*.919-.05
		if absf(x)<1.764:continue
		var rise:=.014*absf(absf(x)-7.)
		var y:=.781+rise
		var z:=-7.766
		var cool:=i%2==0
		bulbs.turned("Overture",profile,Vector3(x,y,z),Vector3(.596,.732,.61),CORN if cool else VELVET,L)
		g.tube(x,1.343,z,.041,.49,.041,CAP,S)
		for s:float in [-1.,1.]:
			g.tube(x,y+.328*s,z,.323,.083,.321,DARK_GOLD,S)
			g.hoop(x,y+.231*s,z,.534,.027,.536,CAP,S,Vector3.ZERO,true)
		g.tube(x,y-.431,z,.079,.151,.076,POMELO,F)
	bulbs.flush()
	_lamps=_recloth(bulbs,LIGHTS)

func _recloth(batch:Geo,shader:Shader) -> ShaderMaterial:
	var mat:=ShaderMaterial.new()
	mat.shader=shader
	for mesh:MultiMeshInstance3D in batch.parent.get_children():
		mesh.material_override=mat
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.extra_cull_margin=.584
	_materials.append(mat)
	return mat

func _phoenix(g:Geo) -> void:
	g.soft(.0,.0,.0,4.264,2.063,.633,LAC,S)
	g.soft(.0,.0,.314,4.074,1.896,.197,POMELO,S)
	g.soft(.0,.0,.436,3.934,1.743,.117,BORDER,S)
	# Inlaid wing feathers sit proud of the entablature. Their tips
	# break the silhouette of the two independent roofs.
	for s:float in [-1.,1.]:
		for i in 5:
			var a:float=.572-.227*i
			var span:=1.987-.167*i
			g.push(.219*s,-.164-.041*i,.546+i*.028,Vector3(.0,.0,s*rad_to_deg(a)))
			g.orb(s*span*.5,.0,.0,span,.297,.133,DARK_GOLD,S)
			g.orb(s*span*.526,.046,.031,span*.986,.249,.157,CORN if i%2==0 else POMELO,S)
			g.orb(s*span*.712,.06,.092,span*.429,.104,.087,VELVET if i%2==0 else SAPPHIRE,S)
			g.pop()
		for j in 3:
			g.push(.104*s,-.161,.684,Vector3(.0,.0,s*(33.+j*17.)))
			g.orb(.271*s,.0,.0,.543,.168,.117,SAPPHIRE,S)
			g.pop()
	g.orb(.0,-.18,.767,.592,.992,.323,POMELO,S,Vector3(.0,.0,-19.))
	g.orb(-.079,-.137,.817,.431,.861,.219,CINNABAR,S,Vector3(.0,.0,-22.))
	g.orb(.123,.311,.728,.416,.483,.325,POMELO,S)
	g.orb(.089,.338,.794,.279,.264,.297,CORN,S)
	g.orb(.121,.372,.951,.084,.086,.042,BORDER,S)
	g.cone(.434,.288,.791,.254,.409,.157,FRUIT,S,Vector3(.0,.0,-102.))
	for i in 3:
		g.orb(.039-i*.147,.582-i*.053,.717,.116,.451,.126,CINNABAR,S,Vector3(.0,.0,27.+i*21.))
	for i in 3:
		g.orb((i-1)*.162,-.627,.76,.119,.316,.097,CORN,S,Vector3(.0,.0,(i-1)*32.))

func _silks(g:Geo) -> void:
	var cloth:=group(g,"Embroidered procession")
	var panel:=PlaneMesh.new()
	panel.size=Vector2.ONE
	panel.subdivide_width=23
	panel.subdivide_depth=15
	g.assets["pageant_silk"]=panel
	for i in 9:
		var x:float=(i-4)*2.79-.05
		cloth._put("pageant_silk",F,Vector3(x,.26,8.384),Vector3(2.769,1.444,1.581),TILES if i%2==0 else RED_TILE,Vector3.ZERO)
		for s:float in [-1.,1.]:
			g.soft(x+.979*s,.284,8.442,.13,.132,.197,POMELO,S)
	for s:float in [-1.,1.]:
		var x:float=12.733*s-.05
		g.box(x+.646*s,-.878,.345,1.582,.601,16.381,BORDER,S)
		g.box(x,.057,.345,.266,.263,16.056,LAC,S)
		g.tube(x,.194,.345,.091,16.123,.093,POMELO,S,FRONT)
		for j in 6:
			var z:float=(j-2.5)*2.661+.345
			cloth._put("pageant_silk",F,Vector3(x,.182,z),Vector3(2.641,1.889,1.791),PATINA if j%2==0 else LAC,Vector3(0.,s*90.,0.))
			for dv:float in [-.932,.932]:g.soft(x,.235,z+dv,.188,.108,.109,POMELO,S)
		for j in 7:
			var z:float=(j-3)*2.661+.345
			if absf(z)<1.46 or (s<.0 and z<-3.):continue
			g.push(x+.682*s,.11,z)
			g.tube(.0,.429,.0,.287,.851,.291,LAC,S)
			g.tube(.0,.88,.0,.34,.083,.341,POMELO,S)
			var lantern_h:=1.288+.067*sin(2.014*j)
			lantern(g,.0,lantern_h,.0,.733,.854,POMELO if j%2==0 else CINNABAR)
			g.pop()
	cloth.flush()
	_pennants=_recloth(cloth,SILK)

func _front_rail(g:Geo) -> void:
	g.box(-.05,-.667,9.177,28.682,.525,2.059,BORDER,S)
	g.box(-.05,-.173,8.361,27.157,.461,.46,LAC,S)
	g.box(-.05,.092,8.339,27.175,.134,.369,RED_TILE,S)
	g.tube(-.05,.217,8.297,.113,27.246,.112,POMELO,S,SIDE)
	for j in 10:
		var x:float=(j-4.5)*2.79-.05
		g.tube(x,.141,8.377,.163,.431,.167,RED_TILE,S)
		g.tube(x,.346,8.377,.199,.121,.192,POMELO,S)
		g.orb(x,.406,8.377,.169,.174,.17,CORN,L)
		g.tube(x,.21,9.101,.064,1.427,.067,DARK_GOLD,S,FRONT)

func _east_box(g:Geo) -> void:
	g.push(13.578,.0,-.05)
	_headrest(g,1.937,3.06,false)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index==1:
		_headrest(g,w,d,true)
		return
	plinth(g,w,d,.48,BORDER,LAC,POMELO)
	g.soft(.0,.528,.0,w-.147,.187,d-.197,BORDER,S)
	for s:float in [-1.,1.]:
		g.tube(s*1.094,1.374,-.366,.233,1.904,.231,LAC,S)
		for y:float in [.659,2.148]:
			g.tube(s*1.094,y,-.366,.266,.131,.265,POMELO,S)
	g.push(.0,1.273,-.623,Vector3(18.,0.,-12.))
	_arch._drum(g,2.351)
	_arch._stick(g,-.277,1.883,.006,29.)
	_arch._stick(g,.307,1.883,.049,-28.)
	g.pop()
	for s:float in [-1.,1.]:
		g.push(s*.673,.679,1.026,Vector3(17.,.0,.0))
		_arch._gong(g,1.093)
		_arch._stick(g,.061*s,.292,.0,s*47.)
		g.pop()

func _headrest(g:Geo,w:float,d:float,west:bool) -> void:
	var side:float=-1. if west else 1.
	var base:=LAC if west else TEMPLE
	var color:=VELVET if west else PATINA
	plinth(g,w,d,.509,BORDER,base,POMELO)
	g.soft(.0,.597,.0,w-.144,.191,d-.156,color,F)
	g.tube(.0,.733,.061,1.796,.259,1.799,BORDER,S)
	g.tube(.0,.857,.057,1.832,.074,1.833,POMELO,S)
	g.tube(.0,.959,.054,1.761,.173,1.752,color,F)
	for s:float in [-1.,1.]:
		g.tube(.0,.719,1.321*s,.087,w-.287,.09,CAP,S,SIDE)
		for i in 5:
			g.orb((i-2)*.287,.831,1.326*s,.146,.147,.143,CORN,S)
	g.push(.0,1.39,.254,Vector3(-49.,-side*7.,side*3.),Vector3.ONE*.565)
	var head:=group(g,"Foshan lion")
	_tea._lion(head,west)
	head.flush()
	_heads.append([head.parent,head.parent.transform,side])
	g.pop()

func _guest(g:Geo,x:float,hue:String,id:int,s:float) -> void:
	var guest:=group(g,"Family balcony",Vector3(x,1.344,.386),Vector3(-38.,.0,.0))
	guest.orb(.0,-.143,.0,.669,.491,.653,VELVET if id==1 else PATINA,S)
	guest.orb(.0,.296,.0,.797,.644,.674,hue,S)
	for side:float in [-1.,1.]:
		guest.orb(.281*side,.513,.0,.238,.244,.174,hue,S)
		guest.orb(.28*side,.53,.065,.153,.154,.086,LAC,S)
		guest.orb(.149*side,.296,.311,.093,.119,.084,BORDER,S)
		guest.orb(.231*side,.174,.251,.112,.073,.019,"ec6251",S)
		guest.orb(.29*side,.0,.183,.197,.257,.213,hue,S)
	guest.orb(.0,.154,.32,.234,.148,.065,PARCHMENT,S)
	guest.orb(.0,.194,.354,.077,.067,.045,BORDER,S)
	guest.tube(.0,.552,.0,.472,.123,.453,VELVET if id==1 else TEMPLE,S)
	guest.tube(.0,.612,.0,.396,.114,.399,CAP,S)
	guest.orb(.0,.719,.0,.143,.149,.143,VELVET,F)
	guest.flush()
	_guests.append([guest.parent,guest.parent.transform,1.232*x+s,.414-.262*s])



