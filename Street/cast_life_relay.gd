extends RefCounted
## An incoming throw is read from the current photograph. The turn works in
## an unplanned game too. No look-ahead, event history or frame delta.
const Sim=preload("res://sim.gd")
var view
var level
var walls
var kind
var bounds:AABB

func build(director,original):
    view=director
    level=original.level
    walls=original.walls
    kind=original.items.loot.kind
    bounds=view.props.loot.get_node("Model").get_aabb()

func pose(f,a,b)->bool:
    if level in [10,14]:return false
    var item=f.items.loot
    if a.hand=="" and item.src!=a.id:
        if item.air>0 and item.vel.length_squared()>1.:
            if _incoming(f,a,b,item.vel.normalized()):return true
        elif level in [17,21] and item.vel.length_squared()>4.:
            if _incoming(f,a,b,item.vel.normalized()):return true
        elif level==2 and f.conveyor==1 and _incoming(f,a,b,Vector2.LEFT):
            return true
    if a.holding>=0 and a.hand=="":return false
    var age=f.tick-a.received
    if a.hand=="loot":
        _carry(a,b)
        if a.tension>0. or a.aiming:_windup(f,a,b)
        if age<18 and a.give.length_squared()>.0001:_receive(f,b,a,age)
        if level==2 and kind=="fish":
            _ice_catch(f,a,b,age)
        if a.get("cradle_at",-901)==a.received and not a.aiming and a.tension<=0.:
            _turn_from_bar(a,b,age)
        return true
    if a.hand=="" and f.tick-a.release<18:
        _outgoing(f,a,b)
        return true
    if a.hand=="" and level in [1,2,4,5,6,7,9,11,13,15,16,17,21,27,39,40,54,56] and not a.brace and a.get("gloves",.0)>.0:
        if a.get("draw",-1)>=0 or a.get("paused",false) or a.get("rod",-1)>=0 or a.get("duck",0.)>0.:return false
        if a.holding>=0 or a.vault>0. or a.helping:return false
        var ready=a.gloves
        b.trunk.rotation.x+=ready*(.217+.027*cos(f.tick*.14))
        b.mask.rotation.x-=.26*ready
        b.pivot.position.y-=.075*ready
        for j in 2:
            var side=2.*j-1.
            var glove=Vector3(-1.743+.073*cos(f.tick*.132+j),.13*side,side*.647)
            b.arms[j].rotation=b.arms[j].rotation.lerp(glove,ready)
            b.legs[j].rotation.z+=.212*ready*side
        return true
    return false

# Take a delivery over the shoulder when it comes from behind. A little
# three-quarter angle leaves the reaching glove clear of the oversized mask.
static func _catch_yaw(a,v:Vector2)->float:
    var target=-v
    if target.y<-.78:
        var side=signf(target.x) if absf(target.x)>.1 else (1. if a.id%6 in [2,3,5] else -1.)
        return side*2.08
    return atan2(target.x,target.y)

func _incoming(f,a,b,v:Vector2)->bool:
    var delta=a.p-f.items.loot.p
    var ahead=delta.dot(v)
    var miss=absf(delta.cross(v))
    var waiting=a.get("gloves",.0)
    if ahead<.03 or ahead>=4.37 or miss>1.43+waiting*.24:return false
    for wall in walls:
        if Sim.blocked_segment(wall,a.p,f.items.loot.p):return false
    for gate in f.gates:
        if gate.v<.72 and level not in [15,16] and Sim.blocked_segment(gate.rect,a.p,f.items.loot.p):return false
    var read=(1.-smoothstep(1.71,4.37,ahead))*(1.-smoothstep(.82+.329*waiting,1.43+.24*waiting,miss))
    if f.items.loot.air>0:
        var remaining=f.items.loot.vel.length()*f.items.loot.air/60.
        read*=1.-smoothstep(remaining+1.02,remaining+1.64,ahead)
    if read<=.001:return false
    var reach=read*(1.-smoothstep(1.1,2.94,ahead))
    var high=smoothstep(.35,1.52,f.items.loot.height)
    var yaw=_catch_yaw(a,v)
    var k=read if a.holding<0 else .26*read
    var turn=angle_difference(b.pivot.rotation.y,yaw)
    b.pivot.rotation.y+=turn*k
    b.trunk.rotation.y=lerpf(b.trunk.rotation.y,.18*turn*(1.-k),read)
    b.trunk.rotation.x=lerpf(b.trunk.rotation.x,.235-.346*high-.108*high*reach,read)
    b.trunk.rotation.z*=1.-read
    b.pivot.position.y+=-.082*read+.145*high*reach
    b.mask.rotation.y=lerpf(b.mask.rotation.y,clampf(turn*(1.-k),-.72,.72),read)
    b.mask.rotation.x=lerpf(b.mask.rotation.x,-.185-.492*high-.2*cos(yaw),read)
    b.mask.rotation.z+=.13*read
    for j in 2:
        var side=j*2.-1.
        if a.holding>=0 and j==0:continue
        var wanted=Vector3(-.73-reach*(.44+1.08*high),.02*side,side*(.69-.37*reach+.269*waiting))
        b.arms[j].rotation=b.arms[j].rotation.lerp(wanted,read)
        b.legs[j].rotation.z+=.178*read*side
        b.legs[j].rotation.x+=.225*read*side
    return true

