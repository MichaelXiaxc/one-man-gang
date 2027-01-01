extends "res://rules.gd"
## A sheet of ice is held to the jetty on the right. Feet and wheels
## propagate cracks. After it calves, all impulses act at their contact
## points, and the crew rides the same rotating body as the cargo.
const HARBOUR=Rect2(-8.,-5.2,17.,9.65)
const PLATE=Rect2(-1.6,-5.2,10.6,3.84)
const SPLITS=[3.38,5.91]
const DEPTH=6
const SOCKET=Vector2(1.12,-2.83)
const TROLLEY=Vector2(7.57,-2.77)
const JET=Vector2(-5.39,4.686)
const TIMBER=-2.29
const FENDER=Rect2(-8.,-2.53,.48,5.86)
const EPS=.139
const CURRENT=Vector2(-1.13,1.21)

static func crack(i,j):
    return Vector2(SPLITS[i]+sin(j*2.39+i*3.14)*.156,PLATE.position.y+(j+.5)*PLATE.size.y/DEPTH)
static func to_local(st,p):
    return (p-st.ice).rotated(-st.yaw)
static func to_world(st,p):
    return st.ice+p.rotated(st.yaw)
static func aboard(st,p,pad=0.):
    if st.split<0:return false
    var q=to_local(st,p).abs()
    return q.x<st.radius.x+pad and q.y<st.radius.y+pad
static func shelf(st,p,pad=0.):
    if not PLATE.grow(pad).has_point(p):return false
    if st.split<0:return true
    return p.x>SPLITS[st.split]-pad
static func wet(st,p):
    return HARBOUR.grow(-.028).has_point(p) and not shelf(st,p) and not aboard(st,p)

func begin(s):
    var o=s.items.loot
    o.fixed=true
    o.p=SOCKET
    o.height=.19
    var c=s.items.cart
    c.p=TROLLEY
    c.hidden=false
    s._item("pump","hose",JET)
    s.items.pump.yaw=-.953
    s.show.merge({"split":-1,"detached":-300,"ice":PLATE.get_center(),"radius":PLATE.size*.5,
        "mass":1.,"yaw":0.,"spin":0.,"v":Vector2.ZERO,"socket":SOCKET,"cracks":[],"crunch":-88,
        "crasher":-1,"load":0.,"ripple":Vector2.ZERO,"rattled":-53,"shore":{},"hitbank":Vector2.INF,"timber":false,"hit_t":-300,"hull":0.,"hammer":-98,
        "spark":Vector2.ZERO,"current":CURRENT,"hits":0,"launched":-98,"tap":Vector2.ZERO,
        "cart":-1,"cored":false,"force":0.,"toll":0,"path":0.,"count":0,"help":[],
        "jets":[],"from":Vector2.ZERO,"tip":Vector2.ZERO,"nozzle":Vector2.UP,"wet":0,"line":-99,
        "untied":-1,"spot":-99,"chop":Vector2.ZERO,"deep":-1,"bob":0.,"jet_on":-400,
        "barge":[],"moor":-100,"bank":0,"recovered":-1,"pocket":Vector2.ZERO,"flood":-80})
    for i in 2:
        var row=[]
        for j in DEPTH:row.append(-999)
        s.show.cracks.append(row)
    for a in s.actors:
        a.onice=false
        a.patrol=-99
        a.foot=0.

func floor_at(s,p,r):
    var st=s.show
    if not HARBOUR.grow(-.026).has_point(p) or p.x< -7.28 and p.y>3.82:return true
    return shelf(st,p,.025) or aboard(st,p,.067) or r<=.021 and aboard(st,p,.124)

func ready(s):return s.show.cored

func _shore(s,a):
    var st=s.show
    if a.vault>0. or not aboard(st,a.p,.081):return Vector2.INF
    for i in 12:
        var p=a.p+a.dir*(.53+float(i)*.171)
        if HARBOUR.grow(.12).has_point(p):continue
        if s.can_move(p,.32):return p
    return Vector2.INF

