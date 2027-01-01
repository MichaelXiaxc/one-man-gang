extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const Ice=preload("res://floe.gd")
const SKY=Color("46dbff")
const INDIGO=Color("075183")
const DARK=Color("132c4a")
const FOAM=Color("f3ffff")
const MINT=Color("a4fff6")
const RIND=Color("229ac2")
const BRASS=Color("ffb43e")
const WOOD=Color("854936")
var view
var kit
var spout=preload("res://spout.gd").new()
var slabs=[]
var fractures=[]
var quay=[]
var shell
var wedge
var wake=[]
var sprays=[]
var star
var top=ShaderMaterial.new()

func build(k,_s):
    kit=k
    view=k.view
    top.shader=preload("res://fast_ice.gdshader")
    var edges=[Ice.PLATE.position.x,Ice.SPLITS[0],Ice.SPLITS[1],Ice.PLATE.end.x]
    for i in 3:
        var block=k._node(k)
        var w=edges[i+1]-edges[i]
        var p=Vector3((edges[i]+edges[i+1])*.5,.051,Ice.PLATE.get_center().y)
        var form=Clay.new()
        var d=Ice.PLATE.size.y
        form.box(p+Vector3.DOWN*.18,Vector3(w-.02,.411,d),RIND,.114)
        form.box(p+Vector3.UP*.001,Vector3(w,.171,d-.04),MINT,.054)
        for j in 32:
            var u=sin(j*17.63)
            var v=j/31.
            var q=p+Vector3((v-.5)*(w-.1),-.013+u*.043,(d*.5-.042)*(1. if j%2==0 else -1.))
            form.oval(q,Vector3(.096+.041*u,.145,.102),FOAM if j%3 else SKY,Vector3(.13,-.41,u*.35),.44,6)
        for j in 8:
            var a=Vector3(sin(j*61)*.33*w,.095,cos(7.5*j)*1.42)+p
            var b=Vector3(.117+j*.012,.015,.175)
            form.rod(a,a+b,.018,FOAM,.032)
            form.rod(a-Vector3.FORWARD*.078,a+b*.6-Vector3.FORWARD*.078,.016,MINT)
        k._batch(block,form)
        var skin=k._box(block,p+Vector3.UP*.08,Vector3(w-.069,.032,d-.134),MINT)
        skin.material_override=top
        slabs.append(block)
        if i>=2:continue
        for j in Ice.DEPTH:
            var mid=Ice.crack(i,j)
            var prev=Vector2(Ice.SPLITS[i],Ice.PLATE.position.y) if j==0 else Ice.crack(i,j-1).lerp(mid,.5)
            var tail=Vector2(Ice.SPLITS[i],Ice.PLATE.end.y) if j==Ice.DEPTH-1 else mid.lerp(Ice.crack(i,j+1),.5)
            var base=k._node(block,view.pos(mid,.153))
            var path=[prev-mid,Vector2(.127,-.122),Vector2(-.044,-.013),Vector2(.013,.166),tail-mid]
            var normal=Clay.new()
            var broken=Clay.new()
            for z in 4:
                var a=view.pos(path[z])
                var b=view.pos(path[z+1])
                normal.rod(a,b,.029,INDIGO)
                normal.rod(a+Vector3(-.052,0,0),b+Vector3(-.052,0,0),.029,FOAM)
                for side in [-1.,1.]:
                    var h=Vector3(side*.086,.037,.0)
                    broken.rod(a+h,b+h,.047,FOAM)
                    if z%2==0:broken.rod(a,a+Vector3(side*(.28+.062*z),.029,-.11),.043,RIND,.006)
                broken.rod(a,b,.085,DARK)
            fractures.append([i,j,k._batch(base,normal),k._batch(base,broken)])
    _quay(k)
    _fossil(k)
    var plume=Clay.new()
    plume.rod(Vector3(-.277,0.,.161),Vector3(0,0,0),.028,MINT,.063)
    plume.rod(Vector3(0,0,0),Vector3(.283,.0,-.103),.057,FOAM,.016)
    for i in 8:
        var bits=[]
        for j in 4:bits.append(k._batch(k,plume))
        wake.append(bits)
    for i in 3:
        var chip=Clay.new()
        var b=.067 if i==0 else .107 if i==1 else .142
        chip.oval(Vector3.ZERO,Vector3(b,b*1.37,b*.844),[SKY,MINT,FOAM][i],Vector3(.252,-1.28,.65),.33,6)
        chip.oval(Vector3(.017,b*.83,0.),Vector3.ONE*b*.673,FOAM,Vector3(.31,.33,.45),.46,6)
        var parts=[]
        for j in [11,16,26][i]:parts.append(k._batch(k,chip))
        sprays.append(parts)
    star=view._light(k,Vector3.ZERO,Color("caffea"),.3,3.)
    spout.build(k,["pump"])

