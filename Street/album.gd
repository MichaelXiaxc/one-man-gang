extends "res://rules.gd"
## One bed, one brayer and a spring reel. Each strip of the block retains
## its own ink. When the roller touches paper, it presses instead of inking.
const WIDTH=6.77
const LIMIT=7.574
const BANK=2.688
const N=57
const TRAY=Vector2(-7.385,3.74)
const PRESS=0
const PEEL=1
const LOOSE=2
static func mid(x):return -.746-.153*x
static func rail(x,part):
    return Vector2(x,mid(x)+(-1. if part==0 else 1.)*BANK)
static func pivot(st,part):return rail(st.spindle if part==0 else st.paper,part)
func begin(s):
    var o=s.items.loot
    o.fixed=true
    o.hidden=true
    o.p=TRAY
    s._item("barrel","inkroller",Vector2(-LIMIT,mid(-LIMIT)))
    s.items.barrel.fixed=true
    s.items.barrel.height=.638
    var strips=PackedFloat32Array()
    strips.resize(N)
    s.show.merge({"colour":strips,"spindle":-LIMIT,"paper":-LIMIT,"offset":-.0,"spin_v":.0,
        "paper_v":0.,"print_roll":0.,"hands_pr":[-1,-1],"inking":0,"printing":0,"count":0,"bad":0,
        "dry":-75,"paste":-92,"last_bell":-193,"wet":0.,"feed":0.,"job":PRESS,"withdraw":-119,
        "lifted":-1,"print_at":Vector2.ZERO,"spring_at":-166,"spring_dir":1.,"blot":-81,"dry_count":0,
        "wind":0.,"caster":-1,"artist":-1,"roll_dist":.0,"paper_dist":.0,"spin_out":0,"drive_out":0,
        "sprint_print":0,"spray":-78,"wrap_at":-277,"returning":false,"together":0,"stamp":0,
        "opposed":0,"reached":-1,"rebound":0,"clap":-522,"blast":0.,"fade":.0,"stampers":[],"clamped":false,"clamp_at":-92})
    for a in s.actors:
        a.cloth=-1
        a.arm=0.
        a.grab=-1
        a.relief=.0
        a.travelled=.0
func floor_at(_s,p,r):
    return absf(p.y-mid(p.x))>2.034+r or absf(p.x)>7.821+r
func ready(s):return s.show.job==LOOSE
func handle(s,a):
    if a.hand!="" or s.show.job!=PRESS:return ""
    if a.cloth>=0:return "fringe"
    for part in 2:
        if not (s.show.clamped and part==1) and s.show.hands_pr[part]<0 and a.p.distance_to(pivot(s.show,part))<1.615:return "fringe"
    return ""
func use(s,a,c):
    if c.target!="fringe" or not c.use:return false
    if a.cloth>=0:return true
    var st=s.show
    for part in 2:
        if st.job!=PRESS or (part==1 and st.clamped) or st.hands_pr[part]>=0 or a.p.distance_to(pivot(st,part))>=1.691:continue
        a.cloth=s.tick
        a.grab=part
        a.relief=clampf(a.p.x-pivot(st,part).x,-.639,.639)
        st.hands_pr[part]=a.id
        s.event("spool",pivot(st,part),a.id)
        break
    return true
func _letgo(s,a):
    if a.cloth<0:return
    var st=s.show
    st.hands_pr[a.grab]=-1
    a.grab=-1
    a.cloth=-1
func before(s,a,c):
    if a.cloth<0:return false
    if not c.hold or a.escaped or a.fallen or c.ram or a.hand!="":
        _letgo(s,a)
        return false
    if absf(c.d.x)<.05 and absf(c.d.y)>.6:c.d.x=-signf(c.d.y)
    c.d=Vector2(signf(c.d.x),.0)
    return false
func speed(_s,a,v):
    if a.cloth<0:return v
    return v*(.823 if a.grab==0 else .91)
func can_shove(s,a):
    var st=s.show
    return st.job==PRESS and st.hands_pr[0]<0 and minf(rail(st.spindle,0).distance_to(a.p),rail(st.spindle,1).distance_to(a.p))<1.887
func shove(s,a):
    if not can_shove(s,a):return false
    var st=s.show
    var sign_dir=1. if a.p.x<st.spindle else -1.
    if absf(st.spindle)>WIDTH-.12:sign_dir=-signf(st.spindle)
    st.spin_v=sign_dir*8.535
    st.caster=a.id
    st.blast=sign_dir
    st.spray=s.tick
    s.event("bump",a.p,a.id)
    return true
func _man(s,part):
    var st=s.show
    var id=st.hands_pr[part]
    if id<0:return null
    var a=s.actors[id]
    if a.caught or a.escaped or a.fallen or a.hand!="" or a.cloth<0:
        _letgo(s,a)
        return null
    var pos=pivot(st,part)
    a.p.x=clampf(a.p.x,-LIMIT+a.relief,LIMIT+a.relief)
    a.p.y=move_toward(a.p.y,rail(a.p.x,part).y,.181)
    a.dir=Vector2.DOWN if part==0 else Vector2.UP
    a.arm=absf(a.p.x-pos.x)
    return a

