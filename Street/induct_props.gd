extends RefCounted
const Bay=preload("res://induction.gd")
const Clay=preload("res://cast_mesh.gd")
const ICE=Color("a3fcfa")
const SILVER=Color("bdcbd4")
const NAVY=Color("142739")
const ZINC=Color("607d91")
const LIGHT=Color("ffedb1")
const BLUE=Color("0bc9ee")
const GOLD=Color("ffac1f")
const BRASS=Color("b45d19")
const RED=Color("f6492f")
var view
var hatches=[]
var spools=[]
var filings=[]
var track=[]
var plus=[]
var minus=[]
var sparks=[]
var keylight
var steel

func _brake(m,r):
    var extent=view.pos(r.size)
    var p=view.pos(r.get_center(),-.411)
    m.box(p,extent+Vector3(.021,.557,.021),NAVY,.071)
    m.box(p+Vector3.UP*.238,extent+Vector3(.017,.149,.017),BRASS,.043)
    m.box(p+Vector3.UP*.313,extent*.891+Vector3.UP*.061,GOLD,.019)
    var h=r.size.x>r.size.y
    var axis=Vector3.RIGHT if h else Vector3.BACK
    var count=maxi(2,roundi(maxf(r.size.x,r.size.y)/.472))
    for j in count:
        var q=p+axis*(((j+.5)/count-.5)*maxf(r.size.x,r.size.y))
        q.y=-.071
        if j==0 or j==count-1:
            m.rod(q,q+Vector3.UP*.026,.082,NAVY,.082,6)
            m.rod(q+Vector3.UP*.016,q+Vector3.UP*.03,.059,ICE,.059,6)
        else:m.box(q,Vector3(.123,.032,.286),NAVY,.01,Vector3(0.,.267 if h else 1.838,0.))

func _hatch(k,m,index):
    var c=view.pos(Bay.MOUTHS[index])
    var back=1 if index==0 else -1
    m.rod(c-Vector3.UP*.719,c-Vector3.UP*.697,.994,NAVY,.928,20)
    m.loop(c-Vector3.UP*.029,.874,.107,ZINC)
    m.loop(c+Vector3.UP*.057,.929,.044,SILVER)
    for j in 16:
        var edge=Vector3(cos(TAU*j/16.),0.,sin(TAU*j/16.))
        var p=c+edge*.886
        m.rod(p,p+Vector3.UP*.097,.081,BRASS,.073,6)
        m.rod(p+Vector3.UP*.08,p+Vector3.UP*.109,.056,GOLD,.043,6)
    for side in [-1,1]:
        var hinge=c+Vector3(side*.684,.064,-back*.49)
        var tip=hinge+Vector3(.0,.139,back*1.175)
        m.rod(hinge,tip,.112,RED)
        m.rod(hinge,hinge+Vector3(0.,.02,back*.421),.121,LIGHT)
        m.rod(tip,tip+Vector3(.0,.081,back*.356),.083,SILVER)
        m.rod(tip+Vector3(.0,.081,back*.356),tip+Vector3(.0,.104,back*.51),.094,RED)
    var pad=Clay.new()
    pad.rod(Vector3(0.,-.066,0.),Vector3.ZERO,.753,BRASS,.704,20)
    pad.rod(Vector3.ZERO,Vector3.UP*.023,.704,NAVY,.704,20)
    for j in 7:
        var x=(j-3)*.183
        var len=sqrt(.43-x*x)
        var p=Vector3(x,.043,0.)
        pad.rod(p-Vector3.BACK*len,p+Vector3.BACK*len,.064,RED if j%2 else Color("a3351d"))
    var node=k._batch(k,pad)
    node.position=c
    hatches.append(node)


func _motor(k,m):
    var r=Bay.RACK
    var c=view.pos(r.get_center(),.048)
    for signum in [-1,1]:
        var p=c+Vector3.BACK*signum*1.434
        m.box(p+Vector3.UP*.193,Vector3(5.38,.537,.472),NAVY,.098)
        m.box(p+Vector3.UP*.456,Vector3(5.26,.14,.414),BRASS,.046)
        for section in 9:
            var cap=p+Vector3((section-4)*.574,.537,0.)
            m.box(cap,Vector3(.441,.05,.28),GOLD,.018,Vector3(0.,.209,.0))
            if section in [0,4,8]:
                for side in [-1,1]:m.rod(cap+Vector3.RIGHT*.126*side,cap+Vector3(.126*side,.057,.0),.047,ICE,-1.,6)
        for side in [-1,1]:
            var q=p+Vector3.RIGHT*side*2.379
            m.box(q+Vector3.UP*.309,Vector3(.231,.787,.57),ZINC,.065)
            m.box(q+Vector3.UP*.717,Vector3(.202,.093,.423),ICE,.041)
    for j in 2:
        var spool=Clay.new()
        var o=c+Vector3((j-.5)*2.31,.478,.0)
        var tip=Vector3.BACK*1.324
        spool.rod(-tip,tip,.104,ZINC,.104,12)
        for i in [-1,1]:
            spool.rod(tip*i,tip*i*.669,.201,RED,.22,12)
            spool.loop(tip*i*.749,.23,.039,LIGHT,Vector3(PI*.5,0.,0.))
        for i in 3:
            var spoke=Vector3(cos(i*TAU/3.),sin(i*TAU/3.),0.)*.133
            spool.rod(spoke-tip*.665,spoke+tip*.665,.034,SILVER)
        var node=k._batch(k,spool)
        node.position=o
        spools.append(node)

