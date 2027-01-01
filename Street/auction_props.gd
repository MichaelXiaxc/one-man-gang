extends RefCounted
const Bay=preload("res://auction.gd")
const Clay=preload("res://cast_mesh.gd")
const ICE=Color("fff7c3")
const CHAR=Color("19152d")
const ZINC=Color("594052")
const SILVER=Color("ffcb94")
const BLUE=Color("134553")
const PINE=Color("227e75")
const GOLD=Color("ffb72d")
const BRASS=Color("a55a23")
const WOOD=Color("6e2f27")
const SCARLET=Color("d62c48")
var view
var gavel
var edge
var glints=[]
var inset
var sparks=[]
var floor_coin
var shadow
var ridge
var bits=[]
var dollars=[]
var crate

func _plinth(m,a,b):
    var x=(a+b)*.5
    var center=Vector3(x,Bay.desk(x),Bay.LINE)
    var roll=Vector3(.0,.0,.0517)
    var side=b-a
    for i in [-1,1]:
        var rear=center+Vector3(.0,-.28,i*1.)
        m.box(rear,Vector3(side,.364,.272),WOOD,.057,roll)
        m.box(rear+Vector3.UP*.098,Vector3(side,.083,.289),BRASS,.029,roll)
        for j in 3:
            var p=Vector3(lerpf(a+.203,b-.203,j*.5),.18,rear.z)
            m.rod(p-Vector3.UP*.171,Vector3(p.x,Bay.desk(p.x)-.19,p.z),.091,WOOD,.14,8)
            m.rod(p-Vector3.UP*.163,p-Vector3.UP*.064,.152,BRASS,.113)
            m.oval(p+Vector3(0.,.201,i*.11),Vector3(.069,.126,.066),GOLD)
    m.box(center-Vector3.UP*.147,Vector3(side,.257,2.323),WOOD,.08,roll)
    m.box(center-Vector3.UP*.08,Vector3(side+.015,.127,2.354),BRASS,.042,roll)
    m.box(center-Vector3.UP*.029,Vector3(side+.024,.106,2.271),PINE,.036,roll)
    m.box(center-Vector3.UP*.013,Vector3(side+.027,.088,1.699),BLUE,.031,roll)
    var count=ceili(side/.416)
    for j in count:
        var p=Vector3(lerpf(a+.183,b-.183,(j+.5)/count),0.,Bay.LINE)
        p.y=Bay.desk(p.x)+.022
        for signum in [-1,1]:
            m.box(p+Vector3.BACK*(.932*signum),Vector3(.122,.031,.106),SILVER,.011,Vector3(.04,-.628,.0517))
    for signum in [-1,1]:
        var p=center+Vector3(.0,.03,.604*signum)
        m.box(p,Vector3(side,.043,.03),GOLD,.014,roll)
    var border=center+Vector3(.0,.036,-1.136)
    m.box(border,Vector3(side,.193,.096),GOLD,.036,roll)

func _stop(m,x,side):
    var p=Vector3(x,Bay.desk(x),Bay.LINE)
    m.box(p,Vector3(.297,.743,2.436),BRASS,.081)
    for j in 6:
        var q=p+Vector3(.07*side,.443,(j-2.5)*.37)
        m.rod(q-Vector3.UP*.467,q,.115,SCARLET,.131)
        m.rod(q,q+Vector3.UP*.076,.108,GOLD,.078)
    var n=p+Vector3(.0,.468,.0)
    m.rod(n,n+Vector3.UP*.058,.336,CHAR,.298,16)
    m.rod(n+Vector3.UP*.049,n+Vector3.UP*.163,.291,GOLD,.184,16)
    m.oval(n+Vector3.UP*.104,Vector3(.173,.194,.173),SILVER)

