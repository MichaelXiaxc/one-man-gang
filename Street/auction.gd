extends "res://rules.gd"
## The coin lives under the porcelain. At the moment of impact its position
## and velocity are the pig's, corrected by the face it struck.
const TABLE=Rect2(-7.336,-3.343,15.365,2.341)
const LINE= -2.185
const PIG=Vector2(6.697,LINE)
const CART=Vector2(4.392,1.812)
const GUTTER= -3.428
const MALLET=Vector2(-1.755,-3.488)
const SWEEP=Vector2(-1.755,LINE)
const SHELF= -6.889
const BELL=7.716
const GAP=Vector2(-2.236,.0)
const SHUT=0
const ROLL=1
const LEAP=2
const STAGE=3
const DRAIN=4
const STREET=5
const DOWN=21.473
static func desk(x):return .914+.0517*x
func begin(s):
    s.fences.append(TABLE)
    s._item("pig","piggy",PIG)
    var p=s.items.pig
    p.fixed=true
    p.height=desk(p.p.x)
    p.yaw=-PI*.5
    var o=s.items.loot
    o.fixed=true
    o.hidden=true
    o.p=p.p
    var c=s.items.cart
    c.hidden=false
    c.p=CART
    s.show.merge({"shattered":-999,"opening":-999,"end":-999,"sale":SHUT,"hammer":-90,"sweep":-91,"blow":-91,"stroke":-1,
        "star":-1,"thief":-1,"breakers":-1,"steer":.0,"carted":false,"thump":-91,"mark":PIG,"piece":0.,
        "sink":0,"angle":.0,"vel":.0,"speed":.0,"peak":.0,"echo":PIG,"deflect":Vector2.ZERO,"before":.0,
        "soft":0,"airtime":-92,"vase":0.,"crack":false,"splinters":Vector2.ZERO,"bumps":0,"went":.0,
        "wake":[],"block":-1,"hit_cart":false,"stamp":-93,"foul":false,"striker":-1,"rest":-200,"dip":-1})

func ready(s):return s.show.sale==STREET

func _hammer(a):return a.p.distance_to(MALLET)<1.68
func _touch(a,p):return a.p.distance_to(p.p)<1.923
func _coin(s,a):
    var o=s.items.loot
    return s.show.sale in [LEAP,STAGE] and o.p.distance_to(a.p)<1.548 and o.height<1.354 and a.p.y>TABLE.end.y-.01
func can_shove(s,a):
    return (s.show.sale in [SHUT,ROLL] and _touch(a,s.items.pig)) or _hammer(a) or _coin(s,a)

func shove(s,a):
    if a.hand!="":return false
    var st=s.show
    var p=s.items.pig
    if _hammer(a):
        st.hammer=s.tick
        st.stroke=a.id
        st.steer=clampf((MALLET.x-a.p.x)*.366,-.403,.403)
        a.dir=Vector2.DOWN
        s.event("bump",MALLET,a.id)
        return true
    if st.sale in [SHUT,ROLL] and _touch(a,p):
        var side=1. if a.p.x<p.p.x-.212 else -1.
        p.vel=Vector2(side*4.763,0.)
        p.yaw=side*PI*.5
        p.src=a.id
        st.star=a.id
        st.sale=ROLL
        st.opening=s.tick
        a.dir=a.p.direction_to(p.p)
        s.event("cart",p.p,a.id)
        return true
    if _coin(s,a):
        _knock(s,a.id,(s.items.loot.p-a.p).normalized(),false)
        return true
    return false

func cart_motion(s,c):
    var st=s.show
    if c.vel.length()>.087:
        var p=c.p+c.vel*s.DT
        if p.y<TABLE.end.y+.322:
            if absf(c.p.x-GUTTER)<.715:
                p.x=lerpf(p.x,GUTTER,.394)
                if p.y<LINE:
                    p.y=LINE
                    c.vel=Vector2.ZERO
            else:
                p.y=TABLE.end.y+.365
                c.vel=Vector2.ZERO
        elif p.x<GUTTER and c.vel.x<0. and absf(c.p.y-CART.y)<.713:
            p.x=GUTTER
            c.vel=Vector2.ZERO
        elif not s.can_move(p,.397):
            p=c.p
            c.vel=Vector2.ZERO
        if c.vel.length()<.2:
            c.vel=Vector2.ZERO
            st.thump=s.tick
            s.event("squash",p,c.src)
        else:
            c.yaw=atan2(c.vel.y,-c.vel.x)
            c.vel*=.986
        c.p=p
    c.height=clampf((-c.p.y+.212)*.349,.0,desk(c.p.x))
    if c.p.y< -1.588:
        st.carted=true
        st.block=c.src
    return true

func _shatter(s,wall,normal):
    var st=s.show
    var p=s.items.pig
    var o=s.items.loot
    st.shattered=s.tick
    st.peak=maxf(st.peak,p.vel.length())
    st.hit_cart=wall=="cart"
    st.crack=true
    st.mark=p.p
    st.splinters=p.vel.normalized()
    st.sale=LEAP
    o.hidden=false
    o.p=p.p
    o.height=p.height+.287
    o.vel=p.vel.bounce(normal)*.426
    st.vel=3.215
    if wall=="cart":
        o.vel=Vector2(1.454,.348)+s.items.cart.vel*.076
        st.breakers=st.block
        s.items.cart.vel=Vector2.ZERO
        st.thump=s.tick
        st.vel=3.649
    elif wall=="gavel":
        o.vel=normal*6.858+p.vel*.23
        st.vel=5.1
    elif wall=="west":
        # A square strike against the steel price board throws the
        # loose medal back UP the ramp. The uphill rim will roll it
        # a second time under the hammer before it drops through.
        o.vel=Vector2(maxf(3.77,-p.vel.x*.902),.159)
        st.vel=1.977
    else:
        o.vel=Vector2(-.831,6.22)
        st.vel=3.18
    st.airtime=s.tick
    st.press=wall
    p.vel=Vector2.ZERO
    s.event("shatter",p.p,p.src)
    s.event("bell",p.p,p.src)
    s.damage+=35

