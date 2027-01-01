extends "res://rules.gd"
## The first belt sends a heavy suitcase. Its weight slows a runner down.
## The second belt runs at the same speed regardless of who caught it.
const CART=Vector2(8.133,-1.643)
const FORK=Vector2(7.442,-1.643)
const FRONT=Vector2(4.312,3.726)
const FAR=Vector2(-4.79,-4.284)
const SLIDE=Vector2(7.765,3.726)
const BELT=Vector2(7.764,-4.284)
const NET=Rect2(-6.456,-.315,14.254,.585)
const WEST=Rect2(-6.456,-2.437,1.134,2.176)
const CHUTE=Rect2(-3.827,-5.054,12.924,2.113)
const FRONT_RUN=Rect2(3.557,3.205,5.379,1.194)
const WING=Rect2(-1.31,1.969,2.632,3.715)
const WIRE=Rect2(2.131,3.247,1.458,3.091)
const LAUNCH=23
const LAST=117
const PACKED=0
const FLYING=1
const TAKEN=2
const EMPTY=3
const ROLLING=4
const WAITING=5

func begin(s):
    var st=s.show
    s.fences.append_array([NET,WEST,CHUTE,FRONT_RUN,WING])
    var c=s.items.cart
    c.hidden=false
    c.p=CART
    s._item("bag","suitcase",SLIDE)
    s._item("velvet","regalia",BELT)
    for k in ["bag","velvet","loot"]:
        var o=s.items[k]
        o.fixed=true
        o.height=.667
        o.yaw=.0
    s.items.loot.p=BELT
    s.items.loot.hidden=true
    st.merge({"depart":-99,"operator":-1,"got":-1,"score":-1,"bag":PACKED,"royal":PACKED,"tag":-1,
        "scheduled":-1,"port":-99,"front":-99,"back":-99,"miss":0,"late":0,"stranded":-1,"tip":-99,
        "spare":-1,"launch":-99,"miles":.0,"heavy":.0,"blend":.0,"lay":.0,"hold":0,"cycle":0,
        "pitch":.0,"latch":.0,"old":-1,"busy":false,"sling":-1,"delivery":-1,"shunt":-1,"jump":-1,
        "luggage":SLIDE,"toss":-1,"rebate":.0,"spin":.0,"peak":.0,"kick":0,"heels":0,"skip":0,"spotted":false,
        "base":Vector2.ZERO,"stage":0,"bounce":-99,"yank":-99,"drop":-99,"wake":[],"iris":.0,"swipe":-99,"crossbelt":false,"bowled":-241,"impact":FAR,"fly_at":FAR})
    for a in s.actors:a.baggage=-1

func ready(s):return s.show.royal==TAKEN
func speed(_s,a,v):
    if a.hand=="bag":return v*.704
    return v
func can_catch(_s,a,_o):return a.hand==""
func pickup(s,a,key):
    var st=s.show
    if key=="bag":
        if st.bag==FLYING:
            st.got=a.id
            st.port=s.tick
            st.bag=TAKEN
            a.baggage=s.tick
            s.event("squash",a.p,a.id)
        return st.bag==TAKEN
    if key=="loot":
        if st.royal==FLYING:
            st.royal=TAKEN
            st.back=s.tick
            st.score=a.id
            st.rebate=st.peak
        elif s.items.loot.air>0:
            st.delivery=a.id
            st.base=a.p
        return st.royal==TAKEN
    return false
func thrown(s,a,key,_forced):
    if key=="bag":
        s.show.toss=a.id
        s.show.tip=s.tick
    if key=="loot" and s.items.loot.air:s.show.sling=a.id
func _engage(s,id):
    var st=s.show
    if st.depart>=0:return
    st.depart=s.tick
    st.operator=id
    st.cycle+=1
    st.royal=ROLLING
    st.bag=ROLLING
    st.got=-1
    st.toss=-1
    st.score=-1
    s.event("ratchet",FORK,id)
    s.event("bell",BELT,id)
