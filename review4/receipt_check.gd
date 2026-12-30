extends SceneTree
## Independent, headless, read-only replay from the current source. Compare
## all event and interaction ticks with the movie receipts using recheck.py.
const Routes=preload("res://routes.gd")
const Sim=preload("res://sim.gd")
func _initialize():
    for n in range(1,17):
        var route=Routes.new()
        route.recording=true
        if not route.solve(n):
            quit(1)
            return
        var report={"id":n,"name":Sim.TITLE[n],"limit":Sim.TIME[n],"notes":Routes.NOTES[n],"rounds":[]}
        var tapes=[]
        for i in route.plans.size():
            var s=Sim.new(n,tapes.duplicate())
            var buttons=[]
            var events=[]
            var keys=route.plans[i]
            var hold=-1
            var driving=false
            for t in keys.size():
                var c=keys[t]
                var move=c.d
                var d="A" if move.x<0 else "D" if move.x>0 else "W" if move.y<0 else "S"
                if n==14 and c.hold and move!=Vector2.ZERO and (t==0 or keys[t-1].d==Vector2.ZERO):
                    buttons.append([t,"E + "+d,"support"])
                if s.me().ride and s.car.driver==i and not driving and move!=Vector2.ZERO:
                    buttons.append([t,d+" 发车","drive"])
                    driving=true
                if c.hold:
                    if hold<0:hold=t
                else:
                    if hold>=0 and t>=hold+14:buttons.append([t,"松开 E",""])
                    hold=-1
                var target=s.nearest(s.me()) if c.use else ""
                if c.use:buttons.append([t,"E",target])
                if c.ram:buttons.append([t,"空格",target])
                if c.toss:buttons.append([t,"F",target])
                s.step(c)
            if i<route.plans.size()-1:
                buttons.append([s.tick,"E + R" if keys.back().hold else "R",""])
                tapes.append(s.tape)
            else:
                if not s.won or s.photo()!=route.s.photo() or s.events!=route.s.events:
                    quit(1)
                    return
                report.summary=s.report()
                report.winner=s.winner+1
                report.win_tick=s.tick-1
            for e in s.events:events.append([e.t,e.tag,e.id,e.text])
            report.rounds.append({"id":i+1,"mask":Sim.MASKS[i%6],"ticks":s.tick,"caught":s.me().caught,"events":events,"buttons":buttons})
        print("S4_VERIFY ",JSON.stringify(report))
    quit()
