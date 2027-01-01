extends RefCounted
## Fixed 60 Hz stage. No rendering, wall clock or device input here.
## Tapes consist exclusively of player commands. Playback photographs are separate.
const HZ = 60
const DT = 1.0 / HZ
const VAN = Vector2(-8.27, 6.25)
const HANDOFF = 0.95
const DOCK = 1.36
const SPAWN = Vector2(-4.45, 6.15)
const BAY = Vector2(-10.0, 3.58)
const MASKS = ["白兔", "赤狐", "灰鲨", "鸽子", "小猪", "熊猫"]
const Plans=preload("res://plans.gd")
const TITLE=Plans.TITLE
const OBJECT=Plans.OBJECT
const KINDS=Plans.KINDS
const VALUE=Plans.VALUE
const Post=preload("res://airmail.gd")
const TIME=Plans.TIME
const PAR=Plans.PAR
const SPECIAL=Plans.SPECIAL
const Matinee=preload("res://matinee.gd")
const Forge=preload("res://forge.gd")
const Winch=preload("res://winch.gd")
const Ledger=preload("res://ledger.gd")
const TOTAL=56
var spawn=SPAWN
var vintage=false
var rule
const Tempo=preload("res://tempo.gd")
var show={}
const BOUND = Rect2(-12.65,-7.43,25.2,15.55)
const DOOR_Z = -2.6
const DOOR = Rect2(-6.25,-2.75,3.5,0.3)
const BOOTH = Rect2(-11.5,0.15,3,2.65)
const CART_START = Vector2(-6.6,3.58)
const EYE = Vector2(6.4,-1.55)
const LIFT = Vector2(6.2,-4.1)
const IDLE = {"d": Vector2.ZERO,"run":false,"use":false,"hold":false,"toss":false,"ram":false,"target":""}

var blocks=[]
var fences=[]
var belts=[]
var gates=[]
var devices=[]
var dog=false
var booth=false
var truck=false
var conveyor=0
var freight=-1
var weigh=-1
var chute=0
var switched=false
var assist=false
var struck=false
var late_noise=false
var late_source=-1
var turns=0
var level = 1
var tick = 0
var tapes = []
var tape = []
var actors = []
var items = {}
var shelves = []
var walls = []
var pads = []
var pressed = []
var receiving=false
var door = 0.0
var guard = {}
var alarm = -1
var locked = false
var won = false
var winner = -1
var broken = false
var timed_out = false
var power_at = -1
var lift = -1
var dot = Vector2.ZERO
var laser_on = false
var scared = 0
var swap_done = false
var eye_blocked = false
var eye_end = Vector2(-7.9,-1.75)
var events = []
var damage = 0
var crashes = 0
var passes = 0
var saves = 0
var cue = ""
var cue_until = 0
var car = {}
var noise = -1
var lure = Vector2.ZERO
var gate_state = false
var flash = 0
var shattered = {}
var deliverer = -1
var relay=false
var handler=-1
var plate_tapes=[]
var spring_tapes=[]

func _init(n=1, old=[]):
    reset(n,old)

static func command(d=Vector2.ZERO,run=false,use=false,hold=false,toss=false,ram=false):
    return {"d":d.limit_length(),"run":run,"use":use,"hold":hold,"toss":toss,"ram":ram,"target":""}

func reset(n,old):
    tick=0
    level=n
    tapes=old
    tape=[]
    actors=[]
    items={}
    shelves=[]
    alarm=-1
    locked=false
    won=false
    winner=-1
    cue=""
    cue_until=0
    flash=0
    shattered={}
    deliverer=-1
    broken=false
    timed_out=false
    power_at=-1
    lift=-1
    laser_on=false
    scared=0
    swap_done=false
    eye_blocked=false
    events=[]
    relay=false
    handler=-1
    plate_tapes=[]
    spring_tapes=[]
    for i in tapes.size():
        if tapes[i].is_empty(): continue
        var last=tapes[i].back()
        if last.get("plate",false):plate_tapes.append(i)
        var spring=last.get("spring",-1)
        if spring>=0: spring_tapes.append(spring)
    damage=0
    crashes=0
    passes=0
    saves=0
    noise=-1
    gate_state=false
    door=1.0 if gate_state else 0.0
    for i in old.size()+1:
        actors.append({"id":i,"p":SPAWN,"rest":0,"dir":Vector2.DOWN,"step":0.0,"pace":0.0,"hand":"","fallen":0,
        "stunned":0,"caught":false,"dash":false,"escaped":false,"holding":-1,"msg":"","until":0,"bump":Vector2.ZERO,
        "cool":0,"strike":0,"ride":false,"off":false,"block":0,"zone":false,
        "caught_at":-999,"received":-999,"reach":-999,"release":-999,"exit_tick":-999,
        "ready":0,"loading":-99,"give":Vector2.ZERO,"aiming":false,"tension":0.})
    guard={"p":Vector2(-10,1.83),"dir":Vector2.DOWN,"step":0.0,"pace":0.0,"stun":0,"blocked":false,"angry":false,"patrol":0}
    car={"p":Vector2(-4.5,1.38),"driver":-1,"dir":Vector2.UP,"vel":Vector2.ZERO,"loaded":false,"dist":0.0}
    pads=[]
    spawn=SPAWN
    rule=null
    Plans.new().build(self,n)
    for a in actors:a.p=spawn
    Tempo.begin(self)
    if not dog:guard.p=Vector2(-40,0)
    pressed=[]
    for p in pads: pressed.append(false)
    for d in devices:
        d["src"]=-1
    if level==10:Winch.start(self)
    conveyor=0
    freight=-1
    weigh=-1
    chute=0
    switched=false
    assist=false
    struck=false
    late_noise=false
    late_source=-1
    turns=0
    if level==7:Matinee.start(self)
    if level==9:Forge.begin(self)
    if rule:rule.begin(self)

func _item(id,kind,p):
    items[id]={"kind":kind,"p":p,"owner":-1,"vel":Vector2.ZERO,"air":0,"yaw":0.0,
        "src":-1,"tipped":false,"height":0.0,"skid":0,"hit":[]}

func me():
    return actors.back()

func event(tag,p,id=-1,label=""):
    events.append({"t":tick,"tag":tag,"p":p,"id":id,"text":label})

func tell(text,time=125):
    cue=text
    cue_until=tick+time

func say(a,text,time=90):
    a.msg=text
    a.until=tick+time

func deviation(a,text):
    if a.id<tapes.size() and not a.off:
        a.off=true
        say(a,text,96)
        event("diverge",a.p,a.id,text)

func can_move(p,r=0.32,is_guard=false):
    if not BOUND.grow(-r).has_point(p): return false
    if rule and not rule.floor_at(self,p,r):return false
    if level==1 and door<0.69 and DOOR.grow(r).has_point(p): return false
    for g in gates:
        if level in [15,16] and r<.6:continue
        if (g.v<0.72 or level==3) and g.rect.grow(r).has_point(p):return false
    for net in fences:
        if net.grow(r).has_point(p):return false
    for rect in walls:
        if is_guard and rect==BOOTH: continue
        if rect.grow(r).has_point(p): return false
    return true

