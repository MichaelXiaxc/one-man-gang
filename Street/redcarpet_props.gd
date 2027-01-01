extends "res://photo_props.gd"
const Set=preload("res://redcarpet.gd")
const Spot=preload("res://spotlight.gd")
const COPPER=Color("c47132")
const FOIL=Color("ffdd73")
const RUST=Color("c43729")
const IRON=Color("284569")
const DAWN=Color("ffd685")
const HOLDER=Vector3(-6.86,2.82,-6.831)
var unit=Spot.new()
var head
var bulb
var lamp
var brass
var pendulum
var gleam
var bash=[]
var ribbons=[]
var paper
var sweep
var gloss
var sheet
var blanks=[]
var press
var spark=[]
func build(k,s):
    super.build(k,s)
    unit.factory=k
    unit.view=view
    unit._beam()
    unit.pool.scale=Vector3.ONE*1.114
    head=k._node(k,HOLDER)
    var m=Clay.new()
    var nozzle=Clay.new()
    var p=HOLDER
    m.rod(p-Vector3.UP*1.033,p-Vector3.UP*.316,.087,IRON)
    for side in [-1.,1.]:
        var a=p+Vector3.RIGHT*side*.51
        m.rod(a,p-Vector3.UP*.476,.089,COPPER)
        m.rod(a-Vector3.RIGHT*.082,a+Vector3.RIGHT*.082,.177,IRON)
    nozzle.rod(Vector3(.0,.0,-.436),Vector3(.0,.0,.361),.411,IRON,.492,20)
    for j in 5:
        var a=Vector3(.0,.0,-.432+j*.163)
        nozzle.rod(a,a+Vector3.BACK*.054,.456+.015*j,BLOOD if j%2 else COPPER,-1.,21)
    nozzle.rod(Vector3(.0,.0,.296),Vector3(.0,.0,.692),.394,INK,.591,22)
    nozzle.loop(Vector3(.0,.0,.658),.585,.048,FOIL,Vector3(PI*.5,.0,.0),22)
    k._batch(head,nozzle)
    bulb=k._cyl(head,Vector3(.0,.0,.691),.494,.067,FOIL,true)
    bulb.rotation.x=PI*.5
    lamp=view._light(k,Vector3.ZERO,DAWN,1.7,4.218)
    var pad=view.pos(Set.GONG)
    var gong=Clay.new()
    for signum in [-1.,1.]:
        var a=pad+Vector3(.924*signum,.0,.0)
        m.rod(a-Vector3.BACK*.291,a+Vector3.BACK*.291,.089,BROWN)
        m.rod(a,a+Vector3.UP*1.85,.097,RED)
        m.rod(a+Vector3.UP*1.284,a+Vector3.UP*1.492,.107,FOIL)
        m.oval(a+Vector3.UP*1.859,Vector3.ONE*.152,FOIL)
        var post=pad+Vector3(.311*signum,1.712,.0)
        m.rod(post,post-Vector3.UP*.343,.046,BLOOD)
    m.rod(pad+Vector3(-1.123,1.712,.0),pad+Vector3(1.123,1.712,.0),.073,BROWN)
    gong.rod(Vector3(.0,-.817,-.075),Vector3(.0,-.817,.079),.684,COPPER,.732,29)
    for i in 3:
        var q=Vector3(.0,-.816,.067+i*.018)
        gong.loop(q,.628-.154*i,.056,[FOIL,BROWN,CANARY][i],Vector3(PI*.5,.0,.0),30)
    gong.oval(Vector3(.0,-.817,.1),Vector3(.327,.327,.244),CANARY)
    gong.oval(Vector3(.0,-.816,.315),Vector3(.166,.166,.069),BLOOD)
    brass=k._batch(k,gong)
    brass.position=pad+Vector3.UP*1.707
    gleam=view._light(k,pad+Vector3.UP*1.064,FOIL,.0,2.417)
    for i in 13:bash.append(k._box(k,Vector3.ZERO,Vector3.ONE,CANARY if i%2 else PAPER,true))
    for i in 12:ribbons.append(k._box(k,Vector3.ZERO,Vector3.ONE,PAPER if i%2 else CANARY,true))
    var res=k._node(view.props.loot)
    res.position=Vector3(.0,.256,.047)
    res.rotation.x=.374
    paper=k._box(res,Vector3(.0,.043,.0),Vector3(.921,.016,.566),PAPER,true)
    sweep=k._box(res,Vector3(.0,.061,.0),Vector3(.04,.019,.578),RED,true)
    gloss=view._light(k,Vector3.ZERO,PAPER,.0,2.651)
    press=k._box(trash,Vector3(.0,.071,.0),Vector3(.929,.028,.515),PAPER,true)
    var leaf=Clay.new()
    leaf.box(Vector3.ZERO,Vector3(.69,.033,.534),BLOOD,.007)
    leaf.box(Vector3.UP*.026,Vector3(.611,.029,.46),PAPER,.008)
    for i in 3:blanks.append(k._batch(k,leaf))
    k._batch(k,m)

