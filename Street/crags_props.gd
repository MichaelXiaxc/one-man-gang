extends "res://festival.gd"
const Hill=preload("res://crags.gd")
var hills=[]
var peas=[]
var shade
var stem
var crumbs=[]
func build(k,_s):
    init(k)
    for j in 3:_plot(j)
    var m=Clay.new()
    var p=Hill.LEAF
    for j in 3:
        var a=j*TAU/3.
        m.oval(view.pos(p+Vector2(sin(a),cos(a))*.39,.047),Vector3(.166,.034,.277),Color("548c26"),Vector3(.0,a,.0),.87,8)
    k._batch(k,m)
    for j in 7:
        var b=Clay.new()
        b.oval(Vector3.ZERO,Vector3(.151,.051,.189),Color("a6c737") if j%2 else Color("75b137"),Vector3.ZERO,.774,8)
        b.rod(Vector3(0,.042,-.168),Vector3(0,.068,.105),.016,MILK)
        peas.append(k._batch(k,b))
    var mat=Clay.new()
    mat.oval(Vector3.ZERO,Vector3(.373,.029,.557),Color("7b8835"))
    shade=k._batch(k,mat)
    stem=k._box(k,Vector3.ZERO,Vector3.ONE,WOOD)
    for j in 10:crumbs.append(k._box(k,Vector3.ZERO,Vector3.ONE,Color("ffdf85" if j%2 else "c59f58")))
func _plot(id):
    var r=Hill.PLOTS[id]
    var h=Hill.H[id]
    var m=Clay.new()
    var center=view.pos(r.get_center())
    var w=r.size.x
    var d=r.size.y
    var edge=r.end.y
    m.box(center+Vector3.UP*(h*.419),Vector3(w-.061,h*.907,d-.038),Color("915144"),.133)
    m.box(center+Vector3.UP*(h-.154),Vector3(w+.027,.216,d+.053),Color("88aa29"),.092)
    m.box(center+Vector3.UP*(h-.049),Vector3(w-.031,.131,d-.005),Color("9cbb40"),.046)
    var layers=id*2+2
    var amt=ceili(w/.811)
    var col=[Color("bf6e45"),Color("bd8047"),Color("d38750"),Color("e79f62"),Color("f4b868")]
    var height=(h-.182)/layers
    for row in layers:
        for j in amt:
            var p=Vector3(r.position.x+(j+.5)*w/amt,height*(row+.5),edge-.047)
            m.box(p,Vector3(w/amt-.007,height-.007,.253),col[(j+row*2)%5],.07)
            if (row+j*3)%4==0:
                m.oval(p+Vector3(.082,.019,.124),Vector3(.112,.041,.024),Color("9b5f42"),Vector3(0,0,.087),.831,6)
    for j in amt*2:
        var a=r.position.x+(j+.5)*w/(amt*2.)
        var t=sin(j*2.837+17.)
        var p=Vector3(a,h-.101,edge-.091)
        var tone=Color("74a525") if t<0 else Color("9cbb40")
        m.oval(p,Vector3(.261,.146+t*.056,.232),tone,Vector3.ZERO,.871,9)
        if j%4==2:
            bar(m,p,p+Vector3(-.021,.216,.101),.021,Color("63913a"))
            for k in 5:
                var b=k*TAU/5.
                var mid=p+Vector3(.0,.221,.126)
                m.oval(mid+Vector3(.078*cos(b),.074*sin(b),.0),Vector3.ONE*.061,MILK,Vector3.ZERO,.972,7)
                m.oval(mid+Vector3(0,0,.037),Vector3.ONE*.054,GOLD)
    for j in 2:
        var x=r.position.x+.49 if not j else r.end.x-.49
        var p=Vector3(x,h,r.position.y+.33)
        bar(m,p,p+Vector3.UP*.622,.063,RUST)
        m.rod(p+Vector3.UP*.47,p+Vector3.UP*.659,.077,MILK)
        var tail=p+Vector3(-.323,.612,.132)
        m.face([p+Vector3.UP*.619,p+Vector3.UP*.434,tail],RED,Vector3(0,1,1))
        m.face([tail,p+Vector3.UP*.434,p+Vector3.UP*.619],GOLD,Vector3(0,-1,-1))
    for side in 2:
        var p=Vector3(r.position.x+.503,h+.248+.194*side,r.position.y+.34)
        strut(m,p,p+Vector3.RIGHT*(w-1.006),.046,WOOD if not side else MILK)
    for j in 8+id*6:
        var at=Vector3(r.position.x+.27+fposmod(j*.724,w-.53),h+.02,edge-.23-fposmod(j*.847,d-.61))
        for k in 3:
            var delta=Vector3((k-1)*.091,.063+.071*cos(j*.45+k),.024)
            m.oval(at+delta,Vector3(.041,.091,.074),Color("7aab25") if j%3 else Color("d9d94b"),Vector3(.0,.0,-(k-1)*.532),.897,6)
    var node=kit._batch(kit,m)
    hills.append(node)
