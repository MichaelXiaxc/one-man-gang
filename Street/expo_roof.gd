extends "res://expo_set.gd"
## Rooftop wash house at dusk. The streets below, neighbouring roofs and
## the occupied storey at the cutaway edge lie at three different depths.

const ZINC := "7b91a9"
const GRIT := "697882"
const RUST := "b4543b"
const COPPER := "cd6941"
const TAR := "283048"
const SLATE := "384662"
const CREAM := "e8dbc1"
const AQUA := "4ec5c6"
const TURQUOISE := "268d9e"
const BEACON := "fc5650"
const CLOTHES := ["f8cc94","d84751","3886b1","efeacb","da7a47","41a79d","f79d88","6782be","f6b44b","eaebe1"]
var _wind_mat:ShaderMaterial

func live(frame) -> void:
	if not _wind_mat:
		_wind_mat=stage.assets["expo_finish_"+str(Geo.LINEN)]
	var wind:Vector2=frame.show.get("wind",Vector2(.75,0.))
	_wind_mat.set_shader_parameter("draft",wind)

func edge(g:Geo) -> void:
	_skyline(g)
	_facade(g)
	_parapets(g)
	g.push(-.814,.051,-7.737)
	_line(g,14.446,1.797,12,.733,4)
	g.pop()
	light(-10.164,2.433,-3.71,"ff8e44",2.98,5.2)
	light(11.225,2.35,-4.82,"78dfff",3.09,5.62)
	light(4.426,2.137,6.24,"78d7f6",2.97,5.6)
	light(-3.79,2.159,7.675,"ff7543",2.,4.5)
	# Cast iron drains sit flush with the roof. No competing raised channels.
	for p in [Vector2(-7.72,-6.67),Vector2(.383,2.702),Vector2(11.783,7.347),Vector2(-11.826,3.261)]:
		g.soft(p.x,.004,p.y,.735,.007,.571,TAR,M)
		for k in 6:
			g.box(p.x-.284+k*.111,.011,p.y,.047,.008,.481,ZINC,M)
	for z in [-6.26,-5.89,.552,.899,6.79,7.131]:
		for s in [-1.,1.]: g.box(s*12.128,.005,z,.477,.008,.127,"aea28a",S,Vector3(0,s*16.,0))

func _skyline(g:Geo) -> void:
	# Place each skyline by its projected height in the fixed gameplay
	# camera. This also reveals the actual street depth in the close shots.
	for i in range(28):
		var x:float=(i-13.5)*1.205
		var tall:=i in [2,9,15,19,23]
		var front:=rng.randf_range(-9.7,-8.19)
		if tall: front-=.929
		_building(g,x,front,-6.25,rng.randf_range(.834,1.18),.56,0,i)
	for i in range(14):
		var x:float=(i-6.5)*2.33
		_building(g,x,rng.randf_range(-8.65,-7.31),rng.randf_range(-3.6,-2.1),rng.randf_range(1.599,2.29),.77,1,i)
	for s in [-1.,1.]:
		for i in 6:
			var z:float=-6.271+i*3.592
			var width:=rng.randf_range(1.454,2.396)
			_building(g,s*(14.943+.129*sin(i*2.71)),z,rng.randf_range(-4.31,-1.48),width,rng.randf_range(1.11,2.1),2,i)
		for j in 4:
			var x:float=s*13.262
			var z:float=-12.+j*4.983
			g.tube(x,-8.83,z,.116,3.19,.114,SLATE,M)
			g.orb(x,-7.191,z,.302,.193,.263,"ffc782",L)
			g.light(x,-7.066,z,1.94,1.94,"ff8744",.33)

