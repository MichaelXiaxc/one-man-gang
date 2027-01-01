extends "res://ink_desk.gd"
## A live film strip. The positions come only from already recorded inputs or
## real events. No route data, per-level guides or controller logic live here.
var _roll_instance=0
var _upcoming=[]
var _parts=[]
var _holds=[]
var _first_open=-1
var _seen_events=0
var _recorded=[]
var _pose=""
var _near_at=-1.
var _key_side=1.
var _key_switch=-1.
const RECORDED_MARKS=["cart","take","switch","crash","alert","caught","power","smash","throw","pass","boost","bell","handoff","door","exit"]
const TROUBLE=["crash","alert","smash","denied","caught","diverge"]
const BURSTS={"caught":"caught","crash":"star","diverge":"cross","denied":"lock","pass":"hand","boost":"boost","exit":"exit","take":"hand","throw":"toss","save":"check","power":"socket"}

func _cue_roll(s):
    if s.get_instance_id()!=_roll_instance:
        _roll_instance=s.get_instance_id()
        _upcoming=[]
        _parts=[]
        _holds=[]
        _recorded=[]
        _first_open=-1
        _seen_events=0
        _pose=""
        for i in s.tapes.size():
            var tape=s.tapes[i]
            var gestures=[]
            _parts.append(gestures)
            var stamp=-99
            var down=-1
            for j in tape.size():
                var input=tape[j]
                # Only show actions the player actually recorded. The
                # perforation marks the start of a sustained gesture.
                var held=input.get("plate",false) or input.has("spring") or input.hold
                if held and down<0:down=j
                elif not held and down>=0:
                    if j-down>=12:_holds.append([down,j,i])
                    down=-1
                if (input.use or input.toss or input.ram) and j>=stamp+11:
                    var act="ram" if input.ram else ("toss" if input.toss else "hand")
                    if act=="hand" and input.get("target","") in ["exit","ride","park","boost","deliver","descend"]:
                        act={"exit":"exit","ride":"ride","park":"ride","boost":"boost","deliver":"deliver","descend":"descend"}[input.target]
                    _upcoming.append([j,i,act])
                    gestures.append([j,act])
                    stamp=j
            if down>=0 and tape.size()-down>=3:_holds.append([down,tape.size(),i])
    for j in range(_seen_events,s.events.size()):
        var e=s.events[j]
        if e.tag=="door" and _first_open<0:_first_open=e.t
        if e.tag in RECORDED_MARKS:
            var tint=GOLD if e.id<0 else MASK_HUES[e.id%6]
            if e.tag in TROUBLE:tint=RED
            _recorded.append([e.t,tint])
    _seen_events=s.events.size()

func _timeline(s,f,x,y,w):
    var length=Sim.TIME[s.level]
    var pct=clampf(f.tick/(length*60.),0.,1.)
    var px=x+w*pct
    var ink_live=Color("fa6850") if f.locked else MINT
    rect(x,y-2.,w,4.,Color("667589"))
    rect(x,y-2.,w*pct,4.,ink_live)
    for j in length+1:
        var mx=x+j*w/length
        var tall=j%5==0 or j==length
        rect(mx-1.,y+8.,1.65,8. if tall else 4.,ink(PAPER,.68 if tall else .38))
    for hold in _holds:
        var left=x+hold[0]*w/(length*60.)
        var right=x+hold[1]*w/(length*60.)
        var tint=MASK_HUES[hold[2]%6]
        var yy=y-13.-(hold[2]%3)*5.
        rect(left,yy,right-left,3.,ink(tint,.92 if hold[1]>=f.tick else .47))
        rect(left-3.,yy-2.,6.,7.,tint)
    for ping in _upcoming:
        if ping[0]<=f.tick:continue
        var mx=x+ping[0]*w/(length*60.)
        var c=MASK_HUES[ping[1]%6]
        var d=5.+2.*(1.-smoothstep(0.,21.,ping[0]-f.tick))
        shape([mx-d,y-7.,mx,y-7.-d,mx+d,y-7.,mx,y-7.+d],c)
    for ping in _recorded:
        if ping[0]>f.tick:break
        var mx=x+ping[0]*w/(length*60.)
        rect(mx-2.,y-6.,4.,12.,ping[1])
    shape([px-6.,y-14.,px+6.,y-14.,px,y-7.],CHALK)
    rect(px-1.5,y-9.,3.,23.,CHALK)
    var flash=f.locked or (g.started and not s.timed_out and fmod(g.clock,1.)<.66)
    if f.locked:
        glyph("lock",x-35.,y,25.,RED)
    elif f.actors.back().escaped or f.actors.back().caught:
        glyph("full",x-35.,y,25.,MUTED)
    elif g.quick_wait and g.mode=="play":
        glyph("forward",x-34.,y,25.,GOLD)
    elif g.waiting>0. and not g.started and g.mode=="play":
        ring(x-35.,y,12.,ink(PAPER,.24),3.)
        ring(x-35.,y,12.,GOLD,3.,-PI*.5,TAU*clampf(g.waiting/2.25,0.,1.)-PI*.5)
        txt(str(ceili(g.waiting/.75)),x-35.,y,18,PAPER,mono,CENTER)
    else:
        ring(x-35.,y,10.5,RED if flash else ink(MUTED,.56),2.2)
        dot(x-35.,y,6.75,RED if flash else ink(RED,.64))

func _cast_row(f,x,y,w):
    var crew=f.actors
    var count=crew.size()
    var owner=f.items.loot.owner
    if owner==-3 and f.car.loaded:owner=f.car.driver
    var visible_slots=mini(6,count)
    var start=count-visible_slots
    var gap=41. if visible_slots<6 else 35.8
    if start>0:
        gap=32.2
        fit("+%d"%start,7.,y,33.,17.,PAPER,mono)
    var left=x+w*.5-(visible_slots-1)*gap*.5
    if start>0:left+=8.
    for slot in visible_slots:
        var i=start+slot
        # Keep the carrier on the left while a seventh mask walks on.
        if slot==0 and owner>=0 and owner<start:i=owner
        var a=crew[i]
        var due=i==count-1
        var col=GOLD if due else MASK_HUES[i%6]
        var px=left+slot*gap
        var py=y-2. if due else y
        var rad=(22. if due else 18.5)*minf(1.,gap/39.)
        var next=null
        if not due and not a.escaped and not a.caught and i<_parts.size():
            for step in _parts[i]:
                if step[0]<f.tick-6:continue
                if step[0]-f.tick<57:next=step
                break
        var dt=next[0]-f.tick if next!=null else 99
        var snap=1.-smoothstep(0.,9.,absf(float(dt)))
        py-=snap*3.
        dot(px,py,rad+1.,INK)
        ring(px,py,rad,col if due else ink(col,.59),2.35 if due else 1.72)
        mask(i,px,py+1.,rad*(1.727 if due else 1.68),fmod(g.clock*.34+.102*i,1.)<.032)
        if a.caught or a.escaped:
            dot(px,py,rad,ink(NIGHT,.57))
            glyph("caught" if a.caught else "check",px,py,rad*1.3,RED if a.caught else MINT)
            continue
        if next!=null:
            var u=clampf(1.-dt/57.,0.,1.)
            ring(px,py,rad+1.,col,2.58,-PI*.5,TAU*u-PI*.5)
            var m=1.-smoothstep(28.,56.,float(dt))
            var oy=py-rad-4.-2.*snap
            dot(px,oy,(10.+snap*3.)*m,NIGHT)
            if m>.08:glyph(next[1],px,oy,(17.+snap*4.)*m,col,NIGHT)
        if i==owner:
            var bounce=1.-smoothstep(1.,22.,f.tick-a.received)
            var yy=py+rad+.537+3.26*bounce
            dot(px,yy,10.5+2.6*bounce,NIGHT)
            glyph("target",px,yy,18.91+5.*bounce,GOLD,NIGHT)
        elif a.fallen>0:
            glyph("star",px,py-rad-1.,19.,RED,NIGHT)

