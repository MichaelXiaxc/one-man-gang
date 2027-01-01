extends RefCounted
## Short contacts and follow-through layered over the normal gait.
## Only frame data is sampled, so a freeze-frame or rewind has the same pose.

static func hit(t:float,duration:float)->float:
    if t<0. or t>=duration:return 0.
    return sin(PI*sqrt(t/duration))*(1.-t/duration)

static func recoil(a,tick:int)->Vector2:
    return a.give*hit(tick-a.received,21.)*1.65

static func perform(body,a,tick:int,clock:float):
    if a.ride or a.caught or a.fallen>0 or a.vault>0 or a.brace or a.helping or a.holding>=0:return
    var sling=hit(tick-a.release,18.)
    var impact=hit(tick-a.received,19.)
    var reach=hit(tick-a.reach,22.) if a.hand=="" and a.ready>0 else 0.
    var anticipation=a.tension
    if a.aiming and a.hand!="":anticipation=maxf(.77+.047*sin(clock*12.),anticipation)
    if a.escaped:
        var t=smoothstep(0.,17.,tick-a.exit_tick)
        body.pivot.rotation.y=-PI*.5
        body.trunk.rotation.x+=.2+.59*t
        body.trunk.position.y-=.21*t
        body.mask.rotation.x+=.36*t
        for side in 2:
            body.legs[side].rotation.x+=.9*cos(t*8.+PI*side)
            body.arms[side].rotation.x-=1.1
        return
    if a.hand!="":
        body.trunk.position.y-=impact*.13
        body.mask.rotation.x-=impact*.42
        body.trunk.rotation.x-=impact*.55
    if a.ready>0 and a.hand=="":reach=maxf(reach,.23)
    if sling+impact+anticipation+reach<=0. and a.strike<=0:return
    var punch=sin(PI*a.strike/14.)
    body.pivot.position.y+=.11*sling-.12*anticipation-.087*punch
    body.trunk.rotation.x+=.56*sling-.4*anticipation+.35*punch+.25*reach
    body.trunk.rotation.y+=.31*anticipation-.22*sling
    body.mask.rotation.x+=.38*anticipation-.3*sling-.2*punch
    body.mask.rotation.z+=.11*anticipation
    for i in 2:
        var signum=float(i*2-1)
        var arm=body.arms[i]
        var leg=body.legs[i]
        var aim=-2.21 if i==1 else -1.09
        arm.rotation.x=lerpf(arm.rotation.x,aim,anticipation)
        arm.rotation.x=lerpf(arm.rotation.x,-1.84,maxf(reach,sling))
        arm.rotation.x-=.42*punch+.41*impact
        arm.rotation.z+=signum*(.38*reach+.16*impact+.38*anticipation)
        arm.position.z+=.12*punch+.24*sling-.13*anticipation
        leg.rotation.x+=signum*(.51*punch+.58*anticipation-.59*sling)
        leg.rotation.z+=signum*(.22*impact+.13*punch+.19*anticipation)

static func carry_shift(a,clock:float)->Vector3:
    var amount=a.tension
    if a.aiming:amount=maxf(.77+.047*sin(clock*12.),amount)
    if amount<=0:return Vector3.ZERO
    var side=Vector2(a.dir.y,-a.dir.x)
    var p=(side*.43-a.dir*.37)*amount
    return Vector3(p.x,amount*.57,p.y)