func refresh(f,t):
    super.refresh(f,t)
    var st=f.show
    var aim=view.pos(st.pool,.092)
    head.look_at(aim,Vector3.UP,true)
    var nose=head.to_global(Vector3(0.,.0,.693))
    var peril=st.bleach if st.cleared and not st.done else .0
    var shade=Set.HOOD.has_point(st.pool)
    var color=DAWN.lerp(Color("ff6145"),minf(1.,peril*1.49))
    if shade:color=color.lerp(IRON,.832)
    kit._tint(bulb,color,true)
    unit.pool.position=aim
    unit.foot.set_shader_parameter("gel",color)
    unit.foot.set_shader_parameter("iris",t*.38)
    unit.foot.set_shader_parameter("glare",st.wave*.24)
    unit.smoke.set_shader_parameter("tint",color)
    unit.smoke.set_shader_parameter("wind",t*1.743)
    unit._cast(nose,aim+Vector3.UP*1.509 if shade else aim)
    lamp.position=aim+Vector3.UP*1.837
    lamp.light_color=color
    lamp.light_energy=.573 if shade else 1.349+st.highlight*.764
    var noise=f.tick-st.bell
    brass.rotation.x=.533*sin(noise*.37)*st.wave
    brass.rotation.z=.156*sin(noise*.21)*st.wave
    gleam.light_energy=1.71*st.wave
    for i in bash.size():
        var n=bash[i]
        var u=(noise-i%3)/24.
        n.visible=u>=0. and u<1.
        if n.visible:
            var a=TAU*i/bash.size()
            var d=Vector3(cos(a),.717*sin(a),.787*sin(a))
            var p=gleam.position+d*(.776+.93*u)
            view._line(n,p,p+d*(.486-.412*u),.077*(1.-u))
    for i in ribbons.size():
        var n=ribbons[i]
        var v=i%6
        var u=fposmod(t*2.97+float(v)/6.,1.)
        n.visible=f.items.cart.vel.length()>2.2
        if n.visible:
            var d=Vector2.from_angle(sin(t*9.+v)*.11+.227*(1. if i<6 else -1.)*PI)
            var p=view.pos(f.items.cart.p+d*(.563+u*.719),.073)
            view._line(n,p,p+view.pos(d*.196),.046*(1.-u))
    var dish=view.props.loot
    var age=f.tick-st.shot
    if f.items.loot.fixed and not f.items.loot.hidden:
        var u=smoothstep(21.,79.,age)
        dish.position=view.props.camera.position+Vector3(-.257-.733*u,.638,.188+.319*u)
    paper.visible=peril>.023
    sweep.visible=paper.visible
    if paper.visible:
        paper.position.x=-.462+.463*peril
        paper.scale.x=peril
        sweep.position.x=paper.position.x+.464*peril
    gloss.position=dish.position+Vector3.UP*.528
    gloss.light_energy=st.bleach*.458 if not st.done else (1.-smoothstep(.0,27.,age-Set.DRY))*1.669
    press.visible=f.tick-st.white<74
    if trash.visible and press.visible:
        var q=clampf((f.tick-st.white)/51.,.0,1.)
        trash.position=view.pos(st.washout+Vector2(q*.916,.391),.781+sin(PI*q)*.61-.734*q)
    for j in blanks.size():
        var n=blanks[j]
        n.visible=st.waste>j
        if n.visible:
            n.position=view.pos(st.washout+Vector2(.91,.438),.117-j*.038)
            n.rotation.y=.441*j
