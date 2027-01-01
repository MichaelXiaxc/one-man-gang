extends SceneTree
## Use Street's own cut lettering and cast illustrations for the local booth.
class Press:
    extends "res://ink_marks.gd"
    func _draw():
        masthead(28.,146.,2.10,3.)
        for i in 6:
            mask(i,84.+i*170.,500.,145.)

func _initialize():
    print_sheet.call_deferred()

func print_sheet():
    var dest=OS.get_cmdline_user_args()[0]
    var sheet=SubViewport.new()
    sheet.disable_3d=true
    sheet.transparent_bg=true
    sheet.size=Vector2i(1024,604)
    sheet.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(sheet)
    var press=Press.new()
    sheet.add_child(press)
    press.size=Vector2(1024,604)
    await RenderingServer.frame_post_draw
    await RenderingServer.frame_post_draw
    var image=sheet.get_texture().get_image()
    var logo=image.get_region(Rect2i(0,0,1024,414))
    var bounds=logo.get_used_rect()
    if bounds.size.x<800 or bounds.size.y<200:
        push_error("Missing title cut")
        quit(1)
        return
    logo=logo.get_region(bounds)
    if logo.save_png(dest.path_join("title.png"))!=OK:
        quit(1)
        return
    for i in 6:
        var crop=image.get_region(Rect2i(i*170,416,168,168))
        if crop.get_used_rect().size.x<75 or crop.save_png(dest.path_join("mask%d.png"%i))!=OK:
            quit(1)
            return
    print("FR_ART ",bounds," + 6")
    quit()
