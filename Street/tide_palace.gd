extends "res://tide_set.gd"

## The tide palace. A pair of gilded carp flank the torii. Mother-of-pearl,
## vermilion and blue coral carry the restaurant into the underwater garden.
const INK_WOOD:="331929"
const LACQUER_RED:="ad2735"
const TANGERINE:="fc6a34"
const HIBISCUS:="ec4160"
const SAKURA:="fbabb8"
const MAGENTA:="973251"
const VIOLET:="665383"
const MIDNIGHT:="181937"
const PEARL:="edfff7"
const WASHI:="ffdb9a"
const DARK_GOLD:="b87b38"
const FUCHSIA:="df4f85"
const REEF:="2d5162"
const SUSHI_RICE:="ffefcc"

func edge(g:Geo) -> void:
	# An open lintel and layered roof sit behind the rotating banquet.
	g.box(.0,-.153,-8.471,25.933,.629,2.108,INK_WOOD)
	for side:float in [-1.,1.]:
		g.push(side*6.974,.0,-7.862)
		g.box(0,1.193,0,7.363,2.656,.273,LACQUER_RED,S)
		for k in 5:
			var x:float=(k-2)*1.456
			g.box(x,1.226,.134,1.354,2.007,.211,INK_WOOD)
			g.box(x,1.274,.247,1.234,1.847,.088,WASHI,L)
			for j in 5:g.box(x,1.257+(j-2)*.324,.307,1.286,.049,.07,LACQUER_RED)
			for j in 3:g.box(x+(j-1)*.315,1.278,.307,.037,1.853,.065,LACQUER_RED)
			if k in [1,3]:
				var hang:=group(g,"Silk lantern",Vector3(x,2.633,.414))
				_lantern(hang,1.097,k==3)
				hang.flush()
				sway(hang,Vector3.BACK,6.59,1.728,x)
		g.box(0,2.549,0,7.667,.203,.746,DARK_GOLD,S)
		for k in 19:
			g.tube((k-9)*.406,2.688,.073,.431,1.301,.421,MIDNIGHT,S,Vector3(106.,0,0))
			g.tube((k-9)*.406,2.521,.722,.198,.091,.198,GOLD,S,FRONT)
		g.pop()
		for j in 4:
			var u:float=side*(10.739+.636*j)
			g.orb(u,.29,-8.429,1.414,1.173,1.337,REEF)
			sprig(g,u,.817,-8.324,.817,JADE,TURQUOISE,6)
			if j%2==1:_coral(g,u,.717,-8.564,FUCHSIA if side>0. else TANGERINE)
		g.push(side*13.589,-.103,.376,Vector3(0,-side*90.,0))
		_reef(g,side)
		g.pop()
		light(side*6.901,2.618,-6.691,"ff753d",1.761,4.072)
		light(side*10.31,3.583,-3.362,"ffa799",1.231,4.246)
	_torii(g)
	# The front gallery is low, with large globes hidden just below the lip.
	g.box(-.05,-.274,8.834,25.571,.849,1.457,MIDNIGHT)
	g.box(-.05,.134,8.296,25.654,.127,.347,LACQUER_RED,S)
	g.box(-.05,.231,8.183,25.647,.074,.161,GOLD,S)
	for j in 13:
		var x:float=(j-6)*1.938
		g.soft(x,.143,8.986,1.877,.247,.883,INK_WOOD)
		if j%2==0:
			g.push(x,.207,8.841,Vector3(-41.,0,0))
			_fan(g,1.011,HIBISCUS if j%3==0 else TANGERINE)
			g.pop()
		else:
			g.tube(x,.233,8.813,.699,.132,.718,DARK_GOLD)
			g.orb(x,.493,8.814,.498,.531,.484,WASHI,L)
			for s in [-1.,1.]:
				sprig(g,x+s*.618,.189,8.871,.54,JADE,TURQUOISE,5)
	motes(g,BUBBLE,Vector3(0.,.187,-7.614),Vector3(22.169,.57,.283),29,.049,.159,2.023)

