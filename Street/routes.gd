extends RefCounted
# Input-only rehearsals. No warps, shortcuts, seeded outcomes, or edits to the world.
const Sim=preload("res://sim.gd")
var s
var old=[]
var log_steps=false
var errors=[]
var movie=[]
var plans=[]
var current=[]
var recording=false
func begin(n):
    old=[]
    plans=[]
    errors=[]
    s=Sim.new(n)
    current=[]
    movie=[]
func frame(c):
    if s.won or s.timed_out:return
    if recording:
        current.append(c)
        if s.tick%2==0: movie.append(s.photo())
    s.step(c)
func rewind():
    old.append(s.tape)
    plans.append(current)
    s=Sim.new(s.level,old)
    movie=[]
    current=[]
func wait(n):
    for k in n: frame(Sim.command())
func walk(x,y,run=false,limit=300):
    var a=s.me()
    var start=s.tick
    var goal=Vector2(x,y)
    for k in limit:
        if s.won or s.timed_out or a.caught or a.dash: break
        var d=goal-a.p
        var dir=Vector2(signf(d.x) if abs(d.x)>0.067 else 0,signf(d.y) if abs(d.y)>0.067 else 0)
        if dir==Vector2.ZERO: break
        frame(Sim.command(dir,run))
    if log_steps: print("move ",goal," @",s.tick," +",s.tick-start," pos ",a.p," ",a.hand)
func use_key():
    var target=s.nearest(s.me())
    if log_steps: print("E target ",target," @",s.tick)
    if target=="": errors.append("empty E at %s %s"%[s.tick,s.me().p])
    frame(Sim.command(Vector2.ZERO,false,true,true))
func push():
    frame(Sim.command(Vector2.ZERO,false,false,false,false,true))
func on_pad(pos):
    walk(pos.x,1.9,true)
    walk(pos.x,pos.y,true)
    if s.level==2: use_key()
    else: wait(18)
    rewind()
func deliver(delay=18):
    for k in 150:
        if s.me().caught or s.won or s.nearest(s.me())=="deliver":break
        wait(1)
    if s.me().caught or s.won: return
    wait(delay)
    if s.nearest(s.me())!="deliver":
        errors.append("outside handoff at %s"%s.me().p)
        return
    use_key()
func runner(run=false):
    walk(-4.5,-4.83,run)
    use_key()
    walk(-4.5,3.7,run)
    deliver(3 if run else 20)
    wait(50)
func save_fox():
    walk(-5.05,3.55)
    push()
    walk(2.1,4.25)
    wait(420)
func drive(dir,count):
    for i in count: frame(Sim.command(dir,true))
const NOTES=[
    [],
    ["踩住右边的黄踏板，按 R 留下白兔","等白兔开门，抱走收银机，尝试在车尾按 E","从右侧推车堵住岗亭，让赤狐重演交货"],
    ["从下方把购物车撞向发货器，按 R 倒带","跑到冰道西端，等同伙把鱼滑到怀里"],
    ["拿激光笔向左走，让光点停在电梯厢里","穿过大厅到右侧电梯口，等猫下楼后按 E"],
    ["坐右侧单行带进分拣区，取包裹，朝下按 F 越网","等在网下接包裹，转身送往接应车"],
    ["绕到左上角按住西锁，留下开门的人","按 E 尝试取钻，失败也照走到矮网，朝下按 F","按住东锁打开柜子，让赤狐取钻，再接住它的抛球"],
    ["举肖像走进红外线，让画框截住光束","拿赝品进镜厅，按 E 换画，避开巡逻的保安"],
    ["把购物车推向低音锣，给下一轮留下节拍","拿右侧路锥，面朝上按 F 敲响第二面锣","站在舞台前，趁两个锣声重叠的几秒冲进帷幕"],
    ["按住西北角开关到回车铃响，松手跑去原车位按 E 上车","向右破墙装货，原车位停车等白兔搭车，再一起撤离"],
    ["从下方推购物车撞中间的换轨器","到右上方按住供料开关，送出金砖","在中间的水冷出口等候，接住改道的金砖"],
    ["去右侧推车，撞击内闸解锁器","拿路锥听交班铃，朝上投掷，预录回程开闸","开车等内闸升起，撞墙装金库，趁外闸解锁倒车"],
    ["沿右侧单行带上中层，听整点钟声，空手朝下按 F","走两条单行带上顶楼，预先把钟扔给中层的白兔","看白兔的朝向，在楼下等钟掉进怀里"],
    ["从购物车下方向上推，让车代替自己踩住踏板","取路锥听值夜铃，再按 F 预录断电后的干扰","按住中央开关，与购物车一起打开隔离门","进门拔电，去右侧取机器，趁保安被引开撤离"],
    ["按住 E 搭手，等狐狸翻过再堵西巷，猫进中门后撤","借力上墙，等巷口封住后靠近猫，再翻回","推车堵东巷，跑去封岔路，等猫拐弯再撤","在街上站定等猫靠近，按 E 抱走它去交货"],
    ["按住 E 沿上层向左走到拐角，再绕回接应车","等琴到中层，按着 E 向右走完长廊再撤","在右侧弯道按住 E，陪钢琴转弯，再去撤离","从车旁上前接应，按住 E 向左陪走，先行撤离","绕行到顶层搬琴，沿着同伙的接力路线下楼"],
    ["先托两人上墙，投锥放行，等货车经过再撤","到投递口预录向下的抛球，朝下按 E 翻回","取件往右抛，让投手接住再抛上车","等到发车前，从下方推动购物车撞开发车闸","听铃踩下油门，车斗接货后到车尾按 E"],
    ["在一层托起四人，再投锥敲铃，抢先撤离","上二层再托两人，去右侧预录抛球，翻回撤离","越过下墙，在中层接力，向右空抛","借力两次登顶，在高台预录向下传递","登顶绕过高网，取行李向左抛，原路翻回","发车接行李，等前五人上车，再按 E 交货"]
]
func go(x,y,sprint=true):
    walk(x,y,sprint,205)

