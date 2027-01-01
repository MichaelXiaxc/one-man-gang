extends "res://tide_set.gd"

## Moon tide observatory. A clockwork sky stands behind the pool. In the
## southern dome the telescope and its shutter share a rotating azimuth.
const SKY=preload("res://tide_sky.gdshader")
const MIDNIGHT:="151634"
const INDIGO:="353566"
const ULTRAMARINE:="314ba0"
const LAPIS:="31559d"
const PLUM:="583950"
const AMETHYST:="77589c"
const TWILIGHT:="a588df"
const STARLIGHT:="ffdf94"
const WARM:="f19339"
const GILT:="e2a953"
const ICE:="81dbf9"
const DARK:="211b3b"
const BRICK:="674050"

func edge(g:Geo) -> void:
	# Stars are set into an actual vertical backdrop between the brass rails.
	g.box(.0,-.08,-8.161,25.667,.271,1.461,MIDNIGHT,S)
	g.tube(.0,.094,-7.511,.057,25.611,.061,GILT,S,SIDE)
	for j in 16:
		var u:float=(j-7.5)*1.554
		if absf(u)>2.:g.star(u,.081,-7.864,.247,.243,.044,STARLIGHT,S,TOP)
	g.push(.0,.0,-.873)
	g.box(.0,1.327,-8.216,25.678,2.977,1.033,MIDNIGHT)
	card(g,SKY,"Celestial chart",Vector3(0.,1.459,-7.649),Vector3.ZERO,Vector2(25.683,2.953))
	for y in [.148,.511,2.771]:
		g.tube(0,y,-7.663,.107,25.744,.107,GILT,S,SIDE)
	for j in 9:
		var x:float=(j-4)*3.174
		g.tube(x,1.468,-7.623,.164,2.971,.167,INDIGO,S)
		g.orb(x,2.997,-7.617,.248,.247,.249,STARLIGHT,L)
		for y in [.211,.5,2.603,2.811]:
			g.tube(x,y,-7.622,.219,.112,.226,GILT,S)
		if j not in [3,4,5]:
			var center:=x+1.558 if x<0. else x-1.558
			g.bend(Vector3(center,1.772,-7.561),Vector3(1.473,0,0),Vector3(0,.847,0),.0,PI,.062,GILT,S,18)
			var planet:=group(g,"Hanging planets",Vector3(center,2.559,-7.561))
			_planet(planet,j)
			planet.flush()
			sway(planet,Vector3.BACK,7.,1.241,j*.937)
	g.pop()
	for side:float in [-1.,1.]:
		g.push(side*13.709,-.19,.42,Vector3(0,-side*90.,0))
		_garden(g,side)
		g.pop()
		_turret(g,side*13.638,-7.889,1.774)
		light(side*6.69,1.79,-6.829,"b78ef5",2.19,4.381)
		light(side*12.282,1.993,-1.054,"80cfff",2.328,4.746)
	g.push(0,1.334,-8.321,Vector3(-8.,0,0),Vector3(.961,1.119,.669))
	_armillary(g)
	g.pop()
	_balcony(g)
	motes(g,DUST,Vector3(0,2.334,-7.287),Vector3(23.36,1.942,.481),44,.027,.061,1.469)
	motes(g,DUST,Vector3(.02,1.216,8.773),Vector3(21.331,1.361,.973),31,.032,.081,1.209)

func _star(g:Geo,x:float,y:float,z:float,d:float,c:String) -> void:
	g.push(x,y,z,Vector3.ZERO,Vector3.ONE*d)
	for r in [0.,90.,180.,270.]:
		g.push(0.,0.,0.,Vector3(0.,0.,r))
		g.cone(0,.213,0,.173,.467,.105,c,S)
		g.pop()
	g.orb(0,0,0,.256,.262,.149,STARLIGHT,L)
	g.pop()