func _torii(g:Geo) -> void:
	g.push(0.,.009,-7.875)
	for side:float in [-1.,1.]:
		g.tube(side*2.931,1.341,0,.326,2.686,.341,LACQUER_RED,S)
		g.tube(side*2.931,.268,0,.404,.571,.406,MIDNIGHT)
		for y in [.607,2.124,2.568]:
			g.tube(side*2.931,y,0,.383,.126,.391,GOLD,S)
		g.rod(Vector3(0,2.674,.0),Vector3(side*2.934,2.812,.0),.298,LACQUER_RED,S)
		g.rod(Vector3(side*2.934,2.821,.0),Vector3(side*3.719,3.129,.0),.321,LACQUER_RED,S)
		g.rod(Vector3(0,2.821,.0),Vector3(side*2.934,2.959,.0),.166,INK_WOOD)
		g.rod(Vector3(side*2.934,2.965,.0),Vector3(side*3.719,3.263,.0),.183,INK_WOOD)
		_lantern_at(g,side*2.213,2.124,.171,.997)
		g.bend(Vector3(side*1.067,2.817,.161),Vector3(1.052,0,0),Vector3(0,.82,0),PI,TAU,.051,CHAMPAGNE,S,16)
	g.box(0,2.192,.003,7.192,.214,.194,LACQUER_RED,S)
	g.box(0,2.142,.086,7.237,.081,.067,GOLD,S)
	g.push(0,2.021,.093,Vector3(-32.,0,0))
	g.tube(0,0,0,1.781,.236,1.784,INK_WOOD,S,FRONT)
	g.hoop(0,0,.128,1.764,.102,1.766,GOLD,S,FRONT,true)
	g.tube(0,0,.113,1.473,.192,1.492,LACQUER_RED,S,FRONT)
	_fan(g,1.127,WASHI)
	g.pop()
	for j in 13:
		var x:float=(j-6)*.401
		g.orb(x,.146,-.221,.947,.841,.842,REEF)
		sprig(g,x,.217,.099,.638,IVY,JADE,4)
	g.pop()

func _fan(g:Geo,d:float,c:String) -> void:
	g.push(0,-.323*d,.252,Vector3.ZERO,Vector3.ONE*d)
	for k in 11:
		var a:float=deg_to_rad((k-5)*10.7)
		g.push(0,0,0,Vector3(0,0,rad_to_deg(a)))
		g.pennant(0,.576,.009,.158,.506,.036,c if k%2==0 else SAKURA,F)
		g.box(0,.335,.043,.023,.671,.029,GOLD,S)
		g.orb(0,.811,.042,.061,.069,.047,GOLD,S)
		g.pop()
	g.tube(0,0,.084,.137,.069,.138,GOLD,S,FRONT)
	g.pop()

func _lantern_at(g:Geo,x:float,y:float,z:float,d:float) -> void:
	var lamp:=group(g,"Hanging lantern",Vector3(x,y,z))
	_lantern(lamp,d,true)
	lamp.flush()
	sway(lamp,Vector3.BACK,6.139,1.961,x*.481)

func _lantern(g:Geo,d:float,red:bool) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*d)
	g.tube(0,-.145,0,.046,.307,.046,GOLD)
	g.orb(0,-.78,0,.707,.993,.718,VERMILION if red else WASHI,L)
	for j in 7:
		var q:float=(j-3)*.122
		var r:=.716*sqrt(1.-pow(q/.504,2.))
		g.hoop(0,-.78+q,0,r,.037,r,LACQUER_RED if red else DARK_GOLD,S,Vector3.ZERO,true)
	g.tube(0,-.327,0,.41,.142,.418,INK_WOOD)
	g.tube(0,-1.232,0,.403,.153,.407,INK_WOOD)
	g.orb(0,-1.393,0,.168,.176,.168,GOLD,S)
	g.cone(0,-1.573,0,.134,.247,.135,VERMILION,F)
	g.pop()

