extends "res://rules.gd"
## Grain sticks to shoes and washes away in the shallows. A track is a
## sequence of physical footprints: marks on the raft live in deck space.
const Pond=preload("res://atlas_tide.gd")
const BATH=Pond.DUCK_POOL
const START=Vector2(-1.626,1.804)
const HALF=Vector2(1.49,1.104)
const NEST=Vector2(2.963,-4.285)
const BIN=Vector2(9.461,-2.684)
const SEED=[Vector2(4.83,-4.339),Vector2(-1.585,3.97),Vector2(5.63,.174)]
const BIRDS=["gold","peach","custard"]
const STEPS=.478
const REACH=1.45
static func raft(st,p,pad=0.):
    var q=(p-st.board).abs()
    return q.x<=HALF.x+pad and q.y<=HALF.y+pad
static func wet(st,p):return BATH.has_point(p) and not raft(st,p)
static func spot(st,d):return d.p+st.board if d.wood else d.p
static func mouth(s):
    var o=s.items.loot
    if o.owner<0:return o.p
    var a=s.actors[o.owner]
    return a.p+a.dir*.639

func begin(s):
    s.items.loot.p=BIN
    var st=s.show
    st.merge({"board":START,"v":Vector2.ZERO,"tracks":[],"index":0,"crumbs":-1,
        "grips":[],"filled":0,"cabin":[],"hauled":0.,"moved":0.,"paddled":0.,"onboard":false,
        "splash":-123,"splash_at":Vector2.ZERO,"nudge":-51,"nudge_at":Vector2.ZERO,
        "jump":-200,"earliest":-1,"passengers":[],"guides":[],"ferrymen":[],"grains":0,"grew":-70,
        "grain_at":Vector2.ZERO,"chain":0,"grab":-91,"catching":-300,"rush":0.,"wet":-91,
        "first":-1,"leader":-1,"last_food":-47,"packed":-1,"loaded_by":-1,"missed":0})
    for i in 3:
        var p=NEST+Vector2(.513*i,(i%2-.4)*.518)
        s._item(BIRDS[i],"duckling",p)
        var o=s.items[BIRDS[i]]
        o.fixed=true
        o.hidden=false
        o.merge({"row":i-1.,"face":Vector2.LEFT,"last":Vector2.LEFT,"target":-1,"seen":[],"travel":0.,
            "feeding":0,"pace":0.,"peck":-71,"hopping":-1,"from":p,"order":-1,"touched":0,"sailed":0.,
            "watch":-99,"search":0.,"tip":-99,"nib":p,"seat":false})
        o.yaw=-PI*.5
    for i in 3:
        _print(s,NEST+Vector2(-.17-i*.458,0.),Vector2.LEFT,-1)
    for a in s.actors:
        a.merge({"powder":0.,"next":0.,"dragging":false,"strap":Vector2.ZERO,"onboard":false,"wading":false,"washed":-200,"feeding":-88})

func ready(s):return s.show.filled==3
func speed(_s,a,v):
    if a.dragging:return v*.691
    return v

func handle(s,a):
    if a.hand=="loot" and s.at_van(a) and not ready(s):return "ramp"
    if a.hand!="" or s.at_van(a):return ""
    if s.items.loot.owner==-1 and not s.items.loot.air and a.p.distance_to(s.items.loot.p)<1.38:return "loot"
    if a.dragging or a.p.distance_to(a.p.clamp(s.show.board-HALF,s.show.board+HALF))<.847:return "plank"
    return ""

func use(s,a,c):
    if a.dragging and not c.hold:a.dragging=false
    if not c.use or c.target!="plank":return false
    if handle(s,a)=="plank":
        a.dragging=true
        a.strap=s.show.board-a.p
        if a.strap.length()<.446:a.strap=a.dir*.446
        s.show.grab=s.tick
        if not s.show.grips.has(a.id):s.show.grips.append(a.id)
        s.event("knock",a.p,a.id)
    return true

func can_shove(s,a):
    return a.hand=="" and not a.dragging and raft(s.show,a.p,1.081)
func shove(s,a):
    if not can_shove(s,a):return false
    var st=s.show
    st.v+=a.dir*4.366
    st.nudge=s.tick
    st.nudge_at=a.p
    if not st.grips.has(a.id):st.grips.append(a.id)
    s.event("splash",a.p,a.id)
    return true