func _planet(g:Geo,i:int) -> void:
	var c:String=[TWILIGHT,ICE,WARM,AMETHYST,STARLIGHT][i%5]
	var r:=.296+.147*sin(i*2.318)
	g.rod(Vector3(0,0,0),Vector3(0,-.971,0),.026,GILT,S)
	g.orb(0,-.891,.041,r*2.,r*2.,r*2.,c,V)
	g.hoop(0,-.892,.024,r*3.19,.063,r*3.188,GILT,S,Vector3(-24.,0.,21.+i*4.5),true)
	for side in [-1.,1.]:
		var x:float=.649*side
		var drop:float=1.011+.297*cos(i*2.134+side)
		g.rod(Vector3(x,-.071,.0),Vector3(x,-drop,.0),.021,BRASS,S)
		_star(g,x,-drop,.0,.431,STARLIGHT)

func _armillary(g:Geo) -> void:
	# The open brass sphere rotates on its tilted polar axis.
	g.soft(0,0,.022,3.958,2.186,.227,MIDNIGHT,S)
	for side:float in [-1.,1.]:
		g.tube(side*1.547,.073,.124,.783,.141,.781,INDIGO,S,FRONT)
		var pinion:=group(g,"Clock pinion",Vector3(side*1.582,.061,.243))
		gear(pinion,0,0,0,.976,14,GILT)
		pinion.flush()
		spin(pinion,Vector3.BACK,side*.633)
	g.hoop(0,0,.128,2.927,.143,2.928,GILT,S,FRONT,true)
	g.tube(0,0,.151,2.731,.181,2.732,MIDNIGHT,S,FRONT)
	g.hoop(0,0,.267,2.581,.046,2.581,AMETHYST,S,FRONT,true)
	for k in 18:
		var a:=TAU*k/18.
		g.orb(1.243*cos(a),1.243*sin(a),.337,.092,.091,.091,STARLIGHT,L)
	g.push(0.,0.,.384,Vector3(0.,0.,-24.))
	var rotor:=group(g,"Armillary")
	for j in 3:
		rotor.hoop(0.,0.,0.,2.124,.058,2.124,GILT,S,Vector3(90.,60.*j,0.),true)
	rotor.hoop(0.,0.,0.,2.167,.101,2.167,STARLIGHT,S,Vector3(0,0,-23.),true)
	rotor.tube(0.,0.,0.,.064,2.541,.063,GILT,S)
	rotor.orb(0,0,0,.838,.842,.84,"ffbc65",L)
	rotor.flush()
	spin(rotor,Vector3.UP,.469)
	for side in [-1.,1.]:g.orb(.0,side*1.164,.0,.177,.184,.181,STARLIGHT,S)
	g.pop()

func _garden(g:Geo,side:float) -> void:
	g.box(0,-.114,.011,16.392,.717,2.287,INDIGO,S)
	g.box(0,.358,.886,16.374,.263,.409,PLUM,S)
	g.box(0,.533,.921,16.388,.119,.315,GILT,S)
	for j in 9:
		var x:float=(j-4)*1.758
		g.soft(x,.261,-.082,1.703,.338,1.384,MIDNIGHT)
		if j%3==1:
			g.push(x,.471,.0,Vector3(0.,side*51.,0.))
			_scope(g,.734)
			g.pop()
		elif j%3==0:
			g.push(x,.466,-.027,Vector3(-51.,0.,0.))
			var dial:=group(g,"Star dial")
			dial.tube(0,0,0,1.346,.216,1.353,ULTRAMARINE,S,FRONT)
			dial.hoop(0,0,.117,1.328,.095,1.331,GILT,S,FRONT,true)
			_star(dial,0,0,.156,1.153,STARLIGHT)
			for k in 8:
				var a:=TAU*(k+.5)/8.
				dial.orb(.486*cos(a),.486*sin(a),.184,.082,.081,.076,ICE,L)
			dial.flush()
			spin(dial,Vector3.BACK,side*.183)
			g.pop()
		else:
			g.tube(x,.629,.0,.922,.461,.923,AMETHYST,S)
			g.hoop(x,.819,.0,.986,.104,.989,GILT,S)
			g.orb(x,1.162,.0,.871,.864,.871,ICE,L)
			g.hoop(x,1.176,.0,1.361,.06,1.36,GILT,S,Vector3(23.,0.,-23.),true)
		g.tube(x+.825,.776,.942,.083,.617,.079,GILT,S)
		g.orb(x+.828,1.088,.943,.129,.134,.126,STARLIGHT,L)
	g.tube(0,1.073,.943,.044,16.357,.043,GILT,S,SIDE)

