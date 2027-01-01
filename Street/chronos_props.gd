extends RefCounted
## The archive is a clock. Hands, bell yoke, automata and the enamel runner
## follow the photographed second, including during a rewind.
const Clay=preload("res://cast_mesh.gd")
const Op=preload("res://chronometer.gd")
const SEA=Color("134859")
const BLUE=Color("3cb3bb")
const INK=Color("1d1b31")
const STEEL=Color("6b8897")
const SUN=Color("ffc352")
const BRASS=Color("bc6c2d")
const RED=Color("eb4b30")
const RUBY=Color("872139")
const LIGHT=Color("ffe5ac")
const FROST=Color("82fff997")
const SNOW=Color("edfffdb6")
var hands=[]
var striker
var bells=[]
var ears=[]
var lit=[]
var flakes=[]
var hammers=[]
var eyes=[]
var glass
var glint
var spring
var view
var k
var old=-1
var enamel
var silver
var throat
var runners=[]
var cog_sets=[]

func _hand(c,x,w,material):
    var m=Clay.new()
    m.box(Vector3(.0,.044,-x*.401),Vector3(w*1.64,.033,x*.755),INK,.012)
    m.rod(Vector3(.0,.081,.41),Vector3(0,.081,-x*.829),w*.497,material,w*.331,8)
    m.loop(Vector3(0,.069,.52),.22,.059,material)
    for side in [-1,1]:
        m.rod(Vector3(0,.09,-x*.654),Vector3(w*1.77*side,.09,-x*.79),.078,material)
        m.rod(Vector3(w*1.77*side,.09,-x*.79),Vector3(0,.09,-x),.082,material,.016)
    hands.append(k._batch(c,m))

func _clock():
    var c=k._node(k,view.pos(Op.CHIME,.009))
    var g=Clay.new()
    g.loop(Vector3(0,.036,0),2.375,.033,BRASS,Vector3.ZERO,60)
    g.loop(Vector3(0,.036,0),2.012,.021,BRASS,Vector3.ZERO,60)
    g.rod(Vector3(0,.13,0),Vector3(0,.236,0),.301,BRASS,.254,18)
    g.rod(Vector3(0,.222,0),Vector3(0,.256,0),.189,SUN,.154,14)
    g.rod(Vector3(0,.249,0),Vector3(0,.29,0),.077,RUBY)
    for j in 12:
        var p=Vector3(0,.066,-2.173).rotated(Vector3.UP,-PI*j/6.)
        g.box(p,Vector3(.157,.067,.157),BRASS,.027,Vector3(0,PI*.25-PI*j/6.,0))
        lit.append(k._cyl(c,p+Vector3.UP*.043,.057,.04,SUN,true))
    k._batch(c,g)
    _hand(c,1.924,.139,Color("78bcc1"))
    _hand(c,3.48,.104,LIGHT)
    hands[1].position.y=.061
    # The binding on each end of the spring is real metal, like the one on the book.
    var ap=k._node(k,view.pos(Op.FACE,.0))
    g=Clay.new()
    for j in 3:
        g.box(Vector3(0,.023+j*.049,0),Vector3(1.893-.114*j,.061,1.39-.097*j),[INK,SUN,SEA][j],.033)
    for i in [-1.,1.]:
        for j in [-1.,1.]:
            g.rod(Vector3(.725*i,.11,.467*j),Vector3(.725*i,.175,.467*j),.059,SUN)
    k._batch(ap,g)