func airborne(p,m):
    # Crossing the striped net is allowed only in flight.
    for axis in [Vector2(m.x,0),Vector2(0,m.y)]:
        var q=p+axis
        if not BOUND.grow(-.18).has_point(q):continue
        var free=true
        if level==1 and door<.69 and DOOR.grow(.18).has_point(q):free=false
        for w in walls:
            if w.grow(.18).has_point(q):free=false;break
        for g in gates:
            if level in [15,16]:continue
            if (g.v<.72 or level==3) and g.rect.grow(.18).has_point(q):free=false
        if free:p=q
    return p

func slide(p,m,r=0.32,is_guard=false):
    var dest=p+Vector2(m.x,0)
    var res=dest if can_move(dest,r,is_guard) else p
    dest=res+Vector2(0,m.y)
    return dest if can_move(dest,r,is_guard) else res

func within(p,q,dist):
    if p.distance_squared_to(q)>dist*dist: return false
    for s in [0.25,0.5,0.75]:
        if not can_move(p.lerp(q,s),0.02): return false
    return true

static func blocked_segment(rect:Rect2,from:Vector2,to:Vector2)->bool:
    var enter=0.
    var leave=1.
    var step=to-from
    for axis in 2:
        if absf(step[axis])<.00001:
            if from[axis]<rect.position[axis] or from[axis]>rect.end[axis]:return false
            continue
        var a=(rect.position[axis]-from[axis])/step[axis]
        var b=(rect.end[axis]-from[axis])/step[axis]
        enter=maxf(enter,minf(a,b))
        leave=minf(leave,maxf(a,b))
        if enter>leave:return false
    return true

func can_catch(p,o,reach):
    if p.distance_squared_to(o.p)>reach*reach:return false
    # Gloved hands can reach over a rail during a volley. They cannot reach
    # through a window, a lowered shutter or any wall, even diagonally.
    if level==1 and door<.69 and blocked_segment(DOOR,p,o.p):return false
    for w in walls:
        if blocked_segment(w,p,o.p):return false
    for g in gates:
        if level in [15,16]:
            if o.get("kind","") in ["parcel","trunk"] and Tempo.scan(gates,p,o.p):return false
            continue
        if (g.v<.72 or level==3) and blocked_segment(g.rect,p,o.p):return false
    for net in fences:
        if not blocked_segment(net,p,o.p):continue
        if o.vel.dot(p-o.p)<=0. or (o.height<.16 and not net.grow(.14).has_point(o.p)):return false
    return true

# The right-facing opening of the van is the sole handoff point. The truck
# has a larger chassis, so its center must stay a little farther away.
func at_van(a):
    var p=car.p if a.ride else a.p
    return p.x>=VAN.x and absf(p.y-VAN.y)<=0.92 and p.distance_to(VAN)<=(DOCK if a.ride else HANDOFF)

# The corner bumper slides an incoming carrier round the side of the
# van. Strict handoff still takes a real E at the open doors.
func van_lip(p:Vector2)->bool:
    return p.x<VAN.x+.06 and p.x>VAN.x-.81 and p.y>=4.50 and p.y<4.619

func can_deliver(a):
    if a.caught or a.escaped or a.fallen>0 or not at_van(a):return false
    if level==9 and not Forge.cold(self):return false
    if rule and not rule.ready(self):return false
    if truck and (level not in [10,15,16,30,34,48,53] or a.ride):
        return a.ride and car.driver==a.id and car.loaded and items.loot.owner==-3
    return a.hand=="loot" and items.loot.owner==a.id and items.loot.air==0

func contested(a):
    # A partner can still interrupt the arrest on this very tick.
    if not dog or guard.stun>0 or guard.blocked or tick<noise:return false
    if level!=6 and (alarm<0 or tick-alarm<=52):return false
    return a.p.distance_to(guard.p)<1.14 and a.hand=="loot"

func lining_up(a):
    if not a.ride or car.driver!=a.id or not car.loaded or items.loot.owner!=-3:return false
    var d=car.p-VAN
    return d.x>=-.15 and d.length()<2.85 and absf(d.y)<2.066

func nearest(a):
    if a.caught or a.escaped or a.fallen>0: return ""
    if can_deliver(a): return "deliver"
    if lining_up(a):return "ramp"
    if a.ride:
        if rule:
            var seat=rule.seat(self,a)
            if seat!=null:return seat
        if a.id==car.driver and not car.loaded and at_van(a):return "park"
        if a.id==car.driver and not car.loaded:
            if level==8 and within(car.p,items.loot.p,2.35):return "load"
            if level==10 and Winch.load(self):return "load"
        return "leave"
    if rule:
        var pick=rule.handle(self,a)
        if pick!="":return pick
    if a.hand!="":
        # One stride short of the latch, a full pair of hands still means
        # "unload". Forgetting the last half step must not drop the safe.
        if a.hand=="loot" and (not rule or rule.ready(self)) and a.p.distance_to(VAN)<1.86 and a.p.x>=VAN.x-.1 and (level!=9 or Forge.cold(self)):
            return "ramp"
        if level in [10,15,16] and a.hand=="loot" and not car.loaded and within(a.p,car.p,2.05):
            if level==10 or not Tempo.scan(gates,a.p,car.p):return "ride"
        if a.hand=="loot" and a.give!=Vector2.ZERO and tick-a.received<22:return "steady"
        if level==6 and a.hand=="copy" and items.loot.owner==-1 and within(a.p,items.loot.p,1.78): return "swap"
        return "drop"
    if level==4 and items.loot.owner==-1 and items.loot.air==0 and within(a.p,items.loot.p,1.38):return "loot"
    if Tempo.return_wall(self,a)>=0:return "descend"
    if Tempo.boost_index(self,a)>=0:return "boost"
    if at_van(a):
        # Never climb in empty-handed on top of a parcel lying at your feet.
        var packet=items.loot
        if packet.owner==-1 and not packet.get("fixed",false) and packet.air==0 and not packet.get("hidden",false) and within(a.p,packet.p,1.52):
            if level in [15,16] and Tempo.scan(gates,a.p,packet.p):return "exit"
            if level not in [8,13] and (level!=10 or Winch.catchable(self)):return "loot"
        return "exit"
    for i in devices.size():
        var station=devices[i]
        if station.kind=="hold" and a.p.distance_to(station.p)<1.25:return "pad"+str(i)
    if level==10 and Winch.catchable(self) and within(a.p,items.loot.p,1.43):return "loot"
    if truck and within(a.p,car.p,2.05): return "ride"
    var result=""
    var best=1.66
    for id in items:
        var o=items[id]
        if o.get("fixed",false) or id=="cart" or id=="sign" or o.owner!=-1 or o.get("hidden",false): continue
        if level in [15,16] and id=="loot" and Tempo.scan(gates,a.p,o.p):continue
        if rule and not rule.selectable(self,a,id):continue
        if id=="socket" and locked: continue
        if id=="loot":
            if level==13 and not show.cat_ready:continue
            if level in [14,55] and show.recovery>0:continue
            if level==8 or (level==10 and not Winch.catchable(self)) or (level==3 and lift<52) or (level==2 and conveyor<3):continue
        if id=="loot" and within(a.p,o.p,1.38):return "loot"
        if within(a.p,o.p,best):
            result=id
            best=a.p.distance_to(o.p)
    if result=="" and level in [14,55] and not at_van(a):return "help"
    if result=="" and level>=15 and car.driver==a.id:return "leave"
    return result