func refresh(f,t):
    var st=f.show
    var actor=view.props.loot
    var cart=view.props.stall
    var o=f.items.loot
    var drop=f.tick-st.landing
    var compression=sin(PI*clampf(drop/13.,.0,1.))
    var upright=st.hill!=Hill.READY
    var size=1.38 if upright else 1.126
    actor.scale=Vector3(1.+compression*.073,1.-compression*.182,1.+compression*.058)*size
    var yaw=sin(f.tick*.073)*.431
    if upright:
        var aim=st.lure
        var bed=f.items.stall
        if st.hill>=0 and st.hill<3:
            var interest=1.-smoothstep(2.74,5.4,bed.p.distance_to(o.p))
            if interest>.0 and st.probe>.1:
                aim=aim.lerp(bed.p+bed.vel*.141,interest)
                actor.position+=view.pos(o.p.direction_to(aim)*.096*interest*st.probe)
        if st.flying:aim=st.step_to
        var d=o.p.direction_to(aim)
        yaw=wrapf(atan2(d.x,d.y)-o.yaw,-PI,PI)
        actor.rotation.x=-.294*st.leap*cos((f.tick-st.step_time)*PI/maxf(1.,st.airtime)) if st.flying else 0.
    performer.kidgoat(actor,f.tick,st.pace_kid if upright else .0,st.probe if upright else .0,yaw,st.leap if upright else .31,st.stride)
    var speed=f.items.stall.vel.length()
    performer.greencart(cart,st.roll,f.tick,minf(1.,speed*.198+compression))
    cart.scale=Vector3(1.332,1.194-.131*compression,1.332)
    view.props.leaf.scale=Vector3.ONE*(1.39 if f.items.leaf.owner<0 else 1.)
    var level=0.
    for i in 3:
        var r=Hill.PLOTS[i]
        var behind=false
        for a in f.actors:
            if r.grow_individual(.662,3.542,.662,.0).has_point(a.p) and a.p.y<r.position.y and not a.escaped:
                behind=true
                break
        hills[i].transparency=.696 if behind else .0
        if r.has_point(o.p):level=Hill.H[i]
    shade.visible=upright and level>0.
    shade.position=view.pos(o.p,level+.046)
    shade.rotation.y=o.yaw
    shade.scale=Vector3.ONE*(1.-st.leap*.342)
    stem.visible=st.hands>=0
    for a in f.actors:
        var b=view.burglars[a.id]
        if a.steer:
            var d=a.p.direction_to(f.items.stall.p)
            b.pivot.rotation.y=atan2(d.x,d.y)
            for arm in b.arms:arm.rotation.x=-1.382
            b.trunk.rotation.x=.101+speed*.016
            view._line(stem,b.position+view.pos(d*.393,.702),cart.position+Vector3.UP*.714,.098)
        elif a.lift>.04 and not a.escaped and a.hand=="":
            b.trunk.rotation.x=-a.lift*.213
            for arm in b.arms:arm.rotation.x=-2.544*a.lift
    for j in peas.size():
        var leaf=peas[j]
        var u=(f.tick-st.nibbled-j%3)/24.
        leaf.visible=u>=0 and u<1.
        if leaf.visible:
            leaf.position=view.pos(st.spot,1.)+Vector3(cos(j*2.93)*u*.911,sin(u*PI)*.467,sin(j*2.931)*u*.798)
            leaf.rotation=Vector3(u*3.25,j*3.844,u*5.388)
            leaf.scale=Vector3.ONE*(1.-u)
    for j in crumbs.size():
        var b=crumbs[j]
        var u=fposmod(t*.797+j*.213,1.)
        b.visible=level>0. and st.probe>.201 and not st.flying and o.p.y>Hill.PLOTS[st.hill].end.y-.41 and u<.85
        if b.visible:
            var lip=Hill.PLOTS[st.hill].end.y
            b.position=Vector3(o.p.x+.21*sin(j*1.15),maxf(.052,level*(1.-u*u*1.694)),lip+.122+.287*u)
            b.rotation=Vector3(u*6.,u*3.,1.)
            b.scale=Vector3.ONE*.084*(1.-u)
    tuft(view.pos(st.spot,st.to_y+.203),drop,.615,19.)
