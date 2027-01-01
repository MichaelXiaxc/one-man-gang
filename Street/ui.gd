extends "res://ink_live.gd"
## Shared desk and live film are inherited to keep one CanvasItem and one
## coordinate space for artwork, animated overlays and pointer hit testing.
func _draw():
    if not g:return
    _begin_draw()
    match g.mode:
        "menu": _home()
        "cases": _cases()
        "play","rewind": _live()
        "settings","pause": _options()
        "intro": _intro()
        "win": _won()
        "movie": _movie()
        "report": _report()
        "end": _complete()
    if g.clearing:_clear_hold()
    elif g.toast_until>g.clock and g.mode in ["cases","movie","report"]:
        ticket(506.,646.,588.,58.,SEAL,0.,5.)
        fit(g.toast,800.,675.,553.,22.,PAPER,heavy,CENTER)
    _end_draw()

func _police_mark(x,y,scale):
    push(x,y,0.,scale,scale)
    shape([-25,-25,-9,-26,0,-32,9,-26,25,-25,23,5,16,18,0,30,-16,18,-23,5],SEAL)
    shape([-20,-20,-8,-21,0,-26,8,-21,20,-20,19,3,13,15,0,24,-13,15,-19,3],PAPER)
    shape([-17,-17,-6,-18,0,-22,6,-18,17,-17,16,3,11,13,0,20,-11,13,-16,3],SEAL)
    glyph("paw",0.,-2.,29.,PAPER,SEAL)
    pop()

func _sheet(r):
    var t=g.since
    var no=Book.number(r.level)
    var slide=1.-smoothstep(0.,.36,t)
    var bounce=sin(clampf((t-.26)*4.,0.,1.)*PI)*2.8
    var printed=clampf((t-.36)/.14,0.,1.)
    var thump=absf(sin(PI*printed))
    var px=100.-42.*slide
    var py=70.-715.*slide+bounce+thump*3.
    push(px,py,-.03-.026*slide)
    # Folder, carbon copy, perforated lower edge and margin rule.
    push(-36.,24.,.024)
    rect(8.,10.,696.,744.,SHADOW)
    rect(0.,0.,696.,744.,Color("a87241"))
    rect(7.,7.,682.,730.,Color("c2915d"))
    pop()
    rect(11.,13.,683.,770.,SHADOW)
    rect(0.,0.,683.,768.,PAPER)
    rect(31.,0.,1.2,768.,ink(SEAL,.27))
    for j in 36:
        var x=j*683./36.
        shape([x,767.,x+9.5,776.,x+19.15,767.],PAPER)
    for y in [83.,389.,695.]:
        dot(15.,y,6.15,BROWN)
        dot(15.3,y+.7,4.9,INK)
    _police_mark(80.,67.,.92)
    lettering("夜猫市警察局",125.,66.,28.,SEAL,serif,3.)
    txt("案卷   Nº %03d"%no,634.,65.,23.,SEAL,serif,RIGHT)
    line(54.,111.,635.,111.,SEAL,2.65)
    line(54.,117.,635.,117.,ink(SEAL,.8),1.)
    fit(Sim.TITLE[r.level],54.,165.,355.,44.,INK,serif)
    txt("%05.2f s"%(r.tick/60.),58.,212.,21.,BROWN,mono)
    line(176.,203.,176.,222.,ink(BROWN,.42),1.65)
    txt("%02d 号  %s"%[r.winner+1,Sim.MASKS[posmod(r.winner,6)]],197.,212.,20.,BROWN)
    if t>.36:
        _stamp(530.,179., "已 结 案",-.162+.09*thump,SEAL,178.+36.*thump,75.+16.*thump,37)
    var rows=[
        ["目击嫌疑人","%d 名"%r.count],
        ["排除重复身份后","1 名"],
        ["失物  ·  "+Sim.OBJECT[r.level],money(r.cash)],
        ["财产损失",money(r.damage)],
        ["被本人撞倒","%d 次"%r.crashes],
        ["空中交接","%d 次"%r.passes],
        ["撤离  /  被捕  /  留场","%d 人   /   %d 人   /   %d 人"%[r.escaped,r.caught,maxi(0,r.count-r.escaped-r.caught)]]
    ]
    if r.has("facts") and r.facts.size()==2:
        rows[4]=r.facts[0]
        rows[5]=r.facts[1]
    line(55.,242.,635.,242.,ink(INK,.83),1.9)
    for i in rows.size():
        var y=268.+i*43.
        var row=rows[i]
        fit(row[0],57.,y,357.,22.,INK,main)
        var printed_num=i==1
        txt(row[1],631.,y,23.,SEAL if printed_num else INK,heavy,RIGHT)
        dash(56.,y+21.,634.,y+21.,ink(BROWN,.42),1.05,4.4)
    if t>.59:
        push(598.,311.,-.07,1.25,.72)
        ring(0.,0.,31.,ink(SEAL,.71),2.2,-1.31,-1.31+smoothstep(.59,.87,t)*TAU)
        pop()
    txt("调查员批注",56.,583.,22.,BROWN,serif)
    line(193.,581.,633.,581.,ink(BROWN,.29),1.1)
    push(58.,632.,-.022)
    fit(r.note,0.,0.,580.,26.,Color("263c64"),hand)
    pop()
    line(56.,670.,634.,670.,ink(BROWN,.38),1.25)
    codebar(57.,698.,211.,39.,INK)
    txt("夜 班   /   刑 侦 组",628.,716.,20.,BROWN,serif,RIGHT)
    grain(0,0,683.,768.,.091)
    tape_strip(382.,1.,158.,.097)
    pop()

