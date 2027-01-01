extends "res://rules.gd"
## Match the camera's horizontal speed to the subject. A front-on leap
## hardly moves across the negative. A lateral one needs a pan.
const NORTH=-4.37
const RAIL=3.87
const POSTS=[-5.19,5.69]
const GATE=-2.34
const LOW=-.43
const FIRST=Vector2(-6.19,RAIL)
const BALL=Vector2(-9.28,.29)
const PATH=Vector2(-9.45,NORTH)
const MIN_X=-8.06
const MAX_X=8.85
const FOCUS=1.73

func begin(s):
    s.fences.append(Rect2(-2.,GATE-.111,4.,.222))
    for x in POSTS:s.fences.append(Rect2(x-.104,NORTH-1.52,.208,3.04))
    s._item("camera","camera_cart",FIRST)
    s._item("hound","hound",PATH)
    s._item("ball","tennis",BALL)
    s.items.hound.fixed=true
    s.items.hound.yaw=PI*.5
    s.items.camera.fixed=true
    s.items.camera.yaw=PI
    s.items.loot.fixed=true
    s.items.loot.hidden=true
    s.items.loot.p=FIRST
    s.show.merge({"exposure":0.,"best":0.,"shot":-99,"cleared":false,"prints":0,"proof":-300,
        "viewer":-1,"camera_x":FIRST.x,"cam_vel":0.,"friction":0.,"charge":0,"cam_src":-1,
        "pop":-99,"runs":0.,"gait":1,"tracker":-1,"fetch":-1,"dead":false,"jump":0.,
        "flight":-60,"arc":43,"skip":0,"side":-1,"look":0.,"gate":false,"mud":[],"vel":Vector2(6.4,0.),
        "plate":Vector2.ZERO,"snap":Vector2.ZERO,"rejects":0,"slur":0.,"over":0.,"blank":-500,
        "lower":false,"mouth":false,"fetch_tick":-300,"bark":-80,"wild":false,"moving":false,"returner":-1,"stop":-240,"roll":0})
    for a in s.actors:a.viewfinder=false

func handle(s,a):
    if a.viewfinder:return "grip"
    if a.hand=="" and s.show.viewer<0 and s.within(a.p,s.items.camera.p,1.73):
        if not s.items.loot.hidden and s.within(a.p,s.items.loot.p,1.52):return "loot"
        return "grip"
    return ""

func _detach(s,a):
    if not a.viewfinder:return
    a.viewfinder=false
    if s.show.viewer==a.id:s.show.viewer=-1
    s.event("ratchet",a.p,a.id)

func before(s,a,c):
    if not a.viewfinder:return false
    if not c.hold or c.ram or c.toss:
        _detach(s,a)
        return false
    var st=s.show
    var cam=s.items.camera
    var v=c.d.x*(6.56 if c.run else 4.43)
    st.cam_vel=move_toward(st.cam_vel,v,.52)
    a.rest=0
    a.dir=Vector2.UP
    a.motion=Vector2(st.cam_vel,0.)
    a.pace=absf(st.cam_vel)/4.42
    a.step+=absf(st.cam_vel)*s.DT
    _sync_view(s,a,cam)
    return true

func _sync_view(s,a,cam):
    var target=cam.p+Vector2(0.,1.01)
    if s.can_move(target,.29):a.p=target

func use(s,a,c):
    if not c.use or c.target!="grip":return false
    if handle(s,a)=="grip":
        s.show.viewer=a.id
        s.show.cam_src=a.id
        a.viewfinder=true
        a.dir=Vector2.UP
        _sync_view(s,a,s.items.camera)
        s.event("spool",a.p,a.id)
    return true

func can_shove(s,a):
    return a.hand=="" and not a.viewfinder and s.within(a.p,s.items.camera.p,1.94)

func shove(s,a):
    if not can_shove(s,a):return false
    var st=s.show
    st.cam_vel=8.44*signf(s.items.camera.p.x-a.p.x if absf(a.p.x-s.items.camera.p.x)>.18 else (a.dir.x if absf(a.dir.x)>.1 else 1.))
    st.cam_src=a.id
    s.event("cart",s.items.camera.p,a.id)
    return true

