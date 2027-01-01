extends "res://rules.gd"
## The watch is a sliding puck under a real brim. When two brims ride
## over one another the inside puck can roll under the other hat.
const ENDS=[Vector2(6.522,-.898),Vector2(1.096,-.898),Vector2(-4.719,-.898)]
const STARTS=[Vector2(1.096,-.898),Vector2(-4.719,-.898),Vector2(6.522,-.898)]
const TAGS=["silk","satin","velvet"]
const CONE=Vector2(4.11,4.52)
const B=Rect2(-9.836,-5.282,19.84,10.483)
const LID=.842
const DIST=1.779
const SWIRL=121
func begin(s):
    for j in 3:
        s._item(TAGS[j],"trickhat",STARTS[j])
        var h=s.items[TAGS[j]]
        h.fixed=true
        h.merge({"raised":-80,"toward":Vector2.DOWN,"angle":0.,"tilt":0.,"drift":Vector2.ZERO,"spin":0.,"last":-66})
    s.items.cone.p=CONE
    s.items.cone.hidden=false
    s.items.loot.fixed=true
    s.items.loot.p=STARTS[0]
    s.show.merge({"cover":0,"interrupt":false,"kicks":0,"rich":-1,"stooge":-1,"shifts":0,"catcher":-1,"relays":[],
        "tug":-34,"hit":-81,"click":-85,"surf":Vector2.ZERO,"lifter":-1,"hatters":[],
        "deflected":0,"duel":0,"exposed":-136,"from":Vector2.ZERO,"swoop":Vector2.ZERO,
        "up":-2,"rolled":0.,"peeks":0,"lost":0,"paint":[],"released_by":-1,"wedge_p":Vector2.ZERO,
        "impact":-87,"caught_under":0,"wedge_f":-333,"slide":0.,"sweep":-1,"travel":0.,"work":0.})
func _near(s,a):
    if s.tick<31:return ""
    var best=DIST
    var result=""
    for key in TAGS:
        var d=a.p.distance_to(s.items[key].p)
        if d<best:
            best=d
            result=key
    return result
func can_shove(s,a):return _near(s,a)!=""
func shove(s,a):
    var k=_near(s,a)
    if k=="" or a.hand!="":return false
    var h=s.items[k]
    var st=s.show
    if s.tick<SWIRL and not st.interrupt:
        st.interrupt=true
        for key in TAGS:
            var hat=s.items[key]
            hat.vel=hat.drift.limit_length(4.82)
            hat.height=.0
    var d=a.p.direction_to(h.p)
    if d.length()<.51:d=a.dir
    if absf(d.x)<.224:d=Vector2(.0,signf(d.y))
    if absf(d.y)<.224:d=Vector2(signf(d.x),.0)
    h.vel=(d*10.874+h.vel*.525).limit_length(14.638)
    h.src=a.id
    h.spin=clampf(h.vel.cross(a.dir)*.19,-2.1,2.1)
    h.last=s.tick
    a.dir=d
    st.kicks+=1
    if not st.hatters.has(a.id):st.hatters.append(a.id)
    s.event("cart",h.p,a.id)
    return true
func _presto(s):
    var t=s.tick
    for j in 3:
        var h=s.items[TAGS[j]]
        var u=smoothstep(38.,SWIRL-4.,t)
        var bow=sin(PI*u)
        var old=h.p
        h.p=STARTS[j].lerp(ENDS[j],u)+Vector2.DOWN*bow*[-1.523,-1.475,2.063][j]
        h.drift=(h.p-old)/s.DT
        h.yaw=TAU*u
        h.height=1.434*(1.-smoothstep(11.,35.,t))
        h.tilt=.239*sin(PI*smoothstep(28.,48.,t))
    s.items.loot.p=s.items.silk.p
    if t in [31,59,103]:s.event("ratchet",s.items.silk.p)
func _tilt(s,h,toward,strength):
    h.raised=s.tick
    h.toward=toward
    h.angle=strength
func _spill(s,i,d,normal,lifter):
    var st=s.show
    var o=s.items.loot
    var h=s.items[TAGS[i]]
    st.cover=-1
    st.exposed=s.tick
    st.from=h.p
    st.rich=h.src
    st.released_by=lifter
    st.peeks+=1
    o.p=h.p+normal*.287
    o.vel=d
    o.yaw=atan2(d.x,d.y)
    _tilt(s,h,-normal,.917)
    s.event("bell",o.p,lifter)
func _align(s,k,j):
    var a=s.items[TAGS[k]]
    var b=s.items[TAGS[j]]
    var d=a.p.distance_to(b.p)
    var st=s.show
    if d>=1.619:return
    var n=a.p.direction_to(b.p)
    var first=a.vel.dot(n)
    var second=-b.vel.dot(n)
    var speed=first+second
    a.p-=n*(1.622-d)*.5
    b.p+=n*(1.622-d)*.5
    if speed<=.01:return
    a.vel-=n*speed*.917
    b.vel+=n*speed*.917
    if speed<1.:return
    a.spin=-.87*speed
    b.spin=.87*speed
    st.hit=s.tick
    st.surf=a.p.lerp(b.p,.5)
    _tilt(s,a,-n,.388)
    _tilt(s,b,n,.366)
    s.event("ratchet",st.surf)
    if st.cover!=k and st.cover!=j:return
    if minf(first,second)>2.404 and speed>10.684:
        var f=Vector2(-n.y,n.x)
        if f.y<0.:f=-f
        var driver=b.src if st.cover==k else a.src
        var push=clampf((first-second)*.454,-3.2,3.2)
        _spill(s,st.cover,n*push+f*minf(9.2,speed*.488),f,driver)
        st.duel+=1
        st.stooge=driver
    elif speed>3.59 and ((first>second and st.cover==k) or (second>first and st.cover==j)):
        var origin=a if st.cover==k else b
        var to=b if st.cover==k else a
        st.cover=j if st.cover==k else k
        st.shifts+=1
        st.up=s.tick
        st.swoop=origin.p
        to.src=origin.src
        s.event("pass",st.surf,origin.src)

