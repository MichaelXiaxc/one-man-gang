extends "res://festival.gd"
const Field=preload("res://thermal.gd")
var rail
var shuttle
var wind
var string=[]
var vapour=[]
var dust=[]
var trails=[]
var cords=[]

func build(k,_s):
    init(k)
    var m=Clay.new()
    _ring(m)
    _tower(m)
    _flag(m)
    k._batch(k,m)
    for j in 42:
        if j<39:
            var puff=Clay.new()
            puff.oval(Vector3.ZERO,Vector3(.173,.162,.148),Color("ffe6bb") if j%3 else MILK,Vector3.ZERO,.891,7)
            vapour.append(k._batch(k,puff))
        if j<26:
            dust.append(k._box(k,Vector3.ZERO,Vector3.ONE,[MILK,RED,GOLD,AQUA][j%4]))
        if j<16:trails.append(k._box(k,Vector3.ZERO,Vector3.ONE,MILK if j%2==0 else GOLD,true))
    for j in 2:string.append(k._box(k,Vector3.ZERO,Vector3.ONE,INK))
    for j in 6:cords.append(k._box(k,Vector3.ZERO,Vector3.ONE,COCOA))

func _ring(m):
    var r=Field.PIT
    var points=[r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]
    var h=Field.TAPE
    for j in 4:
        var begin=view.pos(points[j])
        var end=view.pos(points[(j+1)%4])
        var dx=begin.direction_to(end)
        var side=Vector3(-dx.z,.0,dx.x)
        var n=6 if j%2 else 12
        var step=begin.distance_to(end)/n
        for i in n:
            var p=begin+dx*step*i
            var q=p+dx*step
            var center=p.lerp(q,.5)
            var tint=Color("9dc942") if i%2 else Color("9abe3a")
            var axis=Vector3(.0,atan2(dx.x,dx.z),.0)
            m.box(center+side*.114,Vector3(.236,.056,step),tint,.021,axis)
            m.box(center+Vector3.UP*.039,Vector3(.082,.043,step),MILK,.015,axis)
            if j==1 and absf(center.z-Field.RAIL.y)<1.28:continue
            if not i%3:
                m.rod(p,p+Vector3.UP*h,.056,INK)
                m.rod(p,p+Vector3.UP*.443,.093,RED)
                pin(m,p+Vector3.UP*(h-.039),.096,MILK)
            m.rod(p+Vector3.UP*h,q+Vector3.UP*h,.025,INK,-1.,6)
            for a in 3:
                var signcolor=GOLD if (i+a)%3 else MILK if i%2 else RED
                var at=p+Vector3.UP*h+dx*step*((a+.5)/3.)
                var u=at-dx*.133
                var v=at+dx*.133
                var w=at-Vector3.UP*.264+side*(.091 if j!=2 else -.045)
                m.face([u,v,w],signcolor,side)
                m.face([w,v,u],signcolor,-side)
    for j in 33:
        var x=r.position.x+.349+.403*j
        for z in [-1.939,1.478]:
            m.box(Vector3(x,.043,z),Vector3(.176,.018,.046),Color("ebefb2"),.007)

func _tower(m):
    var p=view.pos(Field.RAIL)
    foot(m,p+Vector3.UP*.062,1.279,1.366,RED)
    for side in [-1.,1.]:
        strut(m,p+Vector3(.0,.162,side*.535),p+Vector3(.0,1.673,side*.248),.085,STEEL)
        strut(m,p+Vector3(-.472,.162,side*.444),p+Vector3(.274,1.473,side*.18),.059,MARINE)
    m.loop(p+Vector3(.0,1.256,.0),.261,.056,RED)
    m.rod(p+Vector3.UP*1.469,p+Vector3.UP*1.761,.426,INK)
    m.rod(p+Vector3.UP*1.691,p+Vector3.UP*1.76,.45,GOLD)
    rail=kit._node(kit,p+Vector3.UP*1.746)
    var frame=Clay.new()
    frame.box(Vector3(.0,.014,.138),Vector3(.537,.171,2.386),RED,.058)
    for side in [-1.,1.]:
        var at=Vector3(side*.204,.113,.118)
        bar(frame,at+Vector3.FORWARD*1.142,at+Vector3.BACK*1.142,.047,MILK)
        frame.rod(Vector3(side*.441,.073,.989),Vector3(side*.441,.303,.989),.071,INK)
        frame.rod(Vector3(side*.441,.279,.989),Vector3(side*.441,.381,.989),.098,GOLD)
    frame.box(Vector3(.0,.02,.989),Vector3(1.014,.124,.183),TEAL,.044)
    kit._batch(rail,frame)
    shuttle=kit._box(rail,Vector3(.0,.147,-.774),Vector3(.722,.17,.233),GOLD)
    shuttle.position=Vector3(.0,.144,-.604)