func _building(g:Geo,x:float,projected:float,y:float,w:float,d:float,layer:int,id:int) -> void:
	var z:=projected+.781*y
	var h:=5.48 if layer==0 else 6.72
	var paint:String=[["554269","684569","825164"],["273554","383b5c","4a405b"],["182b49","21304f","283257"]][layer][id%3]
	var cap:String=["905464","594765","314562"][layer]
	g.box(x,y-h*.5,z-d*.5,w,h,d,paint,K)
	g.box(x,y+.013,z-d*.5,w+.039,.074,d+.044,cap,K)
	var cols:=4 if layer else 3
	var rows:=7 if layer else 5
	for row in rows:
		for j in cols:
			if rng.randf()>.71: continue
			var dx:float=x+(j+.5)*w/cols*.859-w*.4295
			var lit:=rng.randf()>.39
			var hue:String=["89666b","dd985b","4d72ad","518696","c69c6d"][rng.randi_range(0,4)] if lit else "253459"
			g.box(dx,y-.244-row*.343,z+.025,w/cols*.46,.175,.028,hue,K)
	if id%3!=2:
		g.box(x-w*.142,y+.208,z-d*.58,w*.373,.391,d*.589,paint,K)
		g.box(x-w*.146,y+.419,z-d*.58,w*.398,.054,d*.642,cap,K)
	if id%3==0:
		g.tube(x+w*.223,y+.556,z-d*.492,.044,1.133,.044,paint,K)
		g.orb(x+w*.223,y+1.15,z-d*.492,.104,.124,.113,BEACON,K)
	if layer==2:
		if id%2:
			g.box(x,y+.176,z-.284,.922,.347,.645,SLATE,M)
			g.tube(x,y+.37,z-.284,.573,.083,.573,TAR)
			for j in 3:g.box(x,y+.423,z-.284,.541,.036,.066,STEEL,M,Vector3(0,j*60.,0))
		else:
			g.tube(x,y+.387,z-d*.642,.933,.781,.944,"533b4b",K)
			g.cone(x,y+.934,z-d*.642,1.073,.298,1.077,cap,K)

func _facade(g:Geo) -> void:
	# Residents' balconies, air-con cages and blinds on the floor beneath.
	g.box(0,-4.96,3.11,25.25,9.76,10.08,"454469")
	g.box(0,-.413,8.171,25.339,.667,.165,"626579",M)
	g.box(0,-.684,8.274,25.356,.174,.271,COPPER,M)
	for i in 11:
		var x:float=(i-5.)*2.276
		var lit:=i in [0,2,3,6,8,9]
		g.soft(x,-1.565,8.205,1.924,1.494,.204,TAR)
		g.box(x,-1.582,8.306,1.673,1.211,.072,"fb9b56" if lit else "3481a4",K)
		for dx in [-.56,.0,.56]:
			g.box(x+dx,-1.617,8.378,.066,1.321,.067,SLATE)
		if i%3!=0:
			for j in 4:
				g.box(x,-1.085-j*.17,8.432,1.813,.057,.051,TAR,M,Vector3(24.,0,0))
		if i in [1,5,8]:
			g.soft(x,-1.737,8.472,1.091,.664,.573,"927c75",M)
			for j in 5: g.box(x,-1.48,8.265+j*.096,.873,.056,.021,"383e55")
		if i%2:
			g.box(x,-2.06,8.628,2.177,.118,.85,GRIT,S)
			g.box(x,-1.426,9.013,2.21,.068,.067,SLATE,M)
			for j in 9:g.tube(x-1.029+j*.252,-1.733,9.004,.045,.693,.043,TAR,M)
	for x in [-12.54,-5.664,3.458,10.25]:
		g.tube(x,-1.672,8.33,.159,3.456,.156,RUST,M)
		for y in [-1.216,-.329]: g.tube(x,y,8.33,.222,.116,.222,COPPER,S)
	for x in [-8.26,1.17,7.26]:
		light(x,-.823,8.641,"ff843f",1.26,3.24)

