extends SceneTree
const Stage=preload("res://stage.gd")
const Sim=preload("res://sim.gd")
func _initialize(): launch.call_deferred()
func launch():
    var args=OS.get_cmdline_user_args()
    var show_sim=args.has("live")
    var levels=[]
    for arg in args:
        if arg.is_valid_int(): levels.append(int(arg))
    if not levels: levels=[13,14,15,16]
    var view
    if show_sim:
        view=load("res://scene.gd").new()
        root.add_child(view)
    else:
        var cam=Camera3D.new()
        root.add_child(cam)
        cam.projection=Camera3D.PROJECTION_ORTHOGONAL
        cam.rotation_degrees=Vector3(-52,0,0)
        cam.position=Vector3(0,.18,-.12)+cam.basis.z*42
        cam.size=16.55
    for n in levels:
        var s
        if n>=preload("res://plans.gd").TITLE.size():
            s={"blocks":[],"shelves":[],"fences":[],"booth":false,"items":{"loot":{"p":Vector2(8,-5)}}}
        else:s=Sim.new(n)
        if show_sim:
            view.set_case(s)
        else:
            view=Stage.new()
            root.add_child(view)
            view.build(n,s.shelves,s)
        for i in 8:
            if show_sim:view.show_frame(s,i*.03)
            else:view.animate(i*.03,false)
            await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review4/set%02d.png"%n))
        if not show_sim:view.free()
        print("set %02d"%n)
    quit()


