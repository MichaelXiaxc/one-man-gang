extends SceneTree
## Street input-only regression suite. Usage (from the workspace)
## godot --headless --path Street --script <absolute path> -- 13 14 15 16 sweep
## Without numbers all currently defined levels run. No actor or world edits,
## no save access, no game UI, and no partial-tape replacement during playback.
const Routes=preload("res://routes.gd")
const Sim=preload("res://sim.gd")
const OFFSETS=[-120,-90,-60,-30,-15,0,15,30,60,90,120]
var plans=[]
var level=1
var errors=0
var verbose=false

func _initialize():
    var args=OS.get_cmdline_user_args()
    var selected=[]
    for arg in args:
        if arg.is_valid_int():selected.append(int(arg))
    if selected.is_empty():selected=range(1,Sim.TITLE.size())
    verbose=args.has("trace")
    for n in selected:
        if n<=0 or n>=Sim.TITLE.size():
            print("UNDEFINED ",n)
            errors+=1
            continue
        check_case(n,args.has("sweep"))
    print("REGRESSION FAILURES ",errors)
    quit(mini(errors,1))

func run_inputs(index=-1,alternate=[],skip=false):
    var tapes=[]
    var s
    for i in plans.size():
        if i==index and skip:continue
        # Rebuild every subsequent round from player commands, including any
        # changed E targets caused by the altered recording.
        s=Sim.new(level,tapes.duplicate())
        var keys=alternate if i==index else plans[i]
        for c in keys:
            if s.timed_out or s.won:break
            s.step(c)
        if i+1==plans.size() or s.won or s.locked or s.tape.size()<3:return s
        tapes.append(s.tape)
    return s

func outcome(s):
    if s.won:return "SPECIAL" if s.report().special else "WIN"
    if s.me().caught:return "CAUGHT"
    if s.timed_out:return "TIMEOUT"
    var last=s.events.back() if not s.events.is_empty() else null
    if last==null:return "NONE"
    return "%s@%d"%[last.tag,last.t]

func describe(keys):
    var marks=[]
    for i in keys.size():
        var c=keys[i]
        var name=""
        if c.use:name="E"
        if c.ram:name="push"
        if c.toss:name="F"
        if name!="":marks.append("%s%d"%[name,i])
    return " ".join(marks) if marks.size() else "move only"

func has_action(c):
    return c.d!=Vector2.ZERO or c.use or c.ram or c.toss

func shift_suffix(keys,at,offset):
    var prefix=keys.slice(0,at+mini(offset,0))
    for k in maxi(offset,0):prefix.append(keys[at-1])
    prefix.append_array(keys.slice(at))
    return prefix

func sweep(id,keys):
    var idle=0
    var prev=false
    for t in keys.size():
        var c=keys[t]
        var changed=c.hold!=prev
        if has_action(c) or changed:
            if t>0 and (idle>=30 or c.toss or c.ram):
                var what="F" if c.toss else "push" if c.ram else "E" if c.use else "release" if changed else "move"
                var results=[]
                for offset in OFFSETS:
                    if offset< -idle:continue
                    if offset>0 and idle==0:
                        var delayed=keys.slice(0,t)
                        for k in offset:delayed.append(Sim.command(Vector2.ZERO,false,false,prev))
                        delayed.append_array(keys.slice(t))
                        results.append("%+d=%s"%[offset,outcome(run_inputs(id,delayed))])
                    else:
                        results.append("%+d=%s"%[offset,outcome(run_inputs(id,shift_suffix(keys,t,offset)))])
                print("SHIFT %02d.%d %s@%d wait=%d  "%[level,id+1,what,t,idle]," ".join(results))
            idle=0
        else:idle+=1
        prev=c.hold

func check_case(n,include_timing):
    level=n
    var r=Routes.new()
    r.recording=true
    if not r.solve(n):
        print("ROUTE FAILED ",n," ",r.errors)
        errors+=1
        return
    plans=r.plans
    var s=run_inputs()
    if not s.won or s.events!=r.s.events or s.photo()!=r.s.photo():
        print("REPLAY DIVERGED ",n," ",outcome(s))
        errors+=1
        return
    print("CASE %02d %s  actors=%d  win=%d  %s  duration=%s"%[n,Sim.TITLE[n],plans.size(),s.tick-1,outcome(s),str(plans.map(func(p):return p.size()))])
    if verbose:print("EVENTS ",s.events.map(func(e):return "%d %s/%d %s"%[e.t,e.tag,e.id+1,e.text]))
    for i in plans.size()-1:
        var absent=run_inputs(i,[],true)
        print("OMIT %02d.%d  %s  %s"%[n,i+1,outcome(absent),describe(plans[i])])
        if absent.won:print("CHECK REDUNDANCY ",n,".",i+1)
        if include_timing:sweep(i,plans[i])
