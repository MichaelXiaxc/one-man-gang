extends Control
const Sim=preload("res://sim.gd")
const Scene=preload("res://scene.gd")
const NIGHT=Color("0c1022")
const NAVY=Color("171f38")
const PAPER=Color("fff6dd")
const WHITE=Color("fbf9f0")
const MUTED=Color("a7b2cc")
const MINT=Color("44f5d7")
const RED=Color("ff3d69")
const GOLD=Color("ffe348")
const LINE=Color("415068")
const Routes=preload("res://routes.gd")
const HINTS=["","打烊后别让收银机出声","湿滑的冰鲜码头","镜子那头的光点","只进不出的分拣区","两把锁，一颗蓝钻","在保安眼皮底下换画","开演前三声铃","吊桥对岸的发动机","金砖即将驶出岔道","冲得进去，倒得出来吗？","隔着两张网的天文钟","断电以后，过去还在继续","猫会从哪条巷子溜走？","一架随时会翻的三角钢琴","让包裹赶上飞驰的货车","别让行李错过末班车"]
# On-demand observations are deliberately separate from the official film.
const CLUES=[
    "",
    "仓门的弹簧很紧，脚一松就往下落。倒带能把刚才的动作留在现场。",
    "发货器的撞杆上全是凹痕。冰槽的另一头时不时往外吐碎冰。",
    "镜子里左右颠倒。电梯门一开，猫还会盯着那个红点。",
    "传送带送人进去，外面的人只能隔网接东西。",
    "柜锁和门锁连的是两条线。空手试过的动作也会录下来。",
    "这道红光一直打到墙上。哪怕只挡住中间一截呢？",
    "锣响完还有一阵余音。开演时，乐队在等两种声音。",
    "吊桥的手柄会弹回去。货车松开油门后还会滑行。",
    "侧边轨道上有新划痕，金砖到岔口时才决定往哪儿走。",
    "一旦墙碎了，外闸就会重新落锁。",
    "同伙连空手挥过的那一下也会重演。",
    "断电时，录音机会停，之前吵醒保安的动静也会消散。",
    "猫会绕开人和推车。看它朝哪边转头，别急着追。",
    "挪得越久，琴身歪得越厉害。空手按住 E 能扶住经过的琴。",
    "带着速度出手能扔得更远。车斗在货物下落时接货。",
    "矮网哪儿都能搭手。翻到另一侧后，空手也能再翻回来。"
]
const LABELS={"loot":"拿取","copy":"拿赝品","screen":"举肖像","cart":"推车","cone":"拿路锥","laser":"拿激光笔","swap":"换画","socket":"拔电源","ride":"上车","leave":"下车","load":"装上金库","drop":"放下","deliver":"确认交货","exit":"空手撤离","descend":"翻回下层","pad0":"按住开关","pad1":"按住开关"}
const CONTROLS=[["W A S D","移动"],["Shift","奔跑"],["E","交互、交货，按住可搭手"],["F","朝面向方向短抛"],["空格","推车、撞人、砸货架"],["R","保留整轮，全场倒带"],["T","只重试本轮，保留同伙"],["Z","整条撤销上一次录制"],["长按 X","清空本案全部录制"],["按住 H","查看机制线索"],["Esc","暂停、返回"]]
var g
var main
var heavy
var cond
var mono
var title
var gradient
var buttons=[]
var focus=0
var keyboard=false
var previous=Vector2.ZERO
var mouse=Vector2.ZERO

func font_of(names,weight=400):
    var f=SystemFont.new()
    f.font_names=PackedStringArray(names)
    f.font_weight=weight
    f.allow_system_fallback=true
    return f
