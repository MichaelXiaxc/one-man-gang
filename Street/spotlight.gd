extends RefCounted
## A hand-cranked newsreel camera and the audience in the royal boxes.
## The key light is attached to its actual lens. Its footprint can wander
## all the way across the scenery, not just between preset points.
const Act=preload("res://matinee.gd")
const Clay=preload("res://cast_mesh.gd")
const NIGHT=Color("131631")
const STEEL=Color("4e5067")
const BROWN=Color("8b4728")
const MILK=Color("ffefcd")
const CORN=Color("ffb22b")
const HOT=Color("ff273d")
const ICE=Color("8ffeff")
const TEAL=Color("227075")
const BASE=Vector3(-4.26,2.74,-6.62)
const FACES=[Color("efb578"),Color("bd8368"),Color("9594b3"),Color("79acbb"),Color("ffe1c9")]
var factory
var view
var cast=[]
var flashes=[]
var device
var bulbs=[]
var reels=[]
var lamp
var glass
var jet
var smoke
var pool
var foot
var triangles=ImmediateMesh.new()
var sparkle
var bulb
var hood

func build(kit,s):
    factory=kit
    view=kit.view
    _camera()
    _seats()
    _beam()

func _camera():
    var frame=Clay.new()
    for v in [Vector3(-.456,0.,-.344),Vector3(.49,0.,-.29),Vector3(0.,0.,.523)]:
        frame.rod(BASE,BASE+v+Vector3.DOWN*2.66,.057,CORN)
        frame.rod(BASE+v*.39+Vector3.DOWN*1.01,BASE+v+Vector3.DOWN*2.67,.096,NIGHT)
    frame.rod(BASE-Vector3.UP*.327,BASE,.196,BROWN)
    factory._batch(factory,frame)
    device=factory._node(factory,BASE)
    var m=Clay.new()
    m.box(Vector3.ZERO,Vector3(.793,.694,1.033),NIGHT,.068)
    m.box(Vector3(0,.011,-.12),Vector3(.831,.581,.656),TEAL,.041)
    m.rod(Vector3(0,0,.362),Vector3(0,0,.695),.251,CORN,.326,20)
    m.rod(Vector3(0,0,.596),Vector3(0,0,.941),.259,NIGHT,.462,20)
    m.loop(Vector3(0,.0,.92),.459,.049,CORN,Vector3(PI*.5,0,0),18)
    for side in [-1.,1.]:
        var reel=Clay.new()
        reel.rod(Vector3(-.127,0.,0.),Vector3(.129,0.,0.),.341,NIGHT,-1.,24)
        for q in [-1.,1.]:
            reel.rod(Vector3(q*.122,0.,0.),Vector3(q*.151,0.,0.),.32,BROWN,-1.,24)
            for i in 6:
                var phi=TAU*i/6.
                var p=Vector3(q*.145,.178*cos(phi),.178*sin(phi))
                reel.rod(p,p+Vector3(q*.034,0.,0.),.083,NIGHT,-1.,10)
            reel.loop(Vector3(q*.153,0.,0.),.296,.021,CORN,Vector3(0.,0.,PI*.5),18)
        var wheel=factory._batch(device,reel)
        wheel.position=Vector3(0.,.54,side*.359-.139)
        reels.append(wheel)
    factory._batch(device,m)
    glass=factory._cyl(device,Vector3(0,0,.936),.417,.058,ICE,true)
    glass.rotation.x=PI*.5
    for i in 3:
        var v=Vector3(-.199+.198*i,.373,.278)
        bulbs.append(factory._cyl(device,v,.081,.124,HOT,true))
    lamp=view._light(factory,Vector3.ZERO,ICE,2.4,3.84)

