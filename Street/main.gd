extends Node
const Sim=preload("res://sim.gd")
const Scene=preload("res://scene.gd")
const Audio=preload("res://sound.gd")
const UI=preload("res://ui.gd")
const PathTest=preload("res://routes.gd")
const Book=preload("res://lineup.gd")
const Controls=preload("res://controls.gd")
const Extra=preload("res://second_bill.gd")
var controls=Controls.new()
var case_id=1
var pad_mode=false
var cinema=false
var bonus_show=false

var view=Scene.new()
var audio=Audio.new()
var hud=UI.new()
var sim=Sim.new(1)
var mode="menu"
var clock=0.0
var since=0.0
var started=false
var clear_elapsed=0.
var clearing=false
var clearing_button=false
var keys={}
var film=[]
var overview=false
var playback=0.
var paused_film=false
const FILM_RATES=[1.,.5,.25,2.]
const FILM_SPEEDS=["1×","0.5×","0.25×","2×"]
var speed_slot=0
var frame
var event_cursor=0
var summary={}
var stats={}
var music=0.72
var effects=0.84
var level=1
var unlocked=Sim.TOTAL
var config=ConfigFile.new()
var archive=false
var best_show=false
var seeking=false
var before_seek=false
var mixing=""
var try_interact=0
var waiting=0.
var quick_wait=false
var quick_hold=false
var album_ok=true
var savefile="user://crew5_shift.cfg"
var trailer=false
var guide=[]
var guide_index=0
var saved_tapes=[]
var saved_level=0
var toast=""
var toast_until=0.
var foot_timer=0.0
var blocked=false
var testing=false
var flash_stop=0.0
var current_track=""
var track_case=-1
var empty_reel=-6.
var team_number=0
var closing=false

func _ready():
    testing=OS.get_cmdline_user_args().has("test")
    Input.joy_connection_changed.connect(_controller_changed)
    if not testing:
        get_tree().auto_accept_quit=false
        get_window().close_requested.connect(_shutdown)
    audio.output_enabled=DisplayServer.get_name()!="headless" or AudioServer.get_driver_name()!="Dummy"
    if testing: savefile="user://test_crew5_shift.cfg"
    _read()
    get_window().title="团伙作案   ·   ONE MAN GANG"
    if not testing and DisplayServer.get_name()!="headless" and get_window().mode==Window.MODE_WINDOWED:
        var avail=DisplayServer.screen_get_usable_rect(get_window().current_screen)
        var scale_factor=minf(1.2,minf(avail.size.x/1740.,(avail.size.y-55.)/984.))
        if scale_factor>0.52:
            get_window().size=Vector2i(Vector2(1600,900)*scale_factor)
            get_window().position=avail.position+(avail.size-get_window().size)/2
    add_child(view)
    add_child(audio)
    var layer=CanvasLayer.new()
    add_child(layer)
    layer.add_child(hud)
    hud.start(self)
    audio.mix(music,effects)
    view.set_case(sim)
    frame=sim
    go("menu")
    view.show_frame(sim,0.,1.)
    if testing and OS.get_cmdline_user_args().has("verify-release"):
        add_child(preload("res://selfcheck.gd").new())

func _controller_changed(device,connected):
    if connected or controls.device!=device:return
    controls.clear()
    _cancel_clear()
    controls.device=-1
    if pad_mode and mode=="play" and started:go("pause")
    pad_mode=false

func _shutdown():
    if closing:return
    closing=true
    set_process_input(false)
    set_physics_process(false)
    set_process(false)
    # The mixer releases the last playing Ogg packet on its next audio callback.
    audio.silence()
    var closing_by=Time.get_ticks_msec()+185
    while Time.get_ticks_msec()<closing_by:
        await get_tree().process_frame
    get_tree().quit()

func _read():
    if config.load(savefile)!=OK:return
    stats=config.get_value("record","best",{})
    music=config.get_value("mix","music",music)
    effects=config.get_value("mix","effects",effects)
    case_id=next_case()

