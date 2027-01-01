extends "res://ink_marks.gd"
## Mouse, keyboard and pad hit the same set of action ids. A focusable row
## stays put while its paper impression animates inside the hit area.
var buttons=[]
var focus=0
var keyboard=true
var mouse=Vector2.ZERO
var _next_mouse=Vector2.ZERO
var _pending_motion=false
var _moved=false
var _hovered=""
var _cursor=-1
var _emphasis={}
var _elapsed=.016
var _last_draw=0.
var _selected_at=-2.
var _selected_id=0
var _reel_id=0
var _has_reel=false
var _has_best=false
var _over_card=0
var _dwell=.0
var _anchor=Vector2.ZERO

func start(game):
    _start_press(game)
    _next_mouse=get_local_mouse_position()

func _input(event):
    # The viewport already removed window scaling and letterboxing. Using its
    # coordinates also keeps controller focus independent of a parked mouse.
    if event is InputEventMouseMotion:
        _next_mouse=event.position
        if _next_mouse.distance_to(mouse)>1.2:_pending_motion=true

func change():
    buttons=[]
    focus=0
    keyboard=true
    _hovered=""
    _emphasis.clear()
    _reel_id=0
    _selected_id=0
    _over_card=0
    _dwell=.0
    _pending_motion=false
    mouse=_next_mouse
    queue_redraw()

func hit(p):
    for i in range(buttons.size()-1,-1,-1):
        if buttons[i][0].has_point(p):return buttons[i][1]
    return ""

func _begin_draw():
    _elapsed=clampf(g.clock-_last_draw,0.,.08)
    _last_draw=g.clock
    _moved=_pending_motion
    _pending_motion=false
    if _moved:mouse=_next_mouse
    if _moved and not g.pad_mode:keyboard=false
    _hovered=hit(mouse) if not keyboard else ""
    buttons=[]

func _end_draw():
    var item=hit(mouse)
    var cursor=Control.CURSOR_POINTING_HAND if item not in ["","@idle"] else Control.CURSOR_ARROW
    if cursor!=_cursor:
        _cursor=cursor
        mouse_default_cursor_shape=cursor
        Input.set_default_cursor_shape(cursor)

func _button(x,y,w,h,id,tab=true):
    var box=Rect2(x,y,w,h)
    var active=(focus==buttons.size() and g.mode not in ["play","movie","rewind"]) if keyboard else box.has_point(mouse)
    buttons.append([box,id,tab])
    return active

func _heat(id,active):
    var aim=1. if active else 0.
    var k=lerpf(_emphasis.get(id,aim),aim,1.-exp(-_elapsed*23.))
    _emphasis[id]=k
    return k

func _chapter_count():
    return ceili(float(Book.ORDER.size())/Book.PER_CHAPTER)

func _select_case(id):
    if id==g.case_id:return
    g.case_id=id
    _selected_at=g.clock
    focus=0
    queue_redraw()

func _chapter(delta):
    var page=posmod(Book.group(g.case_id)+delta,_chapter_count())
    var slot=posmod(Book.number(g.case_id)-1,Book.PER_CHAPTER)
    _select_case(Book.id_at(mini(Book.ORDER.size(),1+slot+page*Book.PER_CHAPTER)))

func consume(id):
    match id:
        "@idle":return true
        "@previous":
            _chapter(-1)
            return true
        "@next":
            _chapter(1)
            return true
    return false

func _default_action():
    match g.mode:
        "menu":return "start" if g.saved_tapes.is_empty() else "resume"
        "settings":return "home"
        "pause":return "resume"
        "cases":return ("guide" if g.cinema else "case")+str(g.case_id)
        "report":return "next"
        "end":return "cases"
        "win":return "movie"
    return ""

