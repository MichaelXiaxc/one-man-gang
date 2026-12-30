extends SceneTree
## Official captures are live inputs, never the menu's prerecorded guide.
## The production script is outside res://. Only persistence is overridden.
const Plans = preload("res://routes.gd")
const World = preload("res://sim.gd")

class ReviewGame:
    extends "res://main.gd"
    func _read():
        testing=true
        savefile="user://never_written_review4.cfg"
    func _save():
        pass
    func _save_film():
        pass

class Legend:
    extends Control
    const INK=Color("080e20")
    const GOLD=Color("ffe348")
    const MINT=Color("44f5d7")
    const PAPER=Color("fff6dd")
    const BINDINGS=[["W",43],["A",43],["S",43],["D",43],["Shift",91],["E",47],["F",47],["空格",72],["R",47]]
    var game
    var index=0
    var notes=[]
    var cmd={}
    var flash={}
    var delivered=-1
    var min_size=25
    func prepare(r):
        index=r
        cmd={}
        flash.clear()
    func press(c):
        cmd=c
        for pair in [["use","E"],["ram","空格"],["toss","F"]]:
            if c.get(pair[0],false):
                flash[pair[1]]=game.clock+.38
    func box(x,y,w,h,color):
        draw_rect(Rect2(x,y,w,h),color)
    func words(text,x,y,size,color,font,center=false,max_width=0):
        var w=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
        while max_width>0 and w>max_width and size>13:
            size-=1
            w=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
        if max_width>0:min_size=mini(min_size,size)
        var point=Vector2(round(x-(w/2.0 if center else 0.0)),round(y+(font.get_ascent(size)-font.get_descent(size))*.5))
        draw_string(font,point,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
    func _process(_dt):
        queue_redraw()
    func _draw():
        if not game:return
        var main=game.hud.heavy
        var mono=game.hud.mono
        if game.mode=="win":
            if delivered>=0:
                var label="%02d 号%s"%[delivered+1,World.MASKS[delivered%World.MASKS.size()]]
                words(label,1220,45,23,PAPER,main,false,135)
                box(1360,24,50,42,GOLD)
                words("E",1385,45,28,INK,mono,true)
                words("交货成功",1428,45,24,MINT,main)
            return
        if game.mode not in ["play","rewind"]:return
        var rew=game.mode=="rewind"
        box(0,844,1600,56,INK)
        box(0,844,1600,2,Color("334561"))
        box(20,854,145,37,GOLD)
        words("第 %02d / %02d 轮"%[index+1,notes.size()],92,872,20,INK,main,true)
        words(World.MASKS[index%World.MASKS.size()],180,872,23,MINT,main,false,64)
        box(252,855,2,34,Color("425573"))
        words(notes[index],274,872,24,PAPER,main,false,724)
        var d=cmd.get("d",Vector2.ZERO)
        var lit={"W":d.y<-.1,"A":d.x<-.1,"S":d.y>.1,"D":d.x>.1,"Shift":cmd.get("run",false),"E":cmd.get("hold",false)}
        var x=1022.
        for key in BINDINGS:
            var k=key[0]
            var w=key[1]
            var pulse=flash.get(k,-1)>game.clock
            var active=lit.get(k,false) or pulse
            if rew:active=k=="R" or (k=="E" and cmd.get("hold",false)) or pulse
            box(x,854,w,37,(GOLD if k in ["E","F","R","空格"] else MINT) if active else Color("1b2942"))
            words(k,x+w*.5,872,22,INK if active else Color("bdc9dd"),main if k=="空格" else mono,true)
            x+=w+8

var game
var layer
var record={}
func _initialize():
    launch.call_deferred()
func fail(message):
    push_error(str(message))
    quit(1)
func shot():
    # The video clock advances once per drawn image at 30 fps.
    return roundi(game.clock*30.)
func close_event(e):
    return {"t":e.t,"frame":shot(),"tag":e.tag,"id":e.id,"text":e.text}
func launch():
    var args=OS.get_cmdline_user_args()
    if args.size()!=1 or not args[0].is_valid_int():
        fail("Expected one case number")
        return
    var level=int(args[0])
    if level<1 or level>16 or World.TITLE.size()<=level:
        fail("Invalid case number")
        return
    var plan=Plans.new()
    plan.recording=true
    if not plan.solve(level) or not plan.s.won:
        fail("The command plan did not solve case %d"%level)
        return
    var notes=Plans.NOTES[level]
    if notes.size()!=plan.plans.size() or notes.is_empty():
        fail("Every round needs one caption")
        return
    for note in notes:
        if str(note).strip_edges()=="":
            fail("Empty round caption")
            return
    game=load("res://main.tscn").instantiate()
    # All of these are preconstructed but not yet attached to the scene tree.
    for original in [game.view.posters,game.view.cam,game.view,game.hud,game.audio]:
        if is_instance_valid(original):original.free()
    game.set_script(ReviewGame)
    root.add_child(game)
    game.set_physics_process(false)
    game.set_process_input(false)
    game.audio.readout_enabled=false
    game._start(level,[],true)
    var overlay=CanvasLayer.new()
    overlay.layer=15
    root.add_child(overlay)
    layer=Legend.new()
    overlay.add_child(layer)
    layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
    layer.game=game
    layer.notes=notes
    record={"id":level,"name":World.TITLE[level],"rounds":[],"notes":notes,"fps":30,"limit":World.TIME[level],"hz":60}
    print("S4_START ",level," ",World.TITLE[level],"  ",notes.size()," rounds")
    while game.mode=="intro":
        await process_frame
    for index in plan.plans.size():
        var tape=plan.plans[index]
        if tape.is_empty() or game.mode!="play" or game.sim.tick!=0 or game.sim.tapes.size()!=index:
            fail("Invalid reset or command list in round %d"%(index+1))
            return
        layer.prepare(index)
        var info={"id":index+1,"start":shot(),"events":[],"buttons":[],"mask":World.MASKS[index%World.MASKS.size()]}
        record.rounds.append(info)
        print("S4_ROUND ",index+1," frame=",info.start," ticks=",tape.size()," ",notes[index])
        # Read the standby HUD briefly before sending the first real input.
        await create_timer(.42).timeout
        var cursor=0
        var holding=-1
        var started_driving=false
        info.first=shot()
        for c in tape:
            await physics_frame
            while game.flash_stop>0.:
                game.flash_stop-=World.DT
                await physics_frame
            if game.mode!="play" or game.sim.won or game.sim.timed_out:
                fail("Plan exceeded live play at %d"%game.sim.tick)
                return
            var resumed=layer.cmd.get("d",Vector2.ZERO)==Vector2.ZERO and c.d!=Vector2.ZERO
            layer.press(c)
            if c.hold and resumed and level==14:
                var support_key="A" if c.d.x<0 else "D" if c.d.x>0 else "W" if c.d.y<0 else "S"
                info.buttons.append({"frame":shot(),"key":"E + "+support_key,"t":game.sim.tick,"target":"support"})
            if not started_driving and game.sim.me().ride and game.sim.car.driver==index and c.d!=Vector2.ZERO:
                var drive_key="A" if c.d.x<0 else "D" if c.d.x>0 else "W" if c.d.y<0 else "S"
                info.buttons.append({"frame":shot(),"key":drive_key+" 发车","t":game.sim.tick,"target":"drive"})
                started_driving=true
            if c.hold and holding<0:
                holding=game.sim.tick
            elif not c.hold and holding>=0:
                if game.sim.tick-holding>=14:
                    info.buttons.append({"frame":shot(),"key":"松开 E","t":game.sim.tick,"target":""})
                holding=-1
            var target=game.sim.nearest(game.sim.me()) if c.use else ""
            for pair in [["use","E"],["ram","空格"],["toss","F"]]:
                if c.get(pair[0],false):
                    info.buttons.append({"frame":shot(),"key":pair[1],"target":target,"t":game.sim.tick})
            game.advance(c)
            while cursor<game.sim.events.size():
                info.events.append(close_event(game.sim.events[cursor]))
                cursor+=1
        info.ticks=game.sim.tick
        info.caught=game.sim.me().caught
        if info.ticks!=tape.size():
            fail("Dropped input in round %d"%(index+1))
            return
        if index+1<plan.plans.size():
            # Never append idle commands. A paused recording must end on the
            # precise held/released state chosen by the author of the plan.
            info.rewind=shot()
            info.buttons.append({"frame":shot(),"key":"E + R" if holding>=0 else "R","t":game.sim.tick,"target":""})
            game._record()
            if game.mode!="rewind":
                fail("Rewind refused")
                return
            while game.mode=="rewind":
                await process_frame
    var actual=game.sim
    if game.mode!="win" or not actual.won or actual.tick!=plan.s.tick or actual.winner!=plan.s.winner:
        fail("The genuine run did not reproduce the planned outcome")
        return
    if actual.events!=plan.s.events or actual.photo()!=plan.s.photo():
        fail("Final state or event history drift")
        return
    var id=actual.winner
    var last=actual.tick-1
    if id<0 or id>=plan.plans.size() or last<0 or last>=plan.plans[id].size() or not plan.plans[id][last].use:
        fail("Final delivery lacks a recorded E command")
        return
    var delivered=false
    for event in actual.events:
        if event.tag=="handoff" and event.id==id and event.t==last:
            delivered=true
    if not delivered:
        fail("No successful handoff")
        return
    layer.delivered=id
    record.winner=id+1
    record.win_frame=shot()
    record.win_tick=last
    record.summary=actual.report()
    record.mask=World.MASKS[id%World.MASKS.size()]
    while game.since<2.17 and game.mode=="win":await process_frame
    game.set_process(false)
    game.audio.score("report",notes.size())
    record.frames=shot()
    record.caption_size=layer.min_size
    print("S4_OK ",JSON.stringify(record))
    await create_timer(.95).timeout
    quit()
