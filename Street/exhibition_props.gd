extends RefCounted
const Clay=preload("res://cast_mesh.gd")
const Goods=preload("res://cast_expo.gd")
const Circus=preload("res://circus.gd")
const INK=Color("221b39")
const BLUE=Color("1260bc")
const CYAN=Color("6ef2ff")
const LEMON=Color("ffe157")
const BRASS=Color("a35b30")
const GOLD=Color("eea135")
const SCARLET=Color("fb304d")
const RED=Color("b32642")
const MILK=Color("ffeecb")
const FOAM=Color("ddfaff")
const DARK=Color("2f333f")
const SILVER=Color("bed6e4")
const JADE=Color("19ac85")
const MINT=Color("3bffd1")
var streak=[]
var flecks=[]
var blades=[]
var linen=[]
var ribbon=[]
var bridle
var pennants=[]
var plank
var clubs=[]
var kit
var view
var level
func build(factory,s):
    kit=factory
    view=factory.view
    level=s.level


    match level:
        17,21:_rolling()
        18:_circus(s)
        19:_roof()

func refresh(f,t):
    if f.show.has("strikes"):
        for a in f.actors:
            if a.get("stumble",.0)<.3 or a.hand!="loot":continue
            var body=view.burglars[a.id]
            var amplitude=smoothstep(.3,1.,a.stumble)
            var roll=amplitude*sin(t*25.)
            body.trunk.rotation.z+=roll*.235
            body.mask.rotation.z-=roll*.153
            view.props.loot.rotation.x+=amplitude*1.022
            view.props.loot.position.y-=amplitude*.309
            view.props.loot.rotation.z+=roll*.321
    match level:
        17,21:_rolling_live(f,t)
        18:_circus_live(f,t)
        19:_roof_live(f,t)

func _rolling():
    for i in 12:
        streak.append(kit._box(kit,Vector3.ZERO,Vector3.ONE,FOAM if level==17 else CYAN,true))
    for i in 13:
        flecks.append(kit._box(kit,Vector3.ZERO,Vector3.ONE,[CYAN,LEMON,FOAM][i%3],true))

func _rolling_live(f,t):
    var st=f.show
    var o=f.items.loot
    var count=st.trail.size()
    for j in streak.size():
        var line=streak[j]
        line.visible=j<count-1 and o.owner<0 and o.vel.length()>1.
        if not line.visible:continue
        var h=.064 if level==17 else .291
        var p=view.pos(st.trail[j],h)
        var q=view.pos(st.trail[j+1],h)
        view._line(line,p,q+((q-p)*.12),.029+j*.009)
    var dt=f.tick-st.wall
    for j in flecks.size():
        var chip=flecks[j]
        var u=dt/(14.+j*.65)
        chip.visible=u>0. and u<1.
        if not chip.visible:continue
        var v=Vector2.from_angle(2.4*j+st.wall*.469)
        chip.position=view.pos(st.bounce+v*u*(.69+.21*(j%4)),.091+(.55+.16*(j%3))*sin(PI*u))
        chip.rotation=Vector3(1.3*u,j*.613,9.*u)
        chip.scale=Vector3(.124,.141,.062)*(1.-u*.95)
    if level!=17:return
    for a in f.actors:
        var b=view.burglars[a.id]
        if blades.size()<=a.id:
            var wake=kit._node(kit)
            var chips=Clay.new()
            for j in 14:
                var x=(1. if j%2==0 else -1.)*(.16+j*.046)
                var q=Vector3(x,sin(PI*(j/15.))*.175,-j*.076)
                chips.box(q,Vector3(.057,.081,.175),FOAM if j%3 else CYAN,.018,Vector3(.38,x,.112*j))
            for k in [-1.,1.]:
                chips.rod(Vector3(k*.166,.026,0),Vector3(k*.329,.026,-1.37),.039,FOAM,.014)
            kit._batch(wake,chips)
            blades.append(wake)
        var trail=blades[a.id]
        var k=clampf(a.skate.length()/8.1,0.,1.)
        if not a.ice or a.escaped or a.caught:
            trail.visible=false
            continue
        trail.visible=k>.06
        trail.position=view.pos(a.p)
        trail.rotation.y=atan2(a.skate.x,a.skate.y)
        trail.scale=Vector3(.59+k*.39,k*(1.1+.16*sin(t*31.)),.19+k*.87)
        if not a.hand and a.strike<=0:
            var lean=sin(a.step*3.1)
            b.trunk.rotation.z+=lean*.119*k
            b.trunk.rotation.x+=k*.176
            b.mask.rotation.z-=lean*.093*k
            for j in 2:
                var side=j*2.-1.
                var kick=maxf(0.,lean*side)*k
                b.arms[j].rotation.z-=side*k*.91
                b.arms[j].rotation.x-=.17*k
                b.legs[j].rotation.z+=side*k*.35
                b.legs[j].rotation.x-=kick*.27
                b.legs[j].position.y+=kick*.15
            if a.brake and o.owner==-1:
                b.pivot.rotation.y=lerp_angle(b.pivot.rotation.y,atan2(o.p.x-a.p.x,o.p.y-a.p.y),.84)
                b.trunk.position.y-=.104
                b.trunk.rotation.x+=.181
                for j in 2:b.arms[j].rotation.x=-.971
        if a.strike>0:
            var follow=sin(PI*a.strike/14.)
            b.trunk.rotation.y+=follow*.986
            b.arms[0].rotation.x-=follow*.576
            b.legs[1].position.z-=follow*.261
    for i in range(f.actors.size(),blades.size()):blades[i].visible=false

