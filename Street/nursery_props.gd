extends RefCounted
const Bay=preload("res://nursery.gd")
const Clay=preload("res://cast_mesh.gd")
const ICE=Color("aaffff")
const GLACIER=Color("15bbdf")
const BLUE=Color("1c649a")
const SILVER=Color("96c7dd")
const GOLD=Color("ffc249")
const BRASS=Color("ad6b28")
const SEA=Color("105551")
const JADE=Color("27b99a")
const PINE=Color("183b48")
const CREAM=Color("fff3bf")
const HONEY=Color("e88a29")
const PINK=Color("ff4a59")
const COLD=Color("c6ffff")
const MINT=Color("60dfff")
var view
var shades=[]
var frost=[]
var bulbs=[]
var ice=[]
var drops=[]
var dust=[]
var lace
var light
var rings=[]
var papers=[]
var twigs=[]

func _shadow(k,p,size,is_square=false):
    var m=PlaneMesh.new()
    m.size=size
    var n=MeshInstance3D.new()
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://parasols.gdshader")
    mat.set_shader_parameter("roof",1. if is_square else .0)
    n.material_override=mat
    n.mesh=m
    n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    k.add_child(n)
    n.position=view.pos(p,.053)
    return n

func _frame(k,m):
    var b=Bay.BENCH
    var a=b.position-Bay.OFFSET
    var p=view.pos(a,1.879)
    for i in 15:
        var q=p+Vector3.RIGHT*(i+.5)*b.size.x/15.
        m.box(q,Vector3(.427,.078,1.426),CREAM if i%2 else SEA,.033,Vector3(.19,0.,.0))
        m.oval(q+Vector3(.0,-.291,.683),Vector3(.214,.206,.063),HONEY if i%2 else SEA)
        m.oval(q+Vector3(.0,-.254,.694),Vector3(.209,.206,.061),CREAM if i%2 else JADE)
    for i in 2:
        var q=p+Vector3.RIGHT*b.size.x*i
        m.rod(q,q+Vector3(.0,-1.876,-.233),.071,BRASS)
        m.rod(q,q+Vector3(.0,.147,.0),.09,GOLD,.078)
        m.rod(q+Vector3(0.,-.421,-.041),q+Vector3(0.,-.139,.649),.044,GOLD)
    var post=view.pos(Bay.FLOWER)
    m.rod(post,post+Vector3.UP*.137,.973,PINE,.943,24)
    m.rod(post+Vector3.UP*.13,post+Vector3.UP*.354,.883,SILVER,.941,24)
    m.rod(post+Vector3.UP*.35,post+Vector3.UP*.371,.796,BLUE,.837,24)
    m.loop(post+Vector3.UP*.356,.829,.034,ICE,Vector3.ZERO,24)
    for j in 13:
        var h=Vector3(cos(j*TAU/13.),0.,sin(j*TAU/13.))
        var q=post+h*.754+Vector3.UP*.365
        m.box(q,Vector3(.214,.197,.194),COLD if j%2 else GLACIER,.041,Vector3(.349,float(j),.396))
    for i in 2:
        var v=Vector3(8.872,1.222,2.394+i*.756)
        m.rod(v-Vector3.UP*1.218,v,.061,PINE)
        m.rod(v,v+Vector3(-1.729,.28,.0),.063,BRASS)
    for j in 8:
        var a1=Vector3(7.313+j*.197,1.567-j*.018,2.734)
        m.box(a1,Vector3(.201,.127,.796),ICE if j%2 else GLACIER,.039,Vector3(.0,.0,-.112))
    # Keep the case and flower visible through the icebox canopy.
    _shadow(k,b.get_center(),b.size,true)
    _shadow(k,Bay.BOOTH.get_center(),Bay.BOOTH.size,true)
    _shadow(k,Bay.LEAVES.get_center(),Bay.LEAVES.size,true)

func _pollen(k):
    for j in 15:
        var petal=Clay.new()
        var a=Vector3(.0,.069,.0)
        petal.oval(Vector3.ZERO,Vector3(.041,.071,.037),ICE if j%2 else CREAM)
        dust.append(k._batch(k,petal))
    var leaf=Clay.new()
    leaf.oval(Vector3.ZERO,Vector3(.079,.054,.056),GLACIER)
    leaf.oval(Vector3(.024,.038,.006),Vector3(.038,.031,.027),ICE)
    for j in 21:drops.append(k._batch(k,leaf))
    for j in 9:
        var glow=Clay.new()
        glow.rod(Vector3.LEFT*.091,Vector3.RIGHT*.091,.018,ICE,.014,6)
        glow.rod(Vector3.BACK*.112,Vector3.FORWARD*.112,.019,ICE,.014,6)
        rings.append(k._batch(k,glow))

