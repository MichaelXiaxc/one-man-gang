extends RefCounted
## The final acting pass. Only nodes in the view are posed. All timings are
## counts of photographed simulation ticks, including the held poses.
const Relay=preload("res://cast_life_relay.gd")
var view
var security=false
var handcuffs=[]
var links=[]
var cuff_glow
const Clay=preload("res://cast_mesh.gd")
var relay=Relay.new()

func build(factory,original):
    view=factory.view
    security=original.dog
    relay.build(view,original)
    if security:_forge(factory)

func _forge(k):
    # Two hinged jaws, a short length of chain, brass pawls and a latch.
    for j in 2:
        var cuff=k._node(k)
        var sides=[]
        for signum in [-1.,1.]:
            var m=Clay.new()
            var r=.208
            var root=Vector3(.0,.0,-r)
            var last=root
            for i in 11:
                var angle=PI*(i+1)/11.
                var p=Vector3(r*signum*sin(angle),0.,-r*cos(angle))
                m.rod(last,p,.048,Color("b2d6ee") if signum==1. else Color("4885b3"),-1.,8)
                if i==10:m.oval(p,Vector3(.055,.059,.071),k.YELLOW)
                last=p
            m.rod(root-Vector3.UP*.053,root+Vector3.UP*.036,.087,k.RED)
            m.rod(root+Vector3.UP*.037,root+Vector3.UP*.068,.042,k.CREAM)
            sides.append(k._batch(cuff,m))
        handcuffs.append([cuff,sides])
    for j in 4:
        var m=Clay.new()
        m.loop(Vector3.ZERO,.062,.027,Color("dceafa"),Vector3.ZERO,10)
        links.append(k._batch(k,m))
    cuff_glow=view._light(k,Vector3.ZERO,Color("ff2c15"),1.24,1.673)

func _cuffs(f):
    var g=f.guard
    var officer=view.dog
    var age=-1
    var target=f.items.loot.owner
    for a in f.actors:
        if a.caught and f.tick-a.caught_at<42:
            target=a.id
            age=f.tick-a.caught_at
    var active=(g.angry or f.level==6) and target>=0 and not g.blocked and (g.stun<=0 or age>=0)
    for row in handcuffs:row[0].visible=active
    for link in links:link.visible=active
    cuff_glow.visible=active
    if not active:return
    var gap=f.actors[target].p.distance_to(g.p)
    var threaten=1.-smoothstep(.821,2.747,gap)
    var close=smoothstep(0.,6.,age) if age>=0 else .0
    var hand=officer.arms[1].to_global(Vector3(0.,-.478,.014))
    var base=hand+Vector3(.092,.038,.141)
    var runner=view.burglars[target].position
    var lift=officer.position+Vector3(.523,1.764+.171*sin(.197*f.tick),.198)
    var swing=lerpf(.0,1.,threaten)*(1.-close)
    if swing>.01:
        _reach_up(officer,swing)
    var p=base.lerp(lift,swing)
    var reach=Vector3(.234+.074*sin(f.tick*.141),-.226,.511)
    var q=p+reach.lerp(Vector3(-.162,.063,.629),swing)
    if close>.0:
        p=p.lerp(runner+Vector3(.206,.769,.141),close)
        q=q.lerp(runner+Vector3(.526,.585,.486),close)
    for j in 2:
        var row=handcuffs[j]
        row[0].position=q if j else p
        row[0].scale=Vector3.ONE*(1.13+.26*swing)
        var pivot=Vector3(.0,.0,-.208)
        row[0].rotation=Vector3(.287+.167*cos(f.tick*.187),.813-j*PI,-.17+.116*sin(f.tick*.313))
        for i in 2:
            var r=row[1][i]
            r.rotation.y=(1.-2.*i)*(.103+.542*threaten)*(1.-close)
            r.position=pivot-r.basis*pivot
    for j in 4:
        var t=.21+.193*j
        var a=links[j]
        a.position=p.lerp(q,t)-Vector3.UP*sin(PI*t)*.077
        a.rotation=Vector3(.283,.176,1.317*(j%2))
    cuff_glow.position=p+Vector3.UP*.147
    cuff_glow.light_energy=(1.35+sin(f.tick*.461))*threaten*(1.-close*.421)

