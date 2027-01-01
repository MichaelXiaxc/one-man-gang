extends "res://rules.gd"
## Feet, not paths. The kid follows the leaf along the edge of whatever
## supports its weight. Only a hoof-length drop can be taken in one leap.
const PLOTS=[Rect2(-4.941,-4.946,3.244,2.448),Rect2(-1.697,-4.946,3.924,2.448),Rect2(2.227,-4.946,7.011,4.254)]
const H=[.763,1.532,2.329]
const KID=Vector2(7.861,-2.364)
const LEAF=Vector2(6.137,3.844)
const CART=Vector2(-4.074,1.327)
const DECK=1.055
const EDGE=.248
const CART_ID=3
const STREET=-1
const HAND=-2
const READY=4
func begin(s):
    var o=s.items.loot
    o.fixed=true
    o.p=KID
    o.height=H[2]
    o.yaw=-1.724
    s._item("stall","greencart",CART)
    s.items.stall.fixed=true
    s.items.stall.yaw=PI*.5
    s._item("leaf","cabbage",LEAF)
    s.show.merge({"hill":2,"step_from":KID,"step_to":KID,"toe":0.,"step_time":-121,"from_y":H[2],"to_y":H[2],
        "probe":.0,"hops":0,"airtime":0,"pace_kid":.0,"stride":0.,"landing":-143,"leap":0.,"pan":0.,
        "guide_id":-1,"driver_id":-1,"pushed":-1,"hands":-1,"cart_dist":.0,"roll":.0,"sweet":false,
        "riding":.0,"carrier_id":-1,"sample":-1,"intercept":false,"last_miss":-59,"misses":0,"marvel":0.,
        "seated":false,"lure":LEAF,"crouch":-73,"cap":.0,"stop":0,"unstick":0,"nibbled":-97,
        "flying":false,"above":2,"gap":.0,"wrong":false,"spot":KID,"brave":false})
    for a in s.actors:
        a.steer=false
        a.grip=Vector2.ZERO
        a.lift=0.
        a.pushed=0.
func ready(s):return s.show.hill==READY
func floor_at(_s,p,r):
    for b in PLOTS:
        if b.grow(r).has_point(p):return false
    return true
func _free(st):
    return not st.flying and st.hill in [STREET,CART_ID]
func handle(s,a):
    var st=s.show
    if a.hand!="":return ""
    if a.steer:return "kettle"
    if _free(st) and s.items.loot.p.distance_to(a.p)<1.514:return "loot"
    if a.p.distance_to(s.items.stall.p)<1.581 and st.hands<0:return "kettle"
    return ""
func pickup(s,a,k):
    var st=s.show
    if k=="loot":
        if st.hill!=READY:
            if not _free(st):return false
            st.hill=READY
            st.carrier_id=a.id
            s.items.loot.fixed=false
        st.leap=0.
    if k=="leaf":st.guide_id=a.id
    return true
func use(s,a,c):
    var st=s.show
    if c.use and st.nibbled>=0 and c.target=="drop" and s.can_deliver(a):
        c.target="deliver"
    if c.target!="kettle" or not c.use:return false
    if st.hands<0 and a.p.distance_to(s.items.stall.p)<1.726 and a.hand=="":
        st.hands=a.id
        a.steer=true
        a.grip=(s.items.stall.p-a.p).limit_length(1.038)
        s.event("cart",s.items.stall.p,a.id)
    return true
func before(s,a,c):
    if a.steer and (not c.hold or c.ram or s.items.stall.p.distance_to(a.p)>2.242 or a.hand!="" or a.fallen or a.escaped):
        a.steer=false
        s.show.hands=-1
    if not a.steer and a.hand=="" and c.hold and c.d.length()<.384:a.lift=minf(1.,a.lift+.153)
    else:a.lift=maxf(0.,a.lift-.209)
    return false
func speed(_s,a,v):return v*.791 if a.steer else v
func can_shove(s,a):return a.p.distance_to(s.items.stall.p)<1.882
func shove(s,a):
    if not can_shove(s,a):return false
    var b=s.items.stall
    var d=a.p.direction_to(b.p)
    if absf(d.y)<.219:d=Vector2.RIGHT*signf(d.x)
    if absf(d.x)<.219:d=Vector2.DOWN*signf(d.y)
    b.vel=d*9.461
    s.show.pushed=a.id
    s.event("cart",b.p,a.id)
    return true