func next_case():
    for id in Book.ORDER:
        if not stats.has(id):return id
    return Book.ORDER[0]

func _save():
    config.set_value("record","opened",unlocked)
    config.set_value("record","best",stats)
    config.set_value("mix","music",music)
    config.set_value("mix","effects",effects)
    var temp=savefile+".tmp"
    if config.save(temp)==OK:
        if DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(savefile))!=OK:
            push_warning("档案写入失败")
    else:
        push_warning("档案暂存失败")

func _score_once():
    summary=sim.report()
    var n=summary.level
    var r=stats.get(n,{"time":9999,"count":9999,"stars":[false,false,false],"wins":0})
    r.time=mini(summary.tick,r.time)
    r.count=mini(summary.count,r.count)
    r.wins+=1
    r.special=r.get("special",false) or summary.special
    for i in 3: r.stars[i]=r.stars[i] or summary.stars[i]
    stats[n]=r
    _save_film()
    _save()

func _best_path(n):
    return _movie_path(n).get_basename()+"_cast.omg"

func _keep_cast(r):
    # Preserve a team performance even if a later run is more economical.
    # A hand-stamped feat, the cooperative objective and a clean getaway
    # outweigh time. A spare tape alone does not make a team.
    if summary.count<2:return false
    if not summary.stars[2]:return false
    var badge=int(summary.special)*16+int(summary.stars[2])*8+int(summary.stars[1])*4+int(summary.stars[0])*2
    var record=r.get("team",{})
    if not record.is_empty() and FileAccess.file_exists(_best_path(level)):
        if badge<record.rank or (badge==record.rank and summary.tick>=record.tick):return false
    var best=ProjectSettings.globalize_path(_best_path(level))
    if DirAccess.copy_absolute(ProjectSettings.globalize_path(_movie_path(level)),best+".tmp")!=OK:return false
    if DirAccess.rename_absolute(best+".tmp",best)!=OK:return false
    r.team={"tick":summary.tick,"count":summary.count,"rank":badge,"stars":summary.stars.duplicate(),"special":summary.special}
    return true

func _movie_path(n):
    return "user://%screw5_reel_%02d.omg"%["test_" if testing else "",n]

func _save_film():
    # One independent record of the last success in each location. No gameplay
    # is run when it is loaded. Tapes are included for returning to the set.
    var path=_movie_path(level)
    var file=FileAccess.open_compressed(path+".tmp",FileAccess.WRITE,FileAccess.COMPRESSION_FASTLZ)
    album_ok=file!=null
    if not album_ok:return
    file.store_var([2,summary,sim.events,film,sim.tapes,sim.tape])
    album_ok=file.get_error()==OK
    file.close()
    if not album_ok:return
    album_ok=DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK

    if album_ok and stats.has(level):
        var r=stats[level]
        r.last={"tick":summary.tick,"count":summary.count,"stars":summary.stars.duplicate(),"special":summary.special}
        if _keep_cast(r):summary.printed=true

func _open_film(n,best=false):
    case_id=n
    var file=FileAccess.open_compressed(_best_path(n) if best else _movie_path(n),FileAccess.READ,FileAccess.COMPRESSION_FASTLZ)
    var pack=file.get_var(false) if file!=null else null
    if typeof(pack)!=TYPE_ARRAY or pack.size()!=6 or pack[0] not in [1,2] or typeof(pack[1])!=TYPE_DICTIONARY or pack[1].get("level",0)!=n or not pack[2] is Array or not pack[3] is Array or pack[3].is_empty() or not pack[4] is Array or not pack[5] is Array:
        tell("录像缺失，请重新完成这起案件")
        return
    level=n
    summary=pack[1]
    film=pack[3]
    sim=Sim.new(level,pack[4])
    sim.vintage=level in [4,5,11] and summary.get("edition",0)<3
    for image in film:
        image.level=level
        if pack[0]==1:
            image.show.merge(sim.show)
            image.receiving=image.won
    album_ok=true
    best_show=best
    guide=[]
    bonus_show=false
    sim.tape=pack[5]
    sim.events=pack[2]
    for key in film.back():sim.set(key,film.back()[key])
    frame=sim
    archive=true
    trailer=false
    view.set_case(sim)
    go("movie")

