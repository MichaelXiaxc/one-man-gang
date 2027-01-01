extends Node3D
## All gameplay graphics are a read-only view of the live simulation or a film frame.
const Sim=preload("res://sim.gd")
const Cast=preload("res://cast.gd")
const Factory=preload("res://cast_factory.gd")
const Life=preload("res://cast_life.gd")
var life
var fair_life=preload("res://cast_fair_life.gd").new()
var gale_life=preload("res://cast_gale_life.gd").new()
var tide_life=preload("res://cast_tide_life.gd").new()
var river_life=preload("res://cast_river_life.gd").new()
const Acting=preload("res://acting.gd")
const Sparks=preload("res://sparks.gd")
const Details=preload("res://set_accents.gd")
var factory
var sparks
var details
var feature
var footplate
const Stage=preload("res://stage.gd")
const COLORS=[Color("ff5a9c"),Color("ff913f"),Color("42dbff"),Color("cc96ff"),Color("ff776b"),Color("c5ff44")]
const MINT=Color("29ffd0")
const SUN=Color("ffd331")
const PINK=Color("ff3369")
const INK=Color("15172a")
var cam=Camera3D.new()
var cast=Cast.new()
var stage
var posters=Node3D.new()
var scene
var sim
var burglars=[]
var props={}
var dog
var door
var face
var rim_mat
var car
var beam
var bounce
var prism
var spot
var van_light
var party
var shards=[]
var materials={}
var level=0

func _ready():
    # A subtle light on the active robber's mask and jacket. Keep this out
    # of the finished film, where the whole cast has equal billing.
    rim_mat=cast._paint.duplicate()
    var glow=ShaderMaterial.new()
    glow.shader=Shader.new()
    glow.shader.code="""
shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never;
void fragment(){
    float edge=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.2);
    ALBEDO=vec3(1.,.975,.93);
    ALPHA=.34*edge;
}"""
    rim_mat.next_pass=glow
    add_child(cam)
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.far=120.0
    cam.add_child(posters)
    for i in [1,2,0]:
        var node=cast.actor(i,COLORS[i])
        posters.add_child(node)
        if cast.has_method("poster"): cast.poster(node,i)
        else: cast.pose(node,Vector2.DOWN,0.,0.,false,0.,0.)
        cast.shadow(node,false)
    var fill=OmniLight3D.new()
    fill.omni_range=17.5
    fill.light_color=Color("ffe6d7")
    fill.light_energy=1.05
    fill.position=Vector3(4.9,-0.5,-3.5)
    posters.add_child(fill)
    var side=OmniLight3D.new()
    side.omni_range=13.0
    side.light_color=Color("ff208c")
    side.light_energy=6.0
    side.position=Vector3(-1.2,2.3,-16)
    posters.add_child(side)
    var rim=OmniLight3D.new()
    rim.omni_range=11.0
    rim.light_color=Color("00ddff")
    rim.light_energy=6.5
    rim.position=Vector3(12,0,-15)
    posters.add_child(rim)

func _poster(t):
    var idx=0
    for v in [Vector3(9.76,-8.18,-16.7),Vector3(0.69,-8.23,-16.1),Vector3(4.78,-9.83,-11.35)]:
        var a=posters.get_child(idx)
        cast.poster(a,[1,2,0][idx],t)
        var sc=[4.58,4.32,5.27][idx]
        a.position=v+Vector3(0,0.06*sin(t*2.8+idx),0)
        a.rotation_degrees=Vector3(4.0,[-11,13,-7][idx]+1.4*sin(t*1.1+idx),[-6,7,-5][idx]+1.0*sin(t*1.9))
        a.scale=Vector3.ONE*sc
        idx+=1

func pos(p:Vector2,y=0.0):
    return Vector3(p.x,y,p.y)

func screen(p:Vector2,y=0.0):
    return cam.unproject_position(pos(p,y))

func _mat(col,lit=false):
    var key=str(col)+str(lit)
    if not materials.has(key):
        var m=StandardMaterial3D.new()
        m.albedo_color=col
        m.roughness=0.68
        if lit:
            m.emission_enabled=true
            m.emission=col
            m.emission_energy_multiplier=.88
        materials[key]=m
    return materials[key]

