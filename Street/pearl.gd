extends "res://rules.gd"
## The pearl rolls in a stitched trough. q is measured in panels of
## cloth, velocity in metres per second. The surface moves with its poles.
const Hall=preload("res://atlas_reprise.gd")
const DRUMS=Hall.DRUMS
const CART=Vector2(10.841,1.033)
const PUSH=9.933
const WELL=Vector2(11.049,-1.156)
const DROP=Vector2(9.19,-1.175)
const BRINK=Vector2(-7.731,2.386)
const MOUTHS=["face","fin"]
const RODS=[Vector2(9.236,1.602),Vector2(9.15,-3.832),Vector2(4.837,-1.886),Vector2(-.611,-2.563),Vector2(-3.375,1.362)]
const MAX=5.71
const HIGH=1.252
const LOW=.691
const RADIUS=.307
const FEED=0
const CHUTE=1
const ROLL=2
const AIR=3
const RETURN=4
const HELD=5
const GLASS=Hall.GLASS_STREET
const TRACK=5.364

func begin(s):
    var o=s.items.loot
    o.p=WELL
    o.fixed=true
    o.height=1.375
    var c=s.items.cart
    c.p=CART
    c.yaw=.0
    c.hidden=false
    s._item("face","dragonhead",RODS[0])
    s._item("fin","dragontail",RODS[4])
    for k in MOUTHS:s.items[k].fixed=true
    var st=s.show
    st.merge({"rods":[],"phase":FEED,"contacts":[],"bellows":-133,"bellows_id":-1,
        "feed":-101,"launch":-101,"poise":-104,"flyer":-1,"served":-1,"caught_by":-1,"self_save":false,"flips":0,
        "score":.0,"q":0.,"speed":.0,"age":0,"moves":0,"top":.0,"peak":.0,"conveyed":.0,
        "dips":[],"notes":[],"runners":[],"snaps":0,"reversals":0,"shifts":0,"strings":[0.,0.,0.,0.],
        "song":Vector2.ZERO,"before":Vector2.ZERO,"air_v":Vector2.ZERO,"from_h":.0,"airtime":0,
        "hits":[-87,-87],"highs":[-2.,-2.],"wall":0,"sags":[.31,.31,.31,.31],
        "exit":-1,"finish":-1,"last":-1,"velocity":.0,"catch_p":Vector2.ZERO,
        "origin":Vector2.ZERO,"street":Vector2.ZERO,"sink":-1,"lost":0,"foul":0,
        "full":false,"airborn":-1,"spring":-1,"snap_from":-1,"jumped":-1,"skips":0,"loose":-1,
        "strum":-1,"u":.0,"dip":.0,"scoop":0,"pulse":-1,"crews":[],"length":.0,"chain":0,
        "drummers":[],"vibrato":.0,"gutter_p":Vector2.ZERO,"nudge":-1,"latch":-1,"put":false})
    for j in 5:
        st.rods.append({"p":RODS[j],"id":-1,"vel":Vector2.ZERO,"height":LOW,"pick":-1,"hand":-1,
            "pose":.0,"tug":0.,"fling":-200,"jump":.0,"stop":-121,"edge":0.,"last":-1,
            "push":.0,"tired":0.,"pulse":0.,"springer":-1,"walk":.0,"stroke":-1})
    for a in s.actors:
        a.rod=-1
        a.foot=-1
        a.flourish=-121
        a.tug=0.
        a.carried=.0

func ready(s):return s.show.phase==HELD
func selectable(s,_a,id):return id=="loot" and ready(s)
func can_catch(s,_a,_o):return ready(s)
func floor_at(_s,p,r):
    if Hall.ORCHESTRA.grow(r*.557).has_point(p) or Hall.EAST_WELL.grow(r*.612).has_point(p):return false
    if p.y>Hall.STOP_Z and p.x<-6.402:return false
    for x in DRUMS:
        if p.distance_squared_to(x)<pow(Hall.DRUM_RADIUS+.594*r,2.):return false
    return true