func track(what):
    if current_track!=what or team_number!=sim.actors.size() or track_case!=sim.level:
        track_case=sim.level
        current_track=what
        team_number=sim.actors.size()
        audio.score(what,team_number,track_case)

func go(state):
    var old_mode=mode
    mode=state
    if old_mode in ["cases","settings","report","menu","movie","end","pause","win"] and state!=old_mode:
        controls.leave_menu()
    quick_hold=false
    if mode!="movie":seeking=false
    if mixing!="":
        mixing=""
        _save()
    controls.release_pointer()
    controls.repeat_key=0
    try_interact=0
    since=0.
    clear_elapsed=0.
    clearing=false
    keys.clear()
    toast_until=0.
    hud.change()
    match mode:
        "menu","settings","cases","end": track("menu")
        "intro","play": track("play" if sim.alarm<0 else "alarm")
        "rewind":
            track("rewind")
            audio.fx("rewind")
            if pad_mode:controls.shake("rewind")
        "movie":
            if current_track=="movie":track("off")
            track("movie")
            playback=0.
            if old_mode!="movie":speed_slot=0
            paused_film=false
            overview=false
            event_cursor=0
        "win":
            track("off")
            audio.fx("win")
        "report":
            track("report")
            audio.fx("print")
        "pause": audio.mix(music*0.34,effects)
    if state!="pause": audio.mix(music,effects)

func tell(message,length=1.7):
    toast=message
    toast_until=clock+length

func _start(n:int,team=[],fresh=true):
    case_id=n
    bonus_show=false
    level=n
    trailer=false
    guide=[]
    sim=Sim.new(n,team.duplicate())
    view.set_case(sim)
    frame=sim
    event_cursor=0
    started=false
    quick_wait=false
    waiting=2.25 if team.size()>0 else -1.
    archive=false
    flash_stop=0.
    foot_timer=0.
    film=[sim.photo()]
    go("intro" if fresh else "play")

func _home():
    if mode=="pause" and not sim.tapes.is_empty():
        saved_tapes=sim.tapes.duplicate()
        saved_level=level
    level=1
    sim=Sim.new(1)
    frame=sim
    view.set_case(sim)
    trailer=false
    archive=false
    bonus_show=false
    guide=[]
    film=[]
    go("menu")

func _record():
    if sim.locked:
        audio.fx("denied")
        tell("断电")
        return
    if not started or sim.tape.size()<3:
        audio.fx("denied")
        empty_reel=clock
        tell("空带")
        return
    go("rewind")

func _finish_rewind():
    var prior=sim.tapes.duplicate()
    prior.append(sim.tape)
    _start(level,prior,false)

# Separate read-only reels. A guide never uses the live scoring / save code.
# Rebuild every round from the same controls used by the offline MP4 recorder,
# then display only snapshots, including setup, capture and unsuccessful E.
func has_alt(n)->bool:
    return Extra.REELS.has(n)

func _solution(n,alternate=false):
    case_id=n
    var route=PathTest.new()
    route.recording=true
    route.capture_movie=false
    if alternate:
        if not has_alt(n):return
        route.plans=Extra.commands(n)
    elif not route.solve(n):
        tell("演示路线验证失败")
        return
    var reels=[]
    var prior=[]
    for plan in route.plans:
        var stage=Sim.new(n,prior.duplicate())
        var frames=[stage.photo()]
        for c in plan:
            stage.step(c)
            _expose(stage,frames,c)
        if frames.back().tick<stage.tick:frames.append(stage.photo())
        reels.append({"state":stage,"frames":frames})
        prior.append(stage.tape)
    if reels.is_empty() or not reels.back().state.won or (not alternate and reels.back().state.photo()!=route.s.photo()):
        tell("演示结局不一致")
        return
    reels.back()["result"]=reels.back().state.report()
    bonus_show=alternate
    guide=reels
    trailer=false
    archive=false
    level=n
    _guide_round(0)

