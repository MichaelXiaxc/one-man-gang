extends "res://boat_props.gd"
## The loose cord, lamps on the current and ripples all follow the same
## recorded state in real time, in rewind and from the projector.
const Fair=preload("res://moonfall.gd")
const Wave=preload("res://breakers.gd")
const ROSE=Color("bf1c46")
const BLOOM=Color("ff5861")
const SILK=Color("ffeabc")
const THREAD=Color("fff194")
const JADE=Color("27e3bf")
const N=18
var pieces=[]
var petals=[]
var tassels=[]
var ribbons=[]
var poles=[]
var buoys=[]
var waves
var reflection
var shine
var hiss=[]
var hail=[]

func build(k,s):
    super.build(k,s)
    var pool=PlaneMesh.new()
    pool.size=Vector2(16.47,8.85)
    pool.subdivide_width=142
    pool.subdivide_depth=86
    waves=MeshInstance3D.new()
    waves.mesh=pool
    waves.position=Vector3(-1.55,-.141,-.95)
    waves.material_override=ShaderMaterial.new()
    waves.material_override.shader=preload("res://swell.gdshader")
    waves.material_override.set_shader_parameter("lantern",true)
    waves.cast_shadow=0
    waves.extra_cull_margin=.958
    k.add_child(waves)
    for j in Fair.BUOYS.size():
        var pod=Clay.new()
        var c=ROSE if j%2 else Color("db6345")
        pod.oval(Vector3.ZERO,Vector3(.217,.101,.217),Color("087a6e"))
        for i in 6:
            var a=TAU*i/6.
            var d=Vector3(sin(a),.0,cos(a))
            pod.oval(Vector3.UP*.091+d*.128,Vector3(.067,.045,.109),c,Vector3(-.447,a,.0),.644,6)
        pod.oval(Vector3.UP*.178,Vector3(.075,.133,.075),THREAD)
        pod.rod(Vector3.UP*.225,Vector3.UP*.393,.056,WHITE,.007)
        buoys.append(k._batch(k,pod))
    var glint=Clay.new()
    for j in 7:
        var p=Vector3(.216*cos(j*2.7),0.,j*.11-.19)
        var d=Vector3.RIGHT*(.589-.069*j)
        glint.rod(p-d,p+d,.051-.004*j,GOLD if j%2 else THREAD,.031)
    reflection=k._batch(k,glint)
    shine=view._light(k,Vector3.ZERO,Color("ff971e"),1.11,2.941)
    for i in 54:pieces.append(k._box(k,Vector3.ZERO,Vector3.ONE,THREAD,true))
    var tip=Clay.new()
    tip.loop(Vector3.ZERO,.232,.056,GOLD)
    tip.loop(Vector3.ZERO,.243,.021,WHITE)
    for d in [-1.,1.]:
        var p=Vector3(.164,.0,d*.167)
        tip.rod(p,Vector3(.164,0.,d*.611),.039,GOLD)
        tip.rod(p,Vector3(.223,0.,d*.301),.081,RED)
        tip.oval(Vector3(.177,0.,d*.614),Vector3.ONE*.074,THREAD)
        tip.rod(Vector3(.172,.0,d*.617),Vector3(0.,-.097,d*.813),.053,BLOOM,.074)
    for j in 2:poles.append(k._batch(k,tip))
    for j in N:
        var panel=Clay.new()
        panel.box(Vector3.ZERO,Vector3(1.081,.052,1.038),BLOOM if j%3==0 else RED)
        for d in [-1.,1.]:
            panel.box(Vector3(0.,.0,.542*d),Vector3(1.084,.079,.109),ROSE)
            panel.box(Vector3(0.,.031,.463*d),Vector3(1.089,.034,.046),GOLD)
            if j%2==1:panel.box(Vector3(.0,.031,.397*d),Vector3(.366,.038,.048),WHITE)
        var v=(j+.5)/N*2.-1.
        if absf(v)<.46:
            for side in [-1.,1.]:
                panel.box(Vector3(.0,.044,(.307-absf(v)*.634)*side),Vector3(1.076,.031,.074),SILK)
        ribbons.append(k._batch(k,panel))
    var mist=Clay.new()
    mist.oval(Vector3.ZERO,Vector3(.076,.133,.07),SKY)
    mist.oval(Vector3(.014,.033,.014),Vector3(.077,.109,.071),FOAM)
    for j in 40:hiss.append(k._batch(k,mist))
    var flick=Clay.new()
    flick.rod(Vector3(-.213,.0,.0),Vector3.RIGHT*.067,.006,Color("ffc35a"),.043)
    flick.rod(Vector3.ZERO,Vector3.RIGHT*.152,.048,THREAD,.008)
    for j in 21:hail.append(k._batch(k,flick))

