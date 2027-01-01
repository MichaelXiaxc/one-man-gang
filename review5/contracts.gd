extends SceneTree
## Local regression fixtures use a dedicated test profile and the real project.
const S=preload("res://sim.gd")
const Main=preload("res://main.gd")
var errors=0
var game
func check(ok,what):
    if not ok:errors+=1
    print("PASS " if ok else "FAIL ",what)
func press(code):
    game._button(code,true)
    game._button(code,false)
func _initialize():
    run.call_deferred()
func run():
    var args=OS.get_cmdline_user_args()
    if not args.has("test"):
        print("Include -- test under an isolated APPDATA")
        quit(2)
        return
    game=Main.new()
    root.add_child(game)
    game.set_process(false)
    game.set_physics_process(false)
    var reopen=args.has("reopen")
    if reopen:
        check(game.stats.has(1) and game.stats[1].tick==446,"saved score after a process restart")
        check(is_equal_approx(game.music,.31) and is_equal_approx(game.effects,.49),"both faders after a process restart")
        check(game.next_case()==2,"continue on first unfinished case")
    else:
        check(game.mode=="menu" and game.stats.is_empty(),"empty profile on menu")
        press(KEY_ENTER)
        check(game.level==1 and game.mode=="intro","enter from title opens first case")
        press(KEY_SPACE)
        check(game.mode=="play","opening clapboard")
        press(KEY_R)
        check(game.mode=="play" and game.sim.tick==0,"empty input cannot make a new actor")
        for j in 6:
            for k in 4:game.advance(S.command(Vector2.RIGHT))
            press(KEY_R)
            press(KEY_SPACE)
        check(game.sim.tapes.size()==6 and game.sim.actors.size()==7 and game.sim.tick==0,"six short rewinds produce seven bodies")
        for i in 12:
            game.advance(S.command(Vector2.DOWN))
            press(KEY_T)
        check(game.sim.tick==0 and game.sim.tapes.size()==6 and game.sim.actors.size()==7,"twelve restarts do not multiply or discard recordings")
        press(KEY_Z)
        check(game.sim.tapes.size()==5 and game.sim.tick==0,"undo removes last recording only")
        game._button(KEY_X,true)
        game._process(.42)
        game._button(KEY_X,false)
        check(game.sim.tapes.size()==5,"early release cancels clear")
        game._button(KEY_X,true)
        for i in 78:game._process(1./60.)
        game._button(KEY_X,false)
        check(game.sim.tapes.is_empty() and game.sim.tick==0,"long hold clears recordings")
        var cmd=S.command(Vector2.ZERO,false,true,true)
        cmd.target="loot"
        var s=S.new(1,[[cmd]])
        for a in s.actors:a.p=s.items.loot.p
        s.step(S.command(Vector2.ZERO,false,true,true))
        check(s.items.loot.owner==0 and s.actors[0].hand=="loot" and s.actors[1].hand=="","same-tick competing claim has exactly one owner")
        s._fall(s.actors[0],1,Vector2.LEFT)
        check(s.items.loot.owner==-1 and s.actors[0].hand=="" and s.actors[0].fallen>0,"knockdown frees the same item")
        s.step(S.command())
        s.step(S.command(Vector2.ZERO,false,true,true))
        check(s.items.loot.owner==1 and s.actors[1].hand=="loot","partner can recover loose item")
        for n in [14,55]:
            for help in [false,true]:
                var u=S.new(n)
                u.show.recovery=152
                var origin=u.items.loot.p
                u.me().p=origin
                while u.show.recovery>0 and u.tick<153:
                    u.step(S.command(Vector2.ZERO,false,help and u.tick==0,help))
                print("piano ",n," help=",help," time=",u.tick," owner=",u.items.loot.owner)
                check(u.tick==(38 if help else 152) and u.items.loot.owner==-1,"piano tips upright with correct time and no auto-grab")
        game.music=.31
        game.effects=.49
        game.stats[1]={"tick":446,"stars":[true,true,true],"crew":3}
        game._save()
    game.audio.silence()
    print("CONTRACT failures ",errors)
    quit(0 if errors==0 else 1)
