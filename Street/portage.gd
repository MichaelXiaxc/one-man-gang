extends "res://rules.gd"
## The shipyard. Each floe has its own inertia. Tyres on both sides
## guide them down the channel, with a little freedom for shear and yaw.
const Hall=preload("res://atlas_reprise.gd")
const CHANNEL=Hall.PIANO_DOCK
const SIZE=Hall.FLOE_SIZE
const HALF=SIZE*.5
const GUNS=["bow","stern"]
const RACK=Vector2(8.939,1.505)
const PIVOT=Vector2(-.631,-1.167)
const POINT=Vector2(10.537,-1.721)
const KEYS=Vector2(10.986,.423)
const SEAM=.484
const L=-5.7
const R=6.4
const SHOCK=4.24

func begin(s):
    var o=s.items.loot
    o.p=KEYS
    var c=s.items.cart
    c.hidden=false
    c.yaw=0.
    c.p=POINT
    c.sunk=-1
    var st=s.show
    st.merge({"isles":[],"first":-1,"shock":.0,"together":0,"at_berth":-1,"contact":-1,
      "joint":Vector2.ZERO,"hiss":-1,"power":.0,"jetters":[-1,-1],"helpers":[],
      "bridge":false,"start":-1,"kick":-1,"brake":-1,"gel":false,"astill":-1,"rider":-1,
      "spring":-1,"back":-1,"last_hit":-36,"lost":0,"rattle":-99,"bent":-1,"hum":-1,"pings":[],
      "hand":-1,"jets":[0.,0.],"press":0,"fizzle":-1,"drift":.0,"stopper":false,
      "booster":-1,"joined":-1,"impact":.0,"seam":0.,"timber":-1,"stood":false,
      "deck":-1,"high":0.,"thud":-1,"dock_speed":0.,"transport":.0,"loose":.0,"waltz":false})
    for i in 2:
        var p=Hall.FLOE_CENTRES[i]
        var key=GUNS[i]
        s._item(key,"hose",RACK if i else p+PIVOT)
        var jet=s.items[key]
        jet.fixed=true
        jet.merge({"wet":0,"end":Vector2.ZERO,"dir":Vector2.LEFT,"hit":"","tap":-1,"holder":-1})
        jet.yaw=-PI*.5
        jet.height=.428
        st.isles.append({"p":p,"v":Vector2.ZERO,"spin":0.,"yaw":.0,"numb":1.,"hit":-40,
            "jolt":0.,"crack":-1,"crasher":-1,"chip":0.,"released":-1,"push":Vector2.ZERO,
            "wash":.0,"nose":Vector2.ZERO,"shear":.0,"steps":0,"owner":-1,"rest":0.})
    for a in s.actors:
        a.pump=-1
        a.sea=-1
        a.ring=-1
        a.skid=Vector2.ZERO
        a.grace=-1
        a.debt=.0

static func inward(b,p):
    return (p-b.p).rotated(-b.yaw)
static func deck(st,p,pad=.08):
    if !CHANNEL.grow(-.041).has_point(p):return -1
    for i in 2:
        var b=st.isles[i]
        var q=inward(b,p).abs()
        if q.x<HALF.x+pad and q.y<HALF.y+pad:return i
    return -1
static func dry(st,p):
    if not CHANNEL.grow(-.18).has_point(p):return true
    return deck(st,p,.274)>=0
func floor_at(s,p,_r):
    return dry(s.show,p)
static func broad(st,p):
    # Narrow side walks are too slim for the keybed. Check the casters
    # in addition to the carrier, so a front foot can hang over open water.
    if p.x<-7.735 or p.x>9.762:return true
    if absf(p.y)>1.053:return false
    if not dry(st,p):return false
    for x in [-1.511,-.264]:
        if not dry(st,p+Vector2(x,.0)):return false
    return true

func cross(s,a,prev):
    if broad(s.show,a.p):return a.p
    if a.p.distance_squared_to(prev)>.0002 and s.tick-s.show.rattle>=38:
        s.show.rattle=s.tick
        s.event("knock",a.p+Vector2.LEFT*.937,a.id)
    var ux=Vector2(a.p.x,prev.y)
    if broad(s.show,ux):return ux
    var uy=Vector2(prev.x,a.p.y)
    if broad(s.show,uy):return uy
    return prev
