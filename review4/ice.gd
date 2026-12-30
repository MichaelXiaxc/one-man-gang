extends SceneTree
## Reach test using legal movement around the south-west corner of the ice machine.
const Routes=preload("res://routes.gd")
const Sim=preload("res://sim.gd")
func _initialize():
    var count=0
    var best=999
    var closest=999.
    var combo=[]
    var solo=false
    for line in [[7.7,4.05],[6.69,4.32],[6.73,4.26],[6.78,4.14],[6.88,4.02],[6.99,3.93],[7.22,3.58],[7.55,3.01]]:
        for left in [-6.37,-6.52,-6.72,-7.22,-7.7]:
            var r=Routes.new()
            r.begin(2)
            r.go(line[0],line[1])
            var t=r.s.tick
            r.push()
            if r.s.items.cart.vel.y>=0:continue
            count+=1
            var arrival=-1
            for target in [Vector2(left,1.76),Vector2(-8.46,-4.55)]:
                for k in 250:
                    var d=target-r.s.me().p
                    var dir=Vector2(signf(d.x) if absf(d.x)>.067 else 0,signf(d.y) if absf(d.y)>.067 else 0)
                    if dir==Vector2.ZERO:break
                    r.frame(Sim.command(dir,true))
                    if r.s.conveyor==3:closest=minf(closest,r.s.me().p.distance_to(r.s.items.loot.p))
                    if arrival<0 and r.s.me().p.distance_to(Vector2(-8.4,-4.55))<1.55:arrival=r.s.tick-t
                    if r.s.me().hand=="loot":solo=true
            if arrival>0 and arrival<best:
                best=arrival
                combo=[line,left]
    print("Solo trials ",count," | earliest arrival after push ",best," ticks via ",combo," | closest at live fish ",closest," m | caught ",solo)
    var r=Routes.new()
    r.recording=true
    var team=r.solve(2)
    print("Team end ",r.s.tick," / ",Sim.TIME[2]*60," | winner ",r.s.winner+1," | special ",r.s.report().special)
    quit(0 if count>=20 and not solo and best<999 and team and r.s.report().special else 1)