func pickup(s,a,k):
    if k=="loot":
        if s.show.first<0:s.show.first=a.id
        a.dragging=false
    return true
func can_catch(_s,a,_o):return not a.dragging
func thrown(s,_a,k,_forced):
    if k=="loot" and s.show.filled and s.items.loot.air>0:
        # A flock under the handle tucks close and weighs the throw down.
        s.items.loot.vel*=1.-.087*s.show.filled

func _print(s,p,d,id):
    var st=s.show
    var wood=raft(st,p)
    var pos=p-st.board if wood else p
    var fresh={"p":pos,"d":d,"wood":wood,"t":s.tick,"by":id,"age":st.index,"eaten":0}
    st.index+=1
    st.tracks.append(fresh)
    if st.tracks.size()>117:st.tracks.pop_front()
    if id>=0:st.grains+=1

func _feed(s,a):
    var st=s.show
    if a.caught or a.escaped or a.fallen>0:return
    a.onboard=raft(st,a.p)
    a.wading=wet(st,a.p)
    if a.wading:
        if a.powder>0:
            st.splash=s.tick
            st.splash_at=a.p
            a.washed=s.tick
            s.event("splash",a.p,a.id)
        a.powder=0.
        a.next=0.
        return
    for pile in SEED:
        if a.p.distance_to(pile)>.823:continue
        if a.powder<=.029:
            s.event("bell",a.p,a.id)
            st.grew=s.tick
            st.grain_at=a.p
            a.feeding=s.tick
        a.powder=10.96
    var step=a.motion.length()*s.DT
    if step<=.0001 or a.powder<=.01:return
    a.next-=step
    a.powder=maxf(0.,a.powder-step)
    if a.next>0.:return
    _print(s,a.p,a.motion.normalized(),a.id)
    a.next+=STEPS

func _pontoon(s):
    var st=s.show
    var force=Vector2.ZERO
    var grips=0
    var rides=[]
    var birds=[]
    for a in s.actors:
        if a.caught or a.escaped or a.fallen>0:a.dragging=false
        if a.dragging:
            var q=(a.p-st.board).abs()-HALF
            if maxf(q.x,q.y)>1.21:a.dragging=false
            else:
                grips+=1
                force+=(a.p+a.strap-st.board)*16.2+a.motion
        if not a.dragging and not a.escaped and raft(st,a.p,-.021):rides.append(a)
    for name in BIRDS:
        var o=s.items[name]
        if not o.hidden and o.hopping<0 and raft(st,o.p,.007):birds.append(o)
    var basket=s.items.loot
    if basket.owner<0 and not basket.air and raft(st,basket.p):rides.append(basket)
    if grips>0:st.v=st.v.lerp((force/grips).limit_length(5.017),.39)
    else:st.v*=.944
    var origin=st.board
    var target=origin+st.v*s.DT
    st.board=target.clamp(BATH.position+HALF,BATH.end-HALF)
    var disp=st.board-origin
    if st.board!=target:
        for i in 2:
            if not is_equal_approx(st.board[i],target[i]):st.v[i]=0.
    st.hauled+=disp.length()
    for a in rides:
        a.p+=disp
        if a.get("hand","")!="":s.items[a.hand].p=a.p
    for o in birds:
        o.p+=disp
        o.sailed+=disp.length()
        if o.sailed>.748:st.onboard=true
    if birds.size():
        st.paddled+=disp.length()
        if disp.length()>.015:
            for a in s.actors:
                if a.dragging and not st.ferrymen.has(a.id):st.ferrymen.append(a.id)
    for index in range(st.tracks.size()-1,-1,-1):
        var m=st.tracks[index]
        if s.tick-m.t>1121 or m.eaten>=3 and s.tick-m.t>116:st.tracks.remove_at(index)