func _mesh(parent,mesh,where,col,lit=false):
    var n=MeshInstance3D.new()
    parent.add_child(n)
    n.mesh=mesh
    n.position=where
    n.material_override=_mat(col,lit)
    if lit: n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return n

func _box(parent,where,size,col,lit=false):
    var box=BoxMesh.new()
    box.size=size
    return _mesh(parent,box,where,col,lit)

func _line(l,a,b,w):
    l.position=(a+b)*0.5
    l.scale=Vector3(maxf(a.distance_to(b),0.001),w,w)
    l.rotation.y=atan2(a.z-b.z,b.x-a.x)
    l.rotation.z=atan2(b.y-a.y,Vector2(b.x-a.x,b.z-a.z).length())

func _light(parent,p,col,energy,reach):
    var n=OmniLight3D.new()
    parent.add_child(n)
    n.position=p
    n.light_color=col
    n.light_energy=energy
    n.omni_range=reach
    n.light_specular=0.2
    return n

func set_case(s):
    var reuse=level==s.level and sim!=null and sim.vintage==s.vintage
    sim=s
    if reuse:
        configure(s)
        return
    level=s.level
    if is_instance_valid(stage):
        stage.free()
        scene.free()
    stage=Stage.new()
    add_child(stage)
    var original=Sim.new(level) if s.tick>0 or s.vintage else s
    if s.vintage:preload("res://vintage.gd").dress(original)
    stage.build(level,original.shelves,original)
    scene=Node3D.new()
    add_child(scene)
    burglars=[]
    props={}
    shards=[]
    for k in s.items:
        var item=cast.prop(s.items[k].kind)
        scene.add_child(item)
        props[k]=item
    dog=cast.actor(-1,Color.SKY_BLUE)
    scene.add_child(dog)
    dog.visible=s.dog
    if s.truck:
        car=cast.prop("cakefloat" if level==47 else "duckboat" if level in [30,34,48] else "car")
        scene.add_child(car)
    if level in [3,6]:
        beam=_box(scene,Vector3.ZERO,Vector3.ONE,PINK,true)
        if level==6:
            var eye=cast.prop("camera")
            scene.add_child(eye)
            eye.rotation.y=-PI/2
            eye.position=pos(Sim.EYE,0.92)
            cast.shadow(eye,false)
        else:
            var dot=SphereMesh.new()
            dot.radius=.126
            dot.height=.253
            spot=_mesh(scene,dot,Vector3.ZERO,PINK,true)
            bounce=_box(scene,Vector3.ZERO,Vector3.ONE,PINK,true)
            prism=_box(scene,Vector3.ZERO,Vector3(.16,.16,.16),Color.WHITE,true)
            _box(scene,pos(Sim.LIFT,0.026),Vector3(2.9,0.046,1.98),Color("35344a"))
            for edge in [-1,1]:
                _box(scene,pos(Sim.LIFT+Vector2(edge*1.38,0),0.05),Vector3(0.08,0.05,1.95),SUN,true)
    if level==1:_make_gate()
    factory=Factory.new()
    scene.add_child(factory)
    factory.setup(self,original)
    footplate=preload("res://footplate.gd").new()
    footplate.build(factory)
    details=Details.new()
    details.build(factory,original)
    life=Life.new()
    life.build(factory,original)
    feature=null
    if level==5 and not s.vintage:feature=preload("res://gemini_props.gd").new()
    if level==4 and not s.vintage:feature=preload("res://airmail_props.gd").new()
    if level==7:feature=preload("res://spotlight.gd").new()
    if level==9:feature=preload("res://forge_props.gd").new()
    if level==11 and not s.vintage:feature=preload("res://chronos_props.gd").new()
    if level==10:feature=preload("res://bank_props.gd").new()
    if level==16 and not s.vintage:feature=preload("res://porter_props.gd").new()
    if level in [17,18,19]:feature=preload("res://exhibition_props.gd").new()
    if level==20:feature=preload("res://kiln_props.gd").new()
    if level==21:feature=preload("res://pachinko_props.gd").new()
    if level==22:feature=preload("res://bridge_props.gd").new()
    if level==23:feature=preload("res://magpie_props.gd").new()
    if level==24:feature=preload("res://wash_props.gd").new()
    if level==25:feature=preload("res://laundry_props.gd").new()
    if level==26:feature=preload("res://photo_props.gd").new()
    if level==27:feature=preload("res://wedding_props.gd").new()
    if level==28:feature=preload("res://floe_props.gd").new()
    if level==29:feature=preload("res://tank_props.gd").new()
    if level==30:feature=preload("res://mail_props.gd").new()
    if level==31:feature=preload("res://platter_props.gd").new()
    if level==32:feature=preload("res://brood_props.gd").new()
    if level==33:feature=preload("res://induct_props.gd").new()
    if level==34:feature=preload("res://moon_props.gd").new()
    if level==35:feature=preload("res://awning_props.gd").new()
    if level==36:feature=preload("res://auction_props.gd").new()
    if level==37:feature=preload("res://skyhook_props.gd").new()
    if level==38:feature=preload("res://linekite_props.gd").new()
    if level==39:feature=preload("res://nursery_props.gd").new()
    if level==40:feature=preload("res://red_eye_props.gd").new()
    if level==41:feature=preload("res://reflections_props.gd").new()
    if level==42:feature=preload("res://thermal_props.gd").new()
    if level==43:feature=preload("res://shells_props.gd").new()
    if level==44:feature=preload("res://procession_props.gd").new()
    if level==45:feature=preload("res://crags_props.gd").new()
    if level==46:feature=preload("res://album_props.gd").new()
    if level==47:feature=preload("res://icing_props.gd").new()
    if level==48:feature=preload("res://moonfall_props.gd").new()
    if level==49:feature=preload("res://banquet_props.gd").new()
    if level==51:feature=preload("res://splice_props.gd").new()
    if level==52:feature=preload("res://redcarpet_props.gd").new()
    if level==53:feature=preload("res://drydock_props.gd").new()
    if level==50:feature=preload("res://mill_props.gd").new()
    if level==54:feature=preload("res://courier_props.gd").new()
    if level==55:feature=preload("res://portage_props.gd").new()
    if level==56:feature=preload("res://pearl_props.gd").new()
    if feature!=null:feature.build(factory,original)
    sparks=Sparks.new()
    scene.add_child(sparks)
    sparks.setup(self)
    van_light=_light(scene,Vector3(-8.1,1.1,6.25),MINT,1.28,3.05)
    party=_light(scene,Vector3.ZERO,Color("fff4ad"),0.45,3.1)
    configure(s)

