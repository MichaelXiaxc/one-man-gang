extends RefCounted
## A silver cooling trough sunk into the bricks. The colour of the metal,
## the cook-off of the gloves and the length of the steam plume all read
## the same transfer of heat that the simulation uses.
const Forge=preload("res://forge.gd")
const Clay=preload("res://cast_mesh.gd")
const INK=Color("221e30")
const STEEL=Color("636c81")
const LIGHT=Color("dbeced")
const COPPER=Color("c86e34")
const YELLOW=Color("ffd442")
const DROP=Color("a0ffff")
const WATER=Color("147d99")
const RED=Color("ff4b1e")
var parts
var view
var flashes=[]
var bubbles=[]
var splashes=[]
var vapour=[]
var matt
var spout
var steam_mat
var roast
var spill
var soot=[]
var eddy
var drops=[]
var cuffs=[]
var glow

func _cylinder(p,r,height,color,lit=false):
    return parts._cyl(parts,p,r,height,color,lit)

func build(factory,s):
    parts=factory
    view=factory.view
    var b=Clay.new()
    var q=Forge.QUENCH
    var p=view.pos(q.get_center(),.06)
    b.box(p,Vector3(q.size.x+.205,.101,q.size.y+.164),INK,.047)
    b.box(p+Vector3.UP*.041,Vector3(q.size.x+.081,.08,q.size.y+.063),STEEL,.026)
    b.box(p+Vector3.UP*.065,Vector3(q.size.x-.101,.053,q.size.y-.171),WATER,.018)
    for side in [-1.,1.]:
        var edge=p+Vector3(0,.064,side*(q.size.y*.5-.022))
        b.box(edge,Vector3(q.size.x,.053,.075),LIGHT,.011)
        for i in 8:
            var v=edge+Vector3(i*.448-1.562,0.,.014*side)
            b.rod(v+Vector3.UP*.026,v+Vector3.UP*.056,.046,INK,-1.,6)
    for side in [-1.,1.]:
        var pp=p+Vector3(side*1.461,.181,-.953)
        b.rod(pp-Vector3.UP*.241,pp+Vector3.UP*.522,.094,COPPER,-1.,12)
        b.rod(pp+Vector3.UP*.456,pp+Vector3.UP*.736,.147,INK,-1.,12)
        b.rod(pp+Vector3.UP*.573,pp+Vector3(0,.573,.43),.112,LIGHT,-1.,12)
        b.rod(pp+Vector3(0,.412,.43),pp+Vector3(0,.685,.43),.123,COPPER,-1.,12)
        var stem=pp+Vector3(0,.163,.43)
        var tap=_cylinder(stem,.063,.518,DROP,true)
        drops.append([tap,stem])
    # Small fire chambers at the two ends of the casting line.
    for side in [-1.,1.]:
        var hood=Vector3(-10.416 if side<0 else 10.891,.0,-4.861)
        b.box(hood+Vector3(0,.365,0),Vector3(1.089,.73,2.351),INK,.07)
        for i in [-1.,1.]:
            var v=hood+Vector3(-side*.098,.549,i*.849)
            b.box(v,Vector3(1.23,1.076,.446),STEEL,.069)
            for k in 4:b.box(v+Vector3(.459-k*.308,.551,0),Vector3(.141,.067,.405),COPPER,.028)
        var rim=hood+Vector3(0,.964,0)
        b.box(rim,Vector3(.863,.366,1.946),COPPER,.066)
        for i in 4:
            b.box(rim+Vector3(.069,0.,.639-i*.414),Vector3(.789,.388,.143),INK,.021)
        for j in 3:
            flashes.append(_cylinder(rim+Vector3(.028,.214,.438-j*.418),.076,.077,RED))
        var v=hood+Vector3(-side*.574,.453,0.)
        parts._box(parts,v,Vector3(.062,.728,1.253),RED,true)
        view._light(parts,v,RED,1.7,2.43)
    parts._batch(parts,b)
    for i in 9:
        var strip=parts._box(parts,Vector3.ZERO,Vector3(.371,.025,.031),DROP,true)
        bubbles.append(strip)
    for i in 23:
        var fleck=parts._box(parts,Vector3.ZERO,Vector3(.073,.128,.067),DROP if i%2 else LIGHT,true)
        splashes.append(fleck)
    for i in 18:
        var plume=SphereMesh.new()
        plume.height=1.
        plume.radius=.5
        plume.radial_segments=10
        plume.rings=5
        var cloud=view._mesh(parts,plume,Vector3.ZERO,Color.WHITE)
        cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        var m=StandardMaterial3D.new()
        m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
        m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
        m.albedo_color=Color("f1fcffbd")
        cloud.material_override=m
        vapour.append(cloud)
    for i in 14:
        soot.append(parts._box(parts,Vector3.ZERO,Vector3(.056,.184,.048),YELLOW if i%3 else RED,true))
    roast=ShaderMaterial.new()
    roast.shader=Shader.new()
    roast.shader.code="""
shader_type spatial;
uniform float heat = 1.0;
uniform float flash=0.0;
void fragment(){
    vec3 metal=pow(COLOR.rgb,vec3(2.14));
    float spark=pow(clamp(1.0-dot(NORMAL,VIEW),0.,1.),1.81);
    vec3 hot=mix(vec3(1.,.47,.026),vec3(1.,.047,.002),heat);
    ALBEDO=mix(metal,hot,heat);
    EMISSION=hot*(.44+.68*spark+.164*flash)*heat+vec3(.95,.53,.11)*heat*spark;
    ROUGHNESS=.24;
    METALLIC=.23;
}"""
    view.props.loot.get_node("Model").material_override=roast
    glow=view._light(parts,Vector3.ZERO,RED,2.51,2.53)