func until(t):
    wait(maxi(0,t-s.tick))

func toss():
    frame(Sim.command(Vector2.ZERO,false,false,false,true))

func look(dir):
    frame(Sim.command(dir))

func fix_switch():
    use_key()
    for k in 10:frame(Sim.command(Vector2.ZERO,false,false,true))
    rewind()

func wait_gate(i,limit=520):
    for k in limit:
        if s.gates[i].v>=.8:break
        wait(1)

func take_wait():
    for k in 950:
        if s.me().hand=="loot":return
        wait(1)
    errors.append("no catch @"+str(s.tick))

func push_up(x,y):
    go(x,6.12)
    go(x,y)
    push()
    wait(54)

func street():
    go(-4.45,5.5)
    go(-7.67,6.25)
    deliver()

func steer(axis,target,limit=240):
    for i in limit:
        var v=s.car.vel.dot(axis)
        var delta=target-s.car.p.dot(axis)
        var stop=v*absf(v)/30.0
        var d=signf(delta-stop) if absf(delta-stop)>.105 else 0.
        if absf(delta)<.16 and absf(v)<.26:break
        frame(Sim.command(axis*d,true))
    if log_steps:print("steer @",s.tick," pos ",s.car.p," v=",s.car.vel)
    wait(3)

func park():
    steer(Vector2.DOWN,6.25)
    steer(Vector2.RIGHT,-7.54)
    deliver()