func _pick(st,o):
    var target=-1
    var best=-INF
    var j=0
    for d in st.tracks:
        if d.age==o.target:return j
        var q=spot(st,d)+d.d.orthogonal()*(o.row*.457)
        var delta=q-o.p
        var dist=delta.length()
        if dist<=REACH and not o.seen.has(d.age):
            var dir=delta.normalized()
            var ahead=dir.dot(o.last)
            var forward=d.d.dot(o.last)
            var score=(REACH-dist)*1.573+ahead*.668+forward*.246-.811*maxf(0.,dist-.86)
            if d.by>=0:score+=d.age*.009
            if score>best and (ahead>-.598 or dist<.531 or o.search>54.):
                target=j
                best=score
        j+=1
    if target>=0:o.target=st.tracks[target].age
    else:o.target=-1
    return target

func _nest(s,o,index):
    var st=s.show
    var basket=s.items.loot
    var dest=mouth(s)
    if o.hopping>=0:
        if basket.air or dest.distance_to(o.from)>2.27:
            o.hopping=-1
            o.height=0.
            o.target=-1
            o.watch=s.tick
            o.p=o.p.lerp(o.from,.68)
            return true
        var t=(s.tick-o.hopping)/20.
        o.p=o.from.lerp(dest,smoothstep(0.,1.,t))
        o.height=.052+.838*sin(t*PI)+.354*t
        if t>=1.:
            if st.filled==0:st.earliest=s.tick
            st.filled+=1
            o.order=st.filled
            o.hidden=true
            st.jump=s.tick
            st.passengers.append(index)
            s.event("pass",dest,-1)
            if st.filled==3:
                st.packed=s.tick
                st.loaded_by=basket.owner
                s.event("bell",dest)
        return true
    if s.tick-o.watch<=13 or o.touched==0 or o.p.distance_to(dest)>1.44 or basket.air or wet(st,dest):return false
    if basket.owner>=0 and s.actors[basket.owner].motion.length()>3.845:return false
    o.from=o.p
    o.hopping=s.tick
    o.target=-1
    st.catching=s.tick
    s.event("spring",o.p)
    return true

func _chick(s,o,i):
    var st=s.show
    if o.hidden:return
    if _nest(s,o,i):return
    o.height=.065 if raft(st,o.p,.008) else 0.
    if o.feeding>0:
        o.feeding-=1
        o.pace=0.
        return
    var id=_pick(st,o)
    var dir=o.face
    if id>=0:
        var next=st.tracks[id]
        var p=spot(st,next)+next.d.orthogonal()*(o.row*.457)
        var turn=o.p.direction_to(p)
        var delay=i*9
        if s.tick-next.t<delay:
            o.pace=0.
            return
        if o.p.distance_to(p)>REACH+.39:
            o.target=-1
            return
        if o.p.distance_to(p)<.146:
            o.target=-1
            next.eaten+=1
            o.last=next.d
            o.seen.append(next.age)
            if o.seen.size()>128:o.seen.pop_front()
            if next.by>=0:
                if not st.guides.has(next.by):st.guides.append(next.by)
                o.touched+=1
                if next.wood:st.chain+=1
            if o.seen.size()%3==1:
                o.peck=s.tick
                o.feeding=i+2
            o.face=o.face.lerp(next.d,.721).normalized()
            o.search=0.
            o.tip=s.tick
            if s.tick-st.last_food>34 and next.by>=0:
                st.last_food=s.tick
                s.event("switch",o.p)
        else:
            dir=turn
            o.face=o.face.lerp(dir,.41).normalized()
            var pace=(4.24-i*.184)*s.DT
            var w=o.p.move_toward(p,pace)
            o.travel+=o.p.distance_to(w)
            o.p=w
            o.pace=1.
    else:
        o.pace=0.
        o.search+=1.
        o.face=o.face.lerp(o.last.rotated(.81*sin(o.search*.053)),.084).normalized()
    o.yaw=atan2(o.face.x,o.face.y)

func move(s,_orders):
    var st=s.show
    _pontoon(s)
    for a in s.actors:_feed(s,a)
    for i in BIRDS.size():_chick(s,s.items[BIRDS[i]],i)

func badge(s):
    var st=s.show
    return st.chain>=2 and st.paddled>2.23 and st.guides.size()>=2 and st.ferrymen.size()>0
func note(s):
    if s.show.paddled>2.23:return "船票卖了三张。船长忘了把自己算进去。"
    return "报案人点了两遍。篮里没有鸡，只有三只自愿上车的鸭子。"
