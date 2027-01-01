extends "projector.gd"
const Book=preload("res://lineup.gd")
func go():
    capture=DisplayServer.get_name()!="headless"
    var opts=OS.get_cmdline_user_args()
    if capture:
        folder=ProjectSettings.globalize_path("res://../review5/"+opts[0])
        DirAccess.make_dir_recursive_absolute(folder)
    g=TestReel.new()
    root.add_child(g)
    g.set_physics_process(false)
    g.set_process(false)
    var seen=0
    var odd=0
    var closings=0
    var durations=0
    var full=opts.has("all")
    for n in (Book.ORDER if full else [1,10,12,16,53,54,56]):
        g.case_id=n
        g.action("cinema")
        if n==1 or n==53:await shot("index"+str(n))
        if n==1:pad(JOY_BUTTON_Y)
        else:key(KEY_F)
        test(g.bonus_show and g.guide.size()==g.Extra.REELS[n].size(),"hotkey B "+str(n))
        for change in [true,false]:
            var last=g.guide.size()-1
            if not change:test(not g.bonus_show and g.guide.size()==Book.CALLS[n],"number of credited masks "+str(n))
            for i in g.guide.size():
                g._guide_round(i)
                var s=g.sim
                var lastfilm=g.film.back()
                key(KEY_SPACE)
                for e in s.events:
                    if e.tag not in g.hud.RECORDED_MARKS:continue
                    g._seek(e.t+1.)
                    seen+=1
                    odd+=int((e.t+1)%2!=0)
                    var value=g.hud._projection_input(g.playback)
                    if g.frame.tick!=e.t+1 or value[3]!=e.t:
                        test(false,"position on action "+str(n)+" "+str(e))
                durations+=s.tick
                if g.film.back()!=lastfilm:test(false,"changed film")
            key(KEY_END)
            var at=g.hud._projection_input(g.playback)
            test(g._at_credits() and g.frame.won and at[0]==g.sim.winner and at[1]=="deliver" and (at[4].get("use",false) or at[4].get("hold",false) and g.sim.locked),"winning E "+str(n))
            closings+=1
            if n in [1,12,16,53,56] and not full:
                await shot("credit"+str(n)+("B" if change else "A"))
            if change:
                key(KEY_DOWN)
                test(g.guide_index==0 and g.playback==0. and not g.bonus_show and g.mode=="movie","swap to A")
            elif n==1:
                g.guide=[]
                g.archive=true
                g.go("movie")
                key(KEY_SPACE)
                g._seek(0)
                for e in g.sim.events:
                    if e.tag not in g.hud.RECORDED_MARKS:continue
                    if e.t<=g.playback-1:continue
                    key(KEY_RIGHT)
                    test(g.frame.tick==e.t+1,"next mark is after "+str(e.tag))
                    if e.tag in ["take","handoff","switch","cart"]:
                        await shot("archive"+str(e.tag))
                key(KEY_LEFT)
                test(g.frame.tick<g.sim.tick,"previous mark")
                key(KEY_ESCAPE)
                g._home()
            else:
                if n==16:pad(JOY_BUTTON_START)
                else:key(KEY_ENTER)
                test(g.mode=="intro" and g.level==n and g.sim.tapes.is_empty(),"play from scratch "+str(n))
                g._home()
        test(g.stats.is_empty(),"no score write")
    print("Action frames ",seen," | odd ",odd," | winning keys ",closings," | ticks ",durations," | errors ",err)
    quit(1 if err else 0)
