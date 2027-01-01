extends "res://expo_pottery.gd"
## Bamboo steamers, shared dishes and poured tea. Keep the food attached to
## its serving rack so the rising steam leaves with the breakable contents.
const BAMBOO := "d6944d"
const STRAW := "f8cb85"
const RATTAN := "975124"
const SHRIMP := "fc8052"
const CHIVE := "54a36b"
const MANDARIN := "eb9127"
const LIME := "a3be65"
const LIP := [[.355,.018],[.451,0.],[.497,.112],[.495,.973],[.478,1.],
		[.426,.987],[.42,.316],[.0,.208]]

func steamer(g:Geo,d:float,recipe:int,hot:=false,lidded:=false) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*d)
	g.turned("steamer",LIP,Vector3.ZERO,Vector3(1.,.284,1.),BAMBOO,S)
	for h in [.049,.209]:
		g.tube(0,h,0,1.005,.032,1.004,RATTAN,S)
	g.hoop(0,.266,0,1.02,.057,1.018,STRAW,S,Vector3.ZERO,true)
	if lidded:
		g.tube(0,.304,0,.929,.097,.93,BAMBOO)
		for j in range(-4,5):
			var x:=j*.083
			var length:=sqrt(.173-x*x)*2.
			g.box(x,.36,0,.061,.021,length,STRAW)
			g.box(0,.38,x,length,.026,.038,BAMBOO)
		g.hoop(0,.377,0,.946,.073,.949,STRAW,S,Vector3.ZERO,true)
		g.bend(Vector3(0,.428,0),Vector3(.14,0,0),Vector3(0,.12,0),0.,PI,.047,RATTAN,S,6)
		g.pop()
		return
	g.tube(0,.23,0,.855,.041,.847,"773d27")
	g.tube(0,.25,0,.794,.022,.789,"7f9a42" if recipe!=2 else STRAW)
	var n:=4 if recipe in [1,2] else 3
	for j in n:
		var a:=j*TAU/n+.782
		g.push(.235*cos(a),.241,.235*sin(a),Vector3(0,-rad_to_deg(a),0))
		match recipe:
			0:
				# Pleated bao with a pinched seam.
				g.orb(0,.129,0,.339,.272,.336,"ffeacb")
				for i in 5:
					var b:=i*TAU/5.
					g.soft(.065*cos(b),.236,.065*sin(b),.148,.076,.081,"fff6db",0,Vector3(0,-72*i,-18.))
				g.orb(0,.257,0,.058,.026,.057,"bd8d5f")
			1:
				# Siu mai and carrot roe in folded yellow wrappers.
				g.gem(0,.137,0,.309,.226,.296,"e7a32e",S,Vector3(180,0,0))
				g.orb(0,.229,0,.237,.072,.218,"ffe7a8",S)
				g.orb(.026,.267,0,.123,.063,.124,"e7561c",S)
				g.orb(-.081,.261,-.034,.059,.044,.056,CHIVE)
			2:
				# Parcels tied with narrow reed leaves.
				g.soft(0,.101,0,.283,.211,.252,"397357",S,Vector3(0,11.,0))
				g.box(0,.109,0,.284,.226,.037,STRAW,S,Vector3(0,11.,0))
				g.box(0,.114,0,.045,.227,.259,STRAW,S,Vector3(0,11.,0))
			_:
				g.orb(0,.143,0,.29,.193,.354,"ffe2bc",S)
				for k in 3:
					g.orb(.068-.032*k,.199,-.105+.093*k,.13,.084,.122,SHRIMP,S)
		g.pop()
	if hot:
		g.steam(-.116,.428,.0,.552,.968)
		g.steam(.135,.446,.144,.432,.741)
	g.pop()

func teapot(g:Geo,scale:float,finish:=P) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*scale)
	var body:=WHITE if finish==P else CELADON
	vase(g,.923,.703,body,finish,true)
	g.bend(Vector3(.389,.433,0),Vector3(.269,0,0),Vector3(0,.251,0),-PI*.574,PI*.59,.094,body,V,13)
	g.rod(Vector3(-.337,.286,0),Vector3(-.565,.473,0),.204,body,V)
	g.rod(Vector3(-.544,.463,0),Vector3(-.779,.784,0),.146,body,V)
	g.orb(-.557,.468,0,.183,.19,.183,body,V)
	g.hoop(-.774,.771,0,.191,.053,.191,COBALT if finish==P else CELADON,V,Vector3(0,0,25.))
	g.pop()

func tea_service(g:Geo,w:float) -> void:
	g.push(0,0,0,Vector3.ZERO,Vector3.ONE*w)
	g.tube(0,.06,0,.997,.108,.986,"633021",S)
	g.tube(0,.116,0,.902,.023,.895,"ba7140",S)
	g.push(0,.146,-.082)
	teapot(g,.503)
	g.pop()
	for s in [-1.,1.]:
		g.push(s*.195,.132,.236)
		bowl(g,.226,.168,WHITE,P,true)
		g.pop()
	g.pop()