func navigate(code):
    if code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
        var id=_default_action()
        if keyboard and focus>0 and focus<buttons.size():id=buttons[focus][1]
        elif not keyboard and _hovered!="" and not _hovered.begins_with("@"):id=_hovered
        if id!="":g.action(id)
        return
    if not code in [KEY_TAB,KEY_S,KEY_D,KEY_DOWN,KEY_RIGHT,KEY_W,KEY_A,KEY_UP,KEY_LEFT,KEY_PAGEUP,KEY_PAGEDOWN]:return
    var back=code in [KEY_W,KEY_A,KEY_UP,KEY_LEFT,KEY_PAGEUP] or (code==KEY_TAB and Input.is_key_pressed(KEY_SHIFT))
    var offset=-1 if back else 1
    _pending_motion=false
    keyboard=true
    var current=buttons[focus][1] if focus<buttons.size() else ""
    var volume=current.begins_with("music") or current.begins_with("effects")
    var horizontal=code in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]
    if g.mode in ["settings","pause"] and volume and horizontal:
        var choose=current.left(-1)+("-" if back else "+")
        for j in buttons.size():
            if buttons[j][1]==choose:focus=j
        g.action(choose)
        return
    if g.mode=="cases" and code!=KEY_TAB:
        if code in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_PAGEUP,KEY_PAGEDOWN]:
            _chapter(offset)
        else:
            var slot=posmod(Book.number(g.case_id)-1+offset,Book.ORDER.size())
            _select_case(Book.ORDER[slot])
        focus=0
    elif not buttons.is_empty():
        for i in buttons.size():
            focus=posmod(focus+offset,buttons.size())
            if volume and code!=KEY_TAB and buttons[focus][1].begins_with(current.left(-1)):continue
            if buttons[focus][2]:break
    g.audio.fx("click")
    queue_redraw()

func _strip(x,y,w,h,label,id,icon,shortcut="",tone=GOLD,primary=false,gamepad=""):
    var active=_button(x,y,w,h,id)
    var k=_heat(id,active)
    var printed=active or (primary and (not keyboard or focus==0))
    if primary and shortcut=="ENTER" and not keyboard and _hovered not in ["",id] and not _hovered.begins_with("@"):
        shortcut=""
    var col=INK if printed else PAPER
    var stock=PAPER if active and primary and not keyboard else tone
    push(x+4.+k*8.,y+h*.5,-.014-k*.014)
    var hh=h-8.
    var stub=87. if shortcut!="" else 0.
    if printed:
        ticket(-4.,-hh*.5+5.,w-14.,hh,NIGHT,stub,6.)
        if primary or active:ticket(-2.,-hh*.5+3.,w-14.,hh,Color("b26932"),stub,6.)
        ticket(0.,-hh*.5,w-14.,hh,stock,stub,6.)
        if stub>0:dash(w-14.-stub,-hh*.5+8.,w-14.-stub,hh*.5-8.,ink(INK,.52),1.7,4.)
        grain(7.,-hh*.5+1.,w-29.,hh-2.,.1)
        if stub<=0:
            glyph("arrow",w-52.,0.,26.,INK)
        else:
            key(shortcut,w-14.-stub*.5,0.,INK,26.,false,gamepad)
    elif shortcut!="" and not primary:
        key(shortcut,w-51.,0.,ink(MUTED,.88),25.,false,gamepad)
    glyph(icon,39.,0.,33. if printed else 29.,col,stock if printed else INK)
    var limit=w-stub-102.
    fit(label,78.,-.25,limit,33 if printed else 28,col,title if printed else heavy)
    pop()
    return active

func _small(x,y,w,h,label,id,symbol="",shortcut="",tone=PAPER,pad=""):
    var active=_button(x,y,w,h,id)
    var k=_heat(id,active)
    var col=GOLD if active else tone
    var left=x+6.+3.*k
    var cy=y+h*.5
    if active and shortcut=="TAB":
        shortcut="ENTER"
        pad="A"
    if shortcut!="":
        var width=key_width(shortcut,25.,pad)
        key(shortcut,left+width*.5,cy,col,25.,false,pad)
        left+=width+13.
    elif symbol!="":
        glyph(symbol,left+13.,cy,27.,col)
        left+=38.
    var span=fit(label,left,cy,w-(left-x)-3.,22,col)
    if active:line(left,cy+19.,left+span,cy+17.,col,2.4)
    return active

func _marks(x,y,stars,spacing=31.,r=12.,on=GOLD,off=MUTED):
    for j in 3:
        star(x+spacing*j,y,r,on if stars[j] else off,0.,not stars[j])

func _score_count():
    var n=0
    for i in Book.ORDER:
        if g.stats.has(i):n+=1
    return n

func _star_count():
    var n=0
    for i in Book.ORDER:
        if g.stats.has(i):n+=g.stats[i].stars.count(true)
    return n

