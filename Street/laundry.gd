extends "res://rules.gd"
## The two hems of one bedspread. Endpoints can be carried singly, dragged,
## pivoted or hauled apart. All collisions are in cloth coordinates.
const WEST=Vector2(-3.74,4.21)
const EAST=Vector2(.37,4.21)
const RAIL=-4.46
const START=5.32
const BREAK=.51
const DROP=61
const BENCH=Rect2(-1.04,.962,4.16,.662)
const BASKET=0
const FALL=1
const SLING=2
const FREE=3
const CHIPS=4

func begin(s):
    s.fences.append(BENCH)
    var o=s.items.loot
    o.fixed=true
    o.p=Vector2(START,RAIL)
    o.height=1.62
    s._item("pillow","pillow",Vector2(-1.58,1.58))
    s.items.pillow.height=3.35
    s.items.pillow.fixed=true
    s.show.merge({"ends":[WEST,EAST],"pair":[-1,-1],"middle":WEST.lerp(EAST,.5),"width":WEST.distance_to(EAST),
        "tug":0.,"stretch":0.,"sag":0.,"swish":-92,"v":0.,"cabin":START,"mover":-1,"kicked":-99,
        "stage":BASKET,"launch":-600,"cycle":0,"fall":-610,"into":Vector2.ZERO,"lifted":-221,
        "crash":-320,"scatter":Vector2.ZERO,"count":0,"weight":0.,"slide":.0,"drift":.0,
        "flick":false,"sprung":false,"cushion":false,"caught":-1,"timber":-1,"tray":0,"pillow":0,"cradled":false,
        "both":0,"clank":-123,"toss_axis":Vector2.DOWN,"travel":0.,"fold":false,"help":[]})
    for a in s.actors:a.hem=-1

func floor_at(s,p,r):
    if r<.28 or not s.show.has("cabin"):return true
    var q=(p-Vector2(s.show.cabin,RAIL)).abs()
    return q.x>.896+r or q.y>.58+r

func _clear_trolley(s):
    for a in s.actors:
        if a.escaped or a.caught:continue
        var q=a.p-Vector2(s.show.cabin,RAIL)
        if absf(q.x)>=1.216 or absf(q.y)>=.90:continue
        # Caster wheels catch a coat. Slide the passenger in front of
        # the cart until they sidestep. The mattress is not a tunnel.
        if absf(q.x)>absf(q.y):
            a.p.x=s.show.cabin+(1.228 if q.x>=0. else -1.228)
        else:a.p.y=RAIL+(.917 if q.y>=0. else -.917)
        if a.hand!="":s.items[a.hand].p=a.p

func ready(s):return s.show.stage==FREE

func handle(s,a):
    if a.hem>=0:return "unpin"
    if a.hand!="":return ""
    if s.show.stage==FREE and not s.items.loot.fixed and s.items.loot.owner<0 and s.within(a.p,s.items.loot.p,1.46):return "loot"
    for i in 2:
        if s.show.pair[i]<0 and s.within(s.show.ends[i],a.p,1.27):return "hem"+str(i)
    return ""

func use(s,a,c):
    var st=s.show
    if a.hem>=0:
        if c.toss or c.ram:
            st.flick=true
            a.strike=11
        if c.use and c.target=="unpin":
            _release(s,a)
        return true
    if c.use and c.target=="unpin":return true
    if c.use and c.target.begins_with("hem") and handle(s,a)==c.target:
        var index=int(c.target.right(1))
        st.pair[index]=a.id
        a.hem=index
        a.ready=0
        s.event("spool",a.p,a.id)
        return true
    return false

func _release(s,a):
    if a.hem<0:return
    s.show.pair[a.hem]=-1
    a.hem=-1
    s.event("squash",a.p,a.id)

func speed(s,a,v):
    if a.hem<0:return v
    if s.show.stage==SLING:return v*.81
    return v*.926

func can_shove(s,a):
    return a.hand=="" and a.hem<0 and s.show.stage==BASKET and s.within(a.p,Vector2(s.show.cabin,RAIL),2.04)

func shove(s,a):
    if a.hem>=0:return true
    if not can_shove(s,a):return false
    s.show.v=minf(.114,s.show.v+.069)
    s.show.mover=a.id
    s.show.kicked=s.tick
    s.event("cart",Vector2(s.show.cabin,RAIL),a.id)
    return true

