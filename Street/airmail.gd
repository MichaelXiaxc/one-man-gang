extends RefCounted
## Both the flight tag and loose parcels follow the slats of an oval carousel.
## The nearest point on the spine is also the axis of each rounded end.
const LEFT=-3.8
const RIGHT=4.9
const SPAN=RIGHT-LEFT
const Z=-3.82
const R=2.19
const LAP=SPAN*2.+TAU*R
const STEP=LAP/434.
const ENTRY=-1.04

static func point(d):
    d=fposmod(d,LAP)
    if d<SPAN:return Vector2(RIGHT-d,Z+R)
    d-=SPAN
    if d<PI*R:return Vector2(LEFT,Z)+Vector2.DOWN.rotated(d/R)*R
    d-=PI*R
    if d<SPAN:return Vector2(LEFT+d,Z-R)
    return Vector2(RIGHT,Z)+Vector2.UP.rotated((d-SPAN)/R)*R

static func normal(p):
    return p-Vector2(clampf(p.x,LEFT,RIGHT),Z)

static func roll(p):
    var offset=normal(p)
    if absf(offset.length()-R)>.803:return Vector2.ZERO
    return offset.orthogonal().normalized()*-STEP

static func shoe(s,a):
    var v=roll(a.p)
    v*=1.-smoothstep(.27,.415,absf(normal(a.p).length()-R))
    if v!=Vector2.ZERO:
        a.p=s.slide(a.p,v*.678)
        a.motion=v*(60.*.678)

static func rotate(s):
    var o=s.items.loot
    if o.owner!=-1 or o.air>0:return
    if o.src==-1:
        o.p=point(ENTRY+(s.tick+1)*STEP)
        o.yaw=-normal(o.p).angle()+PI*.5
        o.height=.12
        return
    # A second shipment can be mailed by setting the box back onto the belt.
    var delta=roll(o.p)
    if delta==Vector2.ZERO:
        o.height=0.
        return
    var n=normal(o.p)
    var aim=normal(o.p+delta)
    var drift=aim.normalized()*(R-aim.length())*.15
    o.p=s.slide(o.p,delta+drift,.214)
    o.yaw-=n.angle_to(aim)
    o.height=.117