# Open square mesh. Scalloped flags on the rope dip under a landing.
func _barrier(s,ceramic=false):
    var m=Clay.new()
    for wall in s.fences:
        var a=wall.get_center()
        var vertical=wall.size.x<wall.size.y
        var d=Vector2.DOWN if vertical else Vector2.RIGHT
        var size=maxf(wall.size.x,wall.size.y)
        var ends=[view.pos(a-d*(size*.5-.055)),view.pos(a+d*(size*.5-.055))]
        for p in ends:
            m.rod(p,p+Vector3.UP*1.18,.093,BRASS if ceramic else RED)
            m.loop(p+Vector3.UP*.86,.11,.043,LEMON)
            m.oval(p+Vector3.UP*1.238,Vector3.ONE*.147,GOLD)
        var n=ceili(size/.32)
        for i in range(n+1):
            var v=ends[0].lerp(ends[1],float(i)/n)
            var tip=ends[0].lerp(ends[1],float(mini(i+1,n))/n)
            m.rod(v+Vector3.UP*.12,tip+Vector3.UP*.86,.017,SILVER if ceramic else MILK)
            m.rod(v+Vector3.UP*.86,tip+Vector3.UP*.12,.017,SILVER if ceramic else MILK)
            if i==n:continue
            m.rod(v+Vector3.UP*.92,tip+Vector3.UP*.92,.073,([BRASS,MILK] if ceramic else [RED,MILK])[i%2])
        m.rod(ends[0]+Vector3.UP*.121,ends[1]+Vector3.UP*.121,.049,BRASS if ceramic else BLUE)
    kit._batch(kit,m)

func _circus(s):
    _barrier(s)
    var base=Clay.new()
    var center=view.pos(Circus.AXLE)
    for k in [-1.,1.]:
        var foot=center+Vector3.BACK*k*.53
        base.box(foot+Vector3.UP*.072,Vector3(1.53,.14,.271),BRASS,.043)
        for d in [-1.,1.]:
            base.rod(foot+Vector3.RIGHT*d*.596,foot+Vector3.UP*.493,.102,RED)
        base.rod(foot+Vector3.UP*.433,foot+Vector3(0,.433,k*.229),.161,LEMON)
    base.rod(center+Vector3(0,.45,-.74),center+Vector3(0,.45,.73),.108,BRASS)
    kit._batch(kit,base)
    plank=kit._node(kit,center+Vector3.UP*.521)
    var m=Clay.new()
    m.box(Vector3.ZERO,Vector3(5.62,.177,1.212),BRASS,.045)
    m.box(Vector3.UP*.042,Vector3(5.69,.146,1.186),GOLD,.048)
    for i in 18:
        var x=(i-8.5)*.307
        m.box(Vector3(x,.129,0),Vector3(.304,.067,1.069),MILK if i%2==0 else LEMON,.016)
    for side in [-1.,1.]:
        var v=Vector3(1.969*side,.14,0)
        m.box(v,Vector3(1.65,.19,1.37),INK,.071)
        m.box(v+Vector3.UP*.05,Vector3(1.629,.197,1.343),SCARLET if side<0. else BLUE,.082)
        for dx in [-1.,1.]:
            m.box(v+Vector3(dx*.732,.139,0),Vector3(.068,.052,1.231),MILK,.022)
        Goods.star(m,v+Vector3.UP*.155,.52,LEMON)
    kit._batch(plank,m)
    for j in 2:
        var ball=Clay.new()
        ball.oval(Vector3.ZERO,Vector3.ONE*.223,SCARLET if j>0 else BLUE)
        ball.loop(Vector3.ZERO,.211,.024,MILK,Vector3(0,.245,.72))
        ball.loop(Vector3.ZERO,.211,.024,LEMON,Vector3(.7,.11,-.82))
        ball.oval(Vector3(.081,.173,.126),Vector3.ONE*.049,FOAM)
        clubs.append(kit._batch(kit,ball))