func _rewind_switch(x,y,w,h,count,enabled,locked,pulse=0.,interactive=true):
    var hot=false
    if interactive:
        if enabled:hot=_button(x,y,w,h,"save")
        elif not locked:_button(x,y,w,h,"save")
        else:_button(x,y,w,h,"@idle",false)
    var k=maxf(_heat("spool",hot),pulse)
    var col=ink(MUTED,.69) if not enabled or locked else MINT if hot else GOLD
    var shake=g.clock-g.empty_reel
    if not enabled and not locked and shake>0. and shake<.42:
        x+=6.*sin(shake*54.)*(1.-shake/.42)
        col=col.lerp(RED,.62*(1.-shake/.42))
    push(x+w*.5,y+h*.5-2.5*k,-.022-.013*k,1.+.035*k,1.+.035*k)
    var left=-w*.5
    var top=-h*.5
    if pulse>.01:
        line(left+20.,top-6.,left+38.,top-12.-7.*pulse,ink(GOLD,pulse),2.4)
        line(w*.5-20.,top-6.,w*.5-38.,top-12.-7.*pulse,ink(GOLD,pulse),2.4)
    ticket(left-2.,top+4.,w,h,NIGHT,67.,5.)
    ticket(left,top,w,h,col,67.,5.)
    dash(w*.5-67.,top+7.,w*.5-67.,-top-7.,ink(INK,.5),1.6,4.)
    key("R",left+33.,0.,INK,h*.62,true,"Y",PAPER)
    if locked:
        glyph("lock",left+83.,-.5,h*.61,INK)
        glyph("socket",w*.5-33.,0.,h*.49,INK)
    else:
        for i in 2:
            var xx=left+75.+i*16.-pulse*4.
            shape([xx+5.,-11.,xx-10.,0.,xx+5.,11.],INK)
        glyph("plus",w*.5-78.,0.,20.,INK)
        dot(w*.5-33.,0.,h*.39,INK)
        mask(count,w*.5-33.,1.1,h*.69)
        if not enabled:dot(w*.5-33.,0.,h*.39,ink(NIGHT,.59))
        if enabled and pulse>.04:
            ring(w*.5-33.,0.,h*.423,RED,2.8,-PI*.5,TAU*pulse-PI*.5)
    pop()

func _trigger(x,y,w,h,action_id,label,icon,enabled=true,lit=false):
    var selected=false
    if enabled:selected=_button(x,y,w,h,action_id)
    else:_button(x,y,w,h,"@idle",false)
    var fg=GOLD if selected or lit else PAPER if enabled else ink(MUTED,.49)
    var width=key_width(label,28.)
    var px=x+w*.5-width*.5-19.
    var yy=y+h*.5-2.*_heat(action_id,selected)
    key(label,px+width*.5,yy,fg,28.)
    if action_id=="fast" and lit:txt("×4",px+width+22.,yy,23,GOLD,cond,CENTER)
    else:glyph(icon,px+width+22.,yy,30.,fg,NIGHT)

func _deck(s,f,live):
    _cue_roll(s)
    var enabled=not s.locked and not s.timed_out and g.started and s.tape.size()>=3
    var pulse=0.
    if enabled and _first_open>=0 and f.tick>=_first_open:
        var dt=(f.tick-_first_open)/60.
        pulse=absf(sin(dt*6.4))*(1.-smoothstep(.45,1.77,dt)) if s.tapes.is_empty() else 0.
    fade(0,776,1600,124,ink(NIGHT,.93),3)
    rect(0.,824.,1600.,76.,Color("080f20e9"))
    line(0,824.,1600.,824.,ink(MINT if live else GOLD,.32),1.)
    var last=live and (s.timed_out or s.me().caught or s.me().escaped)
    if last:
        _last_chance(s,f)
        _timeline(s,f,608.,860.,706.)
    else:
        _cast_row(f,38.,862.,204.)
        _rewind_switch(269.,834.,199.,51.,f.actors.size(),enabled,s.locked,pulse,live)
        _timeline(s,f,551.,860.,659.)
        var lag=g.clock-g.empty_reel
        if live and not g.started and s.tapes.is_empty():
            var k=1.-smoothstep(.4,1.45,lag)
            if k>0. or s.level==1:
                var roll=.72+.13*sin(g.clock*3.7)
                if g.pad_mode:cut(842.,836.,91.,48.,NIGHT,5.)
                else:cut(765.,837.,300.,46.,NIGHT,5.)
                var tint=ink(PAPER,maxf(roll,k))
                if g.pad_mode:key("LS",887.,861.,tint,29.+5.*k,false,"LS")
                else:
                    for j in 4:
                        var spot=807.+j*38.
                        key(["W","A","S","D"][j],spot,860.+k*2.6*sin(lag*13.-.36*j),tint,28.+k*4.)
                    key("SHIFT",1001.,860.,tint,28.)
                if k>.03:
                    ring(516.,860.,18.+k*6.,ink(RED,k*.79),2.4)
                    line(555.,859.,555.+239.*(1.-k),859.,ink(GOLD,k),3.)
    if live:
        if not last:_trigger(1244.,832.,103.,60.,"retry","T","retry")
        _trigger(1351.,832.,105.,60.,"undo","Z","undo",not s.tapes.is_empty())
        _trigger(1461.,832.,105.,60.,"fast","Q","forward",not s.timed_out,g.quick_wait)
    else:
        glyph("rewind",1410.,859.,41.,MINT)

func _clapper(s,f,live):
    var n=s.level
    var remaining=maxf(0.,Sim.TIME[n]-f.tick/60.)
    var alarm=f.alarm>=0
    fade(0.,0.,1600.,113.,Color("050c1cba"),1)
    fade(0.,0.,1600.,102.,Color("08132290"),1)
    push(24.,19.,-.022)
    ticket(0.,2.,63.,55.,NIGHT,0.,4.)
    ticket(0.,0.,63.,55.,PAPER,0.,4.)
    txt("%02d"%Book.number(n),31.,26.,35.,INK,cond,CENTER)
    pop()
    fit(Sim.TITLE[n],101.,29.,277.,25.,PAPER,heavy)
    glyph("target",111.,61.,22.,GOLD,NIGHT)
    fit(Sim.OBJECT[n],129.,61.,194.,20.,GOLD,heavy)
    if alarm:
        var blink=absf(sin(g.clock*5.1))
        var accent=Color("ff654f")
        glyph("siren",1248.,43.,35.,accent,NIGHT,.09*sin(g.clock*8.))
        for side in [-1.,1.]:
            line(1248.+side*20.,43.,1248.+side*(23.+6.*blink),43.,ink(accent,blink),3.)
        var kin=.088+.048*blink
        fade(0.,0.,81.,824.,ink(RED,kin))
        fade(1519.,0.,81.,824.,ink(RED,kin),2)
    var tint=Color("ff7962") if remaining<=3. else PAPER
    var cs=ceili(remaining*100.)
    txt("%02d"%(cs/100),1364.,43.,45.,tint,mono,RIGHT,4,NIGHT)
    txt(".%02d"%(cs%100),1361.,48.,29.,tint,mono,0,3,NIGHT)
    if live:
        var hot=_button(1460.,11.,122.,65.,"pause")
        glyph("freeze",1489.,43.,32.,GOLD if hot else PAPER)
        key("ESC",1540.,44.,GOLD if hot else PAPER,26.,false,"START")

