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
const TIME=Plans.TIME
const PAR=Plans.PAR
const SPECIAL=Plans.SPECIAL
const SHOT=Plans.SHOT
const TOTAL=16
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
        "cool":0,"strike":0,"ride":false,"off":false,"block":0,"zone":false})
    guard={"p":Vector2(-10,1.83),"dir":Vector2.DOWN,"step":0.0,"pace":0.0,"stun":0,"blocked":false,"angry":false,"patrol":0}
    car={"p":Vector2(-4.5,1.38),"driver":-1,"dir":Vector2.UP,"vel":Vector2.ZERO,"loaded":false,"dist":0.0}
    pads=[]
    Plans.new().build(self,n)
    Tempo.begin(self)
    if not dog:guard.p=Vector2(-40,0)
    pressed=[]
    for p in pads: pressed.append(false)
    for d in devices:
        d["src"]=-1
    if level==10:
        gates[2].v=1.
        gates[2].live=true
    conveyor=0
    freight=-1
    weigh=-1
    chute=0
    switched=false
    assist=false
    struck=false
    late_noise=false
    turns=0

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
    if level==1 and door<0.69 and DOOR.grow(r).has_point(p): return false
    for g in gates:
        if level>=15 and r<.6:continue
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
            if level>=15:continue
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

# The right-facing opening of the van is the sole handoff point. The truck
# has a larger chassis, so its center must stay a little farther away.
func at_van(a):
    var p=car.p if a.ride else a.p
    return p.x>=VAN.x and absf(p.y-VAN.y)<=0.92 and p.distance_to(VAN)<=(DOCK if a.ride else HANDOFF)

func can_deliver(a):
    if a.caught or a.escaped or a.fallen>0 or not at_van(a):return false
    if truck:
        return a.ride and car.driver==a.id and car.loaded and items.loot.owner==-3
    return a.hand=="loot" and items.loot.owner==a.id and items.loot.air==0

func nearest(a):
    if a.caught or a.escaped or a.fallen>0: return ""
    if can_deliver(a): return "deliver"
    if a.ride:
        if level<15 and a.id==car.driver and not car.loaded and within(car.p,items.loot.p,2.35): return "load"
        return "leave"
    if a.hand!="":
        if level==6 and a.hand=="copy" and items.loot.owner==-1 and within(a.p,items.loot.p,1.78): return "swap"
        return "drop"
    if Tempo.return_wall(self,a)>=0:return "descend"
    if Tempo.boost_index(self,a)>=0:return "boost"
    if at_van(a):return "exit"
    for i in devices.size():
        var station=devices[i]
        if station.kind=="hold" and a.p.distance_to(station.p)<1.25:return "pad"+str(i)
    if truck and within(a.p,car.p,2.05): return "ride"
    var result=""
    var best=1.66
    for id in items:
        var o=items[id]
        if id=="cart" or id=="sign" or o.owner!=-1 or o.get("hidden",false): continue
        if id=="socket" and locked: continue
        if id=="loot":
            if level==13 and not show.cat_ready:continue
            if level==14 and show.recovery>0:continue
            if (truck and level<15) or (level==3 and lift<52) or (level in [2,9] and conveyor<3):continue
            if level==6 and not swap_done:continue
        if id=="loot" and within(a.p,o.p,1.38):return "loot"
        if within(a.p,o.p,best):
            result=id
            best=a.p.distance_to(o.p)
    if result=="" and level==14 and not at_van(a):return "help"
    if result=="" and level>=15 and car.driver==a.id:return "leave"
    return result

func near_cart(a):
    return not items.cart.get("hidden",false) and within(a.p,items.cart.p,2.0)

func _alarm(p,id):
    if alarm<0:
        alarm=tick
        event("alert",p,id)
        if level==1:
            event("till",p,id,"欢迎下次光临！")
            if id>=0: say(actors[id],"欢迎下次光临！",106)

