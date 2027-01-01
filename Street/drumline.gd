extends RefCounted
## A string keeps its bends around convex guides until the neighbouring
## chord clears their rims. Reversing a path unspools the same bends.
const STEPS=24
const DELTA=TAU/STEPS
static func pin(p,anchor):
    return {"p":p,"pin":anchor,"drum":-1,"sector":-1}
static func distance(points):
    var length=.0
    for j in range(1,points.size()):length+=points[j-1].p.distance_to(points[j].p)
    return length
static func trace(points,value):
    var u=0.
    for j in range(1,points.size()):
        var a=points[j-1].p
        var b=points[j].p
        var d=a.distance_to(b)
        if u+d>=value:return a.lerp(b,(value-u)/maxf(.001,d))
        u+=d
    return points[-1].p

static func _closest(a,b,p):
    var d=b-a
    return a+d*clampf(d.dot(p-a)/maxf(.00001,d.length_squared()),.0,1.)

static func _split(a,b,pillars,r):
    for i in pillars.size():
        var center=pillars[i]
        var d=_closest(a.p,b.p,center)-center
        if d.length_squared()>r*r:continue
        if a.drum==i and b.drum==i and mini(absi(a.sector-b.sector),STEPS-absi(a.sector-b.sector))<=1:continue
        if d.length_squared()<.0000001:d=(a.p-b.p).orthogonal()
        var sector=posmod(roundi(d.angle()/DELTA),STEPS)
        if (a.drum==i and a.sector==sector) or (b.drum==i and b.sector==sector):
            var other=b.p if a.drum==i and a.sector==sector else a.p
            sector=posmod(sector+(1 if d.cross(other-center)>0. else -1),STEPS)
        var q=center+Vector2.from_angle(DELTA*sector)*r*1.012
        if q.distance_squared_to(a.p)<.00001 or q.distance_squared_to(b.p)<.00001:continue
        return {"p":q,"pin":-3,"drum":i,"sector":sector}
    return null

static func tighten(points,pillars,r):
    var j=0
    var work=0
    while j<points.size()-1 and work<218:
        work+=1
        if points.size()>153:break
        var bend=_split(points[j],points[j+1],pillars,r)
        if bend:
            points.insert(j+1,bend)
            continue
        j+=1
    j=1
    while j<points.size()-1:
        var p=points[j]
        if p.pin!=-3:
            j+=1
            continue
        var a=points[j-1]
        var b=points[j+1]
        var drop=true
        for c in pillars:
            if _closest(a.p,b.p,c).distance_squared_to(c)<r*r-.00006 or Geometry2D.point_is_inside_triangle(c,a.p,p.p,b.p):
                drop=false
                break
        if drop:
            points.remove_at(j)
            j=maxi(1,j-1)
        else:j+=1
    return points
