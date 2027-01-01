extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const GOLD=Color("ffb427")
const RED=Color("f64634")
const INK=Color("0e3744")
const SEA=Color("15758f")
const SKY=Color("3dbfdf")
const WHITE=Color("fffbdf")
const FOAM=Color("c5fff6")
const RUST=Color("914332")
var kit
var view
var churn=[]
var flag=[]
var slap=[]
var lamp
var spark=[]
var rack

func build(k,_s):
    kit=k
    view=k.view
    var pool=Clay.new()
    pool.rod(Vector3(-.21,0.,-.077),Vector3(0.,0.,.017),.015,FOAM,.057)
    pool.rod(Vector3(0.,0.,.017),Vector3(.137,0.,.032),.054,WHITE,.012)
    pool.oval(Vector3(.211,.023,.045),Vector3(.058,.036,.04),FOAM,Vector3.ZERO,.71,6)
    for i in 12:churn.append([k._batch(k,pool),k._batch(k,pool)])
    var fleck=Clay.new()
    fleck.oval(Vector3.ZERO,Vector3(.075,.13,.086),FOAM,Vector3(.1,.1,.63),.91,7)
    fleck.oval(Vector3(.053,.067,-.023),Vector3.ONE*.063,WHITE,Vector3.ZERO,.93,7)
    for i in 17:slap.append(k._batch(k,fleck))
    var mast=Clay.new()
    var stand=Vector3(-.695,.808,-.903)
    mast.rod(stand,stand+Vector3.UP*1.09,.037,INK,.025)
    mast.oval(stand+Vector3.UP*1.09,Vector3.ONE*.071,GOLD)
    mast.rod(stand,stand+Vector3.UP*.236,.063,RED)
    k._batch(view.car,mast)
    for i in 4:
        var w=k._node(view.car)
        var banner=k._box(w,Vector3(-.088,0.,0.),Vector3(.18,.329,.037),GOLD,true)
        if i==1:k._box(w,Vector3(-.08,0.,0.),Vector3(.065,.33,.043),WHITE,true)
        flag.append([w,banner])
    var net=Clay.new()
    for side in [-1.,1.]:
        var post=Vector3(.517*side,.0,0.)
        net.rod(post,post+Vector3(.0,.681,-.38),.038,RED)
        net.rod(post+Vector3(0.,.681,-.04),post+Vector3(0.,.681,-.72),.032,WHITE)
        net.rod(post+Vector3(0.,.681,-.46),post+Vector3(0.,.86,-.77),.055,GOLD)
    for j in 5:
        var at=Vector3(0.,.648,-.14-.13*j)
        net.rod(at-Vector3.RIGHT*.524,at+Vector3.RIGHT*.524,.056,SEA)
    rack=k._batch(view.car,net)
    rack.position=Vector3(.0,.519,-.953)
    lamp=view._light(k,Vector3.ZERO,GOLD,.0,2.7)
    for i in 9:spark.append(k._box(k,Vector3.ZERO,Vector3.ONE,WHITE if i%2==1 else GOLD,true))

