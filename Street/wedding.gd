extends "res://rules.gd"
## A train of standing place cards can run either way. Once the tray has
## slipped out from under the cake, the moving napery exerts kinetic friction.
const Y=-.57
const X=-1.27
const HORIZONTAL=Rect2(-7.68,Y-.81,15.36,1.62)
const VERTICAL=Rect2(X-.834,-4.05,1.668,8.18)
const CORNERS=[Vector2(X,4.36),Vector2(-7.89,Y),Vector2(7.9,Y)]
const AXES=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]
const WHIP=Vector2(4.84,Y)
const POT=Vector2(-6.71,Y)
const STEP=.712
const M=21
const N=11
const CLOTH=Vector2(-4.39,2.83)
const LID=.92
static func place(i):
    if i<M:return Vector2(7.12-i*STEP,Y-.467)
    return Vector2(X+.498,-3.52+(i-M)*STEP)
static func flat(p):return HORIZONTAL.has_point(p) or VERTICAL.has_point(p)
static func on_table(s,p):return s.show.stage==1 and flat(p)

func begin(s):
    var o=s.items.loot
    o.fixed=true
    o.height=LID
    o.p=WHIP
    s._item("napkin","linen",CLOTH)
    s.fences.append(HORIZONTAL)
    s.fences.append(VERTICAL)
    s.show.merge({"stage":0,"time":[],"falling":[],"punch":[],"by":[],"runners":[0.,0.,0.],
        "yank":[0.,0.,0.],"roller":[0.,0.,0.],"holding":[-1,-1,-1],"last":[-1,-1,-1],
        "cards":0,"cascade":0,"starter":-1,"nudge":-1,"serve":-1,"recipient":-1,
        "edge":-100,"free":-300,"spin":0.,"cut":false,"goo":false,"spoiled":0,"sauce":-200,
        "washed":-300,"removed":false,"twirl":0.,"rings":[],"wedge":-100,"dry":false,
        "crest":-200,"run_dir":0.,"bend_id":-1,"jam":-1,"spark":Vector2.ZERO,"swept":0,"clink":-180,"tips":0})
    for i in M+N:
        s.show.time.append(-600)
        s.show.falling.append(0)
        s.show.punch.append(0.)
        s.show.by.append(-1)
    for a in s.actors:
        a.runner=-1
        a.tug=0.

func ready(s):return s.show.stage>=2 and not s.show.goo

static func _find(s,a):
    var best=1.83
    var index=-1
    for i in M+N:
        if s.show.time[i]>-550:continue
        var dist=a.p.distance_to(place(i))
        if dist<best:
            best=dist
            index=i
    return index

static func tilt(s,a):
    if a.hand!="" or a.runner>=0 or a.escaped or a.caught or a.fallen>0 or a.cool>0:return [-1,0.]
    var i=_find(s,a)
    if i<0:return [-1,0.]
    return [i,lean(i,a)]

static func lean(i,a):
    var axis=Vector2.LEFT if i<M else Vector2.DOWN
    var head=(place(i)-a.p).dot(axis)
    var force=signf(head) if absf(head)>.32 else signf(a.dir.dot(axis))
    return force if force!=0. else 1.

func can_shove(s,a):
    return a.hand=="" and a.runner<0 and _find(s,a)>=0

func handle(s,a):
    var st=s.show
    if a.runner>=0:return "fringe"
    if a.hand!="":return ""
    if st.stage>=2 and s.items.loot.owner==-1 and s.within(a.p,s.items.loot.p,1.511):return "loot"
    for i in 3:
        if st.holding[i]<0 and a.p.distance_to(CORNERS[i])<1.37:return "fringe"
    if s.items.napkin.owner<0 and s.items.napkin.air==0 and a.p.distance_to(s.items.napkin.p)<1.54:return "napkin"
    if st.stage==1 and a.p.distance_to(s.items.loot.p)<1.48:return "table"
    return ""

func use(s,a,c):
    if c.use and c.target=="fringe" and handle(s,a)=="fringe":
        for i in 3:
            if a.p.distance_to(CORNERS[i])>=1.37 or s.show.holding[i]>=0:continue
            a.runner=i
            s.show.holding[i]=a.id
            s.show.last[i]=a.id
            a.dir=-AXES[i]
            a.tug=0.
            s.event("spool",a.p,a.id)
            return true
    if c.use and c.target=="table" and handle(s,a)=="table":
        a.ready=20
        return true
    return false