func _guide_round(i):
    guide_index=clampi(i,0,guide.size()-1)
    sim=guide[guide_index].state
    film=guide[guide_index].frames
    frame=film[0]
    view.set_case(sim)
    go("movie")
    overview=true

func _switch_take(i):
    if guide.is_empty():return
    var stopped=paused_film
    var wide=overview
    _guide_round(i)
    paused_film=stopped
    overview=wide

func _toggle_projection():
    if mode!="movie":return
    if paused_film and playback>=sim.tick:_seek(0.)
    paused_film=not paused_film

func _step_projection(step:int):
    if mode!="movie":return
    paused_film=true
    var pos=clampf(playback,.0,sim.tick)
    _seek(floorf(pos+.00001)+1. if step>0 else ceilf(pos-.00001)-1.)

func _seek(at):
    if mode!="movie" or film.is_empty():return
    playback=clampf(at,0.,sim.tick)
    frame=_sample(playback)
    event_cursor=0
    while event_cursor<sim.events.size() and sim.events[event_cursor].t<playback:
        event_cursor+=1

# Action t is the input sampled on [t, t + 1]. The frame containing
# its result, and the key which caused it, live at the right endpoint.
func _film_point(s,at,span,full):
    var best=at
    var distance=minf(15.,6.*s.tick/span)
    for e in s.events:
        if e.tag not in hud.RECORDED_MARKS:continue
        if not full and e.id!=s.actors.size()-1 and e.tag!="handoff":continue
        var delta=absf(at-e.t-1.)
        if delta<distance:
            distance=delta
            best=minf(e.t+1.,s.tick)
    return best

func _seek_bar(x):
    if mode!="movie":return
    var fraction=clampf(x/1600.,0.,1.)
    var segments=1
    if not guide.is_empty():
        segments=guide.size()
        var idx=mini(segments-1,floori(fraction*segments))
        if idx!=guide_index:_switch_take(idx)
        fraction=clampf(fraction*segments-idx,.0,1.)
    paused_film=true
    var at=fraction*sim.tick
    _seek(_film_point(sim,at,1600./segments,guide.is_empty()) if fraction>0. and fraction<1. else at)

func _seek_event(step):
    var target=sim.tick if step==1 else 0
    var margin=.001 if paused_film else (13. if step<0 else .001)
    for e in sim.events:
        if e.tag not in hud.RECORDED_MARKS:continue
        var shown=mini(sim.tick,e.t+1)
        if step<0 and shown<playback-margin:target=shown
        elif step>0 and shown>playback+margin:
            target=shown
            break
    _seek(target)

func _fader(x):
    for b in hud.buttons:
        if b[1]!="@"+mixing:continue
        var amount=clampf((x-b[0].position.x-6.)/(b[0].size.x-12.),0.,1.)
        var value=snappedf(amount,.01)
        if mixing=="music":music=value
        if mixing=="effects":effects=value
        audio.mix(music*(.34 if mode=="pause" else 1.),effects)
        return

func _at_credits()->bool:
    return mode=="movie" and not guide.is_empty() and guide_index==guide.size()-1 and sim.won and playback>=sim.tick

func _guide_close():
    _home()
    go("cases")

func _rehearsal():
    var path=PathTest.new()
    path.recording=true
    if not path.solve(case_id):return
    level=case_id
    archive=false
    bonus_show=false
    sim=path.s
    view.set_case(sim)
    film=path.movie
    trailer=true
    summary=sim.report()
    go("movie")

func restart():
    _start(level,sim.tapes,false)

func _undo():
    if sim.tapes.is_empty():
        tell("还没有可撤销的录制")
        return
    _start(level,sim.tapes.slice(0,sim.tapes.size()-1),false)
    tell("已撤销上一次录制")

func _toggle():
    get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