func _bell_tower():
    var stage=k._node(k,Vector3(5.129,1.644,-2.049))
    var m=Clay.new()
    m.box(Vector3(0,.071,0),Vector3(4.63,.162,1.171),INK,.057)
    m.box(Vector3(0,.157,0),Vector3(4.57,.089,1.126),SUN,.023)
    m.box(Vector3(0,.227,0),Vector3(4.45,.091,1.063),SEA,.032)
    for j in 2:
        var s=float(j*2-1)
        var p=Vector3(s*1.746,.231,0.)
        m.rod(p,p+Vector3.UP*1.08,.14,SEA)
        m.rod(p+Vector3.UP*.91,p+Vector3.UP*1.071,.208,SUN)
        m.rod(p+Vector3.UP*1.024,p+Vector3(-s*.59,1.024,0),.079,BRASS)
        m.oval(p+Vector3.UP*1.138,Vector3.ONE*.134,SUN)
        var l=Clay.new()
        l.loft(Vector3.ZERO,[[-.856,.49,.49],[-.729,.504,.504],[-.664,.418,.418],[-.276,.305,.305],[-.181,.261,.261],[-.085,.113,.113],[.01,.091,.091]],BRASS,Vector3.ZERO,1.,22)
        l.loop(Vector3(0,-.764,0),.485,.049,SUN,Vector3.ZERO,20)
        l.loop(Vector3(0,-.33,0),.303,.033,SUN)
        l.oval(Vector3(0,-.844,0),Vector3.ONE*.141,INK)
        var bell=k._batch(stage,l)
        bell.position=Vector3(1.16*s,1.34,0)
        bells.append(bell)
    k._batch(stage,m)
    var bird=Clay.new()
    bird.oval(Vector3(0,.346,0),Vector3(.472,.412,.368),SEA)
    bird.oval(Vector3(0,.321,.129),Vector3(.344,.331,.335),BLUE)
    bird.oval(Vector3(0,.767,0),Vector3(.561,.486,.44),INK)
    bird.rod(Vector3(0,.712,.412),Vector3(0,.626,.668),.128,SUN,.027)
    for signum in [-1.,1.]:
        var p=Vector3(.23*signum,.863,.39)
        bird.rod(Vector3(signum*.289,.939,-.102),Vector3(signum*.46,1.266,.015),.223,INK,.021)
        bird.oval(p,Vector3(.236,.241,.134),SUN)
        bird.oval(p+Vector3(.0,.019,.047),Vector3(.192,.196,.141),LIGHT)
        bird.oval(p+Vector3(-signum*.014,.029,.164),Vector3(.107,.124,.073),INK)
        bird.oval(p+Vector3(.039,.068,.211),Vector3.ONE*.045,SNOW)
        bird.box(Vector3(.161*signum,.042,.239),Vector3(.176,.114,.194),SUN,.031)
    striker=k._batch(stage,bird)
    for signum in [-1.,1.]:
        var wing=Clay.new()
        wing.oval(Vector3(.159*signum,-.123,.0),Vector3(.164,.29,.196),SEA,Vector3(0.,.0,.324*signum))
        wing.rod(Vector3(.179*signum,-.134,.0),Vector3(signum*.454,.294,.085),.047,BRASS)
        wing.oval(Vector3(signum*.474,.296,.087),Vector3.ONE*.126,RED)
        var arm=k._batch(stage,wing)
        hammers.append(arm)
    throat=k._cyl(striker,Vector3(0,.367,.442),.109,.098,FROST,true)
    throat.rotation.x=PI*.5

