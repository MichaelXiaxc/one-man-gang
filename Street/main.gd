extends Node
const Sim=preload("res://sim.gd")
const Scene=preload("res://scene.gd")
const Audio=preload("res://sound.gd")
const UI=preload("res://ui.gd")
const PathTest=preload("res://routes.gd")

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
var keys={}
var film=[]
var overview=false
var playback=0.
var paused_film=false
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
var try_interact=0
var waiting=0.
var quick_wait=false
var album_ok=true
var savefile="user://crew4_shift.cfg"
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
var team_number=0

func _ready():
    testing=OS.get_cmdline_user_args().has("test")
    if testing: savefile="user://test_crew4_shift.cfg"
    _read()
    get_window().title="团伙作案   /   现场版 · 十六案   /   ONE MAN GANG"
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

func _read():
    if config.load(savefile)!=OK:return
    stats=config.get_value("record","best",{})
    music=config.get_value("mix","music",music)
    effects=config.get_value("mix","effects",effects)

func _save():
    config.set_value("record","opened",unlocked)
    config.set_value("record","best",stats)
    config.set_value("mix","music",music)
    config.set_value("mix","effects",effects)
    config.save(savefile)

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
    _save()
    _save_film()

func _movie_path(n):
    return "user://%screw4_reel_%02d.omg"%["test_" if testing else "",n]

func _save_film():
    # One independent record of the last success in each location. No gameplay
    # is run when it is loaded. Tapes are included for returning to the set.
    var path=_movie_path(level)
    var file=FileAccess.open_compressed(path+".tmp",FileAccess.WRITE,FileAccess.COMPRESSION_FASTLZ)
    album_ok=file!=null
    if not album_ok:return
    file.store_var([1,summary,sim.events,film,sim.tapes,sim.tape])
    file.close()
    album_ok=DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK

func _open_film(n):
    var file=FileAccess.open_compressed(_movie_path(n),FileAccess.READ,FileAccess.COMPRESSION_FASTLZ)
    var pack=file.get_var(false) if file!=null else null
    if typeof(pack)!=TYPE_ARRAY or pack.size()!=6 or pack[0]!=1 or typeof(pack[1])!=TYPE_DICTIONARY or pack[1].get("level",0)!=n or pack[3].is_empty():
        tell("录像缺失，请重新完成这起案件")
        return
    level=n
    summary=pack[1]
    film=pack[3]
    sim=Sim.new(level,pack[4])
    sim.tape=pack[5]
    sim.events=pack[2]
    for key in film.back():sim.set(key,film.back()[key])
    frame=sim
    archive=true
    trailer=false
    view.set_case(sim)
    go("movie")

func track(what):
    if current_track!=what or team_number!=sim.actors.size():
        current_track=what
        team_number=sim.actors.size()
        audio.score(what,team_number)

func go(state):
    mode=state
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
        "movie":
            if current_track=="movie":track("off")
            track("movie")
            playback=0.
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
    guide=[]
    film=[]
    go("menu")

func _record():
    if sim.locked:
        tell("电源已断  /  按 T 从本轮开头重试")
        return
    if not started or sim.tape.size()<3:
        tell("先行动，再按 R 留下一个自己")
        return
    go("rewind")

func _finish_rewind():
    var prior=sim.tapes.duplicate()
    prior.append(sim.tape)
    _start(level,prior,false)

# Separate read-only reels. A guide never uses the live scoring / save code.
# Rebuild every round from the same controls used by the offline MP4 recorder,
# then display only snapshots, including setup, capture and unsuccessful E.
func _solution(n):
    var route=PathTest.new()
    route.recording=true
    if not route.solve(n):
        tell("演示路线验证失败")
        return
    var reels=[]
    var prior=[]
    for plan in route.plans:
        var stage=Sim.new(n,prior.duplicate())
        var frames=[stage.photo()]
        for c in plan:
            stage.step(c)
            if stage.tick%2==0:frames.append(stage.photo())
        if stage.tick%2:frames.append(stage.photo())
        reels.append({"state":stage,"frames":frames})
        prior.append(stage.tape)
    if reels.back().state.photo()!=route.s.photo():
        tell("演示结局不一致")
        return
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