func _home():
    fade(0,0,1170,900,Color("091325f8"))
    fade(0,0,829,900,Color("081327e7"))
    fade(0,0,1600,159,Color("090f205b"),1)
    fade(0,793,996,107,Color("080f1f9b"),3)
    # Coarse half-tone under the left edge and soft diagonal falloff.
    draw_texture_rect(_cover_dots,Rect2(0,0,540,900),true,Color("69809931"))
    push(111.,139.,-.079)
    glyph("reel",18.,0.,39.,GOLD,INK,-.08+.12*sin(g.clock))
    lettering("ONE MAN GANG",52.,-1.,34,GOLD,cond,3.3)
    line(310,0,377,0,GOLD,2.5)
    glint(390,0,7.5,GOLD)
    pop()
    masthead(97.,203.,1.456,g.since)
    push(108.,424.,-.06)
    txt("六名嫌疑人。经核实，都是你。",0.,0.,28,PAPER,serif)
    line(302,21,359,18,RED,4.)
    line(310,26,357,23,RED,1.8)
    pop()
    # Flecks catch the light at different times, like foil on a ticket.
    for sparkle in [[79.,183.,8.,.1],[761.,126.,11.,.43],[701.,353.,7.,.86]]:
        var phase=absf(sin(g.clock*1.26+sparkle[3]*TAU))
        var s=smoothstep(.86,1.,phase)
        if s>.01:glint(sparkle[0],sparkle[1],sparkle[2]*(.46+s*.54),ink(PAPER,s))
    var rows=[["开始作案","start","play"],["选择案件","cases","cases"],["放映室","cinema","cinema"],["设置","settings","settings"],["退出","quit","quit"]]
    if not g.stats.is_empty() and _score_count()<Book.ORDER.size():
        rows[0][0]="继续作案  %02d"%Book.number(g.next_case())
    if not g.saved_tapes.is_empty():
        rows[0][0]="另起一案  %02d"%Book.number(g.next_case())
        rows.push_front(["恢复队伍  %02d"%Book.number(g.saved_level),"resume","forward"])
    var pitch=64. if rows.size()==5 else 58.
    var yy=478. if rows.size()==5 else 466.
    for i in rows.size():
        var row=rows[i]
        var delta=13.*(1.-smoothstep(.0,.34,g.since-i*.033))
        var lit=(i==focus) if keyboard else (_hovered==row[1] or (_hovered=="" and i==0))
        _strip(90.-delta,yy,407.,pitch,row[0],row[1],row[2],"ENTER" if lit else "",GOLD,lit)
        yy+=pitch
    # Mark the edge of the negative with one silent, in-world timecode.
    var frame=int(g.clock*24.)
    push(105.,859.)
    dot(0,0,5.,RED if frame%24<17 else Color("743340"))
    txt("23:%02d:%02d"%[30+(frame/1440)%30,(frame/24)%60],18.,0.,19.,MUTED,mono)
    line(121.,-7.,121.,7.,ink(MUTED,.6),1.5)
    txt("夜猫便利店",142.,0.,17.,MUTED,main)
    pop()


func _table(cinema=false):
    rect(0,0,1600,900,Color("101c30ee") if not cinema else Color("120f20f4"))
    fade(0,0,1600,900,Color("071124bb") if not cinema else Color("100e20b5"),3)
    draw_texture_rect(_cover_dots,Rect2(0,0,540,900),true,ink(MUTED,.08))
    push(1600,900,PI)
    draw_texture_rect(_cover_dots,Rect2(0,0,540,900),true,ink(RED if cinema else MINT,.081))
    pop()
    grain(0,0,1600,900,.048)

func _stamp(x,y,s,a=-.14,color=SEAL,w=135.,h=58.,sz=30):
    push(x,y,a)
    var left=-w*.5
    edge(left,-h*.5,w,h,color,3.65)
    edge(left+5.,-h*.5+5.,w-10.,h-10.,ink(color,.87),1.27)
    fit(s,0,-.3,w-21.,sz,color,serif,CENTER)
    # Gaps in the rubber impression.
    for i in 12:
        var px=left+fposmod(38.5*i,w)
        var py=sin(i*7.1)*h*.5
        line(px,py,px+2.3,py-1.7,ink(PAPER,.5),.79)
    pop()

func _filmstrip(x,y,w,h,angle=0.,color=BLUE,holes=NIGHT):
    push(x,y,angle)
    rect(0.,0.,w,h,color)
    for dy in [8.,h-18.]:
        for i in floori(w/26.):
            cut(6.+i*26.,dy,14.,10.,holes,1.5)
    pop()

