extends "res://festival.gd"
const Trick=preload("res://shells.gd")
const PURPLE=Color("623396")
const PINK=Color("f5558b")
var flare
var specks=[]
var backs=[]
var beads=[]
var border=[]
var signs=[]
var sparkle
var scraps=[]
var feathers=[]
const EMBLEM=Color("fbd57c")
func build(k,_s):
    init(k)
    # A row of footlights and brass corner caps form the low table rail.
    var m=Clay.new()
    var rect=Trick.B.grow(.753)
    var edges=[rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
    for j in 4:
        var a=view.pos(edges[j])
        var b=view.pos(edges[(j+1)%4])
        var count=13 if j%2==1 else 24
        for i in count:
            var p=a.lerp(b,float(i)/count)
            var q=a.lerp(b,float(i+1)/count)
            var mid=p.lerp(q,.5)
            var length=a.distance_to(b)/count
            m.box(mid,Vector3(length-.023,.122,.172),PURPLE if i%2 else Color("492649"),.033,Vector3(0.,0. if j%2==0 else PI/2.,0.))
            if i%2==0:
                var pin=mid+Vector3.UP*.049
                m.rod(pin,pin+Vector3.UP*.04,.106,COCOA)
                m.oval(pin+Vector3.UP*.067,Vector3(.085,.047,.086),GOLD if i%4 else MILK,Vector3.ZERO,.82,8)
            if i==0:
                m.rod(mid,mid+Vector3.UP*.119,.144,RUST)
                m.loop(mid+Vector3.UP*.123,.126,.029,GOLD)
    k._batch(k,m)
    # The fob is the part left outside the rim, even when the case is hidden.
    flare=view._light(k,Vector3.ZERO,Color("ffb131"),1.29,1.88)
    for j in 3:
        var filigree=Clay.new()
        var color=[ICE,PINK,GOLD][j]
        for i in j+1:
            var a=(i-j*.5)*.396
            var p=Vector3(.524*sin(a),.446,.525*cos(a))
            filigree.oval(p,Vector3(.083,.114,.064),color,Vector3(0.,a,.727),.657,7)
            filigree.oval(p+Vector3(.017,.068,.058),Vector3(.034,.034,.028),MILK,Vector3.ZERO,.75,6)
        signs.append(k._batch(k,filigree))
    for j in 22:
        var pip=Clay.new()
        if j%3==1:
            pip.oval(Vector3.ZERO,Vector3(.055,.153,.053),PINK if j%2 else GOLD,Vector3(.0,.0,.062),.62,6)
        else:
            pip.box(Vector3.ZERO,Vector3(.176,.023,.271),MILK,.009)
            pip.box(Vector3(0.,.017,0.),Vector3(.08,.013,.086),RED if j%2 else INK,.004,Vector3(.0,.785,.0))
            pip.box(Vector3(0.,-.017,0.),Vector3(.123,.014,.195),PURPLE,.004)
        scraps.append(k._batch(k,pip))
        if j<10:specks.append(k._box(k,Vector3.ZERO,Vector3.ONE,GOLD if j%2 else MILK,true))
        if j<4:beads.append(k._box(k,Vector3.ZERO,Vector3.ONE,MILK,true))
    var glint=Clay.new()
    for i in 4:
        var a=i*.7854
        var d=Vector3(cos(a),0.,sin(a))
        var r=.257 if i%2==0 else .137
        glint.rod(d*r,-d*r,.022,Color("fff79c"))
    sparkle=k._batch(k,glint)

func refresh(f,t):
    var st=f.show
    var o=f.items.loot
    var watch=view.props.loot
    var under=st.cover>=0
    var up=clampf((f.tick-st.exposed)/30.,0.,1.)
    var peek=sin(PI*clampf((f.tick-st.up)/17.,0.,1.))
    for j in 3:
        var tag=Trick.TAGS[j]
        var top=view.props[tag]
        var h=f.items[tag]
        var wait=1.-smoothstep(0.,35.,f.tick)
        var slide=1.-smoothstep(32.,77.,f.tick)
        var tilt=h.tilt
        performer.trickhat(top,tilt,h.toward.rotated(h.yaw))
        top.rotation.z=sin(t*17.57+j)*.104*wait
        if h.height>.0:view.cast.shadow(top,true,-h.height)
        else:view.cast.shadow(top,true)
        signs[j].transform=top.transform*top.get_node("Model").transform
    watch.scale=Vector3.ONE*(1.349 if o.owner<0 else 1.177)
    if under:
        watch.rotation.y=.04*sin(9.09*t)+.05*sin(17.21*t)
        watch.position.y+=.082*peek
    if not under and o.fixed:watch.rotation.z=.483*sin(PI*up)
    performer.pocketwatch(watch,f.tick,.253*sin(t*6.71) if under else 0.,o.owner>=0)
    var popped=.0
    if o.owner>=0 and st.catcher==o.owner:
        var u=clampf((f.tick-f.actors[o.owner].received)/22.,0.,1.)
        popped=sin(u*PI)
        watch.position.y+=popped*.484
        watch.rotation.y+=TAU*u
        watch.scale*=1.+popped*.329
    view.cast.shadow(watch,not under)
    flare.position=watch.position+Vector3(.0,.573,.83 if under else .0)
    flare.light_energy=.878+.281*cos(t*9.) if under else 1.127+2.74*popped
    var center=watch.position+Vector3(.0,.156,1.413)
    if under:
        center=watch.to_global(Fair.STEM+(Fair.link(1.)-Fair.STEM).rotated(Vector3.UP,.253*sin(t*6.71)))
        sparkle.position=center+Vector3.UP*.086
        sparkle.rotation.y=t*2.681
        sparkle.scale=Vector3.ONE*maxf(.01,pow(maxf(0.,cos(t*5.918)),5.))
    sparkle.visible=under
    for j in specks.size():
        var p=specks[j]
        p.visible=j<st.paint.size() and f.tick-st.paint[j][1]<31
        if not p.visible:continue
        var age=f.tick-st.paint[j][1]
        var point=view.pos(st.paint[j][0],.16+.136*sin(j*3.32))
        var d=Vector3.RIGHT*.126
        view._line(p,point,point+d,.057*(1.-age/31.))
    var hit=maxi(st.hit,maxi(st.wedge_f,st.exposed))
    var origin=st.surf if hit==st.hit else st.wedge_p if hit==st.wedge_f else st.from
    tuft(view.pos(origin,.391),f.tick-hit)
    for j in scraps.size():
        var c=scraps[j]
        var frame=f.tick-31 if hit<0 else f.tick-hit
        var u=(frame-j%7)/39.
        c.visible=u>=.0 and u<1.
        if not c.visible:continue
        var p=Trick.STARTS[j%3] if hit<0 else origin
        c.position=view.pos(p+Vector2.from_angle(j*2.4067)*(.61+u*1.882),.16+sin(u*PI)*(1.03+.82*sin(j*4.037)))
        c.rotation=Vector3(.31*j+u*4.298,-u*6.28,j+u*3.89)
        c.scale=Vector3.ONE*(1.-.958*u*u)
    var w=f.items.cone
    var cone=view.props.cone
    var tipped=smoothstep(-1.,9.,f.tick-st.wedge_f)
    if w.tipped and w.owner<0:
        cone.rotation.x=0.
        cone.rotation.z=-1.44*tipped-.163*sin(tipped*PI)
        cone.position.y=.184*tipped
    for j in beads.size():
        var h=beads[j]
        var u=(f.tick-st.up-j*1.67)/16.
        h.visible=u>=0. and u<1. and st.shifts>0
        if h.visible:
            var p=view.pos(st.swoop.lerp(o.p,u),.121+sin(PI*u)*.488)+Vector3(.031*j,.0,.193*sin(j*2.437))
            view._line(h,p,p+Vector3.RIGHT*.198,.07*(1.-u))