func _coat(s,from,to):
    var st=s.show
    var dx=WIDTH*2./N
    var dry=false
    var sound=false
    for i in N:
        var x=-WIDTH+(i+.5)*dx
        if x<minf(from,to)-.214 or x>maxf(from,to)+.214:continue
        var color=st.colour[i]
        if color==2.:continue
        if x>st.paper+.101:
            if color!=0.:continue
            st.colour[i]=1.
            st.inking+=1
            if st.inking%6==0:st.paste=s.tick
            continue
        if color==1.:
            st.colour[i]=2.
            st.printing+=1
            if st.printing%5==0:sound=true
            st.print_at=Vector2(x,mid(x)+.381)
            if st.hands_pr[0]>=0 and (st.hands_pr[1]>=0 or st.clamped):st.together+=1
        elif absf(to-from)>.022:dry=true
    if sound:
        st.stamp=s.tick
        s.event("spool",st.print_at,st.caster)
    if dry:
        st.bad+=1
        if s.tick-st.dry>36:
            st.dry_count+=1
            st.blot=s.tick
            s.event("ratchet",Vector2(to,mid(to)),st.artist)
        st.dry=s.tick
    if st.printing>=N:
        st.job=PEEL
        st.withdraw=s.tick
        st.wrap_at=s.tick
        st.feed=st.paper
        st.spin_v=0.
        st.paper_v=0.
        s.event("power",Vector2(to,mid(to)),st.artist)
func move(s,_orders):
    var st=s.show
    if st.job==LOOSE:return
    if st.job==PEEL:
        _man(s,0)
        _man(s,1)
        var age=s.tick-st.withdraw
        var u=smoothstep(34.,80.,age)
        st.paper=lerpf(st.feed,-LIMIT,u)
        st.fade=u
        var o=s.items.loot
        o.hidden=u<.741
        o.p=Vector2(-WIDTH,mid(-WIDTH)).lerp(TRAY,smoothstep(.738,1.,u))
        o.height=.742+sin(PI*smoothstep(.738,1.,u))*.817-.742*smoothstep(.892,1.,u)
        if age>=80:
            for player in s.actors:_letgo(s,player)
            st.job=LOOSE
            o.fixed=false
            s.event("bell",TRAY)
        return
    var a=_man(s,0)
    var b=_man(s,1)
    var before_x=st.spindle
    var before_p=st.paper
    if a!=null:
        var goal=(a.p.x-a.relief-st.spindle)*21.64
        st.spin_v=move_toward(st.spin_v,clampf(goal,-6.527,6.527),s.DT*65.112)
        if absf(st.spin_v)>.25:st.caster=a.id
        st.spring_at=-141
    elif s.tick-st.spring_at<34:
        st.spin_v=0.
    elif s.tick-st.spring_at==34:
        st.spin_v=st.spring_dir*6.102
        st.rebound+=1
        s.event("spring",Vector2(st.spindle,mid(st.spindle)))
    else:st.spin_v=move_toward(st.spin_v,.0,s.DT*.851)
    if b!=null:
        var target=(b.p.x-b.relief-st.paper)*22.
        st.paper_v=move_toward(st.paper_v,clampf(target,-7.,7.),s.DT*74.254)
        if absf(st.paper_v)>.25:st.artist=b.id
    else:st.paper_v=move_toward(st.paper_v,-2.627 if st.paper>-LIMIT+.002 else .0,s.DT*17.641)
    if st.spin_v>0 and st.spindle+st.spin_v*s.DT>LIMIT and a==null and st.spin_v>2.39:
        st.spring_at=s.tick
        st.spring_dir=-1.
        st.spin_v=.0
        s.event("squash",Vector2(LIMIT,mid(LIMIT)))
    st.spindle=clampf(st.spindle+st.spin_v*s.DT,-LIMIT,LIMIT)
    st.paper=clampf(st.paper+st.paper_v*s.DT,-LIMIT,LIMIT)
    st.roll_dist+=absf(before_x-st.spindle)
    st.paper_dist+=absf(before_p-st.paper)
    st.print_roll+=st.spindle-before_x
    if st.clamped:
        st.paper=LIMIT
        st.paper_v=.0
        if st.artist==st.hands_pr[1] and b!=null and b.p.x<WIDTH-1.35:_letgo(s,b)
    elif st.inking==N and st.paper>=WIDTH+.263:
        st.reached=s.tick
        st.clamped=true
        st.clamp_at=s.tick
        st.paper=LIMIT
        s.event("ratchet",rail(LIMIT,1),st.artist)
    s.items.barrel.p=Vector2(st.spindle,mid(st.spindle))
    _coat(s,before_x,st.spindle)
func pickup(s,a,k):
    if k!="loot" or not ready(s):return false
    if s.show.lifted<0:s.show.lifted=a.id
    return true
func badge(s):
    var st=s.show
    return st.together>=43 and st.artist>=0 and st.caster>=0 and st.artist!=st.caster and st.dry_count==0
func note(s):
    if s.show.rebound:return "老师傅坚持说，那个回弹声也得算一笔工钱。"
    if s.show.dry_count:return "缺的那半只耳朵，后来补上了。"
    return "师傅数了三遍，九十九张年画，一张会跑的。"