func _print_still(n,x,y,w,h,lift=0.):
    rect(x,y,w,h,NIGHT)
    var img=_still(n)
    if img:
        var source=Vector2(img.get_width(),img.get_height())
        draw_texture_rect_region(img,Rect2(x,y,w,h),Rect2(1,1,source.x-2.,source.y-2.))
    else:
        dots(x,y,w,h,ink(MUTED,.05))
        mask(Book.number(n)-1,x+w*.5,y+h*.5-20.,h*.25)
        txt("NO. %02d"%Book.number(n),x+w*.5,y+h*.7,32,MUTED,mono,CENTER)
    if lift>0.:rect(x,y,w,h,ink(PAPER,lift))

func _slide_details(n):
    var stored=g.stats.get(n,{})
    var c=g.cinema
    var elapsed=g.clock-_selected_at
    var phase=1.-smoothstep(.0,.255,elapsed)
    var no=Book.number(n)
    var angle=(.008+sin(no*6.71)*.012)*(.65 if c else 1.)
    var side=1. if no%2 else -1.
    var px=554.+side*phase*14.
    var py=103.+phase*8.
    push(px,py,angle+.011*phase*side)
    var w=960.
    var ph=522.
    rect(12,13,w,632,ink(NIGHT,.79))
    if c:
        _filmstrip(-9.,0.,w+18.,ph+64.,0.,Color("03070f"),ink(PAPER,.83))
        _print_still(n,7.,27.,946.,532.,phase*.09)
        edge(7.,27.,946.,532.,Color("362334"),2.)
        push(-16,564.,-.012)
        ticket(0.,0.,354.,72.,Color("d73b30"),82.,7.)
        dash(272.,10.,272.,62.,ink(PAPER,.74),1.3,4.)
        txt("午夜专场",49.,35.,31,PAPER,title)
        glyph("movie",216.,36.,36.,PAPER,SEAL)
        txt("%02d"%no,313.,35.,33,PAPER,cond,CENTER)
        grain(7.,1.,340.,69.,.11)
        pop()
        var people=Book.CALLS[n]
        var extra=g.Extra.REELS.get(n,[]).size()
        glyph("person",380.,604.,24.,MUTED)
        txt("正片  %d"%people,404.,604.,21.,PAPER)
        line(493.,594.,493.,615.,ink(MUTED,.63),1.5)
        if extra:txt("加映  %d"%extra,512.,604.,21.,GOLD)
        fit(Sim.TITLE[n],w-8.,606.,334.,36,PAPER,serif,RIGHT)
    else:
        rect(0.,0.,w,634.,PAPER)
        rect(0.,631.,w,3.,Color("d2b993"))
        _print_still(n,16.,16.,928.,ph,phase*.1)
        edge(16.,16.,928.,ph,Color("533d36"),1.45)
        grain(0.,539.,960.,91.,.1)
        txt("Nº",32.,586.,22,SEAL,serif)
        txt("%02d"%no,70.,582.,43,SEAL,cond)
        line(136.,562.,136.,605.,ink(BROWN,.44),1.6)
        fit(Sim.TITLE[n],161.,582.,292.,38,INK,serif)
        glyph("target",504.,584.,30.,SEAL,PAPER)
        fit(Sim.OBJECT[n],528.,583.,175.,25,INK)
        if stored.is_empty():
            glyph("time",743.,583.,27.,BROWN,PAPER)
            txt("%d s"%Sim.TIME[n],766.,583.,23,BROWN,mono)
            codebar(841.,562.,89.,42.,ink(INK,.89))
        else:
            if stored.get("special",false):
                _stamp(836.,582.,Sim.SPECIAL[n],-.105,Color("007562"),192.,58.,23)
            else:
                _stamp(837.,584.,"已 结 案",-.12,SEAL,151.,60.,30)
        tape_strip(113.,2.,156.,-.107)
        tape_strip(861.,4.,147.,.145)
    pop()