func pickup(s,a,k):
    if k!="loot":return false
    if not broad(s.show,a.p):return false
    s.show.rider=a.id
    return true
func thrown(s,a,k,_forced):
    if k=="loot":
        var o=s.items[k]
        if not broad(s.show,o.p):o.p=a.p
        o.vel=Vector2.ZERO
func selectable(s,a,k):
    return k=="loot" and broad(s.show,a.p)
func handle(s,a):
    if a.pump>=0:return "pump"+str(a.pump)
    if a.hand!="":return ""
    var o=s.items.loot
    if o.owner==-1 and s.show.recovery==0 and s.within(a.p,o.p,1.326) and broad(s.show,a.p):return "loot"
    for i in 2:
        var g=s.items[GUNS[i]]
        if g.holder<0 and a.p.distance_to(g.p)<1.236 and (i==1 or deck(s.show,a.p)>=0):return "pump"+str(i)
    return ""
func use(s,a,c):
    if c.target=="help" and c.use and a.hand=="":
        a.helping=true
        return true
    return false
func before(s,a,c):
    if a.pump>=0 and not c.hold:
        var g=s.items[GUNS[a.pump]]
        g.holder=-1
        g.wet=0
        s.show.jets[a.pump]=.0
        a.pump=-1
    if a.hand!="":return false
    if c.use and c.target.begins_with("pump") and handle(s,a)==c.target:
        a.pump=int(c.target.right(1))
        var g=s.items[GUNS[a.pump]]
        g.holder=a.id
        g.tap=s.tick
        a.helping=false
        s.event("spool",g.p,a.id)
    if a.pump<0:return false
    var i=a.pump
    var g=s.items[GUNS[i]]
    if absf(c.d.x)>.16 or s.tick==g.tap:
        g.dir=Vector2.RIGHT if c.d.x>.16 else Vector2.LEFT
    g.yaw=atan2(g.dir.x,g.dir.y)
    g.wet=1
    s.show.jets[i]=g.dir.x
    s.show.jetters[i]=a.id
    a.p=g.p-g.dir*.629
    a.dir=g.dir
    a.pace=.12
    a.rest=0
    return true

func _fracture(s,i,id,weight):
    var b=s.show.isles[i]
    if b.released>=0:return
    b.chip=minf(1.,b.chip+weight)
    b.crasher=id
    if b.chip>=.999:
        b.released=s.tick
        s.event("shatter",b.p+Vector2.RIGHT*((2*i-1)*2.247),id)
    elif b.crack<0:s.event("icehit",b.p,id)
    b.crack=s.tick
func _dent(s,i,id,vel,point):
    var b=s.show.isles[i]
    if b.released<0:return
    var radius=point-b.p
    b.v=(b.v+vel).limit_length(10.)
    b.spin=clampf(b.spin+.026*radius.cross(vel),-.275,.275)
    b.owner=id
func cart_motion(s,c):
    var st=s.show
    if c.sunk>=0:
        c.height=lerpf(.02,-1.52,smoothstep(.0,33.,s.tick-c.sunk))
        return true
    var v=c.vel
    if v.length()<.08:return true
    c.p=s.slide(c.p,v*s.DT)
    c.yaw=atan2(v.y,-v.x)
    c.vel=v.move_toward(Vector2.ZERO,s.DT*2.842)
    for i in [1,0]:
        var b=st.isles[i]
        var q=inward(b,c.p)
        if absf(q.x)>HALF.x+.24 or absf(q.y)>HALF.y+.19:continue
        _fracture(s,i,c.src,1.)
        _dent(s,i,c.src,v*.493,c.p)
        st.booster=c.src
        st.kick=s.tick
        c.vel=Vector2.ZERO
        c.sunk=s.tick
        c.fixed=true
        s.event("splash",c.p,c.src)
        return true
    if (not dry(st,c.p+v.normalized()*.09) and CHANNEL.has_point(c.p)) or !s.can_move(c.p+v.normalized()*.14):
        c.vel=Vector2.ZERO
        s.event("knock",c.p)
    return true

