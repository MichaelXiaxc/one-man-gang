extends "res://rules.gd"
## Materiel that stays on the table. A slap from the side transfers momentum
## along the contact normal. Lifting it and winding up changes the line.
func begin(s):
    s.show.merge({"strikes":0,"banks":0,"save":-1,"shot":-120,"wall":-120,
        "bounce":Vector2.ZERO,"trail":[],"sticks":[],"senders":[]})

func can_shove(s,a):
    var o=s.items.loot
    return o.owner<0 and o.air==0 and s.within(a.p,o.p,1.71)

static func heading(a,o):
    var dir=a.p.direction_to(o.p)
    if a.p.distance_to(o.p)<.24 or (a.aiming and a.dir.dot(dir)>-.06):
        return a.dir.normalized()
    # Eight detents, with a dead band in between for glancing shots.
    var axis=snappedf(dir.angle(),PI*.25)
    if absf(angle_difference(dir.angle(),axis))<.301:return Vector2.from_angle(axis)
    return dir

func shove(s,a):
    if a.hand=="loot":
        s._release(a,true)
        return true
    if not can_shove(s,a):return false
    var o=s.items.loot
    a.dir=heading(a,o)
    fire(s,a,a.dir)
    return true

func fire(s,a,d):
    var o=s.items.loot
    if not s.show.senders.has(a.id):s.show.senders.append(a.id)
    s.show.strikes+=1
    s.show.shot=s.tick
    o.src=a.id
    o.vel=d*15.9+a.motion*.14
    o.air=0
    o.height=0.
    o.hit=[]
    a.strike=14
    s.event("icehit",o.p,a.id)

func pickup(s,a,key):
    if key=="loot":
        var o=s.items.loot
        if o.src>=0 and o.src!=a.id and o.vel.length()>2.:
            s.show.save=a.id
            a.give=o.vel.limit_length(12.)*.0195
            s.passes+=1
            s.relay=true
            s.event("pass",a.p,a.id)
    return true

func thrown(s,a,key,_forced):
    if key=="loot" and s.items.loot.air>0:fire(s,a,a.dir)

func drag(_s,_p):return 1.62
func impact(_s,_o):pass

func bounce(s,o,d,ratio=.87):
    o.vel=o.vel.bounce(d)*ratio
    if o.vel.length_squared()>2.:
        s.show.wall=s.tick
        s.show.bounce=o.p
        s.show.banks+=1
        s.event("icehit",o.p,o.src)

func move(s,orders):
    var o=s.items.loot
    var tail=s.show.trail
    if tail.size()>0 and (o.owner!=-1 or o.vel.length_squared()<.02):
        tail.pop_front()
    if o.owner!=-1 or o.air>0:return
    if o.vel.length_squared()<.02:
        o.vel=Vector2.ZERO
        return
    tail.append(o.p)
    if tail.size()>11:tail.pop_front()
    for axis in [Vector2.RIGHT,Vector2.DOWN]:
        var d=axis*o.vel.dot(axis)*s.DT
        if d.length_squared()<=.00000001:continue
        if s.can_move(o.p+d,.286):o.p+=d
        else:bounce(s,o,axis)
    impact(s,o)
    for b in s.actors:
        if b.caught or b.escaped or b.fallen or b.hand!="" or o.owner!=-1:continue
        if o.src==b.id and s.tick-s.show.shot<15:continue
        var reach=orders[b.id].hold or b.ready>0
        if not s.within(b.p,o.p,1.155 if reach else .64):continue
        var n=b.p.direction_to(o.p)
        if reach or (o.src!=b.id and b.pace<.29 and n.dot(o.vel)<-1.):
            var v=o.vel
            s._take(b,"loot")
            if o.owner==b.id:
                b.give=v.limit_length(11.5)*.021
                break
        if n.dot(o.vel)<-.08 and not o.hit.has(b.id):
            o.hit.append(b.id)
            bounce(s,o,n,.674)
            s.event("squash",b.p,b.id)
            b.strike=10
    o.yaw+=o.vel.length()*s.DT*1.49
    o.vel=o.vel.move_toward(Vector2.ZERO,drag(s,o.p)*s.DT)