func _press(world):
    # An open register goes under the brass rollers. When the bell
    # strikes the pages stop turning but the rollers carry on underneath.
    var v=world.belts[0].rect
    var g=Clay.new()
    var base=view.pos(v.get_center(),.076)
    for d in [-1.,1.]:
        var end=base+Vector3(d*(v.size.x*.5-.083),.034,0)
        var wheel=Clay.new()
        wheel.rod(Vector3.FORWARD*1.373,Vector3.BACK*1.373,.133,BRASS)
        for j in 12:
            var off=Vector3(0,0,j*.201-1.11)
            wheel.rod(off,off+Vector3.BACK*.038,.139,LIGHT)
        for j in [-1.,1.]:
            var p=Vector3(0,0,j*1.326)
            wheel.rod(p,p+Vector3.BACK*j*.096,.173,SUN)
            for i in 7:
                var r=Vector3(cos(i*TAU/7.),sin(i*TAU/7.),.0)*.178
                wheel.rod(p+r,p+r+Vector3.BACK*j*.126,.053,STEEL)
        var block=k._batch(k,wheel)
        block.position=end
        cog_sets.append(block)
        var edge=base+Vector3(.0,.026,1.409*d)
        g.box(edge,Vector3(3.67,.163,.189),INK,.027)
        g.box(edge+Vector3.UP*.082,Vector3(3.39,.052,.134),BRASS,.016)
        for i in 9:
            var spot=edge+Vector3(i*.377-1.513,.114,.0)
            g.rod(spot,spot+Vector3.UP*.067,.041,LIGHT,-1.,8)
    k._batch(k,g)
    for j in 2:
        var book=k._node(k)
        var m=Clay.new()
        m.box(Vector3.ZERO,Vector3(.789,.086,.561),RUBY if j==0 else BLUE,.026)
        m.box(Vector3(.0,.048,.0),Vector3(.745,.052,.523),SUN,.021)
        for side in [-1.,1.]:
            m.box(Vector3(.187*side,.076,.0),Vector3(.358,.097,.471),LIGHT,.019,Vector3(.0,.0,.112*side))
            for i in 4:m.box(Vector3(.193*side,.145,-.141+.087*i),Vector3(.246-.043*(i%3),.014,.021),SEA,.004,Vector3(.0,.0,.112*side))
        m.box(Vector3(-.062,.126,.169),Vector3(.081,.026,.374),RED,.009)
        k._batch(book,m)
        var leaf=k._node(book,Vector3(.0,.151,.0))
        var page=Clay.new()
        page.box(Vector3.RIGHT*.172,Vector3(.351,.014,.447),Color("fff4cb"),.004)
        for i in 3:page.box(Vector3(.173,.009,-.123+i*.099),Vector3(.218,.007,.017),BRASS)
        k._batch(leaf,page)
        runners.append([book,leaf,base])

func _press_life(f,age):
    var t=f.tick/60.
    for wheel in cog_sets:wheel.rotation.z=19.*t
    for j in runners.size():
        var book=runners[j][0]
        var page=runners[j][1]
        var u=fposmod(t*.579+.143+.5*j,1.)
        book.position=runners[j][2]+Vector3((.5-u)*3.44,.091,(.48 if j else -.496)+.071*cos(u*PI))
        book.scale=Vector3.ONE*maxf(.004,smoothstep(.0,.149,u)*(1.-smoothstep(.851,1.,u)))
        book.rotation.y=.143*sin(t*3.81+.147)+.223*(j-.5)
        var started=f.show.chime>=0 and age<Op.SILENCE
        var flutter=f.show.chime/60. if started else t
        page.rotation.z=.106+2.84*smoothstep(.07,.673,fposmod(flutter*1.94+j*.31,1.))

func build(builder,_world):
    k=builder
    view=k.view
    _clock()
    _bell_tower()
    _press(_world)
    enamel=ShaderMaterial.new()
    enamel.shader=Shader.new()
    enamel.shader.code="""
shader_type spatial;
void fragment() {
    float e=1.-clamp(dot(NORMAL,VIEW),0.,1.);
    vec3 p=pow(COLOR.rgb,vec3(1.86));
    float b=dot(p,vec3(.213,.715,.072));
    vec3 ice=mix(vec3(.016,.122,.259),vec3(.279,.95,1.),b);
    ALBEDO=ice;
    METALLIC=.29;
    ROUGHNESS=.21;
    EMISSION=ice*.266+pow(e,2.12)*vec3(.167,.89,1.);
}
"""
    glint=view._light(k,Vector3.ZERO,BLUE,.01,2.87)
    spring=view._light(k,Vector3(5.129,3.69,-1.951),SUN,.01,3.27)
    for j in 14:
        var crystal=Clay.new()
        var tint=FROST if j%3!=1 else SNOW
        if j%3!=0:
            crystal.loft(Vector3.ZERO,[[-.145,.01,.01],[.017,.079,.079],[.146,.007,.007]],tint,Vector3.ZERO,1.,4)
        else:
            crystal.box(Vector3.ZERO,Vector3(.057,.256,.065),tint)
            crystal.box(Vector3.ZERO,Vector3(.224,.066,.061),tint)
        flakes.append(k._batch(k,crystal))

