extends SceneTree
## For tests only. Start all attempts from zero with different deliberate inputs.
## The game has no timeline editor, actor chooser or tape splicing controls.
const Routes=preload("res://routes.gd")
const Sim=preload("res://sim.gd")
var errors=0
var cases=0

func play(n,plans,idx,alternate):
    var old=[]
    for i in plans.size():
        var s=Sim.new(n,old.duplicate())
        var cmds=alternate if i==idx else plans[i]
        for c in cmds:
            s.step(c)
        if i==plans.size()-1 or s.won:return s
        old.append(s.tape)
    return null

func check(ok,msg):
    if not ok: errors+=1
    print("PASS " if ok else "FAIL ",msg)

func _initialize():
    var trims={
        13:[[155,"after boost, stay at wall instead of guarding west"],[260,"wait at rear wall, no chase"],[320,"cart blocks east but nobody blocks fork"]],
        14:[[612,"hold at initial point instead of walking west"],[940,"hold at initial point instead of walking east"],[1173,"no help at third turn"],[1376,"no help on final stretch"]],
        15:[[200,"end after boost, omit bell"],[535,"no shot into truck"],[485,"no parcel handoff"],[315,"no cart push"]],
        16:[[230,"no departure bell"],[815,"no shot after second boost"],[760,"no rightward pass"],[705,"no downward pass"],[650,"no leftward pass"]]
    }
    for n in [13,14,15,16]:
        var r=Routes.new()
        r.recording=true
        check(r.solve(n) and r.s.report().special and r.s.report().escaped==r.plans.size() and r.s.report().stars.count(true)==3,"official "+str(n))
        for i in trims[n].size():
            var setting=trims[n][i]
            var s=play(n,r.plans,i,r.plans[i].slice(0,setting[0]))
            check(not s.won,"%02d.%d %s | cat=%d, helpers=%d, passes=%d, rolling=%s, damage=%d"%[n,i+1,setting[1],s.show.cat,s.show.help_ids.size(),s.passes,s.show.rolling,s.damage])
            cases+=1
        var last=r.plans.size()-1
        var undone=play(n,r.plans,last,r.plans[last].slice(0,-1))
        check(not undone.won and undone.can_deliver(undone.me()),"handoff withheld "+str(n))
        for q in 25:undone.step(Sim.command())
        check(not undone.won and undone.can_deliver(undone.me()),"no automatic win "+str(n))
        undone.step(Sim.command(Vector2.ZERO,false,true,true))
        check(undone.won,"new E delivers "+str(n))
        if n>=15:
            var departure=480 if n==15 else 790
            var window=Vector2i(-9,19 if n==15 else 20)
            for delta in [-40,-12,-10,-9,0,12,window.y,window.y+1,40]:
                var rerun=r.plans[last].slice(0,departure+mini(delta,0))
                for k in maxi(0,delta):rerun.append(Sim.command())
                rerun.append_array(r.plans[last].slice(departure))
                var s=play(n,r.plans,last,rerun)
                check(s.won==(delta>=window.x and delta<=window.y),"driver %d offset %+d | rolling=%s, win=%s"%[n,delta,s.show.rolling,s.won])
    print("Tests of subsequent actions ",cases," | failures ",errors)
    quit(1 if errors else 0)
