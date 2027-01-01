extends SceneTree
## Run as an external main loop over a private, imported copy of Street.
## One physics update per input, one HUD draw per exported picture.
const World = preload("res://sim.gd")
const Book = preload("res://lineup.gd")
const Routes = preload("res://routes.gd")
const Extra = preload("res://second_bill.gd")

class CameraSound:
    extends "res://sound.gd"
    # The game normally measures duplicate-cue cooldowns against wall time.
    # The offline writer runs faster or slower than wall time.
    func _clock_ms() -> int:
        return roundi(Engine.get_physics_frames()*1000./World.HZ)

class Screen:
    extends "res://ui.gd"
    var variant="A"
    var total=1
    var frames=[]
    var down={}
    var impulse={}
    const ACTIONS={KEY_E:"E",KEY_SPACE:"SPACE",KEY_F:"F",KEY_R:"R"}
    const KEYS=[[KEY_W,"W"],[KEY_A,"A"],[KEY_S,"S"],[KEY_D,"D"],[KEY_SHIFT,"SHIFT"],
                [KEY_E,"E"],[KEY_F,"F"],[KEY_SPACE,"SPACE"],[KEY_R,"R"]]
    func press(code):
        if ACTIONS.has(code):
            impulse[code]=g.clock+.29
    func commit_picture():
        if g:
            frames.append([g.mode,g.sim.tapes.size(),g.sim.tick])
    func _clapper(s,f,_live):
        super._clapper(s,f,false)
        var stock=GOLD if variant=="A" else MINT
        push(1512.,42.,.025)
        ticket(-57.,-20.,114.,40.,stock,0.,4.)
        glyph("reel",-31.,0.,26.,INK,stock,-g.clock*1.3)
        txt("正片" if variant=="A" else "加映",15.,-1.,22.,INK,heavy,CENTER)
        pop()
    func crew(f):
        if f.actors.size()<=5:
            _cast_row(f,272.,862.,216.)
            return
        # Keep all six masks on the film. The live desk normally truncates
        # the oldest actor to "+1", which would collide with the take ticket.
        var count=f.actors.size()
        var step=minf(36.,218./count)
        for j in count:
            var actor=f.actors[j]
            var active=j==count-1
            var x=380.+(j-(count-1)*.5)*step
            var y=860. if active else 862.
            var radius=step*(.54 if active else .456)
            dot(x,y,radius,INK)
            ring(x,y,radius,GOLD if active else ink(MASK_HUES[j%6],.72),2.2 if active else 1.55)
            mask(j,x,y+1.,radius*1.73,fmod(g.clock*.34+.102*j,1.)<.032)
            if actor.caught or actor.escaped:
                dot(x,y,radius*.92,ink(NIGHT,.59))
                glyph("caught" if actor.caught else "check",x,y,radius*1.23,RED if actor.caught else MINT)
    func _deck(s,f,live):
        _cue_roll(s)
        var i=s.tapes.size()
        var tint=MASK_HUES[i%6]
        fade(0,776,1600,124,ink(NIGHT,.93),3)
        rect(0.,824.,1600.,76.,NIGHT)
        line(0,824.,1600.,824.,ink(tint,.58),1.45)
        push(142.,862.,-.018)
        ticket(-117.,-24.,234.,48.,tint,111.,5.)
        dash(6.,-18.,6.,18.,ink(INK,.58),1.65,4.)
        dot(-84.,0.,21.,INK)
        mask(i,-84.,1.,39.)
        txt(Sim.MASKS[i%Sim.MASKS.size()],-31.,-1.,23.,INK,heavy,CENTER)
        txt("%02d/%02d"%[i+1,total],62.,0.,25.,INK,mono,CENTER)
        pop()
        crew(f)
        _timeline(s,f,549.,860.,406.)
        var pos=995.
        for pair in KEYS:
            var code=pair[0]
            var label=pair[1]
            var light=(down.has(code) and live) or impulse.get(code,-1.)>g.clock
            if not live and code==KEY_R:light=true
            var fg=(GOLD if ACTIONS.has(code) else MINT) if light else Color("8495aa")
            var w=key_width(label,39.)
            key(label,pos+w*.5,862.,fg,39.,light)
            pos+=w+9.
    func _won():
        super._won()
        var r=g.summary
        if r.is_empty():return
        rect(0.,803.,417.,97.,NIGHT)
        rect(1194.,803.,406.,97.,NIGHT)
        var i=r.winner
        var tint=MASK_HUES[i%6]
        glyph("deliver",66.,844.,37.,tint,NIGHT)
        txt("%s交货"%Sim.MASKS[i%Sim.MASKS.size()],105.,844.,26.,PAPER,heavy)
        key("E",248.,845.,GOLD,37.,true)
        txt("撤离  %d / %d"%[r.escaped,r.count],1346.,844.,23.,MINT,heavy,RIGHT)
        line(1375.,829.,1375.,860.,ink(PAPER,.42),1.25)
        txt("%05.2f s"%(r.tick/60.),1541.,844.,27.,PAPER,mono,RIGHT)