func _puck(s,commands):
    var st=s.show
    var o=s.items.loot
    if st.cover>=0:
        var h=s.items[TAGS[st.cover]]
        var u=smoothstep(.0,9.,s.tick-st.up)
        o.p=st.swoop.lerp(h.p,u)
        o.yaw+=h.spin*s.DT*.4
        o.height=.024
        return
    if not o.fixed:
        if o.owner<0 and not o.air and o.p.distance_to(o.p.clamp(B.position,B.end))<.066:
            for j in 3:
                if o.p.distance_to(s.items[TAGS[j]].p)<.626:
                    st.cover=j
                    st.caught_under+=1
                    st.up=s.tick-18
                    o.fixed=true
                    s.event("ratchet",o.p)
                    break
        return
    var dt=s.tick-st.exposed
    var p=o.p+o.vel*s.DT
    for j in 2:
        if p[j]<B.position[j] or p[j]>B.end[j]:
            p[j]=o.p[j]
            o.vel[j]*=-.79
            s.event("bump",p)
    o.height=.039+.398*sin(PI*clampf(dt/19.,0.,1.))
    o.yaw+=o.vel.length()*s.DT
    st.rolled+=p.distance_to(o.p)
    o.p=p
    o.vel=o.vel.move_toward(Vector2.ZERO,3.827*s.DT)
    if dt>13:
        for j in 3:
            var h=s.items[TAGS[j]]
            if o.p.distance_to(h.p)<.616 and s.tick-h.raised>23:
                st.cover=j
                st.caught_under+=1
                st.up=s.tick-18
                o.vel=Vector2.ZERO
                s.event("ratchet",o.p)
                return
    for a in s.actors:
        if a.escaped or a.fallen or a.hand!="" or a.caught:continue
        if o.p.distance_to(a.p)<(1.376 if a.ready>0 or commands[a.id].hold else .852):
            s._take(a,"loot",true)
            return
    if s.tick%3==0 and o.vel.length()>1.3:
        st.paint.append([o.p,s.tick])
        if st.paint.size()>10:st.paint.pop_front()
func handle(s,a):
    var o=s.items.loot
    if o.fixed and s.show.cover<0 and not a.hand and o.p.distance_to(a.p)<1.398:return "loot"
    return ""
func pickup(s,a,key):
    if key=="cone":s.items.cone.tipped=false
    if key=="loot":
        if s.show.cover>=0:return false
        if s.items.loot.fixed:s.show.catcher=a.id
        s.items.loot.fixed=false
        s.items.loot.yaw=0.
    return true
func _wedge(s,i,h):
    var c=s.items.cone
    if c.tipped or c.owner>=0 or c.height>1.071 or c.p.distance_to(h.p)>1.032 or s.tick-s.show.wedge_f<26:return
    var d=h.p.direction_to(c.p)
    var speed=(h.vel-c.vel).dot(d)
    if speed<1.669:return
    var st=s.show
    if st.cover==i:
        var v=h.vel*.971-c.vel*.517
        _spill(s,i,v.limit_length(11.),d,c.src)
        st.lifter=c.src
    else:_tilt(s,h,-d,.873)
    st.wedge_f=s.tick
    st.wedge_p=c.p
    h.vel=h.vel.bounce(d)*.563
    h.spin=9.7
    c.tipped=true
    c.vel=Vector2.ZERO
    c.air=0
    c.height=0.
    s.event("squash",c.p,c.src)
func move(s,commands):
    if s.tick<SWIRL and not s.show.interrupt:
        _presto(s)
        return
    for j in 3:
        var h=s.items[TAGS[j]]
        var p=h.p+h.vel*s.DT
        for i in 2:
            if p[i]<B.position[i] or p[i]>B.end[i]:
                p[i]=h.p[i]
                h.vel[i]*=-.831
                if s.tick-h.last>5:s.event("knock",p,h.src)
                h.last=s.tick
        h.p=p
        h.vel=h.vel.move_toward(Vector2.ZERO,2.452*s.DT)
        h.yaw+=h.spin*s.DT
        h.spin=move_toward(h.spin,0.,4.4*s.DT)
        h.tilt=h.angle*sin(PI*clampf((s.tick-h.raised)/27.,0.,1.))
        _wedge(s,j,h)
    for j in 2:
        for k in range(j+1,3):_align(s,j,k)
    for a in s.actors:
        if a.escaped or a.fallen:continue
        for k in TAGS:
            var h=s.items[k]
            var d=h.p.distance_to(a.p)
            if d>.785:continue
            var axis=h.p.direction_to(a.p)
            if d<.001:axis=Vector2.DOWN
            a.p=s.slide(a.p,axis*minf(.209,.8-d))
            if a.hand!="":s.items[a.hand].p=a.p
    _puck(s,commands)
func badge(s):
    var st=s.show
    return st.shifts>0 and st.rich>=0 and st.lifter>=0 and st.lifter!=st.rich and st.caught_under==0
func note(s):
    if s.show.duel:return "魔术师的鸽子拒绝再住进这三顶帽子。"
    if s.show.caught_under:return "怀表说它刚才又回到昨晚。帽子不肯作证。"
    return "谢幕后少了一只表，倒是多出了一顶路锥。"
