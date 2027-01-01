extends "res://rules.gd"
## A pair of sprung showcases. The two nose buffers drive the flip-up
## velvet tray. There is no timer, role assignment or scripted hit point.
const TRACK=-4.72
const HOME=5.36
const STOP=8.73
const PLATE=.761
const NOSE=1.026
const DEPTH=.672
const CONTACT=2.*NOSE
const CAM=7.28
const POLISH=3750

func layout(s):
    s.fences=[Rect2(-3.06,-2.25,10.48,.37),Rect2(-2.09,-1.88,.36,4.51),Rect2(-7.32,2.63,5.59,.37)]
    s.shelves=[Rect2(-7.32,-2.21,4.26,1.16),Rect2(-1.73,2.32,4.57,1.16),Rect2(2.84,2.32,4.58,1.16)]
    return Vector2(HOME,TRACK)

func begin(s):
    var st=s.show
    st.merge({"cabs":[],"pushed":[],"impact":0.,"compression":0.,"clash":-90,"point":0.,"up":-100,
        "flight":Vector2.ZERO,"first":-1,"crew_at_launch":[],"exchange":false,"caught_star":false,"chip":-1,"chip_at":Vector2.ZERO})
    for k in [-1.,1.]:
        st.cabs.append({"x":k*HOME,"v":0.,"k":k,"src":-1,"hold":-1,"gap":0.,"hit":-70,
            "kick":-50,"tap":-90,"old":k*HOME})
    for a in s.actors:a.draw=-1
    var o=s.items.loot
    o.fixed=true
    o.height=PLATE

static func cab_pos(b):
    return Vector2(b.x,TRACK)

func floor_at(s,p,r):
    if absf(p.y-TRACK)>=DEPTH+r or not s.show.has("cabs"):return true
    for b in s.show.cabs:
        if absf(p.x-b.x)<NOSE+r:return false
    return true

func _close(s,a):
    if a.hand!="" or absf(a.p.y-TRACK)>1.26 or not s.show.has("cabs"):return -1
    var gap=2.27
    var near=-1
    for j in 2:
        var b=s.show.cabs[j]
        var d=a.p.distance_to(cab_pos(b))
        if d<gap:
            gap=d
            near=j
    return near

func handle(s,a):
    if a.get("draw",-1)>=0:return "draw"
    var o=s.items.loot
    if a.hand=="" and not o.get("fixed",false) and o.owner<0 and not o.air and s.within(a.p,o.p,1.56):return "loot"
    var j=_close(s,a)
    if j>=0 and s.show.cabs[j].hold<0:return "draw"
    return ""

func use(s,a,c):
    if not c.use or c.target!="draw":return false
    var j=_close(s,a)
    if j>=0 and a.draw<0:
        var b=s.show.cabs[j]
        if b.hold<0:
            a.draw=j
            b.hold=a.id
            b.gap=b.x-a.p.x
            b.v=0.
            s.event("ratchet",cab_pos(b),a.id)
    return true

func _let_go(s,b):
    if b.hold<0:return
    s.actors[b.hold].draw=-1
    b.hold=-1
    b.kick=s.tick
    s.event("spool",cab_pos(b),b.src)

func before(s,a,c):
    if a.draw>=0 and (not c.hold or c.ram or c.toss):
        _let_go(s,s.show.cabs[a.draw])
    return false

func speed(_s,a,v):
    return v*.766 if a.draw>=0 else v

func _powered(s,b,a):
    b.src=a.id
    if a.id not in s.show.pushed:s.show.pushed.append(a.id)
    if s.tick-b.tap>19:
        s.event("cart",cab_pos(b),a.id)
    b.tap=s.tick

func can_shove(s,a):
    return _close(s,a)>=0

