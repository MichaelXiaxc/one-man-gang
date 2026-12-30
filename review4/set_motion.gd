extends SceneTree
const Scene=preload("res://scene.gd")
const Route=preload("res://routes.gd")
func _initialize():
    capture.call_deferred()
func capture():
    var view=Scene.new()
    root.add_child(view)
    for level in [3,13,14,15,16]:
        var recording=Route.new()
        recording.recording=true
        var ok=recording.solve(level)
        print(level," outcome ",ok," ",recording.errors)
        var s=recording.s
        view.set_case(s)
        var at={3:218,13:358,14:711,15:s.show.catch_tick-10,16:s.show.catch_tick-9}[level]
        var frame=recording.movie[clampi(int(at/2),0,recording.movie.size()-1)]
        for k in 10:
            view.show_frame(frame,at/60.)
            await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review4/set_motion%02d.png"%level))
    quit()