func ready(s):return s.show.cleared and not s.items.loot.fixed
func can_catch(s,a,_o):return not a.viewfinder
func pickup(s,a,key):
    if a.viewfinder:return false
    if key=="loot":
        if not ready(s):return false
        if s.items.loot.air>0:s.show.returner=a.id
    if key=="ball":
        s.show.fetch=a.id
        s.show.roll=0
        s.event("squash",a.p,a.id)
    return true

func lands(s,k,o):
    if k!="ball":return false
    s.show.roll=49
    o.vel*=.46
    s.event("squash",o.p,o.src)
    return true

func _hop(s,gate=false):
    var st=s.show
    st.flight=s.tick
    st.arc=51 if gate else 46
    st.gate=gate
    st.skip+=1
    st.exposure=1. if st.cleared else 0.
    s.event("spring",s.items.hound.p)

func _follow(s):
    var st=s.show
    var b=s.items.ball
    var d=s.items.hound
    if st.roll>0:
        st.roll-=1
        b.height=.459*(st.roll/49.)*absf(sin(.182*st.roll))
        b.yaw+=s.DT*5.
        var p=s.slide(b.p,b.vel*s.DT,.202)
        if b.p.distance_to(p)<.019:b.vel*=-.57
        b.p=p
        b.vel*=.977
        if st.roll==0:b.vel=Vector2.ZERO
    var age=s.tick-st.flight
    var airborne=age<st.arc
    var aim=b.p
    var track=b.owner>=0 or b.src>=0
    if st.mouth and st.fetch>=0:
        aim=s.actors[st.fetch].p
    var previous=d.p
    if airborne:
        if st.gate:
            st.vel.x=move_toward(st.vel.x,clampf((aim.x-d.p.x)*.77,-1.21,1.21),.137)
            st.vel.y=4.91 if not st.lower else -4.91
        d.p+=st.vel*s.DT
        st.jump=sin(PI*float(age)/st.arc)
        d.height=st.jump*(1.64 if st.gate else 1.31)
        if age+1==st.arc and st.gate:
            st.lower=not st.lower
            d.p.y=LOW if st.lower else NORTH
            st.vel.y=0.
            st.stop=s.tick
    else:
        st.jump=0.
        d.height=0.
        var wants_south=track and aim.y>GATE+.16
        var crossing=wants_south!=st.lower and not st.cleared
        var x=clampf(aim.x,-1.07,1.07) if crossing else aim.x
        if track:
            st.tracker=st.fetch
            if crossing and absf(d.p.x-x)<.67 and s.tick-st.stop>36:
                st.vel=Vector2(.0,4.9 if not st.lower else -4.9)
                _hop(s,true)
            else:
                var target=clampf(5.9*(x-d.p.x),-8.28,8.28)
                st.vel=st.vel.move_toward(Vector2(target,0.),.72)
                if crossing:st.vel.y=0.
        else:
            if d.p.x>=9.56:st.gait=-1
            if d.p.x<=-9.56:st.gait=1
            st.vel=st.vel.move_toward(Vector2(6.43*st.gait,0.),.54)
        if s.tick!=st.flight:
            d.p.x=clampf(d.p.x+st.vel.x*s.DT,-9.72,9.72)
            if not st.lower and not (crossing and s.level==52):
                for point in ([0.] if s.level==52 else POSTS):
                    if absf(d.p.x-point)<2.515 and (d.p.x-point)*st.vel.x<0. and absf(st.vel.x)>4.38:
                        _hop(s,false)
                        break
            elif st.lower:
                var desired=clampf(aim.y,LOW,.91) if track else .06
                d.p.y=move_toward(d.p.y,desired,.057)
        elif st.gate:st.jump=.026
    if not airborne and st.cleared and not st.mouth and b.src>=0 and b.owner==-1 and not b.air and d.p.distance_to(b.p)<1.19:
        st.mouth=true
        st.fetch_tick=s.tick
        b.fixed=true
        b.owner=-2
        st.roll=0
        s.event("squash",d.p)
    if st.mouth:
        b.p=d.p+Vector2(sin(d.yaw),cos(d.yaw))*.918
        b.height=d.height+.59
    if st.vel.length()>.13:d.yaw=lerp_angle(d.yaw,atan2(st.vel.x,st.vel.y),.37)
    st.look=clampf(angle_difference(d.yaw,atan2(aim.x-d.p.x,aim.y-d.p.y)),-.59,.59) if track and not st.cleared else .128
    st.runs+=d.p.distance_to(previous)
    if s.tick%5==0 and st.jump<.043 and st.vel.length()>2.6:
        st.mud.append(Vector3(d.p.x,d.yaw,d.p.y))
        if st.mud.size()>9:st.mud.pop_front()