func _nearby(s,a):
    # Return only keys and silhouettes valid within reach at this moment.
    if a.caught or a.escaped or a.fallen>0 or a.get("duck",0.)>.0 or a.get("vault",0.)>0. or s.timed_out:return []
    var key_id=s.nearest(a)
    var cues=[]
    if key_id=="deliver":
        return [["E","deliver",MINT]]
    if key_id=="unpin" and a.get("paused",false):return [["E","drop",PAPER]] if s.tick-a.stopped_at>=19 else []
    if key_id=="unwind":return [["E","hand",MINT]]
    if key_id=="unpin":return [["E","drop",PAPER]] if a.rest>28 else []
    if key_id=="glaze":return [["E","hand",GOLD],["F","toss",PAPER]]
    if key_id=="caged":return []
    if key_id in ["scoop","spin"]:return [["E","hand" if key_id=="scoop" else "hold",GOLD if key_id=="scoop" else PAPER]]
    if s.level==12 and key_id=="loot" and not s.locked:return [["","socket",RED]]
    if key_id=="ramp":return [["","dock",GOLD]]
    if a.dash:return []
    if key_id.begins_with("pad"):
        if a.holding<0:cues.append(["E","hold",PAPER])
    elif key_id=="table":return []
    elif key_id=="kettle":
        if a.steer:return []
        cues.append(["E","hold",PAPER])
    elif key_id=="catapult":return [["E","ram",PAPER]]
    elif key_id=="plank":
        if not a.dragging:cues.append(["E","hold",PAPER])
    elif key_id=="fringe":
        if a.get("runner",a.get("cloth",-1))<0:cues.append(["E","hold",PAPER])
    elif key_id=="grip":
        if a.has("fork"):return [["E","slider",MINT if a.fork else PAPER]]
        if not a.get('viewfinder',a.get('fork',false)):cues.append(["E","hold",PAPER])
    elif key_id.begins_with("pole"):
        return [["E","hold",GOLD]] if a.rod<0 else [["E","hold",MINT],["F","toss",GOLD]]
    elif key_id.begins_with("pump"):
        if a.get("pump",-1)<0:cues.append(["E","hold",PAPER])
    elif key_id=="draw":cues.append(["E","hold",GOLD])
    elif key_id=="boost":
        if not a.get("brace",false):
            var lift=preload("res://tempo.gd").helper(s,a)
            cues.append(["E","boost",MINT if lift!=null else PAPER])
    elif key_id=="help":
        if s.level in [14,55] and s.show.recovery>0:
            if s.within(a.p,s.items.loot.p,1.76):return [["E","righting",MINT if a.helping else GOLD]]
            return []
        if a.p.distance_to(s.items.loot.p)<2.3 and not a.get("helping",false):cues.append(["E","hold",PAPER])
    elif key_id=="drop":
        cues.append(["E","drop",PAPER])
        if s.level not in [10,14,55] or a.hand!="loot":cues.append(["F","toss",PAPER])
    elif key_id in ["leave","park"]:
        if s.car.vel.length()<.21 or s.level in [30,34]:cues.append(["E","exit",PAPER])
    elif key_id not in ["","steady"]:
        var glyph_id={"exit":"exit","ride":"ride","load":"load","swap":"swap","socket":"socket","descend":"descend","land":"drop"}.get(key_id,"hand")
        if s.level==41 and key_id in ["loot","lamp"]:glyph_id="squid" if key_id=="loot" else "lantern"
        cues.append(["E",glyph_id,GOLD if key_id=="loot" else PAPER])
        if key_id=="ride" and a.hand=="loot" and s.level in [15,16,30]:cues.append(["F","toss",PAPER])
    if not a.ride and (a.hand=="" or (s.level in [16,23] and s.rule!=null and s.rule.can_shove(s,a))) and a.cool<=0 and (cues.size()<2 or s.level==16 and a.hand=="loot"):
        var ram=s.near_cart(a) or s.at_plunger(a) or (s.rule and s.rule.can_shove(s,a))
        if not ram and not s.items.sign.get("hidden",false) and not s.items.sign.tipped:ram=a.p.distance_to(s.items.sign.p)<1.87
        if not ram and s.level==7:ram=s.devices.any(func(d):return d.kind in ["bell","bumper"] and s.within(a.p,d.p,1.76))
        if not ram and s.dog and not s.guard.blocked:ram=a.p.distance_to(s.guard.p)<1.84
        if ram:cues.append(["SPACE","ram",PAPER])
    return cues

func _actor_top(f,a):
    var at=a.p+g.view.sidestep(f,a)
    var h=2.54 if a.id%6==0 else 2.18
    if a.get("flying",false):h+=.82*(1.-a.vault)+1.94*sin(PI*a.vault)
    if a.get("plank",0)!=0:h+=.87
    if a.hand=="loot" and f.show.has("wind"):h+=.951
    if a.ride:h+=.49
    if f.level in [15,16] and a.hand=="loot" and absf(a.dir.x)>.22:
        for gate in f.gates:
            if gate.v>=.72 or not gate.rect.grow(1.65).has_point(a.p):continue
            var diff=gate.rect.get_center().x-a.p.x
            if diff*a.dir.x>.0:h+=.93*(1.-smoothstep(.61,1.526,absf(diff)))
    if f.level==16 and f.show.has("shuttle"):
        var v=(a.p-preload("res://porter.gd").point(f.show)).abs()
        h+=.58*(1.-smoothstep(.66,1.24,v.x))*(1.-smoothstep(.36,.81,v.y))
    if f.level==54:h+=a.get("rise",.0)
    if a.caught or a.fallen>0:h-=.92
    return g.view.screen(at,h)

func _cover(f,cx,cy,width,side):
    var zone=Rect2(cx+24. if side>0 else cx-24.-width,cy-24.,width,48.)
    var loss=0.
    if zone.position.x<14. or zone.end.x>1586.:loss+=70.
    for a in f.actors:
        if a==f.actors.back() or a.escaped or a.ride:continue
        var p=g.view.screen(a.p,1.18)
        if zone.grow_individual(29,47,29,47).has_point(p):loss+=4.
    for k in f.items:
        var o=f.items[k]
        if o.get("hidden",false) or o.owner>=0:continue
        var p=g.view.screen(o.p,o.height+.48)
        if zone.grow(42. if k=="loot" else 26.).has_point(p):loss+=20. if k=="loot" else 2.
        if k=="loot" and o.owner==-1:
            # Reserve the next few frames too. A fast pass should not
            # briefly disappear behind the hand before crossing the badge.
            var delta=o.vel*.118
            if f.level==56:delta=f.show.air_v*.121 if f.show.phase==3 else f.show.song*7.
            var future=g.view.screen(o.p+delta.limit_length(1.43),o.height+.55)
            if zone.grow(35.).has_point(future):loss+=11.
    return loss