func handle(s,a):
    if _shore(s,a)!=Vector2.INF:return "land"
    return ""

func use(s,a,c):
    if not c.use or c.target!="land":return false
    var p=_shore(s,a)
    if p==Vector2.INF:return true
    a.start=a.p
    a.land=p
    a.vault=.001
    a.launch=s.tick
    a.springboard=-1
    _thrust(s,a.p,-a.dir*1.23,a.id)
    s.event("boost",a.p,a.id)
    return true

func _chip(s,p,id,impulse=false):
    var st=s.show
    if st.split>=0 or not PLATE.grow(.51).has_point(p):return
    for i in 2:
        if absf(p.x-SPLITS[i])>1.19:continue
        var count=0
        var row=st.cracks[i]
        for j in DEPTH:
            var q=crack(i,j)
            if row[j]<0 and p.distance_to(q)<(.977 if impulse else .647):
                row[j]=s.tick
                st.chop=q
                if s.tick-st.crunch>9:
                    st.crunch=s.tick
                    s.event("icehit",q,id)
            if row[j]>=0:count+=1
        if count>=DEPTH:
            _calve(s,i,id)
            break

func _calve(s,index,id):
    var st=s.show
    st.split=index
    st.untied=id
    st.detached=s.tick
    st.radius=Vector2((SPLITS[index]-PLATE.position.x)*.5,PLATE.size.y*.5)
    st.ice=PLATE.position+st.radius
    st.socket=SOCKET-st.ice
    st.mass=st.radius.x/2.49
    st.v=Vector2(-.19,.363)
    st.spin=.018
    s.event("shatter",Vector2(SPLITS[index],st.ice.y),id)

func _thrust(s,p,v,id):
    var st=s.show
    var force=(v/st.mass).limit_length(12.)
    st.v=(st.v+force).limit_length(9.7)
    st.spin=clampf(st.spin+(p-st.ice).cross(force)*2.16/st.radius.length_squared(),-1.94,1.94)
    if not st.help.has(id):st.help.append(id)

func can_shove(s,a):
    if a.hand!="" or s.near_cart(a):return false
    var st=s.show
    if st.split<0:
        for i in 2:
            if absf(a.p.x-SPLITS[i])<1.05 and PLATE.grow(.728).has_point(a.p):return true
        return false
    return aboard(st,a.p,1.45)

func shove(s,a):
    var st=s.show
    if not can_shove(s,a):return false
    if st.split<0:
        _chip(s,a.p+a.dir*.383,a.id,true)
        s.event("icehit",a.p,a.id)
        return true
    var riding=aboard(st,a.p,.076)
    var heading=a.dir if riding else a.p.direction_to(st.ice)
    var arm=a.p+a.dir*.831
    _thrust(s,arm,heading*(2.08 if riding else 4.56),a.id)
    st.ripple=arm
    st.rattled=s.tick
    a.patrol=s.tick
    s.event("splash",arm,a.id)
    return true

func pickup(s,a,k):
    if k=="loot":
        if s.items.loot.fixed:return false
        if s.items.loot.air>0:s.show.recovered=a.id
    if k=="pump":
        s.show.jet_on=s.tick
        s.event("splash",a.p,a.id)
    return true

func thrown(s,a,k,_forced):
    if k=="pump":
        s.show.nozzle=a.dir
        s.items.pump.yaw=atan2(a.dir.x,a.dir.y)
        s.show.jet_on=s.tick
func can_catch(s,a,o):return o.kind!="ivory" or s.tick-s.show.launched>7

func lands(s,key,o):
    if wet(s.show,o.p):
        o.height=.0
        o.vel=Vector2.ZERO
        if key=="loot":s.show.flood=s.tick
        s.event("splash",o.p,o.src)
        return true
    return false

func speed(s,a,v):
    if a.hand=="loot" and not a.dash:return v/.785
    return v