func _take(a,id):
    var o=items[id]
    if id=="loot":
        if level==5 and o.src==-1 and o.air==0 and not devices[0].lit:
            say(a,"柜门还锁着")
            event("denied",o.p,a.id,"等东锁")
            tell("柜锁响了一声。刚才试过的动作也录下来了。",260)
            return
        if level==12 and not locked:
            say(a,"底座还带电！")
            return
        if level==3: event("cat",o.p,a.id)
        if level==13:
            show.cat=7
            show.cat_ready=false
            a.rest_hold=1
            event("cat",o.p,a.id,"接住")
        if level==14:a.helping=false
        if level in [2,9] and conveyor==3:
            assist=freight!=a.id
            conveyor=4
            event("pass",a.p,a.id,"稳稳接住！")
            say(a,"接到了！")
    if o.air>0 and o.src!=a.id:
        passes+=1
        if id=="loot": relay=true
        event("pass",a.p,a.id,"漂亮接力！")
        say(a,"接得好！",38)
    if id=="loot" and level in [2,9]:conveyor=4
    o.owner=a.id
    o.air=0
    o.vel=Vector2.ZERO
    o.p=a.p
    o.height=0
    a.hand=id
    event("take",a.p,a.id,id)

# A throw inherits part of the runner's momentum. Material and movement, never
# a list of postal slots, determine the flight. The visual preview uses this too.
func throw_velocity(a,key):
    var kind=items[key].kind
    var speed=12.5 if kind=="parcel" else (9.7 if kind=="trunk" else 9.4)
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
        o.air=32
        o.vel=throw_velocity(a,key)
        o.height=0.72
        event("throw",a.p,a.id,key)
    else:
        if not forced:
            for i in 5: o.p=slide(o.p,a.dir*0.17,0.18)
        o.height=0.0
        o.vel=Vector2.ZERO
        event("drop",o.p,a.id,key)
    a.hand=""
    a.dash=false

func _interact(a,c):
    if a.holding>=0 and (not c.hold or a.p.distance_to(devices[a.holding].p)>1.25):
        a.holding=-1
    if c.use:
        var id=c.target
        if id=="" or nearest(a)!=id:
            if id!="": deviation(a,"被抢先了")
            return
        if id=="deliver":
            # Resolve this request only after other actors, impacts and the guard.
            deliverer=a.id
            event("handoff",a.p,a.id,"交货")
            return
        elif id=="help":a.helping=true
        elif id in ["boost","descend"]:return
        elif id=="exit":
            a.escaped=true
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
            a.ride=true
            if car.driver<0: car.driver=a.id
            event("car",a.p,a.id)
            say(a,"我来开！" if car.driver==a.id else "搭个便车")
        elif id=="leave":
            a.ride=false
            if car.driver==a.id:
                car.driver=-1
                for b in actors:
                    if b.ride: car.driver=b.id; break
            a.p=car.p
        elif id=="load":
            car.loaded=true
            items.loot.owner=-3
            event("take",a.p,a.id,"loot")
            say(a,"装车完毕")
        else: _take(a,id)
    if c.toss:
        if a.hand=="loot" and level==14:say(a,"太沉了！")
        elif a.hand!="":_release(a,true)
        elif level in [4,5,11,15,16] and a.id==me().id:
            say(a,"预录抛掷")
            event("mime",a.p,a.id)
            tell("这一抛录下来了。",140)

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
    noise=tick+320
    lure=p
    scared=75
    if locked: late_noise=true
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
            damage+=[0,320,620,2300,860,8500,7200,2600,7500,4850,18000,9600,14800,2100,5500,9000,12000][level]
            event("smash",chip,idx,"货架")
            _noise(p,idx)
            flash=5
            return true
    return false

func _shove(a):
    if a.cool>0: return
    a.cool=32
    a.strike=14
    var cart=items.cart
    if near_cart(a):
        var d=a.p.direction_to(cart.p)
        if abs(d.x)>abs(d.y)*0.68: d=Vector2(signf(d.x),0)
        else: d=Vector2(0,signf(d.y))
        if d==Vector2.ZERO: d=a.dir
        a.dir=d
        cart.vel=d*9.9
        cart.src=a.id
        cart.hit=[]
        cart.skid=0
        event("cart",cart.p,a.id)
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
        if a==b or b.caught or b.escaped: continue
        if within(a.p,b.p,1.62) and (a.dir.dot(b.p-a.p)>=0):
            _fall(b,a.id,a.dir)
            return
    if level==3: _noise(a.p,a.id)
    _spill(a.p,a.id,1.38)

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
    if open!=gate_state:
        event("door" if open else "close",DOOR.get_center())
        gate_state=open
    door=move_toward(door,1.0 if open else 0.0,DT*(3.0 if open else 2.35))