func _reef(g:Geo,side:float) -> void:
	g.box(.0,-.102,.031,16.327,.68,1.997,REEF)
	g.box(.0,.22,.899,16.23,.213,.297,LACQUER_RED,S)
	g.box(.0,.345,.897,16.227,.083,.291,GOLD,S)
	for k in 9:
		var x:float=(k-4)*1.797
		g.orb(x,.338,-.108,1.926,1.106,1.677,REEF)
		g.orb(x+.367,.313,.382,.732,.781,.636,MIDNIGHT)
		if k%3==0:
			_jelly(g,x,1.511,-.227,k*side)
		else:
			_coral(g,x,.583,-.148,TANGERINE if (k%3==1) else FUCHSIA)
		sprig(g,x-.493,.61,.221,.743,JADE,TURQUOISE,5)
		if k%2==0:g.star(x+.467,.678,.497,.453,.449,.151,APRICOT,S,Vector3(-43.,-6.,k*27.))
	motes(g,BUBBLE,Vector3(.0,.519,.241),Vector3(15.334,.606,1.348),22,.048,.219,2.121)

func _jelly(g:Geo,x:float,y:float,z:float,phase:float) -> void:
	var jelly:=group(g,"Moon jelly",Vector3(x,y,z))
	jelly.orb(0,.151,.0,.941,.66,.962,"ef90de",V)
	jelly.tube(.0,.056,.0,.895,.116,.894,"da61b8",L)
	for k in 6:
		var a:=TAU*k/6.
		var x0:=.311*cos(a)
		var z0:=.311*sin(a)
		jelly.orb(x0,.0,z0,.316,.246,.307,SAKURA,V)
		jelly.wire(PackedVector3Array([Vector3(x0,.0,z0),Vector3(x0+.127,-.481,z0),Vector3(x0-.26,-.461,z0-.236),Vector3(x0+.086,-.832,z0-.12)]),.039,"fb93de",S,8)
	jelly.flush()
	sway(jelly,Vector3.BACK,7.43,1.67,phase,Vector3(.062,.177,.059))

func _coral(g:Geo,x:float,y:float,z:float,c:String) -> void:
	g.push(x,y,z)
	for k in 5:
		var a:float=(k-2)*.473
		var end:=Vector3(sin(a)*.743,.784+.341*cos(a*2.7),cos(a*7.1)*.246)
		var root:=Vector3(sin(a)*.073,.0,.027)
		g.rod(root,end,.109,c,S)
		g.orb(end.x,end.y,end.z,.132,.139,.127,c,S)
		for s in [-1.,1.]:
			var branch:=end*.533+Vector3(.197*s,.287,.112)
			g.rod(end*.533,branch,.076,c,S)
			g.orb(branch.x,branch.y,branch.z,.093,.094,.092,c,S)
	g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	plinth(g,w,d,.511,INK_WOOD,LACQUER_RED,GOLD)
	if index==2:
		_pearl(g,w,d)
		return
	var side:=1. if index==0 else -1.
	g.tube(0,.694,0,3.12,.338,3.152,MIDNIGHT,S)
	g.hoop(.0,.837,.0,3.097,.191,3.097,GOLD,S,Vector3.ZERO,true)
	g.tube(0,.872,.0,2.967,.113,2.967,JADE,V)
	for s in [-1.,1.]:
		g.orb(s*1.363,.593,1.026,.923,.618,.729,REEF)
		sprig(g,s*1.317,.651,1.061,.737,IVY,CELADON)
		g.star(s*1.29,.91,1.279,.523,.547,.239,HIBISCUS,S,Vector3(-51.,0.,31.*s))
		_coral(g,s*1.394,.577,-1.13,TANGERINE if s<0. else SAKURA)
	var carp:=group(g,"Koi",Vector3(.014,1.786,-.043),Vector3(-21.,side*-19.,side*13.))
	_carp(carp,side,index==0)
	carp.flush()
	sway(carp,Vector3.UP,6.528,1.451,side,Vector3(.027,.107,.046))
	motes(g,BUBBLE,Vector3(side*1.127,1.239,.462),Vector3(.994,.237,.539),13,.064,.217,1.928)