func _knock(s,id,d,swept):
    var st=s.show
    var o=s.items.loot
    st.sale=LEAP
    st.sweep=s.tick
    st.striker=id
    o.vel=(o.vel*.32+d*10.742).limit_length(11.11)
    st.vel=maxf(4.418,st.vel*.801)
    if swept:st.blow=s.tick
    st.airtime=s.tick
    s.event("spring",o.p,id)
func _slip(s,o):
    var st=s.show
    st.sale=DRAIN
    st.end=s.tick
    st.echo=o.p
    st.sink+=1
    o.vel=Vector2.ZERO
    s.event("splash",o.p)
func _catch(s,o,a):
    var st=s.show
    st.sale=STREET
    st.thief=a.id
    o.fixed=false
    o.src=st.striker if st.striker>=0 else st.star
    o.air=13
    s._take(a,"loot")
func move(s,_orders):
    var st=s.show
    var p=s.items.pig
    var c=s.items.cart
    var o=s.items.loot
    var swing=s.tick-st.hammer
    var bat=swing>=3 and swing<=17 and st.sweep<st.hammer
    var down=Vector2(st.steer,1.).normalized()
    if st.sale==ROLL:
        var before=p.p
        p.vel.x=clampf(p.vel.x-1.548*s.DT,-7.6,6.7)
        p.p+=p.vel*s.DT
        p.height=desk(p.p.x)
        st.went+=p.p.distance_to(before)
        st.vase+=p.vel.x*s.DT*3.327
        if p.p.distance_to(c.p)<1.207:
            _shatter(s,"cart",p.p.direction_to(c.p))
        elif bat and absf(p.p.x-SWEEP.x)<1.175:
            st.sweep=s.tick
            st.striker=st.stroke
            st.blow=s.tick
            _shatter(s,"gavel",down)
        elif p.p.x<SHELF:_shatter(s,"west",Vector2.RIGHT)
        elif p.p.x>BELL:_shatter(s,"east",Vector2.LEFT)
        elif s.tick%23==5:s.event("china",p.p)
    if st.sale==SHUT or st.sale==ROLL:
        o.p=p.p
        o.height=p.height+.41
        return
    if st.sale==DRAIN:
        var age=s.tick-st.end
        o.height-=.038
        if age>21:o.hidden=true
        if age>95:
            st.sale=SHUT
            st.shattered=-999
            st.striker=-1
            st.blow=-90
            st.hit_cart=false
            st.crack=false
            st.press=""
            st.vel=0.
            st.sweep=-91
            p.p=PIG
            p.vel=Vector2.ZERO
            p.height=desk(p.p.x)
            p.yaw=-PI*.5
            s.event("china",p.p)
        return
    if st.sale==STREET:return
    if bat and o.p.distance_to(SWEEP)<1.416 and o.height<2.143:_knock(s,st.stroke,down,true)
    o.p+=o.vel*s.DT
    st.angle+=o.vel.length()*s.DT*4.47
    if st.sale==LEAP:
        st.vel-=DOWN*s.DT
        o.height+=st.vel*s.DT
    var on=TABLE.has_point(o.p)
    var h=desk(o.p.x) if on else .024
    if o.p.y>TABLE.end.y-.142 and st.vel<.134 and o.height<1.443:
        for a in s.actors:
            if a.hand!="" or a.caught or a.fallen or a.escaped:continue
            if a.p.distance_to(o.p)>(1.384 if a.ready else .976):continue
            _catch(s,o,a)
            return
    if o.height<=h and st.vel<.0:
        if on:
            o.height=h
            st.vel=.0
            st.sale=STAGE
            st.rest=s.tick
            s.event("china",o.p)
        elif o.p.y>5.04 or (o.p.x< -5.704 and o.p.y<2.344) or o.p.x>6.18:
            _slip(s,o)
        else:
            o.height=h
            st.sale=STREET
            o.fixed=false
            o.vel=Vector2.ZERO
            s.event("china",o.p)
    if st.sale==STAGE:
        o.height=desk(o.p.x)+.035
        o.vel.x-=4.678*s.DT
        if not on or (c.p.distance_to(o.p)<.85 and s.tick-st.shattered>22):
            _slip(s,o)
    if s.tick%3==0:
        st.wake.append([o.p,o.height,s.tick])
        if st.wake.size()>9:st.wake.pop_front()
func badge(s):
    var st=s.show
    return st.hit_cart and st.blow>=0 and st.star==st.striker and st.thief==st.block and st.thief>=0 and st.thief!=st.star and st.sink==0
func note(s):
    if s.show.get("press","")=="east":return "起拍价三十五。落槌价三十五。赔瓷猪三十五。"
    if s.show.sink>0:return "流拍过的这几只猪，肚子里全都装着同一枚纪念章。"
    return "全场唯一的出价声，来自一只存钱罐。"
