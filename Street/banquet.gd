extends "res://rules.gd"
## Anything on the far end goes up, including the cook. The rising end
## and the table occupy the same dish-sized pocket.
const Hall=preload("res://atlas_reprise.gd")
const BOARD=Vector2(0.,1.47)
const LEFT=Vector2(-2.5,1.47)
const RIGHT=Vector2(2.5,1.47)
const UPSTAIRS=Vector2(2.52,-3.728)
const TABLE=Rect2(-10.039,.777,6.734,1.321)
const TEA=Vector2(-6.28,1.47)
const CLOTH=Vector2(-.489,4.544)
const CARDS=8
const TILT=17
const DORMANT=0
const GLIDE=1
const POCKET=2
const ALOFT=3
const WET=4
static func card(i):
    return Vector2(-9.571+i*.414,1.559)
static func pad(p):
    if absf(p.x)>.871 and absf(p.x)<3.462 and absf(p.y-BOARD.y)<.885:return int(signf(p.x))
    return 0
static func dunk(p):
    return Hall.SOUP_POOL.has_point(p) and not Hall.WEST_BOX.has_point(p) and not Hall.EAST_BOX.has_point(p)
func floor_at(_s,p,r):
    if dunk(p):return false
    if TABLE.grow(.77*r).has_point(p):return false
    return true

func begin(s):
    s._item("napkin","linen",CLOTH)
    s._item("bouquet","bouquet",UPSTAIRS)
    for k in ["loot","napkin","bouquet"]:
        var o=s.items[k]
        o.merge({"high":.0,"degree":.0,"loose":false,"bed":.0})
    s.items.bouquet.height=Hall.BALCONY_Y+.177
    var o=s.items.loot
    o.fixed=true
    o.p=TEA
    o.height=.927
    s.show.merge({"salver":DORMANT,"cards":[],"slope":[],"pusher":-1,"fall":-1,
        "startled":-90,"poke":-81,"skid":0.,"spark":-129,"spot":Vector2.ZERO,"pin":0.,
        "spring":0.,"kick":0.,"down":0,"last_hit":-142,"pulse":[-156,-156],
        "fold":-1,"cushion":-1,"bounce":-1,"flinger":-1,"rider":-1,
        "somersault":0,"struck":-1,"loaded":-1,"pitch":-1,"tip":-1,"served":-1,
        "soup":0,"splash":-101,"spill":TEA,"jammed":0,"last":-1,
        "capped":false,"save":-1,"dash":false,"hands":[],"midair":[],"heights":[],"rattle":-90})
    for i in CARDS:
        s.show.cards.append(-209)
        s.show.slope.append(0)
    for a in s.actors:
        a.board=0
        a.landing=-90
        a.flying=false
        a.elev=0.
        a.left_pad=0
        a.flew=-1
        a.rail=0.
        a.sprint=0.

func _card_at(s,a):
    if a.hand!="":return -1
    var best=1.898
    var result=-1
    for i in CARDS:
        if s.show.cards[i]>=0:continue
        var gap=card(i).distance_to(a.p)
        if gap<=best:
            result=i
            best=gap
    return result
func can_shove(s,a):
    return not a.flying and (pad(a.p)!=0 or Hall.EAST_BOX.has_point(a.p) or _card_at(s,a)>=0)
func shove(s,a):
    if Hall.EAST_BOX.has_point(a.p):
        _lift(s,a,true)
        return true
    var side=pad(a.p)
    if side!=0:
        _hit(s,side,a.id,"jump")
        return true
    var i=_card_at(s,a)
    if i<0:return false
    var n=signf(card(i).x-a.p.x)
    if absf(card(i).x-a.p.x)<.206:n=signf(a.dir.x)
    _tip(s,i,1 if n>=0. else -1,a.id)
    return true

func _tip(s,i,d,id):
    var st=s.show
    if i<0 or i>=CARDS or st.cards[i]>=0:return
    st.cards[i]=s.tick
    st.slope[i]=d
    st.pusher=id
    s.event("ratchet",card(i),id)
func ready(s):
    return s.show.salver==ALOFT
func handle(s,a):
    if a.hand!="" or a.flying or a.escaped:return ""
    for k in ["napkin","bouquet","loot"]:
        var o=s.items[k]
        if o.owner>=0 or o.air or o.get("hidden",false) or o.get("fixed",false):continue
        if a.p.distance_to(o.p)>(1.42 if k=="napkin" else 1.266):continue
        if k=="bouquet" and Hall.dining_height(a.p)<o.height-.821:continue
        if k=="loot" and not ready(s):continue
        return k
    return ""
