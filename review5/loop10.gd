extends SceneTree
## Re-enact the raw tape ten times per take. Compare to a separate
## reference at every 60 Hz tick. The input array is immutable throughout.
const R=preload("res://routes.gd")
const S=preload("res://sim.gd")
const L=preload("res://lineup.gd")
const B=preload("res://second_bill.gd")
const REPEATS=10
var frames=0
var takes=0
var releases=0
var errors=0
func _initialize():
    var args=OS.get_cmdline_user_args()
    for n in L.ORDER:
        if not args.is_empty() and not args.has(str(n)):continue
        var r=R.new()
        r.recording=true
        r.capture_movie=false
        if not r.solve(n):
            print("FAIL plan ",n," ",r.errors)
            quit(1)
            return
        if not repetition(n,r.plans,"A") or not repetition(n,B.commands(n),"B"):
            quit(1)
            return
    print("FINISHED 10x | screenings=%d takes=%d replayed=%d checked_frames=%d errors=%d"%[releases,takes,takes*REPEATS,frames,errors])
    quit(1 if errors else 0)
func fault(n,tag,index,i,tick,what):
    errors+=1
    print("FAIL ",L.number(n),tag," take ",index+1," repeat ",i," tick ",tick," ",what)
    return false
func repetition(n,inputs,tag):
    var previous=[]
    for rep in REPEATS+1:previous.append([])
    var done=null
    for index in inputs.size():
        var route=inputs[index]
        var photos=[]
        var actual=[]
        var expected=[]
        var reference=null
        for rep in REPEATS+1:
            var s=S.new(n,previous[rep].duplicate())
            for j in route.size():
                s.step(route[j])
                if rep==0:
                    photos.append(s.photo())
                    continue
                var baseline=photos[j]
                var now=s.photo()
                if baseline!=now:
                    var mismatches=[]
                    for key in baseline:
                        if baseline[key]!=now[key]:mismatches.append(key)
                    return fault(n,tag,index,rep,j,str("world ",mismatches))
                frames+=1
            if rep==0:
                expected=s.events.duplicate(true)
                reference=s
                done=s
            else:
                if s.events!=expected:return fault(n,tag,index,rep,s.tick,"events")
                if s.tape!=reference.tape:return fault(n,tag,index,rep,s.tick,"tape")
                if s.won!=reference.won or s.timed_out!=reference.timed_out:return fault(n,tag,index,rep,s.tick,"end")
                if s.report()!=reference.report():return fault(n,tag,index,rep,s.tick,"report")
            previous[rep].append(s.tape)
            actual.append(s.tick)
        takes+=1
    if done==null or not done.won:return fault(n,tag,0,0,0,"no win")
    var ev=done.events
    if ev[-2].tag!="handoff" or ev[-1].tag!="win" or ev[-1].id!=ev[-2].id:return fault(n,tag,-1,0,0,"no handoff")
    releases+=1
    print("PASS %02d%s id=%d %s takes=%d winner=%d tick=%d stars=%d special=%s frames=%d"%[L.number(n),tag,n,S.TITLE[n],inputs.size(),done.winner+1,done.tick,done.report().stars.count(true),done.report().special,frames])
    return true
