extends "res://rules.gd"
## Everything rolls down the same heightfield, including the rain.
## Pulling a corner bends the fabric. A fallen umbrella springs open.
const START=Vector2(7.465,-2.754)
const CANVAS=Rect2(-3.375,-4.841,6.75,4.142)
const BAR=Vector2(1.146,-.527)
const COUNTER=Rect2(-7.74,-4.848,16.126,3.783)
const RED=Vector2(-2.448,3.268)
const OUT= -.686
const DOWN=24.85
const SPRING=1.402
const BASE=1.745
const CADDY=0
const RUN=1
const POP=2
const STREET=3
const RESET=4
const PUSH=Vector2(7.47,-1.12)
const CATCH=1.07

static func sheet(st,p):
    var arc=clampf(1.-pow(p.x/3.44,2),0.,1.)
    var y=clampf((p.y+4.841)/4.142,0.,1.)
    var focus=exp(-.0756*pow(p.x-st.tip.x,2))*(1.-smoothstep(2.11,3.375,absf(p.x)))
    return BASE+.084*p.x+.101*(.5-y)-st.bend*focus*y*1.233-.203*arc*y*(1.-y)

static func gravity(st,p):
    const EPS=.048
    var rx=Vector2(EPS,0.)
    var ry=Vector2(0.,EPS)
    var v=Vector2(sheet(st,p-rx)-sheet(st,p+rx),sheet(st,p-ry)-sheet(st,p+ry))*(25.796/(2.*EPS))
    return v.limit_length(14.889)
static func prop(st):return BAR.lerp(st.tip,minf(1.,st.bend*1.674))
func begin(s):
    s.fences.append(COUNTER)
    s._item("umbrella","rainbrolly",RED)
    var o=s.items.loot
    o.fixed=true
    o.p=START
    o.height=sheet({"bend":.0,"tip":BAR},o.p)+.059
    o.hidden=false
    var st=s.show
    st.merge({"stage":CADDY,"kick":-88,"starter":-1,"bend":0.,"pull":-1,"fingers":[],"driver":-1,
        "tip":BAR,"edge":BAR,"into":Vector2.ZERO,"span":0,"release":-95,"angle":.0,
        "weight":.0,"start":-68,"fall":-71,"stretch":.0,"travel":.0,"path":[],
        "open":false,"opened":-70,"soak":-190,"splat":Vector2.ZERO,"slinger":-1,"bump":-93,
        "pops":0,"hard":0,"shattered":-190,"shards":0,"spot":Vector2.ZERO,"reset":-82,
        "vz":.0,"turns":Vector3.ZERO,"catcher":-1,"spring":Vector2.ZERO,"hit":-80,"cheek":0,
        "hero":-1,"rescued":false,"beads":[],"spills":[],"bounce":Vector2.ZERO,"swing":.0})
    for j in 10:
        var p=Vector2(3.072-fmod(j*1.882,5.663),-4.57+fmod(j*1.316,3.7))
        st.beads.append({"p":p,"v":Vector2(-1.34,.164),"h":sheet(st,p),"seed":j*39})
    for a in s.actors:a.cloth=-1
func ready(s):return s.show.stage==STREET

func handle(s,a):
    var st=s.show
    if a.hand!="" or s.at_van(a):return ""
    if st.stage==STREET and s.items.loot.owner==-1 and s.within(a.p,s.items.loot.p,1.486):return "loot"
    var m=s.items.umbrella
    if m.owner==-1 and not m.air and s.within(a.p,m.p,1.34):return "umbrella"
    if st.pull==a.id or st.pull==-1 and a.p.distance_to(prop(st))<1.376:return "fringe"
    return ""

func use(s,a,c):
    if not c.use or c.target!="fringe":return false
    if handle(s,a)=="fringe":
        a.cloth=s.tick
        s.show.pull=a.id
        if not s.show.fingers.has(a.id):s.show.fingers.append(a.id)
        s.event("spool",a.p,a.id)
    return true

func before(s,a,c):
    if s.show.pull==a.id and (not c.hold or c.ram or a.caught or a.fallen or a.escaped):
        _release(s,a)
    return false