func _carp(g:Geo,side:float,red:bool) -> void:
	var dye:=TANGERINE if red else PEARL
	var fin:=VERMILION if red else GOLD
	g.turned("palace_carp",[[.0,-1.12],[.263,-1.039],[.419,-.842],[.686,-.443],[.787,.098],[.758,.497],
		[.689,.828],[.453,1.193],[.204,1.309],[.0,1.322]],Vector3(0,0,0),Vector3.ONE,dye,V,Vector3(0,0,-side*90.))
	g.orb(.173*side,-.321,.007,1.669,.938,1.334,WASHI,S)
	for k in 3:
		var x:float=(.361-k*.379)*side
		g.orb(x,.529,.03,.437,.504,.788,VERMILION if k%2==0 else fin,S)
	for j in 3:
		var x:float=(.213-.376*j)*side
		var radius:=.788-.066*j
		for k in 3:
			var a:float=(k-1)*.485
			g.bend(Vector3(x-.029*cos(a),radius*sin(a),radius*cos(a)-.077*j),Vector3(-side*.168,.0,.0),Vector3(0,.155*cos(a),-.155*sin(a)),-PI*.51,PI*.51,.029,GOLD,S,8)
	g.orb(.801*side,.202,.579,.464,.46,.259,IVORY,S)
	g.orb(.849*side,.21,.666,.259,.272,.155,INK,S)
	g.orb(.871*side,.272,.743,.086,.082,.056,MILK,L)
	g.orb(.951*side,-.089,.512,.199,.091,.081,HIBISCUS,S)
	g.hoop(1.269*side,-.169,.039,.477,.166,.466,fin,S,Vector3(0.,-12.*side,side*72.))
	g.wire(PackedVector3Array([Vector3(1.138*side,-.113,.278),Vector3(1.574*side,-.349,.568),
		Vector3(1.426*side,-.693,.632),Vector3(1.242*side,-.548,.618)]),.042,GOLD,S,13)
	leaf(g,-.07*side,-.382,.631,.421,.974,.326,fin,Vector3(-24.,0.,-side*64.),S)
	var tail:=group(g,"Silk fin",Vector3(-side*.883,-.056,0.))
	for s in [-1.,1.]:
		leaf(tail,-side*.456,s*.346,.029,.703,1.252,.429,fin,Vector3(0,0,side*s*53.),V)
		leaf(tail,-side*.498,s*.371,.148,.346,.828,.169,GOLD,Vector3(0,0,side*s*51.),S)
	tail.flush()
	sway(tail,Vector3.UP,18.5,2.43,side)

func _pearl(g:Geo,w:float,d:float) -> void:
	g.soft(0,.552,-.016,w-.38,.234,d-.394,MIDNIGHT,S)
	for s in [-1.,1.]:
		_coral(g,s*1.98,.717,-1.392,CORAL if s>0. else FUCHSIA)
		sprig(g,s*1.913,.681,.821,.929,JADE,TURQUOISE)
		g.star(s*1.843,.689,1.878,.643,.693,.194,TANGERINE,S,Vector3(-86.,15.,28.))
	g.push(0,.673,-1.213)
	g.orb(0,.087,.068,3.46,.268,.96,MAGENTA,S)
	for side in [-1.,1.]:
		for k in 4:
			leaf(g,side*(.596+.261*k),.151,.213,.852,1.219,.24,SAKURA,Vector3(-74.,side*(32.+11.*k),0),V)
	_shell(g,false)
	var half:=group(g,"Scallop lid",Vector3.ZERO,Vector3(-104.,.0,.0))
	_shell(half,true)
	half.flush()
	sway(half,Vector3.RIGHT,6.741,1.837,.629)
	g.orb(0,1.018,1.332,1.627,1.64,1.636,PEARL,V)
	g.orb(-.367,1.556,1.789,.296,.211,.223,COTTON,L)
	g.pop()
	light(9.174,2.774,6.667,"ef84d6",1.154,3.574)
	motes(g,BUBBLE,Vector3(0.,.863,.062),Vector3(3.191,.608,2.21),22,.078,.182,1.845)

