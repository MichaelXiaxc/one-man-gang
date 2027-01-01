extends "res://festival.gd"
const Press=preload("res://album.gd")
const Print=preload("res://broadside.gd")
var stroke
var loom
var catches=[]
var covers
var bun
var gantry
var rail
var arms=[]
var poles=[]
var draw
var pad
var spokes=[]
var curls=[]
var spatter=[]
const REDWOOD=Color("923937")
const COPPER=Color("dc8241")
func build(k,_s):
    init(k)
    var m=Clay.new()
    _frame(m)
    k._batch(k,m)
    stroke=ShaderMaterial.new()
    stroke.shader=preload("res://rubbed.gdshader")
    var painting=Print.new()
    covers=k._batch(k,painting.design())
    covers.material_override=stroke
    loom=k._node(k)
    var spool=Clay.new()
    var front=Vector3.BACK
    var rear=Vector3.FORWARD
    spool.rod(rear*2.121,front*2.121,.109,COCOA)
    spool.rod(rear*1.806,front*1.806,.19,MILK,-1.,18)
    for j in [-1.,1.]:
        var q=front*j
        spool.rod(q*1.819,q*1.912,.252,RED)
        spool.rod(q*1.912,q*2.019,.224,GOLD)
        spool.rod(q*2.082,q*2.235,.106,TEAL)
    spool.rod(Vector3(-.47,.0,2.235),Vector3(.47,.0,2.235),.083,TEAL)
    for i in [-1.,1.]:
        spool.rod(Vector3(.352*i,0,2.235),Vector3(.493*i,0,2.235),.103,GOLD)
    k._batch(loom,spool)
    gantry=k._node(k)
    var frame=Clay.new()
    bar(frame,Vector3(0.,.0,2.106),Vector3(.041,.0,-2.216),.076,COCOA)
    for side in [-1.,1.]:
        var d=front*side
        frame.rod(d*1.716,d*1.872,.401,INK)
        frame.rod(d*1.872,d*1.973,.368,GOLD)
        frame.rod(d*1.973,d*2.023,.255,RED)
        frame.rod(d*2.023,d*2.109,.113,COCOA)
        for i in 4:
            var v=Vector3(cos(i*1.57),sin(i*1.57),0)
            frame.rod(d*1.959+v*.293,d*1.996+v*.293,.035,INK)
    frame.rod(Vector3(-.395,0,-2.269),Vector3(.395,0,-2.269),.089,RED)
    k._batch(gantry,frame)
    for j in 2:
        arms.append(kit._box(k,Vector3.ZERO,Vector3.ONE,STEEL))
    draw=k._node(k,Vector3(Press.LIMIT,1.006,Press.mid(Press.LIMIT)))
    m=Clay.new()
    m.box(Vector3(.261,.0,0),Vector3(.24,.782,3.81),REDWOOD,.086)
    for j in 7:
        m.box(Vector3(.119,.0,(j-3)*.518),Vector3(.092,.711,.409),RED if j%2 else GOLD,.039)
    k._batch(draw,m)
    for side in [-1.,1.]:
        var p=Vector3(7.764,.797,Press.mid(7.764)+side*2.064)
        var key=kit._node(k,p)
        m=Clay.new()
        m.rod(Vector3(.0,.0,-.078),Vector3(.0,.0,.078),.114,INK)
        m.rod(Vector3(.0,.0,.0),Vector3(-.125,.432,.0),.091,TEAL)
        bar(m,Vector3(-.125,.432,.0),Vector3(-.342,.438,.0),.081,GOLD)
        bar(m,Vector3(-.342,.432,.0),Vector3(-.362,.229,.0),.078,GOLD)
        k._batch(key,m)
        catches.append(key)
    for i in 7:spokes.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD))
    for i in 19:spatter.append(k._box(k,Vector3.ZERO,Vector3.ONE,[RED,GOLD,TEAL][i%3]))
    for j in 3:
        var n=view.cast.prop("woodprint")
        k.add_child(n)
        view.cast.shadow(n,false)
        n.position=Vector3(.994+j*2.363,.116+j*.042,4.952-j*.439)
        n.rotation.y=-.245+.317*j
        n.scale=Vector3(1.96,1.1,1.872)
        performer.woodprint(n,[.253,.49,.819][j],1.)
        curls.append(n)