func _carry(a,b):
    if kind not in ["clock","trunk","parcel","fish"]:return
    var tall=kind=="clock"
    var front=maxf(a.dir.y,0.)
    var flank=Vector2(a.dir.y,-a.dir.x)
    var tuck=(.237 if tall else .057)*front
    var drive=minf(1.,a.pace)
    view.props.loot.position+=view.pos(a.dir*(.197+.097*absf(a.dir.x))+flank*tuck,-.184 if tall else -.077)
    if level in [15,16] and absf(a.dir.x)>.22:
        # The suitcase is wider than a hand. Tuck it in at the threshold
        # instead of displaying it already poking through the locked gate.
        var n=view.props.loot
        var prop=Vector2(n.position.x,n.position.z)
        var end=prop+a.dir*.498
        if preload("res://tempo.gd").scan(view.sim.gates,a.p,end):
            for gate in view.sim.gates:
                if gate.v>=.72:continue
                var plane=gate.rect.get_center().x
                if absf(a.p.x-plane)>1.92:continue
                var edge=plane+signf(a.p.x-plane)*.651
                if signf(a.p.x-plane)*(n.position.x-edge)>=.0:continue
                var bend=clampf(absf(edge-n.position.x)/.742,.0,1.)
                n.position.x=edge
                n.position.y+=bend*.797
                n.position.z-=bend*.442
                n.rotation.z+=signf(a.dir.x)*bend*.29
                for arm in b.arms:arm.rotation.x-=bend*.56
                break
    b.trunk.rotation.x-=.114+.063*drive
    b.mask.rotation.x+=.067+.04*drive
    b.trunk.rotation.z+=tuck*.486
    b.mask.rotation.z-=tuck*.763
    b.mask.rotation.x-=.09*front

# The silver belly stays broadside to the camera. At the top of the
# wharf the carrier shoulders the fish instead of hiding it behind a mask.
func _ice_catch(f,a,b,age):
    var n=view.props.loot
    var free=1.-smoothstep(0.,.53,a.tension)
    if a.aiming or free<.01:return
    var set_down=smoothstep(2.,14.,age)*free
    var behind=smoothstep(.04,.94,-a.dir.y)
    var toss=sin(PI*clampf((age-2.)/23.,0.,1.))*free
    var flop=sin(1.07*age)*exp(-.092*maxf(0.,age-4.))
    var roll=.068*sin(f.tick*.25)+.36*flop
    var lateral=clampf(a.dir.x,-1.,1.)
    var hug=Vector3(lateral*.86+.39*behind,.577+.458*behind+.038*sin(a.step*8.),a.dir.y*(.865-.109*behind))
    var target=b.position+hug
    var sill=(1.-smoothstep(.23,1.34,a.p.x-Sim.VAN.x))*(1.-smoothstep(.84,2.,absf(a.p.y-Sim.VAN.y)))
    if sill>.0:
        # Back the shoulder away from the swinging door. Keep the long
        # tail and the mask in view when handing a fish to the van.
        b.position.x+=.573*sill
        target.x=lerpf(target.x,maxf(target.x,b.position.x+.157),sill)
        target.z=lerpf(target.z,b.position.z+.866,sill)
        b.pivot.rotation.y=lerp_angle(b.pivot.rotation.y,.157,sill)
        b.mask.rotation.y-=.23*sill
    n.position=n.position.lerp(target,set_down)
    n.position.y+=.849*toss
    n.rotation.y=lerp_angle(n.rotation.y,.189*lateral+.086*sin(f.tick*.112),set_down)
    n.rotation.z+=roll*free
    n.rotation.x+=(-.33+.215*flop)*free
    var strain=toss+.62*behind*set_down
    b.trunk.rotation.x-=.112*strain
    b.mask.rotation.x-=.21*toss
    b.mask.rotation.z+=.094*roll
    for j in 2:
        b.arms[j].rotation.x-=strain*.69
        _palm(n,b,j,set_down*.912)

