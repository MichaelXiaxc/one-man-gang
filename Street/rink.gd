extends "res://rolling.gd"
## Felt carpet grips the puck. E digs a heel into the ice. Moving with
## the two-handed trophy clamped to one's skates costs most of the glide.
const ICE=Rect2(-8.58,-4.94,17.16,10.04)

func begin(s):
    super.begin(s)
    for a in s.actors:
        a.skate=Vector2.ZERO
        a.brake=false
        a.ice=false
        a.score=-99
        a.stumble=0.

func drag(_s,p):
    return 1.46 if ICE.has_point(p) else 78.2

func before(s,a,c):
    if not ICE.has_point(a.p):
        a.skate=Vector2.ZERO
        a.ice=false
        a.brake=false
        a.stumble=0.
        return false
    if not a.ice:
        a.ice=true
        a.skate=c.d*(5.6 if c.run else 3.65)
        s.event("glide",a.p,a.id)
    var held=a.hand=="loot"
    var speed=(8.2 if c.run else 5.85) if not held else (2.13 if c.run else 1.67)
    a.brake=c.hold and not held
    if a.brake:speed=1.51
    var friction=37. if c.d!=Vector2.ZERO else 5.74
    if held or a.brake:friction=64.
    var v=a.skate.move_toward(c.d*speed,friction*s.DT)
    var before=a.p
    a.p=s.slide(a.p,v*s.DT)
    # Smooth brass slides out of a moving skater's mitts. Still hands
    # can wait and aim indefinitely. The puck carries the shove forward.
    if held:
        var grip=a.stumble
        a.stumble=clampf(grip+a.p.distance_to(before)*.379-(.0102 if v.length()<.39 else 0.),0.,1.)
        if a.stumble>.52 and grip<=.52:s.event("glide",a.p,a.id)
        if a.stumble>=1. and not c.toss and not c.use and not c.ram:
            a.dir=v.normalized() if v.length()>.1 else a.dir
            s._release(a,true)
            s.items.loot.vel*=.695
            a.score=s.tick
            a.stumble=0.
            s.event("squash",a.p,a.id)
    else:a.stumble=0.
    var velocity=(a.p-before)/s.DT
    if v.length()>4. and velocity.length()<v.length()-.96:
        s.event("squash",a.p,a.id)
        a.score=s.tick
    a.skate=velocity
    a.motion=velocity
    a.pace=clampf(velocity.length()/6.3,0.,1.5)
    a.step+=velocity.length()*s.DT*.62
    if c.d.length_squared()>.01:a.dir=c.d.normalized()
    if velocity.length()>.1:a.rest=0
    if c.get("aim",Vector2.ZERO).length_squared()>.5:a.dir=c.aim.normalized()
    s._interact(a,c)
    if c.ram:s._shove(a)
    if a.hand!="":s.items[a.hand].p=a.p
    return true

func move(s,orders):
    super.move(s,orders)
    var o=s.items.loot
    if o.owner!=-1 or o.src==-1:return
    for a in s.actors:
        if a.hand!="" or a.escaped or a.caught or a.fallen or o.src==a.id and s.tick-s.show.shot<=15:continue
        if orders[a.id].hold and s.within(a.p,o.p,1.19):
            s._take(a,"loot")
            break

func badge(s):
    return s.show.save>=0 and (s.show.senders.size()>1 or s.show.banks>0)

func note(s):
    return "裁判查完录像，认定双方确实是同一支队伍。"