# The plate on the van is also the first stamp on the receipt. Only
# missing accomplices appear in the margin. Their hands are still free
# to enter the van, even when the last bag has already reached the step.
func _roll_call(total,onboard,waiting,jail,x,y,stamped=false):
    var filled=onboard==total
    var outline=MINT if filled else GOLD
    var count="%d/%d"%[onboard,total]
    var used=mini(3,waiting.size())
    var left=1.+(10. if total>9 else .0)
    var w=99.+left*2+used*31.+(26. if waiting.size()>3 else .0)
    push(x,y,.0 if stamped else -.034)
    if not stamped:
        cut(-w*.5+2.,-19.,w,44.,SHADOW,6.)
        cut(-w*.5,-22.,w,44.,NIGHT,6.)
    var cursor=-w*.5+21.
    if stamped:glyph("ride",cursor,.0,26.,MUTED)
    else:star(cursor,.0,13.4,GOLD if filled else ink(MUTED,.79),.0,not filled)
    fit(count,cursor+19.,.0,55.+2.*left,20.,outline,mono)
    cursor+=92.+2.*left
    for j in used:
        var i=waiting[j]
        var trouble=jail.has(i)
        dot(cursor,-1.,15.,BLUE)
        mask(i,cursor,-2.,26.)
        dot(cursor+8.,8.,8.5,SEAL if trouble else NIGHT)
        glyph("caught" if trouble else "time",cursor+8.,8.,15.,PAPER if trouble else GOLD)
        cursor+=31.
    if waiting.size()>3:fit("+%d"%(waiting.size()-3),cursor-11.,.0,30.,15.,PAPER,mono)
    pop()
    return Rect2(x-w*.5,y-24.,w,49.)

func _board(f,s):
    if f.actors.size()<2:return Rect2()
    var who=f.items.loot.owner
    if who==-3:who=f.car.driver
    if who<0 or not s.can_deliver(f.actors[who]) or s.timed_out:return Rect2()
    var waiting=[]
    var jail=[]
    for a in f.actors:
        var state=s.status_on_departure(a,who)
        if state<=0:waiting.append(a.id)
        if state<0:jail.append(a.id)
    var p=g.view.screen(Sim.VAN+Vector2(-2.724,0.),2.568)
    return _roll_call(f.actors.size(),f.actors.size()-waiting.size(),waiting,jail,p.x,p.y+51.)

func _locator(f,s):
    var a=f.actors.back()
    if a.escaped or a.caught:return Rect2()
    # Keep the live catch readable. A canvas handle is its own locator.
    if s.level==25:
        var st=f.show
        if st.stage==2 or (st.stage==1 and f.tick-st.fall>=28) or (st.sprung and f.tick-st.launch<32):return Rect2()
    var p=_actor_top(f,a)
    var cy=p.y-28.+1.5*sin(g.clock*5.6)
    var cx=p.x
    var hem=s.level==25 and a.get("hem",-1)>=0
    var straddling=hem or a.get("viewfinder",false) or s.level==26 and absf(a.p.x-f.items.camera.p.x)<.82 and a.p.y>f.items.camera.p.y-.36 and a.p.y<f.items.camera.p.y+2.26
    if s.level==2 and a.hand=="loot" and (a.dir.y<-.05 or f.tick-a.received<26):
        straddling=true
    var at_rim=straddling or cy<81. or (cy<110. and (cx<337. or cx>1215.))
    var side=1. if cx<800. else -1.
    if straddling:side=1. if a.p.x<5.5 else -1.
    if f.level==56 and a.rod>=0:
        var r=f.show.rods[a.rod]
        var stalk=g.view.screen(r.p,r.height+.912)
        cy=minf(cy,stalk.y-39.)
        if cy<84.:at_rim=true
    if hem:side=1. if a.p.x>=f.show.middle.x else -1.
    if at_rim:
        cx+=side*(73. if straddling else 58.)
        cy=maxf(114.,p.y+29.)
    var cues=_nearby(s,a)
    var id="" if cues.is_empty() else cues[0][1]
    if id!=_pose:
        _pose=id
        _near_at=g.clock
    var k=smoothstep(0.,.126,g.clock-_near_at)
    var tint=GOLD
    if id=="deliver":tint=MINT
    if at_rim:
        shape([cx-side*30.,cy,cx-side*15.,cy-7.,cx-side*15.,cy+7.],tint)
    else:
        shape([cx-9.,cy+15.,cx+9.,cy+15.,cx,cy+30.],INK)
        shape([cx-7.,cy+16.,cx+7.,cy+16.,cx,cy+27.],tint)
    dot(cx,cy,20.,NIGHT)
    ring(cx,cy,17.8,tint,2.35)
    mask(a.id,cx,cy+1.,30.5)
    var zone=Rect2(cx-23.,cy-22.,46.,53.)
    if cues.is_empty():return zone
    if id in ["dock","deliver"]:
        # The van holds the same latch throughout the approach. Its
        # moving tongue becomes the load key when the parcel is aligned.
        var q=g.view.screen(Sim.VAN+Vector2(-1.311,0.),2.568)
        var here=id=="deliver"
        var accepted=not here and a.get("loading",-99)>=0
        # The loading latch never locks a player's choice. If the guard
        # has reached the carrier the handcuffs flash on that same latch.
        var danger=here and s.contested(a)
        var width=142. if danger else 138. if accepted else 104.
        var fg=Color("ff795f") if danger else MINT if here else GOLD
        var ready=1.-smoothstep(0.,.184,g.clock-_near_at) if here else .0
        var spring=sin(ready*PI)
        push(q.x,q.y,-.035,1.+spring*.089,1.+spring*.089)
        cut(-width*.5,-23.,width,46.,NIGHT,6.)
        cut(-width*.5+4.,17.,width-8.,3.,fg,1.)
        if here:
            key("E",-44. if danger else -23.,-2.,fg,29.,true)
            glyph("deliver",-2. if danger else 20.,-1.,32.,fg,NIGHT)
            if danger:
                var flash=absf(sin(f.tick*.285))
                dot(43.,-2.,18.,SEAL)
                glyph("caught",43.,-2.,28.+flash*5.,PAPER,SEAL,-.16)
                cut(-width*.5+4.,17.,maxf(3.,(width-8.)*flash),3.,PAPER,1.)
        else:
            var direction=Sim.VAN-(s.car.p if a.ride else a.p)
            # Once the bumper has reached the doors, only the crosswise
            # movement remains. Never point through the metal of the van.
            if not a.ride and s.van_lip(a.p):direction=Vector2(1.,.3)
            elif absf(direction.y)>.92 and direction.x>=-(Sim.DOCK if a.ride else Sim.HANDOFF)+.131:direction.x=.0
            elif absf(direction.y)<=.92:direction.y=.0
            # Project the approach through the same camera as the van.
            var angle=(g.view.screen(Sim.VAN)-g.view.screen(Sim.VAN-direction)).angle()
            if accepted:key("E",-43.,-2.,GOLD,26.,true)
            glyph("arrow",-4. if accepted else -25.,-2.,25.+2.*cos(10.*g.clock),GOLD,NIGHT,angle)
            glyph("ride",39. if accepted else 20.,-1.,30.,GOLD,NIGHT)
        pop()
        return zone.merge(Rect2(q.x-width*.5,q.y-24.,width,48.))
    if cues[0][0]=="" and cues[0][1]=="socket":
        var x=clampf(cx+side*64.,51.,1549.)
        var y=clampf(cy,95.,777.)
        push(x,y,-.047)
        cut(-41.,-20.,82.,40.,NIGHT,7.)
        glyph("socket",-17.,0.,26.+sin(11.*g.clock)*2.,RED,NIGHT)
        glyph("lock",17.,0.,25.,GOLD,NIGHT)
        pop()
        return zone.merge(Rect2(x-41.,y-20.,82.,40.))
    # Keep the badge clear of the actor's silhouette. Never attach a label
    # to a distant prop, to the floor or to a projected trajectory.
    var cart=s.near_cart(a) and cues.any(func(pair):return pair[1]=="ram")
    var width=8.+(33. if cart else 0.)
    for cue in cues:width+=key_width(cue[0],28.)+(76. if cue[1]=="slider" else 44.)
    if not at_rim:
        if absf(_key_switch-g.clock)>.24:
            var front=_cover(f,cx,cy,width,_key_side)
            if front>0. and _cover(f,cx,cy,width,-_key_side)<front:
                _key_side*=-1.
                _key_switch=g.clock
        side=_key_side
        if s.level==41 and a.p.x>4.56 and a.p.x<7.13 and a.p.y<5.1:
            # Leave the close side of the jetty clear for the boat.
            side=1.
    var x=cx+side*(width*.5+24.+(1.-k)*5.)
    var y=cy
    if cues[0][1] in ["exit","ride"] and s.at_van(a):
        var roof=g.view.screen(Sim.VAN+Vector2(-1.311,0.),2.568)
        x=roof.x
        y=roof.y
    elif f.level==56 and a.rod==4 and f.items.loot.p.distance_to(a.p)<5.1 and cx>width+42.:
        x=cx-width*.5-27.
    if cy<100 and (x-width*.5<315 or x+width*.5>1220):y=109.
    x=clampf(x,20.+width*.5,1580.-width*.5)
    push(x,y,-.031,.95+k*.05,.95+k*.05)
    var l=-width*.5
    cut(l,-21.,width,43.,ink(NIGHT,.97),6.)
    var pos=l+7.
    for cue in cues:
        var w=key_width(cue[0],28.)
        var c=cue[2]
        var hold_mark=cue[1] in ["slider","hold"]
        var pressed=hold_mark and a.get("fork",false)
        key(cue[0],pos+w*.5,1.5 if pressed else -.6,c,27. if pressed else 28.,true)
        if cue[1]=="righting":
            var done=clampf(1.-s.show.recovery/152.,0.,1.)
            ring(pos+w+18.,-.5,16.,ink(c,.35),3.)
            ring(pos+w+18.,-.5,16.,c,3.,-PI*.5,TAU*done-PI*.5)
            glyph("hand",pos+w+18.,-.5,21.,c,NIGHT)
            pos+=w+44.
            continue
        if hold_mark:
            var amount=1. if pressed else minf(1.,fposmod(g.clock*.935,1.3)*1.6)
            rect(pos,15.,w,2.7,ink(c,.26))
            rect(pos,15.,w*amount,2.7,MINT if pressed else GOLD)
        if cart and cue[1]=="ram":
            var direction=s.cart_direction(a)
            glyph("ram",pos+w+18.,0.,28.,c,NIGHT)
            glyph("arrow",pos+w+50.,0.,26.+2.*sin(g.clock*7.),GOLD,NIGHT,direction.angle())
            pos+=33.
        elif cue[1]=="slider":
            var travel=-sin(6.6*g.clock)*1.62 if not pressed else 2.*signf(f.show.drag)
            glyph("clasp",pos+w+18.,travel,28.,c,NIGHT)
            for sign in [-1.,1.]:
                var hit=pressed and f.show.drag*sign>.02
                var ink_c=MINT if hit else GOLD if not pressed else PAPER
                var spread=10.+1.12*cos(6.6*g.clock)
                glyph("arrow",pos+w+47.,spread*sign,20. if hit else 17.,ink_c,NIGHT,sign*PI*.5)
            pos+=32.
        else:glyph("clasp" if hold_mark else cue[1],pos+w+18.,0.,28.,c,NIGHT)
        pos+=w+44.
    pop()
    return zone.merge(Rect2(x-width*.5,y-23.,width,46.))


