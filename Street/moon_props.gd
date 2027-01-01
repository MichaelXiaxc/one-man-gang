extends "res://boat_props.gd"
const Harbour=preload("res://breakers.gd")
const INDIGO=Color("302468")
const VIOLET=Color("795799")
const LEMON=Color("ffeb75")
const CREAM=Color("fffacc")
var ocean
var buoys=[]
var spray=[]
var sheen=[]
var star
var reeds=[]
var shine

func build(k,original):
    super.build(k,original)
    var plane=PlaneMesh.new()
    plane.size=Vector2(20.1,9.94)
    plane.subdivide_width=177
    plane.subdivide_depth=96
    ocean=MeshInstance3D.new()
    ocean.mesh=plane
    ocean.position=Vector3(0.,-.133,-.5)
    ocean.material_override=ShaderMaterial.new()
    ocean.material_override.shader=preload("res://swell.gdshader")
    ocean.cast_shadow=0
    ocean.extra_cull_margin=1.25
    k.add_child(ocean)
    var dock=Clay.new()
    for e in 6:
        var begin=Harbour.SHORE[e]
        var end=Harbour.SHORE[(e+1)%6]
        var count=roundi(begin.distance_to(end)/.47)
        var vec=(end-begin)/count
        var arm=view.pos(vec*.492)
        var n=view.pos(Harbour.normal(e))
        for j in count:
            var p=begin+vec*(j+.5)
            var low=Harbour.low(p)
            var q=view.pos(p,.241 if not low else -.053)
            var mast=q-n*.105
            var cap=GOLD if low else INDIGO
            if low:
                dock.rod(q+arm-n*.138,q-arm-n*.138,.125,GOLD)
                for side in [-.54,.54]:
                    var pilot=q+arm*side
                    dock.rod(pilot+n*.443,pilot-n*.495,.079,WHITE)
                    dock.rod(pilot-n*.382,pilot-n*.531,.083,LEMON)
                    dock.rod(pilot+n*.444,pilot+n*.718-Vector3.UP*.27,.061,GOLD)
            else:
                dock.rod(mast-arm,mast+arm,.118,cap)
                dock.rod(mast-arm-Vector3.UP*.151,mast+arm-Vector3.UP*.151,.151,INDIGO)
                dock.rod(mast-arm+Vector3.UP*.119,mast+arm+Vector3.UP*.119,.042,GOLD)
                if j%4==0:
                    dock.rod(mast-Vector3.UP*.36,mast+Vector3.UP*.19,.097,VIOLET)
                    dock.rod(mast+Vector3.UP*.165,mast+Vector3.UP*.217,.103,CREAM)
            var next=Harbour.low(p+vec)
            if low!=next:
                var post=q+arm
                post.y=-.154
                dock.rod(post,post+Vector3.UP*.704,.136,INDIGO)
                dock.rod(post+Vector3.UP*.416,post+Vector3.UP*.733,.146,GOLD)
                dock.oval(post+Vector3.UP*.791,Vector3(.158,.16,.159),CREAM)
    k._batch(k,dock)
    for i in Harbour.BUOYS.size():
        var m=Clay.new()
        m.loft(Vector3.ZERO,[[-.133,.091,.091],[.018,.142,.142],[.106,.143,.143],[.167,.074,.074]],RED if i%2 else GOLD,Vector3.ZERO,.995,8)
        m.loop(Vector3.UP*.077,.136,.021,WHITE)
        m.rod(Vector3.UP*.106,Vector3.UP*.325,.03,INDIGO)
        m.oval(Vector3.UP*.337,Vector3.ONE*.068,WHITE)
        m.rod(Vector3.UP*.325,Vector3.UP*.462,.031,CREAM,.003)
        buoys.append(k._batch(k,m))
    var splat=Clay.new()
    splat.oval(Vector3.ZERO,Vector3(.072,.127,.074),SKY,Vector3(.121,-.609,.62),.845,6)
    splat.oval(Vector3(-.021,.031,.017),Vector3(.077,.093,.078),FOAM,Vector3(.121,-.609,.62),.845,6)
    for j in 73:spray.append(k._batch(k,splat))
    for j in 11:sheen.append(k._box(k,Vector3.ZERO,Vector3.ONE,LEMON,true))
    shine=view._light(k,Vector3.ZERO,GOLD,.53,2.336)
    var glint=Clay.new()
    for j in 5:
        var p=Vector3(.167*sin(j*4.12),.0,(j-2)*.144)
        var d=Vector3.RIGHT*(.616-j*.073)
        glint.rod(p-d,p+d,.035-j*.004,Color("f8bf62"),.041-j*.006)
    star=k._batch(k,glint)
    for j in 12:
        var piece=k._box(k,Vector3.ZERO,Vector3.ONE,WHITE,true)
        reeds.append(piece)