func _turret(g:Geo,x:float,z:float,d:float) -> void:
	g.push(x,.0,z,Vector3.ZERO,Vector3(d*.5,1.,d*.5))
	g.tube(0,1.102,0,1.889,2.291,1.884,INDIGO,S)
	for j in 8:
		var a:float=TAU*j/8.
		g.push(.923*sin(a),1.519,.924*cos(a),Vector3(0,rad_to_deg(a),0))
		g.soft(0,.0,.0,.364,.877,.102,MIDNIGHT)
		g.box(0,.0,.052,.237,.746,.093,STARLIGHT,L)
		g.pop()
	g.hoop(0,2.178,0,2.039,.157,2.039,GILT,S)
	g.orb(0,2.267,0,1.869,1.746,1.873,LAPIS,V)
	g.tube(0,3.131,0,.107,.476,.107,GILT,S)
	g.orb(0,3.404,0,.194,.192,.191,STARLIGHT,L)
	g.pop()

func _balcony(g:Geo) -> void:
	g.box(.0,-.212,8.782,25.683,.801,1.365,MIDNIGHT,S)
	for j in 15:
		var x:float=(j-7)*1.696
		g.soft(x,.257,8.782,1.649,.189,1.174,INDIGO,S)
		g.box(x,.329,8.316,1.698,.177,.091,GILT,S)
		if j%3==1:
			g.tube(x,.368,8.861,.901,.143,.899,AMETHYST,S)
			g.hoop(x,.476,8.861,.892,.058,.892,GILT,S,Vector3.ZERO,true)
			g.push(x,.524,8.861,Vector3(-77.,0.,0.))
			_star(g,0,0,0,.718,ICE if j%2 else STARLIGHT)
			g.pop()
		elif j%3==0:
			for k in 3:
				g.soft(x,.413+.096*k,8.893,.829,.117,.776,[PLUM,STARLIGHT,LAPIS][k],S,Vector3(0,9.47*cos(k*1.661+j),0))
			g.orb(x,.866,8.853,.503,.483,.508,TWILIGHT if j%2==0 else ICE,V)
			g.hoop(x,.867,8.853,.849,.043,.811,GILT,S,Vector3(-33.,0.,17.),true)
		else:
			for side in [-1.,1.]:
				g.tube(x+side*.414,.469,8.903,.214,.792,.214,GILT,S,FRONT)
				g.tube(x+side*.414,.473,8.899,.235,.146,.231,PLUM,S,FRONT)
			g.soft(x,.437,8.811,.801,.123,.718,GILT,S)
			g.soft(x,.512,8.798,.689,.071,.612,MIDNIGHT,S)
			for j0 in 4:
				g.orb(x+.193*sin(j0*1.55),.549,8.77+.212*cos(j0*2.891),.058,.064,.079,STARLIGHT,L)
		g.box(x+.828,.374,8.946,.144,.458,1.184,PLUM,S)
		g.orb(x+.823,.631,8.561,.141,.147,.144,STARLIGHT,L)
	g.box(0,.251,9.327,25.743,.178,.216,GILT,S)

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	plinth(g,w,d,.426,MIDNIGHT,INDIGO,GILT)
	match index:
		0:
			g.tube(0,.577,0,1.966,.341,1.97,PLUM,S)
			g.tube(0,.786,0,1.764,.163,1.776,GILT,S)
			g.push(0,.771,-.159)
			_tide_gauge(g)
			g.pop()
		1:
			g.tube(0,.591,0,1.951,.366,1.942,LAPIS,S)
			g.hoop(0,.764,0,2.033,.122,2.034,GILT,S,Vector3.ZERO,true)
			g.push(0,.781,0,Vector3(0,-53.,0))
			_scope(g,1.147)
			g.pop()
			for s in [-1.,1.]:
				_star(g,s*1.279,.781,.861,.512,STARLIGHT)
		2:
			_dome(g,w,d)