func _alarm_mark(f):
    if not g.sim.dog or f.guard.stun>0 or f.guard.blocked:return
    if not f.guard.angry and f.level!=6:return
    var mark=f.items.loot.owner
    if mark<0:return
    var carrier=f.actors[mark]
    var d=carrier.p.distance_to(f.guard.p)
    if d>3.65:return
    var threat=1.-smoothstep(.873,3.65,d)
    var pulse=absf(sin(f.tick*.286))*threat
    var over=g.view.cam.unproject_position(g.view.dog.position+Vector3.UP*2.17)
    var p=_actor_top(f,carrier)
    var side=1. if over.x>=p.x-1. else -1.
    var x=over.x
    var y=over.y-31.
    if absf(over.x-p.x)<56. and absf(over.y-p.y)<66.:x=p.x+side*55.
    push(clampf(x,35.,1565.),clampf(y,97.,782.),.055*sin(f.tick*.23),.621+.34*threat,.621+.34*threat)
    shape([-27,-17,-20,-26,17,-26,28,-16,26,15,18,21,6,21,-2,33,-8,21,-21,21,-28,12],INK)
    shape([-23,-13,-17,-22,15,-22,23,-13,21,13,15,17,3,17,-2,25,-6,17,-18,17,-24,10],SEAL if d<1.14 else Color("ab4a26"))
    glyph("caught",0.,-2.,34.+pulse*3.,PAPER,INK,-.261)
    if d<1.72:
        for j in [-1.,0.,1.]:
            var v=Vector2.UP.rotated(j*.497)
            line(v.x*32.,v.y*32.,v.x*(39.+10.*pulse),v.y*(39.+10.*pulse),Color("ff673e"),4.)
    pop()

func _reaction(f,zone):
    var marked={}
    var spoken=false
    for i in range(g.sim.events.size()-1,-1,-1):
        var e=g.sim.events[i]
        var age=f.tick-e.t
        if age<0:continue
        if age>99:break
        if e.tag=="till" and not spoken:
            # Only the register gets a line. This is a joke by the cashier,
            # independent of the player's success, failure or current input.
            var p=g.view.screen(e.p,1.34)
            var x=clampf(p.x+148.,156.,1444.)
            var y=clampf(p.y-40.,126.,774.)
            if zone.intersects(Rect2(x-108.,y-44.,216.,88.)):
                y=clampf(y-85.,118.,751.)
            var scale=.89+.11*smoothstep(0.,8.,age)
            push(x,y,-.07,scale,scale)
            shape([-89,16,-125,38,-54,18],PAPER)
            cut(-98.,-23.,196.,46.,PAPER,8.)
            txt("欢迎下次光临！",5.,0.,22.,INK,serif,CENTER)
            pop()
            spoken=true
        if age>40 or e.id<0 or e.id>=f.actors.size() or marked.has(e.id) or not BURSTS.has(e.tag):continue
        if e.id==f.actors.back().id and e.tag not in ["caught","denied","crash"]:continue
        var a=f.actors[e.id]
        if a.escaped and e.tag!="exit":continue
        var p=_actor_top(f,a)
        var x=p.x
        var y=p.y-13.-age*.49
        var box=Rect2(x-18.,y-18.,36.,36.)
        if y<44. or zone.intersects(box):continue
        var clash=false
        for q in marked.values():
            if box.intersects(q):clash=true
        if clash:continue
        marked[e.id]=box
        var tint=Color("ff6d52") if e.tag in TROUBLE else MINT
        var scale=1.-.72*smoothstep(31.,40.,age)
        dot(x,y,15.*scale,INK)
        glyph(BURSTS[e.tag],x,y,24.*scale,tint,NIGHT)