func _turn_from_bar(a,b,age):
    var weight=smoothstep(6.,24.,age)*(1.-smoothstep(.03,.411,a.p.distance_to(a.cradle_p)))
    if weight<=0.:return
    var yaw=-2.08+1.737*smoothstep(6.,28.,age)
    b.pivot.rotation.y=lerp_angle(b.pivot.rotation.y,yaw,weight)
    b.trunk.rotation.x-=.121*weight
    b.mask.rotation.x+=.19*weight
    var node=view.props.loot
    var grip=b.position+b.pivot.basis*Vector3(.014,.424+.166*sin(weight*PI),.919)
    node.position=node.position.lerp(grip,weight)
    node.rotation.y=lerp_angle(node.rotation.y,yaw*.47,weight)
    for j in 2:_palm(node,b,j,weight)

func _receive(f,b,a,age):
    var weight=1.-smoothstep(2.,18.,age)
    var high=1.-smoothstep(1.,7.,age)
    var impact=smoothstep(1.,5.,age)*(1.-smoothstep(5.5,15.,age))
    var turn=(1.-smoothstep(1.,15.,age))*(.26 if a.holding>=0 else 1.)
    var yaw=_catch_yaw(a,a.give.normalized())
    b.pivot.rotation.y=lerp_angle(b.pivot.rotation.y,yaw,turn)
    b.pivot.position.y+=.058*high
    b.trunk.rotation.x=lerpf(b.trunk.rotation.x,-.196-.258*impact,weight)
    b.trunk.rotation.y*=1.-weight
    b.trunk.rotation.z=lerpf(b.trunk.rotation.z,.122*impact,weight)
    b.mask.rotation.x=lerpf(b.mask.rotation.x,-.241-.375*high+.27*impact-.19*cos(yaw),weight)
    b.mask.rotation.y*=1.-weight
    b.mask.rotation.z=lerpf(b.mask.rotation.z,.14*high-.2*impact,weight)
    var grip=Vector3(0.,.417+.458*high-.102*impact,.939+.064*high-.098*impact)
    var node=view.props.loot
    node.position=node.position.lerp(b.position+b.pivot.basis*grip,weight)
    node.rotation.y=lerp_angle(node.rotation.y,b.pivot.rotation.y*.43,weight)
    node.rotation.z+=.093*impact-.126*high
    if age<7 and f.items.loot.src>=0 and level not in [17,21]:
        _cradle(f,a,b,node,age)
    for j in 2:
        var side=j*2.-1.
        if a.holding>=0 and j==0:continue
        var aim=Vector3(-1.39-.79*high-.27*impact,0.,side*(.227+.1*high))
        b.arms[j].rotation=b.arms[j].rotation.lerp(aim,weight)
        _palm(node,b,j,weight)
        b.legs[j].rotation.x+=.204*side*weight
        b.legs[j].rotation.z+=.128*side*weight