func _act(a,c):
    a.pace=0.0
    a.motion=Vector2.ZERO
    a.cool=maxi(0,a.cool-1)
    a.strike=maxi(0,a.strike-1)
    if a.caught or a.escaped: return
    a.rest+=1
    if a.fallen>0:
        a.p=slide(a.p,a.bump*DT)
        a.bump*=0.89
        a.fallen-=1
        return
    if level>=13 and not a.ride and Tempo.pre_move(self,a,c):return
    if a.ride or (c.use and c.target in ["deliver","exit"]):
        _interact(a,c)
        return
    var d=c.d
    var approach=Vector2(-4.45,2.55)
    var lane=Geometry2D.get_closest_point_to_segment(a.p,approach,VAN)
    if not a.dash and a.hand=="loot" and not at_van(a) and a.p.y>=2.38 and lane.distance_to(a.p)<1.47 and (d.y>0.05 or d.x< -0.05):
        if not a.zone:
            event("sprint",a.p,a.id)
            a.zone=true
        a.dash=true
    if a.dash:
        if d.dot(a.p.direction_to(VAN))< -0.35 and not c.use and not c.toss:
            a.dash=false
        else:
            d=a.p.direction_to(VAN) if a.p.distance_to(VAN)>0.74 else Vector2.ZERO
            if c.toss or c.use: a.dash=false
    if level in [4,11]:
        for belt in belts:
            if belt.rect.has_point(a.p):
                a.p=slide(a.p,belt.d*8.3*DT)
    if d.length_squared()>0.01:
        a.dir=d.normalized()
        a.rest=0
        var load_factor=0.785 if a.hand!="" else 1.0
        var speed=(6.55 if c.run else 4.42)*load_factor
        if a.dash: speed=5.35
        if level==14 and a.helping and not c.run:speed=2.95
        if level==14 and a.hand=="loot":speed=2.95 if c.run or a.dash else 2.38
        var prev=a.p
        a.p=slide(a.p,d*speed*DT)
        var dist=prev.distance_to(a.p)
        a.motion=(a.p-prev)/DT
        a.step+=dist
        a.pace=clampf(dist/DT/4.42,0.0,1.5)
        if dist<0.015 and ((level==1 and DOOR.grow(0.8).has_point(a.p)) or gates.any(func(g):return g.rect.grow(.8).has_point(a.p))):
            a.block+=1
            if a.block>=9 and not c.get("stopped",false): deviation(a,"门关了")
        else: a.block=0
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
        devices[1].time=0
        devices[1].lit=false
        event("alert",p,id)
        tell("破墙触发了警报，外闸落下了。",120)
    event("smash",p,id)
    flash=7

func _vehicle(commands):
    if car.driver<0 or deliverer==car.driver:
        car.vel=Vector2.ZERO
        return
    var c=commands[car.driver]
    if c.d.length_squared()>0:
        car.dir=c.d
    car.vel=car.vel.move_toward(c.d*(8.0 if c.run else 5.5),DT*15.0)
    var prev=car.p
    var fast=car.vel.length()>3.25
    if not broken and fast:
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
    if cart.vel.length_squared()>0.03:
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
        if key=="loot" and Tempo.load_in_air(self,o):continue
        if o.air<28:
            for a in actors:
                if a.caught or a.escaped or a.ride or a.fallen>0 or a.id==o.src: continue
                if a.p.distance_to(o.p)>(1.04 if level in [4,5,11,15,16] else .79): continue
                if a.hand=="" and (commands[a.id].hold or key=="loot"):
                    _take(a,key)
                    break
                if o.vel.length()>4.0 and level!=3:
                    _fall(a,o.src,o.vel.normalized())
                    o.vel*=0.3
        if o.owner!=-1: continue
        if o.p.distance_to(guard.p)<1.05 and key!="loot" and o.vel.length()>4.0:
            _hit_guard(o.p,o.src)
        if o.air==0:
            o.height=0.0
            o.vel=Vector2.ZERO
            # Settle just beyond a net, never inside an obstacle.
            for fence in fences:
                if fence.grow(.21).has_point(o.p):
                    o.p.y=fence.end.y+.26 if o.p.y>=fence.get_center().y else fence.position.y-.26
            event("drop",o.p,o.src,key)
            if key!="loot": _noise(o.p,o.src)
            if key=="loot" and level>=15:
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
    event("bell",d.p,id,d.label)
    if d.kind=="bumper":event("bump",d.p,id)
    if d.gate==2 and level==10 and broken:struck=true
    say(actors[id],"命中！",54)