func _last_chance(s,f):
    # The street stays live. No generic timeout covers an arrest, a trailing
    # teammate or the state of the van. A yellow splice adds one more mask.
    var a=f.actors.back()
    var caught=a.caught
    var y=861.
    var w=525.
    var l=15.
    var next=not f.locked and s.tape.size()>=3
    var red=Color("ff765f")
    dot(l+49.,y,30.,BLUE)
    ring(l+49.,y,30.,MINT if a.escaped else red,2.5)
    mask(a.id,l+49.,y+2.,50.)
    if caught:
        dot(l+73.,y+13.,18.,SEAL)
        glyph("caught",l+73.,y+13.,31.,PAPER,SEAL,-.18)
    elif a.escaped:
        dot(l+73.,y+13.,18.,MINT)
        glyph("deliver",l+73.,y+13.,31.,INK,MINT)
    else:
        dot(l+73.,y+13.,18.,SEAL)
        glyph("time",l+73.,y+13.,27.,PAPER,SEAL)
    if next:
        var skip=sin(g.clock*4.4)
        glyph("arrow",l+120.+skip*2.,y,28.,GOLD)
        _rewind_switch(l+145.,y-28.,205.,56.,f.actors.size(),true,false,.4+.35*skip)
    else:
        _rewind_switch(l+145.,y-28.,205.,56.,f.actors.size(),false,f.locked)
    var retry_x=l+w-160.
    var active=_button(retry_x,y-32.,145.,64.,"retry")
    ticket(retry_x,y-28.,144.,56.,MINT if active else PAPER,0.,5.)
    key("T",retry_x+44.,y,INK,29.,false)
    glyph("retry",retry_x+104.,y,36.,INK,PAPER)

func _rewinding():
    var k=clampf(g.since/.52,0.,1.)
    var wave=sin(k*PI)
    var sweep=fposmod(g.since*3038.,900.)
    rect(0.,0.,1600.,900.,ink(MINT,.12*wave))
    for i in 13:
        var y=fposmod(sweep+i*138.6,900.)
        var x=fposmod(-g.since*2152.+i*463.,2080.)-420.
        rect(x,y,242.+i*31.,2.+sin(i+1.),ink(CHALK,wave*.45))
    for side in [-1.,1.]:
        var x=0. if side<0 else 1600.-100.*wave
        rect(x,0.,101.*wave,900.,ink(NIGHT,wave*.84))
        for j in 21:
            var py=fposmod(sweep+j*46.,955.)-40.
            cut(x+34.*wave,py,32.*wave,21.,ink(PAPER,.87*wave),3.*wave)
    push(800.,465.,-.064,.78+.22*wave,.78+.22*wave)
    ticket(-174.,-54.,348.,108.,NIGHT,0.,11.)
    dot(-103.,0.,37.,BLUE)
    dot(103.,0.,37.,BLUE)
    ring(-103.,0.,37.,ink(PAPER,.61),2.3)
    ring(103.,0.,37.,GOLD,3.)
    mask(g.sim.actors.size()-1,-103.,2.,65.)
    mask(g.sim.actors.size(),103.,2.,66.)
    glyph("rewind",-8.-5.*sin(k*PI),1.,57.,MINT)
    glyph("plus",44.,1.,22.,PAPER)
    pop()

func _live():
    var s=g.sim
    var f=g.frame
    var live=g.mode=="play"
    if not live:_rewinding()
    _clapper(s,f,live)
    if live:
        _alarm_mark(f)
        var zone=_locator(f,s)
        var board=_board(f,s)
        if board.has_area():zone=board if not zone.has_area() else zone.merge(board)
        _reaction(f,zone)
    _deck(s,f,live)


func _iris(x,y,r,c):
    if r<1.:
        rect(0.,0.,1600.,900.,c)
        return
    if r>1050.:return
    # Four concave corners avoid any use of a full-screen shader. The circular
    # edge stays round on all devices because it is drawn in canvas space.
    for k in 4:
        var arc=PackedVector2Array()
        push(x,y,k*PI*.5)
        arc.append(Vector2(1300.,0.))
        arc.append(Vector2(1300.,1300.))
        arc.append(Vector2(0.,1300.))
        for j in range(50,-1,-1):arc.append(Vector2.from_angle(j*PI/100.)*r)
        draw_colored_polygon(arc,c)
        pop()
    ring(x,y,r,ink(c,.81),2.)

func _intro():
    var t=g.since
    var n=g.level
    var no=Book.number(n)
    var release=smoothstep(.68,1.09,t)
    var settle=1.-smoothstep(0.,.28,t)
    var aperture=427.*smoothstep(.01,.49,t)+620.*release
    _iris(800.,450.,aperture,NIGHT)
    rect(0.,0.,1600.,900.,ink(NIGHT,.46*(1.-release)))
    if release<.95:
        var x=800.+settle*146.-release*1230.
        push(x,445.+42.*settle-116.*release,-.055+.09*settle-.124*release)
        ticket(-378.,-116.,752.,243.,ink(BLACK,.89),151.,16.)
        ticket(-376.,-124.,752.,243.,PAPER,151.,16.)
        dash(225.,-100.,225.,95.,ink(BROWN,.72),2.4,8.)
        line(-337.,-96.,189.,-96.,SEAL,2.)
        line(-337.,85.,189.,85.,SEAL,2.)
        txt("第 %02d 案"%no,299.,-74.,24.,SEAL,serif,CENTER)
        glyph("target",301.,-13.,52.,SEAL,PAPER)
        codebar(249.,45.,102.,39.,INK)
        fit(Sim.TITLE[n],-73.,-26.,491.,65.,INK,title,CENTER)
        txt(Sim.OBJECT[n],-73.,46.,27.,BROWN,serif,CENTER)
        for dir in [-1,1]:star(-73.+dir*139.,45.,9.6,SEAL)
        grain(-357.,-117.,713.,231.,.09)
        pop()