func _circus_live(f,_t):
    var st=f.show
    plank.rotation.z=st.angle
    for i in 2:
        var side=i*2.-1.
        var u=clampf((f.tick-st.balls[i])/52.,0.,1.)
        var flight=sin(PI*u)
        var height=.997+side*2.57*sin(st.angle)+flight*2.43
        var q=Circus.AXLE+Vector2(side*(2.57+.16*flight),-.579-.16*flight)
        clubs[i].position=view.pos(q,height)
        clubs[i].rotation.z=side*TAU*u
    for k in ["loot","weight"]:
        var o=f.items[k]
        if o.owner==-1 and not o.air and Circus.pad(o.p)!=0:
            view.props[k].position.y=.799+(o.p.x-Circus.AXLE.x)*sin(st.angle)
    for a in f.actors:
        if a.escaped or a.caught:continue
        var b=view.burglars[a.id]
        var h=0.
        if a.flying:
            var v=a.vault
            h=sin(PI*v)*1.457+(1.-v)*.776
            b.pivot.rotation.x=-TAU*smoothstep(.126,.877,v)
            b.pivot.position.z+=sin(PI*v)*.363
            b.pivot.position.y+=sin(PI*v)*.681
            view.cast.shadow(b,true,-h-sin(PI*v)*1.87)
        elif a.plank:
            h=.791+(a.p.x-Circus.AXLE.x)*sin(st.angle)
            b.trunk.rotation.z-=st.angle*.521
            b.mask.rotation.z+=st.angle*.75
        if f.tick-a.hop<=17:
            var dip=sin(PI*clampf((f.tick-a.hop)/17.,0.,1.))
            b.trunk.position.y-=.207*dip
            b.trunk.rotation.x+=.27*dip
        b.position.y+=h
        if a.hand!="":view.props[a.hand].position.y+=h

# The wet sheet opens into a quilted sail. Each strip bends separately.
func _roof():
    for i in 9:
        var m=Clay.new()
        var width=3.051/9.
        for j in 5:
            var q=Vector3(0,(j-2)*.286,0)
            var fabric=[RED,SCARLET,Color("f46c4f"),LEMON]
            var color=fabric[2 if (i+j)%2 else 1]
            if i in [0,8] or j in [0,4]:color=MILK if (i+j)%3 else RED
            m.box(q,Vector3(.091,.295,width+.032),color,.028)
            if j in [1,3] and i%2==1:m.box(q+Vector3(.013,0,0),Vector3(.107,.142,.151),LEMON,.019,Vector3(PI*.25,0,0))
        m.rod(Vector3(0,.699,-width*.57),Vector3(0,.699,width*.57),.038,BRASS)
        linen.append(kit._batch(kit,m))
    for i in 16:
        ribbon.append(kit._box(kit,Vector3.ZERO,Vector3.ONE,[GOLD,MILK,SCARLET][i%3]))
    bridle=kit._box(kit,Vector3.ZERO,Vector3.ONE,FOAM)
    for i in 18:
        var m=Clay.new()
        var color=[GOLD,MILK,Color("94dbeb"),Color("f17565")][i%4]
        if i%6==0:
            m.box(Vector3.ZERO,Vector3(.179,.063,.361),color,.029)
            m.box(Vector3(-.044,0,.122),Vector3(.257,.062,.156),color,.048)
            m.box(Vector3(0,.001,-.109),Vector3(.183,.067,.049),FOAM)
        else:
            m.box(Vector3.ZERO,Vector3(.125,.017,.211),color,.006)
        pennants.append(kit._batch(kit,m))