func _release(s,a):
    var st=s.show
    st.release=s.tick
    st.pull=-1
    st.swing=st.bend
    a.cloth=-1
    s.event("spool",a.p,a.id)
func speed(s,a,v):
    if s.show.pull==a.id:return v*.705
    return v

func can_shove(s,a):
    return s.show.stage==CADDY and a.p.distance_to(PUSH)<1.549 and a.hand==""
func shove(s,a):
    if not can_shove(s,a):return false
    _start(s,a.id)
    a.dir=a.p.direction_to(PUSH)
    return true
func _start(s,id):
    var st=s.show
    var o=s.items.loot
    if st.stage!=CADDY:return
    st.stage=RUN
    st.kick=s.tick
    st.starter=id
    o.vel=Vector2(-10.694,.316)
    s.event("bell",PUSH,id)
    s.event("spring",START,id)

func can_catch(s,a,_o):return a.id!=s.show.pull

func pickup(s,a,k):
    var st=s.show
    if k=="umbrella":
        st.open=false
        if st.pull==a.id:_release(s,a)
    if k=="loot":
        if st.stage!=STREET:return false
        if s.items.loot.air:st.catcher=a.id
    return true

func thrown(s,a,k,_forced):
    if k=="umbrella":
        s.show.slinger=a.id
        if s.items.umbrella.air==0:_open(s,s.items.umbrella)
func _open(s,b):
    var st=s.show
    if COUNTER.grow(.143).has_point(b.p):b.p.y=-.318
    st.open=true
    st.opened=s.tick
    b.height=.0
    b.vel=Vector2.ZERO
    s.event("spool",b.p)

func lands(s,k,o):
    if k=="umbrella":
        if o.p.distance_to(PUSH)<1.435:_start(s,o.src)
        _open(s,o)
        return true
    if k=="loot":
        var st=s.show
        if st.open and o.p.distance_to(s.items.umbrella.p)<SPRING and s.tick-st.bump>21:
            _bounce(s,o)
            return true
        if o.vel.length()>4.425:
            _crash(s,o)
            return true
    return false
func _crash(s,o):
    var st=s.show
    st.stage=RESET
    st.spot=o.p
    st.shattered=s.tick
    st.shards+=1
    st.reset=s.tick+91
    s.damage+=670
    o.fixed=true
    o.hidden=true
    o.vel=Vector2.ZERO
    o.air=0
    s.event("shatter",o.p)

func _canopy(s):
    var st=s.show
    var prior=st.tip
    var bend=.0
    if st.pull>=0:
        var a=s.actors[st.pull]
        if a.p.distance_to(BAR)>4.85 or a.hand!="" or a.escaped or a.caught or a.fallen:_release(s,a)
        else:
            var dest=Vector2(clampf(a.p.x,-2.69,2.69),clampf(a.p.y-.593,-.54,2.65))
            st.tip=st.tip.lerp(dest,.244)
            bend=.413+.896*smoothstep(-.362,2.59,st.tip.y)
            a.dir=a.p.direction_to(Vector2(st.tip.x,OUT))
    else:st.tip=st.tip.lerp(BAR,.188)
    st.into=st.into.lerp((st.tip-prior)/s.DT,.427)
    st.bend=lerpf(st.bend,bend,.142)
    st.weight=lerpf(st.weight,bend,.089)
    for i in st.beads.size():
        var b=st.beads[i]
        b.v=(b.v+gravity(st,b.p)*s.DT)*.984
        b.p+=b.v*s.DT
        b.h=sheet(st,b.p)
        if b.p.y>OUT or b.p.x<CANVAS.position.x or b.p.x>CANVAS.end.x:
            st.spills.append([b.p,b.v,b.h,s.tick])
            if st.spills.size()>12:st.spills.pop_front()
            b.p=Vector2(2.922-.27*(i%3),-4.411+fmod(1.39*i+.034*s.tick,3.381))
            b.v=Vector2(-1.558,.617)
            b.h=sheet(st,b.p)
    if s.items.umbrella.air and s.items.umbrella.p.distance_to(PUSH)<1.04 and s.items.umbrella.height<1.79:
        _start(s,s.items.umbrella.src)