func _reach_up(officer,amount):
    officer.arms[1].rotation=officer.arms[1].rotation.lerp(Vector3(-2.43,.13,.864),amount)

func refresh(f,_clock):
    var riders=0
    for a in f.actors:
        if a.ride and a.id!=f.car.driver:riders+=1
    var seat=0
    for a in f.actors:
        var body=view.burglars[a.id]
        if a.caught or a.escaped or a.fallen>0 or a.vault>0. or a.helping:continue
        if a.brace:
            if f.items.loot.air>0:relay.pose(f,a,body)
            continue
        if a.ride:
            if a.id==f.car.driver:_driver(f,body,riders)
            else:
                _passenger(f,body,seat)
                seat+=1
        elif a.strike==0 and not relay.pose(f,a,body):
            _wait(f,a,body)
    relay.release(f)
    if security:
        _patrol(f)
        _cuffs(f)

# A held look with its own lead-in and release. No previous frame is needed.
static func _beat(x:float,start:float,top:float,hold:float,end:float)->float:
    return smoothstep(start,top,x)*(1.-smoothstep(hold,end,x))

static func _to(body,target:Vector2)->Vector2:
    var delta=target-Vector2(body.position.x,body.position.z)
    return delta.rotated(body.pivot.rotation.y)

func _wait(f,a,body):
    if a.rest<29 or a.ready or a.hand!="" or a.tension>0. or a.aiming:return
    if f.tick-a.release<26 or f.tick-a.received<24:return
    # Attention follows a carrier, then the live partner, then the exhibit.
    var target=f.items.loot.p
    var partner=f.actors.back()
    if f.items.loot.owner<0 and f.items.loot.air==0 and not partner.escaped and not partner.caught and partner.id!=a.id:
        var mate=view.burglars[partner.id]
        target=Vector2(mate.position.x,mate.position.z)
    var d=_to(body,target)
    if d.length_squared()<.24:return
    var k=body.index
    var age=float(a.rest-29)
    var beat=fposmod(age+13.*k,191.+k*9.)
    var glance=_beat(beat,4.,14.,57.,77.)
    var nod=_beat(beat,17.,23.,25.,32.)
    var settle=smoothstep(0.,21.,age)
    var turn=clampf(d.x/maxf(.58,maxf(.65*d.length(),d.y)),-1.,1.)
    var amount=settle*(.36+.64*glance)
    var tilt=[.16,-.13,.09,.18,-.09,.08][k]
    body.mask.rotation.y+=turn*amount*.83
    body.mask.rotation.x+=settle*(nod*(.21 if k==3 else .105)-.084*glance)
    body.mask.rotation.z+=tilt*glance*settle
    if a.holding>=0:return
    body.trunk.rotation.y+=turn*amount*.225
    body.trunk.rotation.z-=turn*amount*.092
    body.arms[k%2].rotation.x-=amount*(.28 if k==1 else .136)
    body.arms[k%2].rotation.z+=(1. if k%2 else -1.)*.207*amount