class Booth:
    extends "res://main.gd"
    var held={}
    func _read():
        testing=true
    func _save():
        pass
    func _save_film():
        pass
    func _held(k):
        return held.has(k) or keys.has(k)
    func edge(k,pressed):
        var e=InputEventKey.new()
        e.keycode=k
        e.physical_keycode=k
        e.pressed=pressed
        _input(e)
        if pressed:hud.press(k)
    func issue(c):
        var next={}
        if c.d.y<0:next[KEY_W]=true
        if c.d.y>0:next[KEY_S]=true
        if c.d.x<0:next[KEY_A]=true
        if c.d.x>0:next[KEY_D]=true
        if c.use or c.hold:next[KEY_E]=true
        if c.toss:next[KEY_F]=true
        if c.ram:next[KEY_SPACE]=true
        if c.run:next[KEY_SHIFT]=true
        for k in held:
            if not next.has(k):edge(k,false)
        for k in next:
            if not held.has(k):edge(k,true)
        held=next
        hud.down=held
        _physics_process(Sim.DT)
    func clear_buttons():
        for k in held:edge(k,false)
        held={}
        hud.down={}
        hud.impulse.clear()

var game
func _initialize():
    start.call_deferred()

func fail(reason):
    push_error(str(reason))
    quit(1)

func line_up():
    var catalog=[]
    for n in Book.ORDER:
        var group=Book.group(n)
        catalog.append({
            "id":Book.number(n),"source_id":n,"name":World.TITLE[n],"object":World.OBJECT[n],
            "chapter":group+1,"chapter_name":Book.CHAPTERS[group] if group<Book.CHAPTERS.size() else "第 %d 幕"%(group+1),
            "limit":World.TIME[n],"alt":Extra.REELS.has(n)
        })
    return catalog

func frame():
    return game.hud.frames.size()

