extends SceneTree
## Local success tolerance about the scripted throws and truck departure.
## Re-run from full command recordings. Only the length of one stationary wait changes.
const Routes=preload("res://routes.gd")
const Sim=preload("res://sim.gd")
var r
var n
var original=[]
var changed
var at
var tested={}
func trial(delta):
    if tested.has(delta):return tested[delta]
    var prior=r.s.tapes.slice(0,changed)
    var s
    for i in range(changed,original.size()):
        var keys=original[i]
        s=Sim.new(n,prior.duplicate())
        if i==changed:
            var edited=keys.slice(0,at+mini(delta,0))
            for k in maxi(delta,0):edited.append(Sim.command())
            edited.append_array(keys.slice(at))
            keys=edited
        for c in keys:
            if s.timed_out or s.won:break
            s.step(c)
        prior.append(s.tape)
    tested[delta]=s.won
    return s.won
func edge(signum,cap):
    var lo=0
    var hi=cap
    if trial(hi*signum):return hi*signum
    while hi>lo+1:
        var x=floori((lo+hi)*.5)
        if trial(x*signum):lo=x
        else:hi=x
    return lo*signum
func profile(id,trigger,what):
    at=trigger
    changed=id
    tested={}
    var slack=0
    while at-slack>0 and original[id][at-slack-1]==Sim.command():
        slack+=1
    if slack==0:return
    if not trial(0):
        push_error("Baseline input did not reproduce a win")
        return
    var lo=edge(-1,mini(slack,180))
    var hi=edge(1,180)
    print("%02d.%d %s @%d   %d...%d   %.2f..%.2f s    shifts %+d..%+d   samples=%d"%[n,id+1,what,at,at+lo,at+hi,(at+lo)/60.,(at+hi)/60.,lo,hi,tested.size()])
func _initialize():
    for level in [15,16]:
        if not OS.get_cmdline_user_args().is_empty() and not OS.get_cmdline_user_args().has(str(level)):continue
        n=level
        r=Routes.new()
        r.recording=true
        if not r.solve(n):quit(1);return
        original=r.plans
        for i in original.size():
            var tape=original[i]
            var drive=false
            for j in tape.size():
                var c=tape[j]
                if c.toss:profile(i,j,"F")
                if i==original.size()-1:
                    if c.use:drive=true
                    if drive and c.d!=Vector2.ZERO:
                        profile(i,j,"car")
                        break
    quit()
