extends SceneTree
## Every solution must be expressible on actual controls. This harness uses
## button edges (including release) at 60 Hz. No save, rendering or audio.
const World=preload("res://sim.gd")
const Book=preload("res://lineup.gd")
const Encore=preload("res://second_bill.gd")
const Takes=preload("res://routes.gd")
class Driver:
    extends "res://main.gd"
    var held={}
    var is_pad=false
    var dirs={KEY_UP:JOY_BUTTON_DPAD_UP,KEY_RIGHT:JOY_BUTTON_DPAD_RIGHT,KEY_DOWN:JOY_BUTTON_DPAD_DOWN,KEY_LEFT:JOY_BUTTON_DPAD_LEFT,KEY_E:JOY_BUTTON_A,KEY_F:JOY_BUTTON_X,KEY_SPACE:JOY_BUTTON_B,KEY_SHIFT:JOY_BUTTON_LEFT_STICK}
    func _held(k):
        return (not is_pad and held.has(k)) or keys.has(k) or controls.held.has(k)
    func advance(c):
        started=true
        sim.step(c)
    func reset_for(n:int,team:Array,gamepad:bool):
        is_pad=gamepad
        held.clear()
        controls.clear()
        keys.clear()
        try_interact=0
        flash_stop=0.
        started=false
        waiting=0.
        mode="play"
        level=n
        sim=Sim.new(n,team.duplicate())
    func stop():
        view.cam.free()
        view.posters.free()
        view.free()
        hud.free()
        audio.free()
    func key(k,down):
        if is_pad:
            var pad_event=InputEventJoypadButton.new()
            pad_event.button_index=dirs[k]
            pad_event.pressed=down
            pad_event.device=0
            _input(pad_event)
        else:
            var keyboard_event=InputEventKey.new()
            keyboard_event.keycode=k
            keyboard_event.physical_keycode=k
            keyboard_event.pressed=down
            _input(keyboard_event)
    func step_event(c):
        var state={}
        if c.d.x<0:state[KEY_LEFT]=true
        if c.d.x>0:state[KEY_RIGHT]=true
        if c.d.y<0:state[KEY_UP]=true
        if c.d.y>0:state[KEY_DOWN]=true
        if c.use or c.hold:state[KEY_E]=true
        if c.toss:state[KEY_F]=true
        if c.ram:state[KEY_SPACE]=true
        if c.run:state[KEY_SHIFT]=true
        for k in held:
            if not state.has(k):key(k,false)
        for k in state:
            if not held.has(k):key(k,true)
        held=state
        _physics_process(1./60.)
var bad=0
var rounds=0
var frames=0
func check(ok,desc):
    if not ok:
        print("FAIL ",desc)
        bad+=1
    return ok
func _initialize():
    var args=Array(OS.get_cmdline_user_args())
    var alt=args.has("alt")
    args.erase("alt")
    var d=Driver.new()
    var sessions=0
    check(Book.ORDER.size()==World.TOTAL and World.TITLE.size()==World.TOTAL+1,"lineup/metadata")
    var found={}
    for n in Book.ORDER:
        check(not found.has(n) and n>0 and n<=World.TOTAL,"duplicate or invalid id "+str(n))
        found[n]=1
        if not args.is_empty() and not args.has(str(n)):continue
        var r=Takes.new()
        r.recording=true
        r.capture_movie=false
        if not alt:
            if not check(r.solve(n),str("solve ",n," ",r.errors)):continue
        elif Encore.REELS.has(n):
            r.plans=Encore.commands(n)
            var prior=[]
            for cmds in r.plans:
                r.s=World.new(n,prior.duplicate())
                for command in cmds:r.s.step(command)
                prior.append(r.s.tape)
            if not check(r.s.won,"second cut failed "+str(n)):continue
        else:continue
        sessions+=1
        var first=bad
        var verdict=r.s.report()
        for pad in [false,true]:
            var team=[]
            for i in r.plans.size():
                d.reset_for(n,team,pad)
                var s=World.new(n,team.duplicate())
                var step=0
                for c in r.plans[i]:
                    d.step_event(c)
                    s.step(c)
                    if d.sim.tick!=s.tick or d.sim.me().hand!=s.me().hand or d.sim.me().p!=s.me().p or d.sim.events.size()!=s.events.size():
                        check(false,str("id ",n," actor ",i," pad ",pad," at ",step," cmd ",c," vs action ",d.sim.tape.back() if d.sim.tape.size() else "-"," pos=",s.me().p,",",d.sim.me().p))
                        break
                    frames+=1
                    step+=1
                if d.sim.photo()!=s.photo():
                    var aa=d.sim.photo()
                    var bb=s.photo()
                    for k in aa:
                        if aa[k]==bb[k]:continue
                        print("  DIFF ",k)
                        if k=="actors":
                            for id in aa[k].size():
                                for key in aa[k][id]:
                                    if aa[k][id][key]!=bb[k][id][key]:print(id," ",key," ",aa[k][id][key]," vs ",bb[k][id][key])
                        if k=="show":
                            for key in aa[k]:
                                if aa[k][key]!=bb[k][key]:print(key," ",aa[k][key]," vs ",bb[k][key])
                if not check(s.events==d.sim.events and s.photo()==d.sim.photo(),str("id ",n," take ",i," pad ",pad," final state")):break
                if i+1<r.plans.size():team.append(d.sim.tape)
                rounds+=1
            check(d.sim.won and d.sim.report()==verdict,str("id ",n," controls match story result pad=",pad))
            var ev=d.sim.events
            check(ev.size()>=2 and ev[-2].tag=="handoff" and ev[-1].tag=="win" and ev[-2].id==ev[-1].id and ev[-1].t==ev[-2].t,str("id ",n," physical E at getaway"))
        var line="  %02d [%02d] %s ×%d  %.2f s  escaped %d  %d stars  %s"%[Book.number(n),n,World.TITLE[n],verdict.count,verdict.tick/60.,verdict.escaped,verdict.stars.count(true),"special" if verdict.special else "-"]
        print("OK" if first==bad else "NO",line)
    d.stop()
    d.free()
    print("Keyboard + gamepad | cases=%d takes=%d frames=%d failures=%d"%[sessions,rounds,frames,bad])
    quit(1 if bad else 0)