func solve(n,extra=0):
    begin(n)
    match n:
        1:
            on_pad(s.pads[0])
            runner()
            if s.won: errors.append("fox escaped early")
            if not s.me().caught: errors.append("fox not caught")
            rewind()
            for i in extra:
                walk(-3.2+i*1.4,1.85)
                rewind()
            save_fox()
        2:
            push_up(7.7,4.05)
            rewind()
            go(-7.85,3.75)
            go(-7.85,-4.42)
            take_wait()
            go(-7.53,3.9)
            go(-7.53,6.22)
            deliver()
        3:
            go(-3.65,2.02)
            use_key()
            go(-3.65,-.98)
            go(-6.2,-.98)
            wait(43)
            rewind()
            go(8.54,5.23)
            go(8.54,-.65)
            go(6.2,-.65)
            for i in 400:
                if s.lift>=52:break
                wait(1)
            wait(18)
            use_key()
            go(3.27,-.65)
            go(3.27,5.12)
            street()
        4:
            go(9.22,4.95)
            go(9.22,-5.1)
            go(5.14,-5.1)
            use_key()
            go(5.14,-1.47)
            go(-3.85,-1.47)
            look(Vector2.DOWN)
            toss()
            wait(40)
            rewind()
            go(-3.84,2.34)
            take_wait()
            street()
        5:
            go(-10.95,3.14)
            go(-10.95,-4.94)
            go(-9.35,-4.94)
            fix_switch()
            go(.98,2.74)
            go(.98,-2.)
            wait_gate(0)
            go(4.44,-2.)
            go(4.44,-4.87)
            use_key()
            wait(26)
            for i in 59:frame(Sim.command(Vector2.DOWN,true))
            toss()
            wait(39)
            rewind()
            go(4.75,3.62)
            use_key()
            for k in 510:
                if s.me().hand=="loot":break
                frame(Sim.command(Vector2.ZERO,false,false,true))
            wait(12)
            street()
        6:
            go(2.75,4.52)
            use_key()
            go(3.5,-.68)
            wait(23)
            rewind()
            go(-4.22,1.68)
            use_key()
            go(-6.13,1.68)
            wait_gate(0)
            go(-6.13,-5.26)
            go(-8.2,-5.26)
            use_key()
            go(-6.13,-5.26)
            go(-6.13,2.35)
            street()
        7:
            go(-8.15,4.33)
            push()
            wait(55)
            rewind()
            go(6.96,5.55)
            go(6.96,3.65)
            use_key()
            go(6.96,1.67)
            toss()
            wait(43)
            rewind()
            go(0,4.5)
            go(0,.72)
            wait_gate(0)
            go(0,-5.5)
            use_key()
            go(0,4.57)
            street()
        8:
            go(-7.62,3.6)
            go(-7.62,-4.35)
            go(-10.15,-5.28)
            use_key()
            while s.tick<480:frame(Sim.command(Vector2.ZERO,false,false,true))
            go(-7.62,-4.32)
            go(-4.45,-1.75)
            use_key()
            wait(18)
            rewind()
            go(-4.45,-1.75)
            use_key()
            wait_gate(0)
            steer(Vector2.RIGHT,9.52)
            use_key()
            steer(Vector2.RIGHT,-4.45)
            until(587)
            park()
        9:
            push_up(1.35,4.58)
            rewind()
            go(8.23,4.45)
            go(8.23,.32)
            go(9.5,-.5)
            fix_switch()
            go(-.05,3.26)
            until(130)
            go(1.33,2.42)
            take_wait()
            street()
        10:
            push_up(8.7,4.02)
            rewind()
            go(2.58,5.68)
            use_key()
            go(2.25,3.66)
            look(Vector2.UP)
            until(300)
            toss()
            wait(43)
            rewind()
            go(-4.5,2.35)
            use_key()
            wait_gate(1)
            steer(Vector2.DOWN,-5.52)
            use_key()
            wait_gate(2)
            park()
        11:
            go(10.51,4.68)
            go(10.51,.46)
            go(3.19,.46)
            go(-1.14,-.17)
            look(Vector2.DOWN)
            until(630)
            toss()
            wait(19)
            rewind()
            go(10.51,4.68)
            go(10.51,.48)
            go(3.2,.48)
            go(-10.53,.48)
            go(-10.53,-5.25)
            go(-6.28,-5.25)
            use_key()
            go(-1.14,-5.25)
            go(-1.14,-4.43)
            until(500)
            toss()
            wait(39)
            rewind()
            go(-1.14,4.16)
            take_wait()
            street()
        12:
            push_up(8.47,3.99)
            go(10.45,4.07)
            rewind()
            go(5.98,5.23)
            use_key()
            go(8.22,5.23)
            look(Vector2.UP)
            until(300)
            toss()
            wait(37)
            rewind()
            go(3.54,3.55)
            fix_switch()
            rewind_lab_runner()
        13:
            go(-2.76,2.2)
            go(-2.76,-.95)
            use_key()
            hold_until(155)
            go(-2.76,2.1)
            go(-8.25,2.1)
            go(-8.25,-2.56)
            until(350)
            go(-8.25,2.75)
            leave_stage()
            rewind()
            go(-2.76,2.2)
            go(-2.76,-.95)
            until(110)
            use_key()
            wait(34)
            go(-5.7,-4.9)
            until(266)
            go(-1.7,-4.9)
            until(350)
            back_wall(-2.76,-3.16)
            go(-2.76,2.1)
            leave_stage()
            rewind()
            push_up(8.25,4.42)
            until(322)
            go(2.64,2.87)
            until(428)
            leave_stage()
            rewind()
            go(-4.18,3.3)
            for k in 590:
                if s.show.cat_ready:break
                wait(1)
            wait(36)
            use_key()
            street()
        14:
            # Two visits per helper along the winding route.
            piano_top()
            go(1.45,-5.34)
            use_key()
            hold_until(612)
            shadow(Vector2.LEFT,169)
            hold_until(810)
            go(-7,-1.24)
            go(7,-1.24)
            go(7,3.8)
            leave_stage()
            rewind()
            piano_mid()
            go(-3.15,-1.22)
            use_key()
            hold_until(940)
            shadow(Vector2.RIGHT,161)
            hold_until(1140)
            go(7,-1.24)
            go(7,3.8)
            leave_stage()
            rewind()
            go(10.35,2.72)
            until(1174)
            go(7,2.72)
            use_key()
            shadow(Vector2.DOWN,20)
            shadow(Vector2.LEFT,38)
            hold_until(1305)
            leave_stage()
            rewind()
            go(-8.25,4.22)
            until(1377)
            go(-3.38,4.22)
            use_key()
            hold_until(1448)
            shadow(Vector2.LEFT,63)
            go(-7.72,6.22)
            use_key()
            wait(6)
            rewind()
            piano_top()
            go(8.8,-5.29)
            use_key()
            walk(-7,-5.29,true,430)
            go(-7,-1.24)
            walk(7,-1.24,true,430)
            go(7,3.78)
            walk(-4.45,3.78,true,430)
            go(-7.67,6.25)
            deliver(60)
        15:
            go(-4.45,.21)
            use_key()
            hold_until(200)
            go(-1.2,5.6)
            use_key()
            go(-5.85,2.)
            look(Vector2.LEFT)
            until(510)
            toss()
            go(-5.7,.11)
            until(652)
            leave_stage()
            rewind()
            go(-4.45,.21)
            until(80)
            use_key()
            wait(34)
            go(.42,-3.15)
            look(Vector2.DOWN)
            until(535)
            toss()
            back_wall(-4.45,-2.02)
            until(644)
            leave_stage()
            rewind()
            go(-4.45,.21)
            until(133)
            use_key()
            wait(34)
            go(-9.1,-4.32)
            use_key()
            go(-4.09,-3.15)
            look(Vector2.RIGHT)
            until(485)
            toss()
            back_wall(-4.45,-2.02)
            leave_stage()
            rewind()
            go(5.97,7.06)
            look(Vector2.UP)
            until(315)
            push()
            wait(25)
            leave_stage()
            rewind()
            dispatch(9.12,3.48,480)
        16:
            go(-4.46,2.71)
            use_key()
            hold_until(230)
            go(-1.05,6.57)
            use_key()
            go(-5.79,3.03)
            look(Vector2.LEFT)
            until(820)
            toss()
            go(-5.85,2.3)
            leave_stage()
            rewind()
            climb(56)
            go(-4.46,-1.34)
            use_key()
            hold_until(260)
            go(5.58,-.61)
            look(Vector2.DOWN)
            until(815)
            toss()
            back_wall(-4.46,.48)
            leave_stage()
            rewind()
            climb(95)
            go(1.22,-.61)
            look(Vector2.RIGHT)
            until(760)
            toss()
            back_wall(-4.46,.48)
            leave_stage()
            rewind()
            climb(120,180)
            go(1.22,-4.82)
            look(Vector2.DOWN)
            until(705)
            toss()
            back_wall(-4.46,-3.57)
            back_wall(-4.46,.48)
            leave_stage()
            rewind()
            climb(156,225)
            go(-4.45,-6.32)
            go(9.55,-6.32)
            go(9.55,-4.83)
            use_key()
            go(5.64,-4.82)
            look(Vector2.LEFT)
            until(650)
            toss()
            go(5.64,-6.32)
            go(-4.46,-6.32)
            back_wall(-4.46,-3.57)
            back_wall(-4.46,.48)
            leave_stage()
            rewind()
            dispatch(10.05,4.54,790)
    plans.append(current)
    if recording: movie.append(s.photo())
    return s.won and errors.is_empty()