func _seats():
    var cache=[]
    for j in 5:
        var m=Clay.new()
        var coat=[TEAL,Color("e9533c"),Color("ffd78b"),Color("252754"),Color("61769b")][j]
        m.oval(Vector3(0.,-.172,0),Vector3(.326,.392,.228),coat)
        m.box(Vector3(0,-.146,.237),Vector3(.135,.207,.062),MILK,.024,Vector3(0,0,.13))
        var c=FACES[j]
        m.oval(Vector3(0.,.174,0.),Vector3(.389,.355,.344),c)
        for d in [-1.,1.]:
            if j in [0,1,2]:
                m.oval(Vector3(.278*d,.412,-.079),Vector3(.132,.143,.087),c)
                m.oval(Vector3(.281*d,.41,-.011),Vector3(.076,.081,.055),BROWN)
            if j==4:
                m.oval(Vector3(d*.157,.539,-.056),Vector3(.076,.234,.073),c,Vector3(-.35,.0,-d*.27))
            if j==2:
                m.oval(Vector3(d*.179,.205,.269),Vector3(.145,.128,.064),STEEL)
            m.oval(Vector3(d*.154,.213,.296),Vector3(.091,.121,.062),MILK)
            m.oval(Vector3(d*.14,.202,.342),Vector3(.057,.083,.039),NIGHT)
            m.oval(Vector3(d*.134,.23,.379),Vector3(.016,.022,.013),Color.WHITE)
        if j==3:
            m.oval(Vector3(0.,.097,.364),Vector3(.171,.064,.161),CORN)
        else:
            m.oval(Vector3(0,.083,.32),Vector3(.142,.095,.095),MILK)
            m.oval(Vector3(0,.118,.411),Vector3(.067,.044,.032),NIGHT)
        if j%2==0:
            m.box(Vector3(0,-.157,.33),Vector3(.435,.233,.254),NIGHT,.034)
            m.rod(Vector3(0,-.167,.423),Vector3(0,-.167,.528),.103,BROWN,-1.,10)
            m.rod(Vector3(0,-.167,.495),Vector3(0,-.167,.55),.078,ICE,-1.,10)
        else:
            m.oval(Vector3(-.16,-.13,.272),Vector3(.195,.106,.133),Color("b21e3a"),Vector3(.0,.0,.281))
        cache.append(m.bake())
    for side in [-1.,1.]:
        for row in 2:
            for j in 7:
                if (j+row*3+int(side))%6==0:continue
                var i=cast.size()
                var kind=(j+row*3+int(side)+2)%5
                var spectator=MeshInstance3D.new()
                spectator.mesh=cache[kind]
                spectator.material_override=view.cast._paint
                var p=Vector3((8.929+(j-3)*1.092)*side,1.683+row*.261,-5.237-row*1.364)
                spectator.position=p
                factory.add_child(spectator)
                cast.append([spectator,p])
                if kind%2==0:
                    var flare=factory._node(factory,p)
                    for k in 4:
                        var stick=factory._box(flare,Vector3.ZERO,Vector3(.8,.043,.06),MILK if k%2 else ICE,true)
                        stick.rotation.z=k*PI/4.
                    flashes.append([spectator,flare,i])
    sparkle=view._light(factory,Vector3.ZERO,Color("f9fdff"),1.8,2.36)