func _pump(s):
    var st=s.show
    var g=s.items.pump
    st.wet=0
    if g.air or wet(st,g.p):return
    if g.owner>=0:
        var a=s.actors[g.owner]
        g.p=a.p
        g.src=g.owner
        st.nozzle=a.dir
    elif g.src<0 or s.tick-st.jet_on>221:return
    var d=st.nozzle
    st.wet=1
    st.from=g.p+d*.92
    st.tip=st.from+d*6.8
    if st.split<0:return
    var rider=aboard(st,g.p,.077)
    if rider:
        _thrust(s,g.p,-d*8.73*s.DT,g.src)
        if not st.jets.has(g.src):st.jets.append(g.src)
    else:
        for k in 30:
            var at=st.from+d*(k/29.)*6.8
            if aboard(st,at,.19):
                st.tip=at
                st.line=s.tick
                _thrust(s,at,d*13.31*s.DT,g.src)
                if not st.jets.has(g.src):st.jets.append(g.src)
                break
    if (rider or st.line==s.tick) and s.tick%42==0:s.event("splash",st.tip,g.src)

func cart_motion(s,c):
    if c.vel.length_squared()<.03:
        if wet(s.show,c.p) and s.show.cart>=0:
            c.p.x=SPLITS[s.show.split]+.326
        return true
    var st=s.show
    var was=c.p
    var p=was+c.vel*s.DT
    c.yaw=atan2(c.vel.y,-c.vel.x)
    if st.split<0:_chip(s,p,c.src,true)
    if st.split>=0 and st.cart<0 and aboard(st,p,.42):
        st.cart=c.src
        st.hammer=s.tick
        _thrust(s,p,c.vel*1.13,c.src)
        c.vel=Vector2.ZERO
        c.p.x=SPLITS[st.split]+.237
        st.spark=p
        s.event("icehit",p,c.src)
        return true
    if wet(st,p) or not s.can_move(p,.34):
        c.vel=Vector2.ZERO
        s.event("squash",was,c.src)
    else:
        c.p=p
        c.vel=c.vel.move_toward(Vector2.ZERO,5.14*s.DT)
    return true

func _impact(s,p,n,hard):
    var st=s.show
    var r=p-st.ice
    var speed=-(st.v+Vector2(-r.y,r.x)*st.spin).dot(n)
    if speed<.09:return
    var impulse=speed*(1.03 if hard else 1.68)/(1.+pow(r.cross(n),2.)*1.85/st.radius.length_squared())
    st.v+=n*impulse
    st.spin=clampf(st.spin+r.cross(n*impulse)*1.85/st.radius.length_squared(),-1.76,1.76)
    # Spray is shared by paddles and impacts. Only the same contact at
    # the same bank can debounce a strike against that bank.
    var bank=Vector3(n.x,n.y,float(hard))
    if speed<1.16 or s.tick-st.shore.get(bank,-63)<9:return
    st.shore[bank]=s.tick
    st.hitbank=p
    st.timber=hard
    st.hit_t=s.tick
    st.hull=speed
    st.ripple=p
    st.rattled=s.tick
    if not hard:
        st.toll+=1
        s.event("squash",p)
        return
    s.event("icehit",p)
    st.hits+=1
    st.force=maxf(st.force,speed)
    st.load+=speed
    if st.cored or (speed<4.07 and st.load<7.94):return
    var o=s.items.loot
    st.cored=true
    st.launched=s.tick
    st.tap=p
    o.fixed=false
    o.air=32
    o.p=to_world(st,st.socket)
    o.src=-4
    o.height=.92
    var aim=p-n*1.221
    # The strike sends the tusk toward the impact edge, carrying a
    # fraction of the velocity tangential to the bank.
    o.vel=((aim-o.p)*1.895+(st.v-n*st.v.dot(n))*.17).limit_length(12.88)
    s.event("shatter",o.p)
    s.event("spring",p)