func configure(s):
    sim=s
    while burglars.size()<s.actors.size():
        var i=burglars.size()
        var a=cast.actor(i,COLORS[i%6])
        scene.add_child(a)
        burglars.append(a)
    for i in burglars.size(): burglars[i].visible=i<s.actors.size()
    for bit in shards: bit.free()
    shards=[]

func _make_gate():
    door=Node3D.new()
    scene.add_child(door)
    door.position=Vector3(-4.5,0,-2.6)
    _box(door,Vector3(0,0.804,0),Vector3(3.49,1.60,0.21),INK)
    for i in 8:
        _box(door,Vector3(0,0.20*i+0.11,0.104),Vector3(3.37,0.169,0.07),Color("5f708b"))
    _box(door,Vector3(0,0.1,0.16),Vector3(3.4,0.16,0.055),INK)
    for i in range(-5,6):
        _box(door,Vector3(i*0.302,0.104,0.193),Vector3(0.115,0.17,0.04),SUN).rotation.z=-0.48
    face=[]
    for s in [-1.,1.]:
        var post=Vector3(-4.51+s*1.91,1.676,-2.6)
        _box(scene,post,Vector3(.33,.084,.506),INK)
        face.append(_box(scene,post+Vector3(.0,.105,.0),Vector3(.277,.149,.413),PINK,true))

