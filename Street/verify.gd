extends SceneTree
const Routes=preload("res://routes.gd")
const Sim=preload("res://sim.gd")
func _initialize():
    var r=Routes.new()
    for n in range(1,Sim.TOTAL+1):
        r.log_steps=true
        var good=r.solve(n)
        print("CASE ",n," ",good,"  ",r.errors," ",r.s.report())
        print("Events: ",r.s.events)
        if not good: print(r.s.me()," ",r.s.items.loot," car ",r.s.car," guard ",r.s.guard)
    quit()
