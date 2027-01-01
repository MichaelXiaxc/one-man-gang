extends "res://expo_set.gd"
## Common throwing profiles. Radius and height are normalised; the side,
## rolled rim and interior are one continuous surface of revolution.
const CELADON := "78c6b4"
const PALE := "c3e3ce"
const WHITE := "e9ecdc"
const COBALT := "29558a"
const TEAL := "255862"
const BISCUIT := "c69b71"
const CLAY := "a9684c"
const VASE := [[.0,.0],[.245,.0],[.3,.022],[.297,.081],[.257,.116],[.29,.163],
	[.381,.238],[.459,.372],[.493,.509],[.469,.632],[.381,.706],[.236,.781],
	[.173,.828],[.172,.923],[.224,.956],[.224,.991],[.19,1.],[.16,.976],
	[.137,.933],[.118,.824],[.225,.697],[.352,.655],[.379,.484],[.236,.171],[.0,.156]]
const JAR := [[0,0],[.292,0],[.314,.041],[.324,.143],[.441,.338],[.496,.581],
	[.47,.715],[.414,.793],[.27,.882],[.237,.911],[.276,.963],[.264,.994],
	[.224,1.],[.198,.937],[.19,.867],[.347,.748],[.411,.609],[.392,.418],[.269,.186],[0,.14]]
const BOWL := [[.0,.0],[.193,.0],[.219,.036],[.218,.123],[.2,.169],[.327,.307],
	[.416,.527],[.48,.819],[.498,.964],[.491,.996],[.465,1.],[.454,.93],
	[.401,.667],[.342,.498],[.207,.286],[.0,.23]]
const CUP := [[0.,0.],[.264,0.],[.281,.043],[.271,.092],[.329,.159],[.426,.332],
	[.483,.644],[.496,.982],[.468,1.],[.431,.901],[.416,.659],[.383,.464],[.235,.218],[0.,.185]]

func vase(g:Geo,diameter:float,height:float,color:String,finish:=P,lid:=false) -> void:
	var profile:=JAR if lid else VASE
	g.turned("urn" if lid else "vase",profile,Vector3.ZERO,Vector3(diameter,height,diameter),color,finish)
	if lid:
		g.orb(0,height,0,diameter*.593,height*.196,diameter*.592,color,V)
		g.hoop(0,height+.011,0,diameter*.594,.031,diameter*.583,COBALT if finish==P else color,V,Vector3.ZERO,true)
		g.orb(0,height*1.127,0,diameter*.153,height*.126,diameter*.153,COBALT if finish==P else color,V)
	else:
		g.tube(0,height*.899,0,diameter*.275,.014,diameter*.276,TEAL if finish!=S else "66342a")

func bowl(g:Geo,diameter:float,height:float,color:String,finish:=V,tea:=false) -> void:
	g.turned("cup" if tea else "bowl",CUP if tea else BOWL,Vector3.ZERO,Vector3(diameter,height,diameter),color,finish)
	if tea: g.tube(0,height*.719,0,diameter*.848,.025,diameter*.848,"a86128",V)

func stack(g:Geo,diameter:float,count:int,color:String,finish:=V) -> void:
	var h:=diameter*.449
	for i in count:
		g.push(.013*sin(i*1.9),i*h*.436,0.,Vector3(0,0,i*1.57))
		bowl(g,diameter,h,color,finish)
		g.pop()

