extends SceneTree
## Render the actual set, with no game modifications, into each file photograph.
const Scene=preload("res://scene.gd")
const Sim=preload("res://sim.gd")
const Book=preload("res://lineup.gd")
func _initialize():go.call_deferred()
func go():
    var view=Scene.new()
    root.add_child(view)
    var targets=OS.get_cmdline_user_args()
    if targets.is_empty():targets=Book.ORDER
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://stills"))
    for arg in targets:
        var n=int(arg)
        var s=Sim.new(n)
        view.set_case(s)
        for j in 5:
            view.show_frame(s,3.64+j/60.)
            await process_frame
        await RenderingServer.frame_post_draw
        var picture=root.get_texture().get_image()
        var result=picture.save_jpg("res://stills/%02d.jpg"%n,.92)
        print("STILL ",n," ",picture.get_size()," ",result)
        if result!=OK:quit(1);return
    quit(0)