func speed(_s,a,v):return v*.795 if a.rod>=0 else v
static func arm(j,p):
    match j:
        0:return Vector2(-.98,.42).normalized()
        1:return Vector2(.899,-.71).normalized()
        2:return Vector2(.19,-1.).normalized()
        3:
            var t=smoothstep(-1.4,1.179,p.y)
            return Vector2.from_angle(lerpf(-2.335,-4.131,t))
        _:return Vector2(.551,.937).normalized()
func _grasp(s,a):
    if a.rod>=0:return a.rod
    if a.hand!="":return -1
    var j=-1
    var best=1.342
    for i in 5:
        var r=s.show.rods[i]
        if r.id>=0:continue
        var d=minf(a.p.distance_to(r.p),.378+a.p.distance_to(r.p+arm(i,r.p)*.87))
        if d<best and s.within(a.p,r.p,1.724):
            best=d
            j=i
    return j
func handle(s,a):
    if a.hand!="" or a.escaped or (s.at_van(a) and a.rod<0):return ""
    var j=_grasp(s,a)
    if j>=0:return "pole"+str(j)
    return ""
func _free(s,a):
    var r=s.show.rods[a.rod]
    r.stop=s.tick
    r.id=-1
    a.rod=-1
    s.event("ratchet",r.p,a.id)
func _flick(s,a):
    var r=s.show.rods[a.rod]
    if s.tick-r.fling<31:return
    r.fling=s.tick
    r.springer=a.id
    r.pulse=r.jump
    a.flourish=s.tick
    s.show.strum=s.tick
    s.event("drum",r.p,a.id)
func before(s,a,c):
    if a.rod>=0 and not c.hold:_free(s,a)
    if a.rod>=0 and (c.toss or c.ram):_flick(s,a)
    return false
func use(s,a,c):
    if a.rod>=0 and (c.toss or c.use):return true
    if not c.use or not c.target.begins_with("pole"):return false
    var j=_grasp(s,a)
    # A recorded reach cannot switch to a different pole on a later take.
    if j<0 or c.target!="pole"+str(j):return true
    var r=s.show.rods[j]
    r.id=a.id
    r.hand=a.id
    r.pick=s.tick
    a.p=r.p
    a.rod=j
    a.foot=s.tick
    a.dir=Vector2.DOWN
    s.event("spool",r.p,a.id)
    return true
func can_shove(_s,a):return a.rod>=0
func shove(_s,a):return a.rod>=0

func cart_motion(s,c):
    var st=s.show
    if st.phase==FEED:
        var dx=clampf(c.p.x+c.vel.x*s.DT,PUSH,CART.x)
        c.p.x=dx
        c.vel.y=0.
        c.vel.x=move_toward(c.vel.x,0.,.112)
        if dx<=PUSH and c.vel.x<-.31:
            st.feed=s.tick
            st.bellows=s.tick
            st.bellows_id=c.src
            st.phase=CHUTE
            st.scoop+=1
            c.fixed=true
            c.vel=Vector2.ZERO
            s.event("knock",c.p,c.src)
        elif c.vel.x>=0. and dx>=CART.x:c.vel.x=.0
        elif absf(c.vel.x)<.01 and dx<CART.x:c.p.x=move_toward(c.p.x,CART.x,.031)
    else:c.p.x=move_toward(c.p.x,CART.x,.014)
    return true

static func point(st,k,u):
    return st.rods[k].p.lerp(st.rods[k+1].p,u)
static func relief(st,k,u):
    var h=lerpf(st.rods[k].height,st.rods[k+1].height,u)-4.*st.sags[k]*u*(1.-u)
    var p=point(st,k,u)
    # A drum stretches the surrounding silk into a hill. Let the ball
    # roll either way over the crown, or lift clear of the skin entirely.
    for i in 2:
        var d=p.distance_squared_to(DRUMS[i])
        if d<1.272:h=maxf(h,1.244*(1.-smoothstep(.094,1.272,d)))
    return h
static func _pole(st,j):
    return st.rods[j].p
func _adjust(s,r,v):
    var old=r.p
    var p=s.slide(old,v,.303)
    if p.distance_squared_to(old)>.0000001:r.p=p