func refresh(f,clock):
    var st=f.show
    var o=f.items.loot
    var t=clock if f.tick==0 else f.tick/60.
    var ember=st.glow if f.tick>0 else 1.
    var risk=f.actors[o.owner].hot if o.owner>=0 else 0.
    var center=view.props.loot.position+Vector3.UP*.25
    if o.owner==-1 and o.air==0 and Forge.QUENCH.has_point(o.p):
        view.props.loot.position.y=.097+.019*sin(t*8.2)
    for i in flashes.size():
        var hot=fposmod(t*2.+i*.33,1.)>.42
        parts._tint(flashes[i],YELLOW if hot else RED,hot)
    for i in drops.size():
        var tap=drops[i]
        var u=fposmod(t*6.+i*.314,1.)
        tap[0].scale.x=.85+.25*cos(t*24.+i)
        tap[0].scale.z=tap[0].scale.x
    for i in bubbles.size():
        var strip=bubbles[i]
        var p=Forge.QUENCH.get_center()
        var u=fposmod(i*.3993+t*.471,1.)
        strip.position=view.pos(p+Vector2(1.396*sin(5.185*i+t*.769),-.708+u*1.42),.163)
        strip.scale=Vector3(1.074*sin(u*PI)*(.59+.3*sin(i*1.95)),1.,1.)
        strip.rotation.y=.134*sin(t*2.8+i)
    var last=Vector2.ZERO
    var stamp=-500
    for a in f.actors:
        if a.soaked and a.pace>.2 and f.tick-6>stamp:
            last=a.p
            stamp=f.tick-6
    var k=f.tick-st.water_at
    if k>=0 and k<33 and st.wet:
        stamp=st.water_at
        last=st.splash_pt
    for i in splashes.size():
        var splash=splashes[i]
        var u=(f.tick-stamp-i%6)*.037
        splash.visible=u>0. and u<1.
        if not splash.visible:continue
        var high=k>=0 and k<33
        var v=Vector2.from_angle(i*2.397)
        splash.position=view.pos(last+v*(.263+u*(1.37 if high else .64)),.167+sin(u*PI)*(.456+.078*(i%8))*(1.79 if high else .57))
        splash.rotation.z=i+u*7.2
        splash.scale=Vector3.ONE*sin(u*PI)*1.32
    roast.set_shader_parameter("heat",ember)
    roast.set_shader_parameter("flash",sin(t*37.)*risk)
    glow.position=center+Vector3.UP*.4
    glow.light_energy=(2.22+.3*sin(t*11.))*ember if view.props.loot.visible else 0.
    var scald=smoothstep(.43,.99,risk)
    if o.owner>=0 and scald>.01:
        var person=view.burglars[o.owner]
        var signum=sin(t*26.)
        view.props.loot.position+=Vector3(.081*signum,.173*absf(signum),0.)*scald
        person.mask.rotation.z=signum*.263*scald
        person.mask.rotation.x-=.24*scald
        person.arms[0].rotation.x+=.51*signum*scald
        person.arms[1].rotation.x-=.51*signum*scald
    for i in soot.size():
        var bit=soot[i]
        bit.visible=ember>.035 and view.props.loot.visible
        if not bit.visible:continue
        var u=fposmod(t*1.946+i*.379,1.)
        var a=i*2.397
        bit.position=center+Vector3(cos(a)*(.34+u*.33),.1+u*(.67+scald*.931),sin(a)*.176)
        if o.air:bit.position-=view.pos(o.vel*.103*u)
        bit.scale=Vector3.ONE*(1.-u)*(.548+ember*.378+scald*.716)
        bit.rotation.z=.62*sin(a+t*12.6)
    for i in vapour.size():
        var cloud=vapour[i]
        var u=(k-(i%6)*2.)/42.
        var steam=st.wet and u>=0. and u<1.
        cloud.visible=steam or (risk>.38 and i<8)
        if not cloud.visible:continue
        var direction=Vector2.from_angle(i*2.39)
        var size
        if steam:
            cloud.position=view.pos(st.splash_pt+direction*(.371+1.053*u),.231+(1.6+.161*(i%4))*u)
            size=(.241+u*.797)*sin(u*PI)
            cloud.material_override.albedo_color=Color(.94,.996,1.,.52*(1.-u))
        else:
            u=fposmod(t*1.716+i*.249,1.)
            cloud.position=center+view.pos(direction*(.36+.17*u),.091+.993*u)
            size=.271*scald*sin(u*PI)
            cloud.material_override.albedo_color=Color(.333,.181,.167,(1.-u)*.71)
        cloud.scale=Vector3(size,size*.924,size)
    _hot_mitts(f,t)