func _transport():
    var bag=items.loot
    if conveyor==4:return
    if level==9 and conveyor==0 and devices[1].lit:
        weigh=devices[1].src
        conveyor=1
        event("switch",bag.p,weigh,"出炉")
    if conveyor==1:
        if level==9 and bag.p.x<=1.45 and bag.p.x>1.1 and devices[0].lit:
            conveyor=2
            switched=true
            freight=devices[0].src
            event("door",bag.p,freight,"水冷换轨")
        else:
            bag.p.x-=DT*(11.35 if level==2 else 4.9)
            bag.yaw+=.015
            if bag.p.x<=( -8.4 if level==2 else -9.55):
                if level==2:
                    conveyor=3
                    chute=30
                else:
                    conveyor=-1
                    tell("金砖滑过岔口，回炉了。",180)
    elif conveyor==2:
        bag.p=bag.p.move_toward(devices[2].p,DT*5.8)
        if bag.p.distance_to(devices[2].p)<.1:
            conveyor=3
            chute=175
    elif conveyor==-1:
        bag.p=bag.p.move_toward(Vector2(9.35,-4.85) if level==9 else Vector2(7.7,-4.55),DT*6.0)
        if bag.p.x>=(9.34 if level==9 else 7.69):
            conveyor=0
            if level==2:tell("出货口又把鱼吞回去了。",200)
    if conveyor==3:
        chute-=1
        var station=devices[1 if level==2 else 2]
        station.lit=true
        station.time=chute
        station.cap=30 if level==2 else 0
        for a in actors:
            if not a.caught and not a.escaped and a.hand=="" and a.fallen<=0 and a.p.distance_to(bag.p)<1.55:
                _take(a,"loot")
                station.lit=false
                station.time=0
                return
        if chute<=0:
            station.lit=false
            if level==9:conveyor=3;chute=175
            else:conveyor=-1

func _gallery():
    var screen=items.screen
    # Project the actual held canvas onto the laser segment.
    var beam_contact=Geometry2D.get_closest_point_to_segment(screen.p,EYE+Vector2.LEFT*.5,Vector2(-11.9,EYE.y))
    eye_blocked=screen.owner>=0 and screen.p.distance_to(beam_contact)<1.22
    devices[0].lit=eye_blocked
    eye_end=Vector2(screen.p.x if eye_blocked else -11.9,EYE.y)
    if eye_blocked:devices[0].src=screen.owner
    if items.loot.owner>=0 and not eye_blocked and items.loot.p.y<-.85:_alarm(items.loot.p,items.loot.owner)

func _hotel():
    var cat=items.loot
    var pen=items.laser
    laser_on=pen.owner>=0 and cat.owner==-1 and not cat.air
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
            handler=pen.owner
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
    elif lift==52 and cat.owner==-1 and not active:
        lift=51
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
        2,9:_transport()
        3:_hotel()
        6:_gallery()
    for i in gates.size():
        var g=gates[i]
        var open=true
        for d in devices:
            if d.gate==i and not d.lit:open=false
        if level==3:open=lift>=0
        if level==10 and i==2 and not broken:open=true
        if g.kind=="brick":open=broken
        if level==7:open=open and devices.back().lit
        if level==7 and open:assist=true
        if g.v>=.72 and not open:
            for a in actors:
                if level<15 and not a.caught and not a.escaped and g.rect.grow(.5).has_point(a.p):open=true
            if truck and g.rect.grow(.88).has_point(car.p):open=true
            for o in items.values():
                if level<15 and not o.get("hidden",false) and o.owner==-1 and g.rect.grow(.25).has_point(o.p):open=true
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
        if tick<t.size(): commands.append(t[tick])
        elif t.size()>0 and t.back().hold: commands.append(command(Vector2.ZERO,false,false,true))
        else: commands.append(IDLE)
    var c=input.duplicate()
    if c.hold and level in [5,8,9,12] and me().holding<0 and nearest(me()).begins_with("pad"): c.use=true
    if c.hold and level in [13,15,16] and not me().brace and not me().vault and me().rest_hold==0 and Tempo.boost_index(self,me())>=0:c.use=true
    if c.use: c.target=nearest(me())
    commands.append(c)
    if not locked and not me().caught and not me().escaped: tape.append(c)
    for a in actors:
        _act(a,commands[a.id])
    c["stopped"]=me().block>0
    if level==1 and me().p.distance_to(pads[0])<1.02:c["plate"]=true
    if me().holding>=0:c["spring"]=me().holding
    if truck: _vehicle(commands)
    _things(commands)
    Tempo.pulse(self)
    if level>=13:Tempo.clockwork(self)
    if level==1:_gate()
    else:_mechanisms()
    if dog:_security()
    if deliverer>=0: _finish(deliverer)
    tick+=1
    timed_out=tick>=TIME[level]*HZ and not won
    if timed_out: event("timeout",me().p,me().id)