func start():
    var args=OS.get_cmdline_user_args()
    var lineup=line_up()
    if args.size()==1 and args[0]=="catalog":
        print("FR_CATALOG ",JSON.stringify(lineup))
        quit()
        return
    if args.size()!=2 or not args[0].is_valid_int() or args[1] not in ["A","B"]:
        return fail("Expected display number and A or B")
    var num=int(args[0])
    if num<1 or num>lineup.size():
        return fail("Invalid display number")
    var row=lineup[num-1]
    var level=row.source_id
    var variant=args[1]
    if num!=row.id or Book.id_at(num)!=level:
        return fail("Display number and internal case disagree")
    var plan=Routes.new()
    plan.recording=true
    plan.capture_movie=false
    if variant=="A":
        if not plan.solve(level):return fail("Primary plan failed: "+str(plan.errors))
    else:
        plan.plans=Extra.commands(level)
    if plan.plans.is_empty():return fail("No commands")
    var expected=[]
    var team=[]
    for tape in plan.plans:
        var stage=World.new(level,team.duplicate())
        for c in tape:stage.step(c)
        if tape.is_empty() or stage.tick!=tape.size():
            return fail("Empty or overlong reference take")
        expected.append(stage)
        team.append(stage.tape)
    if not expected.back().won:return fail("Reference did not win")
    if variant=="A" and (plan.s.photo()!=expected.back().photo() or plan.s.events!=expected.back().events):
        return fail("Primary solution drift")
    row.merge({"variant":variant,"rounds":[],"fps":30,
        "hz":World.HZ,"version":ProjectSettings.get_setting("application/config/version")})
    if ProjectSettings.get_setting("threading/worker_pool/max_threads")!=1:
        return fail("Use a private capture copy with one shader worker")
    print("FR_START ",num,variant," ",World.TITLE[level]," ",plan.plans.size()," takes, user=",OS.get_user_data_dir())
    game=Booth.new()
    game.hud.free()
    game.audio.free()
    game.hud=Screen.new()
    game.hud.total=plan.plans.size()
    game.hud.variant=variant
    game.audio=CameraSound.new()
    game.name="FilmRoom"
    root.add_child(game)
    game.set_process_input(false)
    game.hud.set_process_input(false)
    RenderingServer.frame_post_draw.connect(game.hud.commit_picture)
    game.set_physics_process(false)
    game.audio.readout_enabled=false
    game.audio._rng.seed=958000+num
    game._start(level,[],true)
    while game.mode=="intro":await process_frame
    for index in plan.plans.size():
        var tape=plan.plans[index]
        if game.mode!="play" or game.sim.tick!=0 or game.sim.tapes.size()!=index:
            return fail("Reset failure in take "+str(index+1))
        game.clear_buttons()
        var info={"id":index+1,"start":frame()-1,"events":[],"buttons":[],
            "tint":game.hud.MASK_HUES[index%6].to_html(false),
            "mask":World.MASKS[index%World.MASKS.size()],"ticks":tape.size()}
        row.rounds.append(info)
        print("FR_ROUND ",index+1," at ",info.start," ticks=",tape.size()," ",info.mask)
        while frame()<info.start+14:await process_frame
        var cursor=0
        var held_from=-1
        for c in tape:
            await physics_frame
            while game.flash_stop>0.:
                game._physics_process(World.DT)
                await physics_frame
            var t=game.sim.tick
            if game.mode!="play" or game.sim.won or game.sim.timed_out:
                return fail("Input outside live play at tick "+str(t))
            if t==0:
                info.first=frame()
            var target=game.sim.nearest(game.sim.me()) if c.use else ""
            if c.hold and held_from<0:held_from=t
            if not c.hold and held_from>=0:
                if t-held_from>=14:
                    info.buttons.append({"frame":frame(),"t":t,"key":"松开 E","target":""})
                held_from=-1
            for pair in [["use","E"],["ram","空格"],["toss","F"]]:
                if c.get(pair[0],false):
                    info.buttons.append({"frame":frame(),"t":t,"key":pair[1],"target":target})
            game.issue(c)
            if game.sim.tick!=t+1:
                return fail("Unaccepted keyboard input at tick "+str(t))
            while cursor<game.sim.events.size():
                var e=game.sim.events[cursor]
                info.events.append({"t":e.t,"frame":frame(),"tag":e.tag,"id":e.id,"text":e.text})
                cursor+=1
        if game.sim.tick!=tape.size() or game.sim.events!=expected[index].events or game.sim.photo()!=expected[index].photo():
            return fail("Native keyboard replay differs in take "+str(index+1))
        info.last=frame()
        info.caught=game.sim.me().caught
        if index+1<plan.plans.size():
            # Show the last state, including failed attempts. The standby
            # pictures do not append any simulated inputs to the recorded tape.
            while frame()<info.last+4:await process_frame
            await physics_frame
            info.rewind=frame()
            info.buttons.append({"frame":frame(),"key":"E + R" if held_from>=0 else "R","t":game.sim.tick,"target":""})
            game.edge(KEY_R,true)
            game.edge(KEY_R,false)
            if game.mode!="rewind":return fail("Rewind refused")
            game.clear_buttons()
            while game.mode=="rewind":await process_frame
    var sim=game.sim
    var id=sim.winner
    var tick=sim.tick-1
    if game.mode!="win" or not sim.won or id<0 or id>=plan.plans.size() or sim.report()!=expected.back().report():
        return fail("Incorrect victory")
    if tick<0 or tick>=plan.plans[id].size() or not plan.plans[id][tick].use:
        return fail("Delivery missing a physical E press")
    if sim.events.size()<2 or sim.events[-2].tag!="handoff" or sim.events[-1].tag!="win" or sim.events[-2].id!=id or sim.events[-2].t!=tick:
        return fail("Missing handoff")
    row.winner=id+1
    row.win_tick=tick
    row.win_frame=frame()
    row.summary=sim.report()
    while game.since<2.14 and game.mode=="win":await process_frame
    if game.mode!="win":return fail("Missed the winning cut")
    row.frames=frame()
    # Read every exported HUD draw, so off-by-one errors in rewind or
    # standby time cannot silently shift subsequent chapter markers.
    var timeline=game.hud.frames
    for j in row.rounds.size():
        var r=row.rounds[j]
        r.end=row.rounds[j+1].start if j+1<row.rounds.size() else row.frames
        r.end_play=r.get("rewind",row.win_frame)
        if timeline[r.start]!=["play",j,0] or timeline[r.first][2]<=0:
            return fail("Rendered start disagrees: "+str([r,timeline[r.start],timeline[r.first]]))
        for f in range(r.start,r.end):
            var mode="play" if f<r.end_play else "rewind" if j+1<row.rounds.size() else "win"
            if timeline[f][0]!=mode or timeline[f][1]!=j:
                return fail("Bad picture at "+str([f,mode,timeline[f]]))
        for e in r.events:
            if (e.frame>r.first and timeline[e.frame-1][2]>e.t) or timeline[e.frame][2]<=e.t:
                return fail("Bad event frame "+str(e))
    game.set_process(false)
    game.audio.silence()
    print("FR_OK ",JSON.stringify(row))
    await create_timer(.29).timeout
    quit()