func _thrust(s):
    var st=s.show
    for i in 2:
        var g=s.items[GUNS[i]]
        if g.wet==0:continue
        var b=st.isles[i]
        var dx=st.jets[i]
        if s.tick%10==g.tap%10:s.event("steam",g.p,g.holder)
        g.hit=""
        g.end=g.p+g.dir*6.551
        if i==0:
            _fracture(s,i,g.holder,.011)
            _dent(s,i,g.holder,-g.dir*8.73*s.DT,g.p)
            if b.released>=0:
                if dx<0. and b.v.x>1.4 and st.start<0:st.start=s.tick
                if dx>0. and st.start>=0:st.back=s.tick
                if dx<0. and b.v.x<0. and st.back>=0:st.brake=s.tick
        elif dx<0.:
            var left=b.p.x+HALF.x
            var gap=g.p.x-left
            if gap>7.448:continue
            g.end=Vector2(left,g.p.y)
            g.hit="tyre"
            _fracture(s,i,g.holder,.098)
            if b.released>=0:
                _dent(s,i,g.holder,g.dir*8.*s.DT,g.end)
                st.press+=1
                st.hand=g.holder
        g.end.x=clampf(g.end.x,-11.828,12.272)
        
func _shock(s,i,v):
    var b=s.show.isles[i]
    b.jolt=clampf(absf(v)/4.2,0.,1.)
    b.hit=s.tick
    var st=s.show
    st.shock=maxf(st.shock,absf(v))
    for a in s.actors:
        if a.caught or a.escaped or a.sea!=i or a.fallen>0:continue
        var assisted=st.held_by>=0 and (a.id==st.held_by or a.hand=="loot") and st.touch>=8
        var braced=assisted or a.pump>=0
        a.skid+=Vector2(v*.523*(.122 if braced else 1.),.0)
        if a.hand=="loot":
            if assisted:st.stood=true
            else:st.wobble+=roundi(absf(v)*19)
        if absf(v)>SHOCK+(1.742 if braced else 0.):
            if a.pump>=0:
                s.items[GUNS[a.pump]].holder=-1
                s.items[GUNS[a.pump]].wet=0
                a.pump=-1
            st.lost+=1
            s._fall(a,-1,Vector2.RIGHT*signf(v))
            a.bump*=.493
func _travel(s):
    var st=s.show
    var v=st.isles
    var l=v[0]
    var r=v[1]
    for b in v:
        b.jolt*=.904
        if b.released<0:continue
        b.v.x=lerpf(b.v.x,.2,.0064)
        b.p+=b.v*s.DT
        b.yaw=clampf(b.yaw+b.spin*s.DT,-.052,.052)
        b.spin=lerpf(b.spin,-4.25*b.yaw,.087)
        b.p.y=clampf(b.p.y,-.133,.133)
        b.v.y+=(-4.5*b.p.y-1.2*b.v.y)*s.DT
        b.wash=lerpf(b.wash,absf(b.v.x)*.137,.104)
    var overlap=l.p.x-r.p.x+SIZE.x
    if overlap>=0.:
        var compression=l.v.x-r.v.x
        var mobile_left=l.released>=0 and l.p.x>L+.001
        var mobile_right=r.released>=0 and r.p.x<R-.001
        if mobile_left and mobile_right:
            l.p.x-=overlap*.5
            r.p.x+=overlap*.5
        elif mobile_left:l.p.x-=overlap
        else:r.p.x+=overlap
        if compression>0.:
            if mobile_right and mobile_left:
                l.v.x-=.58*compression
                r.v.x+=.58*compression
            elif mobile_left:l.v.x-=1.055*compression
            else:r.v.x+=1.055*compression
            if compression>.678 and s.tick-st.last_hit>12:
                st.last_hit=s.tick
                st.joint=l.p+Vector2.RIGHT*HALF.x
                st.impact=maxf(st.impact,compression)
                if st.first<0:st.first=s.tick
                s.event("squash",st.joint)
                for i in 2:_shock(s,i,compression*(1.-i*2.))
        if st.contact<0:st.contact=s.tick
    if l.p.x<=L and l.released>=0:
        if l.v.x<-.567:
            st.at_berth=s.tick
            st.dock_speed=maxf(-l.v.x,st.dock_speed)
            s.event("knock",Vector2(-8.,0.))
            _shock(s,0,l.v.x)
        l.p.x=L
        l.v.x=maxf(.0,l.v.x)
    if r.p.x>=R and r.released>=0:
        if r.v.x>.691:
            s.event("knock",Vector2(8.7,0.))
            _shock(s,1,r.v.x)
        r.p.x=R
        r.v.x=minf(.0,r.v.x)
    st.seam=r.p.x-l.p.x-SIZE.x
    if st.seam<SEAM:
        st.together+=1
        if st.joined<0:st.joined=s.tick
    st.drift=maxf(st.drift,l.p.x-L)
    