func _water(f,t):
    var rings=PackedVector4Array()
    var axes=PackedVector4Array()
    var st=f.show
    for w in st.waves:
        var r=Harbour.radius(w,f.tick)
        if r>9.592:continue
        var h=(.927 if w.round else .162+.161*w.strength)
        rings.append(Vector4(w.p.x,w.p.y,r,h))
        axes.append(Vector4(w.axis.x,w.axis.y,float(w.round),.0))
    var count=mini(12,rings.size())
    rings.resize(12)
    axes.resize(12)
    ocean.material_override.set_shader_parameter("total",count)
    ocean.material_override.set_shader_parameter("rings",rings)
    ocean.material_override.set_shader_parameter("vectors",axes)
    ocean.material_override.set_shader_parameter("seconds",t)
    for j in buoys.size():
        var b=st.buoys[j]
        var lean=b.v.limit_length(.94)
        var item=buoys[j]
        var dt=f.tick-b.time
        var sway=.061*sin(j+t*5.41)+sin(.293*dt)*exp(-dt*.082)*.421
        item.position=view.pos(b.p+lean*.161,-.137+.062*cos(t*3.411+j)+b.u*.872)
        item.rotation=Vector3(lean.y+sway,.12*t,-lean.x+.51*sway)
    for j in reeds.size():
        var n=reeds[j]
        var row=st.waves.size()-1-int(j/2.)
        n.visible=row>=0
        if not n.visible:continue
        var w=st.waves[row]
        var r=Harbour.radius(w,f.tick)
        var side=w.axis.orthogonal()*(1 if j%2 else -1)
        var center=w.p+side*(r+.12)
        n.visible=not w.round and Harbour.within(center,.116) and r>1. and r<4.8
        if not n.visible:continue
        var lift=Harbour.height(w,r,side)*(.162+.161*w.strength)
        n.position=view.pos(center,-.107+.37*lift)
        n.rotation.y=-w.axis.angle()
        n.rotation.z=.143
        n.scale=Vector3(.148,.041,.056)*lift

func refresh(f,t):
    super.refresh(f,t)
    _water(f,t)
    var tick=f.tick
    var st=f.show
    var o=f.items.loot
    var orb=view.props.loot
    if o.fixed:
        orb.rotation=st.spin
        orb.scale=Vector3.ONE*(1.22+.018*sin(t*5.333))
        var pivot=preload("res://cast_tide.gd").MOON_CENTER
        orb.position+=pivot*1.22-orb.basis*pivot
        orb.position.y+=.059
        view.cast.shadow(orb,false)
    else:
        view.cast.shadow(orb,true)
        orb.scale=Vector3.ONE*(1.16 if o.air else 1.)
    star.visible=o.fixed
    star.position=view.pos(o.p+Vector2(.609,.695),-.103)
    star.rotation.y=.132*sin(t)
    star.scale=Vector3(.97+.21*sin(t*5.471),.79,.689+.067*cos(t*7.))
    shine.position=view.pos(o.p,.711) if o.fixed else orb.position+Vector3.UP*.917
    shine.light_energy=.617+.613*st.tide
    shine.light_color=LEMON
    for j in Harbour.BARRELS.size():
        var key=Harbour.BARRELS[j]
        var b=f.items[key]
        var cask=view.props[key]
        if b.wet:
            cask.rotation.x=1.41+.186*sin(4.329*t+j)+.861*exp(-(tick-b.floated)*.112)
            cask.rotation.z=.132*cos(3.18*t-j)
            cask.rotation.y+=.347*sin(1.13*t+j)
            cask.position+=Vector3.UP*.319-cask.basis*Vector3.UP*.464
            view.cast.shadow(cask,false)
        elif b.skating:
            cask.rotation.x=b.roll
            cask.position+=Vector3.UP*.46-cask.basis*Vector3.UP*.46
        else:view.cast.shadow(cask,true)
    for i in spray.size():
        var j=i%18
        var event=int(i/18.)
        var age=tick-maxi(st.shoved,maxi(st.bash,st.release))
        var at=st.splash_p if st.bash>st.shoved else o.p
        if st.release>maxi(st.shoved,st.bash):at=st.orb
        if event<3:
            var barrel=f.items[Harbour.BARRELS[event]]
            at=barrel.p
            age=tick-barrel.floated if barrel.wet else -100
        var p=spray[i]
        var u=(age-j%6)/32.
        p.visible=u>=0. and u<1.
        if not p.visible:continue
        var d=Vector2.from_angle(2.392*j)
        p.position=view.pos(at+d*(.316+u*(.84+(j%3)*.172)),.053+sin(u*PI)*(.339+.221*(j%5)))
        p.rotation=Vector3(-1.+u*4.,j,u*sin(4.576*j))
        p.scale=Vector3.ONE*(1.-u*u)*(.768 if event>=3 else 1.182)
    for j in sheen.size():
        var v=(tick-st.release-j%4)/33.
        var beam=sheen[j]
        beam.visible=v>=0. and v<1.
        if not beam.visible:continue
        var u=TAU*j/11.
        var n=Vector3(cos(u),sin(u)*.93,sin(u)*.32)
        var p=view.pos(st.orb,.632)+n*(.281+v*.887)
        view._line(beam,p,p+n*.424*(1.-v),.076*(1.-v))