func _cloth(s):
    var st=s.show
    var prior=[]
    var rods=st.rods
    for j in 5:
        var r=rods[j]
        prior.append(r.p)
        if r.id>=0:
            var a=s.actors[r.id]
            if a.caught or a.fallen or a.escaped:
                _free(s,a)
            else:r.p=a.p
        var elapsed=s.tick-r.fling
        var up=lerpf(r.pulse,1.,smoothstep(.0,12.6,elapsed))
        var down=1.-smoothstep(81.,141.,elapsed)
        r.jump=up*down
        r.pose=move_toward(r.pose,1. if r.id>=0 else .0,.088)
        r.height=lerpf(LOW,HIGH+1.701*r.jump,r.pose)
        r.tug=.0
    for l in 5:
        for i in 4:
            var j=i if l%2==0 else 3-i
            var a=rods[j]
            var b=rods[j+1]
            var v=b.p-a.p
            var stretch=v.length()-MAX
            if stretch<=.0:continue
            var direction=v.normalized()
            var w=.5 if (a.id>=0)==(b.id>=0) else .122 if a.id>=0 else .878
            _adjust(s,a,direction*stretch*w)
            _adjust(s,b,-direction*stretch*(1.-w))
            a.tug=maxf(a.tug,stretch)
            b.tug=maxf(b.tug,stretch)
    for j in 5:
        var r=rods[j]
        var movement=r.p-prior[j]
        r.vel=r.vel.lerp(movement*60.,.367)
        r.tired=lerpf(r.tired,smoothstep(.021,.102,r.tug),.27)
        if r.id>=0:
            var a=s.actors[r.id]
            a.p=r.p
            a.tug=r.tired
            a.carried+=movement.length()
            r.walk+=movement.length()
            if movement.length()>.011 and r.walk>.75 and not st.runners.has(a.id):st.runners.append(a.id)
            if r.tug>.052 and s.tick-r.last>36:
                r.last=s.tick
                s.event("ratchet",a.p,a.id)
        if j==0 or j==4:
            var o=s.items.face if j==0 else s.items.fin
            o.p=r.p
            o.height=r.height
            var d=_pole(st,1 if j==0 else 3).direction_to(o.p)
            o.yaw=atan2(d.x,d.y)
    for j in 4:
        var length=rods[j].p.distance_to(rods[j+1].p)
        st.sags[j]=clampf(.286+.105*(4.4-length)+.038*maxf(0.,3.66-length),.067,.53)
        st.strings[j]=length
        st.top=maxf(st.top,length)
        for i in 2:
            var q=Geometry2D.get_closest_point_to_segment(DRUMS[i],rods[j].p,rods[j+1].p)
            if q.distance_squared_to(DRUMS[i])>.352:continue
            var u=clampf(q.distance_to(rods[j].p)/maxf(length,.067),.0,1.)
            var h=relief(st,j,u)
            if h>1.309:st.highs[i]=maxf(st.highs[i],h)
            elif s.tick-st.hits[i]>33:
                st.hits[i]=s.tick
                s.event("drum",DRUMS[i])

func _drain(s):
    var st=s.show
    var o=s.items.loot
    st.phase=RETURN
    st.lost+=1
    st.sink=s.tick
    st.street=Vector2(clampf(o.p.x,-7.781,10.114),TRACK)
    st.origin=o.p
    st.from_h=o.height
    st.speed=.0
    s.event("splash",o.p)
func _return(s):
    var st=s.show
    var o=s.items.loot
    var age=s.tick-st.sink
    var u=smoothstep(0.,54.,age)
    var west=Vector2(-7.661,TRACK)
    var east=Vector2(10.242,TRACK)
    if age<54:
        o.p=st.origin.lerp(st.street,u)
        o.height=lerpf(st.from_h,-.561,smoothstep(0.,19.,age))
    elif age<157:
        u=smoothstep(54.,157.,age)
        o.p=st.street.lerp(west,u)
        o.height=-.551
    elif age<281:
        u=smoothstep(157.,281.,age)
        o.p=west.lerp(east,u)
        o.height=-.571
    elif age<333:
        o.p=east.lerp(WELL,smoothstep(281.,333.,age))
        o.height=lerpf(-.571,1.375,smoothstep(304.,333.,age))
    else:
        st.phase=FEED
        o.height=1.375
        o.p=WELL
        s.items.cart.fixed=false
        s.event("bell",WELL)