func build(k,_s):
    view=k.view
    var m=Clay.new()
    for r in Bay.RAILS:_brake(m,r)
    for j in 2:_hatch(k,m,j)
    _motor(k,m)
    for j in 7:
        var p=Vector3((j-3.)*2.04,-.034,-.06)
        for z in [-1,1]:
            var q=p+Vector3(0.,.0,z*3.923)
            m.box(q,Vector3(.019,.014,.649),ZINC)
            for i in 3:
                m.box(q+Vector3(i*.065+.071,.0,.156),Vector3(.034,.013,.224-.061*i),ICE,0.,Vector3(0.,-.349,0.))
    k._batch(k,m)
    var flake=Clay.new()
    flake.rod(Vector3.LEFT*.073,Vector3.RIGHT*.089,.037,SILVER,.032,6)
    flake.rod(Vector3.RIGHT*.051,Vector3.RIGHT*.091,.039,ICE,.041,6)
    for j in 34:filings.append(k._batch(k,flake))
    steel=k._node(view.props.plate)
    for row in [plus,minus]:
        for j in 13:
            row.append(k._box(k,Vector3.ZERO,Vector3.ONE,BLUE if j%2==0 else RED,true))
    for j in 16:track.append(k._box(k,Vector3.ZERO,Vector3.ONE,LIGHT,true))
    var arcs=Clay.new()
    for j in 4:
        var u=j*PI/2.
        var pos=Vector3(cos(u)*.364,.21,sin(u)*.364)
        var side=Vector3(-pos.z,0.,pos.x)*.753
        arcs.cord([pos-side*.792,pos+Vector3.UP*.031,pos+side*.816],.036,RED if j<2 else BLUE)
    k._batch(steel,arcs)
    for j in 15:
        sparks.append(k._box(k,Vector3.ZERO,Vector3.ONE,ICE if j%2==0 else GOLD,true))
    keylight=view._light(k,Vector3.ZERO,Color("ffb422"),.54,2.008)

func _field(nodes,t,start,end,strength):
    for j in nodes.size():
        var n=nodes[j]
        n.visible=strength>.051
        if not n.visible:continue
        var u=fposmod(.86*t+.159*floor(j*.5),1.)
        var v=(1. if j%2 else -1.)*sin(PI*u)
        var bend=Vector3(end.z-start.z,.0,start.x-end.x).normalized()
        if bend.length_squared()<.001:bend=Vector3.RIGHT
        var line=start.direction_to(end)
        n.position=start.lerp(end,u)+bend*(v*.445)+Vector3.UP*absf(v)*.17
        var m=clampf(start.distance_to(end),.918,2.718)*.041*strength
        n.scale=Vector3(m*.591,.058,.097)
        n.rotation=Vector3(-line.y,atan2(line.x,line.z),.0)

func refresh(f,t):
    var st=f.show
    var tick=f.tick
    var plate=view.props.plate
    var shoe=view.props.shoe
    var key=view.props.loot
    var frozen=f.items.loot.fixed
    var active=frozen and st.mouth<0
    if f.items.shoe.owner<0:shoe.scale=Vector3.ONE*1.341
    else:shoe.scale=Vector3.ONE*1.04
    plate.scale=Vector3.ONE*(1.16+.028*st.power*sin(t*30.))
    steel.visible=st.power>.01
    key.scale=Vector3.ONE*(1.361 if frozen else 1.)
    keylight.position=key.position+Vector3.UP*.47
    keylight.light_energy=.856+.261*sin(t*6.918) if frozen else .27
    var a=plate.position+Vector3.UP*.154
    var b=shoe.position+Vector3.UP*.151
    var c=key.position+Vector3.UP*.151
    var charging=a.distance_to(b)<2.313 and st.power>.2
    _field(plus,t,b,a if charging else c,.921 if charging else st.pull if active else .0)
    _field(minus,t,c,a,st.induced if active else .0)
    for j in 2:
        var age=tick-st.latch
        var h=-.617
        if st.mouth==j:
            var motion=smoothstep(6.,24.,age)
            h+=motion*(1.-smoothstep(32.,68.,age))*.812
        hatches[j].position.y=h
        spools[j].rotation.z=(1 if j else -1)*(st.spun*.883+t*.154)
    for i in filings.size():
        var d=st.swarf[i]
        var n=filings[i]
        n.position=view.pos(d.p,-.184+.018*sin(i+t*21.17) if Bay.PIT.has_point(d.p) else .05)
        n.rotation.y=-d.dir
    for i in track.size():
        var n=track[i]
        var age=tick-st.traces[i][1] if i<st.traces.size() else 188
        n.visible=age<37
        if not n.visible:continue
        var scale=1.-age/37.
        n.position=view.pos(st.traces[i][0],-.578)
        n.scale=Vector3(.184,.06,.117)*scale
        n.rotation.y=t*1.53
    for i in sparks.size():
        var n=sparks[i]
        var when=maxi(st.rail,st.spark)
        var u=(tick-when-i%5)/27.
        n.visible=u>=0. and u<1.
        if not n.visible:continue
        var from=view.pos(st.charge_at,.307) if st.spark==when else view.pos(st.strike,-.131)
        var d=Vector3(cos(i*2.388),.0,sin(i*2.388))
        n.position=from+d*(.312+.721*u)+Vector3.UP*(.476+.17*(i%4))*sin(u*PI)
        n.scale=Vector3(.068,.068,.244)*(1.-u*u)
        n.rotation=Vector3(u*7.,atan2(d.x,d.z),u*10.)
