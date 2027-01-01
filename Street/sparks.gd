extends MeshInstance3D
## Hand-cut ink shapes, built in one translucent pass. An impact is authored
## in the object's plane, never a permanent marker on the playing surface.
const MILK=Color("fffae3")
const CORN=Color("ffca28")
const FOAM=Color("83eeff")
const CANDY=Color("ff486a")
const GREEN=Color("76ffbd")
var ink=ImmediateMesh.new()
var view
var begun=false
var right=Vector3.RIGHT
var up=Vector3.UP
var gaze=Vector3.BACK

func setup(owner_view):
    view=owner_view
    mesh=ink
    cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var m=StandardMaterial3D.new()
    m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    m.cull_mode=BaseMaterial3D.CULL_DISABLED
    m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    m.vertex_color_use_as_albedo=true
    m.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
    m.render_priority=4
    material_override=m

func _tri(a:Vector3,b:Vector3,c:Vector3,color:Color):
    if not begun:
        ink.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
        begun=true
    ink.surface_set_color(color)
    ink.surface_add_vertex(a)
    ink.surface_add_vertex(b)
    ink.surface_add_vertex(c)

func _blade(a:Vector3,b:Vector3,w:float,color:Color):
    var perp=(b-a).cross(gaze).normalized()*w
    var joint=a.lerp(b,.23)
    _tri(a,joint+perp,joint-perp,color)
    _tri(joint-perp,joint+perp,b,color)

func _glint(at:Vector3,r:float,color:Color,slant:float=0.):
    var v=(up+slant*right)*r
    var h=(right-slant*up)*(r*.74)
    _tri(at-h*.33,at+v,at+h*.33,color)
    _tri(at-h*.33,at-v,at+h*.33,color)
    _tri(at-v*.21,at+h,at+v*.21,color)
    _tri(at-v*.21,at-h,at+v*.21,color)

func _pop(at:Vector3,u:float,n:int,tint:Color,k:float):
    if u>=1. or u<0.:return
    var fade=1.-u
    for j in n:
        var phi=j*TAU/n+.42
        var unit=right*cos(phi)+up*sin(phi)
        var edge=at+unit*(.26+.36*sqrt(u))*k
        _blade(edge,edge+unit*(.27+.1*(j%2))*k*sqrt(fade),(.044+.025*(j%2))*fade*k,MILK if j%3==0 else tint)

func _flight(o):
    if o.air<=0 or o.vel.length()<1.:return
    var p=view.pos(o.p,o.height+.29)
    var age=32-o.air
    var span=clampf(age*.18,0.,1.)*minf(1.,o.air*.26)
    var arc=Vector3(o.vel.x,-1.36+8.25*cos(PI*age/32.),o.vel.y)
    var normal=arc.cross(gaze).normalized()
    for j in [-1.,1.]:
        var p0=p+normal*.205*j
        _blade(p0-arc*.036,p0-arc*(.139+.024*j)*span,.054*span,Color("fff4caaa"))
        _blade(p0+normal*.079*j-arc*.054,p0+normal*.079*j-arc*.101*span,.019*span,CORN)

func _slipstream(o,tick):
    var velocity=o.vel
    if velocity.length()<2.6:return
    var unit=view.pos(velocity.normalized())
    var normal=Vector3(unit.z,0,-unit.x)
    var base=view.pos(o.p,.23)
    for side in [-1.,1.]:
        for j in 3:
            var u=fposmod(tick*.105+.34*j+.048*side,1.)
            var v=base+normal*side*(.36+.29*u)+Vector3.UP*(.12*sin(u*PI))
            var a=v-unit*(.34+.5*u)
            _blade(a,a-unit*(.086+.65*u),.036*(1.-u),MILK)

