extends RefCounted
const Bay=preload("res://red_eye.gd")
const Clay=preload("res://cast_mesh.gd")
const GRAY=Color("4a5a71")
const INK=Color("191c2b")
const ZINC=Color("77879d")
const SILVER=Color("aecbde")
const WHITE=Color("e2f3ee")
const GOLD=Color("ffb819")
const BROWN=Color("b5511d")
const RED=Color("ed584a")
const AQUA=Color("35e2db")
const TEAL=Color("097a87")
const VIOLET=Color("743e92")
const BLUE=Color("173758")
var view
var fork
var prongs=[]
var plates=[]
var horns=[]
var leds=[]
var labels=[]
var dust=[]
var skid=[]
var track=[]
var lids=[]
var glint
var checkin
var counter
var tab
var bolt
var umbra
var timer
func _sprocket(m,q,dir):
    m.rod(q,q+Vector3.UP*.084,.295,GRAY,.294,16)
    m.rod(q+Vector3.UP*.084,q+Vector3.UP*.164,.181,SILVER,.174,8)
    for i in 4:
        var d=Vector3(cos(TAU*i*.25),0.,sin(TAU*i*.25))
        m.rod(q+d*.209,q+d*.209+Vector3.UP*.111,.043,dir,-1.,6)

func _belt(k,m,index):
    var royal=index==0
    var a=Bay.BELT if royal else Bay.SLIDE
    var b=Bay.FAR if royal else Bay.FRONT
    var p=view.pos((a+b)*.5,.0)
    var span=a.distance_to(b)+1.356
    var trim=GOLD if royal else AQUA
    var col=GRAY if royal else BLUE
    m.box(p+Vector3.UP*.22,Vector3(span-.047,.438,1.122),INK,.127)
    m.box(p+Vector3.UP*.465,Vector3(span+.06,.267,1.202),SILVER,.094)
    m.box(p+Vector3.UP*.534,Vector3(span+.093,.22,1.122),GRAY,.079)
    for signum in [-1,1]:
        var left=view.pos(b)+Vector3(.717,.67,signum*.538)
        var right=view.pos(a)+Vector3(.419,.67,signum*.538)
        m.rod(left,right,.062,ZINC)
        m.rod(left+Vector3.UP*.056,right+Vector3.UP*.056,.031,trim)
        for i in ceili(span*.747):
            var q=left.lerp(right,i/ceili(span*.747))
            m.box(q-Vector3.UP*.252,Vector3(.133,.461,.141),col,.036)
            m.rod(q,q+Vector3.UP*.076,.058,WHITE,-1.,6)
    var t=PlaneMesh.new()
    t.size=Vector2(span,1.022)
    var mat=ShaderMaterial.new()
    mat.shader=k.belt_shader
    mat.set_shader_parameter("repeat_x",span/1.086)
    mat.set_shader_parameter("base",Color("223448"))
    mat.set_shader_parameter("paint",Color("899db2"))
    var e=view._mesh(k,t,p+Vector3.UP*.657,INK)
    e.material_override=mat
    track.append(mat)
    var q=view.pos(b,.656)
    var lip=Clay.new()
    lip.box(Vector3.ZERO,Vector3(1.369,.105,1.104),INK,.031)
    for j in 5:
        var step=Vector3.BACK*(j-2)*.197
        lip.rod(step-Vector3.RIGHT*.64,step+Vector3.RIGHT*.64,.082,trim if j%2==0 else col,.082,12)
    var node=k._batch(k,lip)
    node.position=q
    plates.append(node)
    for side in [-1,1]:
        var rim=q+Vector3.RIGHT*side*.718
        m.box(rim-Vector3.UP*.036,Vector3(.141,.199,1.246),col,.043)
        for j in [-1,1]:
            var edge=rim+Vector3.BACK*.533*j
            m.rod(edge-Vector3.UP*.089,edge+Vector3.UP*.177,.117,INK,.108)
            leds.append(k._cyl(k,edge+Vector3.UP*.184,.081,.093,trim,true))
    for j in 2:
        var mount=q+Vector3((-1.+2.*j)*.484,-.512,0.)
        var spring=Clay.new()
        for i in 5:spring.loop(Vector3.UP*i*.097,.128,.028,SILVER,Vector3(.0,.0,.1))
        var pad=k._batch(k,spring)
        pad.position=mount
        prongs.append(pad)