func _flag(m):
    var p=view.pos(Field.FLAG)
    foot(m,p+Vector3.UP*.077,.755,.668,TEAL)
    strut(m,p+Vector3.UP*.164,p+Vector3.UP*2.247,.066,INK)
    pin(m,p+Vector3.UP*2.28,.11,RED)
    wind=kit._node(kit,p+Vector3.UP*1.683)
    var v=Clay.new()
    for j in 7:
        var at=Vector3(.371-.247*j,.028*sin(j*1.106),.0)
        v.rod(at,at-Vector3.RIGHT*.253,.417-.035*j,RED if j%2 else MILK,.388-.036*j,12)
    v.loop(Vector3(.398,0,0),.404,.041,INK,Vector3(.0,.0,1.57))
    v.rod(Vector3(.391,-.238,.0),Vector3(.391,.249,.0),.045,INK)
    kit._batch(wind,v)

func refresh(f,t):
    var o=f.items.loot
    var st=f.show
    var b=f.items.brew
    var cart=view.props.brew
    var plane=view.props.loot
    var kick=f.tick-st.launch
    var landing=f.tick-st.bumped
    var r=smoothstep(10.,18.,kick)-smoothstep(36.,88.,kick)
    rail.rotation.y=-PI*.5-st.angle
    rail.rotation.x=-.073+.11*sin(r*PI)
    shuttle.position.z=-.621+r*1.461
    for side in 2:
        var s=side*2.-1.
        var a=rail.transform*Vector3(s*.44,.271,.998)
        view._line(string[side],a,shuttle.global_position+rail.basis.x*s*.154,.041)
    var billow=sin(.374*(f.tick-st.turn))*exp(-.067*(f.tick-st.turn))
    wind.rotation=Vector3(billow*.32,.31+.056*sin(t*4.61)+billow*.392,-.028+.081*cos(t*3.89)+billow*.406)
    performer.brewcart(cart,st.travel,f.tick,st.steam)
    performer.glider(plane,st.bank*.823 if st.plane==1 else .0,-.237*st.vertical if st.plane==1 else 0.)
    plane.scale=Vector3.ONE*(1.251 if o.owner<0 else 1.05)
    if st.plane==0 or st.plane==1 and kick<16:
        plane.position+=rail.basis.z*(r*.673-.299)
        plane.position.y+=.049
    if st.plane==2:
        plane.rotation.z+=.455*sin(minf(PI*2.,landing*.211))
    for j in 6:
        var active=f.actors.size()>j and f.actors[j].steer
        cords[j].visible=active
        if active:
            var a=f.actors[j]
            var actor=view.burglars[j]
            var d=a.p.direction_to(b.p)
            actor.pivot.rotation.y=atan2(d.x,d.y)
            for arm in actor.arms:arm.rotation.x=-1.26
            actor.trunk.rotation.x=.204
            view._line(cords[j],actor.position+view.pos(d*.394,.806),cart.position+cart.basis*Fair.CART_BAR,.079)
    for j in vapour.size():
        var dot=vapour[j]
        var u=fposmod(t*(.89+.2*(j%3))+.381966*j,1.)
        var anchor=cart.position+cart.basis*(Fair.SPOUT*Vector3(1. if j%2 else -1.,1.,1.))
        var heat=.338+.805*st.steam
        var d=Vector2(sin(j*3.05+t),cos(8.467*j))
        dot.position=anchor+view.pos(d*u*(.282+heat*.587)-b.vel*u*.122,u*heat*1.86)
        var taper=1.
        if st.plane==1:
            var ray=plane.position-dot.position
            taper=.397+.531*smoothstep(.64,1.217,Vector2(ray.x,ray.z-ray.y*.692).length())
        dot.scale=Vector3.ONE*maxf(.016,(.318+sin(u*PI))*(1.-u*u)*heat*taper)
    for j in dust.size():
        var u=fposmod(t*.671+j*.38197,1.)
        var d=Vector2.from_angle(j*2.394+t*2.993)
        dust[j].position=cart.position+view.pos(d*(.46+u*.634),.32+u*(1.578+st.steam*2.052))
        dust[j].rotation=Vector3(.67*sin(j*863.+t*5.2),3.11*t+.9*j,2.53*t+j)
        dust[j].scale=Vector3(.22,.042,.128)*(.91+.5*st.steam)*sin(PI*u)
    for j in trails.size():
        var line=trails[j]
        line.visible=j<st.wake.size() and f.tick-st.wake[j][2]<42
        if not line.visible:continue
        var age=f.tick-st.wake[j][2]
        var p=view.pos(st.wake[j][0],st.wake[j][1]+.147)
        var back=st.wake[j-1] if j>0 else st.wake[j]
        var q=view.pos(back[0],back[1]+.147)
        view._line(line,p,q.lerp(p,.158),.056*(1.-age/42.))
    var when=maxi(st.turn,maxi(st.bumped,st.brush))
    var place=st.smack if when==st.bumped else Field.FLAG if when==st.turn else o.p
    tuft(view.pos(place,1.516),f.tick-when)