func _land(s,minimum,maximum):
    var st=s.show
    var o=s.items.loot
    var dist=.963
    var nearest=-1
    var u=.0
    for k in range(minimum,maximum):
        var a=_pole(st,k)
        var b=_pole(st,k+1)
        var q=Geometry2D.get_closest_point_to_segment(o.p,a,b)
        var t=a.distance_to(q)/maxf(a.distance_to(b),.014)
        var h=relief(st,k,t)
        var d=q.distance_to(o.p)
        if h<.513 or o.height>h+.615 or o.height<h-.566 or d>=dist:continue
        if st.rods[k].pose<.02 and st.rods[k+1].pose<.02:continue
        dist=d
        nearest=k
        u=t
    if nearest<0:return false
    var seg=nearest
    var prev=st.phase
    st.phase=ROLL
    st.q=float(seg)+clampf(u,.065,.93)
    var dir=_pole(st,seg).direction_to(_pole(st,seg+1))
    st.speed=clampf(st.air_v.dot(dir)*.487,-3.37,3.5) if prev==AIR else .205
    if prev==AIR:st.skips+=maxi(0,seg-st.snap_from-1)
    st.poise=s.tick
    st.spring=s.tick
    st.last=seg
    st.dips.append(seg)
    st.loose=-1
    o.p=point(st,seg,u)
    o.height=relief(st,seg,u)
    s.event("squash",o.p)
    return true
func _chute(s):
    var st=s.show
    var o=s.items.loot
    var age=s.tick-st.feed
    var u=clampf((age-12.)/37.,0.,1.)
    o.p=WELL.lerp(DROP,smoothstep(.0,.867,u))
    o.height=1.371+sin(PI*u)*1.262-.357*u
    if age==11:s.event("spring",WELL,st.bellows_id)
    if age<49:return
    st.air_v=Vector2.ZERO
    st.launch=s.tick
    st.served=st.bellows_id
    if not _land(s,0,4):_drain(s)
func _leap(s,j,vel,fast):
    var st=s.show
    var o=s.items.loot
    st.phase=AIR
    st.airborn=s.tick
    st.before=o.p
    st.from_h=o.height
    st.air_v=vel.limit_length(12.62)
    st.airtime=51 if fast else 32
    st.snap_from=j
    if fast:
        st.flips+=1
        st.snaps+=1
        st.jumped=s.tick
        s.event("spring",o.p)
    elif j==3:
        st.exit=s.tick
        st.velocity=vel.length()
        s.event("bell",o.p)
    else:s.event("ratchet",o.p)
func _sling(s,k):
    var st=s.show
    var a=st.rods[k]
    var b=st.rods[k+1]
    if a.id<0 or b.id<0 or st.strings[k]<5.05:return false
    var n=a.p.direction_to(b.p)
    var axis=Vector2(n.y,-n.x)
    var v=axis.dot((a.vel+b.vel)*.5)
    if absf(v)<3.447 or a.vel.dot(b.vel)<12.3:return false
    var speed=clampf(absf(v)*1.764+.953,7.956,11.46)
    var d=axis*signf(v)
    st.drummers.append([a.id,b.id])
    _leap(s,k,d*speed+a.vel.project(n)*.41,true)
    return true

