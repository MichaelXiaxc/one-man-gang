extends SceneTree
const S=preload("res://sim.gd")
const R=preload("res://routes.gd")
const Second=preload("res://second_bill.gd")
const Draft=preload("../playtest/00-press/keys.gd")
var errors=0
func check(result,tag):
    print("PASS " if result else "FAIL ",tag)
    errors+=int(not result)

func delivery(n):
    var r=R.new()
    r.recording=true
    r.capture_movie=false
    check(r.solve(n),"live solve "+str(n))
    return r

func replay(n,plans):
    var old=[]
    var s
    for take in plans:
        s=S.new(n,old.duplicate())
        for c in take:s.step(c)
        old.append(s.tape)
    return s

func _initialize():
    var r=delivery(1)
    var s=S.new(1,r.old.duplicate())
    for c in r.plans.back():
        if s.actors[1].dash and s.actors[1].p.distance_to(S.VAN)<1.44:break
        s.step(c)
    check(not s.at_van(s.actors[1]) and s.nearest(s.actors[1])=="ramp","last stride is not a completed handoff")
    r=delivery(7)
    var single=replay(7,[r.plans[-1]])
    check(r.s.won and r.s.show.foil==0 and r.s.show.misses==0 and r.s.passes==1 and not r.s.events.any(func(e):return e.tag=="cart"),"footsteps lead the camera, same runner intercepts the record")
    check(not single.won and single.show.misses>=1 and single.events.any(func(e):return e.tag=="shutter"),"the same theft is photographed without the decoy")
    s=replay(7,Second.commands(7))
    check(s.won and s.events.any(func(e):return e.tag=="cart") and s.actors.size()==1,"timing the gong and a self-pass works too")
    r=delivery(9)
    s=replay(9,[r.plans.back().slice(0,191)])
    for j in 48:s.step(S.command())
    check(s.show.burnt==1 and s.me().fallen>0 and s.items.loot.owner<0,"holding a hot ingot too long makes the actor drop it")
    check(r.s.show.wet and r.s.show.burnt==0 and r.s.passes==2 and r.s.show.touched.size()==2,"two passes into the cooling trough")
    s=replay(9,Second.commands(9))
    check(s.won and s.actors.size()==1 and s.show.wet and s.show.burnt==0,"an accurate diagonal quench is also possible")
    r=delivery(10)
    s=replay(10,[r.plans[1]])
    check(s.broken and s.show.chipped and not s.won,"unattended safe breaks its axle")
    s=replay(10,[r.plans[0]])
    check(not s.won and not s.broken and s.show.puller==-1,"cart and passenger alone can't stretch the cable")
    check(r.s.show.carted and not r.s.show.chipped and r.s.show.puller==1 and r.s.show.snag==0 and r.s.car.loaded,"snagged, stopped, loaded and delivered")
    s=replay(10,Second.commands(10))
    check(s.won and not s.show.carted and s.show.snag==1 and not s.car.loaded,"bracing the runaway by hand is viable")
    r=delivery(11)
    check(r.s.report().escaped==2 and r.s.passes==2 and r.s.winner==0 and r.s.show.rescuers==[1,0],"both partners rescue the other from a clock strike")
    check(r.s.events.filter(func(e):return e.tag=="ratchet").size()==2 and not r.s.events.any(func(e):return e.tag=="diverge"),"the two chimes are reconciled with the earlier unpin")
    s=replay(11,Second.commands(11))
    check(s.won and s.show.air_pick==2 and not s.report().stars[2],"solo catches two suspended throws but cannot claim the duet")
    r=delivery(4)
    check(r.s.report().escaped==2 and r.s.show.vaults==1 and r.s.relay and r.s.winner==0,"one pair of shoulders, same receiver")
    s=S.new(4)
    var start=s.items.loot.p
    for j in 434:s.step(S.command())
    check(s.items.loot.p.distance_to(start)<.0001,"a circuit returns unattached mail to the same slat")
    s=replay(4,Second.commands(4))
    check(s.won and s.show.vaults==0 and s.actors.size()==1 and not s.report().stars[2],"the rear aisle is the solo route")
    r=delivery(5)
    check(r.s.show.impact>8 and r.s.passes>=3 and r.s.report().escaped==3 and r.s.report().special,"three gloves keep the diamond aloft")
    s=replay(5,Second.commands(5))
    check(s.won and s.passes>=2 and s.report().special and s.actors.size()==2,"a strong off-centre launch works with two")
    r=delivery(12)
    check(r.s.locked and r.s.late_source==0 and r.s.tape.size()==r.s.power_at+1 and r.s.report().escaped==2,"operator gets a second duty after blackout")
    r=delivery(13)
    s=replay(13,r.plans.slice(0,2))
    for j in 120:s.step(S.command())
    check(not s.won and s.show.cat!=7 and s.show.cat_chase>=0,"a missing patrol opens an escape to the cat")
    check(r.s.show.catcher==r.s.winner and r.s.items.cart.src==r.s.winner and r.s.report().escaped==3,"the blocker catches the redirected cat")
    r=delivery(14)
    check(r.s.show.bends>=4 and r.s.show.held_ticks>810 and r.s.damage==0,"duet across four bends")
    for mode in [141,142]:
        s=replay(14,Draft.decode(mode))
        check(s.damage>0 and not s.report().special,"five single-frame taps cannot restore the load "+str(mode))
    r=delivery(15)
    check(r.s.events.any(func(e):return e.tag=="car" and e.id!=r.s.winner) and r.s.show.rolling and r.s.passes>0 and r.s.report().escaped==3,"a flying catch followed by a driver swap")
    r=delivery(16)
    var id=r.s.winner
    var event=r.s.tapes[id][r.s.tick-1]
    check(id==0 and event.use and event.target=="park" and r.s.report().escaped==6,"the very same E parks an empty truck or unloads in the final take")
    print("Failures ",errors)
    quit(errors)