func _roof_live(f,t):
    var st=f.show
    var gust=st.wind
    var q=f.items.sheet
    var model=view.props.sheet
    var rise=q.owner>=0 or (q.get("fold",0)>f.tick and not q.air)
    model.get_node("Model").visible=not rise
    for i in linen.size():
        var tile=linen[i]
        tile.visible=rise
        if not rise:continue
        var k=(i-4)/4.
        var top=1.-k*k
        var center=view.pos(q.p,1.169 if q.owner>=0 else .762)
        var bend=gust.x*(.269*top+.053*cos(t*7.+i*.648))
        tile.position=center+Vector3(-.698+bend-.867*k,.099*sin(i*.75-t*5.)-.065*top,k*1.329)
        tile.scale=Vector3(1.,1.087,1.243)
        tile.rotation=Vector3(-.041*k,-.581-.192*k*gust.x,.513+.141*gust.x+.036*sin(5.*t+i))
    var o=f.items.loot
    var kite=view.props.loot
    var cover=st.lee or not preload("res://updraft.gd").WALL.has_point(o.p)
    var flow=Vector2(gust.x,gust.y)
    var direction=Vector2(-flow.x,.311).normalized()
    var flutter=sin(t*9.17)
    var strength=absf(gust.x)*(.17 if cover else 1.)
    var yaw=atan2(-direction.x,-direction.y)
    var altitude=.163+strength*.238
    if o.owner>=0:
        var a=f.actors[o.owner]
        var b=view.burglars[o.owner]
        var off=flow*(.757+st.draft*.87)
        var hand=b.position+view.pos(a.dir*.534,.931)
        var tip=b.position+view.pos(off+Vector2(.265,-.31),1.498+strength*(.578+.217*flutter))
        kite.position=tip
        view._line(bridle,hand,tip+Vector3.UP*.295,.023)
        b.trunk.rotation.z-=.267*a.pull.x/8.8
        b.mask.rotation.z+=.35*a.pull.x/8.8
        b.arms[1].rotation.x=-1.958
    elif not o.air:
        kite.position.y=altitude
    bridle.visible=o.owner>=0
    if o.air:
        yaw=atan2(-o.vel.x,-o.vel.y)
        kite.rotation.z=.167*flutter
    else:kite.rotation.z=.159*flutter*strength
    kite.rotation.y=yaw
    kite.rotation.x=.21+.08*flutter+.108*strength
    var tail=kite.position+kite.basis*Vector3(0,.268,.948)
    for i in ribbon.size():
        var k=i/16.
        var phase=t*8.3-i*.542
        var in_air=clampf(kite.position.y,0.,1.)
        var flutter_dir=Vector3(flow.x*.123,.043*cos(phase)-.041*in_air,.047*sin(phase))
        var next=tail+flutter_dir+Vector3(kite.basis.z.x,0.,kite.basis.z.z)*.061
        next.y=maxf(.05,next.y)
        view._line(ribbon[i],tail,next,.054 if i%3 else .097)
        tail=next
    # Lost socks and leaves in the same air current as the kite.
    var sweep=st.sweep
    for i in pennants.size():
        var p=pennants[i]
        var age=f.tick+i*119.
        var pos_x=fposmod(11.56+i*4.723+sweep*.129,25.6)-12.8
        var pos_z=-4.83+fposmod(i*1.531,3.12)+.296*sin(.046*age)
        var k=smoothstep(-12.8,-11.,pos_x)*(1.-smoothstep(11.,12.8,pos_x))
        if rise and (pos_x-q.p.x)*signf(gust.x)>-.55 and absf(pos_x-q.p.x)<5.9 and absf(pos_z-q.p.y)<1.86:k*=.18
        p.position=Vector3(pos_x,.289+.153*(i%6)+.298*sin(age*.063),pos_z)
        p.scale=Vector3.ONE*maxf(.005,k)
        p.rotation=Vector3(age*.094,age*.053,age*.081)