func _beam():
    pool=MeshInstance3D.new()
    var pl=PlaneMesh.new()
    pl.size=Vector2.ONE*Act.RANGE*2.72
    pool.mesh=pl
    pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    factory.add_child(pool)
    foot=ShaderMaterial.new()
    foot.shader=Shader.new()
    foot.shader.code="""
shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
uniform vec4 gel:source_color;
uniform float glare=0.;
uniform float iris=0.;
void fragment(){
    vec2 v=UV*2.-1.;
    float d=length(v);
    float f=(1.-smoothstep(.55,.99,d))*.27+(1.-smoothstep(.665,.774,d))*.48;
    float cuts=pow(abs(cos(atan(v.y,v.x)*6.+iris)),7.5)*smoothstep(.25,.68,d);
    ALBEDO=gel.rgb*(.819+glare*.96);
    ALPHA=f*(1.+.18*cuts);
}"""
    pool.material_override=foot
    jet=MeshInstance3D.new()
    jet.mesh=triangles
    jet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    factory.add_child(jet)
    smoke=ShaderMaterial.new()
    smoke.shader=Shader.new()
    smoke.shader.code="""
shader_type spatial;
render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
uniform vec4 tint:source_color;
uniform float wind;
void fragment(){
    float light=.71+.2*cos(UV.x*35.+wind)+.12*cos(UV.x*11.-wind*.56);
    ALBEDO=tint.rgb;
    ALPHA=(.051+.107*pow(1.-UV.y,4.))*light;
}"""
    jet.material_override=smoke

func _cast(start,end):
    triangles.clear_surfaces()
    triangles.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in 28:
        var a=i*TAU/28.
        var b=(i+1)*TAU/28.
        triangles.surface_set_uv(Vector2(a,0.))
        triangles.surface_add_vertex(start)
        triangles.surface_set_uv(Vector2(a,1.))
        triangles.surface_add_vertex(end+Vector3(cos(a),0,sin(a))*Act.RANGE)
        triangles.surface_set_uv(Vector2(b,1.))
        triangles.surface_add_vertex(end+Vector3(cos(b),0,sin(b))*Act.RANGE)
    triangles.surface_end()

func refresh(f,clock):
    var st=f.show
    var t=f.tick/60. if f.tick>0 else clock
    var aim=view.pos(st.lens,.079)
    device.look_at(aim,Vector3.UP,true)
    var point=device.to_global(Vector3(0,0,.979))
    var blink=f.tick-st.snapshot
    var flash=1.-smoothstep(.0,8.,blink) if blink>=0 else 0.
    var color=Color("a2dcff").lerp(HOT,smoothstep(.08,.82,st.shutter))
    color=color.lerp(Color("fff9cd"),flash)
    pool.position=aim
    foot.set_shader_parameter("gel",color)
    foot.set_shader_parameter("iris",t*.54)
    foot.set_shader_parameter("glare",flash)
    smoke.set_shader_parameter("tint",color)
    smoke.set_shader_parameter("wind",t*.72)
    _cast(point,aim)
    lamp.position=aim+Vector3.UP*1.52
    lamp.light_color=color
    lamp.light_energy=2.944+1.23*st.shutter+10.44*flash
    for j in bulbs.size():
        var on=st.shutter>.09+j*.276
        factory._tint(bulbs[j],HOT if on else BROWN,on)
    factory._tint(glass,color,true)
    for wheel in reels:wheel.rotation.x=-t*4.-st.shutter*4.
    var j=-1
    for item in cast:
        j+=1
        var v=item[0]
        var result=aim-item[1]
        var wave=sin(t*(12.3+.7*(j%4))+j*1.48)
        v.position.y=item[1].y+sin(t*3.6+j*1.72)*.026+absf(wave)*st.audience*.146
        v.rotation.y=clampf(atan2(result.x,result.z),-1.39,1.39)
        v.rotation.z=.076*sin(t*3.18+j)+st.audience*.137*wave
        v.rotation.x=-.139+.081*st.audience*wave
    sparkle.light_energy=0.
    for pair in flashes:
        var u=(f.tick-st.bow-(pair[2]*19)%42)/8.
        var flare=pair[1]
        flare.visible=u>=0. and u<1.
        if not flare.visible:continue
        flare.position=pair[0].position+pair[0].basis*Vector3(0,-.106,.638)
        flare.rotation.x=-.82
        flare.rotation.z=pair[2]*2.417+.75*u
        flare.scale=Vector3.ONE*(.13+sin(u*PI)*1.249)
        sparkle.position=flare.position+Vector3.UP*.131
        sparkle.light_energy=sin(u*PI)*1.69