func near_cart(a):
    return not items.cart.get("hidden",false) and not items.cart.get("fixed",false) and within(a.p,items.cart.p,2.0)

func _alarm(p,id):
    if alarm<0:
        alarm=tick
        event("alert",p,id)
        if level==1:
            event("till",p,id,"欢迎下次光临！")
            if id>=0: say(actors[id],"欢迎下次光临！",106)

func _take(a,id,pulled=false):
    # A second device press can arrive while a keyboard hold is still
    # active. A pole or cloth handle is never a loose item.
    if not items.has(id):return
    if rule and not rule.pickup(self,a,id):return
    var o=items[id]
    var intercept=pulled or (o.air>0 and o.src!=a.id)
    var incoming=o.vel
    if id=="loot":
        if level==12 and not locked:
            show.spark=tick
            event("denied",o.p,a.id)
            return
        if level==6 and not swap_done and o.src==-1 and not intercept:
            # The scale also accepts a decoy left on the plinth beforehand.
            var decoy=items.copy
            if decoy.owner==-1 and decoy.air==0 and decoy.p.distance_to(o.p)<1.03:
                decoy.owner=-2
                decoy.p=o.p
                swap_done=true
                event("switch",o.p,a.id)
            else:
                _alarm(o.p,a.id)
                event("bell",o.p,a.id,"展座")
        if level==3: event("cat",o.p,a.id)
        if level==13:
            show.cat=7
            show.cat_ready=false
            a.rest_hold=1
            event("cat",o.p,a.id,"接住")
        if level==9:Forge.pickup(self,a)
        if level==10:
            Winch.picked_up(self,a)
            intercept=true
        if level in [14,55]:a.helping=false
        if level==2 and conveyor==3:
            assist=freight!=a.id
            conveyor=4
            intercept=true
            incoming=Vector2.LEFT*8 if level==2 else Vector2.DOWN*5
            event("pass",a.p,a.id,"稳稳接住！")
            say(a,"接到了！")
    if o.air>0 and o.src!=a.id:
        passes+=1
        if id=="loot": relay=true
        event("pass",a.p,a.id,"漂亮接力！")
        say(a,"接得好！",38)
    if id=="loot" and level==2:conveyor=4
    o.owner=a.id
    o.air=0
    o.vel=Vector2.ZERO
    o.p=a.p
    o.height=0
    a.hand=id
    if a.get("brace",false):
        # Catching uses both hands. The same pair cannot remain a step
        # for a third runner while it is supporting the parcel.
        a.brace=false
        a.springboard=-1
        a.rest_hold=1
        a.cradle_at=tick
        a.cradle_p=a.p
    a.received=tick
    a.give=incoming.limit_length(12.)*.021 if intercept else Vector2.ZERO
    if pulled and a.give.length()<.067:a.give=-a.dir*.076
    a.ready=0
    event("take",a.p,a.id,id)

# A throw inherits part of the runner's momentum. Material and movement, never
# a list of postal slots, determine the flight. The visual preview uses this too.
func throw_velocity(a,key):
    var kind=items[key].kind
    var speed=12.4 if kind=="kite" else 8.92 if kind=="bellweight" else 12.5 if kind=="parcel" else (9.7 if kind=="trunk" else 9.4)
    # An uphill throw from the low end of a tipping plank loses range.
    if level==22 and key=="loot" and absf(a.p.x)<5.1:
        speed*=1.-minf(.51,maxf(0.,show.angle*a.dir.x)*2.65)
    return a.dir.normalized()*speed+a.get("motion",Vector2.ZERO)*.24

func _release(a,thrown=false,forced=false):
    if a.hand=="": return
    var key=a.hand
    var o=items[key]
    o.owner=-1
    o.p=a.p
    o.src=a.id
    o.hit=[]
    if thrown:
        a.release=tick
        o.air=32
        o.vel=throw_velocity(a,key)
        o.height=0.72
        event("throw",a.p,a.id,key)
    else:
        if not forced:
            for i in 5:
                var q=slide(o.p,a.dir*.17,.18)
                if level in [15,16] and key=="loot" and Tempo.scan(gates,o.p,q,.25):break
                o.p=q
        o.height=0.0
        o.vel=Vector2.ZERO
        event("drop",o.p,a.id,key)
    if rule:rule.thrown(self,a,key,forced)
    if key=="laser":
        o.stable=tick+(5 if thrown or forced else 306)
    if key=="screen":
        o.stable=tick+(26 if thrown or forced else 118)
    a.hand=""
    a.dash=false

func _interact(a,c):
    if rule and rule.use(self,a,c):return
    if a.holding>=0 and (not c.hold or a.p.distance_to(devices[a.holding].p)>1.25):
        a.holding=-1
    if c.use:
        var id=c.target
        var actual=nearest(a)
        # A press against the open doors in an earlier take is still a press
        # against the same van. A parcel caught en route can go in with you.
        # Putting a parcel down now means loading it if an earlier
        # obstruction has gone and the carrier made it all the way.
        if (id in ["exit","park","drop","steady"] or (not id and c.get("at_tail",false))) and actual=="deliver":id="deliver"
        # A recorded driver may have deliberately relinquished the wheel
        # for another runner. A later load should not trap that driver in
        # a docking assist or consume an exit. No cargo changes hands here.
        # A cart at the rear step must not silently turn a recorded
        # boarding into a catch. The courier needs that same handle.
        if level==10 and a.id<tapes.size() and id=="exit" and actual=="loot" and at_van(a) and a.hand=="":
            actual="exit"
        if a.id<tapes.size() and id=="leave" and actual=="ramp" and a.ride:actual="leave"
        if id=="ramp":
            if actual=="deliver":id="deliver"
            else:
                a.loading=tick
                return
        if id=="" or actual!=id:
            if level==2 and id=="":_shake_catch(a)
            if level==1 and door<.69 and DOOR.grow(.96).has_point(a.p):_rattle(a)
            if a.hand=="" and not a.ride:
                a.reach=tick
                a.ready=18
            if id!="": deviation(a,"被抢先了")
            return
        if id=="deliver":
            # Resolve this request only after other actors, impacts and the guard.
            deliverer=a.id
            event("handoff",a.p,a.id,"交货")
            return
        elif id=="help":a.helping=true
        elif id in ["boost","descend","steady"]:return
        elif id=="exit":
            a.escaped=true
            a.exit_tick=tick
            event("exit",a.p,a.id)
        elif id.begins_with("pad"):
            a.holding=int(id.right(1))
        elif id=="drop": _release(a)
        elif id=="swap":
            swap_done=true
            var orig=items.loot.p
            _release(a)
            items.copy.p=orig
            items.copy.owner=-2
            _take(a,"loot")
            say(a,"以假乱真")
            event("switch",a.p,a.id)
        elif id=="socket":
            locked=true
            noise=-1
            power_at=tick
            event("power",a.p,a.id)
            _alarm(a.p,a.id)
            tell("供电已断  /  录制停止，旧磁带继续播放",190)
        elif id=="ride":
            if level in [10,15,16] and a.hand=="loot":
                a.hand=""
                car.loaded=true
                items.loot.owner=-3
                items.loot.height=0.
                items.loot.p=car.p
                event("pass",car.p,a.id,"会合")
            a.ride=true
            if car.driver<0: car.driver=a.id
            event("car",a.p,a.id)
            say(a,"我来开！" if car.driver==a.id else "搭个便车")
        elif id in ["leave","park"]:
            a.ride=false
            if car.driver==a.id:
                car.driver=-1
                for b in actors:
                    if b.ride: car.driver=b.id; break
            a.p=car.p
        elif id=="load":
            if level==10:Winch.picked_up(self,a)
            car.loaded=true
            items.loot.owner=-3
            event("take",a.p,a.id,"loot")
            say(a,"装车完毕")
        else: _take(a,id)
    if c.toss:
        if a.hand=="loot" and level in [10,14,55]:say(a,"太沉了！")
        elif a.hand!="":_release(a,true)
        elif not a.ride:
            a.release=tick
            event("mime",a.p,a.id)