func _input(e):
    if e is InputEventJoypadButton or e is InputEventJoypadMotion:
        if e is InputEventJoypadButton or absf(e.axis_value)>.38:pad_mode=true
        var signal_key=controls.event(e,mode)
        if not signal_key.is_empty():_button(signal_key[0],signal_key[1])
        return
    if e is InputEventMouseMotion:
        if e.relative.length()>3. and (mode!="play" or not controls.engaged()):pad_mode=false
        if seeking:
            _seek_bar(e.position.x)
            return
        if mixing!="":
            _fader(e.position.x)
            return
        if clearing and clearing_button and hud.hit(e.position)!="clear":_cancel_clear()
    if e is InputEventMouseButton:pad_mode=false
    if mode=="movie" and e is InputEventMouseButton and e.pressed and not seeking:
        if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            _step_projection(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
            return
    if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
        if e.pressed:
            var id=hud.hit(e.position)
            if id=="@film":
                before_seek=paused_film
                seeking=true
                _seek_bar(e.position.x)
            elif id in ["@music","@effects"]:
                mixing=id.substr(1)
                _fader(e.position.x)
            elif id!="": action(id)
            elif mode=="play" and not sim.timed_out:
                controls.mouse_hold=true
                _button(KEY_E,true)
        else:
            if seeking:
                _seek_bar(e.position.x)
                seeking=false
                paused_film=before_seek
            if mixing!="":
                _fader(e.position.x)
                mixing=""
                _save()
            _cancel_clear()
            controls.mouse_hold=false
            quick_hold=false
    if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:
        if mode=="play" and not sim.timed_out:
            if e.pressed and hud.hit(e.position)=="":controls.pointing=true
            elif not e.pressed and controls.pointing:
                controls.pointing=false
                keys[KEY_F]=true
                keys["aim"]=_cursor_aim()
    if not (e is InputEventKey) or e.echo: return
    pad_mode=false
    var code=e.keycode
    if e.physical_keycode in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_E,KEY_F,KEY_R,KEY_Z,KEY_T,KEY_X,KEY_Q]:code=e.physical_keycode
    _button(code,e.pressed)

func _cursor_aim()->Vector2:
    var m=get_viewport().get_mouse_position()
    var origin=view.cam.project_ray_origin(m)
    var ray=view.cam.project_ray_normal(m)
    if absf(ray.y)<.01:return Vector2.ZERO
    var p=origin-ray*origin.y/ray.y
    var d=Vector2(p.x,p.z)-sim.me().p
    return d.normalized() if d.length()>.25 else Vector2.ZERO

func _cancel_clear():
    clearing=false
    clearing_button=false
    clear_elapsed=.0
func _hold_clear(button=false):
    if not clearing:clear_elapsed=.0
    clearing=true
    clearing_button=button