func _mugshot(id,x,y,s,plate,lean=0.,end=false):
    var col=MASK_HUES[id%6]
    var clock=g.clock
    var phase=clock*2.5+id*1.226
    push(x,y,0.,s,s)
    # Dinner jacket, tie, gloves and a police slate. The six film portraits
    # share a serial in the credits, even though their masks are different.
    shape([-88,157,-79,79,-64,60,-31,49,31,49,64,60,79,79,88,157],NIGHT)
    shape([-83,156,-74,82,-61,65,-30,54,30,54,61,65,74,82,83,156],Color("273955"))
    shape([-31,52,31,52,0,120],PAPER)
    shape([-13,57,13,57,5,73,11,111,0,135,-11,111,-5,73],col)
    for side in [-1,1]:
        shape([side*25,53,side*49,59,side*38,78,side*53,84,side*10,133],INK)
    var bob=sin(phase)*1.42
    push(0.,bob,lean+.018*sin(phase*.6))
    mask(id,0.,0.,169.,fmod(clock*.42+id*.137,1.)<.033)
    pop()
    push(0.,112.+bob,-lean*.56)
    cut(-64.,-23.,128.,46.,BLACK,4.)
    edge(-59.,-18.,118.,36.,ink(PAPER,.59),1.5)
    if end:
        txt("Nº", -37.,-1.,17.,MUTED,serif,CENTER)
        txt(plate,10.,0.,27.,PAPER,mono,CENTER)
    else:
        txt(plate,0.,-1.,31.,PAPER,mono,CENTER)
    for side in [-1.,1.]:
        oval(65.*side,2.,14.,16.,NIGHT,-side*.16)
        for dy in [-9.,-1.,7.]:oval(58.*side,dy,12.4,5.,Color("344765"),side*.095)
    pop()
    pop()

func _portraits(r):
    var count=mini(6,r.count)
    var pitch=minf(151.,591./count)
    var w=maxf(234.,count*pitch+44.)
    var drift=1.-smoothstep(.14,.55,g.since)
    push(1185.-w*.5+drift*43.,60.+drift*13.,.027+.044*drift)
    rect(8.,11.,w,187.,SHADOW)
    _filmstrip(0.,0.,w,187.,0.,BLACK,Color("bda47c"))
    rect(9.,26.,w-18.,135.,Color("887058"))
    for i in 6:
        var y=34.+19.*i
        line(10.,y,w-10.,y,Color("5e4c3d"),1.8 if i%2==0 else .89)
    var s=minf(.49,pitch/195.)
    for i in count:
        var id=r.winner if i==count-1 and r.winner>=count else i
        var px=w*.5+(i-(count-1)*.5)*pitch
        _mugshot(id,px,144.-157.*s,s,"%02d"%(id+1),sin(id*2.4)*.115)
        if id==r.winner:
            star(px+38.,49.,11.,GOLD,.2)
        if r.has("where") and id<r.where.size():
            var loc=r.where[id]
            var col=MINT if loc==1 else RED if loc<0 else MUTED
            dot(px+34.,128.,12.,BLACK)
            if loc==0:line(px+29.,128.,px+39.,128.,col,2.5)
            else:glyph("check" if loc>0 else "caught",px+34.,128.,19.,col)
    if r.count>count:
        push(w-4.,6.,.081)
        ticket(-60.,-18.,93.,38.,GOLD,0.,4.)
        txt("+%d"%(r.count-count),-13.,1.,24,INK,mono,CENTER)
        pop()
    grain(0.,26.,w,133.,.102)
    tape_strip(31.,15.,112.,-.39)
    pop()

