extends SceneTree
## Dry run only. Reconstruct the official input tapes and their cut lengths
## without opening a game, drawing a scene, or writing user data.
const World = preload("res://sim.gd")
const Book = preload("res://lineup.gd")
const Routes = preload("res://routes.gd")
const Extra = preload("res://second_bill.gd")

func _initialize():
    var results=[]
    for tag in OS.get_cmdline_user_args():
        var variant=tag.right(1)
        var number=int(tag.left(-1))
        var id=Book.id_at(number)
        var plan=Routes.new()
        plan.recording=true
        plan.capture_movie=false
        if variant=="A":
            if not plan.solve(id):
                push_error(tag+" failed: "+str(plan.errors))
                quit(1)
                return
        else:
            plan.plans=Extra.commands(id)
        if plan.plans.is_empty():
            push_error("Missing route "+tag)
            quit(1)
            return
        var start=33
        var takes=[]
        var team=[]
        var stage
        for tape in plan.plans:
            stage=World.new(id,team.duplicate())
            for c in tape:stage.step(c)
            if tape.is_empty() or stage.tick!=tape.size():
                push_error("Invalid tape "+tag)
                quit(1)
                return
            var stops={}
            for e in stage.events:
                if e.tag in ["smash","crash"] and e.t<stage.tick-1:stops[e.t]=true
            var frames=15+ceili(stage.tick*.5)+2*stops.size()
            frames+=64 if stage.won else 19
            takes.append({"start":start,"ticks":stage.tick,"frames":frames})
            start+=frames
            team.append(stage.tape)
        if not stage.won:
            push_error("Unsolved route "+tag)
            quit(1)
            return
        results.append({"tag":tag,"frames":start,"takes":takes,"winner":stage.winner+1})
    print("FR_ESTIMATE ",JSON.stringify(results))
    quit()