func _cart(k,m):
    var a=Vector3(Bay.GUTTER,.022,Bay.LINE)
    var b=Vector3(Bay.GUTTER,.022,Bay.CART.y)
    var c=Vector3(4.977,.022,Bay.CART.y)
    for i in [-1,1]:
        var d=Vector3.RIGHT*.434*i
        var e=Vector3.BACK*.434*i
        m.rod(b+e+d*.98,c+e,.039,BRASS)
        m.rod(b+d+e,a+d,.039,BRASS)
        m.rod(b+d+Vector3.UP*.02+e,c+e+Vector3.UP*.02,.026,SILVER)
        m.rod(a+d+Vector3.UP*.726,b+d+Vector3.UP*.029-Vector3.BACK*1.193,.053,GOLD)
        m.rod(a+d+Vector3.UP*.473,a+d+Vector3.UP*.888,.079,WOOD)
        m.rod(a+d+Vector3.UP*.874,a+d+Vector3.UP*.935,.088,GOLD)
    for i in 8:
        var q=a+Vector3(0.,.673-i*.079,i*.33)
        m.box(q,Vector3(1.423,.153,.312),WOOD,.032,Vector3(.246,.0,.0))
    for j in 2:
        var p=b+Vector3(-.791,.084,(j-.5)*.55)
        m.rod(p-Vector3.UP*.06,p+Vector3.UP*.242,.116,BRASS)
        m.oval(p+Vector3.UP*.251,Vector3.ONE*.133,SCARLET)
    var gems=Clay.new()
    for j in 4:
        var q=Vector3((j%2-.5)*.437,.753+floorf(j*.5)*.123,0.)
        gems.box(q,Vector3(.417,.134,.562),WOOD,.021)
        gems.box(q+Vector3.UP*.033,Vector3(.394,.119,.528),BRASS,.023)
        gems.box(q+Vector3.UP*.083,Vector3(.318,.042,.468),GOLD,.014)
    crate=k._batch(k,gems)

func _hammer(k,m):
    var p=view.pos(Bay.MALLET,1.039)
    for i in [-1,1]:
        var q=p+Vector3(.704*i,.0,.213)
        m.rod(q-Vector3.UP*.795,q+Vector3.UP*.219,.071,BRASS)
        m.rod(q+Vector3.UP*.148,q+Vector3.UP*.218,.078,GOLD)
        m.rod(q+Vector3.UP*.088,p+Vector3(.0,.088,.213),.079,BRASS)
    gavel=k._node(k,p+Vector3(.0,.122,.214))
    var head=Clay.new()
    head.rod(Vector3(0.,0.,-.443),Vector3.BACK*1.211,.073,WOOD,.091)
    head.rod(Vector3(0.,0.,-.564),Vector3.FORWARD*.253,.137,GOLD,.118)
    head.rod(Vector3.BACK*.283,Vector3.BACK*1.276,.043,GOLD,.062)
    var h=Vector3.BACK*1.244
    head.rod(h+Vector3.LEFT*.499,h+Vector3.RIGHT*.499,.239,WOOD,-1.,14)
    head.rod(h+Vector3.LEFT*.207,h+Vector3.RIGHT*.207,.251,GOLD,-1.,14)
    for side in [-1,1]:
        var q=h+Vector3.RIGHT*.414*side
        head.rod(q-Vector3.RIGHT*.087,q+Vector3.RIGHT*.087,.284,SCARLET,-1.,14)
        head.loop(q,.285,.031,GOLD,Vector3(0.,0.,PI*.5))
        head.oval(q+Vector3.RIGHT*.099*side,Vector3(.048,.211,.211),BRASS)
    k._batch(gavel,head)
    m.box(p+Vector3(0.,-.242,.13),Vector3(1.57,.147,.383),WOOD,.041)
    m.box(p+Vector3(0.,-.153,.13),Vector3(1.413,.065,.387),GOLD,.024)
func _trap(m,p,r):
    m.box(p,Vector3(r,.075,.727),BRASS,.031)
    m.box(p+Vector3.UP*.027,Vector3(r-.082,.079,.621),CHAR,.025)
    for j in ceili(r/.231):
        m.box(p+Vector3((j+.5)*r/ceili(r/.231)-.5*r,.079,0.),Vector3(.057,.039,.618),ZINC,.013)

