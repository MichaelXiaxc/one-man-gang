extends "res://rules.gd"
## A key sliding under glass. Magnetising the spinning steel dish turns
## it into a fast second pole. Nothing snaps the key to the drawn channels.
const T=preload("res://atlas_tide.gd")
const PIT=T.DRY_DOCK
const RACK=Rect2(-2.741,.22,5.458,3.181)
const RAILS=[Rect2(3.622,-4.5,.319,1.126),Rect2(3.622,-1.921,.319,2.624),
    Rect2(-4.662,-1.093,5.284,.326),Rect2(-4.662,-2.297,.33,1.428),
    Rect2(-2.132,-.963,.311,1.765),Rect2(-7.328,2.992,10.755,.327),
    Rect2(.963,-4.485,.323,1.634)]
const MOUTHS=[Vector2(-6.351,1.702),Vector2(-6.351,-2.734)]
const KEY=Vector2(6.359,-2.555)
const MAG=Vector2(-2.234,5.116)
const PAN=Vector2(1.51,5.161)
const RIM=.282
const H= -.658

func begin(s):
    var o=s.items.loot
    o.p=KEY
    o.fixed=true
    o.height=H
    s._item("shoe","horseshoe",MAG)
    s._item("plate","steelpan",PAN)
    s.show.merge({"power":0.,"spark":-800,"source":-1,"charge_at":Vector2.ZERO,"relayed":-1,
        "rider":-1,"rail":-160,"jolt":-210,"chips":0,"strike":Vector2.ZERO,"shut":false,
        "route":0.,"towed":0.,"spun":0.,"poles":[],"pull":0.,"induced":0.,"speed":0.,
        "last":-300,"brake":-200,"launch":-69,"mouth":-1,"latch":-300,"caught":-1,
        "traces":[],"swarf":[],"hatch":Vector2.ZERO,"contact":-1,"tip":Vector2.ZERO})
    for j in 34:
        var a=[MAG+Vector2(.426,-.677),KEY+Vector2(-1.066,.324),Vector2(3.85,1.734),Vector2(-3.483,1.581)][j%4]
        var p=a+Vector2.from_angle(j*2.482)*(.259+j%7*.135)
        s.show.swarf.append({"p":p,"v":Vector2.ZERO,"dir":float(j)})

func floor_at(_s,p,r):
    return not RACK.grow(r).has_point(p)
func can_shove(s,a):
    var u=s.items.plate
    return u.owner<0 and not u.air and a.p.distance_to(u.p)<1.879
func shove(s,a):
    if not can_shove(s,a):return false
    var o=s.items.plate
    var d=a.p.direction_to(o.p)
    if d.length_squared()<.01 or a.p.distance_to(o.p)<.583:d=a.dir
    if absf(d.y)<.206:d=Vector2(signf(d.x),0.)
    if absf(d.x)<.206:d=Vector2(0.,signf(d.y))
    o.vel=d*10.369
    o.src=a.id
    a.dir=d
    s.event("cart",o.p,a.id)
    return true

func pickup(s,a,key):
    if key=="loot":
        if s.items.loot.fixed:return false
        if s.items.loot.air>0:s.show.caught=a.id
    return true
func lands(s,key,o):
    if key=="plate":
        o.height=.005
        o.vel*=1.127
        s.event("switch",o.p,o.src)
        return true
    if RACK.grow(.265).has_point(o.p):
        # The raised motor sheds a landed throw onto the nearest side.
        var c=RACK.get_center()
        var options=[Vector2(RACK.position.x-.329,o.p.y),Vector2(RACK.end.x+.329,o.p.y),
            Vector2(o.p.x,RACK.position.y-.329),Vector2(o.p.x,RACK.end.y+.329)]
        var q=options[0]
        for x in options:
            if x.distance_to(o.p)<q.distance_to(o.p):q=x
        o.p=q
    return false

func _skate(s):
    var u=s.items.plate
    var st=s.show
    if u.air or u.owner>=0:return
    var v=u.vel.length()
    if RACK.grow(.172).has_point(u.p) and v<3.:
        u.vel=Vector2(0.,3.*signf(u.p.y-RACK.get_center().y+.001))
    if v<.103:
        u.vel=Vector2.ZERO
        return
    var q=s.airborne(u.p,u.vel*s.DT)
    for i in 2:
        if is_equal_approx(q[i],u.p[i]) and absf(u.vel[i])>.12:u.vel[i]*=-.298
    u.yaw+=v*.041
    u.p=q
    u.vel*=.99482 if PIT.has_point(q) else .917
    st.spun+=s.DT*v