func shove(s,a):
    var j=_close(s,a)
    if j<0:return false
    var b=s.show.cabs[j]
    var delta=b.x-a.p.x
    var d=signf(delta) if absf(delta)>.482 else (signf(a.dir.x) if absf(a.dir.x)>.42 else -b.k)
    _let_go(s,b)
    b.v=clampf(.64*b.v+d*7.54+a.motion.x*.46,-15.2,15.2)
    b.kick=s.tick
    a.dir=Vector2.RIGHT*d
    _powered(s,b,a)
    return true

func _travel(s,b,orders):
    b.old=b.x
    if b.hold>=0:
        var a=s.actors[b.hold]
        if a.fallen or a.caught or a.escaped or absf(a.p.y-TRACK)>1.37 or absf(a.p.x-b.x)>2.48:
            _let_go(s,b)
        else:
            var q=clampf(a.p.x+b.gap,-STOP,STOP)
            # A palm against the handle may have zero room for a stride
            # until the case starts moving. Put that stride into the wheels.
            var c=orders[a.id]
            var foot=c.d.x*(6.55 if c.run else 4.42)*.766
            if foot*b.gap>0. and absf(q-b.x)<absf(foot*s.DT)-.001:
                q=clampf(b.x+foot*s.DT,-STOP,STOP)
            # The end stop bears the pull. The grip stays engaged if the
            # player keeps walking into resistance before letting go.
            if absf(a.p.x+b.gap)>STOP:
                var px=a.p.x-a.motion.x*s.DT
                a.p.x=q-b.gap
                a.motion.x=(a.p.x-px)/s.DT
                a.pace=clampf(a.motion.length()/4.42,0.,1.5)
            b.v=(q-b.x)/s.DT
            if absf(b.v)>.01:_powered(s,b,a)
    if b.hold<0:
        # Stiff end coils bank energy near the stops. A lighter return
        # spring stretches across the open part of the rail.
        var x=b.x-b.k*HOME
        var k=17.2 if x*b.k>0. else 1.34
        # The popped catches lower two felt skids onto the rails.
        var drag=.185 if s.items.loot.fixed else 1.47
        b.v-=(k*x+drag*b.v)*s.DT
        b.v=move_toward(b.v,0.,.24*s.DT)
        for a in s.actors:
            if a.fallen or a.caught or a.escaped or a.hand!="" or a.draw>=0:continue
            if absf(a.p.y-TRACK)>.972 or absf(a.p.x-b.x)>NOSE+.448:continue
            var c=orders[a.id]
            var d=signf(b.x-a.p.x)
            var pace=c.d.x*(6.55 if c.run else 4.42)
            if pace*d>maxf(.14,b.v*d):
                b.v=move_toward(b.v,pace,68.*s.DT)
                _powered(s,b,a)
    b.x+=b.v*s.DT
    if absf(b.x)>STOP:
        b.x=signf(b.x)*STOP
        if absf(b.v)>1.45:s.event("knock",cab_pos(b),b.src)
        b.v*=-.39
        b.hit=s.tick

func _contact(s):
    var st=s.show
    var l=st.cabs[0]
    var r=st.cabs[1]
    var overlap=CONTACT-(r.x-l.x)
    if overlap<0.:return
    var p=clampf(.5*(r.x+l.x),-STOP+NOSE,STOP-NOSE)
    l.x=p-NOSE
    r.x=p+NOSE
    var force=l.v-r.v
    if force<.01:return
    var together=.5*(l.v+r.v)
    l.v=together-force*.322
    r.v=together+force*.322
    if force<1.:return
    l.hit=s.tick
    r.hit=s.tick
    if s.tick-st.clash>13:s.event("bump",Vector2(p,TRACK))
    st.clash=s.tick
    st.compression=clampf(force/CAM,.0,1.)
    st.point=p
    _let_go(s,l)
    _let_go(s,r)
    var o=s.items.loot
    if not o.fixed or force<CAM:return
    st.impact=force
    # The flywheel belongs to the last person who actually set it moving.
    # Freeze that attribution before the cases continue rolling unladen.
    for b in [l,r]:
        if b.src>=0 and b.src not in st.crew_at_launch:st.crew_at_launch.append(b.src)
    st.up=s.tick
    st.flight=Vector2(clampf(together*.84,-6.3,6.3),clampf(5.74+force*.305,7.6,11.7))
    o.fixed=false
    o.p=cab_pos(r)
    o.air=32
    o.vel=st.flight
    o.height=PLATE
    o.src=-1
    s.event("bell",o.p,-1,"双星")
    s.flash=3