func _frame(m):
    var axis=Vector3(.0,.0,.0)
    var angle=atan(.153)
    for j in 7:
        var x=(j-3)*2.193
        for sign_z in [-1.,1.]:
            var p=Vector3(x,0,Press.mid(x)+1.786*sign_z)
            foot(m,p+Vector3.UP*.062,.536,.424,WOOD)
            m.rod(p+Vector3.UP*.142,p+Vector3.UP*.548,.153,REDWOOD)
    for h in [.32,.547,.616]:
        var w=16./41.
        var col=REDWOOD if h<.4 else COPPER if h<.56 else COCOA
        for j in 41:
            var x=w*(j-20)
            m.box(Vector3(x,h,Press.mid(x)),Vector3(w*1.02,.32 if h<.4 else .124,4.196 if h<.56 else 4.097),col,.032,Vector3(0,angle,0))
    for side in [-1.,1.]:
        var p=Vector3(-7.919,.662,Press.mid(-7.919)+side*1.951)
        var q=Vector3(7.919,.662,Press.mid(7.919)+side*1.951)
        bar(m,p,q,.081,GOLD)
        bar(m,p+Vector3.BACK*.147*side,q+Vector3.BACK*.147*side,.061,REDWOOD)
        for j in 25:
            var o=p.lerp(q,(j+.5)/25.)
            m.rod(o,o+Vector3.UP*.094,.046,MILK)
        var spool=Vector3(7.142*side,.691,Press.mid(7.142*side))
        m.box(spool,Vector3(.613,.101,3.604),INK,.091)
        m.box(spool+Vector3.UP*.028,Vector3(.503,.081,3.428),PLUM,.044)
    var t=view.pos(Press.TRAY)
    foot(m,t+Vector3.UP*.061,1.688,.883,TEAL)
    for x in [-1.,1.]:
        var pt=t+Vector3(x*.783,.217,.0)
        bar(m,pt+Vector3.FORWARD*.337,pt+Vector3.BACK*.337,.112,WOOD)
const PLUM=Color("a01e32")

func refresh(f,t):
    var st=f.show
    var bar_v=view.props.barrel
    var n=view.props.loot
    var x=st.spindle
    var p=st.paper
    var stage=st.job
    var mute=float(f.tick-st.dry)
    var age=f.tick-st.withdraw
    var push=f.tick-st.spring_at
    var coiled=sin(PI*clampf(push/34.,.0,1.))
    var tap=sin(PI*clampf((f.tick-st.blot)/16.,.0,1.))
    var ink=st.colour
    stroke.set_shader_parameter("inked",ink)
    stroke.set_shader_parameter("edge",p)
    stroke.set_shader_parameter("failure",1.-smoothstep(0.,27.,mute))
    stroke.set_shader_parameter("scorch",x)
    stroke.set_shader_parameter("drying",st.fade)
    stroke.set_shader_parameter("gleam",x)
    bar_v.position=Vector3(x-.096,.749+.088*tap,Press.mid(x))
    bar_v.rotation=Vector3(.0,PI*.5,.0)
    bar_v.scale=Vector3(4.148,1.596,1.546)
    performer.inkroller(bar_v,st.print_roll/1.575)
    gantry.position=Vector3(x,1.149+.088*tap,Press.mid(x))
    var up=sin(st.fade*PI)
    loom.position=Vector3(p,.913+up*.311,Press.mid(p))
    loom.scale=Vector3(1.+.56*up,1.+.616*up,1.)
    loom.visible=st.fade<.913
    draw.position.x=Press.LIMIT+coiled*.156
    var click=smoothstep(0.,7.,f.tick-st.clamp_at)-smoothstep(25.,34.,age) if st.clamped else .0
    for key in catches:key.rotation.z=-1.375+1.695*click
    for j in spokes.size():
        var a=spokes[j]
        a.position=Vector3(7.99+j*.082+.242*coiled*(1.-j/7.),.934,Press.mid(8.07))
        a.rotation=Vector3(.0,.231,.351*sin(j*2.311+push*.064)*coiled)
        a.scale=Vector3(.046,.284+.081*cos(j*1.22),.306)
    for j in 2:
        var held=st.hands_pr[j]
        var beam=arms[j]
        beam.visible=held>=0
        if held<0:continue
        var b=view.burglars[held]
        var d=1. if not j else -1.
        var h=(gantry.position-Vector3.BACK*2.21) if not j else (loom.position+Vector3.BACK*2.16)
        view._line(beam,b.position+Vector3(.0,.696,.363*d),h,.088)
        b.pivot.rotation.y=0. if not j else PI
        b.trunk.rotation.x=.147+.053*sin(f.actors[held].step*6.)
        for arm in b.arms:arm.rotation.x=-1.493 if not j else -1.252
    if f.items.loot.owner<0 and st.lifted<0:
        n.rotation.y=.153
        n.position.y+=.223
        n.scale=Vector3.ONE*1.633
    else:n.scale=Vector3.ONE*1.169
    performer.woodprint(n,1.,.254+.58*smoothstep(33.,76.,age))
    var drip=f.tick-st.paste
    for j in spatter.size():
        var b=spatter[j]
        var u=(drip-j%3)/15.
        b.visible=u>=0 and u<1. and st.job==0
        if not b.visible:continue
        b.position=bar_v.position+Vector3(-st.spin_v*.061-.509*u,.113+sin(u*PI)*.389,sin(j*.842)*1.793)
        b.rotation=Vector3(j*.45,PI*u,1.492*j)
        b.scale=Vector3(.074,.046,.112)*(1.-u)
    if age>47:tuft(view.pos(Press.TRAY,.237),age-64,1.012)
    elif age>=0:tuft(view.pos(st.print_at,.825),age)
    elif f.tick-st.clamp_at<21:tuft(catches[1].position,f.tick-st.clamp_at,.679,16.)
    else:tuft(view.pos(st.print_at,.871),f.tick-st.stamp,.538,11.)
