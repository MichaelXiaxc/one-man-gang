extends "res://boat.gd"
## An overhead mail sling deposits the next bag on the sorting pier.
## The only way back off that island is the same boat that brought you.
const POOL=Tide.POST_POOL
const PIER=Tide.POST_PIER
const RAMP=Tide.POST_RAMP
const SLIP=Rect2(-7.828,3.362,4.536,3.75)
const START=Vector2(-4.53,4.538)
const BAG=Vector2(1.87,-1.341)
const GANTRY=Vector2(6.875,-5.83)
const DISPATCH=157

func begin(s):
    s.car.p=START
    s.car.dir=Vector2.UP
    super.begin(s)
    var o=s.items.loot
    o.p=GANTRY
    o.height=1.207
    o.fixed=true
    s.show.merge({"carton":Vector2(4.62,2.68),"hook":GANTRY,"lift":.0,"postman":-1,
        "parcel":-73,"mailed":false,"relay":-1,"driven":false,"mail_drop":-1,"swamped":false})
func depth(p):return POOL.has_point(p)
func floor_at(_s,p,_r):
    return not POOL.grow(-.019).has_point(p) or PIER.grow(.013).has_point(p)
func sail(s,p):
    if PIER.grow(RADIUS).has_point(p):return false
    if p.x< -7.852 and p.y>=4.28:return false
    if SLIP.has_point(p):return p.y<7.09
    return POOL.grow(-.614).has_point(p)

func current(_s,p):
    if p.y>1.36 and p.x>-4.69:return Vector2(-2.733,.02)
    if p.x< -3.58 and p.y>-3.62:return Vector2(.013,-2.531)
    if p.y< -2.33 and p.x<4.64:return Vector2(2.843,-.022)
    return Vector2(.0,2.653)

func landing(s,p):
    var near=PIER.grow(-.296)
    var q=p.clamp(near.position,near.end)
    if p.distance_to(q)<2.076 and s.can_move(q):return q
    var best=Vector2.INF
    var dist=1.997
    for edge in [Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT,Vector2.UP]:
        var h=p
        if edge==Vector2.DOWN:h.y=maxf(h.y,POOL.end.y+.27)
        elif edge==Vector2.UP:h.y=minf(h.y,POOL.position.y-.33)
        elif edge==Vector2.RIGHT:h.x=maxf(h.x,POOL.end.x+.27)
        else:h.x=minf(h.x,POOL.position.x-.28)
        if p.distance_to(h)<dist and s.can_move(h):
            best=h
            dist=p.distance_to(h)
    return best

func ready(s):return s.car.loaded or s.items.loot.owner>=0
func pickup(s,a,k):
    if k=="loot":
        if s.items.loot.fixed:return false
        s.show.postman=a.id
        s.show.parcel=s.tick
    return true
func thrown(s,a,k,_forced):
    if k=="loot" and s.items.loot.air:
        s.show.relay=a.id
        s.show.mailed=true
func lands(s,k,o):
    if k!="loot" or floor_at(s,o.p,.1):return false
    s.event("splash",o.p,o.src)
    s.show.swamped=true
    s.show.mail_drop=s.tick
    o.fixed=true
    o.height=-.112
    o.vel=Vector2.ZERO
    return true
func move(s,_orders):
    var t=s.tick
    var st=s.show
    var p=s.items.loot
    var u=smoothstep(21.,float(DISPATCH)-15.,t)
    var v=smoothstep(float(DISPATCH)+48.,float(DISPATCH)+218.,t)
    st.hook=GANTRY.lerp(BAG,u-v)
    st.lift=smoothstep(DISPATCH-15.,DISPATCH,t)-smoothstep(DISPATCH+14.,DISPATCH+35.,t)
    if t<DISPATCH:
        p.p=st.hook
        p.height=1.14*(1.-st.lift)+.148*sin(t*.094)
        p.yaw=.218*sin(t*.094)
    elif t==DISPATCH:
        p.fixed=false
        p.height=.012
        p.yaw=0.
        s.event("bell",p.p)
    elif st.swamped and p.fixed:
        var d=current(s,p.p)
        p.p+=d*s.DT
        p.height=-.095+.064*sin(t*.15)
        if p.p.distance_to(s.car.p)<1.53:load_deck(s,p,p.src)
        elif floor_at(s,p.p,.07):p.fixed=false;p.height=0.
    var box=st.carton
    box+=current(s,box)*s.DT
    if box.x<s.car.p.x+1.26 and box.distance_to(s.car.p)<1.754:
        box+=(box-s.car.p).normalized()*.083
    st.carton=box.clamp(POOL.position+Vector2.ONE*.47,POOL.end-Vector2.ONE*.47)
func badge(s):
    var st=s.show
    return st.changes>0 and st.postman==st.first and st.postman!=s.car.driver and st.mailed and st.rolling and not st.swamped
func note(s):
    if s.show.changes>0:return "口供里有两人坚持自己是司机。监控证实两人都没撒谎。"
    if s.show.float_dist>1.1:return "今日值班船长登记为「洋流」。"
    return "邮局拒绝赔偿，理由是投递地址一直在移动。"