func _won():
    var r=g.summary
    if r.is_empty():return
    var t=g.since
    var punch=sin(PI*clampf(t/.51,0.,1.))
    var winner=maxi(0,r.winner)
    var scale=.96+.075*punch
    var hold=smoothstep(.05,.46,t)
    # Widescreen matte, a single award ticket, then a shower of foil flecks.
    rect(0,0,1600.,72.+hold*14.,NIGHT)
    rect(0.,800.-hold*14.,1600.,115.,NIGHT)
    for j in 28:
        var q=t-j%6*.027
        if q<0. or q>1.64:continue
        var side=1. if j%2 else -1.
        var vx=137.+absf(sin(.81*j))*246.
        var x=800.+side*(214.+vx*q)
        var y=92.+57.*sin(1.73*j)+211.*q*q-(41.+109.*absf(cos(j*4.)))*q
        var c=[GOLD,PAPER,MINT,RED][j%4]
        push(x,y,(j+q)*5.)
        rect(-2.,-6.,4.+3.*absf(sin(11.*q+j)),12.,ink(c,1.-smoothstep(.96,1.64,q)))
        pop()
    push(800.,89.-8.*punch,-.035,scale,scale)
    ticket(-338.,-48.,663.,117.,SEAL,261.,10.)
    ticket(-334.,-54.,663.,117.,GOLD,261.,10.)
    dash(68.,-40.,68.,49.,ink(INK,.53),1.8,6.)
    dot(-259.,3.,42.,INK)
    mask(winner,-259.,4.,76.,fmod(g.clock*.51,1.)<.028)
    fit(Sim.OBJECT[r.level],-195.,-1.,235.,40.,INK,title)
    fit(money(r.cash),195.,-2.,214.,42.,INK,cond,CENTER)
    grain(-323.,-51.,641.,112.,.105)
    pop()
    for j in 3:
        var s=sin(PI*clampf((t-.15-j*.1)/.43,0.,1.))
        var col=GOLD if r.stars[j] else ink(MUTED,.68)
        star(743.+j*57.,843.-7.*s,21.+6.*s,col,-.09+.16*s,not r.stars[j])
    if r.count>1 and r.escaped<r.count and r.has("where"):
        var waiting=[]
        var jail=[]
        for i in r.where.size():
            if r.where[i]<=0:waiting.append(i)
            if r.where[i]<0:jail.append(i)
        _roll_call(r.count,r.escaped,waiting,jail,552.,843.,true)
        line(668.,820.,668.,866.,ink(MUTED,.41),1.3)
    _small(64.,811.,240.,76.,"回放","movie","","ENTER",PAPER,"A")
    _small(1353.,811.,195.,76.,"结案","print","","ESC",PAPER,"B")

func _film_action(x,w,id,symbol,label,cap,pad,lit=false):
    var hover=_button(x,823.,w,62.,id)
    var fg=GOLD if hover else MINT if lit else PAPER
    var kw=key_width(cap,27.,pad)
    var cy=854.-_heat(id,hover)*2.
    key(cap,x+kw*.5+7.,cy,fg,27.,false,pad)
    var xx=x+kw+19.
    if symbol!="":
        glyph(symbol,xx+14.,cy,28.,fg,NIGHT)
        xx+=39.
    if label!="":fit(label,xx,cy,w-(xx-x)-3.,22.,fg)
    if hover:line(x+7.,881.,x+w-8.,881.,ink(GOLD,.76),2.)

# The projector reads the original commands in the can, never the player's
# live controls. Filled caps show a held key. A hairline of afterglow keeps
# a one-tick tap readable at normal speed. Pausing shows just that tick.
# On an exact event frame a mask beside the keys identifies the person
# who made the gesture. The take number on the left stays put, even if
# an earlier actor performs the final delivery or rescues the current one.
func _projection_input(at):
    var s=g.sim
    var last=s.actors.size()-1
    var who=last
    var pos=ceili(at)-1
    var symbol=""
    if s.won and at>=s.tick-.00001:
        who=s.winner
        symbol="deliver"
    elif g.paused_film or g.guide.is_empty():
        # A paused marker is exact. At speed hold the mask through the
        # same tail as the light from the one-frame tap. A newer input
        # from the current actor takes precedence over that afterglow.
        # Follow the identifiable actor for a whole gesture. Pausing
        # a fraction after a shoulder check still shows its owner, but
        # only the actual input frame gets a solid button.
        var window=39 if g.guide.is_empty() else 0
        var latest=-100
        for e in s.events:
            if e.t>pos:break
            if e.t<pos-window or e.tag not in RECORDED_MARKS:continue
            if e.id<0 or e.id>last:continue
            if e.t<pos-18 and e.tag not in ["cart","take","boost","throw","power","smash","caught"]:continue
            if not g.guide.is_empty() and e.id!=last:continue
            if latest==e.t and symbol!="":
                if who==last or e.id!=last:continue
            who=e.id
            latest=e.t
            symbol=BURSTS.get(e.tag,"ram" if e.tag=="cart" else "deliver" if e.tag=="handoff" else "")
        if who!=last and latest<pos:
            for t in range(latest+1,mini(pos+1,s.tape.size())):
                var now=s.tape[t]
                if now.use or now.ram or now.toss:
                    who=last
                    symbol=""
                    break
    var reel=s.tape if who==last or who<0 or who>=s.tapes.size() else s.tapes[who]
    var c=reel[pos] if pos>=0 and pos<reel.size() else Sim.IDLE
    if who!=last and pos>=reel.size() and not reel.is_empty() and reel.back().get("hold",false):
        c={"hold":true}
    elif who==last and pos>=reel.size() and g.frame.locked:
        var actor=g.frame.actors[last]
        var lights=actor.get("bulbs",0)
        c={"d":actor.get("needle",Vector2.ZERO),"run":bool(lights&1),"hold":bool(lights&2),"toss":bool(lights&4),"ram":bool(lights&8)}
        if symbol=="":symbol="socket"
    return [who,symbol,reel,pos,c]

func _film_keys(at):
    var shot=_projection_input(at)
    var reel=shot[2]
    var pos=shot[3]
    var c=shot[4]
    if shot[0]>=0:
        mask(shot[0],934.,35.,36.)
        if shot[1]!="":glyph(shot[1],887.,34.,29.,GOLD,NIGHT)
        if shot[1]=="deliver" and (c.get("target","") in ["exit","park","drop","steady"] or c.get("at_tail",false)):
            # Same old hand, same old button, different outcome.
            var then="ride" if c.target=="park" else "exit" if c.target=="exit" else "hand"
            glyph(then,812.,34.,27.,MUTED,NIGHT)
            glyph("arrow",850.,34.,19.,PAPER,NIGHT)
    var d=c.get("d",Vector2.ZERO)
    var moved=d.length_squared()>.001
    var ink_off=Color("748394")
    var x=994.
    var y=34.
    ring(x,y,18.,ink_off,1.6)
    for i in 8:
        var v=Vector2.RIGHT.rotated(i*PI*.25)
        var p=Vector2(x,y)+v*18.
        dot(p.x,p.y,1.65,ink_off)
    if moved:glyph("arrow",x,y,32.,MINT,INK,d.angle())
    else:dot(x,y,3.7,ink_off)
    if c.has("aim"):
        var cue=Vector2(x,y)+c.aim.normalized()*20.
        dot(cue.x,cue.y,3.8,GOLD)
    var ks=["SHIFT","E","F","SPACE"]
    var state=[c.get("run",false),c.get("hold",false) or c.get("use",false),c.get("toss",false),c.get("ram",false)]
    var glow=[0.,0.,0.,0.]
    if not g.paused_film:
        for ago in range(1,17):
            var j=pos-ago
            if j<0 or j>=reel.size():continue
            var previous=reel[j]
            var amount=1.-ago*.057
            if previous.get("use",false) or previous.get("hold",false):glow[1]=maxf(glow[1],amount)
            if previous.get("toss",false):glow[2]=maxf(glow[2],amount)
            if previous.get("ram",false):glow[3]=maxf(glow[3],amount)
    var u=x+38.
    for i in 4:
        var name=ks[i]
        var w=key_width(name,27.)
        var center=u+w*.5
        var hue=MINT if i<2 else GOLD if i==2 else Color("ff9475")
        var col=hue if state[i] else ink_off.lerp(hue,glow[i])
        if g.pad_mode and name!="SHIFT" and not state[i]:
            ring(center,y,12.,col,1.6)
            txt(key_name(name),center,y,17.,col,heavy,CENTER)
        else:key(name,center,y+float(state[i]),col,27.,state[i])
        if state[i] or glow[i]>.01:
            var bar=w*(1. if state[i] else glow[i])
            line(center-bar*.5,y+20.,center+bar*.5,y+20.,col,2.8)
        u+=w+12.