func _leave(s,o,vz):
    var st=s.show
    st.stage=POP
    st.fall=s.tick
    st.vz=vz
    st.bounce=o.p
    s.event("spring",o.p,st.driver)

func _bounce(s,o):
    var st=s.show
    st.pops+=1
    st.bump=s.tick
    st.spring=o.p
    var off=(o.p-s.items.umbrella.p).limit_length(1.2)
    o.vel=(o.vel*.613+off*4.414).limit_length(11.)
    st.hero=st.slinger
    _leave(s,o,7.835)
    o.air=0
    o.fixed=true
    o.height=.836
    s.event("squash",o.p)
func _rain(s,o):
    var st=s.show
    var prev=o.p
    if st.stage==RUN:
        var response=gravity(st,o.p)
        # The taut waterproof skin is slick. Gathering it into
        # folds turns the west-running marble across the weave.
        o.vel=(o.vel+response*s.DT)*.9983
        var weave=smoothstep(.0,.93,st.bend)*(1.-smoothstep(2.53,3.551,absf(o.p.x)))
        o.vel.x*=1.-weave*.043
        if CANVAS.has_point(o.p):
            o.vel+=st.into*st.bend*.0113
            if st.pull>=0 and st.bend>.326:
                st.span+=1
                st.driver=st.pull
        o.p+=o.vel*s.DT
        o.height=maxf(.121,sheet(st,o.p))+.017
        if o.p.x< -6.789:
            o.vel=Vector2(-.367,7.245)
            st.hard+=1
            _leave(s,o,3.267)
        elif o.p.y>OUT:
            st.cheek+=1
            o.vel.x*=.666
            _leave(s,o,3.214+st.bend*.827)
    elif st.stage==POP:
        var b=s.items.umbrella
        var p=o.p+o.vel*s.DT
        if p.x< -8.11 or p.x>9.25:
            o.vel.x*=-.64
            p.x=o.p.x
        o.p=p
        st.vz-=DOWN*s.DT
        o.height+=st.vz*s.DT
        if st.vz<.0:
            if st.open and o.p.distance_to(b.p)<SPRING and o.height<.879 and s.tick-st.bump>27:
                _bounce(s,o)
            elif o.height<1.273 and o.p.y>OUT-.041:
                for a in s.actors:
                    if a.escaped or a.caught or a.ride or a.fallen or a.hand!="" or a.id==st.pull:continue
                    var reach=1.421 if a.ready else CATCH
                    if a.p.distance_to(o.p)>reach:continue
                    st.stage=STREET
                    o.fixed=false
                    o.src=-4
                    o.air=11
                    s._take(a,"loot")
                    break
            if o.height<.025 and st.stage==POP:_crash(s,o)
    st.travel+=o.p.distance_to(prev)
    st.turns+=Vector3(o.vel.y,0.,-o.vel.x)*s.DT*2.26
    if s.tick%4==0:
        st.path.append([o.p,o.height,s.tick])
        if st.path.size()>11:st.path.pop_front()

func move(s,_orders):
    var st=s.show
    var o=s.items.loot
    _canopy(s)
    if st.stage in [RUN,POP]:_rain(s,o)
    if st.stage==RESET and s.tick>=st.reset:
        o.fixed=true
        o.p=START
        o.height=sheet(st,START)
        o.vel=Vector2.ZERO
        o.hidden=false
        st.stage=CADDY
        st.span=0
        st.driver=-1
        s.event("bell",o.p)
func badge(s):
    var st=s.show
    return st.pops>0 and st.catcher==st.starter and st.driver>=0 and st.driver!=st.starter and st.shards==0
func note(s):
    if s.show.pops:return "伞面完好。至于伞尖，已经被压成了一朵小花。"
    if s.show.shards>0:return "漏水归水管工。弹珠漏到楼下的账还在商量。"
    return "楼下新贴了告示，撑伞先看天。"
