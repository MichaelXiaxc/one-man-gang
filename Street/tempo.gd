extends RefCounted
## Only world-state rules live here. Never looks up an official route or a role number.
static func begin(s):
    s.show={"cat":0,"way":0,"vaults":0,"cat_chase":-1,"cat_ready":false,"help_ids":[],"held_by":-1,"wobble":0,"recovery":0,"rolling":false,"catch_tick":-1,"turn":0,"catcher":-1,"facing":0,"ignore":-1}
    if s.level in [14,55]:
        s.show.merge({"held_ticks":0,"touch":0,"bends":0,"load_dir":Vector2.ZERO,"bend_tick":-200,"last_support":-200,"boot":-1})
    for a in s.actors:
        a["motion"]=Vector2.ZERO
        a["brace"]=false
        a["vault"]=0.
        a["launch"]=0
        a["start"]=a.p
        a["land"]=a.p
        a["helping"]=false
        a["lift"]=0.
        a["rest_hold"]=0
        a["springboard"]=-1

# Announce actions from the actual tapes, including rehearsed empty throws.
# Nothing in this preview can change or select a recording.
static func calls(s):
    if s.level not in [4,5,7,10,11,12,15,16]:return
    for i in s.tapes.size():
        var t=s.tapes[i]
        var k=s.tick+60
        var a=s.actors[i]
        if k>=t.size() or not t[k].toss or a.fallen>0 or a.escaped or a.caught:continue
        s.say(a,"准备抛！" if a.hand!="" else "传给我！",55)
        s.event("switch",a.p,i,"预备")

static func pulse(s):
    if s.level<2:return
    calls(s)
    if s.devices.is_empty():return
    var p=s.devices.back()
    if p.kind!="pulse":return
    if s.level==12:
        # A microphone fixed to the gong measures its actual distraction
        # window. Cutting the mains can silence an earlier rehearsal.
        p.cap=320
        p.time=maxi(0,s.noise-s.tick) if s.lure.distance_to(s.devices[2].p)<2.0 else 0
        p.lit=p.time>0
        return
    # The hotel car returns on its regular run. Missing one lift costs time,
    # not the whole attempt. Its bell and the three lenses share this clock.
    var local=s.tick
    if s.level==3 and local>=p.end:
        local=posmod(local-p.end,300)+p.end-300
    if local==p.start or local==p.start-60 or local==p.start-120:
        s.event("bell" if local==p.start else "switch",p.p,-1,p.name)
    if s.tick==p.end or (s.level==3 and s.tick>p.end and (s.tick-p.end)%300==0):
        s.event("close",p.p,-1,p.name)
    p.lit=local>=p.start and local<p.end
    p.cap=p.end-p.start if p.lit else p.start
    p.time=maxi(0,(p.end if p.lit else p.start)-local)
    p.label=p.name if local<p.end else "已过点"

# Both people have to reach the same span of net and each other. The jump
# starts at the climber, with a landing directly above the helper's hands.
static func _edge(s,a,down):
    if (s.level not in [4,11,13,15,16] and not (s.level==18 and down)) or a.hand!="" or a.vault>0.:return -1
    for i in s.fences.size():
        var wall=s.fences[i]
        if wall.size.x<wall.size.y:continue
        if a.p.x<wall.position.x+.31 or a.p.x>wall.end.x-.31:continue
        var reach=wall.position.y-a.p.y if down else a.p.y-wall.end.y
        if reach<.22 or reach>1.56:continue
        var target=Vector2(a.p.x,wall.end.y+.9 if down else wall.position.y-.95)
        if s.can_move(target):return i
    return -1

static func boost_index(s,a):
    return _edge(s,a,false)

static func return_wall(s,a):
    return _edge(s,a,true) if a.dir.y>.42 else -1

static func helper(s,a):
    var edge=boost_index(s,a)
    if edge<0:return null
    var best=null
    var reach=1.31
    for other in s.actors:
        if other.id==a.id or other.caught or other.fallen>0 or other.escaped or not other.brace:continue
        if other.springboard!=edge or other.p.distance_to(a.p)>=reach:continue
        best=other
        reach=other.p.distance_to(a.p)
    return best