func _parapets(g:Geo) -> void:
	for s in [-1.,1.]:
		var x:float=12.707*s-.044
		g.box(x,.14,.313,.166,.569,15.856,GRIT)
		g.box(x,.39,.313,.216,.087,15.86,ZINC,M)
		g.tube(x+.084*s,.159,.349,.118,15.867,.118,RUST,M,FRONT)
		for i in 10:
			var z:float=-7.415+i*1.719
			if s<0. and z>4.24: continue
			g.soft(x,.358,z,.271,.877,.261,"526284",M)
			g.box(x,.82,z,.276,.086,.261,CREAM,S)
			if i%4==2:
				g.tube(x,1.032,z,.139,.464,.137,STEEL,M)
				g.tube(x,1.323,z,.263,.178,.261,"ffb055",L)
				g.tube(x,1.469,z,.279,.065,.277,SLATE,M)
		g.tube(x,.71,-1.24 if s<0 else .302,.067,12.32 if s<0 else 15.452,.067,STEEL,M,FRONT)
	g.box(0,.102,-7.575,25.38,.643,.296,GRIT)
	g.box(0,.404,-7.575,25.411,.163,.335,ZINC,M)
	g.box(0,.047,8.202,25.36,.269,.199,GRIT)
	g.box(0,.191,8.202,25.46,.079,.247,ZINC,M)
	for i in range(12):
		var x:float=i*2.212-12.135
		g.soft(x,.201,8.235,.386,.218,.303,"8c8e8f",M)
		if i%4==0:g.box(x,.326,8.204,.282,.06,.184,"ffb65b",L)

func _line(g:Geo,w:float,h:float,count:int,depth:float,index:int) -> void:
	var bend:=minf(.474,w*.038)
	var span:=w-.247
	for s in [-1.,1.]:
		var x:float=span*.5*s
		g.tube(x,h*.49,0,.112,h+.215,.114,STEEL,M)
		g.tube(x,h+.107,0,.178,.227,.181,COPPER,S)
		g.tube(x,.166,0,.239,.336,.234,TURQUOISE,S)
		g.tube(x,.432,0,.194,.149,.191,CREAM,S)
		g.rod(Vector3(x,1.027,0),Vector3(x-s*.476,.066,0),.068,ZINC)
	var last:=Vector3(-span*.5,h,0.)
	for j in range(1,count*2+1):
		var t:=float(j)/(count*2)
		var pos:=Vector3((t-.5)*span,h-bend*4.*t*(1.-t),0.)
		g.rod(last,pos,.035,"c7c6a9",S)
		last=pos
	for j in count:
		var t:float=(j+.5)/count
		var x:float=(t-.5)*span
		var y:float=h-bend*4.*t*(1.-t)
		var tilt:=rad_to_deg(atan((8.*t-4.)*bend/span))
		var id:int=(index*5+j*[3,7,1,3,9][index%5]+3)%10
		var cut:int=[1,0,3,1,2,0,1,2,3,1][id]
		var color:String=CLOTHES[id]
		if id==0 and index in [3,4]: color="d55651" if index==3 else "dd7541"
		if id==3 and index in [2,4]: color="7eb7bc" if index==2 else "4591af"
		if id==6 and index==3: color="c18eb9"
		var width:float=span/count*(.718 if cut==2 else .851)
		var height:=minf(y-.17,depth*(1.+sin(id*6.856)*.104))
		var design:int=[2,1,4,2,4,3,0,4,4,1][id]
		g.push(x,y,0.,Vector3(-11.,0.,tilt))
		if cut==3:
			for s in [-1.,1.]:
				g.linen(s*width*.235,0.,.038,width*.474,height*.79,color,cut,design)
		else:
			g.linen(0.,0.,.037,width,height,color,cut,design)
		for s in [-1.,1.]:
			var clip:float=s*width*(.233 if cut in [1,3] else .381)
			g.soft(clip,.027,.075,.066,.174,.087,"d7af70" if j%2 else RUST,S,Vector3(0.,0.,s*7.))
		g.pop()

func solid(g:Geo,w:float,d:float,index:int,_rect:Rect2) -> void:
	if index in [2,3,4]:
		g.box(0,.169,0,w,.329,d,TAR)
		g.box(0,.366,0,w,.113,d+.024,"75879a",M)
		g.tube(0,.299,d*.51,.084,w-.04,.084,COPPER,M,SIDE)
		g.push(0,.394,-.086)
		_line(g,w,1.749,maxi(3,roundi(w/1.087)),1.217,index)
		g.pop()
		return
	g.soft(0,.17,0,w,.33,d,SLATE)
	g.box(0,.352,0,w-.045,.097,d-.057,"798592",M)
	match index:
		0:_tank(g)
		1:_compressors(g,w)
		5:_washers(g,w,d)