func _button(code,down):
    if not down:
        if code in [KEY_X,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: _cancel_clear()
        return
    if code==KEY_F11:
        _toggle()
        return
    if code==KEY_ESCAPE:
        match mode:
            "settings","cases","end": go("menu")
            "play": go("pause")
            "pause": go("play")
            "intro": go("play")
            "rewind": _finish_rewind()
            "movie","win": action("print")
            "report": _home()
        return
    if mode in ["menu","settings","cases","report","end","pause","win"]:
        if mode=="pause" and code==KEY_X: _hold_clear()
        elif mode=="pause" and code==KEY_T: restart()
        elif mode=="pause" and code==KEY_Z: _undo()
        elif mode=="cases" and cinema and code==KEY_F and has_alt(case_id):action("alt"+str(case_id))
        elif mode=="report" and code==KEY_V: action("movie")
        elif mode=="report" and code==KEY_T: action("return")
        elif mode in ["menu","cases"] and code>=KEY_1 and code<=KEY_9: _shortcut(code-KEY_0)
        elif mode in ["menu","cases"] and code in [KEY_0,KEY_MINUS,KEY_EQUAL]:
            _shortcut(10+[KEY_0,KEY_MINUS,KEY_EQUAL].find(code))
        else:
            if clearing and code not in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:_cancel_clear()
            hud.navigate(code)
            if code in [KEY_A,KEY_W,KEY_S,KEY_D,KEY_UP,KEY_LEFT,KEY_RIGHT,KEY_DOWN]:audio.fx("keycap")
        return
    match mode:
        "intro":
            if code==KEY_ENTER or code==KEY_SPACE: go("play")
            elif code in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
                go("play")
                keys[code]=true
        "play":
            match code:
                KEY_T: restart()
                KEY_R: _record()
                KEY_Z: _undo()
                KEY_X: _hold_clear()
                KEY_E,KEY_F,KEY_SPACE,KEY_W,KEY_A,KEY_S,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN: keys[code]=true
                KEY_ENTER:
                    if sim.timed_out or sim.me().caught or sim.me().escaped:
                        if sim.locked: restart()
                        else: _record()
        "rewind":
            if code in [KEY_R,KEY_SPACE,KEY_ENTER]: _finish_rewind()
        "movie":
            match code:
                KEY_SPACE: _toggle_projection()
                KEY_Q: action("speed")
                KEY_COMMA: _step_projection(-1)
                KEY_PERIOD: _step_projection(1)
                KEY_HOME,KEY_END:
                    paused_film=true
                    _seek(0. if code==KEY_HOME else float(sim.tick))
                KEY_V,KEY_TAB: overview=not overview
                KEY_ENTER,KEY_KP_ENTER: action("perform" if _at_credits() else "print")
                KEY_DOWN:
                    if _at_credits():action("alternate")
                KEY_R: action("movie")
                KEY_LEFT: action("prev_take" if not guide.is_empty() else "back_event")
                KEY_RIGHT: action("next_take" if not guide.is_empty() else "next_event")

func _shortcut(num):
    if mode=="cases" and num<=Book.PER_CHAPTER:
        num+=Book.group(case_id)*Book.PER_CHAPTER
    var target=Book.id_at(num)
    if mode=="cases" and cinema:_solution(target)
    else:_start(target)

func action(id):
    if id=="":return
    audio.fx("click")
    if hud.has_method("consume") and hud.consume(id):return
    match id:
        "start": _start(next_case())
        "resume":
            if mode=="menu":
                var copies=saved_tapes
                var where=saved_level
                saved_tapes=[]
                saved_level=0
                _start(where,copies,false)
            else: go("play")
        "cases":
            cinema=false
            go("cases")
        "cinema":
            cinema=true
            go("cases")
        "settings": go("settings")
        "home": _home()
        "quit": _shutdown()
        "preview": _rehearsal()
        "retry": restart()
        "undo": _undo()
        "clear": _hold_clear(true)
        "pause": go("pause")
        "save": _record()
        "fast": quick_hold=true
        "fullscreen": _toggle()
        "movie":
            if not guide.is_empty():_guide_round(guide_index)
            else:go("movie")
        "perform":
            if _at_credits():
                cinema=false
                _start(level)
        "alternate":
            if _at_credits():_solution(level,not bonus_show)
        "back_event": _seek_event(-1)
        "next_event": _seek_event(1)
        "prev_take":_switch_take(guide_index-1)
        "next_take":
            if guide_index+1<guide.size():_switch_take(guide_index+1)
            else:_guide_close()
        "print":
            if not guide.is_empty():_guide_close()
            elif trailer: _guide_close()
            else: go("report")
        "next":
            if saved_level==level:saved_tapes=[]
            var following=Book.after(level)
            if following==0: go("end")
            else: _start(following)
        "view": overview=not overview
        "speed":
            if mode=="movie":speed_slot=(speed_slot+1)%FILM_RATES.size()
        "freeze": _toggle_projection()
        "return":
            var old=sim.tapes.duplicate()
            _start(level,old,false)
        "again": _start(level,[],false)
        _:
            if id.begins_with("case"): _start(int(id.substr(4)))
            if id.begins_with("guide"): _solution(int(id.substr(5)))
            if id.begins_with("alt"): _solution(int(id.substr(3)),true)
            if id.begins_with("reel"): _open_film(int(id.substr(4)))
            if id.begins_with("best"): _open_film(int(id.substr(4)),true)
            if id.begins_with("music") or id.begins_with("effects"):
                var change=0.1 if id.ends_with("+") else -0.1
                if id.begins_with("music"): music=clampf(music+change,0.,1.)
                else: effects=clampf(effects+change,0.,1.)
                audio.mix(music*(0.34 if mode=="pause" else 1.0),effects)
                _save()

func _notification(what):
    if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_MOUSE_EXIT] and clearing:_cancel_clear()
    if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_MOUSE_EXIT]:
        seeking=false
        if mixing!="":
            mixing=""
            _save()
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not testing:
        controls.clear()
        if mode=="play" and started:go("pause")

