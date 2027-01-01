extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const Tank=preload("res://tanks.gd")
const BRASS=Color("d68926")
const GOLD=Color("ffce54")
const RUST=Color("844b2a")
const BLACK=Color("142c39")
const STRIPE=Color("ed5035")
const IVORY=Color("fff5d5")
const SURF=Color("87fff2")
const BLUE=Color("21c7ed")
var view
var set
var pool=[]
var scales=[]
var foam=[]
var slides=[]
var fins=[]
var collars=[]
var necklace
var wet=[]
var highlights=[]
var lift_yard=false

func build(k,_s):
    set=k
    view=k.view
    lift_yard=_s.level==53
    var fixture=Clay.new()
    for i in 2:
        var bath=Tank.BASINS[i]
        var plane=PlaneMesh.new()
        plane.size=bath.size
        plane.subdivide_depth=68
        plane.subdivide_width=62
        var water=MeshInstance3D.new()
        water.mesh=plane
        water.material_override=ShaderMaterial.new()
        water.material_override.shader=preload("res://ripple_tank.gdshader")
        water.material_override.set_shader_parameter("extent",bath.size)
        water.cast_shadow=0
        water.extra_cull_margin=1.
        k.add_child(water)
        water.position=view.pos(bath.get_center())
        pool.append(water)
        _wall(fixture,i)
        for j in 2:
            var p=Vector3(bath.position.x+.278 if j==0 else bath.end.x-.278,-1.34,bath.position.y+.144)
            fixture.rod(p,p+Vector3.UP*1.861,.095,RUST,.082)
            fixture.rod(p+Vector3.UP*1.815,p+Vector3.UP*1.9,.116,GOLD)
            for z in 8:
                var h=p+Vector3.UP*(.161*z+.245)
                fixture.rod(h,h+Vector3.UP*.078,.113,IVORY if z%2 else STRIPE)
            var wheel=Clay.new()
            wheel.loop(Vector3.ZERO,.198,.079,GOLD)
            wheel.loop(Vector3.UP*.013,.129,.039,STRIPE)
            var floaty=k._batch(k,wheel)
            floaty.position=p
            scales.append([floaty,i])
    # Visible pipe linking both tanks under the walkway.
    for zz in [-3.71,2.71]:
        var p=Vector3(-3.08,.08,zz)
        var q=Vector3(-.92,.08,zz)
        fixture.rod(p,q,.173,BLACK,.173,12)
        for j in 9:
            var at=p.lerp(q,.054+j*.114)
            fixture.rod(at,at+Vector3.RIGHT*.079,.208,BRASS if j in [0,1,7,8] else RUST,.208,12)
            if j in [0,8]:
                fixture.rod(at-Vector3.RIGHT*.041,at,.242,GOLD)
                fixture.rod(at,at-Vector3.UP*.49,.159,RUST)
            if j==4:
                fixture.rod(at,at+Vector3.UP*.216,.091,BRASS)
                fixture.loop(at+Vector3.UP*.234,.219,.041,STRIPE)
                for a in 3:fixture.rod(at+Vector3.UP*.24,at+Vector3(cos(a*TAU/3)*.211,.24,sin(a*TAU/3)*.211),.021,STRIPE)
        var tube=k._node(k,p.lerp(q,.5))
        for j in 6:
            var pane=k._box(tube,Vector3((j-2.5)*.226,.208,0.),Vector3(.197,.041,.167),SURF,true)
            pane.cast_shadow=0
        highlights.append(tube)
    k._batch(k,fixture)
    var bead=Clay.new()
    bead.oval(Vector3.ZERO,Vector3(.083,.134,.097),SURF,Vector3(.13,.41,.13),.87,7)
    bead.oval(Vector3(-.023,.057,.031),Vector3(.053,.071,.065),IVORY,Vector3.ZERO,1.,7)
    for j in 39:foam.append(k._batch(k,bead))
    for j in 3:
        var slide=k._node(k)
        var side=Vector2.LEFT if j==0 else Vector2.DOWN
        slide.position=view.pos([Tank.CROSS,Tank.LOW,Tank.OUT][j],.091)
        slide.rotation.y=atan2(side.x,side.y)
        for l in 7:
            var x=(l-3)*.247
            k._box(slide,Vector3(x,.011,l%2*.083),Vector3(.217,.068+.041*(l%2),.62-(l%3)*.052),BLUE,true)
            k._box(slide,Vector3(x,.042,.022+.16*(l%2)),Vector3(.118,.064,.188),SURF,true)
        slides.append(slide)
    necklace=Clay.new()
    var pipe=Vector3(.411,1.039,.061)
    necklace.rod(pipe,pipe+Vector3.UP*.743,.061,GOLD)
    necklace.rod(pipe+Vector3.UP*.677,pipe+Vector3.UP*.762,.077,STRIPE)
    necklace.rod(pipe+Vector3.UP*.761,pipe+Vector3.UP*.772,.064,BLACK)
    necklace.cord([pipe,pipe+Vector3(.0,-.117,.219),pipe+Vector3(-.19,-.163,.23)],.05,BRASS)
    for j in 2:
        var drop=Clay.new()
        for h in 5:
            var p=Vector3(.08*h,.0,0.)
            drop.rod(p,p+Vector3.RIGHT*.05,.043,IVORY)
        wet.append(k._batch(k,drop))