func stock(g:Geo,goods:Geo,w:float,d:float,index:int) -> void:
	_bench(g,w,d,TURQUOISE,CREAM,RUST,.531)
	var n:=maxi(2,floori(w/1.032))
	for j in n:
		var x:float=(j+.5)*w/n-w*.5
		var size:=minf(w/n*.81,d*.751)
		goods.push(x,.536,0,Vector3(0,8.*sin(j*2.7),0),Vector3.ONE*size)
		if (j+index)%3==0:
			_bottle(goods,.181,.0,.112,CLOTHES[(j+1)%10])
			goods.soft(-.222,.324,-.078,.416,.658,.58,"d6d9ba",S)
			goods.box(-.222,.507,-.073,.438,.143,.597,"548190",S)
			goods.star(-.209,.326,.221,.254,.25,.051,"ec8f3e",S)
		elif (j+index)%3==1:
			_towels(goods,j+index)
		else:
			_basket(goods,(j+index)*3)
		goods.pop()

func _tank(g:Geo) -> void:
	# Steel bracing, faded staves and a stitched zinc umbrella roof.
	g.push(.428,.394,.063)
	for s in [-1.,1.]:
		for t in [-1.,1.]:
			g.box(s*.837,.626,t*.836,.143,1.262,.141,TAR,M)
			g.soft(s*.837,.093,t*.836,.347,.191,.357,ZINC,M)
		g.rod(Vector3(.846*s,.141,.849),Vector3(-.846*s,1.131,.849),.089,STEEL)
		g.rod(Vector3(.841,.141,.846*s),Vector3(.841,1.131,-.849*s),.082,STEEL)
		g.tube(s*.927,.481,-1.112,.173,.977,.177,COPPER,M)
	g.tube(0,1.169,0,2.683,.196,2.676,SLATE,M)
	g.tube(0,2.026,0,2.408,1.677,2.419,"834d3d")
	for i in 24:
		var a:=TAU*i/24.
		var tint:String=["ad643d","935237","b96b43","bb774e","955536"][i%5]
		g.box(cos(a)*1.194,2.051,sin(a)*1.199,.094,1.619,.304,tint,0,Vector3(0,-i*15.,0))
	for h in [1.316,1.983,2.743]:
		g.tube(0,h,0,2.573,.111,2.575,"404c61",M)
		g.tube(0,h+.039,0,2.585,.042,2.579,STEEL,M)
	g.tube(0,2.898,0,2.688,.105,2.687,"385969",M)
	g.cone(0,3.273,0,2.799,.779,2.809,"44818a",S)
	for i in range(12):
		var a:=TAU*i/12.
		var dx:=Vector3(cos(a),0,sin(a))
		g.rod(dx*.316+Vector3.UP*3.682,dx*1.399+Vector3.UP*2.927,.043,"739e9b")
	g.tube(0,3.738,0,.645,.226,.646,SLATE,M)
	g.tube(0,3.858,0,.672,.076,.687,ZINC,M)
	g.tube(0,4.053,0,.141,.461,.14,TAR,M)
	g.orb(0,4.318,0,.219,.279,.239,BEACON,N)
	# Inspection ladder and a high tap leading to the deck.
	g.push(.761,0,1.139,Vector3(0,35,0))
	for s in [-1.,1.]:
		g.rod(Vector3(s*.264,0,.063),Vector3(s*.264,2.98,.073),.059,STEEL)
	for i in 10:
		g.rod(Vector3(-.274,.237+i*.276,.071),Vector3(.274,.237+i*.276,.071),.047,ZINC)
	g.pop()
	g.tube(-1.407,.973,.281,.229,1.926,.228,COPPER,M)
	g.rod(Vector3(-1.407,1.917,.282),Vector3(-.984,1.917,.281),.23,COPPER)
	g.orb(-1.407,1.916,.281,.257,.259,.253,COPPER,S)
	g.hoop(-1.407,.895,.44,.581,.073,.585,RUST,S,FRONT)
	g.soft(-1.407,.895,.44,.432,.068,.054,RUST,S)
	g.pop()
	g.soft(-1.971,.774,-.465,.672,.779,1.37,SLATE,M)
	for j in 5:g.box(-1.971,1.182,-.91+j*.203,.593,.078,.082,ZINC,M)
	light(-11.798,2.522,-5.03,"ffb069",2.317,4.53)

