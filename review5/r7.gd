extends "r2.gd"

func _initialize():
    for n in range(41,49):
        var r=delivery(n)
        var s=r.s
        var m=replay(n,Second.commands(n))
        check(m.won and s.events!=m.events,"different second cut %d"%n)
        var st=s.show
        var b=m.show
        var z=replay(n,r.plans)
        check(s.photo()==z.photo() and s.events==z.events,"exact replay including transient physics %d"%n)
        check(s.report().stars.count(true)==3 and s.report().special,"all stamps %d"%n)
        for i in r.plans.size():
            var part=r.plans.duplicate()
            var end=part[i].size()
            part[i]=part[i].slice(0,roundi(end*.5))
            for t in end+120-part[i].size():part[i].append(S.command())
            check(not replay(n,part).won,"%d actor %d contributes after midway"%[n,i])
        match n:
            41:
                check(st.fed>4. and st.guide==0 and st.reel==1 and st.bank_lift==1,"the reflection can switch from raft to hand")
                check(b.sail==0. and b.reel==-1 and b.soaked==0 and b.shore>2. and b.paddle!=b.ink,"fishing dry from the shore")
            42:
                check(st.climb>.69 and st.turns==0 and st.fly!=st.tea,"thread the movable updraft")
                check(b.turns and b.climb==0. and b.tea<0,"a windsock instead of tea")
            43:
                check(st.shifts==1 and st.duel==0 and st.rich!=st.released_by,"one switch before levering the brim")
                check(b.duel==1,"two hats collide in the alternate cut")
            44:
                check(st.troupe.size()==3 and st.unhook and st.lifted>3.8 and st.jam==0 and st.packed==0 and s.passes==1,"guide the belly clear of the drums")
                check(b.unhook==0 and b.porters.size()==0 and b.troupe.size()==2,"two can thread a different opening")
            45:
                check(st.riding>7. and st.seated and st.hops==2 and st.driver_id!=st.guide_id,"the moving cart is a stepping stone")
                check(not b.seated and b.hops==3 and b.riding==0.,"a grazing route along the steps")
            46:
                check(st.together==57 and st.artist!=st.caster and st.dry_count==0,"every strip pressed by two hands")
                check(b.together==0 and b.artist==b.caster and b.dry_count==0,"a spring can do the other half")
            47:
                check(st.launches and st.server==0 and st.catch_id==1 and st.baker==2 and st.glaze>4.5,"release the top, catch it twice, then top the moving cake")
                check(b.launches==0 and b.catch_id<0 and m.tick>s.tick,"slow corner keeps the layers together")
            48:
                check(st.turns and st.hull and st.plash and st.tenders==[0,2] and not st.airlift,"reel to wake to splash to silk")
                check(b.airlift and not b.turns and b.hull==0 and b.splash<0 and m.car.loaded,"a straight pull allows a moving boat to catch the lamp")
                var a=S.new(n)
                for cmd in r.plans[0]:a.step(cmd)
                check(a.show.lotus==2 and a.items.loot.fixed and not a.show.net,"a free fall will float in the lake")
    print("LUNA issues ",errors)
    quit(int(errors>0))