func _wall(m,i):
    var r=Tank.BASINS[i]
    for side in 4:
        var n=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT][side]
        var axis=Vector2(n.y,-n.x)
        var length=r.size.y if side%2 else r.size.x
        var start=r.get_center()+n*r.size*.5-axis*length*.5
        var pieces=ceili(length/.44)
        for j in pieces:
            var p=start+axis*((j+.5)*length/pieces)
            var low=side==2 and absf(p.x-(Tank.LOW.x if i==1 else Tank.OUT.x))<1.68
            low=low or i==1 and side==3 and absf(p.y-Tank.CROSS.y)<1.41
            if lift_yard and i==1:
                low=side==2 and p.x>.08 and p.x<2.886
            var d=view.pos(axis)*length/pieces*.506
            var y=.02 if low else .194
            var q=view.pos(p-n*.041,y)
            var col=Color("96efe3") if low else GOLD if j%3==2 else BRASS
            m.rod(q-d,q+d,.06 if low else .079,col)
            if not low:
                m.rod(q-d-Vector3.UP*.141,q+d-Vector3.UP*.141,.071,RUST)
                if j%2==1:
                    m.rod(q-Vector3.UP*.213,q+Vector3.UP*.052,.081,BLACK)
                    m.rod(q+Vector3.UP*.036,q+Vector3.UP*.076,.086,IVORY)
            else:
                m.rod(q-d+view.pos(n)*.17,q+d+view.pos(n)*.17,.033,IVORY)
                m.rod(q,q-view.pos(n)*.213-Vector3.UP*.342,.037,BLACK)
            if j%3==1:
                for a in 4:
                    var at=q-Vector3.UP*(.357+a*.255)-view.pos(n)*.024
                    m.rod(at-d*.48,at+d*.48,.039,IVORY if a%2 else BRASS)

func _surface(f,i,t):
    var node=pool[i]
    var pulses=PackedVector4Array()
    var directions=PackedVector2Array()
    for wave in f.show.waves:
        if wave.i!=i:continue
        if pulses.size()>=12:
            pulses.remove_at(0)
            directions.remove_at(0)
        pulses.append(Vector4(wave.p.x,wave.p.y,(f.tick-wave.when)*Tank.WAVE/60.,wave.force))
        directions.append(wave.dir)
    pulses.resize(12)
    directions.resize(12)
    node.position.y=f.show.levels[i]
    node.material_override.set_shader_parameter("frame",t)
    node.material_override.set_shader_parameter("pulses",pulses)
    node.material_override.set_shader_parameter("course",directions)