func _compressors(g:Geo,width:float) -> void:
	for i in 3:
		var x:float=(i-1)*(width-.246)/3.
		g.push(x,.412,0)
		g.soft(0,.432,0,1.899,.85,1.837,"9ba8ab",M)
		g.soft(0,.881,0,1.969,.113,1.86,CREAM,S)
		for j in 5:g.box(-.159,.21+j*.1,.931,1.197,.054,.043,SLATE,M)
		g.box(.682,.596,.943,.278,.153,.071,TURQUOISE,S)
		g.box(.638,.632,.986,.116,.033,.02,"ffbe62",L)
		if i==2:
			_dish(g)
		else:
			_fan(g,2.04+i*.752)
		g.pop()
	for x in [-1.047,1.044]:
		g.tube(x,.706,0,.149,1.983,.147,COPPER,M,FRONT)
		g.tube(x,.814,.808,.169,.533,.168,COPPER,M)
		g.orb(x,1.072,.809,.218,.21,.216,COPPER,S)

func _fan(g:Geo,speed:float) -> void:
	g.tube(0,.953,0,1.667,.081,1.659,TAR,S)
	g.hoop(0,.994,0,1.761,.106,1.744,TURQUOISE,S,Vector3.ZERO,true)
	var fan:=group(g,"Fan",Vector3(0,1.016,0))
	for i in 5:
		var a:=TAU*i/5.
		fan.soft(cos(a)*.409,0,sin(a)*.409,.64,.046,.207,"647a88",S,Vector3(8,14.-72*i,0))
	fan.tube(0,.043,0,.291,.079,.29,ZINC,M)
	spin(fan,Vector3.UP,speed)
	fan.flush()
	for i in 4:g.rod(Vector3(.748*cos(i*PI/4.),1.102,.748*sin(i*PI/4.)),Vector3(-.748*cos(i*PI/4.),1.102,-.748*sin(i*PI/4.)),.027,TAR)
	g.hoop(0,1.133,0,1.257,.023,1.257,SLATE,M,Vector3.ZERO,true)
	g.hoop(0,1.133,0,.743,.024,.743,SLATE,M,Vector3.ZERO,true)

func _dish(g:Geo) -> void:
	g.tube(0,1.336,0,.212,.843,.213,TAR,M)
	g.tube(0,1.019,0,.673,.146,.676,ZINC,M)
	g.push(0,1.757,.021,Vector3(13,-57,0))
	var dish:=[[0,-.25],[.211,-.204],[.499,-.113],[.793,.033],[.96,.15],[.954,.2],[.747,.107],[.46,-.023],[.203,-.093],[0,-.108]]
	g.turned("dish",dish,Vector3.ZERO,Vector3.ONE,"d4dde4",S)
	g.hoop(0,.196,0,1.967,.061,1.958,STEEL,M,Vector3.ZERO,true)
	for i in range(3):
		var a:=TAU*i/3.
		g.rod(Vector3(cos(a)*.671,.052,sin(a)*.671),Vector3(0,.68,0),.041,SLATE)
	g.tube(0,.743,0,.174,.223,.184,TAR)
	g.orb(0,.874,0,.195,.164,.183,COPPER,S)
	g.pop()