# Gold stays hot longer than paws. The left and right gauntlets cool
# individually on the actual joints, even after the ingot is thrown away.
func _hot_mitts(f,t):
    for a in f.actors:
        if a.id>=cuffs.size():
            var pair=[]
            for j in 2:
                var shell=parts._node(parts)
                var hand=SphereMesh.new()
                hand.radius=.164
                hand.height=.369
                hand.radial_segments=12
                hand.rings=6
                var palm=view._mesh(shell,hand,Vector3(0,-.458,.032),RED,true)
                var trim=parts._cyl(shell,Vector3(0,-.32,.026),.157,.086,YELLOW,true)
                var puff=parts._cyl(shell,Vector3(0,-.362,.01),.127,.129,RED,true)
                pair.append([shell,palm,trim,puff])
            cuffs.append(pair)
        for j in 2:
            var piece=cuffs[a.id][j]
            var grip=piece[0]
            grip.visible=a.hot>.08 and not a.escaped
            if not grip.visible:continue
            grip.global_transform=view.burglars[a.id].arms[j].global_transform
            var temp=smoothstep(.061,.731,a.hot)
            var pulse=a.hot>.731 and cos(t*32.)<0.
            piece[1].scale=Vector3.ONE*(.751+temp*.351+(.1 if pulse else 0.))
            parts._tint(piece[1],LIGHT if pulse else (RED if a.hot>.43 else COPPER),a.hot>.43)
            parts._tint(piece[2],YELLOW if a.hot>.61 else RED,temp>.49)
            piece[2].scale.y=.348+temp*1.372
            piece[3].visible=a.hot>.463
            piece[3].scale=Vector3(1.143,1.+a.hot*1.357,1.143)
    for i in range(f.actors.size(),cuffs.size()):
        for part in cuffs[i]:part[0].visible=false