func _rail(k,m):
    for i in 2:
        var pen=Bay.WEST if i==0 else Bay.WING
        var center=view.pos(pen.get_center())
        m.box(center+Vector3.UP*.163,view.pos(pen.size,.346),INK,.083)
        m.box(center+Vector3.UP*.333,view.pos(pen.size,.154),GRAY,.051)
        var back=center+Vector3.UP*.464
        if i==0:
            for j in 7:
                var h=back+Vector3(.0,.044,(j-3)*.259)
                m.box(h,Vector3(.911,.334,.232),RED if j%2==0 else WHITE,.069)
        else:
            # Boarding islands, rows of turquoise airport seats.
            for side in [-1,1]:
                for j in 4:
                    var h=back+Vector3(.598*side,.0,(j-1.5)*.878)
                    m.box(h,Vector3(1.04,.223,.853),TEAL,.084)
                    m.box(h+Vector3(.0,.037,.0),Vector3(.919,.227,.748),BLUE,.079)
                    m.box(h-Vector3(.427*side,-.346,.0),Vector3(.186,.727,.766),TEAL,.067,Vector3(.0,.0,side*.133))
                    m.box(h-Vector3(.434*side,-.609,.0),Vector3(.194,.166,.563),WHITE,.039)
                    m.box(h+Vector3(0.,.254,.398),Vector3(.896,.105,.078),SILVER,.028)
    var r=Bay.NET
    var origin=view.pos(r.get_center(),.097)
    m.box(origin,view.pos(r.size,.207),INK,.044)
    for stripe in 2:
        m.box(origin+Vector3(.0,.106,.223*(2*stripe-1)),Vector3(r.size.x,.036,.065),SILVER,.013)
    for j in 14:
        var p=Vector3(lerpf(r.position.x+.174,r.end.x-.174,j/13.),.0,r.get_center().y)
        m.rod(p,p+Vector3.UP*.629,.097,GRAY,.096,10)
        m.rod(p+Vector3.UP*.462,p+Vector3.UP*.595,.109,RED,.093,10)
        m.rod(p+Vector3.UP*.604,p+Vector3.UP*.699,.116,SILVER,.09,10)
        if j!=13:
            m.box(p+Vector3(.534,.501,.0),Vector3(1.072,.147,.066),TEAL if j%2 else BLUE,.021)
            m.box(p+Vector3(.534,.513,.038),Vector3(.856,.048,.039),AQUA,.012)
    var pen=Bay.CHUTE
    var back=view.pos(pen.get_center())
    back.z=pen.end.y-.279
    m.box(back+Vector3.UP*.208,Vector3(pen.size.x,.411,.533),INK,.091)
    for j in 26:
        var p=back+Vector3((j-12.5)*.485,.422,.0)
        m.box(p,Vector3(.423,.091,.426),ZINC if j%2 else GRAY,.019)
    for off in [Vector2(Bay.FAR.x,-.084),Vector2(Bay.FRONT.x,-3.31)]:
        var q=view.pos(off,.315)
        m.box(q,Vector3(1.334,.182,.527),INK,.061)
        for j in 7:
            m.box(q+Vector3(.18*(j-3),.108,.0),Vector3(.051,.047,.449),SILVER,.015,Vector3(.0,.294,.0))
func _trunk(k,m):
    var h=view.pos(Bay.FORK,.379)
    for j in [-1,1]:
        var z=3.704 if j==1 else -4.271
        var start=Vector3(7.75,.02,Bay.FORK.y)
        var end=Vector3(7.75,.02,z)
        m.box((start+end)*.5,Vector3(.231,.073,start.distance_to(end)),GRAY,.032)
        for i in 8:
            var p=start.lerp(end,i/8.)
            m.box(p,Vector3(.316,.061,.086),SILVER,.021)
            labels.append(k._box(k,p+Vector3.UP*.041,Vector3(.086,.041,.346),GOLD,true))
    var draw=Clay.new()
    draw.box(Vector3(-.47,.0,.0),Vector3(.71,.406,1.274),INK,.131)
    draw.box(Vector3(-.21,.047,.0),Vector3(.421,.447,1.319),GOLD,.089)
    for i in [-1,1]:draw.box(Vector3(-.216,.081,.333*i),Vector3(.437,.467,.201),INK,.041,Vector3(-.153,.0,.0))
    fork=k._batch(k,draw)
    fork.position=h
    for side in [-1,1]:
        var mnt=h+Vector3(.237,.0,side*.775)
        m.box(mnt,Vector3(1.796,.071,.09),ZINC,.025)
        m.box(mnt+Vector3(-.772,.159,.0),Vector3(.251,.611,.233),RED,.046)
        m.rod(mnt+Vector3(-.772,-.02,.0),mnt+Vector3(-.772,.397,.0),.133,RED)
    glint=k._cyl(k,h+Vector3(-.51,.267,.0),.122,.086,FIRE,true)