func _wave(s,f,t:float):
    if s.level!=2 and s.level!=9:return
    var loot=f.items.loot
    if f.conveyor in [1,2,-1] and not loot.get("hidden",false):
        var dir=Vector2.LEFT if f.conveyor==1 else (Vector2.DOWN if f.conveyor==2 else Vector2.RIGHT)
        var axis=view.pos(dir)
        var normal=Vector3(axis.z,0,-axis.x)
        for j in 10:
            var u=fposmod(f.tick*.09+.185*j,1.)
            var shift=normal*(.24+.58*u)*(-1 if j%2 else 1)
            var a=view.pos(loot.p,.11+sin(u*PI)*(.08+.063*(j%3)))+shift-axis*(.12+1.04*u)
            _blade(a,a-axis*.261,.053*(1.-u),FOAM if s.level==2 else CORN)
    if s.level==2 and f.conveyor==0:
        # Tiny flecks of ice take the same trip as the next fish. A fan in
        # the crate blows them off the open end of the packing line.
        for j in 9:
            var u=fposmod((t*60. if f.tick==0 else f.tick)/128.+.031*j+.23,1.)
            var end=maxf(0.,u-.91)*11.
            var base=Vector3(7.59-17.26*u,.094+.43*sin(end*PI),-4.5+.39*sin(j*2.3)+end*end*.47)
            var scale=(.036+.014*(j%3))*(1.-end)
            _blade(base,base+Vector3(.225,scale,0.),scale,FOAM if j%2 else MILK)

func _receipt(f):
    if f.alarm<0:return
    var roll=f.items.loot
    for i in 12:
        var u=(f.tick-f.alarm-i*4.)/73.
        if u<0. or u>=1.:continue
        var a=view.pos(roll.p,1.12) if roll.owner<0 else view.burglars[roll.owner].position+Vector3(0,1.21,0)
        a+=Vector3((1.12+sin(i*34.)*.49)*sin(u*PI)*(-1. if i%2 else 1.),sin(PI*u)*1.57-.84*u,-1.04*u-.37)
        var w=right*(.074+.044*sin(u*11.+i))
        var h=(up+right*.28)*(.196*cos(u*13.+i*.35))
        _tri(a-w-h,a+w-h,a+w+h,MILK)
        _tri(a-w-h,a-w+h,a+w+h,MILK)
        _blade(a+w*.74+h*.55+gaze*.007,a-w*.86+h*.55+gaze*.007,.018,CANDY)

func animate(s,f,t:float,hide:bool):
    ink.clear_surfaces()
    begun=false
    right=view.cam.global_basis.x
    up=view.cam.global_basis.y
    gaze=view.cam.global_basis.z
    var tick=f.tick
    _wave(s,f,t)
    if s.level==1:_receipt(f)
    for o in f.items.values():
        if o.air>0:_flight(o)
    if not f.items.cart.get("hidden",false):_slipstream(f.items.cart,tick)
    for j in range(s.events.size()-1,-1,-1):
        var e=s.events[j]
        var age=tick-e.t-1
        if age<0:continue
        if age>62:break
        var point=view.pos(e.p,.87)+gaze*.39
        match e.tag:
            "pass":
                _pop(point,age/19.,8,GREEN,1.34)
                if age<23:_glint(point+right*.844+up*(.44+age*.021),.29*sin(PI*age/23.),MILK,.21)
            "smash","crash","caught","denied":
                _pop(point,age/15.,7,CANDY,1.37)
            "cart","bump","boost":
                _pop(point,age/10.,5,CORN,.84)
            "take","exit","switch","save","door","power":
                if age<22:
                    var signum=-1. if e.tag=="exit" else 1.
                    _glint(point+right*(.38*signum)+up*(.38+age*.021),.227*sin(PI*age/22.),CORN if e.tag in ["take","power"] else MILK,.23)
            "diverge":
                if age<25:
                    for k in 3:
                        var v=point+up*1.04+right*(.55+.11*k)
                        _blade(v,v+up*.23+right*.12,.044*(1.-age/25.),CANDY)
            "bell":
                if age<17:_pop(point+up*.32,age/17.,5,CORN,.89)
    if not hide and not f.won and f.items.loot.owner==-1 and not f.items.loot.air and not f.items.loot.get("hidden",false) and s.level not in [3,13]:
        # A brief specular glint lives on the object itself.
        var phase=fposmod(t+.31,3.85)
        if phase<.48:
            var center=view.props.loot.position+Vector3(.29,.86,.1)+gaze*.385
            _glint(center,sin(PI*phase/.48)*.186,MILK,sin(phase*3.)*.23)
    if begun:ink.surface_end()