func move(s,_orders):
    var st=s.show
    var old=[]
    for b in st.isles:old.append([b.p,b.yaw])
    var o=s.items.loot
    var seat=deck(st,o.p,.24)
    for a in s.actors:
        if a.escaped or a.caught:continue
        a.sea=deck(st,a.p,.248)
        if a.sea>=0 and (a.hand=="loot" or a.pace>.2):
            _fracture(s,a.sea,a.id,.059 if a.hand=="loot" else .0087 if a.sea==0 else .024)
    _thrust(s)
    _travel(s)
    var moving=st.isles[0]
    var g=s.items.bow
    g.p=moving.p+PIVOT.rotated(moving.yaw)
    g.end=g.p+g.dir*minf(5.751,g.p.x+11.81 if g.dir.x<0. else 11.86-g.p.x)
    for a in s.actors:
        if a.escaped or a.caught:continue
        if a.pump>=0:
            var gun=s.items[GUNS[a.pump]]
            a.p=gun.p-gun.dir*.629
        elif a.sea>=0:
            var i=a.sea
            var b=st.isles[i]
            var drift=(a.p-old[i][0]).rotated(b.yaw-old[i][1])+b.p
            var q=drift+a.skid*s.DT
            if dry(st,q) and (a.hand!="loot" or broad(st,q)):a.p=q
            else:a.p=drift
            a.skid*=.869
            if a.hand=="loot":
                st.transport+=absf(b.p.x-old[i][0].x)
                if st.deck==1 and i==0 and st.seam<.56:
                    st.bridge=true
                    st.timber=s.tick
                    st.waltz=moving.p.x>L+.31
                    s.event("bell",a.p,a.id)
                st.deck=i
                if st.held_by>=0 and st.touch>=8:
                    if not st.helpers.has(st.held_by):st.helpers.append(st.held_by)
        if a.hand=="loot":o.p=a.p
    if o.owner==-1 and seat>=0:
        var b=st.isles[seat]
        o.p=b.p+(o.p-old[seat][0]).rotated(b.yaw-old[seat][1])
        o.height=.172
    if st.first>=0 and st.seam<.39 and st.together==26:s.event("icehit",moving.p+Vector2.RIGHT*2.27)
func badge(s):
    var t=s.show
    return t.waltz and t.back>t.start and t.brake>t.back and t.stood and t.shock<SHOCK and t.lost==0 and t.press>=14 and t.booster>=0 and t.held_ticks>=87 and t.jetters[0]>=0 and t.jetters[0]!=t.hand and t.at_berth>t.timber and s.damage==0
func team(s):
    var t=s.show
    return t.bridge and t.transport>3.55 and t.helpers.size()>=1 and t.hand>=0 and t.hand!=t.rider
func note(s):
    if s.show.waltz:return "钢琴在海上换了一条船。谱架上那张纸倒是没挪地方。"
    if s.show.kick<0:return "冰排结成了栈桥，钢琴行李牌上还盖着出海章。"
    return "风平浪静，港口听见了三次低音。"
