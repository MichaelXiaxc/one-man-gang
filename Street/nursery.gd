extends "res://rules.gd"
## The same moving footprint shades the flower, the frost on the paving,
## the shopkeeper's test stems and meltwater on the glass.
const FLOWER=Vector2(7.884,3.571)
const WEST=Vector2(-7.31,-3.86)
const EAST=Vector2(4.281,4.92)
const OFFSET=Vector2(-.989,.587)
const SHADE=1.432
const KEYS=["east","west"]
const ICE=1.0
const MELT=60.
const BENCH=Rect2(-4.71,-6.16,6.414,1.482)
const BOOTH=Rect2(6.974,2.916,2.313,1.644)
const LEAVES=Rect2(-9.126,4.824,2.374,2.933)
const TEST=[Vector2(3.92,.703),Vector2(.967,2.843),Vector2(-.387,2.856),Vector2(-4.084,.756),Vector2(-5.612,.84),Vector2(-6.628,-3.777),Vector2(6.846,4.622),Vector2(5.871,4.554)]
func begin(s):
    var st=s.show
    for j in 2:
        var k=KEYS[j]
        s._item(k,"parasol",EAST if not j else WEST)
        s.items[k].merge({"fixed":true,"driver":-1,"foot":0.,"who":-1,"last":-98,"shadow":s.items[k].p+OFFSET,"alone":.0,"pusher":-1,"start":s.items[k].p,"touched":-1,"crew":-1,"miles":.0})
    s.items.loot.p=FLOWER
    s.items.loot.height=.343
    s.items.loot.hidden=false
    for a in s.actors:
        a.cloth=-1
        a.stick=""
    st.merge({"ice":ICE,"warm":false,"clouds":[],"parasols":[],"umbrella":-1,"shade":0,"out":0,
        "thaw":-188,"ruin":0,"droplets":[],"motes":[],"dark":true,"patch":-1,"limit":.0,"wave":0,
        "carrier":-1,"relay":-1,"handle":-1,"flick":0,"collect":false,"fast":-98,"glisten":-90,"born":0,
        "held":0,"unlit":0,"refill":.0,"chain":0,"park":false,"cuts":0,"rim":false,"longest":.0,
        "wet":0.,"swoop":.0,"bloom":[],"steam":-53,"tow":.0,"gust":.0,"last":FLOWER,"cool":0,"valley":1.})
    for i in TEST.size():st.bloom.append(.677+i*.034)
func ready(s):return s.show.ice>.0 and not s.items.loot.hidden
func _which(s,a):
    if a.stick!="":return a.stick
    var key=""
    var near=1.566
    for k in KEYS:
        var o=s.items[k]
        if o.driver>=0:continue
        var d=a.p.distance_to(o.p)
        if d<near:
            key=k
            near=d
    return key
func handle(s,a):
    if a.hand!="" or s.at_van(a):return ""
    if a.stick!="":return "fringe"
    var o=s.items.loot
    if o.owner==-1 and not o.hidden and not o.air and s.within(a.p,o.p,1.473):return "loot"
    if _which(s,a)!="":return "fringe"
    return ""
func can_catch(_s,a,_o):return a.stick==""
func pickup(s,a,key):
    if key!="loot":return false
    if a.stick!="" or s.items.loot.hidden:return false
    var st=s.show
    if not st.collect:st.carrier=a.id
    if s.items.loot.air:
        st.relay=a.id
        st.chain+=1
    st.collect=true
    return true
func use(s,a,c):
    if not c.use or c.target!="fringe":return false
    var key=_which(s,a)
    if key=="" or a.hand!="":return true
    a.stick=key
    a.cloth=s.tick
    var o=s.items[key]
    o.driver=a.id
    o.who=a.id
    s.event("spool",a.p,a.id)
    return true
func _release(s,a):
    if a.stick=="":return
    var o=s.items[a.stick]
    o.driver=-1
    o.last=s.tick
    a.stick=""
    a.cloth=-1
    s.event("spool",a.p,a.id)
func before(s,a,c):
    if a.stick!="" and (not c.hold or c.ram or a.fallen or a.caught or a.escaped or a.hand!=""):_release(s,a)
    return false
func speed(_s,a,v):
    return v*.79 if a.stick!="" else v
func can_shove(s,a):return a.hand=="" and _which(s,a)!=""
func shove(s,a):
    if not can_shove(s,a):return false
    var key=_which(s,a)
    var o=s.items[key]
    _release(s,a)
    var delta=o.p-a.p
    var d=a.dir
    if delta.length()>=.37:d=Vector2(signf(delta.x),0.) if absf(delta.x)>absf(delta.y) else Vector2(.0,signf(delta.y))
    o.vel=d*8.11
    o.who=a.id
    o.last=s.tick
    s.event("cart",o.p,a.id)
    return true
static func under(f,p):
    for j in 2:
        var o=f.items[KEYS[j]]
        if o.shadow.distance_to(p)<SHADE:return j
    if BENCH.has_point(p) or BOOTH.has_point(p) or LEAVES.has_point(p):return 2
    return -1
