extends "r2.gd"
const Paths=preload("corners.gd")

func _initialize():
    for n in range(29,35):
        var r=delivery(n)
        var s=r.s
        var alt_r=R.new()
        alt_r.recording=true
        alt_r.capture_movie=false
        alt_r.begin(n)
        Paths.solve(alt_r,n)
        var alt=alt_r.s
        check(s.report().stars.count(true)==3 and s.report().special,"case %d gold run"%n)
        check(alt.won and alt.events!=s.events,"case %d different finish"%n)
        var z=replay(n,r.plans)
        check(z.photo()==s.photo() and z.events==s.events,"exact resimulation after a rewind %d"%n)
        var st=s.show
        var b=alt.show
        match n:
            29:
                check(st.sunk>0 and st.pilot!=st.catcher and not st.spilled,"displacement in two baths and catching at the outlet")
                check(b.catcher<0 or b.catcher==b.pilot,"the other side of the basin works without a catch")
            30:
                check(st.changes>=1 and st.rolling and st.mailed and st.postman!=s.car.driver,"take the helm while a passenger makes the throw")
                check(b.changes==0 and not b.mailed,"the hull also drifts to the pier unaided")
            31:
                check(st.heavy.size() and not st.heavy.has(st.captured) and not st.held,"three bodies, one angular momentum")
                check(b.held,"the spindle can be stalled instead")
            32:
                check(st.filled==3 and st.paddled>2.23 and st.guides.size()==2 and st.chain,"food on a moving deck, two sets of footprints")
                check(b.filled==3 and b.paddled<.01 and b.guides.size()==1,"a dry walk around the pond")
                var prior=r.old.duplicate(true)
                prior[0][523]=S.command(Vector2.ZERO,false,false,false,true)
                z=S.new(32,prior)
                var bird=""
                for j in 531:
                    z.step(r.plans[-1][j])
                    if j==520:
                        for key in ["gold","peach","custard"]:
                            if z.items[key].hopping>=0:bird=key
                check(bird!="" and z.items.loot.air>0 and z.show.filled==0 and z.items[bird].hopping<0 and not z.items[bird].hidden,"pull the basket away during a hop, the duck lands on its feet")
                var dry=S.new(32)
                dry.actors[0].p=Vector2(-1.5,4.06)
                dry.step(S.command(Vector2.LEFT))
                var powder=dry.me().powder
                dry.actors[0].p=Vector2(1.,1.)
                dry.step(S.command(Vector2.LEFT))
                check(powder>0 and dry.me().powder==0 and dry.show.splash>=0,"water washes the boots")
            33:
                check(st.poles.size()==2 and st.towed>8. and st.mouth==0 and st.caught==0 and st.chips==0,"induction, slide under a motor, original actor catches the key")
                check(b.mouth==1 and b.towed==0. and b.chips==0,"one magnet takes the northern passages")
                var clear=S.new(33)
                clear.me().p=clear.items.loot.p
                clear.step(S.command(Vector2.ZERO,false,true,true))
                check(clear.me().hand=="" and clear.items.loot.fixed,"the glass is solid")
            34:
                check(st.craft>=2 and st.shot==2 and st.sources.size()==3 and st.kicked==0 and s.passes==2,"pass the first cask, crest, counter-wave, home run")
                check(b.craft==0 and b.shot==1 and b.kicked==0 and b.ramp==st.ramp,"one rolled cask from the north, same launch ramp")
                var pool=S.new(34)
                var p=pool.items.loot.p
                pool.rule._new(pool,p-Vector2.RIGHT*3.,Vector2.ZERO,6.,0,true)
                for j in 13:pool.step(S.command())
                check(pool.items.loot.p.is_equal_approx(p) and not pool.show.impacts.size(),"a wave needs travel time")
                for j in 16:pool.step(S.command())
                check(pool.items.loot.p.x>p.x and pool.show.impacts.size()==1,"one circle applies a single impulse")
    print("R5 physics failures=",errors)
    quit(1 if errors else 0)
