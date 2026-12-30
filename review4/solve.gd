extends SceneTree
const Routes=preload("res://routes.gd")
func _initialize():
    var k=0
    for n in range(1,17):
        if n>=13 and not OS.get_cmdline_user_args().has(str(n)) and not OS.get_cmdline_user_args().has("all"):continue
        var r=Routes.new()
        r.log_steps=OS.get_cmdline_user_args().has(str(n))
        r.recording=true
        var good=r.solve(n)
        if not good:k+=1
        var s=r.s
        print("OK " if good else "FAIL ",n," | ",s.tick," ",s.me().p," #",s.winner+1," ",r.errors," lengths ",r.plans.map(func(p):return p.size())," special ",s.report().special," escaped ",s.report().escaped," damage ",s.damage," crashes ",s.crashes)
        if r.log_steps or not good:
            if n>=13: print("show ",s.show," car ",s.car.p," passes ",s.passes)
            print("bag ",s.items.loot.p," ",s.items.loot.owner," cart ",s.items.cart.p," devices ",s.devices.map(func(d):return [d.lit,d.src])," guard ",s.guard.p)
            print("events ",s.events.map(func(e):return str(e.t,":",e.tag,"/",e.id," ",e.text)))
    print("Failures ",k)
    quit(k)