func _scope(g:Geo,scale0:float) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*scale0)
	for j in 3:
		var a:=TAU*j/3.
		var bottom:=Vector3(.691*cos(a),0.,.691*sin(a))
		g.rod(bottom,Vector3(0.,1.082,.0),.113,BRONZE,S)
		g.orb(bottom.x,.04,bottom.z,.149,.152,.149,GILT,S)
	g.tube(0,1.076,0,.361,.296,.361,ULTRAMARINE,S)
	g.push(.0,1.289,-.146,Vector3(-33.,0,0))
	g.tube(0,0,.187,.387,1.514,.383,GILT,S,FRONT)
	g.tube(0,0,-.593,.251,.448,.251,INDIGO,S,FRONT)
	g.tube(0,0,.478,.427,.674,.426,LAPIS,S,FRONT)
	g.tube(0,0,.938,.483,.173,.487,GILT,S,FRONT)
	g.orb(0,0,1.046,.417,.416,.149,ICE,V)
	g.pop()
	g.pop()

func _tide_gauge(g:Geo) -> void:
	g.tube(0,.587,-.073,.711,1.171,.719,ULTRAMARINE,S)
	for side in [-1.,1.]:
		g.tube(side*.64,1.044,.0,.108,2.132,.105,GILT,S)
		g.orb(side*.64,2.132,.0,.193,.191,.197,STARLIGHT,L)
	g.push(.0,1.191,.374,Vector3(-38.,0,0))
	g.tube(0,0,0,1.876,.347,1.872,GILT,S,FRONT)
	g.tube(0,0,.179,1.711,.173,1.719,MIDNIGHT,S,FRONT)
	g.hoop(0,0,.236,1.516,.073,1.516,AMETHYST,S,FRONT,true)
	for j in 21:
		var a:float=PI*(1.133-j*.0633)
		var r:=.61
		g.box(r*cos(a),r*sin(a),.303,.135 if j%4==0 else .074,.027,.036,STARLIGHT,S,Vector3(0,0,rad_to_deg(a)))
	for side in [-1.,1.]:
		g.bend(Vector3(side*.213,-.316,.308),Vector3(.203,0,0),Vector3(0,side*.084,0),.0,PI,.054,ICE,S,8)
	var needle:=group(g,"Tide gauge",Vector3(0,0,.387),Vector3(0,0,16.))
	needle.soft(0,.259,0,.066,.788,.062,WARM,S)
	needle.tube(0,0,.063,.183,.107,.191,GILT,S,FRONT)
	needle.flush()
	sway(needle,Vector3.BACK,26.1,1.417)
	g.pop()

