extends SceneTree
## Two different input plans with identical first and second rounds.
const Routes=preload("res://routes.gd")
class Live:
    extends "res://main.gd"
    func _read():testing=true
    func _save():pass
    func _save_film():pass
class Footer:
    extends Control
    var game
    var side
    var message=""
    func _process(_delta):
        queue_redraw()
    func _draw():
        var left=side<0
        var accent=Color("ffbe64") if left else Color("4aeac1")
        var dark=Color("0c1325")
        var st=game.sim.show
        var msg="同一座后院，同一只猫"
        if game.sim.tick>278:msg="灰鲨守右，鸽子在左边停下" if left else "灰鲨守左，鸽子在右边停下"
        if st.cat in [3,6,8]:msg="猫向左拐了" if left else "猫向右拐了"
        if st.cat==7:msg="在西侧接住了猫" if left else "在东侧接住了猫"
        if game.sim.won:msg="猫已上车"
        draw_rect(Rect2(0,838,1600,62),dark)
        draw_rect(Rect2(0,838,1600,3),accent)
        draw_rect(Rect2(39,848,132,43),accent)
        draw_string(game.hud.heavy,Vector2(58,879),"路线 A" if left else "路线 B",HORIZONTAL_ALIGNMENT_LEFT,-1,27,dark)
        draw_string(game.hud.heavy,Vector2(196,881),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,30,Color("fff6de"))
        draw_string(game.hud.mono,Vector2(1330,881),"TAKE  04 / 04",HORIZONTAL_ALIGNMENT_LEFT,-1,28,accent)

func _initialize():begin.call_deferred()
func begin():
    var side=int(OS.get_cmdline_user_args()[0])
    var plan=cat_alley(side)
    if not plan:
        quit(1)
        return
    var other=cat_alley(-side)
    if other==null or other.old[0]!=plan.old[0] or other.old[1]!=plan.old[1]:
        quit(1)
        return
    if DisplayServer.get_name()=="headless":
        quit(0)
        return
    var game=Live.new()
    root.add_child(game)
    game.set_physics_process(false)
    game.set_process_input(false)
    game.audio.readout_enabled=false
    game._start(13,plan.old,false)
    game.waiting=0.
    var panel=CanvasLayer.new()
    panel.layer=60
    root.add_child(panel)
    var label=Footer.new()
    label.game=game
    label.side=side
    panel.add_child(label)
    for j in 15:await process_frame
    for c in plan.current:
        await physics_frame
        game.advance(c)
    if not game.sim.won or game.sim.photo()!=plan.s.photo():
        push_error("Diverged from actual inputs")
        quit(2)
        return
    print("MATCH ",side," handoff ",game.sim.tick)
    while game.since<1.8:await process_frame
    game.set_process(false)
    while Engine.get_process_frames()<463:await process_frame
    quit()

func cat_alley(side):
    var r=Routes.new()
    r.recording=true
    r.begin(13)
    var x=-3.58
    r.go(x,2.06)
    r.go(x,-1.)
    r.use_key()
    r.hold_until(164)
    r.go(x,2.06)
    r.go(-7.55,2.06)
    r.go(-7.55,-3.8)
    r.rewind()
    r.go(x,2.06)
    r.go(x,-1.)
    r.until(101)
    r.use_key()
    r.wait(34)
    r.go(-5.7,-4.9)
    r.until(303)
    r.go(-1.68,-4.9)
    r.wait(63)
    r.rewind()
    r.push_up(8.25,4.42)
    r.until(275)
    r.go(-2.25*side,3.67)
    r.wait(10)
    r.rewind()
    var point=5.47*side
    r.go(point,3.18)
    for k in 550:
        if r.s.show.cat_ready:break
        r.wait(1)
    var cat=r.s.items.loot.p
    if r.s.show.cat_ready:
        r.use_key()
        r.street()
    if not (r.s.won and signf(cat.x)==side and r.errors.is_empty()):
        print("bad ", r.s.show," cat ",cat, " errs ", r.errors," pos ",r.s.me().p)
        return null
    print("13 | launch x=%s, cat meets actual catcher at %s, tick=%d, cat=%d"%[x,cat,r.s.tick,r.s.show.cat])

    return r