func _quay(k):
    var setpiece=Clay.new()
    for i in 5:
        var p=Vector3(-7.729,.034,3.894+.132*i)
        setpiece.box(p,Vector3(1.07,.131,.124),Color("b77843") if i%2 else Color("97603b"),.024)
        for x in [-.41,.41]:setpiece.oval(p+Vector3(x,.064,0.),Vector3(.029,.017,.03),DARK)
    k._batch(k,setpiece)
    for edge in 4:
        var axis=Vector2.RIGHT if edge%2 else Vector2.DOWN
        var n=[Vector2.RIGHT,Vector2.UP,Vector2.LEFT,Vector2.DOWN][edge]
        var w=[-8.,-4.45,-9.,-5.2][edge]
        var start=-5.2 if edge%2==0 else -8.
        var end=4.45 if edge%2==0 else 8.84
        var x=start+.39
        while x<end:
            var pos=axis*x+n*w
            x+=.843
            if pos.y>3.46 and pos.x<-7.19 or Ice.PLATE.grow(.079).has_point(pos):continue
            var hard=edge==0 and pos.y>Ice.FENDER.position.y and pos.y<Ice.FENDER.end.y or edge==1 and pos.x<Ice.TIMBER
            setpiece=Clay.new()
            var p=Vector3.ZERO
            if hard:
                setpiece.rod(p+Vector3.DOWN*.28,p+Vector3.UP*.24,.221,WOOD,.18)
                setpiece.rod(p+Vector3.UP*.213,p+Vector3.UP*.312,.189,BRASS,.157)
                setpiece.rod(p+Vector3.UP*.306,p+Vector3.UP*.348,.148,Color("ffe1a0"),.131)
                setpiece.loop(p+Vector3.UP*.074,.198,.027,DARK)
                setpiece.loop(p+Vector3.UP*.36,.082,.014,Color("ce8350"))
            else:
                setpiece.loop(p,.24,.104,DARK,Vector3.ZERO,12)
                setpiece.loop(p+Vector3.UP*.08,.235,.013,Color("7189a3"))
                setpiece.rod(p-view.pos(n)*.32,p+Vector3.UP*.095,.043,BRASS,.034)
            var obj=k._batch(k,setpiece)
            var origin=view.pos(pos+n*.083,-.075)
            obj.position=origin
            quay.append([obj,pos,origin,n,hard])

func _fossil(k):
    wedge=k._node(k)
    var cage=Clay.new()
    cage.oval(Vector3(.0,.024,0.),Vector3(1.08,.192,.61),INDIGO,Vector3.ZERO,.52,11)
    cage.oval(Vector3(.0,.144,0.),Vector3(1.013,.124,.558),SKY,Vector3.ZERO,.53,11)
    for j in 10:
        var a=TAU*j/10.
        var b=Vector3(cos(a)*.93,.012,sin(a)*.537)
        var h=.31+cos(1.871*j)*.114+.15*(1.-sin(a))
        cage.rod(b,b+Vector3.UP*h+b*.198,.186,FOAM,.011,5)
    k._batch(wedge,cage)
    var crust=Clay.new()
    crust.oval(Vector3(0.,.49,0.),Vector3(1.01,.554,.617),FOAM,Vector3(-.044,.046,.015),.531,10)
    var glass=k._batch(wedge,crust)
    shell=glass
    var mat=StandardMaterial3D.new()
    mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.albedo_color=Color(.53,.96,1.,.281)
    mat.roughness=.17
    mat.metallic=.17
    glass.material_override=mat
    glass.cast_shadow=0

func _spray(idx,p,u,size):
    var bits=sprays[idx]
    for i in bits.size():
        var bit=bits[i]
        bit.visible=u>=0. and u<1.
        if not bit.visible:continue
        var a=i*2.41
        var r=(.21+u*(.8+.53*sin(32.*i)))*size
        bit.position=view.pos(p+Vector2(cos(a),sin(a))*r,.18+sin(PI*u)*(.736+.41*sin(i*7.33))*size)
        bit.rotation=Vector3(u*(3.+i%4),i*3.,u*7.)
        bit.scale=Vector3.ONE*maxf(.008,1.15-u*u*1.141)