func _view(t,menu,zoom,focus,shake):
    var ease=smoothstep(0.,1.,menu)
    var target=Vector3(0,0.18,-0.12).lerp(Vector3(-3.3,0.0,0.6),ease)
    target=target.lerp(pos(focus,0.59),zoom)
    target+=Vector3(sin(t*104)*shake,cos(t*91)*shake,0)
    # Look over the roof during a close-up in the west lane. The
    # shopping cart and guard used to be hidden by the roof in profile.
    var west=(1.-smoothstep(-7.,-2.,focus.x))*smoothstep(1.,3.15,focus.y)
    cam.rotation_degrees=Vector3(-52+ease*21+(11.-16.*west)*zoom,-20*ease+zoom*(-9.+18.*west),0)
    cam.position=target+cam.basis.z*42
    cam.size=lerpf(16.55,15.0,ease)-zoom*9.48
    posters.visible=menu>0.0
    posters.position.y=-pow(1.-menu,2.)*19.0
    if posters.visible: _poster(t)
    stage.set_roof(ease)
    scene.visible=menu<0.999

func sidestep(f,a):
    var shift=_placement(f,a)
    if a.get("vault",0.)>0.:
        var height=1.87*sin(PI*a.vault)
        var offset=cam.basis.z*(-height/cam.basis.z.y)
        shift+=Vector2(offset.x,offset.z)
    return shift

func _placement(f,a):
    if a.holding>=0 and not a.fallen and not a.caught:
        var switch=f.devices[a.holding].p
        var delta=a.p-switch
        if delta.length()<.86:
            # Set the gloves beside the grip, leaving the red lever visible.
            var side=-1. if delta.x<-.09 or (absf(delta.x)<.09 and switch.x>0.) else 1.
            var desired=Vector2(.755*side,.379)
            return (desired-delta).limit_length(.81)*(1.-smoothstep(.37,.86,delta.length()))
    if level in [14,55] and a.get("helping",false) and f.items.loot.owner>=0:
        # Helpers take the keyboard edge so their masks stay clear when the
        # carrier walks straight through them. Physical positions stay unchanged.
        var carrier=f.actors[f.items.loot.owner]
        var piano=carrier.p+_piano_offset(carrier)
        var gap_to_piano=a.p.distance_to(piano)
        if gap_to_piano<1.95:
            var weight=1.-smoothstep(.53,1.95,gap_to_piano)
            var desired=Vector2(clampf(a.p.x-piano.x,-.79,.79),1.216)
            return (piano+desired-a.p).limit_length(1.34)*weight
    if a.ride or a.escaped or a.caught or a.id==f.actors.size()-1: return Vector2.ZERO
    # Leave the actual controls and tape coordinates unchanged. Spread masks
    # near the van and angle shoulders when two performers cross.
    var gap=a.p.distance_to(sim.spawn)
    if gap<1.32:
        var j=(f.actors.size()-2-a.id)%6
        var shift=[Vector2(-1.14,-0.05),Vector2(1.14,0.),Vector2(-2.26,-0.31),Vector2(2.26,-0.31),Vector2(0,-1.06),Vector2(-1.14,-1.06)]
        return shift[j]*(1.-smoothstep(0.01,1.32,gap))
    var other=f.actors.back()
    if other.escaped or other.caught:return Vector2.ZERO
    var delta=a.p-other.p
    if delta.length()<0.91:
        return Vector2(-1.0 if a.id%2==0 else 1.0,0.0)*(0.91-delta.length())*0.65
    return Vector2.ZERO

func _piano_offset(carrier):
    if level==55:
        var f=smoothstep(1.172,3.884,carrier.p.y)
        return Vector2(-1.106,.0).lerp(Vector2(.96,.76),f)
    var shift=Vector2(carrier.dir.x*1.259,carrier.dir.y*.967)
    if absf(carrier.dir.x)<.2:shift.x=1.087
    return shift

