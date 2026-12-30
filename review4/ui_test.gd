extends SceneTree
class MockGame:
    extends "res://main.gd"
    func _read():
        testing=true
        music=0
        effects=0
    func _save():pass
    func _save_film():pass
    func _movie_path(_n):return "res://ui.gd"
var game
func _initialize():launch.call_deferred()
func capture(tag):
    for i in 4:
        game.hud.queue_redraw()
        await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review4/ui_"+tag+".png"))
    print(tag)
func launch():
    game=MockGame.new()
    root.add_child(game)
    await capture("menu")
    game.go("cases")
    await capture("open")
    for i in 16:
        game.stats[i+1]={"count":10,"time":2652,"stars":[true,true,true],"wins":1,"special":true}
    await process_frame
    await process_frame
    game.hud.navigate(KEY_UP)
    await capture("all")
    assert(game.hud.buttons[game.hud.focus][1]=="case13")
    game.hud.navigate(KEY_RIGHT)
    await process_frame
    assert(game.hud.buttons[game.hud.focus][1]=="case14")
    game.go("settings")
    await capture("settings")
    game.go("end")
    await capture("end")
    game.set_process(false)
    for i in range(1,17):
        var allies=[]
        for j in (10 if i==15 else 5 if i==16 else 2):
            allies.append([game.Sim.command()])
        game._start(i,allies,false)
        game.waiting=0.
        game.started=true
        game.frame=game.sim
        game.view.show_frame(game.frame,game.clock)
        game.hud.queue_redraw()
        await process_frame
        if i>=13:await capture("crew%d"%i)
    game.go("pause")
    await capture("pause")
    game.go("report")
    game.summary=game.sim.report()
    game.summary.winner=5
    game.summary.tick=1024
    game.since=1.
    await capture("report")
    game.go("rewind")
    await capture("rewind")
    quit()
