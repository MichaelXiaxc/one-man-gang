extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const Fair=preload("res://cast_fair.gd")
const INK=Color("19223e")
const RED=Color("e6333f")
const GOLD=Color("ffbd3a")
const MILK=Color("fff6ce")
const TEAL=Color("128d86")
const MARINE=Color("21688a")
const RUST=Color("ae5037")
const ICE=Color("9ff6ff")
const AQUA=Color("2ec4b5")
const WOOD=Color("c9834a")
const COCOA=Color("663437")
const STEEL=Color("718e9a")
var view
var kit
var performer
var sparks=[]
func init(k):
    kit=k
    view=k.view
    performer=view.fair_life
    for j in 25:sparks.append(k._box(k,Vector3.ZERO,Vector3.ONE,[MILK,GOLD,ICE][j%3],true))

func tuft(origin,frame,spread=1.,rate=23.):
    for j in sparks.size():
        var u=(frame-j%5)/rate
        var ray=sparks[j]
        ray.visible=u>=0 and u<1.
        if not ray.visible:continue
        var d=Vector3(cos(j*2.408),sin(j*6.683)*.552,sin(j*2.408))
        var p=origin+d*(.18+u*(.672+.267*cos(j*4.33)))*spread+Vector3.UP*(sin(u*PI)*.336)
        view._line(ray,p,p+d*(.07+(1.-u)*.239),maxf(.004,.071*(1.-u)))

func strut(m,p,q,r,c):
    m.rod(p,q,r,c,-1.,9)
    m.rod(p,p.lerp(q,.074),r*1.26,INK)
    m.rod(q,q.lerp(p,.074),r*1.26,INK)
func pin(m,p,r,c):
    m.rod(p,p+Vector3.UP*.11,r,c)
    m.rod(p+Vector3.UP*.11,p+Vector3.UP*.136,r*.545,MILK)
func foot(m,p,w,d,c):
    m.box(p,Vector3(w,.168,d),INK,.055)
    m.box(p+Vector3.UP*.083,Vector3(w*.952,.107,d*.952),c,.042)
    for i in [-1.,1.]:
        for j in [-1.,1.]:
            var q=p+Vector3(i*(w*.5-.127),.14,j*(d*.5-.127))
            m.rod(q,q+Vector3.UP*.029,.044,MILK)
func bar(m,p,q,r,c):
    m.rod(p,q,r,c,-1.,9)
    m.oval(p,Vector3.ONE*r,c,Vector3.ZERO,.907,8)
    m.oval(q,Vector3.ONE*r,c,Vector3.ZERO,.907,8)