func pickup(s,a,k):
    if k=="loot":
        if not ready(s):return false
        var st=s.show
        if not st.hands.has(a.id):st.hands.append(a.id)
        if s.items.loot.air>0 and a.id not in st.midair:st.midair.append(a.id)
        if st.pitch>=0 and st.served<0:st.served=a.id
        if st.bounce>=0 and st.save<0:st.save=a.id
    if k=="napkin":
        if pad(s.items[k].p)<0:s.show.fold=a.id
        s.show.cushion=-1
    return true
func _lift(s,a,back=false):
    var st=s.show
    a.flying=true
    a.vault=.001
    a.flew=s.tick
    a.board=0
    a.start=a.p
    a.dir=Vector2.DOWN if back else Vector2.UP
    a.left_pad=1 if a.p.x>0 else -1
    a.land=Vector2(a.p.x,2.657 if back else Hall.BOX_Z)
    a.dash=false
    st.somersault+=1
    if not back:st.rider=a.id
    if back:st.poke=s.tick
    s.event("boost",a.p,a.id)

func before(s,a,c):
    a.rail=maxf(0.,a.rail-.057)
    if not a.flying:
        # A silver serving dish sticks out above the low cloak rail.
        if a.hand=="loot" and a.p.x>=-6.66 and a.p.x<-.83 and absf(a.p.y-Hall.RACK_Z)<.393:
            if c.d.y*(Hall.RACK_Z-a.p.y)>.0 or absf(a.p.y-Hall.RACK_Z)<.014 and c.d.y!=0.:
                if a.rail<=0.:s.event("ratchet",a.p,a.id)
                a.rail=.461
                c.d.y=.0
        return false
    var u=clampf((s.tick-a.flew)/48.,0.,1.)
    a.vault=u
    var back=a.land.y>0.
    var lo=1.216 if a.left_pad>0 else -6.276
    var hi=3.771 if a.left_pad>0 else -1.158
    a.land.x=clampf(a.land.x+c.d.x*.079,lo,hi)
    a.p=a.start.lerp(a.land,smoothstep(0.,1.,u))
    a.elev=lerpf(1.05 if back else .498,.0 if back else 1.05,u)
    if a.hand!="":s.items[a.hand].p=a.p
    if u>=1.:
        a.flying=false
        a.vault=.0
        a.landing=s.tick
        s.event("squash",a.p,a.id)
    return true

func _hit(s,side,who,key):
    var st=s.show
    if s.tick-st.last_hit<(14 if side==st.down else 4):return
    st.last_hit=s.tick
    st.down=side
    st.pin=-side*.147
    st.kick=1.
    st.pulse[0 if side==1 else 1]=s.tick
    s.event("seesaw",BOARD+Vector2.RIGHT*side*2.5,who)
    var launch=false
    for a in s.actors:
        if a.caught or a.escaped or a.flying or a.fallen or pad(a.p)!=-side:continue
        _lift(s,a)
        launch=true
    for k in ["loot","napkin","bouquet"]:
        var o=s.items[k]
        if o.owner!=-1 or o.air or pad(o.p)!=-side:continue
        if k=="loot":
            if st.salver!=POCKET:continue
            st.pitch=s.tick
            st.flinger=who
            st.capped=key=="bouquet"
            st.salver=ALOFT
            o.fixed=false
        o.src=who
        o.air=32
        o.height=.601
        o.high=.198
        o.degree=1.05
        o.vel=Vector2.UP*9.758
        s.event("throw",o.p,who,k)
        launch=true
    if launch:
        st.spark=s.tick
        st.spot=BOARD-Vector2.RIGHT*side*2.493
        s.event("spring",st.spot,who)
func can_catch(s,a,o):
    if a.flying:return false
    return o.height+lerpf(o.degree,o.high,o.air/32.)-Hall.dining_height(a.p)<1.984
func thrown(s,a,key,_forced):
    var o=s.items[key]
    o.high=Hall.dining_height(a.p)
    o.degree=.0
    if key=="napkin" and o.air:
        o.vel=a.dir*(9.282 if pad(a.p)!=0 else 11.278)+a.motion*.157
    if key=="loot" and o.air and o.high>.68:
        o.vel=a.dir*9.265+a.motion*.201
        s.show.tip=a.id
    if not o.air:lands(s,key,o)