func _report():
    var r=g.summary
    if r.is_empty():return
    _table()
    _sheet(r)
    _portraits(r)
    var x=917.
    var texts=Book.goals(r.level,Sim.PAR[r.level],r.get("edition",2))
    for j in 3:
        var y=299.+j*47.
        var complete=r.stars[j]
        var tint=GOLD if complete else MUTED
        var pulse=sin(PI*clampf((g.since-.41-j*.09)/.28,0.,1.)) if complete else 0.
        star(x+20.,y,17.+5.*pulse,tint,-pulse*.3,not complete)
        fit(texts[j],x+61.,y,244. if r.special else 475.,24.,PAPER if complete else MUTED)
    if r.special:
        push(1317.,353.,-.089)
        txt("特别章",5.,-33.,17.,MINT,heavy,CENTER)
        glint(-99.,0.,13.,MINT)
        glint(111.,0.,9.,MINT)
        fit(Sim.SPECIAL[r.level],7.,0.,182.,25.,MINT,serif,CENTER)
        pop()
    dash(x,442.,1455.,442.,ink(MUTED,.39),1.5,6.)
    _strip(x-13.,470.,570.,78.,"下一案" if Book.after(r.level)>0 else "终幕","next","play","ENTER",GOLD,true)
    _option(x,590.,540.,"重看录像","movie","movie","" if g.pad_mode else "V")
    _option(x,652.,540.,"原班再来","return","forward","" if g.pad_mode else "T")
    _option(x,714.,540.,"重新作案","again","retry")
    _option(x,776.,540.,"主菜单","home","home","ESC")
    if r.get("printed",false) and not g.archive:
        glyph("reel",x+14.,837.,23.,MINT)
        txt("最佳配合已留档",x+45.,837.,20.,MINT,serif)
    if not g.album_ok:
        txt("录像保存失败，离开本案后将无法回放。",x,838.,19.,Color("ff9a86"),main)

func _complete():
    var solved=_score_count()
    var total=Book.ORDER.size()
    var complete=solved==total
    var t=g.since
    rect(0.,0.,1600.,900.,INK)
    fade(0.,0.,1600.,900.,Color("050d1cce"),1)
    draw_texture_rect(_cover_dots,Rect2(0,0,540,900),true,ink(MUTED,.098))
    push(1600.,900.,PI)
    draw_texture_rect(_cover_dots,Rect2(0,0,540,900),true,ink(MUTED,.098))
    pop()
    # A police line-up doubles as the cast bow. Uniform number plates are
    # deliberate; the investigation has turned up just one identity.
    var bounce=sin(PI*clampf(t/.8,0.,1.))
    push(800.,121.-bounce*7.,-.036)
    var heading="剧  终" if complete else "散  场"
    txt(heading,4.,6.,101.,SEAL,serif,CENTER)
    txt(heading,0.,0.,101.,PAPER,serif,CENTER)
    for side in [-1.,1.]:
        line(side*225.,0.,side*385.,0.,GOLD,2.3)
        star(side*187.,0.,15.,GOLD,.18*side)
    pop()
    txt("警方决定扩编。嫌疑人决定早睡。",800.,223.,28.,GOLD,serif,CENTER)
    push(0.,289.)
    for i in 7:
        var y=10.+i*44.
        var major=i%2==0
        line(94.,y,1506.,y,ink(MUTED,.29 if major else .17),1.8 if major else .9)
        if major:
            for x in [64.,1536.]:txt(str(180-i*10),x,y,17.,ink(MUTED,.75),mono,CENTER)
    for i in 6:
        var timing=clampf((t-.03*i)/.53,0.,1.)
        var x=232.+227.*i
        var y=159.+(1.-timing)*31.-sin(timing*PI)*14.
        _mugshot(i,x,y,1.12,"0001",.072*sin(i*1.83+.6),true)
    pop()
    rect(77.,619.,1446.,5.,CREAM)
    rect(0.,624.,1600.,276.,NIGHT)
    var special=0
    for id in Book.ORDER:
        if g.stats.get(id,{}).get("special",false):special+=1
    glyph("cases",378.,683.,34.,PAPER)
    txt("结案",414.,683.,23.,PAPER)
    txt("%02d / %02d"%[solved,total],504.,683.,27.,PAPER,mono)
    star(724.,683.,16.,GOLD)
    txt("%02d / %02d"%[_star_count(),total*3],763.,683.,27.,GOLD,mono)
    glint(1056.,683.,14.,MINT)
    txt("%02d / %02d"%[special,total],1090.,683.,27.,MINT,mono)
    _strip(487.,748.,388.,76.,"选择案件","cases","cases","ENTER",GOLD,true)
    _small(944.,751.,196.,70.,"主菜单","home","","ESC",PAPER)
    grain(0.,0.,1600.,900.,.06)

