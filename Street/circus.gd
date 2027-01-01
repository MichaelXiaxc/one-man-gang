extends "res://rules.gd"
## A sprung board, a portable counterweight and a one-way hanging net.
## A partner on the other end takes off when the plank hits the sawdust.
const AXLE=Vector2(-.15,1.47)
const WIDTH=2.75
const FLIGHT=52

static func pad(p):
    var q=p-AXLE
    if absf(q.x)>.71 and absf(q.x)<WIDTH+.061 and absf(q.y)<.853:return int(signf(q.x))
    return 0

func begin(s):
    s._item("weight","bellweight",Vector2(-4.57,3.62))
    s.show.merge({"last_end":0,"plunge":-99,"angle":-.042,"seesaw":0.,"jumper":-1,
        "spring":-1,"load":false,"across":false,"balls":[-119,-122],"punch":0.,"tossed":0})
    for a in s.actors:
        a.plank=0
        a.flying=false
        a.hop=-99
        a.lean=0.

func before(s,a,c):
    if not a.flying:return false
    var age=s.tick-a.launch
    a.vault=clampf(float(age)/FLIGHT,.001,1.)
    a.lean=clampf(a.lean+c.d.x*.117,-3.72,3.72)
    a.land.x=clampf(a.start.x+a.lean,-3.574,5.64)
    a.p=a.start.lerp(a.land,smoothstep(0.,1.,a.vault))
    if c.d.x!=0.:a.dir=c.d
    if a.hand!="":s.items[a.hand].p=a.p
    if age>=FLIGHT:
        a.p=a.land
        a.flying=false
        a.vault=0.
        a.hop=s.tick
        a.plank=0
        s.event("squash",a.p,a.id)
        s.show.across=true
    return true

func can_shove(s,a):return pad(a.p)!=0

func shove(s,a):
    var side=pad(a.p)
    if side==0:return false
    _pounce(s,side,a.id,false)
    return true

func thrown(s,a,key,_forced):
    var o=s.items[key]
    if key=="weight" and o.air>0:
        s.show.tossed+=1
        o.vel=a.dir*8.92+a.motion*.209

func lands(s,key,o):
    if pad(o.p)==0:return false
    _pounce(s,pad(o.p),o.src,key=="weight")
    return false

func _pounce(s,side,who,iron):
    if s.tick-s.show.plunge<(15 if side==s.show.last_end else 3):return
    var st=s.show
    st.plunge=s.tick
    st.last_end=side
    st.punch=1.
    st.seesaw=-side*.136
    st.balls[1 if side<0 else 0]=s.tick
    s.event("seesaw",AXLE+Vector2(side*1.95,0.),who)
    var launched=false
    for b in s.actors:
        if b.vault>0 or b.fallen or b.escaped or b.caught or pad(b.p)!=-side:continue
        b.flying=true
        b.launch=s.tick
        b.dir=Vector2.UP
        b.start=b.p
        b.vault=.001
        b.land=Vector2(b.p.x,-3.729)
        b.lean=0.
        b.dash=false
        b.plank=0
        st.jumper=b.id
        st.spring=who
        st.load=iron
        s.event("boost",b.p,b.id)
        launched=true
    for k in ["weight","loot"]:
        var o=s.items[k]
        if o.owner!=-1 or o.air or pad(o.p)!=-side:continue
        o.vel=Vector2(0,-10.)
        o.air=32
        o.src=who
        o.height=.72
        s.event("throw",o.p,who,k)
        launched=true
    if launched:s.event("spring",AXLE,who)

func move(s,orders):
    var st=s.show
    var torque=0.
    for a in s.actors:
        if a.vault>0. or a.escaped or a.fallen or a.caught:continue
        var side=pad(a.p)
        if side!=0:
            if side!=a.plank and a.motion.length()>5.32 and orders[a.id].run:
                a.hop=s.tick
                _pounce(s,side,a.id,false)
            torque+=(a.p.x-AXLE.x)*1.2
        a.plank=side
    for o in [s.items.weight,s.items.loot]:
        if pad(o.p)!=0 and o.owner==-1 and not o.air:torque+=(o.p.x-AXLE.x)*1.3
    var target=clampf(-.107*torque,-.186,.186)
    st.seesaw=st.seesaw*.71+(target-st.angle)*.164
    st.angle=clampf(st.angle+st.seesaw,-.238,.238)
    st.punch=maxf(0.,st.punch-.049)

func badge(s):return s.show.across and (s.passes>0 or s.show.load)
func note(s):
    if s.show.load:return "马戏团要求补办一张入场券。被点名的是一枚秤砣。"
    return "空中飞人临时加演。谢幕后，道具师发现少了一顶王冠。"