static func brace(s,a,c):
    var i=boost_index(s,a)
    if i<0 or not c.hold:
        a.brace=false
        return false
    var partner=helper(s,a)
    if partner!=null:
        if a.brace:return true
        a.start=a.p
        a.land=Vector2(partner.p.x,s.fences[i].position.y-.95)
        a.brace=false
        a.launch=s.tick
        a.vault=.001
        a.dir=Vector2.UP
        a.springboard=-1
        a.rest_hold=1
        s.show.vaults+=1
        s.event("boost",partner.p,partner.id,str(a.id))
        s.event("pass",a.p,a.id,"借力翻墙")
        s.say(partner,"走你！",35)
        return true
    a.brace=true
    a.springboard=i
    a.dir=Vector2.UP
    return true

static func pre_move(s,a,c):
    if a.vault>0.:
        var elapsed=s.tick-a.launch
        a.vault=minf(1.,elapsed/30.)
        a.p=a.start.lerp(a.land,smoothstep(0.,1.,a.vault))
        if elapsed>=30:
            a.p=a.land
            a.vault=0.
            # A wall behind us cannot trigger a second upward jump.
            # Keep the climb gesture live for the next span in the station.
            if s.level==16 and a.dir.y<-.6:a.rest_hold=0
            s.event("bump",a.p,a.id,"落地")
        return true
    if not c.hold:a.rest_hold=0
    if c.use and c.target=="descend":
        var i=return_wall(s,a)
        if i<0:
            s.deviation(a,"还没到墙边")
            return true
        a.start=a.p
        a.land=Vector2(a.p.x,s.fences[i].end.y+.9)
        a.launch=s.tick
        a.vault=.001
        a.dir=Vector2.DOWN
        a.brace=false
        a.rest_hold=1
        a.springboard=-1
        s.show.dropovers=s.show.get("dropovers",0)+1
        s.event("boost",a.p,a.id,"翻回")
        s.say(a,"翻回！",28)
        return true
    if a.brace and not c.hold:a.brace=false
    if a.brace and c.hold:
        # Pressing into a wall must not strobe the springboard off on
        # alternate ticks. A lateral or reverse stride still lets go.
        if c.d==Vector2.ZERO or (c.d.y<-.7 and absf(c.d.x)<.2):return true
    if a.brace:a.brace=false
    if c.use and c.target=="boost":return brace(s,a,c)
    if s.level in [14,55] and a.hand=="":
        a.helping=c.hold and c.target!="loot"
    return false

static func clockwork(s):
    if s.level==13:_cat(s)
    if s.level in [14,55]:_piano(s)

static func _run(s,dest,speed):
    var cat=s.items.loot
    if cat.p.distance_to(dest)<.055:return true
    var delta=cat.p.direction_to(dest)
    cat.yaw=atan2(delta.x,delta.y)
    cat.p=cat.p.move_toward(dest,speed*s.DT)
    cat.height=absf(sin(float(s.tick)*.38))*.105
    return cat.p.distance_to(dest)<.055

# Score corridors to cover by measuring how close each body comes to the
# segments the cat would run along. People in the air cannot close a lane.
static func _usable(a):
    return not a.caught and not a.escaped and a.fallen==0 and a.vault==0.

static func _distance(p,a,b):
    return p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))

static func _alley(s,sign_x):
    var x=sign_x*8.23
    var top=Vector2(x,-5.39)
    var foot=Vector2(x,-1.69)
    var inner=Vector2(sign_x*3.8,-4.8)
    var cost=0.
    for a in s.actors:
        if not _usable(a):continue
        var gap=minf(_distance(a.p,top,foot),_distance(a.p,inner,top))
        cost=maxf(cost,clampf((2.28-gap)*.92,0.,1.))
        if a.id==s.show.cat_chase:cost+=maxf(0.,a.p.x*sign_x)*.045
    var cart=s.items.cart
    var d=minf(_distance(cart.p,top,foot),_distance(cart.p,inner,top))
    return maxf(cost,clampf((2.22-d)*1.04,0.,1.))

static func _exit_choice(s):
    var l=_alley(s,-1)
    var r=_alley(s,1)
    var gap_cost=.57
    for a in s.actors:
        if not _usable(a) or a.p.y< -3.35:continue
        var gap=_distance(a.p,Vector2(0,-2.3),Vector2(0,1.52))
        gap_cost+=clampf((1.28-gap)*.6,0.,.68)
    if minf(l,r)>gap_cost:return 0
    return -1 if l<r else 1

static func _street_space(s,side):
    # A sprint is threatening from farther away. A still accomplice can wait
    # down the lane without scaring the cat prematurely.
    var left=Vector2(0,2.9)
    var right=Vector2(side*9.35,3.33)
    var space=7.0
    for a in s.actors:
        if not _usable(a) or a.p.x*side<0:continue
        if _distance(a.p,left,right)>1.52:continue
        space=minf(space,absf(a.p.x)-a.pace*.86)
    var cart=s.items.cart
    if cart.p.x*side>=0 and _distance(cart.p,left,right)<1.41:space=minf(space,absf(cart.p.x)-.74)
    return space