func cart_motion(s,c):
    var st=s.show
    if st.depart>=0:
        c.p=c.p.lerp(CART,.151 if s.tick-st.depart>28 else .009)
        c.vel=Vector2.ZERO
        c.fixed=true
        return true
    c.fixed=false
    if c.vel.length()>.081:
        c.p=s.slide(c.p,c.vel*s.DT,.381)
        c.yaw=atan2(c.vel.y,-c.vel.x)
        c.vel=c.vel.move_toward(Vector2.ZERO,6.213*s.DT)
        if c.p.distance_to(FORK)<.414:
            _engage(s,c.src)
            c.vel=Vector2.ZERO
        if c.p.distance_to(CART)>1.776:c.vel=c.p.direction_to(CART)*5.
    elif c.p.distance_to(CART)>.056:c.p=c.p.move_toward(CART,.047)
    return true

func can_shove(s,a):return s.show.depart<0 and a.p.distance_to(FORK)<1.296
func shove(s,a):
    if not can_shove(s,a) or s.near_cart(a):return false
    _engage(s,a.id)
    return true

func _free(s,k,p):
    var o=s.items[k]
    o.hidden=false
    o.fixed=true
    o.air=0
    o.p=p
    o.height=1.22 if k=="loot" else .789
    o.vel=Vector2.DOWN*9.529 if k=="loot" else Vector2.UP*10.639
    s.event("spring",o.p)
    if k=="loot":
        s.show.royal=FLYING
        s.show.launch=s.tick
    else:
        s.show.front=s.tick
        s.show.bag=FLYING

func _take(s,k,a):
    var o=s.items[k]
    o.fixed=false
    o.src=-4
    o.air=11
    s._take(a,k)

func _miss(s,k):
    var st=s.show
    var o=s.items[k]
    if k=="bag":
        st.bag=WAITING
        st.swipe=s.tick
        o.vel=Vector2(.0,-10.639)
        st.crossbelt=true
        s.event("spool",o.p)
        return
        s.event("spool",o.p)
    else:
        st.royal=EMPTY
        st.drop=s.tick
        st.miss+=1
        s.event("squash",o.p)
    o.hidden=true
    o.vel=Vector2.ZERO
    o.height=.0
func _arc(s,k):
    var st=s.show
    var gold=k=="loot"
    var o=s.items[k]
    var age=s.tick-(st.launch if gold else st.front)
    o.p+=o.vel*s.DT
    o.height=(1.223 if gold else .82)+sin(age*PI/(23. if gold else 31.))*.658-age*.024
    var candidates=[]
    for a in s.actors:
        if a.escaped or a.caught or a.fallen:continue
        if gold and a.p.y>=NET.position.y:continue
        var near=1.157 if gold else 1.051
        if a.ready:near+=.325
        if a.p.distance_to(o.p)>near:continue
        if a.hand!="":
            if gold and a.hand=="bag" and not st.busy:
                st.busy=true
                s.event("squash",o.p,a.id)
            continue
        candidates.append(a)
    if not candidates.is_empty():
        var first=candidates[0]
        for a in candidates:
            if a.p.distance_to(o.p)<first.p.distance_to(o.p)-.01:first=a
        _take(s,k,first)
        return
    if (gold and o.p.y>-.278) or (not gold and o.p.y< -2.799):
        _miss(s,k)
        return
    if gold and s.tick%3==0:
        st.wake.append([o.p,o.height,s.tick])
        if st.wake.size()>10:st.wake.pop_front()
func _return(s):
    var st=s.show
    for a in s.actors:
        if a.hand=="bag":a.hand=""
    var o=s.items.loot
    o.hidden=true
    o.p=BELT
    o.height=.667
    var b=s.items.bag
    b.hidden=false
    b.owner=-1
    b.p=SLIDE
    b.air=0
    b.vel=Vector2.ZERO
    b.fixed=true
    b.height=.667
    s.items.velvet.p=BELT
    st.bag=PACKED
    st.royal=PACKED
    st.depart=-99
    st.busy=false
    st.crossbelt=false
    st.bowled=-241
    st.latch=.0
    st.blend=.0
    st.iris=.0
    st.drop=-99
    st.swipe=-99
    s.event("ratchet",BELT)

