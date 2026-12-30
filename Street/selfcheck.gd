extends Node
## Opt-in shipped build test. Run with -- test verify-release. Uses test saves only.
## Feeds Godot key events to the same game instance a player would control.
const Routes=preload("res://routes.gd")
const Sim=preload("res://sim.gd")
var game
var log_file
var held={}
var failures=0

func _ready():
    game=get_parent()
    log_file=FileAccess.open("user://s4_release_check.txt",FileAccess.WRITE)
    go.call_deferred()

func log_line(s):
    log_file.store_line(s)
    log_file.flush()
    print(s)

func check(condition,s):
    if not condition:failures+=1
    log_line(("PASS " if condition else "FAIL ")+s)
    return condition

func press(key,down):
    var e=InputEventKey.new()
    e.keycode=key
    e.physical_keycode=key
    e.pressed=down
    Input.parse_input_event(e)
    Input.flush_buffered_events()
    held[key]=down

func tap(key):
    press(key,true)
    press(key,false)

func send(c):
    var d=c.d
    var map={KEY_W:d.y<0,KEY_S:d.y>0,KEY_A:d.x<0,KEY_D:d.x>0,KEY_SHIFT:c.run,KEY_E:c.use or c.hold,KEY_SPACE:c.ram,KEY_F:c.toss}
    for k in map:
        if held.get(k,false)!=map[k]:press(k,map[k])

func photograph(label):
    if DisplayServer.get_name()=="headless":return
    for j in 3:await get_tree().process_frame
    await RenderingServer.frame_post_draw
    var picture=get_viewport().get_texture().get_image()
    var status=picture.save_png("user://s4_release_"+label+".png")
    check(status==OK,label+" PNG "+str(picture.get_size()))

func go():
    log_line("Godot "+Engine.get_version_info().string+" | "+OS.get_name()+" | release="+str(OS.has_feature("release"))+" | "+DisplayServer.get_name())
    game.audio.readout_enabled=false
    var r=Routes.new()
    r.recording=true
    game.stats={}
    check(game.unlocked==Sim.TOTAL,"dev build exposes all sixteen cases without wins")
    await photograph("title")
    for i in 7: await get_tree().process_frame
    check(game.mode=="menu","start in menu")
    game.action("cases")
    await photograph("cases")
    for k in range(1,Sim.TOTAL+1):
        game.action("guide"+str(k))
        if not check(game.mode=="movie" and game.guide.size()==Routes.NOTES[k].size() and game.guide.back().state.won,"all rounds playable in guide %d"%k): break
        var score_before=game.stats.duplicate(true)
        if k==1:
            tap(KEY_RIGHT)
            check(game.guide_index==1,"next setup round")
            tap(KEY_LEFT)
            check(game.guide_index==0,"previous setup round")
            tap(KEY_SPACE)
            check(game.paused_film,"guide can pause")
            await photograph("guide")
        tap(KEY_ESCAPE)
        check(game.mode=="cases" and game.guide.is_empty() and game.stats==score_before,"guide %d returns without scoring"%k)
    tap(KEY_EQUAL)
    check(game.level==12 and game.mode=="intro","fresh launch can enter lab before first case")
    tap(KEY_ENTER)
    await get_tree().physics_frame
    press(KEY_Q,true)
    for j in 6:await get_tree().physics_frame
    press(KEY_Q,false)
    check(game.sim.tick==24 and game.sim.tape.size()==24,"Q advances 4x, records every tick")
    tap(KEY_R)
    if game.mode=="rewind":tap(KEY_SPACE)
    check(game.sim.tick==0 and game.sim.me().id==1 and game.sim.tapes.size()==1 and game.sim.tapes[0].size()==24,"R rewinds all the way to zero and appends the next actor")
    press(KEY_W,true)
    for j in 5:await get_tree().physics_frame
    press(KEY_W,false)
    tap(KEY_T)
    check(game.sim.tick==0 and game.sim.me().id==1 and game.sim.tapes.size()==1,"T restarts only the current attempt at zero")
    tap(KEY_Z)
    check(game.sim.tick==0 and game.sim.me().id==0 and game.sim.tapes.is_empty(),"Z removes entire last tape")
    game._home()
    for i in 4:await get_tree().process_frame
    tap(KEY_ENTER)
    for n in range(1,Sim.TOTAL+1):
        if game.mode=="intro":tap(KEY_ENTER)
        if not check(game.mode=="play" and game.level==n,"begin case "+str(n)):break
        if not check(r.solve(n),"prepare input route "+str(n)):break
        for i in r.plans.size():
            for c in r.plans[i]:
                await get_tree().physics_frame
                while game.flash_stop>0.:await get_tree().physics_frame
                send(c)
            await get_tree().physics_frame
            send(Sim.command())
            if n==1 and i==1:check(game.sim.me().caught and game.sim.me().zone,"fox caught in reception zone")
            if i+1<r.plans.size():
                tap(KEY_R)
                if game.mode=="rewind":tap(KEY_SPACE)
        if not check(game.mode=="win","case %d reached result, tick=%d winner=%d"%[n,game.sim.tick,game.sim.winner+1]):break
        var last=game.sim.events
        check(last.size()>=2 and last[-2].tag=="handoff" and last[-2].id==game.sim.winner and last[-2].t==last[-1].t and game.sim.can_deliver(game.sim.actors[game.sim.winner]),"carrier pressed E at van")
        check(game.summary.winner==r.s.winner and game.summary.cash==r.s.report().cash and game.sim.tick==r.s.tick,"timing, ownership and cash")
        check(game.film.back().items.loot.owner==r.s.items.loot.owner and game.album_ok,"film owner and local archive")
        if n>=13:
            check(game.summary.stars.count(true)==3 and game.summary.escaped==game.summary.count and game.summary.special,"full team escapes, special and 3 stars %d"%n)
        if n==1:
            check(game.sim.guard.blocked and game.sim.winner==1,"cart saved previous actor")
            await photograph("rescue")
        tap(KEY_ESCAPE)
        var score=game.stats.duplicate(true)
        game.action("movie")
        tap(KEY_V)
        tap(KEY_ESCAPE)
        check(game.mode=="report" and score==game.stats,"replay doesn't add score")
        game.action("next")
    check(game.mode=="end" and game.stats.size()==Sim.TOTAL,"campaign complete")
    await photograph("end")
    game.action("cases")
    await photograph("scores")
    for n in range(1,Sim.TOTAL+1):
        var snapshot=game.stats.duplicate(true)
        game.action("reel"+str(n))
        check(game.level==n and game.mode=="movie" and game.frame.won and game.summary.winner==game.sim.winner,"reopen personal archive %d"%n)
        tap(KEY_ESCAPE)
        game._home()
        game.action("cases")
        check(game.stats==snapshot,"replay does not alter saved scores %d"%n)
    log_line("FAILURES "+str(failures))
    log_file.close()
    game.audio.score("off",1)
    for k in 16:
        await get_tree().process_frame
        if DisplayServer.get_name()=="headless":OS.delay_msec(9)
    get_tree().quit(0 if failures==0 else 1)