func _patrol(f):
    var g=f.guard
    var b=view.dog
    if _arrest(f,b) or g.stun>0:return
    var t=float(f.tick)
    var since=t-f.alarm if f.alarm>=0 else -1.
    var target=f.items.loot.p
    var alert=_beat(since,0.,8.,52.,68.)
    if g.blocked:
        # The wheels are locked. Try to push once, then look over the cart.
        var jam=fposmod(maxf(since-45.,0.) if since>=0. else t,142.)
        var shove=_beat(jam,1.,7.,13.,25.)+.75*_beat(jam,27.,32.,34.,42.)
        var lean=_beat(jam,1.,11.,45.,58.)
        var glare=_beat(jam,47.,62.,114.,138.)
        var side=clampf((target.x-g.p.x)*.55,-1.,1.)
        b.trunk.rotation=Vector3(.235*lean-.09*shove,.18*glare*side,-.14*glare*side)
        b.pivot.position.y+=.075*shove
        b.mask.rotation=Vector3(-.242-.24*glare-.17*shove,.707*glare*side,.156*side*glare)
        for j in 2:
            var signum=j*2.-1.
            b.arms[j].rotation=Vector3(-.37-.86*lean-.6*shove,0.,signum*(.38+.21*lean))
            b.legs[j].rotation.z+=signum*.133
        return
    if g.angry or alert>.001:
        # Eyes and ears lead the pursuit. Hold a paw to the radio during
        # the gap between the alarm and the first running step.
        var d=_to(b,target)
        var turn=clampf(d.x/maxf(.84,.69*d.length()),-1.,1.)
        var intent=1. if g.angry else alert
        var launch=_beat(since,31.,48.,52.,61.)
        var perk=_beat(since,1.,6.,8.,15.)
        var listen=_beat(since,6.,16.,35.,45.)
        var chase=1. if g.angry else 0.
        var near=1.-smoothstep(.5,2.,d.length())
        b.pivot.position.y+=.115*perk-.066*launch
        b.trunk.rotation.x+=.162*launch-.19*perk+.12*chase
        b.trunk.rotation.y+=turn*(.24*alert+.11*chase)
        b.trunk.rotation.z-=turn*.128*intent
        b.mask.rotation.x-=.17*launch+.146*chase+.13*perk
        b.mask.rotation.y=lerp_angle(b.mask.rotation.y,turn*(.585+.17*chase),intent)
        b.mask.rotation.z+=.156*alert-.1*turn*chase
        for j in 2:
            var side=j*2.-1.
            var arm=b.arms[j]
            arm.rotation.z+=side*(.49*perk+.145*alert+.13*chase)
            arm.rotation.x+=.64*launch
            if side*turn<=0. and (j==0 or turn<0.):
                arm.rotation=arm.rotation.lerp(Vector3(-2.835,-.08*side,.832*side),listen)
            arm.rotation.x=lerpf(arm.rotation.x,-1.53+.17*side,near*chase)
        if g.angry and f.items.loot.owner>=0:
            var mark=view.burglars[f.items.loot.owner].position
            var gap=b.position-mark
            var weight=1.-smoothstep(.14,1.16,Vector2(gap.x,gap.z).length())
            # Leave the runner's eyes clear at a contested handoff.
            b.position+=Vector3(.92-gap.x,0.,-.38-gap.z).limit_length(1.)*weight
    elif g.pace>.05:
        # A patrol goes by ear. The feet keep their own line.
        b.mask.rotation.y-=g.dir.x*.42*(.53+.47*cos(t*.046))
        b.mask.rotation.x-=.128
    else:
        var glance=fposmod(t,193.)
        b.mask.rotation.y+=.571*_beat(glance,34.,45.,79.,99.)-.47*_beat(glance,103.,117.,142.,164.)

func _arrest(f,b)->bool:
    if not f.guard.angry:return false
    for a in f.actors:
        if not a.caught:continue
        var gap=f.guard.p-a.p
        var weight=1.-smoothstep(.15,1.17,gap.length())
        if weight<=0.:continue
        # The existing tumble remains, with the two masks landing on
        # opposite sides. Keep that separation while the guard gets up.
        var age=f.tick-a.caught_at
        var reach=smoothstep(0.,11.,age)*(1.-smoothstep(34.,51.,age))
        var separation=Vector3(.89+.13*reach-gap.x,0.,-.37-.4*reach-gap.y)
        b.position+=separation.limit_length(1.15)*weight
        b.pivot.rotation.y+=.586*weight*reach
        return f.guard.stun>0
    return false