func _case_labels(n):
    var c=g.cinema
    var selected=Book.group(n)
    var accent=GOLD if not c else Color("ff866a")
    push(74,84,-.03)
    var heading="放映室" if c else "案件档案"
    txt(heading,2.,3.,52,SEAL,title)
    txt(heading,0.,0.,52,PAPER,title)
    glyph("movie" if c else "cases",196. if c else 250.,0.,43.,accent,INK,-.05)
    pop()
    if not c:
        glyph("check",1109.,57.,27.,MINT)
        txt("结案",1135.,57.,20.,MUTED)
        txt("%02d / %02d"%[_score_count(),Book.ORDER.size()],1210.,57.,24,PAPER,mono)
        star(1370.,56.,13.,GOLD)
        txt("%02d / %02d"%[_star_count(),Book.ORDER.size()*3],1519.,57.,24,PAPER,mono,RIGHT)
    else:
        push(1509.,53.)
        dot(-205.,0.,6.,RED if sin(g.clock*3.)>-.5 else SEAL)
        lettering("夜 猫 大 戏 院",0.,0.,21,PAPER,serif,2.,RIGHT)
        pop()
    var prev=_button(65.,137.,54.,54.,"@previous",false)
    var next=_button(431.,137.,54.,54.,"@next",false)
    for item in [[91.,prev,"prev"],[460.,next,"next"]]:
        if item[1]:dot(item[0],164.,22.,accent)
        glyph(item[2],item[0],164.,22.,INK if item[1] else accent)
    var ch=Book.CHAPTERS[selected] if selected<Book.CHAPTERS.size() else "夜间部"
    txt("第 %d 卷"%(selected+1),151.,164.,22.,accent)
    fit(ch,246.,164.,171.,28,PAPER,serif)
    var count=_chapter_count()
    for j in count:
        var x=275.+(j-(count-1)*.5)*23.
        rect(x-8.,193.,16.,3.,accent if j==selected else ink(MUTED,.32))
    for j in Book.PER_CHAPTER:
        var index=selected*Book.PER_CHAPTER+j
        if index>=Book.ORDER.size():break
        var id=Book.ORDER[index]
        var b_id=("guide" if c else "case")+str(id)
        var y=248.+65.*j
        var hovered=_button(67.,y-32.,425.,64.,b_id,false)
        var active=n==id
        var k=_heat(b_id,active)
        var col=INK if active else PAPER
        var stamp=SEAL if active else ink(MUTED,.86)
        var record=g.stats.get(id,{})
        var xx=83.+k*9.
        if hovered and not active:
            shape([74.,y-6.,81.,y,74.,y+6.],accent)
            col=accent
        if active:
            push(64.+k*5.,y,-.012)
            ticket(0.,-27.,423.,54.,SEAL if c else GOLD,345.,5.)
            dash(78.,-19.,78.,19.,ink(INK,.55),1.5,4.)
            grain(6.,-26.,411.,52.,.095)
            pop()
            if c:
                col=PAPER
                stamp=PAPER
        elif j<7 and (index+1>=Book.ORDER.size() or Book.ORDER[index+1]!=n):
            dash(85.,y+32.,466.,y+32.,ink(MUTED,.21),1.2,4.)
        txt("%02d"%(index+1),xx+14.,y-2.,29.,stamp,cond,CENTER)
        fit(Sim.TITLE[id],xx+70.,y-3. if active else y-1.,212.,27 if active else 25,col,heavy)
        if not record.is_empty() and not c:
            _marks(xx+298.,y-3.,record.stars,25.,10.,SEAL if active else GOLD,ink(INK,.49) if active else ink(MUTED,.56))
            if record.get("special",false):glint(xx+358.,y-17.,5.6,INK if active else MINT)
        elif active:
            glyph("play" if c else "arrow",440.,y-5.,25.,col)
        elif c and not record.is_empty():
            glyph("reel",433.,y,22.,ink(MUTED,.85))
    _small(72.,778.,142.,58.,"返回","home","","ESC")
    var hint=MUTED if not c else PAPER
    if g.pad_mode:
        key("LEFT",268.,806.,hint,24.,false,"LB")
        key("RIGHT",319.,806.,hint,24.,false,"RB")
    else:
        glyph("prev",261.,807.,21.,hint)
        glyph("next",295.,807.,21.,hint)
    txt("换卷",354. if g.pad_mode else 324.,806.,19.,hint,main)