const FIRE=Color("ffd85e")
func build(k,_s):
    view=k.view
    var m=Clay.new()
    for j in 2:_belt(k,m,j)
    _rail(k,m)
    _trunk(k,m)
    k._batch(k,m)
    umbra=k._cyl(k,Vector3.ZERO,.436,.016,Color("23344b"))
    for j in 10:skid.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD,true))
    for j in 6:dust.append(k._box(k,Vector3.ZERO,Vector3.ONE,WHITE,true))
func refresh(f,t):
    var st=f.show
    var o=f.items.loot
    var age=f.tick-st.depart if st.depart>=0 else -1
    view.gale_life.regalia(view.props.velvet,st.royal in [Bay.PACKED,Bay.ROLLING],st.iris)
    fork.position.x=Bay.FORK.x-.697*sin(PI*clampf(age/27.,.0,1.))
    glint.position.x=fork.position.x-.424
    glint.visible=age>=0 or sin(t*8.)>.389
    for j in 16:labels[j].visible=age>=0 and fposmod(age-j%8*2,33)<13
    track[0].set_shader_parameter("phase",-st.latch*11.558)
    track[1].set_shader_parameter("phase",-st.blend*3.119)
    for i in 2:
        var a=age-(Bay.LAUNCH if i else Bay.LAST)
        var h=sin(PI*clampf((a+3.)/18.,0.,1.))
        plates[i].position.y=.656+.337*h
        plates[i].rotation.x=(1. if i else -1.)*.756*h
        for j in 2:prongs[i*2+j].scale.y=1.+h*.737
        for j in 4:leds[i*4+j].visible=(age>=0 and a<13 and (a>-14 or fposmod(t*7.,1.)<.5))
    umbra.visible=st.royal==Bay.FLYING
    if umbra.visible:
        view.cast.shadow(view.props.loot,false)
        umbra.position=view.pos(o.p,.058)
        view.props.loot.rotation.y=.338*(f.tick-st.launch)
    if st.bag==Bay.FLYING:view.props.bag.rotation.x=.32*sin((f.tick-st.front)*.161)
    if st.bowled>=0:
        var u=clampf((f.tick-st.bowled)/23.,0.,1.)
        view.props.bag.rotation.x=.483*sin(PI*u)
        view.props.velvet.rotation.z=.277*sin(u*PI)
        view.props.velvet.rotation.y=.731*st.iris
        for j in 4:leds[j].visible=false
    if f.items.bag.owner>=0:
        var who=view.burglars[f.items.bag.owner]
        who.trunk.rotation.x-=.17+.041*cos(14.7*t)
    for j in skid.size():
        var n=skid[j]
        n.visible=j<st.wake.size()-1
        if not n.visible:continue
        var a=st.wake[j]
        var b=st.wake[j+1]
        var left=1.-(f.tick-a[2])/28.
        n.visible=left>.03
        if n.visible:view._line(n,view.pos(a[0],a[1]+.202),view.pos(b[0],b[1]+.202),.044*left)
    for j in dust.size():
        var n=dust[j]
        var step=(f.tick-st.port-j*3.)/17.
        n.visible=st.got>=0 and step>0. and step<1.
        if not n.visible:continue
        var p=f.actors[st.got].p
        var c=view.pos(p+Vector2.from_angle(j*2.4)*(.293+.442*step),.128+.389*sin(PI*step))
        n.position=c
        n.rotation.y=j*2.4
        n.scale=Vector3(.219,.042,.059)*(1.-step)