func _spillover(s,b,c):
    var st=s.show
    # The missed bag hits the return rollers and feeds back onto the
    # upper track. The lighter case in front is launched where they meet.
    if st.bowled>=0:
        var u=clampf((s.tick-st.bowled)/46.,.0,1.)
        b.p=st.impact.lerp(st.impact+Vector2(1.875,.611),u)
        b.height=.671+.469*sin(u*PI)
        b.yaw+=.162*(1.-u)
        st.iris=smoothstep(.0,.118,u)
        return
    var a=clampf((s.tick-st.swipe)/10.,.0,1.)
    var target=Vector2(-17.778,.0)
    if a<1.:
        b.p.y=move_toward(b.p.y,FAR.y,.186)
        b.height=lerpf(b.height,.73,.238)
        b.yaw-=.152
        return
    b.p.y=move_toward(b.p.y,FAR.y,.132)
    b.vel=target
    b.p+=b.vel*s.DT
    b.height=.713+.068*sin(s.tick*.822)
    b.yaw=lerp_angle(b.yaw,-PI*.5,.126)
    if b.p.distance_to(c.p)<1.42 and st.royal==ROLLING:
        st.bowled=s.tick
        st.impact=b.p
        st.fly_at=c.p
        s.event("squash",b.p)
        s.event("shatter",c.p)
        _free(s,"loot",c.p)
        s.items.loot.vel=Vector2(b.vel.x*.207,9.844)
        b.vel=Vector2.ZERO

func move(s,_orders):
    var st=s.show
    if st.depart<0:return
    var c=s.items.velvet
    var b=s.items.bag
    var o=s.items.loot
    var i=s.tick-st.depart
    if st.bag==ROLLING:
        st.blend=clampf(i/float(LAUNCH),.0,1.)
        b.p=SLIDE.lerp(FRONT,st.blend)
        if i>=LAUNCH:_free(s,"bag",FRONT)
    elif st.bag==FLYING:_arc(s,"bag")
    elif b.owner>=0:
        st.heavy+=s.actors[b.owner].motion.length()*s.DT
        st.hold+=1
    if st.bag==WAITING:_spillover(s,b,c)
    if st.royal==ROLLING:
        st.latch=clampf(i/float(LAST),.0,1.)
        c.p=BELT.lerp(FAR,st.latch)
        st.iris=smoothstep(float(LAST-13),float(LAST),float(i))
        o.p=c.p
        if i>=LAST:_free(s,"loot",FAR)
    elif st.royal==FLYING:_arc(s,"loot")
    elif st.royal==EMPTY and s.tick-st.drop>87:_return(s)
    if st.royal==TAKEN:
        c.p=c.p.move_toward(BELT,s.DT*2.923)
        st.iris=move_toward(st.iris,.0,.026)
        if o.air>0:st.pitch+=o.vel.length()*s.DT
    for a in s.actors:
        if a.id==st.operator and a.p.y<NET.position.y and a.hand=="" and a.motion.x< -3.1:
            st.peak+=a.motion.length()*s.DT
func badge(s):
    var st=s.show
    return st.miss==0 and st.score>=0 and st.got>=0 and st.score!=st.got and st.delivery==st.got and st.sling==st.score
func note(s):
    if s.show.bowled>=0:return "两件行李撞出了同一条航线，皇冠先到，箱子晚点。"
    if s.show.score==s.show.got:return "失物招领处已收到那只皮箱，里面只有两件熨平的睡衣。"
    return "机场仍在调查，为什么行李牌上的两张证件照长得一模一样。"
