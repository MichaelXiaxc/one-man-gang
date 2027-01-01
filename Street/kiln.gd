extends "res://rules.gd"
## Racks have a low service crawlspace. Anything too tall to carry underneath
## has to go over the top. The linen catches fired porcelain without a sound.
const RUG=Vector2(-6.37,3.557)

func begin(s):
    s._item("rag","quilt",RUG)
    s._item("lid","shard",Vector2(-19.,-20.))
    s.items.lid.hidden=true
    s.show.merge({"cracked":false,"shatter":-91,"chip":Vector2.ZERO,"mended":-99,
        "gold":Vector2.ZERO,"cushions":0,"soft":-99,"last_soft":RUG,
        "crashes":0,"rolled":0,"racks":[-99,-99],"rattle_y":[2.15,-1.41]})
    for a in s.actors:
        a.duck=0.
        a.hatch=0
        a.rattle=-99

func ready(s):return not s.show.cracked

func before(s,a,c):
    var st=s.show
    if a.duck>0.:
        var age=s.tick-a.launch
        a.duck=clampf(age/25.,.001,1.)
        a.p=a.start.lerp(a.land,smoothstep(0.,1.,a.duck))
        if age>=25:
            a.duck=0.
            a.p=a.land
            a.hatch=0
            s.event("keycap",a.p,a.id)
        if a.hand!="":s.items[a.hand].p=a.p
        return true
    if absf(c.d.x)<.31 or c.toss or c.use:
        a.hatch=0
        return false
    for j in s.fences.size():
        var net=s.fences[j]
        if a.p.y<net.position.y+.292 or a.p.y>net.end.y-.292:continue
        var q=net.get_center().x-a.p.x
        if q*c.d.x<=0. or absf(q)>.766:continue
        if a.hand!="" and (a.hand=="rag" or not st.cracked):
            if s.tick-a.rattle>53:
                st.racks[j]=s.tick
                st.rattle_y[j]=a.p.y
                s.event("china" if a.hand=="loot" else "squash",a.p,a.id)
                a.rattle=s.tick
            return false
        a.hatch+=1
        if a.hatch>=5:
            a.start=a.p
            a.land=Vector2(net.get_center().x+signf(q)*.936,a.p.y)
            if not s.can_move(a.land):return false
            a.launch=s.tick
            a.duck=.001
            a.dir=Vector2(signf(q),0.)
            a.dash=false
            st.rolled+=1
            st.racks[j]=s.tick
            st.rattle_y[j]=a.p.y
            s.event("glide",a.p,a.id)
            return true
        return false
    a.hatch=0
    return false

func pickup(s,a,key):
    if key in ["loot","lid"]:
        s.event("china",a.p,a.id)
    return a.duck==0.

func can_catch(_s,a,_o):return a.duck==0.

func _split(s,o):
    var st=s.show
    st.cracked=true
    st.shatter=s.tick
    st.chip=o.p
    st.crashes+=1
    var lid=s.items.lid
    lid.owner=-1
    lid.src=o.src
    lid.p=o.p
    lid.height=0.
    lid.air=0
    lid.hidden=false
    lid.vel=Vector2.ZERO
    lid.yaw=-.32
    var far=0.
    var best=o.p
    var direction=o.vel.normalized()
    if direction==Vector2.ZERO:direction=Vector2.LEFT
    for delta in [direction,Vector2.DOWN,Vector2.UP,Vector2.LEFT,Vector2.RIGHT]:
        var p=o.p
        for j in 15:p=s.slide(p,delta*.137,.198)
        if o.p.distance_to(p)>far+.004:
            best=p
            far=o.p.distance_to(p)
    lid.p=best
    s.damage+=1680
    s.flash=7
    s.event("shatter",o.p,o.src)
    s.event("smash",o.p,o.src,"青花")

func lands(s,key,o):
    if key!="loot" or s.show.cracked:return false
    # An edge directly beneath a falling vase is as hard as the stone floor.
    var mat=s.items.rag
    var delta=(o.p-mat.p).abs()
    if mat.owner<0 and not mat.air and delta.x<1.53 and delta.y<1.09 and s.within(o.p,mat.p,1.82):
        s.show.cushions+=1
        s.show.soft=s.tick
        s.show.last_soft=o.p
        s.event("squash",o.p,o.src)
        return false
    for fence in s.fences:
        if fence.grow(.205).has_point(o.p):
            o.p.x=fence.end.x+.26 if o.p.x>fence.get_center().x else fence.position.x-.26
    _split(s,o)
    return false

func move(s,_orders):
    var st=s.show
    if not st.cracked:return
    var base=s.items.loot
    var piece=s.items.lid
    if s.tick-st.shatter<20 or base.air or piece.air:return
    if base.owner<0 and piece.owner<0:return
    if not s.within(base.p,piece.p,1.18):return
    if base.owner>=0 and s.actors[base.owner].duck>0.:return
    if piece.owner>=0 and s.actors[piece.owner].duck>0.:return
    var hand=piece.owner
    if hand>=0:s.actors[hand].hand=""
    piece.owner=-1
    piece.p=Vector2(-19.,-20.)
    piece.hidden=true
    if base.owner<0:s._take(s.actors[hand],"loot")
    st.cracked=false
    st.mended=s.tick
    st.gold=base.p
    s.event("star",base.p,base.owner)
    s.event("china",base.p,base.owner)

func badge(s):
    return s.show.crashes==0 and (s.passes>=2 or (s.show.cushions>0 and s.passes>0))
func note(s):
    if s.show.mended>=0:return "鉴定报告写着清代。金缮师傅的落款是今天。"
    return "瓷瓶没有找到。现场只留下一床没有叠好的被子。"