func _leave(s,a):
    var st=s.show
    var i=a.runner
    if i<0:return
    st.holding[i]=-1
    st.yank[i]=minf(st.yank[i]+a.tug*.54,1.1)
    a.runner=-1
    a.tug=0.
    s.event("spool",a.p,a.id)

func before(s,a,c):
    var st=s.show
    if a.runner<0:return false
    if not c.hold or c.ram or c.toss:
        _leave(s,a)
        return false
    var i=a.runner
    var d=AXES[i]
    a.dir=-d
    a.rest=0
    var stride=maxf(.0,c.d.dot(d))
    var input=.555+.445*stride
    a.tug=move_toward(a.tug,input,.055)
    st.yank[i]=a.tug
    st.last[i]=a.id
    if c.d.length()>.04:
        var step=d*(c.d.dot(d)*(3.97 if c.run else 2.64)*s.DT)
        a.p=s.slide(a.p,step)
        a.step+=step.length()
        a.pace=step.length()*14.
    return true

func _start(s,i,d,force,id):
    var st=s.show
    if st.time[i]>-550:return
    st.time[i]=s.tick
    st.falling[i]=d
    st.punch[i]=force
    st.by[i]=id
    st.cards+=1
    if s.tick-st.clink>=7:
        s.event("keycap",place(i),id)
        st.clink=s.tick

func _kick(s,p,d,id):
    var st=s.show
    var o=s.items.loot
    if st.stage>1 or p.distance_to(o.p)>.926:return
    if st.cut:return
    if st.stage==0:
        if absf(d.x)<.45:return
        st.stage=1
        st.free=s.tick
        st.starter=id
        o.vel=d*7.79
        s.event("china",o.p,id)
    elif absf(o.vel.normalized().dot(d))<.451 and absf(o.p.x-X)<.826 and absf(o.p.y-Y)<.511:
        st.cut=true
        st.nudge=id
        o.vel=o.vel*.053+d*5.41
        s.event("pinball",p,id)
    elif o.vel.dot(d)<-2.6:
        _pop(s,Vector2.DOWN*8.)
    else:o.vel=(o.vel+d*.437).limit_length(8.38)

func shove(s,a):
    if not can_shove(s,a):return false
    var i=_find(s,a)
    var force=lean(i,a)
    a.dir=a.p.direction_to(place(i))
    _start(s,i,force,1.,a.id)
    return true

func _pop(s,v):
    var st=s.show
    var o=s.items.loot
    st.stage=2
    st.edge=s.tick
    o.fixed=false
    o.air=27
    o.height=.931
    o.src=-4
    o.vel=v.limit_length(7.6)
    o.p+=v.normalized()*.19
    s.event("spring",o.p,st.starter)

func pickup(s,a,key):
    if a.runner>=0:return false
    if key=="loot":
        if s.show.stage<2:return false
        if s.items.loot.air>0:s.show.recipient=a.id
    return true

func can_catch(s,a,o):
    if a.runner>=0:return false
    if o.kind=="silver_plate" and s.tick-s.show.edge<=6:return false
    return true

func lands(s,k,o):
    if k=="napkin" and flat(o.p):
        o.height=LID
        o.vel=Vector2.ZERO
        s.event("squash",o.p,o.src)
        return true
    return false

func _line(s):
    var st=s.show
    var o=s.items.loot
    var cloth=s.items.napkin
    for i in M+N:
        var age=s.tick-st.time[i]
        var x=place(i)
        if age>550:
            if cloth.air>0 and cloth.p.distance_to(x)<.58 and cloth.height<1.46:
                var d=Vector2.LEFT if i<M else Vector2.DOWN
                var direction=signf(d.dot(cloth.vel))
                _start(s,i,direction if direction!=0 else 1.,.915,cloth.src)
            continue
        if age==5 and i==M+4:
            st.crest=s.tick
            st.run_dir=st.falling[i]
            st.bend_id=st.by[i]
            s.event("spool",x,st.by[i])
        if age==5:
            var dir=st.falling[i]
            var axis=Vector2.LEFT if i<M else Vector2.DOWN
            _kick(s,x,axis*dir,st.by[i])
            var next=int(i+dir)
            if next>=0 and next<M+N and (next<M)==(i<M) and st.time[next]<-550:
                _start(s,next,dir,st.punch[i],st.by[i])
        if age==199 and st.stage<2:
            st.time[i]=-600
            st.falling[i]=0