func _held(k):
    return Input.is_physical_key_pressed(k) or keys.has(k) or controls.held.has(k) or (k==KEY_E and controls.mouse_hold) or (k==KEY_Q and quick_hold)
func _physics_process(delta):
    quick_wait=false
    if mode!="play" or sim.timed_out: return
    if flash_stop>0.:
        flash_stop-=delta
        return
    var d=Vector2(float(_held(KEY_D) or _held(KEY_RIGHT))-float(_held(KEY_A) or _held(KEY_LEFT)),float(_held(KEY_S) or _held(KEY_DOWN))-float(_held(KEY_W) or _held(KEY_UP)))
    if d==Vector2.ZERO and controls.axes.length()>.22:
        d=controls.direction(controls.axes)
        if d.length()>.21:pad_mode=true
    if keys.has(KEY_E): try_interact=9
    var use=keys.has(KEY_E) or (try_interact>0 and sim.nearest(sim.me()) not in ["","deliver","exit"])
    if use and sim.nearest(sim.me())!="":try_interact=0
    try_interact=maxi(0,try_interact-1)
    var c=Sim.command(d,_held(KEY_SHIFT),use,_held(KEY_E),keys.has(KEY_F),keys.has(KEY_SPACE))
    var aiming=keys.get("aim",Vector2.ZERO)
    if controls.pointing:aiming=_cursor_aim()
    elif controls.aim.length()>.34:aiming=controls.direction(controls.aim).normalized()
    if aiming.length_squared()>.5:c.aim=aiming
    keys.clear()
    # Waiting advances the whole simulation. Every empty tick is still recorded.
    quick_wait=_held(KEY_Q) and d==Vector2.ZERO and not c.use and not c.toss and not c.ram and not sim.me().dash and not sim.me().vault
    if not quick_wait and not started and d==Vector2.ZERO and not c.use and not c.toss and not c.ram:
        if waiting<0.:return
        waiting-=delta
        if waiting>0.:return
    advance(c)
    if quick_wait:
        for k in 3:
            if mode!="play" or sim.timed_out or flash_stop>0.:break
            advance(Sim.command(Vector2.ZERO,false,false,c.hold))

func advance(c):
    if mode!="play" or sim.won or sim.timed_out: return
    started=true
    sim.step(c)
    _expose(sim,film,c)
    _sounds(sim.tick,true)
    if sim.won:
        _score_once()
        go("win")
        return
    if sim.alarm>=0: track("alarm")
    foot_timer-=Sim.DT
    if foot_timer<=0:
        for i in range(sim.actors.size()-1,-1,-1):
            var a=sim.actors[i]
            if a.pace>0.15 and not a.ride:
                audio.fx("move",clampf(a.p.x/11.,-1,1))
                foot_timer=0.226/a.pace
                break

func _sounds(at,live):
    while event_cursor<sim.events.size() and sim.events[event_cursor].t<at:
        var e=sim.events[event_cursor]
        if e.tag not in ["win","diverge"]: audio.fx(e.tag,clampf(e.p.x/11.,-1,1))
        if live and pad_mode and (e.id==sim.me().id or e.tag=="win"):controls.shake(e.tag)
        if live and e.tag in ["smash","crash"]: flash_stop=0.052
        event_cursor+=1