func _marble(i,freeze):
    if i<0 or i>=view.burglars.size():return
    var b=view.burglars[i]
    for n in b.pivot.find_children("*","MeshInstance3D",true,false):
        if freeze:
            if n.material_override==view.cast._paint or n.material_override==view.rim_mat:n.material_override=enamel
        elif n.material_override==enamel:n.material_override=view.cast._paint

func refresh(f,_ts):
    var st=f.show
    var o=f.items.loot
    var c=view.props.loot
    var phase=float(f.tick%Op.BEAT)/float(Op.BEAT)
    var angle=phase*TAU
    var age=f.tick-st.get("chime",-99)
    _press_life(f,age)
    var wind=smoothstep(.62,.975,phase)
    var beat=1.-smoothstep(0.,25.,age)
    var foil=st.get("arrest",-1)
    var frozen=foil>=0 or st.get("air_stop",false)
    var release=1.-smoothstep(.0,21.,f.tick-st.get("shards_at",-99))
    var hop=absf(sin(.128*f.tick))*wind
    hands[0].rotation.y=-f.tick*TAU/(Op.BEAT*12.)
    hands[1].rotation.y=-angle
    for j in lit.size():
        k._tint(lit[j],FROST if (beat>.022 or j<=floori(phase*12.)) else BRASS,beat>.024 or j<=floori(phase*12.))
    striker.position.y=.253+.065*hop+.186*beat
    striker.rotation.x=-.471+.201*wind-.264*beat
    striker.rotation.z=.048*cos(f.tick*.174)*wind
    for j in 2:
        var signum=2.*j-1.
        bells[j].rotation.z=signum*.43*beat*sin(.87*age)
        hammers[j].position=Vector3(.276*signum,.589+striker.position.y,.162)
        hammers[j].rotation.z=signum*(-.921+.776*wind-.612*beat)
    k._tint(throat,FROST if frozen else SUN,wind>.18 or frozen)
    spring.light_color=FROST if frozen else SUN
    spring.light_energy=.254+1.19*wind+2.86*beat
    if old!=foil:_marble(old,false)
    old=foil
    if o.owner<0 and o.src<0:c.position.y+=.149
    if o.owner<0 and not o.air and not frozen:c.rotation.z=.057*wind*sin(1.63*f.tick)
    if foil>=0:
        _marble(foil,true)
        var b=view.burglars[foil]
        b.trunk.rotation.x=-.152
        b.mask.rotation.x=-.35
        b.legs[0].rotation.x=.76
        b.legs[1].rotation.x=-.93
        b.pivot.position.y=.06
        c.position=b.position+view.pos(f.actors[foil].dir*.81,1.007)
        c.rotation=Vector3(-.274,0.,.144)
    if st.get("air_stop",false):c.rotation=Vector3(-.37,0.,.172)
    glint.position=c.position+Vector3(0,1.27,.167)
    glint.light_color=FROST if frozen or release>0. else RED
    glint.light_energy=1.78 if frozen else 1.38*wind*(.825+.175*cos(.44*f.tick))+release*2.41
    for j in flakes.size():
        var n=flakes[j]
        n.visible=frozen or release>.016
        if not n.visible:continue
        var a=j*2.403
        var p=Vector3(cos(a),.941*sin(a),.319*sin(2.*a))
        if frozen:
            n.position=c.position+Vector3(0.,.421,.0)+p*(.812+.32*(j%3))
            n.scale=Vector3.ONE*(.51+.446*(j%2))
            n.rotation.z=a*.21
        else:
            n.position=view.pos(st.resumed,1.19)+p*(2.312-1.326*release)
            n.scale=Vector3.ONE*release
            n.rotation.z=a*.21+2.1*(1.-release)