func _cases():
    _table(g.cinema)
    if not Book.ORDER.has(g.case_id):g.case_id=Book.ORDER[0]
    var over=0
    if not keyboard and mouse.x>=67. and mouse.x<492.:
        var j=floori((mouse.y-216.)/65.)
        var slot=Book.group(g.case_id)*Book.PER_CHAPTER+j
        if j>=0 and j<Book.PER_CHAPTER and slot<Book.ORDER.size():over=Book.ORDER[slot]
    # A pass en route to the screening tickets mustn't change the film.
    # A deliberate pause (even without further motion) previews the case.
    if over!=_over_card or mouse.distance_to(_anchor)>12.:
        _anchor=mouse
        _over_card=over
        _dwell=.0
    elif over:
        _dwell+=_elapsed
        if _dwell>=.126:_select_case(over)
    var n=g.case_id
    if _selected_id!=n:
        _selected_at=g.clock-.26 if _selected_id==0 else g.clock
        _selected_id=n
    if _reel_id!=n:
        _reel_id=n
        _has_reel=g.stats.has(n) and FileAccess.file_exists(g._movie_path(n))
        _has_best=g.stats.get(n,{}).has("team") and FileAccess.file_exists(g._best_path(n))
    if not g.cinema:
        push(517.,118.,-.027)
        rect(8.,15.,954.,632.,NIGHT)
        rect(0.,0.,954.,632.,Color("ad7747"))
        edge(7.,7.,940.,616.,Color("d4a26e"),1.)
        pop()
    _slide_details(n)
    var c=g.cinema
    var id=("guide" if c else "case")+str(n)
    _strip(1180.,769.,349.,77.,"官方解法" if c else "开始作案",id,"play","ENTER",GOLD,true)
    var r=g.stats.get(n,{})
    if _has_reel:
        _print_ticket(941.,788.,"最近一局","reel"+str(n),r.get("last",{}),MINT,true)
    if _has_best:
        _print_ticket(707.,788.,"最佳配合","best"+str(n),r.team,GOLD,not _has_reel)
    if c:
        var bonus=g.has_alt(n)
        var x=404. if _has_best else 553.
        if bonus:
            _small(x+171.,776.,136.,62.,"加映","alt"+str(n),"","F",GOLD,"Y")
        var others=bonus or _has_reel
        _small(x,776.,166.,62.,"结局短片","preview","preview" if others else "","" if others else "TAB",PAPER)
    elif not r.is_empty():
        var bx=452. if _has_best else 561.
        push(bx-21.,805.,-.022)
        cut(-4.,-30.,53.,60.,BLUE,6.)
        txt("分项",22.,-12.,17.,MUTED,heavy,CENTER)
        txt("纪录",22.,11.,17.,PAPER,heavy,CENTER)
        line(58.,-27.,58.,27.,ink(MUTED,.47),1.5)
        glyph("person",80.,-14.,21.,MUTED)
        glyph("time",80.,16.,20.,PAPER)
        txt("最少 %02d 人"%r.count,103.,-14.,19.,MUTED)
        txt("最快 %05.2f s"%(r.time/60.),103.,16.,19.,PAPER)
        pop()
    _case_labels(n)


func _print_ticket(x,y,s,id,entry,tone,first):
    var active=_button(x,y-23.,218.,85.,id)
    var dt=_heat(id,active)
    var fg=GOLD if active else tone
    push(x+dt*4.,y)
    if first or active:
        key("ENTER" if active else "TAB",39.,0.,fg,24.,false,"A" if active else "X")
    else:
        glyph("reel",31.,.0,28.,fg)
    txt(s,86.,.0,23.,fg,heavy)
    if entry.has("tick"):
        txt("%02d 人"%(entry.count),6.,34.,17.,MUTED)
        txt("%05.2f"%(entry.tick/60.),62.,34.,20.,PAPER,mono)
        for j in 3:star(140.+j*22.,34.,8.,tone if entry.stars[j] else MUTED,0.,not entry.stars[j])
        if entry.special:glint(202.,25.,6.,MINT)
    if active:line(.0,53.,199.,50.,fg,2.)
    pop()

func _option(x,y,w,s,id,symbol,shortcut="",tone=PAPER,pad=""):
    var active=_button(x,y-29.,w,58.,id)
    var k=_heat(id,active)
    var fg=GOLD if active else tone
    var tx=x+4.+k*7.
    glyph(symbol,tx+19.,y,31.,fg)
    txt(s,tx+57.,y,26.,fg)
    if shortcut!="":
        key(shortcut,x+w-41.,y,fg,28.,false,pad)
    elif active:
        glyph("next",x+w-21.,y,20.,GOLD)
    if active:line(tx+57.,y+22.,tx+104.+24.*k,y+20.,fg,2.7)