func _fall(a,source,direction):
    if a.fallen>0 or a.caught or a.escaped or a.ride: return
    if source>=0 and source!=a.id:
        crashes+=1
        say(a,"被 %02d 号撞翻"%(source+1))
        a.off=true
    a.brace=false
    a.helping=false
    a.fallen=55
    a.stunned=18
    a.bump=direction*6.0
    a.holding=-1
    _release(a,false,true)
    event("crash",a.p,a.id,str(source))
    flash=5

func _noise(p,id):
    if level==7:Matinee.shout(self,p,id,63)
    noise=tick+320
    lure=p
    scared=75
    if locked:
        late_noise=true
        late_source=id
    event("bell",p,id)

func _hit_guard(p,id):
    if guard.stun>0: return
    guard.stun=196
    guard.angry=false
    event("save",p,id,"漂亮拦截")
    event("crash",guard.p,id)
    saves+=1
    flash=5

func _spill(p,idx,radius):
    for i in shelves.size():
        var shelf=shelves[i]
        if shelf.grow(radius).has_point(p) and not shattered.has(i):
            shattered[i]=tick
            var chip=p.clamp(shelf.position,shelf.end)
            damage+=[0,320,620,2300,860,8500,7200,2600,7500,4850,18000,9600,14800,2100,5500,9000,12000][level] if level<=16 else 3250
            event("smash",chip,idx,"货架")
            _noise(p,idx)
            flash=5
            return true
    return false

func cart_direction(a):
    var d=a.p.direction_to(items.cart.p)
    if absf(d.x)>absf(d.y)*.68:return Vector2(signf(d.x),0)
    if absf(d.y)>.0001:return Vector2(0,signf(d.y))
    return a.dir

func at_plunger(a):
    return level==2 and conveyor==0 and a.hand=="" and a.p.x>=8.53 and a.p.distance_to(Vector2(9.59,-4.53))<1.44

func _shake_catch(a):
    if level!=2 or conveyor!=0 or a.p.distance_to(items.loot.p)>1.72 or a.hand!="":return
    if tick-show.get("tug",-120)<31:return
    show.tug=tick
    event("knock",items.loot.p,a.id)

func _shove(a):
    if a.cool>0: return
    a.cool=32
    a.strike=14
    if rule and rule.shove(self,a):return
    var cart=items.cart
    if near_cart(a):
        var d=cart_direction(a)
        a.dir=d
        cart.vel=d*9.9
        cart.src=a.id
        cart.hit=[]
        cart.skid=0
        event("cart",cart.p,a.id)
        return
    if at_plunger(a):
        # Hit the exposed end of the same spring by hand. A shorter
        # stroke than the loaded cart gives the rollers less speed.
        a.dir=Vector2.LEFT
        a.give=Vector2.RIGHT*.16
        freight=a.id
        conveyor=1
        show.manual=tick
        _pulse(devices[0],a.id)
        event("spring",Vector2(9.59,-4.53),a.id)
        return
    if level==2:_shake_catch(a)
    if level==7:
        for d in devices:
            if d.kind in ["bumper","bell"] and within(a.p,d.p,1.76):
                _pulse(d,a.id)
                return
    event("bump",a.p,a.id)
    if a.p.distance_to(guard.p)<1.85 and not guard.blocked:
        _hit_guard(a.p,a.id)
        return
    if not items.sign.get("hidden",false) and a.p.distance_to(items.sign.p)<1.9 and not items.sign.tipped:
        items.sign.tipped=true
        damage+=188
        _noise(items.sign.p,a.id)
        event("smash",items.sign.p,a.id)
        return
    for b in actors:
        if a==b or b.caught or b.escaped or b.get("paused",false): continue
        if within(a.p,b.p,1.62) and (a.dir.dot(b.p-a.p)>=0):
            _fall(b,a.id,a.dir)
            return
    if level==3: _noise(a.p,a.id)
    _spill(a.p,a.id,1.38)

func _rattle(a):
    if tick-show.get("rattle",-65)<66:return
    show.rattle=tick
    event("knock",DOOR.get_center(),a.id)

func _gate():
    var open=true
    for i in pads.size():
        var active=false
        for a in actors:
            if a.caught or a.fallen>0 or a.escaped: continue
            if a.p.distance_to(pads[i])<=1.02: active=true
        if items.cart.p.distance_to(pads[i])<1.0: active=true
        if pressed[i]!=active:
            event("switch",pads[i])
            if active and level==1 and tapes.is_empty(): tell("卷帘门升起来了。按 R 可以保留这一轮。",250)
        pressed[i]=active
        if not active: open=false
    if not open and door>0.68:
        for a in actors:
            if not a.caught and DOOR.grow(0.57).has_point(a.p): open=true
        for o in items.values():
            if o.owner==-1 and DOOR.grow(0.36).has_point(o.p): open=true
    if door>=.69:
        for runner in actors:
            if runner.caught or runner.escaped or not DOOR.grow(.29).has_point(runner.p):continue
            if actors.any(func(mate):return mate.id!=runner.id and not mate.caught and not mate.escaped and mate.p.distance_to(pads[0])<=1.02):
                show.covered=true
    if open!=gate_state:
        event("door" if open else "close",DOOR.get_center())
        gate_state=open
    door=move_toward(door,1.0 if open else 0.0,DT*(3.0 if open else 2.35))