func _water(f,t):
    var rings=PackedVector4Array()
    var axes=PackedVector4Array()
    var st=f.show
    for w in st.waves:
        var r=Wave.radius(w,f.tick)
        if r>9.587:continue
        var h=(.916 if w.strength>0. else .543) if w.round else .171+.154*w.strength
        rings.append(Vector4(w.p.x,w.p.y,r,h))
        axes.append(Vector4(w.axis.x,w.axis.y,float(w.round),.0))
    var count=mini(12,rings.size())
    rings.resize(12)
    axes.resize(12)
    waves.visible=count>0
    waves.material_override.set_shader_parameter("total",count)
    waves.material_override.set_shader_parameter("rings",rings)
    waves.material_override.set_shader_parameter("vectors",axes)
    waves.material_override.set_shader_parameter("seconds",t)
    for j in buoys.size():
        var node=buoys[j]
        var b=st.buoys[j]
        node.position=view.pos(b.p+b.swing*.261,-.114+.028*sin(j+t*4.58)+b.lift)
        node.rotation=Vector3(b.swing.y+.099*sin(j+t*3.),.287*t,-b.swing.x+.117*cos(j+t*4.))
    var drum=f.items.watermelon
    var newer=drum.skipped>st.splash
    var age=f.tick-(drum.skipped if newer else st.splash)
    var pos=drum.p if newer else st.drop_from
    for j in hiss.size():
        var n=hiss[j]
        var u=(age-j%5)/23.
        n.visible=0.<=u and u<1.
        if not n.visible:continue
        var d=Vector2.from_angle(2.4*j)
        n.position=view.pos(pos+d*(.231+(.877+.342*cos(j*23.9))*u),-.061+sin(PI*u)*(.973+.498*cos(4.874*j)))
        n.rotation=Vector3(.063,d.angle(),u*2.)
        n.scale=Vector3.ONE*(1.217-u)

func _string(f,t):
    var st=f.show
    var o=f.items.loot
    var reel=f.items.reel
    view.gale_life.spool(view.props.reel,st.drawn)
    var line=st.string
    var step=0
    var shrink=.0 if st.lotus==Fair.TIED else smoothstep(0.,16.,f.tick-st.cast)
    var from=view.pos(reel.p,reel.height+.421)
    var p=from
    for i in range(1,line.size()):
        if shrink>=1.:break
        var last=i==line.size()-1
        var b=view.pos(line[i].p,o.height+.517 if last else 1.035)
        var a=p
        var n=maxi(1,ceili(a.distance_to(b)/.682))
        for j in n:
            var u=(j+1.)/n
            var q=a.lerp(b,u)
            q.y-=sin(PI*u)*(.063*sin(t*7.-4.*u)+.48)*(1.-st.stretch)
            if step>=pieces.size():break
            var part=pieces[step]
            part.visible=true
            view._line(part,p.lerp(from,shrink),q.lerp(from,shrink),.043+.033*st.stretch)
            kit._tint(part,THREAD.lerp(Color("ff6443"),st.stretch*.884),true)
            p=q
            step+=1
    for i in range(step,pieces.size()):pieces[i].visible=false