func _volume(x,y,id,label,value):
    var down=_button(x+154.,y-27.,55.,54.,id+"-")
    var up=_button(x+487.,y-27.,55.,54.,id+"+")
    var slider=_button(x+214.,y-23.,199.,46.,"@"+id,false)
    var fg=GOLD if down or up or slider or g.mixing==id else PAPER
    glyph(id,x+23.,y,30.,fg)
    txt(label,x+61.,y,26.,fg)
    for b in [[down,181.,"minus"],[up,514.,"plus"]]:
        if b[0]:dot(x+b[1],y,19.,fg)
        else:ring(x+b[1],y,18.,ink(MUTED,.54),1.55)
        glyph(b[2],x+b[1],y,21.,INK if b[0] else MUTED)
    for j in 10:
        var frac=clampf(value*10.-j,0.,1.)
        var left=x+222.+j*18.7
        rect(left,y-8.,13.,16.,Color("445269"))
        rect(left,y-8.,13.*frac,16.,GOLD if up or down or slider or g.mixing==id else MINT)
    txt("%d"%roundi(value*100),x+462.,y,25.,fg,mono,RIGHT)

func _key_block(x,y,w,h,letter,icon,cap):
    var fg=INK if cap!=INK else PAPER
    cut(x-1.,y+5.,w,h,ink(BROWN,.81),5.)
    cut(x,y,w,h,cap,5.)
    var n=letter.length()
    if w<121.:
        txt(letter,x+w*.5,y+21.,23. if n>1 else 26.,fg,mono,CENTER)
        glyph(icon,x+w*.5,y+58.,32.,fg,cap)
    else:
        txt(letter,x+w*.31,y+40.,22.,fg,mono,CENTER)
        glyph(icon,x+w*.73,y+40.,38.,fg,cap)

func _mouse_drawing(x,y,secondary):
    push(x,y)
    var light=Color("e8c796")
    oval(0.,0.,22.8,30.,INK)
    cut(-22.75,-8.,45.5,20.,INK,2.)
    ring(0,0,9.,PAPER,1.4)
    oval(0.,0.,19.7,27.,PAPER)
    cut(-19.7,-7.,39.4,18.,PAPER,2.)
    push(0,0,0.,-1. if secondary else 1.,1.)
    shape([-19.6,-2.,-18.,-13.,-13.,-22.,-7.,-26.,-1.,-27.,-1.,-2.],RED)
    line(-19.4,-1.,19.4,-1.,INK,2.)
    line(0,-27.,0,-2.,INK,2.2)
    cut(-2.75,-17.,5.5,11.,INK,1.4)
    pop()
    glyph("toss" if secondary else "hand",62.,-1.,39.,INK,PAPER)
    line(29.,0.,37.,0.,light,2.)
    pop()

func _keyboard_card():
    var pale=Color("f7e5bf")
    var y=151.
    var w=89.
    var h=78.
    var x=72.
    for row in [
        [["Q","forward",INK],["W","up",pale],["E","hand",GOLD],["R","rewind",GOLD],["T","retry",INK]],
        [["A","prev",pale],["S","down",pale],["D","next",pale],["F","toss",GOLD]],
    ]:
        for j in row.size():
            _key_block(x+j*101.,y,w,h,row[j][0],row[j][1],row[j][2])
        y+=96.
        x+=24.
    _key_block(65.,y,144.,h,"SHIFT","run",INK)
    _key_block(221.,y,90.,h,"Z","undo",INK)
    _key_block(324.,y,90.,h,"X","clear",INK)
    _key_block(109.,y+96.,332.,h,"SPACE","ram",GOLD)
    _key_block(454.,y+96.,103.,h,"ESC","freeze",INK)
    _mouse_drawing(145.,597.,false)
    _mouse_drawing(400.,597.,true)