func _act(a,c):
    a.pace=0.0
    a.motion=Vector2.ZERO
    a.cool=maxi(0,a.cool-1)
    a.strike=maxi(0,a.strike-1)
    a.ready=maxi(0,a.ready-1)
    # A held catch has a wider span than a passing hand. Raise both
    # gloves for as long as that extra reach is actually available.
    a.gloves=move_toward(a.get("gloves",.0),1. if (c.hold or a.ready>0) and a.hand=="" else .0,.156)
    a.aiming=c.has("aim")
    a.tension=0.
    if a.caught or a.escaped: return
    if a.loading>=0 and (not c.hold or c.toss or a.fallen>0 or (not a.ride and a.hand!="loot") or a.p.distance_to(VAN)>(2.86 if a.ride else 1.87)):a.loading=-99
    a.rest+=1
    if a.fallen>0:
        a.p=slide(a.p,a.bump*DT)
        a.bump*=0.89
        a.fallen-=1
        return
    if rule and rule.before(self,a,c):return
    if (level>=13 or level in [4,11]) and not a.ride and Tempo.pre_move(self,a,c):return
    if a.id<tapes.size() and not a.ride:
        # The lead-in is a gesture, never an extra input or a correction.
        var future=tapes[a.id]
        if tick+26<future.size() and future[tick+26].toss:a.reach=tick
        if a.reach>tick-27 and a.release<a.reach:
            a.tension=smoothstep(0.,25.,tick-a.reach)
    if a.ride or (c.use and (c.target in ["deliver","exit"] or c.target=="ramp" and can_deliver(a))):
        _interact(a,c)
        return
    var d=c.d
    var approach=Vector2(-4.45,2.55)
    var lane=Geometry2D.get_closest_point_to_segment(a.p,approach,VAN)
    var path_clear=level not in [15,16] or a.hand!="loot" or not Tempo.scan(gates,a.p,VAN)
    if not path_clear:a.dash=false
    if path_clear and level!=10 and (level!=51 or a.p.y>4.662) and (not rule or rule.ready(self)) and (level!=9 or Forge.cold(self)) and not a.dash and a.hand=="loot" and not at_van(a) and a.p.y>=2.38 and lane.distance_to(a.p)<1.47 and (d.y>0.05 or d.x< -0.05):
        if not a.zone:
            event("sprint",a.p,a.id)
            a.zone=true
        a.dash=true
    if a.dash:
        if d.dot(a.p.direction_to(VAN))< -0.35 and not c.use and not c.toss:
            a.dash=false
        else:
            d=a.p.direction_to(VAN) if a.p.distance_to(VAN)>0.74 else Vector2.ZERO
            if c.toss or (c.use and c.target!="ramp"): a.dash=false
            elif c.use and c.target=="ramp":a.loading=tick
    if level==4:Post.shoe(self,a)
    if level==9:Forge.roller_drift(self,a)
    if level in [4,11]:
        for belt in belts:
            if belt.rect.has_point(a.p):
                var current=belt.d
                a.p=slide(a.p,current*8.3*DT)
    if d.length_squared()>0.01:
        a.dir=d.normalized()
        a.rest=0
        var load_factor=0.785 if a.hand!="" else 1.0
        var speed=(6.55 if c.run else 4.42)*load_factor
        if a.dash: speed=5.35
        if level in [14,55] and a.helping and not c.run:speed=2.95
        if level in [14,55] and a.hand=="loot":speed=2.95 if c.run or a.dash else 2.38
        if level==10 and a.hand=="loot":speed=4.35 if show.carted else 2.12
        if rule:speed=rule.speed(self,a,speed)
        var prev=a.p
        a.p=slide(a.p,d*speed*DT)
        if a.p.y==prev.y and d.y>.46 and van_lip(prev) and (a.dash or d.x>-.08):
            a.p=slide(prev,Vector2.RIGHT*speed*DT)
            a.dir=Vector2.RIGHT
        if level in [15,16] and a.hand=="loot":Tempo.check_step(self,a,prev)
        if level==55 and a.hand=="loot":a.p=rule.cross(self,a,prev)
        if level==10 and a.hand=="loot":Winch.steer(self,a,prev)
        var dist=prev.distance_to(a.p)
        a.motion+=(a.p-prev)/DT
        a.step+=dist
        a.pace=clampf(dist/DT/4.42,0.0,1.5)
        if dist<0.015 and ((level==1 and DOOR.grow(0.8).has_point(a.p)) or gates.any(func(g):return g.rect.grow(.8).has_point(a.p))):
            a.block+=1
            if level==1 and a.block==4:_rattle(a)
            if a.block>=9 and not c.get("stopped",false): deviation(a,"门关了")
        else: a.block=0
    if level==10 and a.hand=="loot":Winch.brake(self,a,d)
    if c.get("aim",Vector2.ZERO).length_squared()>.5:
        a.dir=c.aim.normalized()
    if not a.dash:
        _interact(a,c)
        if c.ram: _shove(a); a.rest=0
    if a.hand!="": items[a.hand].p=a.p


func _break_wall(p,id):
    if broken: return
    broken=true
    damage+=89000
    door=1.0
    for g in gates:
        if g.kind=="brick":g.v=1.;g.live=true
    if level==10:
        alarm=tick
        event("alert",p,id)
    event("smash",p,id)
    flash=7

func _vehicle(commands):
    if rule and rule.vehicle(self,commands):return
    if car.driver<0 or deliverer==car.driver:
        car.vel=Vector2.ZERO
        return
    var c=commands[car.driver]
    if c.d.length_squared()>0:
        car.dir=c.d
    car.vel=car.vel.move_toward(c.d*(8.0 if c.run else 5.5),DT*15.0)
    var prev=car.p
    var fast=car.vel.length()>3.25
    if not broken and fast and level!=10:
        for g in gates:
            if g.kind=="brick" and g.rect.grow(.88).has_point(car.p) and car.vel.dot(car.p.direction_to(g.rect.get_center()))>1.3:
                _break_wall(g.rect.get_center(),car.driver)
    car.p=slide(car.p,car.vel*DT,0.72)
    car.dist+=car.p.distance_to(prev)
    if fast and car.p.distance_to(prev)<0.008:
        if _spill(car.p,car.driver,1.03):car.vel*=-0.18
    if car.loaded:
        items.loot.p=car.p
    for a in actors:
        if a.ride:
            a.p=car.p
            a.dir=car.dir
        elif fast and car.p.distance_to(a.p)<1.12:
            _fall(a,car.driver,car.dir)
    if car.p.distance_to(guard.p)<1.48 and fast: _hit_guard(car.p,car.driver)