func _squeeze(s):
    # The two rounded buffers guide a trapped runner out sideways as the
    # span contracts. Resolve the squeeze over the whole approach.
    var l=s.show.cabs[0]
    var r=s.show.cabs[1]
    var width=r.x-l.x-CONTACT
    if width>2.34 or l.v<=r.v:return
    var relief=(DEPTH+.324)*(1.-smoothstep(.69,2.34,width))
    for a in s.actors:
        if a.escaped or a.caught or a.p.x<l.x+NOSE or a.p.x>r.x-NOSE:continue
        var dz=a.p.y-TRACK
        if absf(dz)>=relief:continue
        a.p.y=TRACK+(relief if dz>=0. else -relief)
        if a.hand!="":s.items[a.hand].p=a.p

func _nudge(s,b):
    # A returning showcase pushes the person alongside it. An actor caught
    # between the bumpers can step clear on either side of the track.
    for a in s.actors:
        if a.caught or a.escaped or absf(a.p.y-TRACK)>=DEPTH+.32 or absf(a.p.x-b.x)>=NOSE+.32:continue
        var dx=signf(a.p.x-b.old)
        if b.v*dx>7.84 and a.fallen<=0:
            if a.draw>=0:_let_go(s,s.show.cabs[a.draw])
            s._fall(a,b.src,Vector2.RIGHT*dx)
            b.v*=.753
        var q=Vector2(b.x+dx*(NOSE+.321),a.p.y)
        if not s.can_move(q):
            q=Vector2(a.p.x,TRACK+(.997 if a.p.y>=TRACK else -.997))
        a.p=q
        if a.hand!="":s.items[a.hand].p=a.p

func move(s,orders):
    var st=s.show
    for b in st.cabs:_travel(s,b,orders)
    _squeeze(s)
    _contact(s)
    for b in st.cabs:_nudge(s,b)
    var o=s.items.loot
    if o.fixed:
        o.p=cab_pos(st.cabs[1])
        o.yaw=s.tick*.015
    elif o.owner<0 and not o.air and absf(o.p.y-TRACK)<DEPTH+.18:
        for b in st.cabs:
            if absf(o.p.x-b.x)<NOSE+.18:
                o.p.y=TRACK+(.868 if o.p.y>=TRACK else -.868)
                break

func lands(s,key,o):
    # A hard landing nicks a facet. Recutting is billed once. Let the
    # ordinary landing code settle it beyond any low partition.
    var st=s.show
    if key=="loot" and st.get("chip",-1)<0:
        st.chip=s.tick
        st.chip_at=o.p
        s.damage+=POLISH
        s.event("knock",o.p,o.src,"蓝钻磕损")
        s.flash=3
    return false

func pickup(s,a,key):
    if key!="loot":return true
    var st=s.show
    var o=s.items.loot
    if o.fixed or s.tick-st.up<9:return false
    if st.first<0:st.first=a.id
    if o.air>0:
        if o.src>=0 and o.src!=a.id:
            st.exchange=true
            if a.id in st.crew_at_launch:st.caught_star=true
        elif o.src<0 and st.crew_at_launch.any(func(id):return id!=a.id):
            st.exchange=true
    return true

func can_catch(s,a,_o):
    return a.draw<0 and s.tick-s.show.up>=9

func badge(s):
    return s.show.get("caught_star",false)

func note(s):
    return "店员坚持说，蓝钻是自己跳出橱窗的。"