func build(k,_s):
    view=k.view
    var m=Clay.new()
    _plinth(m,-7.265,-4.137)
    _plinth(m,-2.717,7.992)
    _stop(m,-7.142,1)
    _stop(m,7.896,-1)
    _hammer(k,m)
    _cart(k,m)
    _trap(m,Vector3(-6.931,0.,-.343),1.745)
    _trap(m,Vector3(7.392,0.,1.083),1.704)
    _trap(m,Vector3(-1.735,0.,5.11),3.864)
    var a=Vector3(6.701,1.286,Bay.LINE)
    m.rod(a-Vector3.UP*.079,a+Vector3.UP*.078,.804,BRASS,.738,24)
    m.rod(a+Vector3.UP*.078,a+Vector3.UP*.104,.72,SCARLET,.706,24)
    for j in 3:
        var p=Vector3(5.631-j*.448,1.257-j*.022,-2.773)
        m.rod(p,p+Vector3.UP*.07,.126,GOLD,.129,12)
        m.rod(p+Vector3.UP*.059,p+Vector3.UP*.081,.091,ICE,.08,12)
    k._batch(k,m)
    var coin=Clay.new()
    coin.rod(Vector3.LEFT*.045,Vector3.RIGHT*.045,.151,BRASS,.151,14)
    coin.rod(Vector3.LEFT*.036,Vector3.RIGHT*.036,.168,GOLD,.168,14)
    coin.loop(Vector3.ZERO,.166,.022,SILVER,Vector3(0.,0.,PI*.5))
    inset=k._batch(k,coin)
    inset.position=a+Vector3.UP*.934
    for i in 9:sparks.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD,true))
    shadow=k._cyl(k,Vector3.ZERO,.31,.013,CHAR)

func refresh(f,t):
    var st=f.show
    var o=f.items.loot
    var c=f.items.cart
    var p=f.items.pig
    var pig=view.props.pig
    var age=f.tick-st.shattered
    var xs=f.tick-st.hammer
    var q=clampf((f.tick-st.thump)/17.,.0,1.)
    crate.position=view.pos(c.p,c.height+.184*sin(PI*q))
    crate.rotation=Vector3(.092*sin(q*TAU),c.yaw,.142*sin(PI*q))
    var sw=sin(clampf(xs/28.,.0,1.)*PI)
    gavel.rotation=Vector3(-1.067+1.115*sw,-st.steer*sw,0.)
    inset.visible=st.sale==Bay.SHUT and f.tick%178<157
    if inset.visible:
        var l=(f.tick%178)/157.
        inset.rotation=Vector3(t*1.174,.682+t*3.,.0)
        inset.position=view.pos(p.p,1.831+.64*smoothstep(.02,.178,l)*(1.-smoothstep(.835,1.,l)))
    if st.crack:
        view.gale_life.pig_break(pig,age,st.splinters)
        pig.visible=age<38
    else:
        pig.visible=true
        pig.position.y+=.103+.072*absf(sin(st.vase))
        pig.rotation.x=.173*sin(st.vase)
        view.gale_life.piggy(pig,f.tick,.14+.824*smoothstep(.16,2.,p.vel.length()))
    shadow.visible=st.sale in [Bay.LEAP,Bay.STAGE]
    if shadow.visible:
        var base=Bay.desk(o.p.x)+.049 if Bay.TABLE.has_point(o.p) else .039
        shadow.position=view.pos(o.p,base)
        var n=view.props.loot
        view.cast.shadow(n,false)
        n.rotation=Vector3(st.angle*.47,st.angle,.46)
        n.position+=Vector3.UP*.227-n.basis*Vector3.UP*.211
        n.scale=Vector3.ONE*1.093
    for j in sparks.size():
        var n=sparks[j]
        n.visible=j<st.wake.size()-1
        if not n.visible:continue
        var left=st.wake[j]
        var right=st.wake[j+1]
        var size=1.-(f.tick-left[2])/25.
        n.visible=size>.022
        if n.visible:view._line(n,view.pos(left[0],left[1]+.198),view.pos(right[0],right[1]+.198),size*.045)
