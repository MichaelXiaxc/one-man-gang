extends "res://rules.gd"
## A free balance bridge with viscous damping at the axle. The copper tea
## urn has a flat foot. The porcelain bun basket has a rounded base.
const WEST=-5.
const EAST=5.
const MID=-1.4
const URN=Vector2(-11.482,-2.57)
const MASS=1.68
const LOAD=1.81
const SLOPE=.0199
const BASE=Vector2(9.45,2.59)

static func on_deck(p):
    return absf(p.x)<=5. and absf(p.y-MID)<1.81

static func offset(p,angle):
    return p.x*sin(angle)*smoothstep(0.,1.1,5.14-absf(p.x)) if on_deck(p) else 0.

func begin(s):
    s._item("urn","urn",URN)
    s.show.merge({"angle":0.,"omega":0.,"torque":0.,"balanced":0,"spills":0,
        "last_spill":-99,"rattle":-99,"tilt":0,"brake":-99,"ball":.26,
        "rolling_speed":0.,"tossed":-99,"slid":0.,"load":false,"save":false,
        "south":[],"held":0,"low":0,"slant":0.,"pitch":0.,"pitch_d":0.})
    for a in s.actors:
        a.slip=0.
        a.edge=-92
        a.cross=false

func speed(_s,a,v):
    if a.hand=="loot":return v*.651
    if a.hand=="urn":return v*.716
    return v

func before(s,a,c):
    var st=s.show
    a.slip=0.
    if not on_deck(a.p) or a.caught or a.escaped:return false
    var load=a.hand=="loot" or a.hand=="urn"
    var impulse=-sin(st.angle)*(29.1 if load else 21.73)
    if absf(impulse)>.28:
        var old=a.p
        var p=a.p+Vector2(impulse*s.DT,0.)
        # Raised end stops keep the soles on the board as the player leans.
        if absf(p.x)>4.93 and p.x*c.d.x<-.01:p.x=clampf(p.x,-4.93,4.93)
        a.p=s.slide(a.p,p-a.p)
        a.slip=(a.p.x-old.x)/s.DT
        if absf(impulse)>3.36 and c.d.x*impulse<-.1 and s.tick-a.edge>72:
            a.edge=s.tick
            s.event("glide",a.p,a.id)
    return false

func pickup(s,a,key):
    if key=="loot":
        if a.p.x<0. and s.items.loot.src>=0:s.show.save=true
        s.event("china",a.p,a.id)
    elif key=="urn":s.event("splash",a.p,a.id)
    return true

func thrown(s,a,key,_forced):
    if key=="loot":
        s.show.tossed=s.tick
        s.show.rolling_speed=0.
    if key=="urn":s.event("splash",a.p,a.id)

func lands(s,key,o):
    if key=="loot" and on_deck(o.p):
        s.show.rolling_speed=o.vel.x*.118
        s.event("squash",o.p,o.src)
    return false

func move(s,_orders):
    var st=s.show
    var o=s.items.loot
    var urn=s.items.urn
    var moment=0.
    var count=0
    for a in s.actors:
        if a.escaped or a.caught:continue
        if not on_deck(a.p):
            if a.p.x>5.:a.cross=true
            continue
        moment+=a.p.x
        count+=1
    if on_deck(urn.p) and not urn.air:moment+=MASS*urn.p.x
    if on_deck(o.p) and not o.air:
        moment+=LOAD*o.p.x
        if o.owner>=0:
            st.held+=1
            if absf(moment)<5.5:st.balanced+=1
            if count>=2:st.low+=1
        if o.p.x<-.72:st.load=true
    st.torque=moment
    var target=clampf(-moment*SLOPE,-.218,.218)
    st.omega=(st.omega+(target-st.angle)*.036)*.817
    st.angle=clampf(st.angle+st.omega,-.224,.224)
    st.slant=maxf(absf(st.angle),st.slant)
    var signum=int(signf(st.angle)) if absf(st.angle)>.139 else 0
    if signum!=0 and st.tilt!=signum and s.tick-st.rattle>49:
        st.rattle=s.tick
        st.tilt=signum
        s.event("seesaw",Vector2(-4.*signum,MID))
    if absf(st.angle)<.03:st.tilt=0
    # A loose tangerine on the railing teaches which way a dish will go.
    st.pitch_d=clampf(st.pitch_d*.998-23.*sin(st.angle)*s.DT,-7.,7.)
    st.ball+=st.pitch_d*s.DT
    if absf(st.ball)>4.72:
        st.ball=signf(st.ball)*4.72
        if absf(st.pitch_d)>4.72:s.event("keycap",Vector2(st.ball,-.02))
        st.pitch_d*=-.44
    if o.owner<0 and not o.air:
        if on_deck(o.p):
            st.rolling_speed=clampf(st.rolling_speed*.995-24.*sin(st.angle)*s.DT,-8.,8.)
            var p=s.slide(o.p,Vector2(st.rolling_speed*s.DT,0.),.215)
            st.slid+=o.p.distance_to(p)
            o.yaw+=st.rolling_speed*s.DT
            o.p=p
        elif absf(st.rolling_speed)>.011:
            o.p=s.slide(o.p,Vector2(st.rolling_speed*s.DT,0.),.215)
            st.rolling_speed=move_toward(st.rolling_speed,0.,18.*s.DT)
            if is_zero_approx(st.rolling_speed):s.event("squash",o.p,o.src)
    if absf(st.angle)>.135:st.pitch+=.12
    elif st.pitch>0.:st.pitch*=.923

func badge(s):return s.show.balanced>=28 and s.show.low>=18 and (s.show.save or s.show.load)
func note(s):
    if s.show.slid>4.:return "点心师傅强调，这一笼是滑下来的。不能算外卖。"
    if s.passes>0:return "跑堂的坚持说，他只看到点心在换桌。"
    if s.items.urn.p.distance_to(URN)>2.:return "续茶的客人等了半天。铜壶还在桥上压着秤。"
    return "茶楼少了一笼包子。账本上却多收了一位的茶钱。"