func _rigid(s):
    var st=s.show
    var pos=st.ice
    var yaw=st.yaw
    var t=s.tick
    var units=[]
    var items=[]
    var o=s.items.loot
    for a in s.actors:
        if a.vault>0.:continue
        if not a.escaped and not a.caught and aboard(st,a.p,.072):
            units.append([a,to_local(st,a.p)])
            st.count+=1
    for k in ["pump","cart","loot"]:
        var obj=s.items[k]
        if obj.owner<0 and not obj.air and not obj.get("fixed",false) and aboard(st,obj.p,-.037):
            items.append([obj,to_local(st,obj.p)])
    var current=CURRENT+Vector2(-.29,.224)*sin(t*.038)
    st.v=st.v.lerp(current,.0064)
    st.spin*=.9881
    st.yaw+=st.spin*s.DT
    st.ice+=st.v*s.DT
    # Resolve the four extreme support points against the quay.
    for axis in [Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,Vector2.UP]:
        var edge=-8. if axis.x>.1 else -9. if axis.x<-.1 else -5.2 if axis.y>0. else -4.45
        var contact=Vector2.ZERO
        var depth=0.
        for i in [-1.,1.]:
            for j in [-1.,1.]:
                var p=to_world(st,Vector2(i,j)*st.radius)
                var overlap=edge-p.dot(axis)
                if overlap>depth:
                    depth=overlap
                    contact=p
        if depth<=0.:continue
        st.ice+=axis*depth
        var hard=axis.x>.1 and contact.y>FENDER.position.y and contact.y<FENDER.end.y or axis.y<-.1 and contact.x<TIMBER
        _impact(s,contact+axis*depth,axis,hard)
    # The remaining shelf still has an inside edge.
    if st.ice.y<PLATE.end.y+st.radius.y*.75:
        var e=SPLITS[st.split]
        var x=st.ice.x+absf(cos(st.yaw))*st.radius.x+absf(sin(st.yaw))*st.radius.y
        if x>e:
            st.ice.x-=x-e
            if st.v.x>0.:st.v.x*=-.517
    st.path+=pos.distance_to(st.ice)
    if st.v.length()>1.41 and t%5==0:
        st.barge.append(Vector3(st.ice.x,st.yaw,st.ice.y))
        if st.barge.size()>8:st.barge.pop_front()
    for pair in units:
        var a=pair[0]
        var dest=to_world(st,pair[1])
        a.p=dest
        if a.hand!="":s.items[a.hand].p=dest
    for pair in items:
        var obj=pair[0]
        obj.p=to_world(st,pair[1])
        obj.yaw+=st.yaw-yaw
        if obj.kind=="hose":st.nozzle=st.nozzle.rotated(st.yaw-yaw)
    if o.fixed:
        o.p=to_world(st,st.socket)
        o.yaw=st.yaw

func move(s,_orders):
    var st=s.show
    for a in s.actors:
        if a.escaped or a.fallen:continue
        if st.split<0:_chip(s,a.p,a.id)
    _pump(s)
    if st.split>=0:_rigid(s)
    for a in s.actors:
        if a.hand!="":s.items[a.hand].p=a.p
        a.onice=not a.vault and (aboard(st,a.p,.071) or shelf(st,a.p,.052))
    for k in ["loot","pump"]:
        var x=s.items[k]
        if x.air or x.owner>=0 or x.get("fixed",false):continue
        if wet(st,x.p):
            var p=x.p
            var target=Vector2(-8.42,p.y) if p.x<-5.17 else Vector2(p.x,4.72)
            x.p=p.move_toward(target,s.DT*1.61)

func badge(s):
    var st=s.show
    return st.cored and st.untied!=st.cart and st.cart>=0 and st.recovered>=0
func note(s):
    var st=s.show
    if st.cart>=0:return "港务局正在调查，为什么一艘破冰船会有四个超市脚轮。"
    if st.jets.size():return "船长把水枪登记成了舷外发动机。"
    return "码头工人坚称，冰块是自己开过来的。"