func _washers(g:Geo,w:float,d:float) -> void:
	# A cut-through row of top loaders, under glass lids. Coloured clothes
	# tumble in the turning tubs, distinct from the static perforated rim.
	for i in 3:
		var z:float=(i-1)*(d-.188)/3.
		var body:String=CREAM if i%2==0 else TURQUOISE
		var ring:String=TURQUOISE if i%2==0 else CREAM
		g.push(0,.413,z)
		g.soft(0,.49,0,w-.172,.981,1.877,body,S)
		g.box(0,.22,0,w-.119,.088,1.89,TAR,M)
		g.soft(0,.964,0,w-.091,.227,1.947,body,S)
		g.soft(0,1.119,-.771,w-.158,.226,.316,ring,S)
		g.soft(-.121,1.237,-.77,.532,.051,.214,NIGHT,M)
		for j in 4:g.box(-.281+j*.083,1.27,-.774,.04,.034,.124,"7effd2",L)
		for x in [-.59,.563]:
			g.tube(x,1.26,-.77,.221,.119,.211,STEEL,M)
			g.box(x,1.327,-.77,.121,.032,.033,CREAM)
		g.tube(0,1.107,.117,1.367,.147,1.369,TAR,S)
		g.hoop(0,1.201,.117,1.552,.155,1.553,ring,S)
		g.hoop(0,1.211,.117,1.274,.096,1.271,"9bb4ba",M,Vector3.ZERO,true)
		var tub:=group(g,"Laundry",Vector3(0,1.197,.117))
		var speed:float=[1.972,-1.311,.865][i]
		for j in 5:
			var a:=TAU*j/5.
			var x:=.311*cos(a)
			var v:=.311*sin(a)
			tub.orb(x,.011,v,.338,.093,.392,CLOTHES[(i+j*3+4)%10],F,Vector3(0,-j*72.,0))
			tub.orb(x*.6,.047,v*.6,.163,.081,.154,"d8ebed")
		spin(tub,Vector3.UP,speed)
		tub.flush()
		g.orb(0,1.283,.117,1.183,.177,1.188,"88dbf2",G)
		g.soft(-.282,1.37,.037,.121,.037,.49,"bbebf0",G,Vector3(0,-29,0))
		g.soft(-.121,1.38,-.033,.051,.021,.367,"bbebf0",G,Vector3(0,-29,0))
		g.pop()
	g.tube(-w*.481,.725,0,.133,d,.132,TURQUOISE,M,FRONT)
	for i in 5:
		g.tube(-w*.481,.728,-2.661+i*1.354,.176,.157,.173,STEEL,M,FRONT)
	var foam:=group(g,"Suds",Vector3(.623,1.717,.221))
	sway(foam,Vector3.UP,8.,1.57,.202,Vector3(.077,.108,-.021))
	for j in 9:
		var x:=sin(j*2.11)*.178
		var y:=.052+j*.088
		var z:=cos(j*1.91)*.156
		var diameter:=.161+.081*sin(j*.943)
		foam.orb(x,y,z,diameter,diameter,diameter,"a9e1f5",G)
		foam.orb(x-diameter*.22,y+diameter*.32,z+diameter*.171,diameter*.213,diameter*.188,diameter*.193,MILK,K)
	foam.flush()

func _bottle(g:Geo,x:float,y:float,z:float,color:String) -> void:
	g.soft(x,y+.312,z,.441,.586,.361,color,S)
	g.soft(x-.084,y+.617,z,.226,.18,.246,color,S)
	g.tube(x-.081,y+.734,z,.211,.132,.209,CREAM,S)
	g.soft(x,y+.308,z+.176,.334,.206,.057,CREAM,S)
	g.orb(x-.026,y+.328,z+.211,.146,.149,.078,TURQUOISE,S)

func _towels(g:Geo,index:int) -> void:
	for j in 4:
		var tint:String=CLOTHES[(index+j*3)%10]
		g.push(.037*sin(j*3.37),.079+j*.166,0,Vector3(0,sin(index+j*2.)*5.61,0))
		g.soft(0,0,0,.938,.18,.858,tint,F)
		for x in [-.353,-.296]:g.box(x,.0,.021,.028,.186,.831,CREAM,F)
		g.pop()

func _basket(g:Geo,index:int) -> void:
	var color:String=CREAM if index%2 else AQUA
	g.soft(0,.075,0,1.024,.132,.897,color,S)
	for s in [-1.,1.]:
		for j in 6:
			var x:float=(j-2.5)*.168
			g.soft(x,.293,s*.429,.091,.452,.065,color,S)
			g.soft(s*.481,.293,x*.861,.062,.452,.077,color,S)
		g.box(0,.527,s*.444,1.062,.114,.09,color,S)
		g.box(s*.502,.527,0,.077,.114,.955,color,S)
	for j in 7:
		var a:=j*TAU/7.
		var tint:String=CLOTHES[(j+index)%10]
		g.orb(.262*cos(a),.451+.081*sin(j*2.413),.236*sin(a),.433,.489,.392,tint,F)
	g.orb(.041,.573,0,.481,.39,.464,CREAM,F)