func _swim(f,t):
    while collars.size()<f.actors.size():
        var rig=set._node(set)
        set._batch(rig,necklace)
        collars.append(rig)
    for i in collars.size():
        var rig=collars[i]
        rig.visible=false
        if i>=f.actors.size():continue
        var a=f.actors[i]
        if a.escaped:continue
        var doll=view.burglars[i]
        var in_water=a.depth<-.046
        if not in_water:continue
        var phase=a.wade*4.13
        var punch=sin(PI*clampf((f.tick-a.stroke)/18.,0.,1.))
        doll.position.y+=a.depth+.033*sin(phase+t)+punch*.126
        var roll=.094*sin(phase)
        doll.trunk.rotation.z+=roll
        doll.trunk.rotation.x-=.19
        if a.hand=="" and a.fallen==0:
            for side in 2:
                var dir=1.-2.*side
                doll.arms[side].rotation=Vector3(-.912+1.23*dir*cos(phase),.0,-dir*(.69+.452*sin(phase)-punch*.27))
        if a.hand!="":
            view.props[a.hand].position.y+=a.depth+.367
        view.cast.shadow(doll,false)
        rig.visible=true
        rig.position=doll.position
        rig.rotation.y=atan2(a.dir.x,a.dir.y)
        rig.rotation.z=roll

func refresh(f,t):
    var st=f.show
    for i in 2:_surface(f,i,t)
    for z in scales:z[0].position.y=st.levels[z[1]]+.034
    # Rippling panes in both inspection pipes. Let the current itself
    # make the direction of the hydraulic link legible as the safe lifts.
    var flow=st.velocities[1]
    for tube in highlights:
        tube.visible=absf(flow)>.0007
        if not tube.visible:continue
        for j in tube.get_child_count():
            var pane=tube.get_child(j)
            var u=fposmod(j/6.+signf(flow)*f.tick*.036,1.)
            pane.position.x=lerpf(-.916,.916,u)
            var flash=sin(PI*u)
            var height=.58+.32*flash+minf(.673,absf(flow)*15.)
            pane.scale=Vector3(.861,height,height)
            set._tint(pane,BLUE.lerp(SURF,flash),true)
    for i in slides.size():
        var slide=slides[i]
        var u=(f.tick-st.hull)/34.
        slide.visible=st.mouth==i and u>=0. and u<1. and not lift_yard
        if slide.visible:
            slide.scale.z=.161+sin(PI*u)*1.4
            slide.scale.y=.41+sin(PI*u)*2.8
    if f.items.loot.fixed:
        var bottle=view.props.loot
        bottle.rotation.z=.057*sin(t*3.86)+st.current.x*.029
        bottle.rotation.x=-.048*sin(t*2.42)-st.current.y*.024
        view.cast.shadow(bottle,false)
    for k in Tank.PLUMBS+["cart"]:
        var o=f.items[k]
        if o.sank<0:continue
        view.props[k].rotation.z=smoothstep(0.,19.,f.tick-o.sank)*(-.38 if k!="cart" else .577)
        view.cast.shadow(view.props[k],false)
    _swim(f,t)
    for i in foam.size():
        var bit=foam[i]
        var idx=st.waves.size()-1-(i%3)
        bit.visible=false
        if idx<0:continue
        var splash=st.waves[idx]
        var u=(f.tick-splash.when)/25.
        if u<0. or u>=1.:continue
        var a=2.399*i
        var radius=(.245+.88*u)*(.8+.178*cos(i))
        var h=st.levels[splash.i]+sin(u*PI)*(.635+.25*sin(i)+1.56*splash.force)
        bit.position=view.pos(splash.p+Vector2(cos(a),sin(a))*radius,h)
        bit.visible=true
        bit.scale=Vector3.ONE*maxf(.017,sin(PI*u)*1.147)
    for i in 2:
        var wake=wet[i]
        wake.visible=f.items.loot.fixed and st.current.length()>.51
        if not wake.visible:continue
        var d=st.current.normalized()
        var p=f.items.loot.p-d.rotated(-.592 if i else .592)*(.771+.16*sin(t*8.))
        wake.position=view.pos(p,st.levels[st.ship]+.047)
        wake.rotation.y=-d.angle()+(.436 if i else -.436)
