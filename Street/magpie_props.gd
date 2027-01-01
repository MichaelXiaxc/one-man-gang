extends RefCounted
## Gilt hand mirror. The sunspot and the facets on the coin pulse together.
const Clay=preload("res://cast_mesh.gd")
const AMBER=Color("ffa516")
const LEMON=Color("ffdf48")
const SEA=Color("117987")
const JADE=Color("40f7c9")
const DAY=Color("fff9cd")
const INK=Color("221a38")
const CYAN=Color("6aefff")
class Mirror:
    static func build(m:Clay,_kind):
        var p=Vector3(0,.397,.118)
        m.rod(Vector3(0,.148,-.51),p,.107,INK)
        m.rod(Vector3(0,.162,-.52),Vector3(0,.26,-.255),.114,SEA)
        m.oval(Vector3(0,.128,-.52),Vector3(.136,.142,.13),AMBER)
        var a=Vector3(-.536,0,0)
        m.oval(p,Vector3(.456,.126,.474),AMBER,a,1.,24)
        m.oval(p+Vector3(0,.045,.032),Vector3(.43,.11,.452),LEMON,a,1.,24)
        m.oval(p+Vector3(0,.079,.057),Vector3(.376,.107,.39),SEA,a,1.,24)
        m.oval(p+Vector3(0,.094,.065),Vector3(.352,.104,.37),CYAN,a,1.,24)
        m.oval(p+Vector3(-.075,.184,-.016),Vector3(.178,.039,.056),DAY,Vector3(-.45,-.9,0))
        m.oval(p+Vector3(.073,.188,.066),Vector3(.087,.054,.068),DAY)
        for i in [-1.,1.]:
            m.oval(p+Vector3(i*.427,.027,0),Vector3.ONE*.078,JADE)

var gear
var view
var glints=[]
var drops=[]
var sparks=[]
var shine
func build(k,_s):
    gear=k
    view=k.view
    for i in 5:
        var m=Clay.new()
        var c=[Color("fffe93c9"),Color("9ffeffcf"),Color("f9feffcc")][mini(2,i)]
        var star=k._node(k)
        for a in [Vector3.RIGHT,Vector3(0.,.74,-.673)]:
            var length=.33 if a.x else .432
            m.oval(Vector3.ZERO,Vector3(.061,length,.056),c,Vector3(.807 if not a.x else 0.,0.,PI*.5 if a.x else 0.),.77,7)
        k._batch(star,m)
        glints.append(star)
    shine=view._light(k,Vector3.ZERO,CYAN,.91,2.8)
    var feather=Clay.new()
    feather.oval(Vector3.ZERO,Vector3(.042,.041,.217),Color("221c53"),Vector3(.121,.21,-.7),.8,9)
    feather.oval(Vector3(.024,.009,.108),Vector3(.045,.052,.123),DAY,Vector3(.121,.21,-.7),.8,8)
    for i in 8:sparks.append(k._batch(k,feather))
    for i in 4:drops.append(k._box(k,Vector3.ZERO,Vector3.ONE,DAY,true))

func refresh(f,t):
    var st=f.show
    var b=view.props.magpie
    var beak=view.river_life.magpie(b,f.tick,st.dive,maxf(st.dive,smoothstep(14.,.0,float(f.tick-st.blink))),st.bank)
    var k=st.beak
    if k!="":
        var trinket=view.props[k]
        trinket.position=beak-Vector3.UP*.334
        trinket.rotation.x=sin(t*9.)*.333
        trinket.rotation.y=.4*cos(t*3.)
        view.cast.shadow(trinket,false)
    var coin=view.props.nickel
    if st.roll>0:coin.rotation=Vector3(.08,sin(t*7.)*.574,18.*t)
    var mirror=view.props.mirror
    var glint=f.items.mirror.owner>=0 or f.tick-st.glint<104
    mirror.rotation.x+=.058*sin(t*15.)
    shine.visible=glint
    shine.position=mirror.position+Vector3.UP*.72
    var positions=[view.props.loot.position+Vector3(.26,.612,.07),coin.position+Vector3(.164,.492,.069),mirror.position+Vector3(-.136,.678,.047),view.pos(st.look,.089),beak]
    for i in glints.size():
        var g=glints[i]
        var phase=(1.+cos(t*(12. if glint else 6.12)+i*.81))*.5
        g.visible=(i<3 or i==3 and (glint or st.beak=="loot") and not st.peck or i==4 and f.tick-st.blink<14)
        g.position=positions[i]
        g.scale=Vector3.ONE*(.12+pow(phase,2.)*.79 if i!=4 else 1.61)
        g.rotation.z=.28*sin(t*6.+i)
    for i in drops.size():
        var bar=drops[i]
        bar.visible=st.peck
        if st.peck:
            var q=Vector3(cos(i*.22-.33),.0,sin(i*.22-.33))
            var p=b.position+b.basis*Vector3(q.z*.65,.34+(-1. if i%2 else 1.)*.186,-.84)
            view._line(bar,p,p-b.basis.z*(.52+.21*cos(t*14.+i)),.049)
    var span=(f.tick-maxi(st.shoo,st.blink))/41.
    for i in sparks.size():
        var piece=sparks[i]
        piece.visible=span>=0 and span<1.
        if not piece.visible:continue
        var q=Vector3(sin(float(i)*4.1),0.,cos(float(i)*4.1))
        piece.position=b.position+q*span*1.85+Vector3.UP*(.51+sin(PI*span)*.681)
        piece.rotation=Vector3(float(i)+span*5.6,span*7.2*i,span*3.)
        piece.scale=Vector3.ONE*(1.-span*.99)