func _dome(g:Geo,w:float,d:float) -> void:
	g.tube(0,.573,0,3.822,.311,3.796,PLUM,S)
	g.tube(0,.776,0,3.637,.164,3.637,GILT,S)
	g.tube(0,1.282,0,3.397,.975,3.396,AMETHYST,S)
	for i in 14:
		var a:float=TAU*i/14.
		g.push(1.677*sin(a),1.243,1.674*cos(a),Vector3(0,rad_to_deg(a),0))
		g.soft(0,0,0,.521,.716,.146,MIDNIGHT)
		g.soft(0,.0,.061,.399,.587,.108,STARLIGHT if i%3!=0 else ICE,L)
		g.box(0,0,.123,.039,.581,.037,PLUM)
		g.box(0,.123,.123,.397,.039,.037,PLUM)
		g.pop()
	g.tube(0,1.784,0,3.598,.169,3.598,INDIGO,S)
	g.hoop(0,1.867,0,3.713,.151,3.718,GILT,S,Vector3.ZERO,true)
	var tower:=group(g,"Rotating dome",Vector3(.0,1.884,.0),Vector3(.0,-42.,.0))
	_skin(tower)
	tower.tube(0,.189,0,2.439,.348,2.441,MIDNIGHT,S)
	tower.tube(0,.492,0,.607,.567,.609,PLUM,S)
	var glass:=group(tower,"Main telescope",Vector3(0,.47,0.),Vector3(-28.,0.,0.))
	glass.tube(0,0,.946,.717,2.445,.727,ULTRAMARINE,S,FRONT)
	glass.tube(0,.0,.335,.829,1.198,.835,PLUM,S,FRONT)
	for z in [.053,.447,.908,1.136,1.739]:
		glass.tube(0,0,z,.851,.093,.852,GILT,S,FRONT)
	glass.tube(.0,.0,1.864,.974,.394,.984,GILT,S,FRONT)
	glass.tube(.0,.0,2.267,1.169,.539,1.18,MIDNIGHT,S,FRONT)
	glass.tube(.0,.0,2.549,1.219,.148,1.221,GILT,S,FRONT)
	glass.orb(.0,.0,2.629,1.009,1.009,.323,ICE,V)
	glass.orb(.126,.274,2.779,.223,.146,.063,COTTON,L)
	glass.flush()
	sway(glass,Vector3.RIGHT,6.37,.61)
	tower.flush()
	sway(tower,Vector3.UP,12.8,.421,1.038)
	for s in [-1.,1.]:
		var x:float=s*(w*.5-.511)
		for j in 5:
			var a:float=j*1.482
			g.gem(x+.182*sin(a),.746,-d*.357+j*.413,.415,.677+.516*cos(a),.418,TWILIGHT if j%2==0 else LAPIS,V)
		_star(g,x,1.019,d*.327,.607,GILT)
	light(10.371,3.821,7.391,"926ef4",1.86,4.57)

func _skin(g:Geo) -> void:
	# Cut a slot through the hemisphere. A solid shell would hide the lens
	# when the telescope rises near the top of its travel.
	const SPAN:=.436
	const STEPS:=48
	const ROWS:=13
	var key:="tide_observatory_dome"
	if not g.assets.has(key):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in range(ROWS+1):
			var pitch:=PI*.491*j/ROWS
			for k in range(STEPS+1):
				var a:=lerpf(SPAN,TAU-SPAN,float(k)/STEPS)
				var normal:=Vector3(sin(a)*cos(pitch),sin(pitch),cos(a)*cos(pitch))
				st.set_normal(normal)
				st.set_uv(Vector2(float(k)/STEPS,float(j)/ROWS))
				st.add_vertex(normal)
				if j>0 and k>0:
					var i:=j*(STEPS+1)+k
					for idx in [i-STEPS-2,i,i-STEPS-1,i,i-STEPS-2,i-1]:st.add_index(idx)
		g.assets[key]=st.commit()
	g._put(key,V,Vector3(.0,.0,.0),Vector3(1.783,1.532,1.781),LAPIS,Vector3.ZERO)
	for i in 11:
		var a:=lerpf(SPAN,TAU-SPAN,i/10.)
		var u:=Vector3(sin(a)*1.797,0.,cos(a)*1.797)
		g.bend(Vector3.ZERO,u,Vector3(0.,1.559,0.),.0,PI*.493,.068 if i%10==0 else .036,GILT if i%10==0 else ULTRAMARINE,S,16)
	g.orb(0.,1.544,0.,.237,.143,.237,GILT,S)

func stock(g:Geo,goods:Geo,w:float,d:float,_index:int) -> void:
	_bench(g,w,d,PLUM,INDIGO,GILT,.546)
	for k in 3:
		var x:float=(k-1)*w*.307
		goods.push(x,.562,.0,Vector3(0,12.-k*8.,0))
		goods.soft(0,.073,.0,.718,.136,.814,STARLIGHT)
		goods.soft(0,.146,.0,.74,.042,.838,ULTRAMARINE,S)
		if k==1:
			goods.orb(.0,.462,.0,.587,.593,.594,TWILIGHT,V)
			goods.hoop(0,.491,.0,.81,.062,.817,GILT,S,Vector3(-18.,0.,27.),true)
		else:
			for s in [-1.,1.]:
				goods.tube(s*.152,.299,.031,.264,.713,.269,IVORY,S,FRONT)
				goods.tube(s*.152,.298,.031,.275,.118,.276,WARM,S,FRONT)
		goods.pop()