func _cart(s):
    var st=s.show
    var o=s.items.stall
    var old=o.p
    if st.hands>=0:
        var a=s.actors[st.hands]
        o.vel=o.vel.move_toward(((a.p+a.grip-o.p)*17.8).limit_length(6.088),s.DT*62.943)
        st.pushed=a.id
    else:o.vel=o.vel.move_toward(Vector2.ZERO,s.DT*6.657)
    o.p=s.slide(o.p,o.vel*s.DT,.491)
    var d=old.distance_to(o.p)
    if d>.002:
        var h=old.direction_to(o.p)
        o.yaw=lerp_angle(o.yaw,atan2(h.x,h.y),.181)
        st.cart_dist+=d
        st.roll+=d
        if st.hill==CART_ID and not st.flying:st.riding+=d
        if st.pushed>=0 and st.hill!=READY:
            var a=s.actors[st.pushed]
            a.pushed+=d
            if a.pushed>1.112:st.driver_id=st.pushed
    if absf(o.p.x-old.x)<.001:o.vel.x=0.
    if absf(o.p.y-old.y)<.001:o.vel.y=0.

static func _clipped(b,p):
    var q=b.grow(-EDGE)
    return p.clamp(q.position,q.end)
func _hop(s,where,to,y,n):
    var st=s.show
    var o=s.items.loot
    st.above=st.hill
    st.hill=where
    st.step_from=o.p
    st.step_to=to
    st.step_time=s.tick
    st.from_y=o.height
    st.to_y=y
    st.hops+=1
    st.airtime=n
    st.flying=true
    st.crouch=s.tick
    s.event("spring",o.p,st.guide_id)
func _jump(s):
    var st=s.show
    var o=s.items.loot
    var u=clampf((s.tick-st.step_time)/float(st.airtime),0.,1.)
    if st.hill==CART_ID:
        st.step_to=st.step_to.move_toward(s.items.stall.p,.105)
    elif st.hill==HAND:st.step_to=st.step_to.move_toward(s.actors[st.sample].p,.118)
    st.leap=sin(u*PI)
    o.p=st.step_from.lerp(st.step_to,u)
    o.height=lerpf(st.from_y,st.to_y,u)+st.leap*(.711+.147*st.step_to.distance_to(st.step_from))
    if u<1.:return
    st.flying=false
    st.landing=s.tick
    st.spot=o.p
    st.leap=0.
    st.stop=9
    if st.hill==CART_ID:
        if o.p.distance_to(s.items.stall.p)>.816:
            st.hill=STREET
            st.misses+=1
            o.height=.0
        else:
            st.seated=true
            st.intercept=s.items.stall.vel.length()>1.39
            s.event("power",o.p,st.pushed)
    elif st.hill==HAND:
        var a=s.actors[st.sample]
        st.hill=STREET
        o.height=0.
        var meal=a.hand=="leaf"
        if meal and not a.caught and not a.escaped:
            a.hand=""
            s.items.leaf.hidden=true
            s.items.leaf.owner=-1
            st.nibbled=s.tick
            st.spot=o.p
            s.event("squash",o.p,a.id)
        if a.hand=="" and not a.caught and not a.escaped and (a.lift>.667 or meal) and not a.steer:
            st.brave=true
            s._take(a,"loot")
    s.event("bell",o.p,st.guide_id)
func _landing(s,p,here,aim):
    var st=s.show
    var o=s.items.loot
    var d=p.direction_to(aim)
    var grate=s.items.stall
    var low=o.height
    var v=grate.p-p
    # A cart may pass lengthways or broadside. Its top, not the wheels,
    # belongs to the set of candidate footholds.
    if absf(low-DECK)<1.374 and v.length()<2.718 and d.dot(v.normalized())>.373:
        _hop(s,CART_ID,grate.p,DECK,28)
        return true
    for a in s.actors:
        if a.hand!="" or a.escaped or a.steer or a.caught or a.lift<.819:continue
        var offset=a.p-p
        if low>1.48 and low<2.741 and offset.length()<2.071 and offset.normalized().dot(d)>.694:
            st.sample=a.id
            _hop(s,HAND,a.p,1.246,27)
            return true
    var best=.0
    var choice=-1
    var target=p
    for i in here:
        if low-H[i]>1.01:continue
        var q=_clipped(PLOTS[i],p+d*1.32)
        if q.distance_to(p)>1.927:continue
        var gain=p.distance_to(aim)-q.distance_to(aim)
        if gain>best:
            best=gain
            choice=i
            target=q
    if choice>=0:
        _hop(s,choice,target,H[choice],21)
        return true
    if low<1.268 and aim.distance_to(p)>.96:
        var q=p+d*minf(1.44,p.distance_to(aim))
        if s.can_move(q,.245):
            _hop(s,STREET,q,.0,23)
            return true
    return false