# Point a rigid sleeve down its own shoulder-to-glove axis. The length never
# changes. Anchors below are in the vehicle's existing local coordinates.
func _grip(body,j,point):
    var arm=body.arms[j]
    var grip=body.trunk.to_local(view.car.to_global(point))-arm.position
    arm.quaternion=Quaternion(Vector3(0,-.467,.019).normalized(),grip.normalized())

func _driver(f,body,riders):
    var c=f.car
    var speed=clampf(c.vel.length()/7.,0.,1.)
    var road=sin(c.dist*7.75)*speed
    var turn=clampf(c.dir.cross(c.vel)/6.,-1.,1.)
    var brake=clampf(-c.dir.dot(c.vel)/6.,0.,1.)
    var load=f.show.get("catch_tick",-1)
    var jolt=_beat(f.tick-load,0.,4.,5.,13.) if load>=0 else 0.
    var shoulder=signf(c.dir.x) if absf(c.dir.x)>.4 else -1.
    var room=shoulder if riders==1 else 0.
    var see=0.
    var glance=0.
    if f.items.loot.air>0:
        var delta=f.items.loot.p-c.p
        see=1.-smoothstep(1.85,4.8,delta.length())
        glance=clampf(-c.dir.cross(delta)/2.,-1.,1.)*see
    body.position=view.car.transform*Vector3(-.092*room,.38,.18)
    body.pivot.position=Vector3(0.,.398+.013*road,.0)
    body.pivot.rotation=Vector3(0,view.car.rotation.y,0)
    body.trunk.rotation=Vector3(.045+.155*speed+.16*brake-.22*jolt+.139*see,.06*turn,.1*room+.184*turn-.098*glance)
    body.mask.rotation=Vector3(-.265-.216*c.dir.y-.13*speed-.137*jolt-.311*see,.214*turn-.17*c.dir.x+.49*glance,.031*road-.1*turn+.156*glance)
    for j in 2:
        var s=j*2.-1.
        body.legs[j].rotation=Vector3(-1.047-.119*s+.101*brake,.15*s,.13*s)
        _grip(body,j,Vector3(.162*s,.936+.07*turn*s,.605))

func _passenger(f,body,seat):
    var c=f.car
    var side=signf(c.dir.x) if absf(c.dir.x)>.4 else -1.
    if seat%2==1:side=-side
    var speed=clampf(c.vel.length()/7.,0.,1.)
    var road=sin(c.dist*7.75-1.1)*speed
    var brake=clampf(-c.dir.dot(c.vel)/6.,0.,1.)
    var hang=.266+.126*speed+.065*road+(.152 if seat>=2 else 0.)
    var seat_z=[.123,-.818,.975][mini(2,seat/2)]
    body.position=view.car.transform*Vector3(.653*side,.4,seat_z)
    body.pivot.position=Vector3(0.,.516+.041*road,0.)
    body.pivot.rotation=Vector3(0,view.car.rotation.y+.52*side,0)
    body.trunk.rotation=Vector3(-.016-.11*speed+.238*brake,-.09*side,-hang*side)
    var check=_beat(fposmod(float(f.tick)+body.index*11.,166.),16.,29.,51.,69.)
    body.mask.rotation=Vector3(-.33-.19*c.dir.y+.065*road,-(.48+.413*check)*side-.12*c.dir.x,.18*side+.093*road)
    for j in 2:
        var s=j*2.-1.
        if s==side:
            body.legs[j].rotation=Vector3(-.36+.079*road,.31*s,.14*s)
            body.arms[j].rotation=Vector3(.131+.571*speed-.46*brake,0.,s*(.57+.54*speed))
        else:
            body.legs[j].rotation=Vector3(-.97,.14*s,.16*s)
            _grip(body,j,Vector3(.64*side,.851,seat_z+.405))