func show_frame(f,t,menu=0.0,reverse=false,zoom=0.,focus=Vector2.ZERO,cinema=false):
    _view(t,menu,zoom,focus,0.026*f.flash if not cinema else 0.0)
    if stage.tour!=null and stage.tour.has_method("live"):stage.tour.live(f)
    stage.animate(t,reverse)
    if stage.has_method("set_blackout"): stage.set_blackout(level==12 and f.locked and menu<0.1)
    if stage.has_method("set_alert"): stage.set_alert(f.alarm>=0 and menu<0.1)
    if menu>=0.999:
        stage.open_cargo(0.)
        return
    stage.scatter(f.shattered,f.tick)
    var ts=f.tick/60.0
    var points=[]
    factory.animate(f,cinema or reverse or menu>0.01)
    details.animate(f,ts,t)
    if level==1:
        door.visible=f.door<0.99
        var shake=f.tick-f.show.get("rattle",-99)
        door.position.z=-2.6+.081*sin(shake*1.55)*exp(-shake*.137) if shake>=0 and shake<24 else -2.6
        door.scale.y=maxf(0.01,1.-f.door)
        for lamp in face:lamp.material_override=_mat(MINT if f.door>=.69 else PINK,true)
    if level==6:
        _line(beam,pos(Sim.EYE+Vector2.LEFT*.54,1.454),pos(f.eye_end,1.454),0.062)
    if level==3:
        beam.visible=f.laser_on
        bounce.visible=f.laser_on
        prism.visible=f.laser_on
        spot.visible=f.laser_on
        if f.laser_on:
            spot.position=pos(f.dot,0.15)
            prism.position=Vector3(0,1.55,-2.55)
            prism.rotation.z=ts*3.1
            _line(bounce,prism.position,spot.position,.039)
    if sim.truck:
        car.position=pos(f.car.p)
        car.rotation.y=atan2(f.car.dir.x,f.car.dir.y)
    var me=f.actors.back()
    var g=f.guard
    dog.position=pos(g.p)
    cast.pose(dog,g.dir,g.step,g.pace,false,minf(g.stun/18.,1.),ts)
    var entry=clampf(menu*1.75,0.,1.)
    for a in f.actors:
        var node=burglars[a.id]
        node.visible=not a.escaped or f.tick-a.exit_tick<17
        if not node.visible:continue
        node.scale=Vector3.ONE
        node.rotation=Vector3.ZERO
        var paint=rim_mat if a.id==me.id and not cinema and menu<.01 else cast._paint
        if node.mask.material_override!=paint:
            node.mask.material_override=paint
            node.trunk.material_override=paint
        var shoulder=_placement(f,a)
        node.position=pos((a.p+shoulder).lerp(Sim.VAN,entry))
        if level==16 and f.show.has("shuttle") and a.vault<=0. and not a.ride:
            var offset=(a.p-preload("res://porter.gd").point(f.show)).abs()
            node.position.y+=.597*(1.-smoothstep(.66,1.24,offset.x))*(1.-smoothstep(.36,.81,offset.y))
        if a.escaped:
            var hop=smoothstep(0.,17.,f.tick-a.exit_tick)
            node.position=node.position.lerp(pos(Sim.VAN+Vector2.LEFT*1.03,.79),hop)
            node.position.y+=sin(PI*hop)*.365
            node.scale=Vector3.ONE*(1.-.39*hop)
        elif not a.ride:
            node.position+=pos(Acting.recoil(a,f.tick))
        var push=sin(PI*a.strike/14.0)
        var fall=clampf(minf(a.fallen/15.,(55.-a.fallen)/9.),0,1)
        if a.caught: fall=0.87
        if a.ride:
            node.position=car.position+car.basis*Vector3(0.0 if a.id==f.car.driver else 0.53,0.38,0.22)
        else:
            for p in sim.pads:
                if a.p.distance_to(p)<0.94: node.position.y=0.24
            for d in f.devices:
                if a.p.distance_to(d.p)<.88 and d.kind=="pad":node.position.y=.24
            node.position+=pos(a.dir*push*0.28)
        var direction=Vector2.RIGHT if entry>0.1 else a.dir
        if level==10 and a.hand=="loot":direction=Vector2(sin(f.items.loot.yaw),cos(f.items.loot.yaw))
        if a.hand=="laser" and f.laser_on:direction=a.p.direction_to(Vector2(0,-2.55))
        if entry<0.1 and a.id!=me.id and a.hand=="" and not a.ride and a.get("rest",0)>18:
            var face_cam=Vector2(sin(a.id*3.52)*.27,1.)
            direction=Vector2.from_angle(lerp_angle(direction.angle(),face_cam.angle(),smoothstep(18.,39.,a.rest)))
        var push_off=0.
        if a.get("brace",false):
            direction=Vector2.DOWN
            for mate in f.actors:
                if mate.get("vault",0.)>0. and mate.dir.y<=0. and a.p.distance_to(mate.p)<1.8:
                    push_off=maxf(push_off,sin(PI*minf(1.,mate.vault*1.8)))
        if a.get("helping",false) and level in [14,55] and a.p.distance_to(f.items.loot.p)<3.:
            var toward=f.items.loot.p
            if f.items.loot.owner>=0:toward+=_piano_offset(f.actors[f.items.loot.owner])
            direction=(a.p+shoulder).direction_to(toward)
        var pulling=a.holding>=0 and not a.caught and a.fallen<=0
        if pulling:direction=(a.p+shoulder).direction_to(f.devices[a.holding].p+Vector2(0,.326))
        cast.pose(node,direction,a.step+(1-entry)*3.5,a.pace+(1.25 if entry>0.1 else 0.0),a.hand!="" or push>0.3 or a.ride or pulling,fall,ts,a.rest if a.step>0. and not a.ride else 0)
        cast.shadow(node,not a.ride and not a.escaped)
        if level>=13 or level in [4,11]:cast.stunt(node,a,ts,level in [14,55] and a.hand=="loot",push_off)
        Acting.perform(node,a,f.tick,ts)
        points.append(a.p)
    for item in f.items.values():
        if item.owner<0 and not item.get("hidden",false):points.append(item.p)
    if sim.dog:points.append(f.guard.p)
    if stage.has_method("set_actors"): stage.set_actors(points)
    for k in f.items:
        var o=f.items[k]
        var n=props[k]
        n.visible=not o.get("hidden",false)
        if not n.visible:continue
        n.position=pos(o.p,o.height)
        n.rotation=Vector3(-1.36 if o.tipped else 0.0,o.yaw,0.0)
        if level==2 and k=="loot":
            var landing=f.tick-f.actors[o.owner].received if o.owner>=0 else 900
            n.scale=Vector3.ONE*(1.158+.145*Acting.hit(landing,23.))
        if level==13 and k=="loot":n.scale=Vector3.ONE*(1.23 if o.owner<0 else 1.036)
        if o.tipped: n.position.y=0.15
        if k=="screen" and o.owner==-1 and o.has("stable"):
            var settle=smoothstep(-5.,12.,float(f.tick-o.stable))
            n.rotation.x=-settle*1.43
            n.position.y=.112*settle
            if f.eye_blocked:
                n.rotation.y=-.86
                n.position.y=.34
                n.position.z=Sim.EYE.y
        if k=="cart" and level!=1 and o.src<0:n.rotation.y=-PI/2.
        if k=="laser" and f.laser_on and o.owner<0:
            n.position.y=.181
            var aim=(prism.position-n.position).normalized()
            n.rotation.y=atan2(aim.x,aim.z)
            n.rotation.x=-asin(aim.y)
            _line(beam,n.position+n.basis*Vector3(.0,.136,.523),prism.position,.039)
        if k=="socket" and f.locked:n.rotation.z=-0.55
        if o.air: n.rotation.z=o.air*0.19635
        cast.shadow(n,o.owner==-1,-o.height)
        if o.owner>=0:
            var a=f.actors[o.owner]
            n.position=burglars[o.owner].position+pos(a.dir*0.65,0.54+0.047*cos(a.step*9))
            n.position+=Acting.carry_shift(a,ts)
            n.rotation.y=atan2(a.dir.x,a.dir.y)
            if level==16 and a.get("vault",0.)>0.:
                var up=sin(PI*a.vault)
                n.rotation.z+=.23*up
                n.position.x+=.491*up
            if k=="screen":
                n.rotation.y=-.86 if f.eye_blocked else 0.
                n.position.y=0.7
                if f.eye_blocked:
                    n.position.x=o.p.x
                    n.position.z=Sim.EYE.y
            if k=="laser" and f.laser_on:
                n.position=burglars[o.owner].position+pos(a.p.direction_to(Vector2(0,-2.55))*.67,.62)
                var aim=(prism.position-n.position).normalized()
                n.rotation.y=atan2(aim.x,aim.z)
                n.rotation.x=-asin(aim.y)
                _line(beam,n.position+n.basis*Vector3(.0,.136,.523),prism.position,.039)
            if k=="loot" and level in [1,2,4,7,9,11,12,13,15,16,23,24,25,26,27,28]:n.rotation.y*=0.37
            if k=="loot" and level in [14,55]:
                var amount=clampf(a.get("lift",0.),0.,1.)
                var roll=sin(ts*11.4)
                var pitch=cos(ts*9.5)
                var shift=_piano_offset(a)
                n.position=burglars[o.owner].position+pos(shift,.292+amount*.23+.036*cos(a.step*9.))
                n.rotation=Vector3(.194*amount*pitch,.109+.117*a.dir.x+.059*roll*amount,.293*amount*roll)
        if o.owner==-3: n.position=car.position+car.basis*Vector3(0,0.5,-0.61)
        if k=="loot" and level==5 and sim.vintage and o.owner<0 and not o.air and o.src==-1:
            n.position.y=0.329+0.077*sin(t*3)
            n.rotation.y=t*0.8
        if level==6 and ((k=="loot" and o.owner==-1 and o.src<0) or (k=="copy" and o.owner==-2)):
            n.position.y=.354
            cast.shadow(n,false)
        if k=="loot" and o.owner==-1 and not o.air:
            if level==13:
                n.position.y+=.048*absf(sin(ts*19.))
                n.rotation.z=.044*sin(ts*23.)
            if level in [14,55]:
                n.rotation.y=.136
                if f.show.recovery>0:
                    var slip=sin(clampf((152.-f.show.recovery)/14.,0.,1.)*1.571)*smoothstep(1.,25.,f.show.recovery)
                    if f.show.has("righting"):
                        var straighten=smoothstep(.0,99.,f.show.recovery)
                        slip*=.25+.75*straighten
                    n.rotation.z=slip*(1.18+.084*sin(ts*24.))
                    n.position.y=.918*slip
                    cast.shadow(n,false)
            if level in [2,9]:
                n.position.y=0.038
                if f.conveyor in [1,2,-1]:
                    n.position.y+=absf(sin(ts*19.))*.096
                    n.rotation.z=sin(ts*19.)*.09
            if level==2 and f.conveyor==0 and f.show.has("tug"):
                var tug=f.tick-f.show.tug
                var tension=1.-smoothstep(0.,27.,tug)
                n.rotation.z=.219*sin(tug*.647)*tension
                n.position.y+=absf(sin(tug*.622))*.103*tension
            if level==3 and f.laser_on and f.lift<0:
                var dir=f.dot-o.p
                if dir.length()>.03:
                    n.rotation.y=atan2(dir.x,dir.y)
                    n.position.y=.118*absf(sin(ts*14.))
        if o.air or o.tipped:
            cast.shadow(n,false)
    if level==10:
        var o=f.items.loot
        if o.owner>=0:
            var a=f.actors[o.owner]
            var nose=Vector2(sin(o.yaw),cos(o.yaw))
            var clearance=clampf((a.p.x-Sim.VAN.x-.373)/maxf(.01,-nose.x),.31,.946) if absf(a.p.y-Sim.VAN.y)<1.74 and nose.x<-.01 else .946
            var q=a.p+nose*clearance
            # The cart stops at the van lip. Keep the hands on its rear
            # crossbar even if the actor has walked all the way to the sill.
            var gap=1.303 if f.show.carted else 1.023
            var actor=burglars[o.owner]
            actor.position.x=q.x-nose.x*gap
            actor.position.z=q.y-nose.y*gap
            if f.show.carted:
                props.cart.visible=true
                props.cart.position=pos(q)
                props.cart.rotation.y=o.yaw+PI*.5
            props.loot.position=pos(q,.493 if f.show.carted else .189)
            props.loot.rotation.y=o.yaw
        elif o.owner==-1:
            if not f.show.carted:
                props.loot.position.y=.192
                props.loot.rotation.z=sin(ts*63.)*.045*f.show.strain
            elif f.show.carted_tick>=0:
                props.loot.position.y=.491+.23*Acting.hit(f.tick-f.show.carted_tick,13.)
            if f.items.cart.src<0:props.cart.rotation.y=0.
    if life!=null:life.refresh(f,ts)
    if (level>=23 and level<=28) or level in [51,52,54]:river_life.carry(f,burglars,props)
    if level>=29 and level<=34:
        tide_life.carry(f,burglars,props)
        if sim.truck:tide_life.duckboat(car,f.car.dist)
    if level>=41 and level<=48:fair_life.carry(f,burglars,props)
    if level>=35 and level<=40:gale_life.carry(f,burglars,props)
    if feature!=null:feature.refresh(f,ts)
    party.position=props.loot.position+Vector3.UP*2.35
    party.light_energy=.43 if f.won or cinema else .38
    party.omni_range=4.4 if f.won else 3.0
    if level==47:party.light_energy=.094
    var cargo=f.car.p if sim.truck and f.items.loot.owner==-3 else f.items.loot.p
    var unloading=cargo.distance_to(Sim.VAN)
    var aperture=0.
    for a in f.actors:
        if a.caught or a.escaped and f.tick-a.exit_tick>=17:continue
        var radius=Sim.DOCK if a.ride else Sim.HANDOFF
        var dst=(f.car.p if a.ride else a.p)-Sim.VAN
        var extra=maxf(dst.length()-radius,maxf(absf(dst.y)-.92,-dst.x))
        var gap=1.-smoothstep(0.,.79,extra)
        if extra>0.:gap*=.684
        aperture=maxf(aperture,gap)
    stage.open_cargo(aperture)
    footplate.refresh(f)
    van_light.light_energy=.57+1.92*(1.-smoothstep(.96,2.68,unloading)) if not f.won else .81
    var ready=f.receiving
    if not ready:van_light.light_energy=.32
    else:van_light.light_energy=2.13+.32*cos(ts*14.6)
    van_light.light_color=MINT if ready else Color("ffcb82")
    sparks.animate(sim,f,t,cinema or reverse or menu>.01)
    _confetti(f)