func _things(commands):
    var cart=items.cart
    if rule and rule.cart_motion(self,cart):pass
    elif cart.vel.length_squared()>0.03:
        var prev=cart.p
        cart.p=slide(cart.p,cart.vel*DT,0.37)
        cart.yaw=atan2(cart.vel.y,-cart.vel.x)
        if cart.vel.length()>2.25:
            for d in devices:
                if d.kind in ["bumper","bell"] and cart.p.distance_to(d.p)<.93 and d.time<=d.cap-26:
                    if d.kind=="bumper":cart.vel=Vector2.ZERO
                    else:_noise(d.p,cart.src)
                    _pulse(d,cart.src)
                    if level==2 and conveyor==0:
                        freight=cart.src
                        show.erase("manual")
                        conveyor=1
                        tell("出仓了！",200)
                    break
            _spill(cart.p,cart.src,0.58)
            if not items.sign.get("hidden",false) and not items.sign.tipped and cart.p.distance_to(items.sign.p)<0.87:
                items.sign.tipped=true
                damage+=188
                _noise(items.sign.p,cart.src)
                event("smash",items.sign.p,cart.src)
        if booth and cart.p.distance_to(BAY)<0.48:
            cart.vel=Vector2.ZERO
            if not guard.blocked:
                event("bump",cart.p,cart.src)
                tell("购物车卡住了岗亭出口",100)
        elif cart.p.distance_to(prev)<0.0005:
            cart.vel=Vector2.ZERO
            event("smash",cart.p,cart.src)
            damage+=210
        else:
            if cart.vel.length()>2.2:
                for a in actors:
                    if a.id==cart.src or cart.hit.has(a.id): continue
                    if a.p.distance_to(cart.p)<0.96:
                        _fall(a,cart.src,cart.vel.normalized())
                        cart.hit.append(a.id)
                if cart.p.distance_to(guard.p)<1.28:
                    _hit_guard(cart.p,cart.src)
            cart.vel=cart.vel.move_toward(Vector2.ZERO,7.52*DT)
    for key in items:
        var o=items[key]
        if o.air<=0: continue
        var prev=o.p
        o.p=airborne(o.p,o.vel*DT)
        if level==19 and key=="loot":
            show.flown+=o.p.distance_to(prev)
            show.west+=maxf(0.,prev.x-o.p.x)
        # The rubber lip kicks an unattended throw back onto the pavement.
        if key=="loot" and o.p.x< VAN.x+.061 and absf(o.p.y-VAN.y)<1.221 and o.vel.x< -.9:
            o.p.x=VAN.x+.132
            o.vel=Vector2(-o.vel.x*.51,o.vel.y*.37)
            o.air=maxi(10,o.air)
            event("squash",o.p,o.src,"尾门")
        # Both a rolling trolley and a thrown prop can strike a mechanical trigger.
        if o.vel.length()>2.25:
            for d in devices:
                if d.kind in ["bell","bumper"] and o.p.distance_to(d.p)<1.06 and within(o.p,d.p,1.06):
                    _pulse(d,o.src)
                    o.vel=Vector2.ZERO
                    o.air=1
                    break
        if o.p.distance_to(prev)<0.005:
            if o.vel.length()>4.: _spill(o.p,o.src,0.44)
            o.vel=Vector2.ZERO
        o.air-=1
        var f=1.0-float(o.air)/32.0
        o.height=0.72*(1-f)+sin(f*PI)*1.4
        if level in [15,16] and key=="loot":Tempo.check_air(self,o,prev)
        if key=="loot" and ((rule and rule.receive(self,o)) or Tempo.load_in_air(self,o)):continue
        if o.air<28:
            for a in actors:
                if a.caught or a.escaped or a.ride or a.fallen>0 or a.id==o.src: continue
                var catch_range=1.04 if level in [2,4,5,11,15,16] else .79
                if commands[a.id].hold or a.ready>0:catch_range=maxf(catch_range,1.29)
                if rule and not rule.can_catch(self,a,o):continue
                if not can_catch(a.p,o,catch_range):continue
                if a.hand=="" and (commands[a.id].hold or a.ready>0 or key=="loot"):
                    _take(a,key)
                    break
                if o.vel.length()>4.0 and level!=3:
                    _fall(a,o.src,o.vel.normalized())
                    o.vel*=0.3
        if o.owner!=-1: continue
        if o.p.distance_to(guard.p)<1.05 and key!="loot" and o.vel.length()>4.0:
            _hit_guard(o.p,o.src)
        if o.air==0:
            if rule and rule.lands(self,key,o):continue
            o.height=0.0
            o.vel=Vector2.ZERO
            # Settle just beyond a net, never inside an obstacle.
            for fence in fences:
                if fence.grow(.21).has_point(o.p):
                    if fence.size.x<fence.size.y:
                        o.p.x=fence.end.x+.26 if o.p.x>=fence.get_center().x else fence.position.x-.26
                        continue
                    o.p.y=fence.end.y+.26 if o.p.y>=fence.get_center().y else fence.position.y-.26
            event("drop",o.p,o.src,key)
            if key!="loot": _noise(o.p,o.src)
            if key=="loot" and level in [15,16]:
                if o.p.y>1.6:
                    var lead=(o.p-car.p).dot(car.dir)
                    tell(("包裹落在车前。" if lead>.55 else ("包裹落在车后。" if lead<-.55 else "车斗擦着包裹过去了。")),108)
                else:tell("扑空了。",150)
    var bag=items.loot
    if bag.p.y> -1.99 and level==1 and alarm<0: _alarm(bag.p,bag.owner if bag.owner>=0 else bag.src)

func _pulse(d,id):
    d.time=d.cap
    d.lit=true
    d.src=id
    if level==7:Matinee.shout(self,d.p,id,d.cap)
    event("bell",d.p,id,d.label)
    if d.kind=="bumper":event("bump",d.p,id)
    say(actors[id],"命中！",54)

func _transport():
    var bag=items.loot
    if conveyor==4:return
    if conveyor==1:
        bag.p.x-=DT*(9.13 if show.has("manual") else 11.35)
        bag.yaw+=.015
        if bag.p.x<= -8.4:
            conveyor=3
            chute=30
    elif conveyor==-1:
        bag.p=bag.p.move_toward(Vector2(7.7,-4.55),DT*6.0)
        if bag.p.x>=7.69:conveyor=0
    if conveyor==3:
        chute-=1
        var station=devices[1]
        station.lit=true
        station.time=chute
        station.cap=30
        for a in actors:
            if not a.caught and not a.escaped and a.hand=="" and a.fallen<=0 and a.p.distance_to(bag.p)<1.55:
                _take(a,"loot")
                station.lit=false
                station.time=0
                return
        if chute<=0:
            station.lit=false
            conveyor=-1

func _gallery():
    var screen=items.screen
    # Project the actual held canvas onto the laser segment.
    var beam_contact=Geometry2D.get_closest_point_to_segment(screen.p,EYE+Vector2.LEFT*.5,Vector2(-11.9,EYE.y))
    var upright=screen.owner>=0 or tick<screen.get("stable",0)
    eye_blocked=upright and screen.p.distance_to(beam_contact)<1.22
    if screen.owner==-1 and screen.has("stable"):
        screen.tipped=tick>=screen.stable
    else: screen.tipped=false
    devices[0].lit=eye_blocked
    eye_end=Vector2(screen.p.x if eye_blocked else -11.9,EYE.y)
    if eye_blocked:
        devices[0].src=screen.owner
        var shade=screen.owner if screen.owner>=0 else screen.src
        if shade>=0 and items.loot.owner>=0 and items.loot.owner!=shade and items.loot.p.y<-.85:show.shade=true
    if items.loot.owner>=0 and not eye_blocked and items.loot.p.y<-.85:_alarm(items.loot.p,items.loot.owner)

func _hotel():
    var cat=items.loot
    var pen=items.laser
    laser_on=(pen.owner>=0 or (pen.air==0 and tick<pen.get("stable",0))) and cat.owner==-1 and not cat.air
    if scared>0:scared-=1
    if laser_on:
        dot=Vector2(clampf(-pen.p.x,-9.9,9.85),clampf(pen.p.y-3.1,-6.25,-3.55))
    # The laser's reflected spot must remain inside the open elevator cab.
    var active=laser_on and absf(dot.x-LIFT.x)<1.43 and absf(dot.y-LIFT.y)<1.04
    devices[0].lit=active
    if lift<0:
        if laser_on:
            cat.p=cat.p.move_toward(dot,DT*4.25)
        if scared>0:cat.p=cat.p.move_toward(Vector2(-8.2,-5.15),DT*5.0)
        if active and cat.p.distance_to(LIFT)<1.15 and devices.back().lit:
            handler=pen.owner if pen.owner>=0 else pen.src
            lift=0
            event("bell",cat.p)
            tell("客梯里传来一声猫叫。",165)
    elif lift<52:
        if active:
            lift+=1
            cat.p=cat.p.move_toward(devices[1].p,DT*5.15)
            if lift==52:event("cat",cat.p)
        else:
            lift=maxi(-1,lift-1)
            cat.p=cat.p.move_toward(LIFT,DT*5.15)
    elif lift==52 and cat.owner==-1:
        show.cat_patience=0 if active else show.get("cat_patience",0)+1
        if show.cat_patience>36:lift=51
    if cat.owner>=0:lift=55
    devices[1].lit=lift==52