func photo():
    # Gameplay dictionaries contain only values. Snapshotting cannot change tape state.
    return {"show":show.duplicate(true),"gates":gates.duplicate(true),"devices":devices.duplicate(true),"conveyor":conveyor,"tick":tick,"actors":actors.duplicate(true),"items":items.duplicate(true),"guard":guard.duplicate(),
    "pressed":pressed.duplicate(),"door":door,"alarm":alarm,"car":car.duplicate(),"broken":broken,"locked":locked,
    "lift":lift,"dot":dot,"laser_on":laser_on,"eye_end":eye_end,"eye_blocked":eye_blocked,"flash":flash,
    "shattered":shattered.duplicate(),"won":won,"winner":winner}

func report():
    var caught=0
    var escaped=0
    for a in actors:
        if a.caught: caught+=1
        elif a.escaped or (a.id==winner and a.p.distance_to(VAN)<1.06) or (a.ride and car.loaded): escaped+=1
    var notes=["嫌疑人坚称独自作案。经核实，其供述属实。","指纹提取顺利。所有手指都来自同一双手。","嫌疑人拒绝指认同伙，理由是没有镜子。"]
    var note=notes[(tick+actors.size())%notes.size()]
    if level==3: note="猫主动上车。暂无法判明它是赃物还是主谋。"
    if level==12: note="嫌疑人于昨日被捕，将于明日首次作案。"
    if swap_done: note="画已归还。馆长表示，新的这幅更像真迹。"
    if guard.blocked: note="岗亭未失守。唯一未能返回岗位的是购物车。"
    if passes>0: note="监控拍到嫌疑人将赃物交给了自己。"
    if level==13: note="失主拒绝配合调查。它正在车后座舔爪子。"
    if level==14: note="搬运费已结。四名搬运工要求把钱打进同一张卡。"
    if level==15 and show.rolling: note="包裹运输途中从未落地。寄件人和收件人为同一人。"
    if level==16: note="车站广播寻找失主时，六名乘客同时举了手。"
    if crashes>0: note="受害人已谅解肇事者。双方共用一个身份证号。"
    if winner!=me().id and me().caught: note="嫌疑人被捕时，正携赃物逃离案发现场。"
    var special=false
    match level:
        1: special=guard.blocked and winner!=me().id and items.cart.src==me().id
        2: special=assist
        3: special=handler>=0 and handler!=winner
        4: special=relay
        5: special=relay and devices[0].src==winner
        6: special=swap_done and alarm<0
        7: special=assist and devices[0].src!=devices[1].src
        8: special=actors.any(func(a):return a.ride and a.id!=car.driver)
        9: special=switched and assist
        10: special=struck and car.loaded
        11: special=passes>=2
        12: special=late_noise and locked
        13: special=show.vaults>0 and show.cat==7 and show.cat_chase!=winner
        14: special=show.help_ids.size()>=4
        15: special=show.rolling and passes>=1
        16: special=show.vaults>=2 and passes>=3 and show.rolling and actors.size()>=6
    return {"special":special,"level":level,"count":actors.size(),"cash":VALUE[level],"damage":damage,"caught":caught,
    "escaped":escaped,"crashes":crashes,"passes":passes,"tick":tick,"winner":winner,"note":note,
    "stars":[actors.size()<=PAR[level],damage<=(89000 if level in [8,10] else 0),special if level in [4,11] else escaped==actors.size()],"saves":saves}