func _roll(s):
    var st=s.show
    var o=s.items.loot
    var k=clampi(floori(st.q),0,3)
    var u=st.q-k
    var len=maxf(st.strings[k],1.641)
    var h=relief(st,k,u)
    var span=clampf(.166/len,.012,.17)
    var p=clampf(u-span,0.,1.)
    var q=clampf(u+span,0.,1.)
    var grade=(relief(st,k,q)-relief(st,k,p))/(len*(q-p))
    var acceleration=-8.25*grade/sqrt(1.+grade*grade)
    var old=st.speed
    st.speed=clampf(st.speed+(acceleration-.635*st.speed)*s.DT,-8.714,8.714)
    if old>.0 and st.speed<.0:st.reversals+=1
    var a=st.rods[k]
    if acceleration>.92 and a.jump>.31 and a.springer>=0:
        a.push+=acceleration*s.DT
        if a.push>.273 and not st.notes.has(k):
            st.notes.append(k)
            if not st.crews.has(a.springer):st.crews.append(a.springer)
    if _sling(s,k):return
    st.q+=st.speed*s.DT/len
    st.conveyed+=absf(st.speed)*s.DT
    st.peak=maxf(st.peak,st.q)
    if st.q<0.:
        st.q=.006
        st.speed*=-.34
        s.event("knock",o.p)
    if st.q>=4.:
        var fin=st.rods[4]
        o.p=fin.p
        o.height=fin.height
        var course=st.rods[3].p.direction_to(fin.p)
        var pull=fin.vel.limit_length(5.62)
        _leap(s,k,course*st.speed+pull*.63,false)
        st.flyer=fin.id
        return
    var index=clampi(floori(st.q),0,3)
    var t=st.q-index
    if index!=st.last:
        st.dips.append(index)
        st.last=index
        st.pulse=s.tick
        s.event("power",o.p)
    var at=point(st,index,t)
    st.song=at-o.p
    o.p=at
    o.height=relief(st,index,t)
    o.yaw+=st.speed*.047
    if h<.447 and absf(st.speed)<.654:
        if st.loose<0:st.loose=s.tick
        elif s.tick-st.loose>38:_drain(s)
    else:st.loose=-1
func _soar(s):
    var st=s.show
    var o=s.items.loot
    var elapsed=s.tick-st.airborn
    var u=clampf(elapsed/float(st.airtime),.0,1.)
    o.p=st.before+st.air_v*elapsed*s.DT
    var flight=st.airtime>40
    o.height=maxf(.0,st.from_h*(1.-u)+sin(u*PI)*(2.137 if flight else 1.02))
    if u<.425:return
    if flight and st.snap_from<3 and _land(s,st.snap_from+1,4):return
    if o.height<=1.482:
        for a in s.actors:
            if a.hand!="" or a.rod>=0 or a.fallen or a.caught or a.escaped:continue
            if not s.within(a.p,o.p,1.359):continue
            st.finish=s.tick
            st.phase=HELD
            st.caught_by=a.id
            var fin=st.rods[4]
            st.self_save=fin.hand==a.id and fin.stop>=st.launch and st.snap_from==3 and s.tick-fin.stop<147
            if st.self_save:st.save_span=s.tick-fin.stop
            st.catch_p=o.p
            o.fixed=false
            o.src=-4
            o.air=maxi(1,st.airtime-elapsed)
            o.vel=st.air_v
            s._take(a,"loot")
            return
    if elapsed>=st.airtime:_drain(s)

func move(s,_orders):
    var st=s.show
    _cloth(s)
    match st.phase:
        CHUTE:_chute(s)
        ROLL:_roll(s)
        AIR:_soar(s)
        RETURN:_return(s)
    if st.phase==HELD and s.items.loot.owner>=0:st.last=s.items.loot.owner
func badge(s):
    var st=s.show
    return st.notes.size()==4 and st.crews.size()==4 and st.runners.size()>=5 and st.flyer>=0 and st.flyer not in st.crews and st.caught_by==st.served and st.served not in st.crews and st.flyer!=st.caught_by and not st.flips and st.lost==0
func team(s):
    var st=s.show
    return st.caught_by>=0 and st.lost==0 and (st.crews.size()>=3 or st.flips and st.drummers.size()>=1 and st.served not in st.drummers[0])
func note(s):
    if s.show.self_save:return "舞龙尾的松了双手。珠子落下来，还是那双手。"
    if s.show.skips>0:return "珠子抄了一条近路，没在龙腰上停。"
    if s.show.flips:return "珠子在空中，整条龙都仰了一次头。"
    if s.show.served==s.show.caught_by:return "送珠的人钻过了整条街，接住了自己。"
    return "巡游结束，锣鼓手才发现少了一颗珠子。"