func _pad_card():
    # The same face colours appear next to the character and on the film.
    var rows=[
        [["LS","move"],["RS","view"]],
        [["A","hand"],["X","toss"]],
        [["B","ram"],["Y","rewind"]],
        [["RT","run"],["LT","forward"]],
        [["RB","retry"],["LB","undo"]]
    ]
    for i in rows.size():
        var y=174.+78.*i
        for j in 2:
            var x=100.+260.*j
            var entry=rows[i][j]
            if entry[0] in ["RS","LS"]:
                dot(x,y,25.,INK)
                ring(x,y,19.,ink(PAPER,.68),1.5)
                txt(entry[0],x,y,21.,PAPER,mono,CENTER)
            else:
                key(entry[0],x,y,INK,40.,false,entry[0])
            dash(x+43.,y,x+92.,y,ink(BROWN,.57),1.6,3.5)
            glyph(entry[1],x+137.,y,46.,INK,PAPER)
    key("ESC",236.,598.,INK,34.,false,"START")
    glyph("freeze",368.,598.,38.,INK)

func _layout_card():
    var lift=(1.-smoothstep(0.,.31,g.since))*18.
    push(821.+lift,85.+lift,.041+.0005*lift)
    rect(15.,15.,635.,684.,SHADOW)
    rect(0.,0.,635.,684.,PAPER)
    rect(0.,681.,635.,4.,Color("bb9670"))
    # Three punch holes and a fine printer's rule down the binding.
    for i in [0,1,2]:
        dot(22.,156.+i*174.,8.5,Color("947951"))
        dot(22.5,157.+i*174.,7.,INK)
    line(39.,26.,39.,657.,ink(SEAL,.34),1.4)
    txt("键位图",65.,68.,39.,INK,serif)
    txt("手柄" if g.pad_mode else "键盘  /  鼠标",558.,72.,21.,BROWN,heavy,RIGHT)
    line(66.,111.,569.,111.,INK,2.1)
    line(66.,116.,569.,116.,INK,.8)
    dash(64.,546.,568.,546.,ink(BROWN,.52),1.4,6.)
    if g.pad_mode:_pad_card()
    else:_keyboard_card()
    grain(0.,0.,635.,683.,.08)
    tape_strip(332.,4.,186.,-.092)
    pop()

func _options():
    var paused=g.mode=="pause"
    rect(0.,0.,1600.,900.,Color("080f20d3"))
    fade(0.,0.,1000.,900.,Color("0b1426ed"))
    draw_texture_rect(_cover_dots,Rect2(0,0,540,900),true,Color("69809921"))
    _layout_card()
    var x=131.
    var dy=0. if paused else 132.
    push(x-6.,105.+dy,-.045)
    var heading="中场休息" if paused else "设置"
    txt(heading,3.,4.,57,SEAL,title)
    txt(heading,0.,0.,57,PAPER,title)
    glyph("freeze" if paused else "settings",275. if paused else 157.,0.,52.,GOLD)
    pop()
    if paused:
        fit("%02d   %s"%[Book.number(g.level),Sim.TITLE[g.level]],x+539.,108.,210.,22.,MUTED,heavy,RIGHT)
    _strip(x-9.,165.+dy,566.,78.,"继续作案" if paused else "返回主菜单","resume" if paused else "home","play" if paused else "back","ESC",GOLD,true)
    _volume(x,300.+dy,"music","音乐",g.music)
    _volume(x,366.+dy,"effects","音效",g.effects)
    var full=get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]
    _option(x,433.+dy,548.,"窗口显示" if full else "全屏显示","fullscreen","window" if full else "full","" if g.pad_mode else "F11")
    if paused:
        dash(x+4.,485.,x+537.,485.,ink(MUTED,.33),1.6,6.)
        _option(x,536.,548.,"本轮重来","retry","retry","T")
        _option(x,600.,548.,"撤销上一卷","undo","undo","Z")
        _option(x,664.,548.,"长按清空录制","clear","clear","" if g.pad_mode else "X",Color("ff947b"))
        dash(x+4.,714.,x+537.,714.,ink(MUTED,.33),1.6,6.)
        _option(x,773.,248.,"主菜单","home","home")
        _option(x+300.,773.,248.,"退出游戏","quit","quit")

func _clear_hold():
    var ratio=clampf(g.clear_elapsed/1.2,0.,1.)
    var x=800.
    var y=713.
    push(x,y,-.032)
    ticket(-123.,-40.,246.,80.,NIGHT,0.,7.)
    glyph("clear",-76.,0.,37.,Color("ff8370"))
    rect(-35.,-5.,131.,10.,BLUE)
    rect(-35.,-5.,131.*ratio,10.,RED)
    pop()