static func _cat(s):
    var cat=s.items.loot
    var st=s.show
    if cat.owner>=0 or cat.air>0 or st.cat==7:return
    if st.cat==0:
        var closest=5.8
        var observer=null
        cat.yaw=.45*sin(s.tick*.056)
        for a in s.actors:
            if not _usable(a) or not s.within(a.p,cat.p,closest):continue
            observer=a
            closest=a.p.distance_to(cat.p)
        if observer==null:return
        var dir=cat.p.direction_to(observer.p)
        cat.yaw=atan2(dir.x,dir.y)
        if closest>1.96+.54*observer.pace and observer.strike==0:return
        st.cat=1
        st.way=s.tick+39
        st.cat_chase=observer.id
        s.event("cat",cat.p,observer.id,"受惊")
        s.say(observer,"嘘！",29)
        return
    if st.cat==1:
        var side=_exit_choice(s)
        cat.yaw=signf(side)*PI/2.
        cat.height=.07*absf(sin(s.tick*.3))
        if s.tick<st.way:return
        st.cat=2 if side==0 else (4 if side<0 else 5)
        st.turn=0
        s.event("cat",cat.p,-1,"钻过门缝" if not side else ("钻西巷" if side<0 else "钻东巷"))
    elif st.cat in [4,5]:
        var side=-1 if st.cat==4 else 1
        var x=side*8.23
        # A new obstacle in the alley can make it double back mid-flight.
        if st.turn==0 and _alley(s,side)>.62 and _exit_choice(s)!=side:
            st.cat=9
            s.event("cat",cat.p,-1,"折返")
        elif st.turn==0:
            if _run(s,Vector2(x,-4.8),7.):st.turn=1
        elif st.turn==1:
            if _run(s,Vector2(x,-6.62),7.):st.turn=2
        else:
            cat.height=0.
    elif st.cat==9:
        if _run(s,Vector2(0,-4.79),7.):
            st.cat=1
            st.way=s.tick+13
    elif st.cat==2:
        if _run(s,Vector2(0,2.89),5.36):
            var goes_left=_street_space(s,-1)>_street_space(s,1)
            st.cat=3 if goes_left else 6
            s.event("cat",cat.p,-1,"转向街口" if goes_left else "溜出岔路")
    elif st.cat in [3,6]:
        var side=-1 if st.cat==3 else 1
        var dest=Vector2(10.92 if side>0 else -9.63,3.4)
        if _run(s,dest,5.8):return
        # No fixed collection point. Catchers can meet either run anywhere
        # along the street, provided they actually stop before the cat arrives.
        for a in s.actors:
            if not _usable(a) or a.hand!="" or a.rest<12 or a.id==st.ignore:continue
            if a.p.x*side<1.52 or not s.within(a.p,cat.p,.85):continue
            st.cat=8
            st.cat_ready=true
            st.way=s.tick+115
            st.catcher=a.id
            st.facing=side
            cat.height=0.
            s.event("cat",cat.p,a.id,"接应")
            s.say(a,"喵？",29)
            return
    elif st.cat==8:
        var pal=s.actors[st.catcher]
        if s.tick>=st.way or not _usable(pal) or pal.p.distance_to(cat.p)>1.48:
            st.cat=3 if st.facing<0 else 6
            st.cat_ready=false
            st.ignore=pal.id
            s.event("cat",cat.p,-1,"溜走了")

