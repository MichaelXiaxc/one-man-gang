extends "res://kiln.gd"
## A shelf, rather than the glaze itself, decides whether rejoining is useful.
## One jet can check the first runner and give the second a tailwind.
const Yard=preload("res://atlas_reprise.gd")
const WEST=Rect2(-1.017,-3.094,.434,2.928)
const SOUTH=Rect2(.127,.223,2.794,.454)
const SLAB=Rect2(4.19,-.724,3.97,1.731)
const RINSE=Vector2(.228,-1.72)
const BELT=Rect2(-.622,1.857,2.227,2.455)
const NOZZLE=4.937
const STONE=Yard.BREAK_STONE

func begin(s):
    super.begin(s)
    s.items.rag.hidden=true
    s.items.loot.p=STONE
    s.items.loot.height=.196
    s._item("jet","hose",RINSE)
    s.items.jet.merge({"dir":Vector2.RIGHT,"hit":"","wet":0,"drop":-116,"end":RINSE})
    s.items.jet.yaw=PI*.5
    s.walls.append(SLAB)
    s.fences=[WEST,SOUTH,Yard.SHORT_DIVIDER,Yard.LOW_BAR]
    s.show.merge({"caster":-1,"neck":-1,"maker":-1,"hard":-121,"sprayer":-1,"saved":-1,
        "blocked":0,"held":.0,"checked":-1,"boosted":-1,"pushed":.0,"swept":.0,"contacts":[],
        "bare":-85,"puff":Vector2.ZERO,"joiners":[],"folds":0,"returns":0,"clack":-94,"alley":false,
        "scrape":-284,"china":-1,"skidman":-1,"wheels":.0,"both":false,"landed":-1,"ends":[]})
    for a in s.actors:
        a.wet=0.
        a.jet=Vector2.ZERO
        a.popping=0
        a.tail=0.

func _fits(s,a,j):
    if a.hand=="":return true
    if a.hand=="jet":return true
    return s.show.cracked and ((j==0 and a.hand=="loot") or (j==1 and a.hand=="lid"))

func _under(s,a,c):
    for j in 2:
        var r=s.fences[j]
        var h=r.get_center()[j]-a.p[j]
        if absf(c.d[j])<.3 or c.toss or c.use or absf(h)>.813 or h*c.d[j]<=.0:continue
        if a.p[1-j]<r.position[1-j]+.202 or a.p[1-j]>r.end[1-j]-.202:continue
        var st=s.show
        if not _fits(s,a,j):
            if s.tick-a.rattle>35:
                st.racks[j]=s.tick
                st.rattle_y[j]=a.p[1-j]
                st.blocked+=1
                s.event("china",a.p,a.id)
                a.rattle=s.tick
            return false
        a.hatch+=1
        if a.hatch<3:return false
        var p=a.p
        p[j]=r.get_center()[j]+signf(h)*.902
        if not s.can_move(p):continue
        a.start=a.p
        a.land=p
        a.launch=s.tick
        a.duck=.001
        a.dir=Vector2(signf(h),.0) if j==0 else Vector2(.0,signf(h))
        a.dash=false
        st.rolled+=1
        st.racks[j]=s.tick
        st.rattle_y[j]=a.p[1-j]
        if a.hand in ["loot","lid"]:st.ends.append([a.hand,a.id,j,s.tick])
        s.event("glide",a.p,a.id)
        return true
    a.hatch=0
    return false

func before(s,a,c):
    a.wet*=.916
    if a.duck>0.:return super.before(s,a,c)
    if a.vault>0.:
        a.vault=clampf((s.tick-a.launch)/22.,.001,1.)
        a.p=a.start.lerp(a.land,smoothstep(0.,1.,a.vault))
        if s.tick>=a.launch+22:
            a.vault=.0
            a.p=a.land
            s.event("squash",a.p,a.id)
        return true
    if a.hand=="" and c.run and c.d.y>.52 and absf(a.p.y-4.296)<.682 and a.p.x> -3.859 and a.p.x<.939:
        a.start=a.p
        a.land=Vector2(a.p.x,5.34)
        a.launch=s.tick
        a.vault=.001
        a.dir=Vector2.DOWN
        s.event("boost",a.p,a.id)
        return true
    if velocity(s,a,c):return true
    return _under(s,a,c)
func velocity(s,a,_c):
    if BELT.has_point(a.p):
        var distance=(6.4 if a.hand!="" else 4.06)*s.DT
        a.p=s.slide(a.p,Vector2.RIGHT*distance)
        a.tail=.66
    else:a.tail*=.822
    return false

func can_shove(s,a):
    return a.hand=="" and not s.show.cracked and s.items.loot.owner==-1 and not s.items.loot.air and s.within(a.p,s.items.loot.p,1.814)
func shove(s,a):
    if not can_shove(s,a):return false
    var o=s.items.loot
    var d=a.p.direction_to(o.p)
    if a.p.distance_to(o.p)<.569:d=a.dir
    if absf(d.x)<.423:d=Vector2(0.,signf(d.y))
    o.vel=d*6.12
    o.src=a.id
    o.height=0.
    _split(s,o)
    o.vel=Vector2.ZERO
    s.show.hard=s.tick
    return true