func can_catch(s,a,o):
    if a.hem>=0:return false
    if o.kind=="china_bunny" and s.show.stage!=FREE:return false
    return true

func pickup(s,a,k):
    if a.hem>=0:return false
    if k=="loot":
        if not ready(s):return false
        if s.items.loot.air>0:s.show.caught=a.id
    return true

func thrown(s,a,k,forced):
    if k=="loot" and forced:_break(s,a.p)
    if k=="pillow":s.show.pillow=3

func _break(s,p):
    var st=s.show
    st.stage=CHIPS
    st.count+=1
    st.crash=s.tick
    st.scatter=p
    var o=s.items.loot
    o.hidden=true
    o.fixed=true
    o.owner=-1
    o.air=0
    o.vel=Vector2.ZERO
    s.event("shatter",p)
    s.damage+=1740

func lands(s,k,o):
    if k=="loot":
        var pillow=s.items.pillow
        if pillow.air==0 and pillow.owner<0 and o.p.distance_to(pillow.p)<1.27:
            s.show.cushion=true
            o.height=.19
            o.vel=Vector2.ZERO
            s.event("squash",o.p)
        elif not _cover(s,o.p):
            _break(s,o.p)
        return true
    return false

func _cloth(s):
    var st=s.show
    var t=s.tick
    var was=st.middle
    var span=st.width
    var grips=0
    for i in 2:
        var id=st.pair[i]
        if id<0:continue
        var a=s.actors[id]
        if a.escaped or a.caught or a.fallen:
            _release(s,a)
            continue
        st.ends[i]=a.p
        grips+=1
    var delta=st.ends[1]-st.ends[0]
    var d=delta.length()
    if grips and d>(5.71 if grips==2 else 4.42):
        for i in 2:
            if grips==1 and st.pair[i]>=0:continue
            var factor=.5 if grips==2 else 1.
            var excess=d-(5.71 if grips==2 else 4.42)
            var n=delta.normalized()*(1. if i==0 else -1.)
            st.ends[i]=s.slide(st.ends[i],n*excess*factor)
            if st.pair[i]>=0:
                s.actors[st.pair[i]].p=st.ends[i]
        if t-st.clank>72:
            s.event("spool",st.middle)
            st.clank=t
    st.width=st.ends[0].distance_to(st.ends[1])
    st.tug=lerpf(st.tug,(st.width-span)*60.,.38)
    st.middle=st.ends[0].lerp(st.ends[1],.5)
    st.into=lerp(st.into,(st.middle-was)*60.,.38)
    st.stretch=smoothstep(2.09,5.16,st.width) if grips==2 else 0.
    st.sag=lerpf(st.sag,.37 if st.stage==SLING else .169 if grips>0 else .019,.33)
    st.tray=grips
    if grips==2:st.both+=1

func _cover(s,p):
    var st=s.show
    if st.tray<2 or st.width<1.94:return false
    var x=st.ends[0].direction_to(st.ends[1])
    var r=p-st.middle
    if absf(r.dot(x))>st.width*.5-.215 or absf(r.cross(x))>1.217:return false
    var o=s.items.loot
    o.fixed=true
    o.height=.441
    o.air=0
    o.vel=Vector2.ZERO
    st.stage=SLING
    st.lifted=s.tick
    st.cradled=true
    st.help=st.pair.duplicate()
    st.travel=0.
    st.slide=r.dot(x)/st.width
    st.drift=-.319
    st.weight=0.
    st.swish=s.tick
    st.sprung=st.width>4.63
    s.event("squash",p)
    return true

func _fly(s):
    var st=s.show
    var o=s.items.loot
    var across=st.ends[0].direction_to(st.ends[1])
    var axis=Vector2(-across.y,across.x)
    if axis.dot(st.into)<-1.73:axis*=-1.
    if st.into.length()<=1.73 and axis.y<0.:axis*=-1.
    var v=axis*(7.15+st.stretch*4.12)+st.into*.59
    o.p=st.middle+across*clampf(st.slide,-.34,.34)*st.width
    o.vel=v.limit_length(14.)
    o.air=32
    o.fixed=false
    o.src=-4
    o.height=.711
    st.launch=s.tick
    st.toss_axis=axis
    st.stage=FREE
    st.sprung=true
    st.swish=s.tick
    s.event("spring",o.p)
    for id in st.pair.duplicate():
        if id>=0:_release(s,s.actors[id])

