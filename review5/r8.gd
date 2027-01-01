extends "r2.gd"
func _initialize():
    for n in range(49,57):
        var r=delivery(n)
        var s=r.s
        var st=s.show
        var m=replay(n,Second.commands(n))
        var b=m.show
        check(m.won and s.events!=m.events,"different second feature %d"%n)
        var z=replay(n,r.plans)
        check(s.photo()==z.photo() and s.events==z.events,"exact replay including props %d"%n)
        check(s.report().stars.count(true)==3 and s.report().special,"all stamps %d"%n)
        for i in r.plans.size():
            for fraction in [.0,.5]:
                var part=r.plans.duplicate()
                var end=part[i].size()
                part[i]=part[i].slice(0,roundi(end*fraction))
                for t in end+120-part[i].size():part[i].append(S.command())
                check(not replay(n,part).won,"%d actor %d needed beyond %.1f"%[n,i,fraction])
        match n:
            49:
                check(st.bounce>=0 and st.cushion==st.fold and st.soup==0,"bouquet replaces the napkin")
                check(m.actors.size()==2 and b.soup==0,"short dry route")
            50:
                check(st.shared==3 and st.boarded==3 and st.team,"one flour print survives three birds")
                check(m.actors.size()==1 and b.boarded==0 and b.filled==3,"low basket catches ducks before boarding")
            51:
                check(st.both and st.saved==st.sprayer and st.crashes==1,"reversed jet and hot seal")
                check(m.actors.size()==2 and b.sprayer<0,"hand thrown ears")
            52:
                check(st.done and st.pianist==st.saved and st.waste==0,"reach the unwinding film")
                check(b.shelter and b.shade>=39 and b.draft,"recover the plate under an awning")
            53:
                check(st.shipper==2 and st.brake==st.started and st.ebb and st.driver==0 and st.touch>st.crossed,"two strokes and ebb tide")
                check(b.surged>0 and b.shipper<0 and b.crossed>0 and not b.seated and m.passes==2 and m.winner==2,"a double crest and two live catches bypass the forklift")
                var extra=preload("res://routes.gd").new()
                extra.recording=true
                extra.capture_movie=false
                extra.begin(53)
                preload("corners.gd").solve(extra,53,60)
                var c=extra.s.show
                check(extra.s.won and c.driver<0 and c.people.size()>=5 and c.brake>=0 and c.crossed>0 and c.shipper>=0,"a swimming lesson replaces the crane")
            54:
                check(st.escaped and st.team and st.rob==0,"skid to a halt and slip the gold button")
                var slow=preload("res://routes.gd").new()
                slow.recording=true
                slow.capture_movie=false
                slow.begin(54)
                preload("res://routes_fauna.gd")._courier(slow,0,true)
                check(slow.s.won and slow.s.show.team and slow.s.show.through,"a silk tassel dislodges a slow delivery")
                check(b.pop>0 and b.swaps==1 and b.rob==0 and b.riding<.1 and m.actors.size()==2 and m.winner==0,"the mirror ricochets the coin and the fox inherits the decoy")
                var alone=replay(n,[Second.commands(54)[0]])
                check(alone.show.rob==1 and not alone.won,"removing the fox gives the button back to the bird")
            55:
                check(st.waltz and st.stood and st.back>st.start and st.brake>st.back and st.shock<4.24,"counter jet brakes the collision")
                check(not b.waltz and b.kick<0 and b.press>0 and b.bridge,"slow boat assembles both halves first")
            56:
                check(st.notes==[0,1,2,3] and st.crews.size()==4 and st.flyer==5 and s.winner==0,"four uphill strokes and a moving trough")
                check(b.snaps==2 and b.skips==2 and m.winner==0,"sling to sling across the two middle segments")
                for j in range(1,5):
                    var modified=r.plans.duplicate(true)
                    for cmd in modified[j]:cmd.toss=false
                    var short=replay(n,modified)
                    check(not short.won and short.show.peak<j+.06,"releasing pole %d misses the next crest"%j)
    print("REGRESSION R8 ",errors)
    quit(1 if errors else 0)