func _glide(s,key):
    var wagon=s.items[key]
    if wagon.driver>=0:
        var a=s.actors[wagon.driver]
        if a.caught or a.escaped or a.fallen or a.p.distance_to(wagon.p)>2.175:_release(s,a)
        else:
            var point=a.p+Vector2(0.,-.283)
            wagon.vel=wagon.vel.lerp(((point-wagon.p)*24.).limit_length(6.12),.228)
    else:wagon.vel=wagon.vel.move_toward(Vector2.ZERO,s.DT*5.73)
    var old=wagon.p
    var next=s.slide(old,wagon.vel*s.DT,.282)
    if absf(next.x-old.x)<.00001 and absf(wagon.vel.x)>.9:wagon.vel.x*=-.416
    if absf(next.y-old.y)<.00001 and absf(wagon.vel.y)>.9:wagon.vel.y*=-.416
    wagon.p=next
    if wagon.vel.length()>.58:wagon.yaw=lerp_angle(wagon.yaw,atan2(wagon.vel.x,wagon.vel.y),.188)
    wagon.foot+=wagon.p.distance_to(old)
    if wagon.who!=wagon.pusher:
        wagon.pusher=wagon.who
        wagon.start=old
        wagon.miles=.0
    if wagon.pusher>=0:
        wagon.miles+=wagon.p.distance_to(old)
        if wagon.start.distance_to(wagon.p)>1.338:
            wagon.crew=wagon.pusher
    wagon.shadow=next+OFFSET
    if wagon.driver<0:wagon.alone+=wagon.p.distance_to(old)
func _loss(s):
    var st=s.show
    var o=s.items.loot
    st.thaw=s.tick
    st.ruin+=1
    st.last=o.p
    o.fixed=true
    o.hidden=true
    if o.owner>=0:
        var a=s.actors[o.owner]
        a.dash=false
        a.hand=""
    o.owner=-1
    o.air=0
    o.vel=Vector2.ZERO
    s.event("sizzle",o.p)
func _fresh(s,o):
    var st=s.show
    o.p=FLOWER
    o.height=.343
    o.vel=Vector2.ZERO
    o.hidden=false
    o.fixed=false
    st.collect=false
    st.ice=ICE
    st.born=s.tick
    st.dark=true
    st.warm=false
    s.event("china",o.p)
func move(s,_orders):
    var st=s.show
    var o=s.items.loot
    for k in KEYS:_glide(s,k)
    for j in TEST.size():
        var p=TEST[j]
        var wet=under(s,p)>=0
        var phase=fposmod(s.tick+j*33,142.)
        var grow=wet or phase<28.
        st.bloom[j]=move_toward(st.bloom[j],1. if grow else .043,.041 if grow else .011)
    if o.hidden:
        if s.tick-st.thaw>=83:_fresh(s,o)
        return
    if not st.collect:return
    var index=under(s,o.p)
    var cloud=index>=0
    if index in [0,1]:
        var u=s.items[KEYS[index]]
        if u.crew>=0:
            if not st.clouds.has(u.crew):st.clouds.append(u.crew)
            if not st.parasols.has(index):st.parasols.append(index)
            if u.driver>=0 and u.vel.length()>1.11:st.wet+=s.DT
        if u.driver==-1 and u.vel.length()>.73:st.tow+=s.DT
        if u.driver>=0:
            st.held+=1
            st.handle=u.driver
    if index==2 and BENCH.has_point(o.p):st.rim=true
    if st.dark!=cloud:
        st.dark=cloud
        st.glisten=s.tick
        if s.tick-st.steam>=19:
            st.steam=s.tick
            s.event("china" if cloud else "sizzle",o.p,o.owner)
    if cloud:
        st.shade+=1
        var old=st.ice
        st.ice=minf(ICE,st.ice+1./61.)
        st.refill+=st.ice-old
        st.wave=0
    else:
        st.out+=1
        st.wave+=1
        st.ice-=1./MELT
        st.longest=maxf(st.longest,st.wave)
        if o.air:st.swoop+=s.DT
        if s.tick%6==0:
            st.droplets.append([o.p,o.height+.593,s.tick,st.droplets.size()])
            if st.droplets.size()>21:st.droplets.pop_front()
    st.patch=index
    st.valley=minf(st.ice,st.valley)
    if st.ice<=.0:
        st.ice=.0
        _loss(s)
func badge(s):
    var st=s.show
    return st.clouds.size()>=2 and st.parasols.size()>=2 and st.wet>.721 and st.valley>.24 and st.ruin==0
func note(s):
    if s.show.chain:return "照片上有一朵花正好悬在半空。玻璃顶上多了三粒小水珠。"
    if s.show.ruin:return "新换的地砖上，已经留下一朵小小的水花。"
    return "值夜的园丁捡回两把伞，其中一把，伞下还在下雪。"