func start(game):
    g=game
    main=font_of(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"],500)
    heavy=font_of(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"],900)
    cond=font_of(["Impact","Bahnschrift","Arial Black"],800)
    mono=font_of(["Consolas","Courier New"],700)
    title=FontVariation.new()
    title.base_font=heavy
    title.variation_embolden=0.18
    title.variation_transform=Transform2D(Vector2(1.0,0),Vector2(-0.148,1.0),Vector2.ZERO)
    anchor_right=1
    anchor_bottom=1
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    gradient=GradientTexture2D.new()
    gradient.gradient=Gradient.new()
    gradient.gradient.offsets=PackedFloat32Array([0.,0.3,0.6,0.88,1.])
    gradient.gradient.colors=PackedColorArray([Color("080e20fd"),Color("0a1129ef"),Color("0a1228b2"),Color("0b122615"),Color("05092300")])
    gradient.width=512
    gradient.height=8
    gradient.fill_to=Vector2.RIGHT

func change():
    buttons=[]
    focus=0
    keyboard=false

func hit(p):
    for i in range(buttons.size()-1,-1,-1):
        var b=buttons[i]
        if b[0].has_point(p): return b[1]
    return ""

func navigate(code):
    if buttons.size()==0:return
    if code==KEY_ENTER or code==KEY_KP_ENTER or code==KEY_SPACE:
        g.action(buttons[mini(focus,buttons.size()-1)][1])
        return
    if code in [KEY_TAB,KEY_S,KEY_D,KEY_DOWN,KEY_RIGHT,KEY_W,KEY_A,KEY_UP,KEY_LEFT]:
        keyboard=true
        if g.mode=="cases" and code!=KEY_TAB:
            # Every file can contain two extra actions. Arrows always move by
            # physical card, independent of whether the file has a saved film.
            var current=buttons[mini(focus,buttons.size()-1)][1]
            var index=0
            for prefix in ["case","guide","reel"]:
                if current.begins_with(prefix):index=int(current.substr(prefix.length()))-1
            var move=-4 if code in [KEY_W,KEY_UP] else 4 if code in [KEY_S,KEY_DOWN] else -1 if code in [KEY_A,KEY_LEFT] else 1
            var destination="case"+str(1+posmod(index+move,Sim.TOTAL))
            for i in buttons.size():
                if buttons[i][1]==destination:
                    focus=i
                    break
        else:
            focus=posmod(focus+(-1 if code in [KEY_W,KEY_A,KEY_UP,KEY_LEFT] else 1),buttons.size())
        g.audio.fx("click")

func rect(x,y,w,h,c):
    draw_rect(Rect2(x,y,w,h),c)
func line(x,y,u,v,col,w=2):
    draw_line(Vector2(x,y),Vector2(u,v),col,w,true)
func slant(x,y,w,h,c,sk=10.):
    draw_colored_polygon(PackedVector2Array([Vector2(x+sk,y),Vector2(x+w,y),Vector2(x+w-sk,y+h),Vector2(x,y+h)]),c)
func txt(s,x,y,sz=24,col=WHITE,f=null,align=0,outline=0):
    if not f: f=heavy
    var width=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    var start=x-(width*0.5 if align==1 else width if align==2 else 0.)
    var base=Vector2(round(start),round(y+(f.get_ascent(sz)-f.get_descent(sz))*0.5))
    if outline>0: draw_string_outline(f,base,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,outline,NIGHT)
    draw_string(f,base,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
    return width

func center(s,x,y,sz=24,col=WHITE,f=null):
    txt(s,x,y,sz,col,f,1)
func fit(s,x,y,limit,sz=22,col=WHITE,f=null,align=0):
    if not f:f=heavy
    while sz>13 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>limit:sz-=1
    txt(s,x,y,sz,col,f,align)
func stripes(x,y,w,col,step=14):
    for i in int(w/step): line(x+i*step,y+9,x+i*step+5,y,col,5)
func edge(x,y,w,h,c,t=2):
    draw_rect(Rect2(x,y,w,h),c,false,t)
func over(x,y,w,h,id):
    var r=Rect2(x,y,w,h)
    var selected=(keyboard and focus==buttons.size()) or (not keyboard and r.has_point(mouse))
    buttons.append([r,id])
    return selected

func btn(x,y,w,h,s,id,style=0,shortcut=""):
    var hover=over(x,y,w,h,id)
    var bg=[Color("19223aed"),GOLD,RED,MINT,Color("11192ada")][style]
    var fg=WHITE if style in [0,4] else NIGHT
    if hover: bg=WHITE; fg=NIGHT
    var off=3 if hover else 0
    rect(x+off,y-off,w,h,bg)
    if style==0 or style==4: edge(x+off,y-off,w,h,Color("7688a376") if not hover else WHITE,1.3)
    if shortcut!="":
        txt(s,x+24+off,y+h/2-off,30 if h>65 else 23,fg)
        txt(shortcut,x+w-22+off,y+h/2-off,19,fg,mono,2)
    else: center(s,x+w/2+off,y+h/2-off,26 if h>58 else 21,fg)
    if hover: rect(x-6,y+8,4,h-16,MINT)

func _draw():
    if not g:return
    buttons=[]
    mouse=get_local_mouse_position()
    if previous.distance_to(mouse)>1.0: keyboard=false
    previous=mouse
    match g.mode:
        "menu": _home()
        "settings","pause": _options()
        "cases": _cases()
        "play","rewind": _game()
        "win": _won()
        "movie": _movie()
        "report": _report()
        "end": _complete()
        "intro": _intro()
    if g.clearing:
        rect(485,650,630,61,NIGHT)
        center("清空本案录制   /   松开取消",800,678,23,RED)
        rect(485,706,630*minf(1.,g.clear_elapsed/1.2),5,RED)
    elif g.toast_until>g.clock:
        pill(g.toast,800,727,MINT,NIGHT,22)
    mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if hit(mouse)!="" else Control.CURSOR_ARROW
func _corners():
    for x in [36,1564]:
        for y in [35,865]:
            line(x,y,x+(34 if x<800 else -34),y,Color("ffffffa0"),3)
            line(x,y,x,y+(34 if y<450 else -34),Color("ffffffa0"),3)
func _home():
    draw_texture_rect(gradient,Rect2(0,0,961,900),false)
    for i in range(0,900,5): rect(0,i,1600,1,Color("0c193510"))
    _corners()
    draw_circle(Vector2(82,71),8.,RED if sin(g.clock*4)>-0.42 else Color("8f2946"))
    txt("REC",103,70,24,RED,mono)
    txt("CAM  01     /     夜猫便利店",181,70,19,WHITE,main)
    txt("23 : %02d : %02d"%[30+(int(g.clock)/60)%30,int(g.clock)%60],1522,69,24,WHITE,mono,2,3)
    draw_set_transform(Vector2(82,169),-0.065)
    slant(21,-4,251,45,GOLD)
    txt("ONE MAN GANG",43,19,36,NIGHT,cond)
    slant(284,-4,137,45,MINT)
    center("现 场 版",353,18,24,NIGHT)
    stripes(441,16,110,GOLD,15)
    txt("团伙作案",5,139,137,RED,title)
    txt("团伙作案",-5,132,137,MINT,title)
    txt("团伙作案",0,129,137,PAPER,title)
    draw_set_transform(Vector2.ZERO)
    txt("六名嫌疑人。经核实，都是你。",98,421,26,WHITE,heavy)
    var hover=over(92,495,404,82,"start")
    var off=6 if hover else 0
    slant(89+off,501,407,83,Color("ab682c"))
    slant(92+off,495,407,82,WHITE if hover else GOLD,13)
    draw_colored_polygon(PackedVector2Array([Vector2(130+off,523),Vector2(150+off,536),Vector2(130+off,549)]),NIGHT)
    txt("开始作案",175+off,535,36,NIGHT)
    edge(386+off,520,79,32,NIGHT,2)
    center("ENTER",426+off,535,21,NIGHT,mono)
    btn(96,608,185,60,"选择案件","cases")
    btn(299,608,187,60,"操作与设置","settings")
    var extras=[["片场预告","preview"],["退出游戏","quit"]]
    if not g.saved_tapes.is_empty():extras.push_front(["恢复队伍","resume"])
    for i in extras.size():
        var x=101+i*140
        var over_it=over(x-3,686,113,45,extras[i][1])
        txt(extras[i][0],x,709,21,GOLD if over_it else MUTED)
        if i<extras.size()-1:rect(x+111,700,1,19,LINE)
    txt("F11   全屏",80,831,18,MUTED,main)
    txt("W / S   选择     ENTER   确认",229,831,18,MUTED,main)
    txt("ENCORE   /   %02d CASES OPEN"%Sim.TOTAL,1520,829,18,WHITE,mono,2,4)

func _star_count():
    var count=0
    for record in g.stats.values():count+=record.stars.count(true)
    return count

func _cases():
    rect(0,0,1600,900,Color("080d20f4"))
    _corners()
    txt("案件档案",97,84,45,PAPER)
    slant(308,63,151,42,MINT)
    center("现 场 版",383,83,23,NIGHT)
    txt("已结案    %02d / %02d"%[g.stats.size(),Sim.TOTAL],1156,86,22,WHITE,heavy,2)
    txt("★    %02d / %02d"%[_star_count(),Sim.TOTAL*3],1492,86,24,GOLD,heavy,2)
    for i in Sim.TOTAL:
        var n=i+1
        var x=97+(i%4)*356
        var y=135+floori(float(i)/4)*158
        var hot=over(x,y,338,144,"case"+str(n))
        var tint=Scene.COLORS[i%6]
        rect(x,y,338,144,Color("283755") if hot else Color("1a2540"))
        edge(x,y,338,144,MINT if hot else LINE,3 if hot else 1)
        rect(x,y,338,4,tint)
        txt("%02d"%n,x+17,y+34,34,tint,cond)
        fit(Sim.TITLE[n],x+68,y+35,153,24,PAPER)
        fit(HINTS[n],x+17,y+72,286,18,WHITE,main)
        var preview=over(x+219,y+96,103,36,"guide"+str(n))
        rect(x+219,y+96,103,36,WHITE if preview else GOLD)
        center("官方解法",x+270,y+114,18,NIGHT)
        if g.stats.has(n):
            var record=g.stats[n]
            fit("%d 人 %.1f 秒"%[record.count,record.time/60.],x+16,y+114,103,17,MINT)
            _marks(x+242,y+35,record.stars)
            if record.get("special",false):txt("◆",x+306,y+71,17,GOLD)
            if FileAccess.file_exists(g._movie_path(n)):
                var replay=over(x+124,y+96,86,36,"reel"+str(n))
                rect(x+124,y+96,86,36,MINT if replay else NIGHT)
                center("我拍的",x+167,y+114,17,NIGHT if replay else WHITE)
        else:
            txt("进入案件  ›" if hot else "可出动  ›",x+17,y+114,19,MINT if hot else GOLD)
            if n>=13:
                slant(x+242,y+21,81,28,tint,5)
                center("新案",x+282,y+35,17,NIGHT)
    btn(97,785,214,54,"返回","home",0,"ESC")
    txt("方向键  选案       Tab  逐项选择       Enter  确认",1500,812,21,MUTED,main,2)

func _marks(x,y,stars):
    for j in 3:
        var centerp=Vector2(x+j*32,y)
        var poly=PackedVector2Array()
        for k in 10:
            poly.append(centerp+Vector2.from_angle(k*PI/5.-PI/2.)*(13. if k%2==0 else 6.))
        draw_colored_polygon(poly,GOLD if stars[j] else LINE)

func _options():
    var pause=g.mode=="pause"
    rect(0,0,1600,900,Color("050918da"))
    rect(220,75,1160,750,NIGHT)
    edge(220,75,1160,750,LINE,2)
    rect(220,75,1160,6,GOLD)
    txt("行动暂停" if pause else "操作与设置",277,149,49,PAPER)
    txt("PAUSE   /   %02d"%g.level if pause else "FIELD MANUAL",1318,149,24,MINT,mono,2)
    line(280,204,1320,204,LINE)
    btn(873,247,425,67,"继续行动" if pause else "返回主菜单","resume" if pause else "home",1,"ESC")
    for j in CONTROLS.size():
        var y=244+j*47
        rect(281,y-18,148,36,NAVY)
        center(CONTROLS[j][0],355,y,21,GOLD)
        txt(CONTROLS[j][1],465,y,22,WHITE,main)
    for i in 2:
        var y=370+i*65
        var value=g.music if i==0 else g.effects
        var id="music" if i==0 else "effects"
        txt("音乐" if i==0 else "音效",875,y,23)
        btn(953,y-20,43,40,"−",id+"-")
        rect(1016,y-4,137,8,LINE)
        rect(1016,y-4,137*value,8,MINT)
        txt("%d"%roundi(value*100),1218,y,23,MINT,mono,2)
        btn(1249,y-20,46,40,"+",id+"+")
    btn(873,490,425,52,"切换全屏","fullscreen",0,"F11")
    if pause:
        btn(873,561,203,54,"重试","retry",0,"T")
        btn(1093,561,205,54,"撤销","undo",0,"Z")
        btn(873,631,425,54,"长按清空本案","clear",0,"X")
        btn(873,705,203,54,"主菜单","home")
        btn(1093,705,205,54,"退出游戏","quit")
        fit("本案目标    "+Sim.OBJECT[g.level]+"    /    车尾按 E 交货",281,773,547,20,MINT)
    else:
        txt("按 R 保存整轮，所有人一起从头开始。",873,595,21,WHITE,main)
        txt("同伙按录制顺序行动，你只控制新人。",873,635,21,WHITE,main)
        txt("按住 E 倒带，同伙就能持续按住它。",873,675,21,WHITE,main)
        txt("携赃者到车尾按 E 交货，才算成功。",873,739,21,MINT)

func pill(s,x,y,bg=NIGHT,fg=WHITE,sz=20):
    var w=heavy.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+30
    rect(x-w*0.5,y-0.5*sz-9,w,sz+18,bg)
    center(s,x,y,sz,fg)

func _intro():
    var x=800.
    if g.since<0.9:
        rect(0,380,1600,140,Color("090f22eb"))
        center("案  件    /    %02d"%g.level,x,415,22,GOLD)
        center(Sim.TITLE[g.level],x,467,48,PAPER)

func _tag(p,s,col,sz=19):
    var width=heavy.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+22
    var x=clampf(p.x,width/2+6,1594-width/2)
    var y=clampf(p.y,108,806)
    rect(x-width*0.5,y-sz*0.5-6,width,sz+12,Color("0b1023f2"))
    center(s,x,y,sz,col)
    draw_colored_polygon(PackedVector2Array([Vector2(x-6,y+sz*0.5+5),Vector2(x+6,y+sz*0.5+5),Vector2(x,y+sz*0.5+12)]),NIGHT)

func _badges(f,cinema=false):
    var hot=[]
    for i in range(f.actors.size()-1,-1,-1):
        var a=f.actors[i]
        if a.escaped: continue
        var position=a.p+g.view.sidestep(f,a)
        var p=g.view.screen(position,(2.44 if a.id%6==0 else 2.1)+(0.45 if a.ride else 0.0))
        if a.fallen>0 or a.caught: p.y+=21
        var live=a==f.actors.back() and not cinema
        var col=GOLD if live else Scene.COLORS[a.id%6]
        var msg=a.msg if a.until>f.tick else ""
        if a.dash and msg=="" and not cinema and not g.sim.at_van(a):msg="接应冲刺"
        if not cinema and g.sim.can_deliver(a) and not live:msg="车尾交货"
        
        if a.caught: col=RED
        if cinema and msg=="" and f.actors.size()<2:continue
        if cinema and msg=="": continue
        if msg!="":
            _tag(p-Vector2(0,24),"%02d  %s"%[a.id+1,msg],col,20)
        else:
            p.y-=23
            if hot.any(func(o):return o.distance_to(p)<40.): continue
            hot.append(p)
            slant(p.x-24,p.y-14,48,28,col,5)
            center("%02d"%(a.id+1),p.x,p.y,22,NIGHT,mono)

func _objective(f):
    var s=g.sim
    var a=f.actors.back()
    if a.escaped or a.caught or a.fallen>0 or a.vault>0. or f.tick>=Sim.TIME[s.level]*60:return
    var key=s.nearest(s.me())
    var p=g.view.screen(a.p)
    if key=="deliver":
        pill("E   确认交货",p.x,clampf(p.y+45.,128.,776.),GOLD,NIGHT,22)
        return
    if a.dash or a.until>f.tick:return
    # Only show actions within reach of the character's hands. Never pin an
    # instruction to the environment, a future landing site or a distant prop.
    var msg=""
    if key=="boost":
        if not a.brace:
            msg="E   借力" if Sim.Tempo.helper(s,a)!=null else "按住 E   搭手"
    elif key=="help":
        if a.p.distance_to(f.items.loot.p)<2.3 and not a.helping:msg="按住 E   扶住"
    elif key=="drop":
        if a.rest>=34 and a.rest<140:msg="E  放下" if s.level==14 else "E  放下    F  抛出"
    elif a.ride and key=="leave":
        if f.car.vel.length()<.2 and a.rest<110:msg="E   下车"
    elif key.begins_with("pad"):
        if a.holding<0:msg="按住 E   扳动"
    elif key=="loot":
        msg="E   抱住" if f.items.loot.kind=="cat" else "E   拿起"+Sim.OBJECT[s.level]
    elif key!="":
        msg="E   "+LABELS.get(key,"操作")
    elif s.near_cart(a) and a.hand=="":msg="空格   推"
    elif s.level==1 and a.p.distance_to(f.items.sign.p)<1.65 and not f.items.sign.tipped:msg="空格   撞"
    if msg!="":
        pill(msg,p.x,clampf(p.y+46.,130.,785.),NIGHT,PAPER,18)

func _help():
    var s=g.sim
    var a=s.me()
    if Input.is_physical_key_pressed(KEY_H):return CLUES[s.level]
    if s.can_deliver(a):return ""
    if s.cue_until>s.tick:return s.cue
    if a.caught:return "录制已中断    /    T  从头重试" if s.locked else "被捕    /    R  保留这一轮    T  重试"
    if a.escaped and a.rest<200:return "已撤离    /    同伙还在行动"
    if not g.started and s.tapes.is_empty():
        return "把"+Sim.OBJECT[s.level]+"带到接应车尾" if not s.truck else "把"+Sim.OBJECT[s.level]+"装车运回"
    return ""

func _game():
    var s=g.sim
    var f=g.frame
    var n=s.level
    var count=s.actors.size()
    var remaining=maxf(0.,Sim.TIME[n]-f.tick/60.)
    _objective(f)
    _badges(f)
    rect(0,0,1600,78,Color("080e20f2"))
    rect(0,76,1600,2,LINE)
    rect(24,16,60,46,GOLD)
    center("%02d"%n,54,39,33,NIGHT,cond)
    txt(Sim.TITLE[n],104,25,24,PAPER)
    fit("目标  "+Sim.OBJECT[n],105,55,197,17,MUTED,main)
    var left=310.
    var width=755.
    var pct=f.tick/(Sim.TIME[n]*60.)
    rect(left,43,width,5,LINE)
    rect(left,43,width*pct,5,MINT)
    for i in Sim.TIME[n]+1:
        var x=left+width*i/float(Sim.TIME[n])
        rect(x,51,1.7,9 if i%5==0 else 4,Color("7887a4"))
    for e in s.events:
        if e.t<=f.tick and e.tag in ["cart","take","switch","crash","alert","caught","power","smash","throw","pass","boost","bell"]:
            var v=left+width*e.t/(Sim.TIME[n]*60.)
            var color=RED if e.tag in ["crash","alert","caught"] else GOLD
            if e.tag in ["throw","pass","boost"] and e.id>=0:color=Scene.COLORS[e.id%6]
            rect(v,39,4,13,color)
    rect(left+width*pct-1,35,3,25,WHITE)
    txt("停录" if s.locked else "录制" if g.started else "待命",left,21,17,RED if s.locked or g.started else MUTED)
    txt("%02d"%count+"  /  "+Sim.MASKS[(count-1)%6],left+52,21,18,WHITE)
    txt("+%05.2f s"%(f.tick/60.),left+164,21,19,MINT,mono)
    if count>10:txt("…",left+width-446,19,19,MUTED)
    for i in range(maxi(0,count-10),count):
        var x=left+width-(count-i)*41
        slant(x,11,36,22,Scene.COLORS[i%6] if not f.actors[i].caught else LINE,4)
        fit("%02d"%(i+1),x+18,22,31,18,NIGHT,mono,1)
        if i==count-1:rect(x+1,34,32,2,WHITE)
    txt("%05.2f"%remaining,1098,39,41,RED if remaining<6 else WHITE,mono)
    txt("秒",1232,43,18,MUTED)
    if f.alarm>=0:
        rect(1290,15,170,47,Color("ba183efa"))
        center("警报触发",1375,38,23,WHITE)
    elif g.quick_wait and g.mode=="play": center("快进 ×4",1375,38,24,GOLD)
    else: center("第 %02d 轮"%count,1375,38,24,MINT)
    btn(1490,14,86,48,"暂停","pause",4)
    rect(0,845,1600,55,Color("060c1bf4"))
    var start=48
    for info in [["WASD","移动",146],["Shift","奔跑",136],["E","交互",94],["F","抛出",97],["空格","推撞",132],["R","全场倒带",151],["T","本轮重试",150],["Z","整条撤销",149],["Q","按住快进",155],["H","按住看线索",180],["Esc","暂停",120]]:
        var w=txt(info[0],start,871,21,MINT if info[0]!="R" else GOLD)
        txt(info[1],start+w+11,871,19,WHITE,main)
        start+=info[2]
    if not g.started and not s.tapes.is_empty() and g.waiting>0. and g.mode=="play":
        pill("同伙 %d 秒后出发   ·   移动立即开始"%ceili(g.waiting),800,118,NIGHT,MINT,19)
    if not s.timed_out:
        var msg=_help()
        if msg!="":pill(msg,800,802,Color("0c1429ec"),PAPER,21)
    if s.timed_out:
        rect(0,78,1600,767,Color("0a0e20aa"))
        rect(452,301,696,293,NIGHT)
        center("时间到",800,370,49,GOLD)
        center("试试让刚才的你留在现场，再多一个帮手。" if not s.locked else "时间机器已断电，可以回到本轮开始。",800,439,21,WHITE,main)
        if not s.locked: btn(505,489,278,66,"倒带加人","save",1,"R")
        btn(816 if not s.locked else 657,489,278,66,"重试本轮","retry",3,"T")
    if s.me().caught and not s.timed_out:
        if not s.locked: btn(1116,695,207,57,"倒带救场","save",1,"R")
        btn(1337,695,207,57,"重试本轮","retry",0,"T")
    if g.mode=="rewind":
        rect(0,0,1600,900,Color("0af8de24"))
        for i in 20:
            rect(0,fmod(g.since*1294+i*167.,900.),1600,2.0+sin(i)*1.85,Color("e6fff84a"))
        slant(601,396,398,109,Color("0b1024e9"))
        for i in 2:
            var x=654+i*36
            draw_colored_polygon(PackedVector2Array([Vector2(x,450),Vector2(x+33,426),Vector2(x+33,474)]),MINT)
        fit("全场倒带  × %02d"%(s.actors.size()+1),741,450,234,31,WHITE)

func _won():
    var s=g.sim
    rect(0,0,1600,90,NIGHT)
    rect(0,773,1600,127,NIGHT)
    center("赃 物 到 手",800,45,40,GOLD)
    var who=Sim.MASKS[s.winner%6]
    var words="%02d 号%s把%s送上了车"%[s.winner+1,who,Sim.OBJECT[s.level]]
    if s.winner!=s.me().id: words+="   /   你救了过去的自己！"
    center(words,800,829,31,WHITE)
    btn(56,797,198,61,"看回放","movie",0,"↵")
    btn(1350,797,191,61,"看报告","print",0,"ESC")

func _movie():
    var f=g.frame
    _badges(f,true)
    if f.guard.blocked and f.tick<144: _tag(g.view.screen(f.guard.p,2.68),"岗亭堵住了！",MINT)
    rect(0,0,1600,64,Color("050917f4"))
    rect(0,808,1600,92,Color("050917fa"))
    var guide=not g.guide.is_empty()
    var heading=("监控档案" if g.archive else "关键回放") if not g.trailer else "片场预告  /  购物车救援"
    if guide:heading="官方解法    /    第 %d 轮，共 %d 轮"%[g.guide_index+1,g.guide.size()]
    txt(heading,54,31,24,MINT)
    if guide:
        var final=g.guide_index==g.guide.size()-1
        var info="按 R 保留这一轮"
        if final:info="%02d 号按 E 交货成功"%(g.sim.winner+1)
        elif g.sim.me().caught:info="交货时被捕，按 R 倒带"
        if f.tick>=g.sim.tick-1:
            pill(info,800,742,MINT if final else GOLD,NIGHT,23)
        else:
            var notes=Routes.NOTES[g.level] if g.level<Routes.NOTES.size() else []
            pill(notes[g.guide_index] if g.guide_index<notes.size() else HINTS[g.level],800,766,NIGHT,MINT,20)
    center("CAM  %02d      /      "%g.level+Sim.TITLE[g.level],800,31,22,PAPER)
    txt("TC   %05.2f   /   %05.2f"%( [f.tick/60.,g.sim.tick/60.] ),1549,31,22,MUTED,mono,2)
    rect(0,803,1600,5,LINE)
    rect(0,803,1600*clampf(g.playback/maxf(g.sim.tick,1.),0.,1.),5,GOLD)
    btn(54,830,216,47,"播放" if g.paused_film else "暂停","freeze",0,"SPACE")
    btn(294,830,235,47,"导演机位" if g.overview else "全景机位","view",0,"V")
    btn(550,830,170,47,"重播","movie",0,"R")
    if guide:
        if g.guide_index>0:btn(754,830,213,47,"上一轮","prev_take",0,"←")
        if g.guide_index+1<g.guide.size():btn(984,830,213,47,"下一轮","next_take",0,"→")
    btn(1301,830,242,47,"返回" if g.trailer or guide else "跳至报告","print",1,"ESC")

func money(v):
    var s=str(v)
    var out=""
    for i in s.length():
        if i>0 and (s.length()-i)%3==0:out+=","
        out+=s[i]
    return "$ "+out

func _report():
    rect(0,0,1600,900,Color("0b1026bd"))
    var r=g.summary
    var offset=-820*(1.-smoothstep(0.,0.64,g.since))
    var ink=Color("182233")
    draw_set_transform(Vector2(160,65+offset),-0.023)
    rect(12,12,677,785,Color("080d2099"))
    rect(0,0,677,786,PAPER)
    for i in 33:
        draw_colored_polygon(PackedVector2Array([Vector2(i*20.5,785),Vector2(i*20.5+10.25,794),Vector2((i+1)*20.5,785)]),PAPER)
    txt("市警察局   /   案件记录",45,53,30,ink)
    txt("N°.  %03d"%r.level,638,54,30,ink,mono,2)
    line(44,93,634,93,ink,3)
    txt(Sim.TITLE[r.level],44,142,39,ink)
    txt("现场录像   %05.2f s     /     %02d 号完成交接"%( [r.tick/60.,r.winner+1] ),46,194,21,ink,main)
    var lines=[["目击嫌疑人","%d 名"%r.count],["排除重复身份后","1 名"],["失窃财物  ·  "+Sim.OBJECT[r.level],money(r.cash)],["财产损失",money(r.damage)],["被本人撞倒","%d 次"%r.crashes],["空中接力","%d 次"%r.passes],["已撤离   /   被捕","%d 人   /   %d 人"%[r.escaped,r.caught]]]
    for i in lines.size():
        var y=258+i*51
        txt(lines[i][0],45,y,23,ink,main)
        txt(lines[i][1],630,y,24,ink,heavy,2)
        draw_dashed_line(Vector2(46,y+25),Vector2(629,y+25),Color("1822336b"),1.3,5.)
    txt("调查员批注",46,629,22,ink)
    var notes={13:"现场找到三串脚印。第四串带着梅花印。",14:"四处传来掌声。监控证实，鼓掌的都是同一个人。",15:"快递员、寄件人和收件人，签名笔迹完全相同。",16:"检票员清点了乘客。车票上的姓名只有一个。"}
    fit(notes.get(r.level,r.note),46,674,584,22,ink,main)
    for i in 82:
        rect(45+i*3.13,715,0.8+1.8*abs(sin(i*10.)),40,ink)
    txt("ONE  MAN  GANG    /    FILED",629,735,18,ink,mono,2)
    if g.since>0.52:
        draw_set_transform(Vector2(593,175+offset),-0.26)
        edge(-114,-44,188,83,Color("db3250"),5)
        edge(-106,-36,172,67,Color("db3250"),2)
        center("已 结 案",-19,-4,39,Color("db3250"))
    draw_set_transform(Vector2.ZERO)
    txt("CASE  %02d   /   %02d"%[r.level,Sim.TOTAL],959,122,25,MINT,mono)
    txt("完美的不在场证明" if r.count==1 else "团伙作案，实锤。",955,195,48,PAPER)
    for i in 3:
        var texts=["不超过 %d 人"%Sim.PAR[r.level],"零额外损失" if r.level in [8,10] else "零财产损失","空接一次" if r.level==4 else ("空接两次" if r.level==11 else "全员撤离")]
        var col=GOLD if r.stars[i] else MUTED
        var y=282+i*49
        center("★" if r.stars[i] else "☆",978,y,31,col)
        txt(texts[i],1012,y,23,col)
    fit(("◆  " if r.special else "◇  ")+Sim.SPECIAL[r.level]+"   /   "+Sim.SHOT[r.level],958,422,540,19,MINT if r.special else MUTED)
    if not g.album_ok:txt("硬盘保存失败，离开本案将丢失录像",958,811,19,RED)
    btn(958,458,467,75,"下一案" if r.level<Sim.TOTAL else "行动总结","next",1,"ENTER")
    btn(958,550,467,63,"重看录像","movie",0,"V")
    btn(958,630,467,63,"保留队伍回现场","return",0,"T")
    btn(958,712,223,59,"重新挑战","again")
    btn(1201,712,224,59,"主菜单","home")

func _complete():
    rect(0,0,1600,900,Color("080e23f0"))
    _corners()
    var total=Sim.TOTAL
    center("十六案全部结案" if g.stats.size()==total else "本次行动结束    %d / %d"%[g.stats.size(),total],800,105,52,PAPER)
    center("警方决定扩编。嫌疑人决定早睡。",800,181,25,GOLD)
    for j in total:
        var r=g.stats.get(j+1,{})
        var x=145+187*(j%8)
        var y=279+184*floori(float(j)/8)
        center("%02d"%(j+1),x,y,49,Scene.COLORS[j%6],cond)
        center(Sim.TITLE[j+1],x,y+53,21,WHITE)
        if not r.is_empty(): _marks(x-32,y+99,r.stars)
        else:center("待办",x,y+99,18,MUTED)
    center("挑战完成    %02d   /   %02d"%[_star_count(),total*3],800,660,27,MINT)
    btn(534,731,248,67,"回到案发现场","cases",1)
    btn(814,731,248,67,"主菜单","home")
