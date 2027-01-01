extends SceneTree
## Transport and input-light QA, including guardrails against writing to a play session.
class TestReel:
    extends "res://main.gd"
    func _read():
        testing=true
        music=0.
        effects=0.
        audio.output_enabled=false
    func _save():pass
    func _save_film():pass

var g
var err=0
var folder=""
var capture=false

func test(ok,msg):
    print("PASS " if ok else "FAIL ",msg)
    if not ok:err+=1

func shot(id):
    g._process(0.)
    if not capture:return
    for i in 3:
        g.hud.queue_redraw()
        await process_frame
    await RenderingServer.frame_post_draw
    var p=folder+"/"+id+".png"
    test(root.get_texture().get_image().save_png(p)==OK,"photo "+id)

func key(code):
    for down in [true,false]:
        var e=InputEventKey.new()
        e.pressed=down
        e.keycode=code
        g._input(e)
func pad(code):
    for down in [true,false]:
        var e=InputEventJoypadButton.new()
        e.pressed=down
        e.button_index=code
        g._input(e)
func wheel(code):
    var e=InputEventMouseButton.new()
    e.pressed=true
    e.button_index=code
    e.position=Vector2(621,803)
    g._input(e)

func _initialize():go.call_deferred()
func go():
    capture=DisplayServer.get_name()!="headless"
    var options=OS.get_cmdline_user_args()
    var label=options[0] if options.size() else "projector"
    if capture:
        folder=ProjectSettings.globalize_path("res://../review5/"+label.validate_filename())
        DirAccess.make_dir_recursive_absolute(folder)
    g=TestReel.new()
    root.add_child(g)
    g.set_physics_process(false)
    g.set_process(false)
    g.cinema=true
    g._solution(16)
    test(g.mode=="movie" and g.guide.size()==6,"six reels")
    var snapshot=hash(g.guide.back().state.photo())
    var before=hash(g.guide.back().state.tape)
    key(KEY_SPACE)
    test(g.paused_film,"space freezes")
    g._seek_bar(1600.*5.1/6.)
    test(g.guide_index==5,"scrub to last")
    g._seek(379.)
    await shot("throw")
    if options.has("before"):
        quit(err)
        return
    key(KEY_COMMA)
    test(g.paused_film and g.playback==378.,"previous tick")
    key(KEY_PERIOD)
    test(g.paused_film and g.playback==379.,"next tick")
    key(KEY_Q)
    key(KEY_SPACE)
    g._process(4./60.)
    test(is_equal_approx(g.playback,381.),"half speed")
    key(KEY_Q)
    g._process(4./60.)
    test(is_equal_approx(g.playback,382.),"quarter speed")
    await shot("slow")
    wheel(MOUSE_BUTTON_WHEEL_UP)
    test(g.paused_film and g.playback==381.,"wheel back")
    wheel(MOUSE_BUTTON_WHEEL_DOWN)
    test(g.paused_film and g.playback==382.,"wheel forward")
    key(KEY_Q)
    key(KEY_SPACE)
    g._process(4./60.)
    test(is_equal_approx(g.playback,390.),"twice real time")
    key(KEY_LEFT)
    test(g.guide_index==4,"keyboard previous")
    g._process(4./60.)
    test(is_equal_approx(g.playback,8.),"speed retained across cuts")
    pad(JOY_BUTTON_RIGHT_SHOULDER)
    pad(JOY_BUTTON_RIGHT_STICK)
    test(g.guide_index==5,"pad return")
    g._process(4./60.)
    test(is_equal_approx(g.playback,4.),"thumb stick click returns to real time")
    g._seek(334.)
    await shot("pad")
    key(KEY_END)
    test(g.paused_film and g.playback==g.sim.tick,"jump to end")
    key(KEY_SPACE)
    test(not g.paused_film and g.playback==0.,"replay final take after last frame")
    key(KEY_HOME)
    test(g.paused_film and g.playback==0.,"home")
    key(KEY_PERIOD)
    key(KEY_COMMA)
    key(KEY_COMMA)
    test(g.playback==0.,"no negative cursor")
    var s=g.guide.back().state
    test(hash(s.photo())==snapshot and hash(s.tape)==before,"film and inputs unchanged")
    key(KEY_ESCAPE)
    test(g.mode=="cases","clean exit")
    g._solution(54,true)
    g._seek(192.)
    key(KEY_Q)
    await shot("54b")
    key(KEY_SPACE)
    test(g.paused_film,"alternate pauses")
    key(KEY_ESCAPE)
    g._solution(1)
    g._switch_take(2)
    g._seek(286)
    await shot("1a")
    var real=g.sim
    g.guide=[]
    g.archive=true
    g.go("movie")
    key(KEY_SPACE)
    g._seek(289)
    test(g.mode=="movie" and g.sim==real,"archive transport")
    await shot("personal")
    key(KEY_ENTER)
    test(g.mode=="report","return to report")
    g._start(1,[],false)
    var world=g.sim
    key(KEY_PERIOD)
    wheel(MOUSE_BUTTON_WHEEL_DOWN)
    test(g.mode=="play" and g.sim==world and g.sim.tick==0,"no seeking on live tapes")
    print("REEL FAILURES ",err)
    quit(1 if err else 0)