func _lower(s):
    var st=s.show
    var o=s.items.loot
    o.air=0
    o.vel=Vector2.ZERO
    o.fixed=false
    o.height=.19
    st.stage=FREE
    st.fold=true
    s.event("china",o.p)
    for id in st.pair.duplicate():
        if id>=0:_release(s,s.actors[id])

func _pillow(s):
    var st=s.show
    var p=s.items.pillow
    var t=s.tick
    if t<=42:
        var u=t/42.
        p.p=Vector2(-1.58,1.58+u*2.58)
        p.height=3.35-3.21*u*u
    elif t<=84:
        if t==43:
            st.swish=t
            s.event("squash",p.p)
        var u=(t-42)/42.
        p.p=Vector2(-1.58+u*3.54,4.16-u*1.71)
        p.height=.14*(1.-u)+sin(u*PI)*1.32
        if t==84:
            p.fixed=false
            st.pillow=2
            s.event("squash",p.p)

func move(s,_orders):
    var st=s.show
    var o=s.items.loot
    var t=s.tick
    _cloth(s)
    _pillow(s)
    if st.stage==BASKET:
        if t-st.cycle>=212:st.v=maxf(st.v,.025)
        st.cabin=maxf(BREAK,st.cabin-st.v)
        _clear_trolley(s)
        o.p=Vector2(st.cabin,RAIL)
        o.height=1.62
        if st.v>.02 and t%24==0:s.event("ratchet",o.p)
        if st.cabin<=BREAK:
            st.stage=FALL
            st.fall=t
            st.travel=st.v
            s.event("spool",o.p)
    elif st.stage==FALL:
        var u=clampf((t-st.fall)/float(DROP),0.,1.)
        var d=st.travel*DROP*.37
        o.p=Vector2(BREAK-d*u,RAIL+3.78*u)
        o.height=1.62+.97*sin(PI*u)-1.26*u*u
        var p=s.items.pillow
        # A flying pillow can knock the rabbit sideways before it lands.
        if p.air>0 and p.p.distance_to(o.p)<1.04 and absf(p.height-o.height)<.792:
            o.vel=(p.vel*.53+Vector2(-d,2.)).limit_length(9.)
            o.air=31
            o.height=.77
            o.fixed=false
            o.src=-4
            st.cushion=true
            p.vel*=-.17
            st.stage=FREE
            st.launch=t
            s.event("squash",o.p)
        elif t-st.fall>=DROP:
            if not _cover(s,o.p):
                if p.owner<0 and not p.air and not p.fixed and p.p.distance_to(o.p)<1.11:
                    o.height=.26
                    o.fixed=false
                    st.stage=FREE
                    st.cushion=true
                    s.event("squash",o.p)
                else:_break(s,o.p)
    elif st.stage==SLING:
        var age=t-st.lifted
        var axis=st.ends[0].direction_to(st.ends[1])
        var vel=st.into.dot(axis)
        st.drift=st.drift*.938-st.slide*.59-vel*.026
        st.slide+=st.drift*s.DT
        o.p=st.middle+axis*st.slide*st.width
        o.height=maxf(.129,.71-st.sag-sin(age*.31)*.17*exp(-age*.042))
        st.travel+=st.into.length()*s.DT
        if st.tray<2 or st.width<2.19:
            _lower(s)
        elif st.flick or age>7 and (st.sprung or st.width>4.62 and st.tug>1.8):
            _fly(s)
        elif absf(st.slide)>.545:_break(s,o.p)
    elif st.stage==CHIPS and t-st.crash>=89:
        st.stage=BASKET
        st.cycle=t
        st.cabin=START
        st.v=.044
        o.hidden=false
        o.p=Vector2(START,RAIL)
        o.height=1.62
        s.event("china",o.p)
    st.flick=false

func badge(s):
    return s.show.sprung and s.show.caught==s.show.mover and s.show.caught>=0 and s.show.caught not in s.show.help
func note(s):
    if s.show.count:return "瓷兔没了 %d 只。旅馆决定先查查洗衣机。"%s.show.count
    if s.show.fold:return "客房部登记了两床被子。送上车的那床格外沉。"
    if s.show.cushion:return "目击者说是枕头先动的手。"
    return "旅馆收到了楼下住客的投诉。天上掉下来一只兔子。"