func _contact(s):
    var st=s.show
    var shoe=s.items.shoe
    var plate=s.items.plate
    var q=shoe.p
    var gap=q.distance_to(plate.p)
    if gap<1.612 and maxf(plate.height,shoe.height)<1.38:
        if st.power<.86:
            st.spark=s.tick
            st.charge_at=plate.p
            s.event("power",plate.p)
        st.power=1.
        st.source=shoe.owner if shoe.owner>=0 else shoe.src
    else:st.power=maxf(0.,st.power-.0059)
    # Old iron filings are tiny witnesses. A visitor walking over the glass
    # does nothing. The two magnetic objects draw them into oriented bars.
    for fleck in st.swarf:
        var p=fleck.p
        var pole=q
        var pull=1.
        if st.power>.096 and plate.p.distance_to(p)<q.distance_to(p):
            pole=plate.p
            pull=st.power
        var d=pole-p
        if d.length_squared()<5.81:
            fleck.dir=d.angle()
            fleck.v=(fleck.v+d*.782*pull)*.889
        else:fleck.v*=.87
        fleck.p+=fleck.v*s.DT

func _ricochet(s,p,v):
    var o=s.items.loot
    var st=s.show
    for axis in 2:
        var trial=p
        trial[axis]+=v[axis]*s.DT
        var blocked=not PIT.grow(-RIM).has_point(trial)
        for edge in RAILS:
            if edge.grow(RIM).has_point(trial):blocked=true
        if not blocked:
            p=trial
            continue
        if absf(v[axis])>3.5 and s.tick-st.rail>10:
            st.rail=s.tick
            st.chips+=1
            st.strike=p
            s.event("knock",p)
        v[axis]*=-.518
    o.vel=v
    st.route+=o.p.distance_to(p)
    o.p=p

func _drag(s):
    var st=s.show
    var o=s.items.loot
    var shoe=s.items.shoe
    var plate=s.items.plate
    var d=shoe.p-o.p
    var e=plate.p-o.p
    var pull=(1.-smoothstep(1.76,3.034,d.length()))*(1.-smoothstep(.773,1.997,shoe.height)*.742)
    var induced=(1.-smoothstep(1.823,3.375,e.length()))*smoothstep(0.,.284,st.power)
    if plate.air>0:induced*=1.-smoothstep(.79,1.91,plate.height)*.36
    pull*=1.-.941*induced
    st.pull=pull
    st.induced=induced
    var v=o.vel
    var a=d*pull*92.+e*induced*132.
    v+=a*s.DT
    v*=lerpf(.988,.824,minf(1.,pull+induced))
    v=v.limit_length(12.12)
    if pull+induced>.473:
        if s.tick-st.last>39:s.event("ratchet",o.p)
        st.last=s.tick
        var magnet=plate if induced>pull else shoe
        var by=magnet.owner if magnet.owner>=0 else magnet.src
        if by>=0 and v.length()>2. and not st.poles.has(by):st.poles.append(by)
        if induced>.486 and by>=0:
            st.relayed=by
            st.towed+=s.DT*v.length()
    _ricochet(s,o.p,v)
    var speed=o.vel.length()
    st.speed=maxf(speed,st.speed)
    if speed>.22:o.yaw=lerp_angle(o.yaw,-o.vel.angle(),.243)
    if s.tick%4==0 and speed>1.13:
        st.traces.append([o.p,s.tick])
        if st.traces.size()>16:st.traces.pop_front()
    for j in MOUTHS.size():
        if o.p.distance_to(MOUTHS[j])>=.833:continue
        st.hatch=MOUTHS[j]
        st.tip=o.p
        st.mouth=j
        st.latch=s.tick
        o.vel=Vector2.ZERO
        s.event("switch",o.p)
        break

func move(s,_orders):
    _skate(s)
    _contact(s)
    var o=s.items.loot
    if not o.fixed:return
    var st=s.show
    if st.mouth<0:
        _drag(s)
        return
    var u=(s.tick-st.latch)/24.
    o.p=st.tip.lerp(st.hatch,smoothstep(0.,.63,u))
    o.height=H+.336*smoothstep(.0,.77,u)
    if u<1.:return
    o.air=32
    o.fixed=false
    o.src=-4
    o.height=.72
    o.vel=Vector2(-1.061,6.89 if st.mouth==0 else -4.57)
    st.launch=s.tick
    s.event("spring",o.p)

func badge(s):
    var st=s.show
    return st.towed>4.8 and st.source!=st.relayed and st.relayed>=0 and st.poles.size()>=2
func note(s):
    if s.show.towed>4.8:return "钥匙没过安检。厨房的钢盘替它办了托运。"
    return "值班员还没找到玻璃上的洞。"