func _guide_close():
    _home()
    go("cases")

func _rehearsal():
    var path=PathTest.new()
    path.recording=true
    if not path.solve(1): return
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
    if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
        if e.pressed:
            var id=hud.hit(e.position)
            if id!="": action(id)
        else: clearing=false
    if not (e is InputEventKey) or e.echo: return
    var code=e.keycode
    if e.physical_keycode in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_E,KEY_F,KEY_R,KEY_Z,KEY_T,KEY_X]:code=e.physical_keycode
    if not e.pressed:
        if code in [KEY_X,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: clearing=false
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
        if mode=="pause" and code==KEY_X: clearing=true
        elif mode=="pause" and code==KEY_T: restart()
        elif mode=="pause" and code==KEY_Z: _undo()
        elif mode=="menu" and code==KEY_H: _rehearsal()
        elif mode=="report" and code==KEY_V: action("movie")
        elif mode=="report" and code==KEY_T: action("return")
        elif mode in ["menu","cases"] and code>=KEY_1 and code<=KEY_9: _start(code-KEY_0)
        elif mode in ["menu","cases"] and code in [KEY_0,KEY_MINUS,KEY_EQUAL]:
            _start(10+[KEY_0,KEY_MINUS,KEY_EQUAL].find(code))
        else: hud.navigate(code)
        return
    match mode:
        "intro":
            if code==KEY_ENTER or code==KEY_SPACE: go("play")
        "play":
            match code:
                KEY_T: restart()
                KEY_R: _record()
                KEY_Z: _undo()
                KEY_X: clearing=true
                KEY_E,KEY_F,KEY_SPACE,KEY_W,KEY_A,KEY_S,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN: keys[code]=true
                KEY_ENTER:
                    if sim.timed_out or sim.me().caught:
                        if sim.locked: restart()
                        else: _record()
        "rewind":
            if code in [KEY_R,KEY_SPACE,KEY_ENTER]: _finish_rewind()
        "movie":
            match code:
                KEY_SPACE: paused_film=not paused_film
                KEY_V,KEY_TAB: overview=not overview
                KEY_ENTER: action("print")
                KEY_R: action("movie")
                KEY_LEFT: if not guide.is_empty():action("prev_take")
                KEY_RIGHT: if not guide.is_empty():action("next_take")

func action(id):
    if id=="":return
    audio.fx("click")
    match id:
        "start": _start(1)
        "resume":
            if mode=="menu": _start(saved_level,saved_tapes,false)
            else: go("play")
        "cases": go("cases")
        "settings": go("settings")
        "home": _home()
        "quit": get_tree().quit()
        "preview": _rehearsal()
        "retry": restart()
        "undo": _undo()
        "clear": clearing=true
        "pause": go("pause")
        "save": _record()
        "fullscreen": _toggle()
        "movie":
            if not guide.is_empty():_guide_round(guide_index)
            else:go("movie")
        "prev_take":_guide_round(guide_index-1)
        "next_take":
            if guide_index+1<guide.size():_guide_round(guide_index+1)
            else:_guide_close()
        "print":
            if not guide.is_empty():_guide_close()
            elif trailer: _home()
            else: go("report")
        "next":
            saved_tapes=[]
            if level>=Sim.TOTAL: go("end")
            else: _start(level+1)
        "view": overview=not overview
        "freeze": paused_film=not paused_film
        "return":
            var old=sim.tapes.duplicate()
            if not sim.locked: old.append(sim.tape)
            _start(level,old,false)
        "again": _start(level,[],false)
        _:
            if id.begins_with("case"): _start(int(id.substr(4)))
            if id.begins_with("guide"): _solution(int(id.substr(5)))
            if id.begins_with("reel"): _open_film(int(id.substr(4)))
            if id.begins_with("music") or id.begins_with("effects"):
                var change=0.1 if id.ends_with("+") else -0.1
                if id.begins_with("music"): music=clampf(music+change,0.,1.)
                else: effects=clampf(effects+change,0.,1.)
                audio.mix(music*(0.34 if mode=="pause" else 1.0),effects)
                _save()

func _notification(what):
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and started and not testing: go("pause")

func _held(k):
    return Input.is_physical_key_pressed(k) or keys.has(k)
func _physics_process(delta):
    quick_wait=false
    if mode!="play" or sim.timed_out: return
    if flash_stop>0.:
        flash_stop-=delta
        return
    var d=Vector2(float(_held(KEY_D) or _held(KEY_RIGHT))-float(_held(KEY_A) or _held(KEY_LEFT)),float(_held(KEY_S) or _held(KEY_DOWN))-float(_held(KEY_W) or _held(KEY_UP)))
    if keys.has(KEY_E): try_interact=9
    var use=keys.has(KEY_E) or (try_interact>0 and sim.nearest(sim.me()) not in ["","deliver","exit"])
    if use and sim.nearest(sim.me())!="":try_interact=0
    try_interact=maxi(0,try_interact-1)
    var c=Sim.command(d,_held(KEY_SHIFT),use,_held(KEY_E),keys.has(KEY_F),keys.has(KEY_SPACE))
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
    if sim.tick%2==0 or sim.won or sim.timed_out: film.append(sim.photo())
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
        if e.tag not in ["win","exit","pass","diverge"]: audio.fx(e.tag,clampf(e.p.x/11.,-1,1))
        if live and e.tag in ["smash","crash"]: flash_stop=0.052
        event_cursor+=1

func _sample(at):
    var i=clampi(floori(at/2),0,film.size()-1)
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

func _cut(at):
    if overview: return [0.0,Vector2.ZERO]
    var target=frame.items.loot.p
    var zoom=0.
    for e in sim.events:
        if not e.tag in ["pass","cart","caught","save","crash","smash","take","power","cat"]:continue
        var k=at-e.t
        if k< -22 or k>60 or at<22: continue
        var kzoom=0.89*smoothstep(-22.,-4.,k)*(1.-smoothstep(30.,60.,k))*smoothstep(22.,48.,at)
        if kzoom>zoom:
            zoom=kzoom
            target=e.p
    var final=smoothstep(float(sim.tick)-98.,float(sim.tick)-18.,at) if sim.won else 0.
    if final>0.0:
        zoom=lerpf(zoom,1.,final)
        target=target.lerp(frame.items.loot.p,final)
    return [zoom,target]

func _process(delta):
    var dt=minf(delta,0.08)
    clock+=dt
    since+=dt
    if clearing:
        clear_elapsed+=dt
        if clear_elapsed>=1.2:
            saved_tapes=[]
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
            playback+=dt*(34.0 if playback>sim.tick-44 and guide.is_empty() else 60.0)
        frame=_sample(playback)
        _sounds(playback,false)
        var cut=_cut(playback)
        zoom=cut[0]
        focus=cut[1]
        if playback>sim.tick+39.:
            if not guide.is_empty():
                if guide_index+1<guide.size():_guide_round(guide_index+1)
                else:
                    paused_film=true
                    playback=sim.tick
            elif trailer: _home()
            else: go("report")
    if mode=="win":
        zoom=smoothstep(0.,0.68,since)*0.86
        focus=sim.items.loot.p
    if mode=="report":
        zoom=0.72
        focus=sim.items.loot.p
    view.show_frame(frame,clock,roof,mode=="rewind",zoom,focus,mode in ["win","movie","report"])
    hud.queue_redraw()