func _shell(g:Geo,lid:bool) -> void:
	# Scalloped ribs travel all the way from the hinge to the lip.
	var key:="tide_shell_top" if lid else "tide_shell_base"
	if not g.assets.has(key):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		const STEPS:=72
		const BANDS:=10
		for side in [-1.,1.]:
			var first:=0 if side<0. else (STEPS+1)*(BANDS+1)
			for j in range(BANDS+1):
				var r:=.047+.953*j/BANDS
				for k in range(STEPS+1):
					var a:float=(float(k)/STEPS-.5)*2.671
					var rib:=cos(32.917*a)
					var x:=sin(a)*r*(1.976+.087*rib)
					var z:=cos(a)*r*(2.69+.128*rib)
					var y:float=(.447*r*r+.094*rib*r)*(-1. if lid else 1.)+.038*side
					st.set_uv(Vector2(float(k)/STEPS,r))
					st.add_vertex(Vector3(x,y,z))
					if j>0 and k>0:
						var i:=first+j*(STEPS+1)+k
						if side>0.:
							for v in [i-STEPS-2,i-STEPS-1,i,i,i-1,i-STEPS-2]:st.add_index(v)
						else:
							for v in [i-STEPS-2,i,i-STEPS-1,i,i-STEPS-2,i-1]:st.add_index(v)
		st.generate_normals()
		g.assets[key]=st.commit()
	g._put(key,V,Vector3.ZERO,Vector3.ONE,SAKURA if lid else "f8c8bf",Vector3.ZERO)
	for j in 13:
		var a:float=(j-6)*TAU/32.917
		var y:float=-.573 if lid else .573
		g.orb(2.046*sin(a),y,2.741*cos(a),.293,.173,.286,IVORY,V)
		g.wire(PackedVector3Array([Vector3(.047*sin(a),0,.116*cos(a)),Vector3(.593*sin(a),y*.091,.818*cos(a)),
			Vector3(1.323*sin(a),y*.416,1.821*cos(a)),Vector3(2.068*sin(a),y,2.771*cos(a))]),.047,WASHI,S,10)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,INK_WOOD,LACQUER_RED,GOLD,.592)
	for j in 3:
		var x:float=(j-1)*w*.323
		goods.push(x,.601,.0,Vector3(0,10.*cos(float(j+index)*1.91),0))
		goods.tube(0,.097,0,.912,.141,.89,MIDNIGHT,S)
		goods.hoop(0,.174,0,.916,.072,.898,GOLD,S,Vector3.ZERO,true)
		if (index+j)%2==0:
			for i in 3:
				var a:float=TAU*i/3
				var u:=.207*cos(a)
				var z:=.212*sin(a)
				goods.tube(u,.354,z,.392,.371,.394,"13392e",S)
				goods.tube(u,.553,z,.341,.053,.346,SUSHI_RICE)
				goods.box(u,.586,z,.164,.038,.162,TANGERINE,S,Vector3(0,i*19.,0))
		else:
			goods.soft(0,.319,0,.591,.296,.667,SUSHI_RICE)
			goods.soft(0,.559,0,.637,.254,.773,"f6b943",S)
			goods.box(0,.493,0,.166,.427,.787,"13392e")
		goods.pop()