func _film_ticks(s,origin,span,full):
    var duration=maxi(1,s.tick)
    var end=-10.
    for e in s.events:
        if e.tag not in RECORDED_MARKS:continue
        if not full and e.id!=s.actors.size()-1 and e.tag!="handoff":continue
        var at=origin+clampf(span*(e.t+1)/duration,4.,span-4.)
        if at<end+3.:continue
        var c=RED if e.tag in TROUBLE else MINT if e.tag in ["pass","exit"] else GOLD if e.tag in ["throw","bell","power"] else MUTED
        rect(at-1.,800.,2.6,13.,c)
        end=at

func _movie():
    var f=g.frame
    var n=g.level
    var duration=maxf(1.,g.sim.tick)
    var elapsed=clampf(g.playback,0.,duration)
    var guide=not g.guide.is_empty()
    var reels=g.guide.size() if guide else 1
    var current=g.guide_index if guide else 0
    var tint=GOLD if guide else MINT
    var heading="特别加映" if guide and g.bonus_show else "官方放映" if guide else "片场预告" if g.trailer else ("最佳配合" if g.best_show else "最近一局") if g.archive else "现场回放"
    rect(0.,0.,1600.,68.,Color("070e1af7"))
    rect(0.,807.,1600.,94.,Color("070e1afc"))
    glyph("reel",50.,34.,32.,tint,NIGHT,0. if g.paused_film else -elapsed*.045)
    txt(heading,83.,33.,23.,tint)
    if guide:
        line(201.,21.,201.,47.,ink(MUTED,.46),1.35)
        txt("%02d  /  %02d"%[current+1,reels],222.,34.,22.,PAPER,mono)
        mask(current,369.,34.,35.)
    var no=Book.number(n)
    var case_label="%02d    %s"%[no,Sim.TITLE[n]]
    fit(case_label,637.,33.,436.,24.,PAPER,serif,CENTER)
    if not guide:
        line(201.,21.,201.,47.,ink(MUTED,.46),1.35)
        txt("%02d"%g.sim.actors.size(),229.,34.,22.,PAPER,mono)
        for i in mini(6,g.sim.actors.size()):
            mask(i,277.+i*22.,34.,30.)
    _film_keys(elapsed)
    txt("%05.2f   /   %05.2f"%( [elapsed/60.,duration/60.] ),1554.,34.,23.,MUTED,mono,RIGHT)
    var segment=1600./reels
    var mark=segment*(current+elapsed/duration)
    var on_rail=_button(0.,790.,1600.,31.,"@film",false)
    rect(0.,804.,1600.,5.,Color("5a657b"))
    rect(0.,804.,mark,5.,tint)
    if guide:
        for i in reels:_film_ticks(g.guide[i].state,i*segment,segment,false)
    else:_film_ticks(g.sim,0.,1600.,true)
    for i in range(1,reels):rect(i*segment-3.,801.,6.,11.,NIGHT)
    dot(clampf(mark,7.,1593.),806.,8. if on_rail or g.seeking else 5.,PAPER)
    if on_rail or g.seeking:
        var relative=clampf(mouse.x/segment,0.,float(reels))
        var k=mini(reels-1,floori(relative))
        var strip=g.guide[k].state if guide else g.sim
        var total=strip.tick
        var cue="%02d   "%(k+1) if guide else ""
        var cursor=(relative-k)*total
        if cursor>0. and cursor<total:cursor=g._film_point(strip,cursor,segment,not guide)
        var label=cue+"%05.2f s"%(cursor/60.)
        var px=clampf(mouse.x,101.,1498.)
        cut(px-93.,739.,186.,47.,NIGHT,6.)
        txt(label,px,762.,22.,PAPER,mono,CENTER)
    _film_action(43.,170.,"freeze","play" if g.paused_film else "freeze","播放" if g.paused_film else "暂停","SPACE","A",g.paused_film)
    _film_action(233.,200.,"view","camera" if g.overview else "full","跟拍" if g.overview else "全景","V","X")
    _film_action(447.,153.,"movie","retry","重播","R","Y")
    if guide:
        if current>0:_film_action(704.,173.,"prev_take","","上一轮","LEFT","LB")
        if current+1<reels:_film_action(894.,174.,"next_take","","下一轮","RIGHT","RB")
    else:
        _film_action(704.,185.,"back_event","","上一幕","LEFT","LB")
        _film_action(898.,185.,"next_event","","下一幕","RIGHT","RB")
    _film_action(1168.,166.,"speed","",g.FILM_SPEEDS[g.speed_slot],"Q","RS",g.speed_slot!=0)
    if g._at_credits() and not on_rail and not g.seeking:
        _film_stub(g.guide.back().result)
    var back="返回" if guide or g.trailer else "结案"
    _small(1403.,822.,158.,62.,back,"print","","ESC",PAPER,"B")



# Final receipt only appears in the screening room. It never counts for
# records. The lock-up leaves the van and its last pair of hands uncovered.
func _film_stub(r):
    var left=1031.
    var top=607.
    var active=_button(left+273.,top+89.,224.,64.,"perform",false)
    var alternate=_button(left+15.,top+89.,242.,64.,"alternate",false)
    var inked=SEAL if active else INK
    push(left,top,-.014)
    ticket(6.,8.,501.,158.,ink(NIGHT,.64),0.,11.)
    ticket(0.,0.,501.,158.,PAPER,0.,11.)
    grain(5.,5.,488.,146.,.12)
    dash(18.,79.,483.,79.,ink(BROWN,.59),1.8,6.)
    push(68.,41.,-.078)
    cut(-49.,-22.,98.,44.,SEAL,5.)
    txt("得手",0.,.0,29.,PAPER,title,CENTER)
    pop()
    glyph("ride",158.,41.,36.,INK,PAPER)
    txt("%d / %d"%( [r.escaped,r.count] ),189.,42.,25.,INK,mono)
    _marks(302.,41.,r.stars,40.,16.4,SEAL,BROWN)
    if r.special:glint(428.,32.,10.,SEAL)
    mask(r.winner,458.,43.,50.)
    var color=SEAL if alternate else INK
    key("DOWN",61.,119.,color,26.,false,"↓")
    glyph("reel",118.,119.,28.,color,PAPER)
    fit("看正片" if g.bonus_show else "看加映",148.,118.,102.,25.,color)
    if alternate:line(142.,140.,239.,138.,color,2.4)
    cut(270.,92.,213.,52.,inked,6.)
    key("ENTER",326.,118.,PAPER,25.,false,"START")
    txt("我来演",381.,117.,26.,PAPER,title)
    pop()