func _mechanisms():
    for i in devices.size():
        var d=devices[i]
        var before=d.lit
        if d.kind in ["hold","pad"]:
            d.lit=false
            if d.kind=="pad" and items.cart.p.distance_to(d.p)<=1.1:
                d.lit=true
                d.src=items.cart.src
            for a in actors:
                if a.caught or a.escaped or a.fallen>0:continue
                if (d.kind=="hold" and a.holding==i) or (d.kind=="pad" and a.p.distance_to(d.p)<=1.08):
                    d.lit=true
                    d.src=a.id
            if before!=d.lit:event("switch",d.p,d.src)
        elif d.kind in ["bumper","bell"]:
            d.time=maxi(d.time-1,0)
            d.lit=d.time>0
    match level:
        2:_transport()
        9:Forge.handle(self)
        3:_hotel()
        6:_gallery()
        7:Matinee.move(self)
    for i in gates.size():
        var g=gates[i]
        var open=true
        for d in devices:
            if d.gate==i and not d.lit:open=false
        if level==3:open=lift>=0
        if g.kind=="brick":open=broken
        if level==7:open=open and devices.back().lit
        if g.v>=.72 and not open:
            for a in actors:
                if level not in [15,16] and not a.caught and not a.escaped and g.rect.grow(.5).has_point(a.p):open=true
            if truck and g.rect.grow(.88).has_point(car.p):open=true
            for o in items.values():
                if level not in [15,16] and not o.get("hidden",false) and o.owner==-1 and g.rect.grow(.25).has_point(o.p):open=true
        if open!=g.live:
            g.live=open
            event("door" if open else "close",g.rect.get_center(),-1,g.label)
        g.v=move_toward(g.v,1. if open else 0.,DT*(3.8 if open else 2.6))

func _security():
    guard.pace=0.0
    var was=guard.blocked
    guard.blocked=items.cart.p.distance_to(BAY)<0.95 and guard.p.y<3.11 and guard.p.x< -8.1
    if guard.blocked and not was:
        event("save",items.cart.p,items.cart.src,"岗亭封锁")
        saves+=1
    if guard.blocked or guard.stun>0:
        guard.stun=maxi(guard.stun-1,0)
        return
    var dest=Vector2(-10.0,1.83)
    var speed=2.4
    var distracted=tick<noise
    var o=items.loot
    var active=alarm>=0 and tick-alarm>52
    if level==6:
        dest=Vector2(-6.75 if guard.patrol==0 else 7.0,4.22)
        speed=2.78
        if guard.p.distance_to(dest)<0.12: guard.patrol=1-guard.patrol
    if distracted:
        dest=lure
        speed=4.6
    elif active:
        dest=o.p
        speed=4.96
        if level==1:
            speed=3.88
            if dest.y<3.9: dest=Vector2(-6.74,4.72)
        if level==12:speed=4.96
    if level==12:
        if guard.p.x < -7.72 and dest.x > -7.72:
            dest=Vector2(-9.8,3.78) if guard.p.y<3.57 else Vector2(-6.88,3.88)
        elif distracted and dest.x>1.8 and guard.p.x<2.1:dest=Vector2(3.5,3.85)
        elif not distracted and dest.x<3. and guard.p.x> -2.3 and guard.p.y>=-.85:
            # Coming back from the gong, take the same aisle that got
            # us here. A straight line to the safe crosses the vial rack.
            if guard.p.x>=5.93 and guard.p.y<2.58:
                dest=Vector2(6.432,3.21)
            elif guard.p.x>=1.71 and guard.p.y<2.99:
                dest=Vector2(2.23,3.38)
            else:
                dest=Vector2(-2.56,3.38)
        elif dest.y< -2.6 and guard.p.y>=-2.6:dest=Vector2(-4.5,-2.65)
        elif not distracted and active and o.owner>=0 and guard.p.y< -2.6 and o.p.y>-2.6:dest=Vector2(-4.5,-1.9)
    elif booth and guard.p.x< -8.0 and dest.x> -8.0 and guard.p.y<3.56:
        dest=Vector2(-9.5,3.62)
    elif booth and guard.p.x>= -8.0 and dest.x< -8.0 and guard.p.y<3.58:
        dest=Vector2(-6.75,3.72)
    elif dest.y< -2.6 and guard.p.y>= -2.6:
        dest=Vector2(-4.5,-2.48)
    var prev=guard.p
    guard.p=slide(guard.p,guard.p.move_toward(dest,speed*DT)-guard.p,0.33,true)
    var delta=prev.distance_to(guard.p)
    if delta>0.0001:
        guard.dir=prev.direction_to(guard.p)
        guard.step+=delta
        guard.pace=delta/DT/4.0
    guard.angry=active and not distracted
    if o.owner<0 or distracted: return
    var thief=actors[o.owner]
    if (active or level==6) and thief.p.distance_to(guard.p)<1.03 and (level!=1 or thief.p.y>2.45):
        # In the marked final sprint the guard contests the handoff itself.
        # If intercepted, the tape contains the person's real E command.
        # No E is synthesized when that person is later rescued.
        if level==1 and thief.dash and deliverer!=thief.id:
            if at_van(thief) and thief.rest<100: return
            if not at_van(thief): return
        thief.caught=true
        thief.caught_at=tick
        thief.holding=-1
        say(thief,"被捕",9999)
        _release(thief,false,true)
        guard.stun=50
        event("caught",thief.p,thief.id)
        if thief==me(): tell("保安听见收银机响，从岗亭冲了出来。" if level==1 else "同伙还在行动，可继续观察或倒带",200)

func _finish(id):
    if won or id<0 or not can_deliver(actors[id]):return
    won=true
    winner=id
    event("win",items.loot.p,id)