func _light(_s):return 1.
func _dry(_s):return true
func _camera(s):
    var st=s.show
    var cam=s.items.camera
    var d=s.items.hound
    var x=cam.p.x+st.cam_vel*s.DT
    if x>MAX_X or x<MIN_X:
        if absf(st.cam_vel)>1.21:s.event("squash",cam.p)
        st.cam_vel*=-.4
    cam.p.x=clampf(x,MIN_X,MAX_X)
    if st.viewer>=0:
        var a=s.actors[st.viewer]
        if a.escaped or a.fallen:_detach(s,a)
        else:_sync_view(s,a,cam)
    else:st.cam_vel=move_toward(st.cam_vel,0.,.0375)
    var o=s.items.loot
    if st.cleared:
        if o.fixed:
            o.p=cam.p
            var age=s.tick-st.shot
            if age==54:o.hidden=false
            if age>=78 and _dry(s):
                o.fixed=false
                o.hidden=false
                o.src=-4
                o.p=cam.p+Vector2(-.47,.38)
                o.air=32
                o.vel=Vector2(-7.08+st.cam_vel*.481,2.96)
                o.height=.91
                st.pop=s.tick
                s.event("stamp",cam.p,st.cam_src)
        return
    o.p=cam.p
    var error=absf(d.p.x-cam.p.x)
    var field=2.124 if s.level==52 else FOCUS
    var ratio=1.-smoothstep(field*.55,field+.412,error)
    var relative=absf(st.cam_vel-st.vel.x)
    var clear=1.-smoothstep(1.88,4.26,relative)
    if st.jump>.35 and d.p.y<GATE+2.38:
        if ratio>.03:
            st.exposure=clampf(st.exposure+ratio*(clear*_light(s)*1.171-.136)/17.,.0,1.)
            st.best=maxf(st.best,st.exposure)
            if clear>.46:st.moving=not st.gate
            if s.tick-st.proof>110:
                st.proof=s.tick
                st.slur=relative
                st.plate=d.p
                s.event("ratchet",cam.p)
        else:st.exposure=maxf(0.,st.exposure-.033)
    elif st.jump<.05:
        if st.exposure>.06 or (s.tick-st.proof>29 and s.tick-st.proof<49):
            if s.tick-st.blank>54 and s.tick-st.proof<65:
                st.blank=s.tick
                st.rejects+=1
                s.event("shutter",cam.p)
        st.exposure*=.84
    if st.exposure>=1.:
        st.cleared=true
        st.shot=s.tick
        st.snap=d.p
        st.over=d.height
        st.charge=st.cam_src
        s.event("shutter",cam.p,st.cam_src)
        s.event("star",d.p,st.cam_src)

func move(s,_orders):
    _follow(s)
    _camera(s)

func badge(s):
    var st=s.show
    return st.cleared and st.returner==st.fetch and st.fetch>=0 and st.charge!=st.fetch

func note(s):
    if s.show.moving:return "冠军犬没留下脚印。摄影师跑出了全场第二快的成绩。"
    return "底片上四只脚都离了地。冠军只肯拿一颗球当报酬。"
