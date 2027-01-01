extends "r2.gd"
const Geo=preload("res://drumline.gd")
const Wind=preload("res://linekite.gd")

func _initialize():
    for n in range(35,41):
        var r=delivery(n)
        var s=r.s
        var m=replay(n,Second.commands(n))
        check(m.won and s.events!=m.events,"different second cut %d"%n)
        var st=s.show
        var b=m.show
        var z=replay(n,r.plans)
        check(s.photo()==z.photo() and s.events==z.events,"exact replay including transient physics %d"%n)
        check(s.report().stars.count(true)==3 and s.report().special,"all stamps %d"%n)
        match n:
            35:
                check(st.driver==1 and st.catcher==0 and st.pops>0 and st.shards==0,"rain drives the same surface, bend then rebound")
                check(b.pops==1 and b.hard>0 and b.driver<0 and b.catcher==0,"hard side of the canopy")
                var trial=replay(n,[r.plans[0]])
                check(trial.show.shards==1 and not trial.won,"ball breaks without a landing")
            36:
                check(st.hit_cart and st.striker==st.star and s.passes==2 and st.sink==0,"coin out of porcelain, gavel then return to sender")
                check(b.press=="east" and not b.hit_cart and b.blow<0,"eastern bumper")
                var trial=replay(n,[r.plans[0]])
                check(trial.show.press=="west" and trial.show.sale==3 and trial.items.loot.vel.x<0.,"western bumper kicks the medal uphill then gravity reverses it")
            37:
                check(st.hit<=1 and st.max_swing>.5 and s.passes==1 and st.saver==1 and st.skew<4.,"damped moving cradle and a throw back")
                check(b.lifter<0 and b.lifted==0,"stationary cushion")
            38:
                check(st.twin and st.climbers.size()>=2 and st.take==2 and st.caught_at>=0,"middle hand, spool and guide post")
                check(b.twin and b.pullers.size()==2 and not m.report().stars[2],"end to end")
                _reverse(r)
            39:
                check(st.parasols.size()==2 and st.clouds.size()==2 and st.valley>.2 and not st.rim,"shade relay across lower garden")
                check(b.rim and b.chain==1 and b.parasols.size()==1 and b.clouds.size()==2 and b.relay!=b.carrier,"switch jobs at the pergola")
                var trial=replay(n,[r.plans[-1]])
                check(trial.show.ruin>=1 and not trial.won,"no cover, melted")
            40:
                var early=replay(n,[r.plans[0]])
                var e=early.events.filter(func(x):return x.tag=="throw")
                var later=s.events.filter(func(x):return x.tag=="throw" and x.id==0)
                check(st.got==1 and st.score==0 and st.delivery==1 and st.miss==0,"the old throw is repurposed for the crown")
                check(early.show.miss==1 and e.size()==1 and e[0].text=="bag" and later.size()==1 and later[0].text=="loot" and later[0].t==e[0].t,"wrong case on first take, same launch time on second")
                check(b.got<0 and b.bowled>=0 and b.fly_at.x>-3. and b.score==0,"missed luggage collides with the moving case")
    print("GALE issues ",errors)
    quit(int(errors>0))
func _reverse(r):
    var s=S.new(38)
    var a=s.me()
    var peak=0.
    var contacts=0
    var inside=0
    var flicker=0
    for i in 226:
        var old=s.show.full
        s.step(r.plans[0][i])
        var q=s.show.string
        peak=maxf(peak,s.show.full)
        contacts=maxi(contacts,q.size())
        if absf(s.show.full-old)>.24:flicker+=1
        for j in range(1,q.size()):
            for center in Wind.POSTS:
                if Geo._closest(q[j-1].p,q[j].p,center).distance_to(center)<Wind.RADIUS-.008:inside+=1
    check(contacts>12 and peak>20. and inside==0 and flicker==0,"a continuous line never cuts through the drum")
    for i in range(225,55,-1):
        s.step(S.command(-r.plans[0][i].d,true,false,true))
    check(s.show.string.size()==2 and s.show.full<14.1,"actual reverse walk uncoils the same route")
