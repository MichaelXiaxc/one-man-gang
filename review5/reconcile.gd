extends SceneTree
## Independent cut list produced from the shipping project's actual inputs.
## The separate Python checker compares these identities to the capture logs.
const S=preload("res://sim.gd")
const L=preload("res://lineup.gd")
const R=preload("res://routes.gd")
const B=preload("res://second_bill.gd")
func _initialize():
    var data={}
    for n in L.ORDER:
        var r=R.new()
        r.recording=true
        r.capture_movie=false
        if not r.solve(n):
            print("FAIL ",n,r.errors)
            quit(1)
            return
        for v in ["A","B"]:
            var commands=r.plans if v=="A" else B.commands(n)
            var join=[]
            var rounds=[]
            var sim
            for take in commands:
                sim=S.new(n,join.duplicate())
                var presses=[]
                var held=-1
                for c in take:
                    var target=sim.nearest(sim.me()) if c.use else ""
                    if c.hold and held<0:held=sim.tick
                    if not c.hold and held>=0:
                        if sim.tick-held>=14:presses.append([sim.tick,"松开 E",""])
                        held=-1
                    for item in [["use","E"],["ram","空格"],["toss","F"]]:
                        if c.get(item[0],false):presses.append([sim.tick,item[1],target])
                    sim.step(c)
                if rounds.size()+1<commands.size():
                    presses.append([sim.tick,"E + R" if held>=0 else "R",""])
                var events=[]
                for item in sim.events:events.append([item.t,item.id,item.tag,item.text])
                rounds.append({"events":events,"buttons":presses,"ticks":sim.tick,"caught":sim.me().caught})
                join.append(sim.tape)
            if not sim.won:
                print("FAIL no win ",n,v)
                quit(1)
                return
            data[("%02d"%L.number(n))+v]={"source_id":n,"summary":sim.report(),"rounds":rounds,"name":S.TITLE[n],"winner":sim.winner+1,"win_tick":sim.tick-1}
        if L.number(n)%10==0:print("reference ",L.number(n))
    var file=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
    file.store_string(JSON.stringify(data))
    file.close()
    print("Live data from ",data.size()," screenings")
    quit()