func hold_until(t):
    while s.tick<t and not s.won and not s.timed_out:
        frame(Sim.command(Vector2.ZERO,false,false,true))

func shadow(dir,frames):
    for k in frames:
        frame(Sim.command(dir,false,false,true))

func piano_mid():
    go(7,2.35)
    go(7,-1.24)

func piano_top():
    piano_mid()
    go(-7,-1.24)
    go(-7,-5.29)

func climb(low,high=-1):
    go(-4.46,2.71)
    until(low)
    use_key()
    wait(34)
    if high>=0:
        go(-4.46,-1.34)
        until(high)
        use_key()
        wait(34)

func back_wall(x,y):
    go(x,y)
    look(Vector2.DOWN)
    if s.nearest(s.me())!="descend": errors.append("miss wall @ %s"%s.me().p)
    use_key()
    wait(32)

func leave_stage():
    go(-4.45,5.6)
    go(-7.72,6.22)
    if s.nearest(s.me())!="exit":errors.append("miss van #"+str(s.me().id))
    use_key()
    wait(6)

func dispatch(x,y,start):
    go(x,y)
    use_key()
    until(start)
    steer(Vector2.RIGHT,-7.56)
    steer(Vector2.DOWN,6.25)
    deliver(74 if s.level==15 else 62)

func rewind_lab_runner():
    go(-4.46,-1.73)
    wait_gate(0)
    go(-4.5,-5.24)
    go(-5.25,-5.34)
    use_key()
    go(-4.6,-3.79)
    go(2.54,-3.79)
    go(2.54,-5.38)
    use_key()
    go(2.55,-3.79)
    go(-4.45,-3.79)
    go(-4.45,3.55)
    deliver()