func refresh(f,t):
    var boat=f.car
    var st=f.show
    var car=view.car
    var steer=boat.driver
    var both=f.actors.filter(func(a):return a.ride).size()>1
    var col=WHITE if steer<0 else view.COLORS[steer%6]
    var stamp=sin(PI*clampf((f.tick-st.deck_t)/21.,0.,1.))
    var roll=clampf(st.angle,-1.,1.)
    car.rotation.z=-roll*.197
    car.rotation.x=stamp*.173
    if st.water:
        car.position.y+=-.131+.022*sin(t*6.1)
        car.rotation.x+=.035*sin(t*4.)
        car.rotation.z+=.024*sin(t*3.15)
    view.cast.shadow(car,not st.water)
    var p=Vector3(-.697,1.68,-.91)
    for j in flag.size():
        var b=flag[j][0]
        b.rotation.y=sin(t*11.61-j*.963)*.376-1.04
        b.rotation.z=.167*sin(t*5.223-j*.611)
        b.position=p-Vector3.UP*(.51 if steer<0 else .0)
        kit._tint(flag[j][1],col,true)
        p+=b.basis*Vector3(-.171,0.,0.)
    for a in f.actors:
        var n=view.burglars[a.id]
        if a.ride:
            var captain=a.id==steer
            var side=-.334 if both and captain else .416 if both else 0.
            var jump=clampf((f.tick-a.aboard)/13.,0.,1.)
            var seat=car.transform*Vector3(side,.389 if captain else .477,.233 if captain else -.418)
            n.position=view.pos(a.bank).lerp(seat,smoothstep(0.,1.,jump))
            n.position.y+=sin(PI*jump)*1.22
            n.trunk.rotation.z-=roll*.134
            if not captain:
                n.pivot.rotation=Vector3(.0,car.rotation.y+.257,.0)
                n.mask.rotation=Vector3(-.32-.165*boat.dir.y,-.235+.12*sin(t*4.4),.137)
                n.trunk.rotation=Vector3(.016,.067,.082-roll*.134)
                for j in 2:n.legs[j].rotation=Vector3(-1.04,.153*(j*2-1),.13*(j*2-1))
                var empty=1.-smoothstep(0.,17.,f.tick-a.airseat)
                n.arms[0].rotation.x=-.411-.71*empty
                n.arms[1].rotation.z+=1.08-.773*empty
        elif f.tick-a.cast_off<15:
            var u=clampf((f.tick-a.cast_off)/15.,0.,1.)
            n.position=view.pos(a.bank,.536).lerp(n.position,smoothstep(0.,1.,u))
            n.position.y+=sin(PI*u)*1.276
            n.trunk.rotation.x+=sin(TAU*u)*.167
    rack.visible=boat.loaded
    rack.scale.y=.15+.85*smoothstep(0.,10.,f.tick-st.deck_t)
    if boat.loaded:
        var parcel=view.props.loot
        var remain=1.-smoothstep(0.,14.,f.tick-st.deck_t)
        parcel.position=(car.transform*Vector3(0.,1.198,-1.318)).lerp(view.pos(st.reach,1.012),remain)
        parcel.position.y+=sin(PI*remain)*.285
        parcel.rotation=Vector3(car.rotation.x+stamp*.231,car.rotation.y*.38,car.rotation.z)
    lamp.position=car.position+Vector3.UP*1.878
    lamp.light_color=col
    lamp.light_energy=(1.-smoothstep(.0,24.,f.tick-st.board))*2.367
    for i in spark.size():
        var beam=spark[i]
        var u=(f.tick-st.board)/19.
        beam.visible=u>=0. and u<1.
        if not beam.visible:continue
        var h=TAU*i/9.
        var d=Vector3(cos(h),.21*sin(h),sin(h))
        var q=lamp.position+d*(.76+u*.87)
        view._line(beam,q,q+d*(.31-.29*u),.081*(1.-u))
    for i in churn.size():
        for j in 2:
            var puff=churn[i][j]
            puff.visible=st.wake.size()>i
            if not puff.visible:continue
            var row=st.wake[i]
            var u=(f.tick-row[2])/36.
            var axis=row[1]
            var dir=axis.orthogonal()*(1. if j else -1.)
            var point=row[0]-axis*.672+dir*(.576+.93*u)
            puff.position=view.pos(point,-.087+.042*sin(i+t*4.))
            puff.rotation.y=-(-axis+dir*.543).angle()
            puff.scale=Vector3.ONE*maxf(.007,1.5*(1.-u))
    for i in slap.size():
        var at=slap[i]
        var u=(f.tick-st.spray)/22.
        at.visible=u>=0. and u<1.
        if not at.visible:continue
        var d=Vector2.from_angle(i*2.363)
        at.position=view.pos(st.bump+d*u*(.54+absf(sin(i))*.583),.113+sin(PI*u)*(.481+.291*cos(i*12.2)))
        at.scale=Vector3.ONE*(1.-u)