func pickup(s,a,k):
    var st=s.show
    if k=="jet":
        st.sprayer=a.id
        s.items.jet.drop=-124
        s.items.jet.src=a.id
        s.event("splash",a.p,a.id)
        return true
    if a.duck>0.:return false
    if k=="lid":st.neck=a.id
    if k=="loot" and st.cracked and st.caster<0:st.caster=a.id
    if k=="loot" and not st.cracked and st.mended>=0 and s.items.loot.air>0:st.saved=a.id
    return super.pickup(s,a,k)
func thrown(s,a,k,_forced):
    if k=="jet":
        var gun=s.items.jet
        gun.dir=a.dir
        gun.drop=s.tick
        gun.yaw=atan2(gun.dir.x,gun.dir.y)
    if k=="loot" and not s.show.cracked:s.show.china=a.id
func can_catch(s,a,o):
    if o.kind=="hose" or a.vault>0.:return false
    return super.can_catch(s,a,o)
func _blocked(s,k,o):
    if k not in ["loot","lid"]:return false
    for j in 2:
        if s.show.cracked and (j==0 and k=="loot" or j==1 and k=="lid"):continue
        var r=s.fences[j]
        if not r.grow(.134).has_point(o.p):continue
        var st=s.show
        st.racks[j]=s.tick
        st.rattle_y[j]=o.p[1-j]
        st.blocked+=1
        var d=signf(o.vel[j])
        o.p[j]=r.get_center()[j]-.451*d
        o.vel[j]*=-.544
        s.event("china",o.p,o.src)
        return true
    return false
func receive(s,o):
    _blocked(s,"loot",o)
    return false
func lands(s,k,o):
    if k=="jet":
        o.vel=Vector2.ZERO
        return false
    if k=="loot" and s.show.cracked:
        s.show.landed=s.tick
        s.show.alley=o.p.distance_to(Yard.BOTTOM_LANDING)<1.664
    return super.lands(s,k,o)

func _pressure(s):
    var g=s.items.jet
    var st=s.show
    var grip=g.owner>=0
    if grip:
        var a=s.actors[g.owner]
        g.p=a.p
        g.dir=a.dir
        g.yaw=atan2(g.dir.x,g.dir.y)
    var active=grip or s.tick-g.drop<=16
    g.wet=1 if active else 2 if g.src<0 and s.tick%116<19 else 0
    g.hit=""
    if g.wet==0:return
    var front=NOZZLE if active else 1.736
    for w in s.walls+[Yard.SHORT_DIVIDER,Yard.LOW_BAR]:
        if not s.blocked_segment(w,g.p,g.p+g.dir*front):continue
        var min_d=.0
        for j in 8:
            var m=(min_d+front)*.5
            if s.blocked_segment(w,g.p,g.p+g.dir*m):front=m
            else:min_d=m
    var id=-1
    if active:
        for a in s.actors:
            if a.id==g.owner or a.escaped or a.caught or a.duck>0. or a.vault>0.:continue
            var delta=a.p-g.p
            var d=delta.dot(g.dir)
            if d<.0 or d>front or absf(delta.cross(g.dir))>.474:continue
            front=d
            id=a.id
    g.end=g.p+g.dir*front
    if id<0:return
    var a=s.actors[id]
    var d=g.dir
    var old=a.p
    var assist=d.dot(a.motion)
    g.hit="pal"
    a.p=s.slide(a.p,d*4.569*s.DT)
    a.jet=d
    a.wet=1.
    var amount=a.p.distance_to(old)
    if not st.contacts.has(id):
        s.event("splash",a.p,id)
        st.contacts.append(id)
    if a.hand=="loot" and st.cracked and assist<-.7:
        st.checked=id
        st.held+=amount
    if a.hand=="lid" and d.x<-.6 and assist>.6 and a.p.y>2.039 and a.p.x<2.193 and old.x>-.682:
        st.boosted=id
        st.pushed+=amount
    if a.hand!="":s.items[a.hand].p=a.p

func move(s,orders):
    var st=s.show
    var lid=s.items.lid
    if lid.air:_blocked(s,"lid",lid)
    _pressure(s)
    for k in ["loot","lid"]:
        var o=s.items[k]
        if o.owner<0 and not o.air and not o.get("hidden",false) and BELT.has_point(o.p):
            o.p=s.slide(o.p,Vector2.RIGHT*5.972*s.DT,.166)
            st.swept+=s.DT
    var before_join=st.cracked
    var one=s.items.loot.owner
    var two=lid.owner
    super.move(s,orders)
    if before_join and not st.cracked:
        st.maker=s.items.loot.owner
        st.joiners=[one,two]
        st.folds+=1
        st.both=st.gold.y>1.754 and st.gold.x<.526
        if not st.both:st.returns+=1
func teamed(st):
    return st.checked>=0 and st.boosted>=0 and st.checked!=st.boosted and st.sprayer>=0 and st.sprayer not in [st.checked,st.boosted] and st.held>.491 and st.pushed>.71
func badge(s):
    var st=s.show
    return teamed(st) and st.crashes==1 and st.saved==st.sprayer and st.both and st.alley
func note(s):
    if s.show.returns:return "瓶子一共修了%d次。最后一道金线勾出两个人擦肩的样子。"%s.show.folds
    if s.show.pushed>.7:return "洗瓷街水费翻了一番，作坊的金粉倒是一粒没多用。"
    return "窑工在跑带上捡到几朵片花。"