func _confetti(f):
    var count=0
    for e in sim.events:
        if e.t>f.tick or f.tick-e.t>235 or not e.tag in ["smash","crash"]: continue
        var time=(f.tick-e.t)/60.0
        var knocked=e.text=="货架"
        var masonry=sim.truck and e.tag=="smash" and not knocked and f.gates.any(func(g):return g.kind=="brick" and g.rect.has_point(e.p))
        for i in (28 if knocked else (19 if masonry else 12)):
            var kind="brick" if masonry else ("can" if level==1 else "fragment")
            while count<shards.size() and shards[count].get_meta("kind")!=kind:
                shards[count].free()
                shards.remove_at(count)
            if count>=shards.size():
                var piece
                if kind=="can":
                    piece=cast.prop(["can","can2","can3"][count%3])
                    scene.add_child(piece)
                elif masonry:
                    var clay=[Color("d88150"),Color("bd6841"),Color("ea996e")]
                    piece=_box(scene,Vector3.ZERO,Vector3(.36,.177,.215),clay[count%3])
                else:
                    var colors=[Color("abcdff"),SUN,Color("f8ebde"),Color("d57a35")]
                    piece=_box(scene,Vector3.ZERO,Vector3(.141,.052,.219),colors[count%4])
                piece.set_meta("kind",kind)
                shards.append(piece)
            var chip=shards[count]
            chip.visible=true
            var v=Vector2.from_angle(i*2.4)*(1.5+fmod(1.38*i,4.1))
            var height=1.46 if knocked else (1.08 if masonry else .54)
            var impact=0.49+0.04*(i%5)
            var y=height+time*(9.8*impact-height/impact)-9.8*time*time
            if time>impact:
                y=absf(sin((time-impact)*10.4))*0.94*exp(-(time-impact)*3.05)
            var p=e.p+v*(1.-exp(-time*1.47))
            if i==0 and knocked:
                p=e.p.lerp(f.guard.p,1.-exp(-0.81*time))
            chip.position=pos(p,y+0.114)
            chip.rotation=Vector3(lerpf(2.17*i+time*4.,PI/2,smoothstep(0.6,1.56,time)),time+i,cos(i)*6.*(1.-exp(-time*1.6)))
            if time>3.: chip.scale=Vector3.ONE*maxf(0.01,1.-time+3.)
            else: chip.scale=Vector3.ONE
            count+=1
    for i in range(count,shards.size()): shards[i].visible=false


