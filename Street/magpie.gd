extends "res://rules.gd"
## Anything polished can turn its head. A tumbling coin is irresistible, even
## if that means dropping what's already in its beak.
const RIVER=Rect2(-5.6,-7.65,12.5,4.95)
const LOWER=Rect2(-4.3,1.,11.2,2.55)
const PERCH=Vector2(6.33,-3.71)

func begin(s):
    s._item("magpie","magpie",PERCH)
    s._item("mirror","glass",Vector2(-5.07,3.89))
    s._item("nickel","silvercoin",Vector2(7.93,2.21))
    var b=s.items.magpie
    b.fixed=true
    b.height=1.93
    b.vel=Vector2(-3.,-.1)
    b.yaw=-PI*.5
    s.items.loot.fixed=true
    s.show.merge({"beak":"loot","roll":0,"look":PERCH,"dive":0.,"bank":0.,"blink":-120,
        "fall":-800,"miss":0,"swaps":0,"lure":-1,"flight":-1,"returner":-1,"locked_on":false,"glint":-900,"arc":0.,"peck":false,"shoo":-500,"brave":0,"rob":0,"gleam":-300})

func speed(_s,a,v):
    if a.hand=="loot" and not a.dash:return v/.785
    if a.hand in ["mirror","nickel"]:return v*1.21
    return v

func thrown(s,_a,k,_forced):
    if k=="nickel":
        s.show.roll=0
        s.event("pinball",s.items[k].p,_a.id)
    if k=="mirror":s.show.glint=s.tick

func lands(s,k,o):
    if k!="nickel":return false
    s.show.roll=40
    o.height=.058
    o.vel*=.61
    s.event("ratchet",o.p,o.src)
    return true

func can_catch(s,_a,o):
    return o.kind!="goldbutton" or (s.show.beak!="loot" and s.tick-s.show.fall>=6 and o.height<1.65)
func pickup(s,a,k):
    if k=="nickel":s.show.roll=0
    if k=="loot":
        if s.show.beak=="loot" or (s.tick-s.show.fall<6 and s.items.loot.height>1.3):return false
        if s.tick-s.show.fall<=34:s.show.returner=a.id
        s.items.loot.fixed=false
    return true

func can_shove(s,a):
    return s.show.beak=="nickel" and a.p.distance_to(s.items.magpie.p)<3.11

func shove(s,a):
    if not can_shove(s,a):return false
    var bird=s.items.magpie
    bird.vel=a.p.direction_to(bird.p)*14.
    s.show.shoo=s.tick
    s.show.peck=false
    s.show.brave+=1
    s.event("gust",bird.p,a.id)
    return true

func move(s,_orders):
    var st=s.show
    var t=s.tick
    var m=s.items.mirror
    var b=s.items.magpie
    var c=s.items.nickel
    var o=s.items.loot
    if st.roll>0:
        st.roll-=1
        var p=s.slide(c.p,c.vel*s.DT,.16)
        if p.distance_to(c.p)<.015:c.vel*=-.6
        c.p=p
        c.vel*=.975
        if st.roll==0:c.vel=Vector2.ZERO
    var mirror=m.owner>=0 or t-st.glint<62
    var target=Vector2(2.65+3.88*cos(t*.023),-3.91+.99*sin(t*.042))
    if mirror:
        target=m.p
        if m.owner>=0:
            var a=s.actors[m.owner]
            target+=a.dir*1.05
            if st.beak=="loot":st.lure=a.id
    if m.owner>=0 and s.actors[m.owner].motion.length()>1.:st.gleam=t
    if st.beak=="nickel":
        var shiny=t-st.gleam<27 or t-st.glint<105
        var swoop=t-st.fall>48 and t-st.shoo>108 and not shiny and o.air==0
        if swoop:
            if not st.peck:s.event("gust",b.p)
            target=o.p
        elif not shiny:
            mirror=false
            target=PERCH
        st.peck=swoop
    else:st.peck=false
    # Shimmer at the point of impact dies out when the coin stops spinning.
    var see=st.beak=="loot" and (c.air>0 or st.roll>0) and (st.locked_on or b.p.distance_to(c.p)<4.56)
    if see:
        if not st.locked_on:s.event("prism",b.p,c.src)
        st.locked_on=true
        target=c.p+c.vel*.082
    else:st.locked_on=false
    st.look=target
    var delta=target-b.p
    var d=delta.length()
    var forward=b.vel.normalized()
    var vel=delta.limit_length(1.)*(11.95 if see else 10.92 if st.peck else 6.68 if mirror else 4.32)
    var change=vel-b.vel
    st.bank=lerpf(st.bank,clampf(forward.cross(change)*.16,-.68,.68),.16)
    b.vel=b.vel.move_toward(vel,(78. if see else 49. if st.peck else 26.)*s.DT)
    b.p+=b.vel*s.DT
    if b.vel.length_squared()>.14:b.yaw=lerp_angle(b.yaw,atan2(b.vel.x,b.vel.y),.46)
    var hat=2.05+.14*sin(t*.089)
    if see:hat=clampf(c.height+.09+d*.196,.36,1.92)
    elif st.peck:hat=.42+minf(d*.28,1.54)
    elif mirror:hat=1.15+minf(1.,d*.135)+.06*sin(t*.143)
    elif st.beak=="nickel":hat=2.47
    st.dive=move_toward(st.dive,1. if see or st.peck else 0.,.112)
    b.height=move_toward(b.height,hat,.126)
    var bill=b.p+Vector2(sin(b.yaw),cos(b.yaw))*.59
    if see and bill.distance_to(c.p)<1.03 and absf(b.height-c.height)<1.24:
        o.fixed=false
        o.p=bill
        o.height=maxf(.69,b.height)
        o.air=23
        o.vel=(b.vel*.74+c.vel*.25).limit_length(9.)
        o.src=-4
        st.arc=o.height
        st.beak="nickel"
        st.swaps+=1
        st.flight=c.src
        st.fall=t
        st.blink=t
        c.fixed=true
        c.air=0
        c.vel=Vector2.ZERO
        st.roll=0
        st.locked_on=false
        s.event("spring",bill,c.src)
    if st.peck and bill.distance_to(o.p)<.74 and b.height<1.49:
        if o.owner>=0:
            var a=s.actors[o.owner]
            a.hand=""
            a.dash=false
            a.reach=t
        c.fixed=false
        c.p=o.p
        c.height=0.
        c.air=0
        o.owner=-1
        o.fixed=true
        st.beak="loot"
        st.blink=t
        st.rob+=1
        st.peck=false
        s.event("ratchet",c.p)
    if st.beak!="":
        var held=s.items[st.beak]
        held.p=bill
        held.height=b.height+.12
    if o.owner==-1 and st.beak=="nickel" and o.src==-4:
        if o.air>0:
            var phase=1.-o.air/23.
            o.height=st.arc*(1.-phase)+sin(phase*PI)*.88
        elif RIVER.has_point(o.p) or LOWER.has_point(o.p) or not s.can_move(o.p,.1):
            # It tumbles into the canal. The bird dives, recovers it and
            # spits out the old coin at the nearest dry edge.
            s.event("splash",o.p)
            st.beak="loot"
            st.miss+=1
            b.p=o.p
            b.height=.18
            c.fixed=false
            c.p=Vector2(clampf(o.p.x,-4.7,7.66),-.7)
            c.height=0.
            o.fixed=true

func badge(s):
    return s.show.flight>=0 and s.show.lure>=0 and s.show.flight!=s.show.lure and s.show.returner==s.show.flight

func note(s):
    return "喜鹊对估价不服。它坚持认为，银色的那枚更亮。"