func _napery(s):
    var st=s.show
    var o=s.items.loot
    var cloth=s.items.napkin
    for i in 3:
        if st.holding[i]>=0:
            var a=s.actors[st.holding[i]]
            if a.fallen or a.escaped:_leave(s,a)
        else:st.yank[i]=move_toward(st.yank[i],0.,.0245)
        var speed=st.yank[i]
        st.roller[i]=lerpf(st.roller[i],speed,.32)
        var k=st.roller[i]
        st.runners[i]+=k*s.DT*7.81
        if k<.101:continue
        var rect=VERTICAL if i==0 else HORIZONTAL
        if not rect.grow(.061).has_point(o.p):continue
        var d=AXES[i]
        if s.tick%15==0:s.event("ratchet",CORNERS[i],st.last[i])
        if st.stage==0 and k>.815:
            st.starter=st.last[i]
            st.stage=1
            st.free=s.tick
            o.vel=d*5.56
            s.event("china",o.p,st.starter)
        if st.stage!=1:continue
        if i==0 and absf(o.vel.x)>1.:
            st.cut=true
            st.nudge=st.last[i]
        st.swept+=1
        o.vel=o.vel.lerp(d*(5.82+k*2.85),.251*k)
        st.twirl+=o.vel.x*.002

func _tray(s):
    var st=s.show
    var o=s.items.loot
    var cloth=s.items.napkin
    if st.stage==1:
        # The silk stays in motion briefly behind the last toppling card.
        # The leading silver edge bites into it as the two runners overlap.
        if s.tick-st.crest<39 and absf(o.p.x-X)<.837 and absf(o.p.y-Y)<.77 and not st.cut:
            st.cut=true
            st.nudge=st.bend_id
            o.vel=Vector2(o.vel.x*.053,st.run_dir*5.4)
            s.event("pinball",o.p,st.nudge)
        if st.cut and absf(o.p.y-Y)>.1 and absf(o.p.x-X)<1.01:
            o.vel.x=lerpf(o.vel.x,(X-o.p.x)*2.8,.33)
        o.p+=o.vel*s.DT
        o.vel=o.vel.move_toward(Vector2.ZERO,.936*s.DT)
        st.spin+=o.vel.length()*s.DT*1.73
        o.yaw=st.spin
        if cloth.owner<0 and not cloth.air and o.p.distance_to(cloth.p)<.879 and s.tick-st.wedge>36:
            # The soft folded end acts like a ramp along its crease.
            st.wedge=s.tick
            st.nudge=cloth.src
            _pop(s,Vector2(o.vel.x*.55,6.74))
        elif o.p.distance_to(POT)<.696:
            st.spoiled+=1
            st.sauce=s.tick
            st.goo=true
            st.spark=o.p
            s.event("splash",o.p)
            _pop(s,Vector2(-1.11,6.59))
        elif not flat(o.p):_pop(s,o.vel)
    if st.goo:
        if (cloth.air==0 or cloth.height<1.31) and cloth.p.distance_to(o.p)<1.39 and (cloth.owner<0 or cloth.owner!=o.owner):
            st.goo=false
            st.washed=s.tick
            s.event("prism",o.p,cloth.owner)
    if cloth.owner<0 and cloth.air==0 and flat(cloth.p) and s.tick-st.wedge>46:
        # A cloth draped over a place setting can still be retrieved.
        cloth.height=.914

func move(s,_orders):
    _line(s)
    _napery(s)
    _tray(s)

func badge(s):
    var st=s.show
    return st.cards>=6 and st.cut and st.starter!=st.nudge and st.recipient>=0 and st.spoiled==0

func note(s):
    if s.show.spoiled:return "新娘前一秒还在找银盘，下一秒就开始找餐巾。"
    if s.show.cut:return "蛋糕留在原地。银盘在十字路口拐了个弯。"
    return "证婚人在笔录里加了一句，婚礼照常进行。"
