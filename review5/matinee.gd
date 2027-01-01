extends SceneTree
## The actual in-game cinema must remain read-only and every round needs
## distinct snapshots. Isolation here does not touch the user's save files.
const Book=preload("res://lineup.gd")
const Sim=preload("res://sim.gd")
const Extra=preload("res://second_bill.gd")
class Viewer:
    extends "res://main.gd"
    var writes=0
    func _read():
        testing=true
        music=0.
        effects=0.
        audio.output_enabled=false
    func _save():writes+=1
    func _save_film():writes+=1
func _initialize():
    test.call_deferred()
var bad=0
func check(ok,msg):
    if not ok:
        bad+=1
        print("FAIL ",msg)
    return ok
func key(g,k):
    for state in [true,false]:
        var e=InputEventKey.new()
        e.keycode=k
        e.physical_keycode=k
        e.pressed=state
        g._input(e)
func test():
    var g=Viewer.new()
    root.add_child(g)
    g.set_physics_process(false)
    g.set_process(false)
    var total=0
    var frames=0
    var longest=0
    for n in Book.ORDER:
        var args=OS.get_cmdline_user_args()
        if not args.is_empty() and not args.has(str(n)):continue
        g.action("cinema")
        check(g.mode=="cases" and g.cinema,"enter theatre")
        check(g.has_alt(n)==Extra.REELS.has(n),"second feature visible in development edition")
        for alt in [false,true]:
            if alt:
                g.stats[n]={"wins":1,"count":1,"time":900,"special":true,"stars":[true,false,true]}
                if not Extra.REELS.has(n):continue
                check(g.has_alt(n),"extra visible")
            var snapshot=g.stats.duplicate(true)
            var stamp=Time.get_ticks_msec()
            g.action(("alt" if alt else "guide")+str(n))
            var cost=Time.get_ticks_msec()-stamp
            longest=maxi(longest,cost)
            if not check(g.mode=="movie" and g.bonus_show==alt and g.guide.size()>0 and g.level==n,str("play ",n," ",alt)):continue
            var count=g.guide.size()
            var winner=g.guide.back().state
            check(winner.won and winner.actors.size()==count,"cinema is a full solution")
            for i in count:
                total+=1
                if i>0:key(g,KEY_RIGHT)
                check(g.guide_index==i and g.frame.tick==0,"head of take")
                check(g.sim.actors.size()==i+1,"crew size")
                check(g.film.back()==g.sim.photo(),"last frame identical")
                frames+=g.film.size()
                g._process(.0667)
                key(g,KEY_SPACE)
                check(g.paused_film,"pause")
                var a=g.frame
                g._process(.0667)
                check(g.frame==a,"paused frame stable")
                key(g,KEY_V)
                check(not g.overview,"switch camera")
                key(g,KEY_R)
                check(g.frame.tick==0 and g.overview and not g.paused_film,"restart read-only take")
            if count>1:
                key(g,KEY_LEFT)
                check(g.guide_index==count-2,"previous take")
            key(g,KEY_ESCAPE)
            check(g.guide.is_empty() and g.mode=="cases" and g.cinema and g.case_id==n and g.stats==snapshot,"return to same file, no extra score")
            print("%s%02d | %d takes | %d ms"%["ALT " if alt else "CUT ",n,count,cost])
    check(g.writes==0,"no film, config or progress writes")
    print("Matinee ",total," takes | ",frames," photos | peak ",longest," ms | failures ",bad)
    quit(1 if bad else 0)