static func _piano(s):
    var st=s.show
    var piano=s.items.loot
    if st.recovery>0:
        st.recovery-=1
        # A hand on the fallen case rights it faster. This is especially
        # useful when the first musician is still flat on the ice.
        for a in s.actors:
            if a.helping and a.hand=="" and not a.caught and not a.escaped and a.fallen<=0 and a.get("pump",-1)<0 and s.within(a.p,piano.p,1.76):
                st.recovery=maxi(0,st.recovery-3)
                st.righting=s.tick
                if st.recovery==0:
                    s.event("ratchet",piano.p,a.id)
                    break
    for a in s.actors:a.lift=0.
    if piano.owner<0:
        st.held_by=-1
        st.touch=0
        st.wobble=maxi(0,st.wobble-1)
        st.load_dir=Vector2.ZERO
        return
    var owner=s.actors[piano.owner]
    var helper=-1
    var dist=1.94
    for a in s.actors:
        if a.id==owner.id or a.caught or a.escaped or a.fallen or not a.helping:continue
        if a.p.distance_to(piano.p)<dist and s.within(a.p,piano.p,dist):
            helper=a.id
            dist=a.p.distance_to(piano.p)
    var moving=owner.pace>.015
    var turns=moving and st.load_dir!=Vector2.ZERO and st.load_dir.dot(owner.motion.normalized())<.425
    if moving:st.load_dir=owner.motion.normalized()
    if helper>=0:
        if st.held_by!=helper:
            st.touch=0
            st.boot=s.tick
            s.event("squash",piano.p,helper)
        st.touch+=1
        if st.touch==10:
            s.event("pass",piano.p,helper,"托琴")
        if st.touch>=10:
            st.wobble=maxi(st.wobble-4,0)
            st.last_support=s.tick
            if moving:st.held_ticks+=1
            if st.touch>=24 and not st.help_ids.has(helper):st.help_ids.append(helper)
    elif moving:
        st.touch=0
        st.wobble+=1
        if turns and s.tick-st.last_support>9:st.wobble+=7
        if st.wobble>=132 and st.wobble<140 and s.tick-st.get("worry",-120)>69:
            st.worry=s.tick
            s.event("bell",piano.p,owner.id,"失衡")
        if st.wobble==180:s.event("ratchet",piano.p,owner.id)
    elif owner.rest>=14:
        # A planted foot buys breathing room, but cannot undo the whole tilt
        # in an instant. Resting on the pavement is quicker.
        if owner.rest%3==0:st.wobble=maxi(0,st.wobble-1)
    if turns and s.tick-st.bend_tick>27 and s.tick-st.last_support<8:
        st.bends+=1
        st.bend_tick=s.tick
        s.event("star",piano.p,owner.id)
    st.held_by=helper
    owner.lift=clampf((st.wobble-125)/88.,0.,1.)
    if st.wobble>=204:
        s.event("smash",piano.p,owner.id,"琴脚打滑")
        s.damage+=3600
        s._fall(owner,-1,Vector2.ZERO)
        st.wobble=0
        st.recovery=152
        s.say(owner,"搭把手……",88)

# Retractable bollards have gaps for people but not for bulky cargo.
# A high pass (measured at the parcel centre) can clear their caps.
const SCAN=1.27
static func scan(gates,p,q,clearance=0.):
    for g in gates:
        if g.v>=.72:continue
        var plane=g.rect.get_center().x
        if absf(p.x-q.x)<.00001:continue
        var face=plane+clearance*signf(p.x-plane)
        if absf(q.x-plane)>=absf(p.x-plane) and (q.x-plane)*(p.x-plane)>0.:continue
        if absf(p.x-plane)>clearance and (p.x-face)*(q.x-face)>0.:continue
        var y=lerpf(p.y,q.y,clampf((face-p.x)/(q.x-p.x),0.,1.))
        if y>=g.rect.position.y and y<=g.rect.end.y:return true
    return false
static func scan_hit(s,p,id):
    if s.tick-s.show.get("scan_hit",-94)<26:return
    s.show.scan_hit=s.tick
    s.show.scan_p=p
    s.event("knock",p,id)
    s.event("squash",p,id)
static func check_step(s,a,prev):
    if not scan(s.gates,prev,a.p,.488):return
    a.p.x=prev.x
    a.dash=false
    scan_hit(s,a.p,a.id)
static func check_air(s,o,prev):
    if o.height>SCAN or not scan(s.gates,prev,o.p):return
    o.p.x=prev.x
    o.vel.x*=-.61
    scan_hit(s,o.p,o.src)
static func load_in_air(s,o):
    if s.level not in [15,16] or s.car.loaded or o.air>15:return false
    if o.p.distance_to(s.car.p)>1.72 or scan(s.gates,o.p,s.car.p):return false
    s.car.loaded=true
    s.show.rolling=s.car.vel.length()>1.
    s.show.catch_tick=s.tick
    s.show.catch_driver=s.car.driver
    o.owner=-3
    o.air=0
    o.p=s.car.p
    o.vel=Vector2.ZERO
    o.height=0.
    s.event("pass",s.car.p,o.src,"飞车装货")
    s.event("take",s.car.p,s.car.driver,"loot")
    if s.car.driver>=0:s.say(s.actors[s.car.driver],"接住了！",54)
    return true