func step(input):
    if won or timed_out: return
    deliverer=-1
    flash=maxi(0,flash-1)
    var commands=[]
    for t in tapes:
        if tick<t.size(): commands.append(t[tick].duplicate() if rule else t[tick])
        elif t.size()>0 and t.back().hold: commands.append(command(Vector2.ZERO,false,false,true))
        else: commands.append(IDLE)
    var c=input.duplicate()
    if c.hold and level in [8,12] and me().holding<0 and nearest(me()).begins_with("pad"): c.use=true
    if c.hold and level==4 and me().hand=="" and not me().vault and me().rest_hold==0 and items.loot.owner==-1 and nearest(me())=="loot":c.use=true
    if c.hold and level in [4,11,13,15,16] and not me().brace and not me().vault and me().rest_hold==0 and Tempo.boost_index(self,me())>=0:c.use=true
    # An E pressed on the last stride only persists while it is physically
    # held. The cargo still needs its carrier and a press at the rear doors.
    if c.hold and me().loading>=0 and can_deliver(me()):c.use=true
    if c.use:
        c.target=nearest(me())
        # An empty rehearsal can run one stride past the doors. Remember
        # the gesture at that van, never a press made elsewhere on set.
        if c.target=="" and not me().ride and me().p.x>=VAN.x-.1 and me().p.distance_to(VAN)<1.86:
            c["at_tail"]=true
    commands.append(c)
    if not locked and not me().caught and not me().escaped:tape.append(c)
    elif locked and not me().caught and not me().escaped:
        # A sliver of the photographed dashboard after a blackout. A
        # direction and four lights, without a use target or tape entry.
        me().bulbs=int(c.run)+int(c.hold or c.use)*2+int(c.toss)*4+int(c.ram)*8
        me().needle=c.d
    for a in actors:
        _act(a,commands[a.id])
    c["stopped"]=me().block>0
    if level==1 and me().p.distance_to(pads[0])<1.02:c["plate"]=true
    if me().holding>=0:c["spring"]=me().holding
    if truck: _vehicle(commands)
    _things(commands)
    if rule:rule.move(self,commands)
    if level==4:Post.rotate(self)
    if level==10:Winch.move(self,commands)
    Tempo.pulse(self)
    if level>=13:Tempo.clockwork(self)
    if level==1:_gate()
    else:_mechanisms()
    if dog:_security()
    var courier=car.driver if items.loot.owner==-3 else items.loot.owner
    receiving=courier>=0 and can_deliver(actors[courier])
    if deliverer>=0: _finish(deliverer)
    tick+=1
    timed_out=tick>=TIME[level]*HZ and not won
    if timed_out: event("timeout",me().p,me().id)

func photo():
    # Gameplay dictionaries contain only values. Snapshotting cannot change tape state.
    return {"level":level,"show":show.duplicate(true),"gates":gates.duplicate(true),"devices":devices.duplicate(true),"conveyor":conveyor,"tick":tick,"actors":actors.duplicate(true),"items":items.duplicate(true),"guard":guard.duplicate(),
    "pressed":pressed.duplicate(),"receiving":receiving,"door":door,"alarm":alarm,"car":car.duplicate(),"broken":broken,"locked":locked,
    "lift":lift,"dot":dot,"laser_on":laser_on,"eye_end":eye_end,"eye_blocked":eye_blocked,"flash":flash,
    "shattered":shattered.duplicate(),"won":won,"winner":winner}

# Shared by the departure board and the printed report. A passenger
# on a loaded vehicle leaves with its driver, including the last tick.
func status_on_departure(a,carrier):
    if a.caught:return -1
    if a.escaped or (a.id==carrier and a.p.distance_to(VAN)<1.06) or (a.ride and car.loaded):return 1
    return 0

func report():
    var caught=0
    var escaped=0
    var whereabouts=[]
    for a in actors:
        var state=status_on_departure(a,winner)
        whereabouts.append(state)
        if state<0:caught+=1
        if state>0:escaped+=1
    var notes=["嫌疑人坚称独自作案。经核实，其供述属实。","指纹提取顺利。所有手指都来自同一双手。","嫌疑人拒绝指认同伙，理由是没有镜子。"]
    var note=notes[(tick+actors.size())%notes.size()]
    if level==2 and show.has("manual"):note="冷库拒付运费。发货单的盖章处，只有一枚肩印。"
    if level==3: note="猫主动上车。暂无法判明它是赃物还是主谋。"
    if level==12: note="嫌疑人于昨日被捕，将于明日首次作案。"
    if swap_done: note="画已归还。馆长表示，新的这幅更像真迹。"
    if guard.blocked: note="岗亭未失守。唯一未能返回岗位的是购物车。"
    if passes>0: note="监控拍到嫌疑人将赃物交给了自己。"
    if level==7: note="观众起立鼓掌。返场时才发现奖品已经不在台上。"
    if level==9: note="报案者称黄金不怕火炼，但没说谁去接。" if show.burnt>0 else "厂方称金砖出炉后少了几克。已从嫌疑人手套里找到。"
    if level==10:
        if show.chipped:note="保险柜超速，车轴当场辞职。"
        elif show.carted and damage>89000:note="银行已向超市索赔。超市表示，购物车也被偷了。"
        elif show.carted:note="超市拒绝退还购物车押金。理由是超载三吨。"
        elif show.snag>=0:note="根据鞋底留下的两道刹车印，司机没有开车。"
        else:note="墙还在现场。银行正在清点剩下的几块。"
    if level==13: note="失主拒绝配合调查。它正在车后座舔爪子。"
    if level in [14,55]: note="搬运费已结。所有搬运工要求把钱打进同一张卡。"
    if level==15 and show.rolling: note="邮局给出两张签收单。寄件人和收件人的笔迹一模一样。"
    if level==16: note="车站广播寻找失主时，%d 名乘客同时举了手。"%actors.size()
    if crashes>0: note="受害人已谅解肇事者。双方共用一个身份证号。"
    if winner!=me().id and me().caught: note="嫌疑人被捕时，正携赃物逃离案发现场。"
    var special=false
    match level:
        1: special=guard.blocked and winner!=me().id and items.cart.src==me().id
        2: special=assist
        3: special=handler>=0 and handler!=winner
        4: special=relay
        6: special=swap_done and alarm<0
        7: special=show.misses==0 and show.foil>=0
        8: special=actors.any(func(a):return a.ride and a.id!=car.driver)
        9: special=show.burnt==0 and show.touched.size()>1 and show.tempered>=0
        10: special=struck and show.carted and assist
        12: special=late_noise and locked and late_source>=0 and late_source<me().id
        13: special=show.vaults>0 and show.cat==7 and show.cat_chase!=winner
        14: special=show.bends>=3 and show.held_ticks>=340 and damage==0
        15: special=show.rolling and passes>=1
        16: special=show.vaults>=2 and passes>=3 and show.rolling and actors.size()>=6 and escaped==actors.size()
    if rule:
        special=rule.badge(self)
        var punch=rule.note(self)
        if punch!="":note=punch
    if won and winner>=0 and winner<tapes.size() and tick>0 and tick<=tapes[winner].size():
        var old=tapes[winner][tick-1].get("target","")
        if old=="park":note="停车单上写着空车。地磅对此意见很大。"
        elif old=="exit":note="监控里他两手空空。换个角度再看，多了一件行李。"
    if won and level in [4,11,15,16] and winner>=0:
        # Match the two sides of a real exchange. A jump back down
        # or a pass of the cone doesn't count as receiving the luggage.
        var first_base=-1
        var caught_at=-2
        var took_at=-1
        for e in events:
            if e.tag=="boost" and first_base<0 and e.text.is_valid_int():first_base=e.id
            if e.id!=winner:continue
            if e.tag=="pass" and e.text=="漂亮接力！":caught_at=e.t
            if e.tag=="take" and e.text=="loot":took_at=e.t
        if first_base==winner and took_at==caught_at:
            note="最早把人托上去的那双手，最后接住了%s。"%OBJECT[level]
    return {"special":special,"level":level,"count":actors.size(),"cash":VALUE[level],"damage":damage,"caught":caught,
    "escaped":escaped,"where":whereabouts,"crashes":crashes,"passes":passes,"tick":tick,"winner":winner,"note":note,
    "edition":3,"facts":Ledger.facts(self),"stars":[escaped==actors.size(),Ledger.quality(self),Ledger.third(self,escaped,special)],"saves":saves}