func refresh(f,t):
    var st=f.show
    var float_y=sin(t*2.41)*.017 if st.split>=0 else 0.
    var shifted=Vector2.ZERO
    if st.split>=0:shifted=st.ice-(Ice.PLATE.position+st.radius).rotated(st.yaw)
    for i in 3:
        var riding=i<=st.split
        slabs[i].position=view.pos(shifted,float_y) if riding else Vector3.ZERO
        slabs[i].rotation.y=-st.yaw if riding else 0.
    for part in fractures:
        var i=part[0]
        var j=part[1]
        var time=st.cracks[i][j]
        part[2].visible=time<0
        part[3].visible=time>=0 and not(st.split==i and f.tick-st.detached>10)
        if part[3].visible:
            part[3].position.y=sin(clampf((f.tick-time)*.19,0.,PI))*.141
    var elapsed=f.tick-st.get("hit_t",-300)
    var boom=clampf(st.get("hull",0.)*.227,0.,1.367)
    var shove=exp(-elapsed*.119)*sin(elapsed*.408)*boom
    var wood=st.get("timber",false)
    for q in quay:
        var n=q[0]
        var w=1.-smoothstep(.222,1.614,q[1].distance_to(st.get("hitbank",Vector2.INF)))
        var jam=shove*w
        var d=q[3]
        n.position=q[2]-view.pos(d)*jam*(.116 if q[4] else .218)
        if q[4]:
            n.rotation=Vector3(-jam*.44*d.y,.0,jam*.44*d.x)
        else:
            var press=jam*.697
            n.scale=Vector3(1.-absf(d.x)*press+absf(d.y)*press*.65,1.+press*.46,1.-absf(d.y)*press+absf(d.x)*press*.65)
    var core=f.items.loot
    var loot=view.props.loot
    wedge.visible=not st.cored
    if not st.cored:
        wedge.position=view.pos(core.p,.19+float_y)
        wedge.rotation=Vector3(.14*shove if wood else .0,-st.yaw,.19*shove if wood else .0)
        var split=clampf(st.load/7.94,.0,1.)
        shell.scale=Vector3(1.+.032*split,1.-.31*split,1.-.084*split)
        if wood and elapsed<21:
            _spray(2,core.p,elapsed/21.,.668)
        loot.position=wedge.position+Vector3.UP*.24
        loot.rotation=Vector3(.08,-st.yaw,-.044+sin(2.11*t)*.055)
    for a in f.actors:
        if a.onice and not a.escaped and not a.vault:view.burglars[a.id].position.y+=.146+float_y
    for key in ["cart","pump","loot"]:
        var o=f.items[key]
        if o.air or o.owner>=0 or o.get("fixed",false):continue
        if Ice.shelf(st,o.p,.068) or Ice.aboard(st,o.p,.101):
            view.props[key].position.y+=.15+float_y
        elif Ice.wet(st,o.p):
            view.props[key].position.y=-.15+.054*sin(t*5.)
            view.props[key].rotation.z=.16*sin(t*4.)
    star.position=loot.position+Vector3.UP*1.17
    star.light_energy=(.48+.19*cos(t*4.3)) if not st.cored else (1.-smoothstep(0.,26.,f.tick-st.launched))*4.48
    var gun=f.items.pump
    spout.flow({"wet":st.wet,"air":gun.air,"end":st.tip,"dir":st.nozzle,"hit":"ice" if st.line==f.tick else ""},"pump",t)
    for i in wake.size():
        var active=i<st.barge.size() and st.v.length()>1.28
        for j in 4:
            var bit=wake[i][j]
            bit.visible=active
            if not active:continue
            var at=st.barge[i]
            var p=Vector2(1. if j%2 else -1.,1. if j>1 else -1.)*st.radius
            bit.position=view.pos(Vector2(at.x,at.z)+p.rotated(at.y),-.035+sin(t*8.+j)*.019)
            bit.scale=Vector3.ONE*(.217+.109*i)
            bit.rotation.y=t*.22+i*.6+j
    if st.hammer>st.crunch:_spray(0,st.spark,(f.tick-st.hammer)/21.,1.12)
    else:_spray(0,st.chop,(f.tick-st.crunch)/18.,.74)
    _spray(1,st.ripple,(f.tick-st.rattled)/25.,1.57)
    if st.cored or not wood or elapsed>=21:_spray(2,st.tap,(f.tick-st.launched)/26.,1.91)