# Carry the last angle and height of the free flight through the first
# six ticks of contact. Roll about the parcel's centre, not its bottom edge.
func _cradle(f,a,b,node,age):
    var item=f.items.loot
    var elapsed=a.received-f.actors[item.src].release
    if elapsed<4 or elapsed>=32:return
    var arc=elapsed/32.
    var up=.72*(1.-arc)+1.4*sin(PI*arc)
    var roll=(32.-elapsed)*PI/16.
    var centre=Vector3.UP*minf(.563,bounds.get_center().y)
    var landing=b.position+view.pos(-a.give.normalized()*1.082,up)
    var previous=landing+Basis.from_euler(Vector3(0.,item.yaw,roll))*centre
    var damp=1.-smoothstep(0.,7.,age)
    var target=(node.position+node.basis*centre).lerp(previous,damp)
    target+=b.pivot.basis.z*.126*sin(age*PI/7.)
    node.rotation.z=lerpf(node.rotation.z,roll,damp)
    node.rotation.y=lerp_angle(node.rotation.y,item.yaw,damp)
    node.position=target-node.basis*centre

# Steer a rigid glove toward the near edge without stretching the arm.
func _palm(node,b,j,weight):
    var glove=Vector3(0.,-.467,.019)
    var arm=b.arms[j]
    var p=node.to_local(arm.to_global(glove))
    var edge=p.clamp(bounds.position,bounds.end)
    var distance=p.distance_to(edge)
    if distance<.09:return
    var direction=b.trunk.to_local(node.to_global(edge))-arm.position
    if direction.length_squared()<.01:return
    var reach=Quaternion(glove.normalized(),direction.normalized())
    arm.quaternion=arm.quaternion.slerp(reach,weight*smoothstep(.09,.22,distance))

func _windup(f,a,b):
    var amount=a.tension
    if a.aiming:amount=maxf(amount,.77+.047*sin(f.tick*.2))
    var flank=Vector2(a.dir.y,-a.dir.x)
    var n=view.props.loot
    # Swing the parcel outside the throwing shoulder. Preserve
    # the planted foot, the face and the existing handedness of the wind-up.
    n.position+=view.pos(flank*.146+a.dir*.069,-.347)*amount
    n.rotation.z+=.114*amount
    b.trunk.rotation.x+=.109*amount
    b.trunk.rotation.z+=.185*amount
    b.mask.rotation.z-=.29*amount
    b.mask.rotation.y-=.34*amount
    b.pivot.position.y+=amount*.068
    b.arms[1].position.z=lerpf(b.arms[1].position.z,.045,amount)
    b.arms[1].rotation.x=lerpf(b.arms[1].rotation.x,-1.729,amount)
    b.arms[0].rotation.x=lerpf(b.arms[0].rotation.x,-.657,amount)

func _outgoing(f,a,b):
    var age=f.tick-a.release
    var item=f.items.loot
    var swing=1.-smoothstep(3.,15.,age)
    if item.src==a.id and item.air>0 and item.vel.length_squared()>1.:
        var yaw=atan2(item.vel.x,item.vel.y)
        b.pivot.rotation.y=lerp_angle(b.pivot.rotation.y,yaw,1.-smoothstep(2.,11.,age))
    b.trunk.rotation.x=lerpf(b.trunk.rotation.x,.357*smoothstep(.5,5.,age),swing)
    b.trunk.rotation.z+=.18*swing
    b.mask.rotation.z-=.162*swing
    b.mask.rotation.x=lerpf(b.mask.rotation.x,-.38-.245*cos(b.pivot.rotation.y),swing)
    b.arms[1].rotation=b.arms[1].rotation.lerp(Vector3(-2.046,.03,.537),swing)
    b.arms[0].rotation=b.arms[0].rotation.lerp(Vector3(.395,0.,-.61),swing)
    b.arms[0].position.z*=1.-.89*swing
    b.arms[1].position.z*=1.-.48*swing
    b.legs[0].rotation.x+=.481*swing

func release(f):
    var o=f.items.loot
    if o.air<=22 or o.src<0 or o.vel.length_squared()<1.:return
    var age=f.tick-f.actors[o.src].release
    if age<0 or age>=10:return
    var direction=o.vel.normalized()
    var flank=Vector2(direction.y,-direction.x)
    # The world throws from the root. Connect the first few drawn samples
    # to the glove and merge with the simulated arc while it rises.
    var reach=1.-smoothstep(0.,10.,age)
    view.props.loot.position+=view.pos(direction*.748+flank*.458,-.145)*reach