func _walk(s,aim):
    var st=s.show
    var o=s.items.loot
    if st.hill==CART_ID:
        o.p=s.items.stall.p
        o.height=DECK+.029*sin(st.roll*16.)
        o.yaw=lerp_angle(o.yaw,s.items.stall.yaw,.138)
        st.pace_kid=.0
        st.probe=.34+.167*sin(s.tick*.126)
        var a=s.items.leaf.owner
        if a>=0 and o.p.distance_to(aim)<2.207 and s.tick-st.landing>34 and s.actors[a].rest>2:
            st.sample=a
            _hop(s,HAND,aim,.814,23)
        elif a<0 and st.guide_id>=0 and s.items.leaf.air==0 and o.p.distance_to(aim)<2.157 and s.tick-st.landing>42:
            _hop(s,STREET,aim,.0,22)
        return
    var d=o.p.direction_to(aim)
    var next=o.p.move_toward(aim,.088 if st.hill>=0 else .091)
    o.yaw=lerp_angle(o.yaw,atan2(d.x,d.y),.153)
    var p=o.p
    var stuck=false
    if st.hill>=0:
        var q=_clipped(PLOTS[st.hill],next)
        if q.distance_to(next)>.001:
            if _landing(s,p,st.hill,aim):return
            stuck=true
            var steer=_clipped(PLOTS[st.hill],aim)
            q=p.move_toward(steer,.061)
        o.p=q
    elif p.distance_to(aim)>.722:o.p=s.slide(o.p,next-p,.21)
    if stuck and st.hill>0:
        if st.probe<.027:st.crouch=s.tick
        st.probe=lerpf(st.probe,.776+.224*sin(s.tick*.197),.193)
    else:st.probe=move_toward(st.probe,.0,.078)
    var travel=p.distance_to(o.p)
    st.stride+=travel
    st.pace_kid=travel*11.33
func thrown(s,a,key,_forced):
    if key=="leaf":s.show.guide_id=a.id
func lands(s,key,o):
    if key!="leaf":return false
    for i in 3:
        if PLOTS[i].has_point(o.p):
            var b=PLOTS[i]
            o.p.y=b.position.y-.335 if o.p.y<b.get_center().y else b.end.y+.335
            o.p.x=clampf(o.p.x,b.position.x+.266,b.end.x-.266)
            if not s.can_move(o.p,.123):o.p.y=-.303
            o.vel=Vector2.ZERO
            o.height=0.
            s.event("squash",o.p,o.src)
            return true
    return false
func move(s,_commands):
    _cart(s)
    var st=s.show
    var o=s.items.loot
    var leaf=s.items.leaf
    if st.hill==READY:return
    if st.flying:
        _jump(s)
        return
    if st.stop:
        st.stop-=1
        if st.hill==CART_ID:o.p=s.items.stall.p
        return
    var aim=leaf.p if leaf.owner<0 else s.actors[leaf.owner].p
    if leaf.air>0:aim+=leaf.vel*minf(.222,leaf.air*s.DT)
    st.lure=aim
    if not st.sweet and (leaf.owner>=0 or leaf.air>0 or s.items.stall.p.distance_to(o.p)<2.24):st.sweet=true
    if not st.sweet:
        # The first leaf at the lip rolls under the kid's nose.
        aim=Vector2(6.486,.025)
        if s.tick>99:aim=Vector2(6.486+.324*sin(s.tick*.033),.025)
    if leaf.owner<0 and st.guide_id<0 and s.items.stall.p.distance_to(o.p)<2.24:aim=s.items.stall.p
    _walk(s,aim)
func badge(s):
    var st=s.show
    return ((st.seated and st.riding>4.417 and st.driver_id>=0 and st.guide_id>=0 and st.driver_id!=st.guide_id) or st.brave and st.carrier_id!=st.guide_id) and st.misses==0
func note(s):
    if s.show.nibbled>=0:return "一棵白菜换一只小羊，菜摊老板拿着秤愣了好半天。"
    if s.show.brave:return "一双手举过头顶，也能长出一块小小的山坡。"
    if s.show.seated:return "今晚收摊称重，六棵白菜，外加一只羊。"
    return "后蹄走过石阶，铃铛一路响到了山下。"