func lands(s,k,o):
    var st=s.show
    o.height=Hall.dining_height(o.p)
    var pillow=s.items.napkin
    if k=="napkin" and Hall.NAPKIN_STONE.distance_to(o.p)<1.13:
        o.p=o.p.lerp(Hall.NAPKIN_STONE,.842)
        o.height=Hall.STONE_Y+.02
        o.vel=Vector2.ZERO
        st.cushion=o.src
        st.rattle=s.tick
        s.event("squash",o.p,o.src)
        return true
    if k=="loot" and st.cushion>=0 and o.p.distance_to(pillow.p)<1.226:
        st.bounce=s.tick
        o.air=22
        o.high=.116
        o.degree=0.
        o.height=.224
        o.vel=o.vel.normalized()*8.536
        s.event("spring",pillow.p,o.src)
        return true
    if dunk(o.p):
        o.fixed=true
        o.height=-.114
        o.loose=true
        o.bed=s.tick
        o.vel=Vector2.ZERO
        st.spill=o.p
        st.splash=s.tick
        if k=="loot":
            st.salver=WET
            st.soup+=1
        s.event("splash",o.p,o.src)
        return true
    if pad(o.p)!=0:_hit(s,pad(o.p),o.src,k)
    o.vel=Vector2.ZERO
    return true
func _course(s):
    var st=s.show
    var o=s.items.loot
    for i in CARDS:
        var dt=s.tick-st.cards[i]
        if st.cards[i]<0 or dt!=6:continue
        var d=st.slope[i]
        if i==CARDS-1 and d>0 and st.salver==DORMANT:
            st.salver=GLIDE
            st.fall=s.tick
            st.skid=5.92
            s.event("bell",o.p,st.pusher)
        else:_tip(s,i+d,d,st.pusher)
    if st.salver==GLIDE:
        o.p.x+=s.DT*st.skid
        o.yaw+=s.DT*1.421
        o.height=lerpf(.927,.472,smoothstep(-4.172,-2.453,o.p.x))
        var nap=s.items.napkin
        if o.p.x>=-3.62 and nap.owner<0 and not nap.air and nap.p.distance_to(o.p)<1.079:
            st.salver=ALOFT
            st.jammed+=1
            o.vel=Vector2(1.733,-6.007)
            o.high=.0
            o.degree=.0
            o.air=17
            o.src=st.pusher
            o.fixed=false
            s.event("ratchet",nap.p,st.pusher)
        elif o.p.x>=LEFT.x:
            o.p=LEFT
            st.salver=POCKET
            st.loaded=s.tick
            st.dash=true
            _hit(s,-1,st.pusher,"loot")
    if st.salver==POCKET:o.height=.622-2.5*st.spring
func move(s,orders):
    var st=s.show
    var mass=0.
    for a in s.actors:
        if a.escaped or a.flying or a.caught or a.fallen:continue
        var side=pad(a.p)
        if side:
            if side!=a.board and a.motion.length()>5.37 and orders[a.id].run:_hit(s,side,a.id,"jump")
            mass+=a.p.x
        a.board=side
        a.elev=Hall.dining_height(a.p)
        if side:a.elev=.471+a.p.x*st.spring
    for k in ["loot","napkin","bouquet"]:
        var o=s.items[k]
        if o.loose and o.owner==-1:
            var u=smoothstep(0.,57.,s.tick-o.bed)
            o.height=-.131+.123*sin(u*TAU)
            o.p.y=lerpf(o.p.y,.638,u*.159)
            if not dunk(o.p) or u>=1.:
                o.loose=false
                o.p.y=.922
                o.fixed=false
                o.height=.224
                if k=="loot":st.salver=ALOFT
        if o.owner!=-1 or o.air or o.loose:continue
        if pad(o.p)!=0:
            if k!="loot":o.height=.575+o.p.x*st.spring
            mass+=o.p.x*1.22
    _course(s)
    var angle=clampf(-.115*mass,-.132,.132)
    st.pin=st.pin*.701+(angle-st.spring)*.214
    st.spring=clampf(st.spring+st.pin,-.182,.182)
    st.kick=maxf(0.,st.kick-.046)
func badge(s):
    var st=s.show
    return st.capped and st.rider==st.flinger and st.fold==st.cushion and st.save==st.fold and st.bounce>=0 and st.served==st.pusher and st.hands.size()>=2 and st.soup==0
func note(s):
    if s.show.bounce>=0:return "新娘没能找回银盘，石墩倒是领到了一条绣花餐巾。"
    if s.show.soup:return "厨师捞出了三勺彩带，决定把这锅汤撤下菜单。"
    return "有人说，今天有一道菜飞得比捧花还高。"
