extends SceneTree
## Interfere with a recorded accomplice after the midpoint, without
## changing any of the other controls. Only observation, no scene edits.
const S=preload("res://sim.gd")
const R=preload("res://routes.gd")
const Line=preload("res://lineup.gd")
const B=preload("res://second_bill.gd")
func _initialize():
    var count=0
    var free=0
    var over=0
    for n in Line.ORDER:
        var r=R.new()
        r.recording=true
        r.capture_movie=false
        r.solve(n)
        var s=r.s
        var label=Line.number(n)
        var controls=r.plans
        var required=0
        var code=[]
        for j in controls.size()-1:
            count+=1
            var c=controls[j]
            var until=mini(c.size(),s.tick)
            var effect=[]
            for part in [0.,.5]:
                var cut=floori(until*part)
                var ts=r.old.duplicate()
                ts[j]=ts[j].slice(0,cut)
                ts[j].append(S.command())
                var v=S.new(n,ts)
                for key in controls[-1]:v.step(key)
                if not v.won:effect.append("BLOCKED")
                elif v.report().stars.count(true)<3:
                    if v.report().stars[2]==false:effect.append("TEAM")
                    elif not v.report().stars[1]:effect.append("DAMAGE")
                    else:effect.append("EXIT")
                else:effect.append("PASS")
            if effect[0]=="BLOCKED":required+=1
            if effect[0]!="BLOCKED":free+=1
            if effect[1]!="BLOCKED":over+=1
            var last=0
            var idle=0
            var longest=0
            var prev=Vector2.ZERO
            for k in until:
                var q=c[k]
                if q.use or q.ram or q.toss or q.d.length()>0.01 or q.hold:
                    last=k
                    idle=0
                else:
                    idle+=1
                    longest=maxi(longest,idle)
                prev=q.d
            code.append("%d %s|%s end%.1f/%.1f wait%.1f"%[j+1,effect[0],effect[1],last/60.,s.tick/60.,longest/60.])
        print("%02d [%02d] %d/%d "%[label,n,required,controls.size()-1],", ".join(code))
    print("END ",count," full cut still wins ",free," half cut still wins ",over)
    quit()