func _sprouts(k,m):
    for j in Bay.TEST.size():
        var h=view.pos(Bay.TEST[j],.176)
        m.rod(h-Vector3.UP*.161,h,.14,BRASS,.219,12)
        m.loop(h,.211,.023,GOLD)
        m.oval(h,Vector3(.27,.038,.229),PINE)
        m.oval(h+Vector3.UP*.026,Vector3(.229,.04,.201),BLUE)
        var bud=Clay.new()
        bud.rod(Vector3(.0,.016,.0),Vector3(.021,.314,-.011),.023,SEA)
        for l in 3:
            var r=Vector3(cos(TAU*l/3.),0.,sin(TAU*l/3.))
            bud.rod(Vector3.UP*.078,r*.147+Vector3.UP*.257,.048,JADE,.013,5)
        bud.rod(Vector3.UP*.156,Vector3.UP*.338,.097,GLACIER,.135,5)
        bud.rod(Vector3.UP*.337,Vector3.UP*.501,.135,COLD,.036,5)
        var n=k._batch(k,bud)
        n.position=h
        bulbs.append(n)
        var freeze=Clay.new()
        for i in 9:
            var flower=Vector3(cos(i*TAU/9.),.0,sin(i*TAU/9.))
            freeze.rod(flower*.078,flower*.344,.041,GLACIER,.024,4)
            freeze.rod(flower*.222,flower*.389,.032,ICE,.004,4)
        var f=k._batch(k,freeze)
        f.position=h+Vector3.UP*.058
        frost.append(f)
func build(k,_original):
    view=k.view
    var m=Clay.new()
    _frame(k,m)
    _sprouts(k,m)
    _pollen(k)
    k._batch(k,m)
    for j in 2:
        var n=_shadow(k,Vector2.ZERO,Vector2.ONE*Bay.SHADE*2.052)
        n.position.y+=j*.002
        shades.append(n)
    light=view._light(k,Vector3.ZERO,MINT,.52,2.18)

func refresh(f,t):
    var st=f.show
    var o=f.items.loot
    view.gale_life.frostbloom(view.props.loot,st.ice)
    if o.owner==-1:view.props.loot.scale=Vector3.ONE*(1.53 if not st.collect else 1.16)
    for j in 2:
        var key=Bay.KEYS[j]
        var b=f.items[key]
        var a=view.props[key]
        var blocked=false
        for who in f.actors:
            if who.escaped:continue
            if (b.p+Vector2(.0,-.737)).distance_to(who.p)<1.805:blocked=true
        var h=1.
        if blocked:h=.392
        if b.p.distance_to(o.p)<1.751:h=.226
        view.gale_life.parasol(a,h,b.foot)
        shades[j].position=view.pos(b.shadow,.062+j*.003)
        shades[j].material_override.set_shader_parameter("clock",t*2.)
        shades[j].material_override.set_shader_parameter("yaw",b.yaw)
        if b.driver>=0:
            var poncho=f.actors[b.driver]
            a.position.x+=.171*sin(poncho.step*.84)
    for j in bulbs.size():
        var u=st.bloom[j]
        bulbs[j].scale=Vector3(.74+.26*u,.37+.65*u,.74+.26*u)
        bulbs[j].rotation.z=(1.-u)*1.46
        frost[j].scale=Vector3.ONE*maxf(.061,u)*.764
    var q=view.pos(o.p,(.98 if o.owner>=0 else o.height)+.226)
    light.position=q+Vector3.UP*.236
    light.light_energy=st.ice*.467
    for j in dust.size():
        var n=dust[j]
        var a=fposmod(t*.483+.133*j,1.)
        n.position=view.pos(Bay.FLOWER+Vector2.from_angle(j*2.477+t*.321)*(.373+.773*a),.376+a*1.039)
        n.scale=Vector3.ONE*maxf(.015,sin(a*PI))
    for j in drops.size():
        var n=drops[j]
        n.visible=j<st.droplets.size()
        if not n.visible:continue
        var d=st.droplets[j]
        var age=(f.tick-d[2])/60.
        n.visible=age<1.173
        var y=maxf(.057,d[1]+.373-13.*age*age)
        n.position=view.pos(d[0]+Vector2.from_angle(d[2]*4.35)*.254,y)
        var size=1.-smoothstep(.52,1.173,age)
        n.scale=(Vector3(1.691,.356,1.56) if y<.061 else Vector3(.86,1.941,.86))*maxf(size,.01)
    for j in rings.size():
        var n=rings[j]
        n.visible=not o.hidden and st.dark
        if not n.visible:continue
        var a=fposmod(t*1.153+.397*j,1.)
        var off=Vector2.from_angle(1.854*j+t)*(.44+.148*sin(j))
        n.position=q+view.pos(off,a*.844-.29)
        n.scale=Vector3.ONE*maxf(.038,sin(a*PI)*st.ice*.86)