# Film normally costs one photo per two ticks. A hand-off, collision,
# button edge or state change also gets its exact odd-tick exposure.
# Older albums and trailers can still use the original regular spacing.
func _expose(stage,frames,c):
    if stage.tick%2==0 or stage.locked or stage.won or stage.timed_out or c.use or c.ram or c.toss or (not stage.events.is_empty() and stage.events.back().t>=stage.tick-1):
        frames.append(stage.photo())

func _sample(at):
    var lo=0
    var hi=film.size()
    while hi>lo:
        var mid=(lo+hi)>>1
        if film[mid].tick>at:hi=mid
        else:lo=mid+1
    var i=maxi(lo-1,0)
    if i+1>=film.size(): return film.back()
    var a=film[i]
    var b=film[i+1]
    var k=clampf((at-a.tick)/maxf(1.,b.tick-a.tick),0.,1.)
    if k>=1.0:return b
    var f=a.duplicate(true)
    for j in a.actors.size():
        f.actors[j].p=a.actors[j].p.lerp(b.actors[j].p,k)
        f.actors[j].step=lerpf(a.actors[j].step,b.actors[j].step,k)
    for key in a.items:
        if a.items[key].owner==b.items[key].owner:
            f.items[key].p=a.items[key].p.lerp(b.items[key].p,k)
            f.items[key].height=lerpf(a.items[key].height,b.items[key].height,k)
    f.car.p=a.car.p.lerp(b.car.p,k)
    f.guard.p=a.guard.p.lerp(b.guard.p,k)
    for j in f.gates.size():f.gates[j].v=lerpf(a.gates[j].v,b.gates[j].v,k)
    f.door=lerpf(a.door,b.door,k)
    return f

var lens=preload("res://lens.gd").new()

func _cut(at):
    if overview:return [0.,Vector2.ZERO]
    return lens.pose(sim,film,at)

func _process(delta):
    var dt=minf(delta,0.08)
    var key_repeat=controls.repeat(dt,mode)
    if key_repeat>0 and pad_mode:_button(key_repeat,true)
    clock+=dt
    since+=dt
    if clearing:
        clear_elapsed+=dt
        if clear_elapsed>=1.2:
            if saved_level==level:saved_tapes=[]
            _start(level,[],false)
            tell("全案录制已清空")
    else: clear_elapsed=0.
    if mode=="intro" and since>=1.1: go("play")
    if mode=="rewind" and since>=0.52: _finish_rewind()
    if mode=="win" and since>2.3: go("movie")
    frame=sim
    var roof=0.0
    var zoom=0.0
    var focus=Vector2.ZERO
    if mode in ["menu","settings","cases","end"]: roof=1.
    if mode=="intro": roof=1.-smoothstep(0.,1.1,since)
    if mode=="rewind": frame=_sample((1.-since/0.52)*sim.tick)
    if mode=="movie":
        if not paused_film:
            var speed=FILM_RATES[speed_slot]
            if playback>sim.tick:speed=1.
            var final_detail=speed_slot==0 and playback>sim.tick-44 and guide.is_empty()
            playback+=dt*speed*(34.0 if final_detail else 60.0)
        frame=_sample(playback)
        _sounds(playback,false)
        var cut=_cut(playback)
        zoom=cut[0]
        focus=cut[1]
        if playback>sim.tick+39.:
            if not guide.is_empty():
                if guide_index+1<guide.size():_switch_take(guide_index+1)
                else:
                    paused_film=true
                    playback=sim.tick
            elif trailer: _guide_close()
            else: go("report")
    if mode=="win":
        zoom=smoothstep(0.,0.68,since)*0.86
        focus=sim.items.loot.p
    if mode=="report":
        for j in 3:
            var hit=.41+j*.09
            if hit<=since and hit>since-dt and summary.stars[j]:
                audio.fx("star",.37,[1.,1.26,1.5][j])
        if since>=.29 and since-dt<.29:audio.fx("stamp",-.24)
        zoom=0.72
        focus=sim.items.loot.p
    view.show_frame(frame,clock,roof,mode=="rewind",zoom,focus,mode in ["win","movie","report"])
    hud.queue_redraw()
