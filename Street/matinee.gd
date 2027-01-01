extends RefCounted
## The audience turns towards a racket. A sprint, a dropped prop, a cymbal,
## or a rolling cart can all steal the limelight. The curtain has its own cue.
const RECORD=Vector2(0.,-5.5)
const CAMERA=Vector2(-4.26,-6.62)
const RANGE=2.09
const EXPOSURE=42

static func start(s):
    s.show.merge({"lens":RECORD,"look":RECORD,"loud_until":-1,"loud_at":RECORD,
        "star":-1,"focus":0,"snapshot":-99,"snap_pt":Vector2.ZERO,"pose":-1,
        "bias":-1,"thief":-1,"cut":-1,"misses":0,"foil":-1,"held":false,
        "side":-1,"audience":0.,"shutter":0.,"exposed":0,"bow":-100,"crowd":0})

static func shout(s,p,id,ticks):
    var st=s.show
    if s.tick+ticks<=st.loud_until:return
    st.loud_until=s.tick+ticks
    st.loud_at=p
    st.star=id
    st.side=-1 if p.x<0. else 1

static func _scan(s):
    var st=s.show
    var o=s.items.loot
    var target=RECORD
    var id=-1
    var priority=-1.
    if o.owner>=0:
        if st.cut<0:
            st.thief=o.owner
            st.cut=s.tick
        # A stolen record flashes in the beam, even if the thief tiptoes.
        target=o.p
        id=o.owner
        priority=1.314
    elif o.src>=0:
        target=o.p
    if s.items.cart.vel.length()>1.45 and not s.items.cart.hidden:
        target=s.items.cart.p
        id=s.items.cart.src
        priority=2.19
    for a in s.actors:
        if a.escaped or a.caught or a.fallen>0:continue
        if a.pace<1.39:continue
        var vol=a.pace+(0.127 if a.id==st.bias else 0.)+.018*clampf(-a.p.y,0.,3.)
        if vol>priority:
            id=a.id
            target=a.p
            priority=vol
    if st.loud_until>s.tick:
        id=st.star
        target=st.loud_at
    if id<0 and o.src<0:
        target+=Vector2(.877*sin(s.tick*.028),.21*cos(s.tick*.062))
    st.look=target
    st.bias=id
    var speed=10.9 if st.loud_until>s.tick else 7.64
    st.lens=st.lens.move_toward(target,speed/60.)
    st.audience=move_toward(st.audience,1. if st.loud_until>s.tick else .0,.043)

static func move(s):
    var st=s.show
    var o=s.items.loot
    _scan(s)
    var live=s.gates[0].v>.61
    var on_camera=live and o.owner>=0 and o.p.y<3.48 and o.p.distance_to(st.lens)<RANGE
    st.held=on_camera
    if on_camera:
        st.focus=min(st.focus+1,EXPOSURE)
        st.exposed+=1
        if st.focus==10 or st.focus==25 or st.focus==35:
            s.event("keycap",st.lens,o.owner)
    else:
        st.focus=maxi(0,st.focus-3)
        if live and o.owner>=0 and o.p.y<1.72 and st.bias>=0 and st.bias!=o.owner:
            st.foil=st.bias
    st.shutter=st.focus/float(EXPOSURE)
    # A flash is not an invisible gate. It physically knocks the record out
    # of the robber's hands. An accomplice or the same actor may recover it.
    if st.focus>=EXPOSURE and o.owner>=0:
        var star=s.actors[o.owner]
        st.misses+=1
        st.snapshot=s.tick
        st.snap_pt=star.p
        st.pose=star.id
        st.focus=0
        s.event("shutter",star.p,star.id)
        s._fall(star,-1,(star.p-CAMERA).normalized()*.71)
        s.flash=6
    if st.bias>=0 and st.bias!=o.owner and live and s.tick-st.bow>88:
        var foil=s.actors[st.bias]
        if not foil.escaped and not foil.fallen and foil.p.distance_to(st.lens)<1.46:
            st.bow=s.tick
            st.crowd+=1
            s.event("camera",foil.p,foil.id)
