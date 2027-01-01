extends SceneTree
const S=preload("res://sim.gd")
const R=preload("res://routes.gd")
var bad=0
func check(ok,key):
    if not ok:
        bad+=1
        print("FAIL ",key)
func _initialize():
    var r=R.new()
    r.recording=true
    r.capture_movie=false
    check(r.solve(2),"original route")
    var init=r.old.duplicate()
    var samples=0
    var count=0
    for lane in range(-888,-712,5):
        var x=lane*.01
        r.s=S.new(2,init.duplicate())
        r.go(x,3.76)
        r.go(x,-4.46)
        r.take_wait()
        var start=r.s.me().p
        if r.s.me().hand!="loot":
            print("missed belt ",lane," ",start)
            continue
        var blocked=0
        var slow=0
        for j in 180:
            var before=r.s.me().p
            r.frame(S.command(Vector2.DOWN,true))
            if r.s.me().p.distance_to(before)<.016:blocked+=1
            if r.s.van_lip(before):slow+=1
            if r.s.can_deliver(r.s.me()):break
        var s=r.s
        var end=s.me().p
        var tag=s.nearest(s.me())
        check(not s.won and s.deliverer<0,"never auto-win")
        if not s.won:r.use_key()
        if slow>0:samples+=1
        count+=1
        print("lane %s start %s lip %s still %s door %s %s won %s"%[lane,start,slow,blocked,end,tag,s.won])
        if lane>=-847 and lane<=-778:
            check(s.won,"lip "+str(lane))
    print("BELT paths ",count," near corner ",samples," errors ",bad)
    quit(1 if bad else 0)