func _cloth(f,t):
    var st=f.show
    var span=st.pad[1]-st.pad[0]
    var side=span.normalized()
    var theta=-side.angle()
    var h=.079+st.raised*.711
    var heights=[h,h]
    var single=st.cords==1 and st.pairs.has(-1) and not st.net
    if single:
        var off=st.pairs.find(-1)
        heights[off]=.064
        heights[1-off]=.621+st.raised*.402
    var start=view.pos(st.pad[0]+side*.163,heights[0])
    var end=view.pos(st.pad[1]-side*.163,heights[1])
    for j in 2:
        var post=poles[j]
        post.position=view.pos(st.pad[j],heights[j])
        post.rotation=Vector3(.0,theta+j*PI,.0)
        var person=st.pairs[j]
        if person>=0:
            var body=view.burglars[person]
            body.pivot.rotation.y=atan2(side.x,side.y)+j*PI
            body.trunk.rotation.x=.071+.156*st.raised
            for arm in body.arms:arm.rotation.x=-1.257-.286*st.raised
    var p=start
    for j in N:
        var u=(j+1.)/N
        var q=start.lerp(end,u)
        var v=sin(PI*u)
        var c=st.raised
        var k=1.-c
        q.y+=v*(cos(t*6.-u*8.)*.043*c+k*.043*sin(54.71*u)-.095*c-.29*c*st.press)
        if single:
            q.y=maxf(.049,q.y-v*.382)
        elif st.cords==2:
            q.y+=sin((f.tick-st.flick)*.528-u*PI)*v*.173*exp(-.089*(f.tick-st.flick))
        var piece=ribbons[j]
        piece.position=(p+q)*.5
        piece.rotation=Vector3(.066*sin(j+t*3.)*k,theta,atan2(q.y-p.y,maxf(.002,(end-start).length()/N)))
        piece.scale=Vector3(maxf(.01,p.distance_to(q)),1.,.817+.402*c+.084*cos(t*4.+3.*j)*k)
        p=q

func refresh(f,t):
    super.refresh(f,t)
    view.tide_life.duckboat(view.car,f.car.dist)
    _water(f,t)
    _string(f,t)
    _cloth(f,t)
    var st=f.show
    var o=f.items.loot
    var lotus=view.props.loot
    var drum=f.items.watermelon
    var barrel=view.props.watermelon
    if drum.wet or drum.skate:
        barrel.rotation.x=1.108+.227*sin(t*5.) if drum.wet else drum.roll
        view.cast.shadow(barrel,not drum.wet)
    view.fair_life.moonlotus(lotus,f.tick,st.wing,st.petals)
    lotus.scale=Vector3.ONE*(1.32+.09*sin(t*4.152) if o.fixed and o.owner==-1 else 1.059)
    if o.owner==-1 and o.fixed:
        lotus.rotation.z=.192*sin(t*4.321)+st.ripples*.393
        lotus.rotation.x=.077*sin(t*7.)+st.ripples*.36
        view.cast.shadow(lotus,false)
    reflection.visible=o.owner==-1 and Fair.inside(o.p,.174)
    reflection.position=view.pos(o.p,-.094)
    reflection.rotation.y=.17*sin(t*2.)
    reflection.scale=Vector3(1.141+.119*sin(t*5.),1.,.919+.133*cos(t*5.6))
    shine.position=lotus.position+Vector3.UP*.567
    shine.light_energy=1.468+.373*sin(t*4.221)+st.ripples*2.386
    for i in hail.size():
        var ray=hail[i]
        var u=fposmod(i*.271+t*1.651,1.)
        ray.visible=st.lotus==Fair.FLIGHT or st.lotus==Fair.SURF
        if ray.visible:
            var d=Vector3(-o.vel.x,.49*cos(i*6.1),-o.vel.y).normalized()
            var p=shine.position+d*(.311+2.066*u)+Vector3(sin(i*8.),cos(i*1.214),sin(i*4.))*(.341+.381*u)
            ray.position=p
            ray.rotation.y=-atan2(-d.z,-d.x)
            ray.scale=Vector3.ONE*(1.4-u)
