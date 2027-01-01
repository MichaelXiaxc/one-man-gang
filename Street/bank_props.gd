extends RefCounted
## Oil-black steel, striped insulation, turned brass and ivory. An unwinding
## strand leaves the safe, loops around a sheave, then snaps back to the tug.
const Winch=preload("res://winch.gd")
const Clay=preload("res://cast_mesh.gd")
const INK=Color("152238")
const STEEL=Color("495e70")
const PALE=Color("bed2cb")
const OCHRE=Color("a56024")
const GOLD=Color("ffc239")
const HOT=Color("ff4b34")
const MILK=Color("ffe9b3")
const MINT=Color("5affc0")
const RED=Color("aa262c")
const GREEN=Color("0d635d")
var parts
var view
var hub
var lamps=[]
var chain=[]
var tellers=[]
var faces=[]
var wheels
var rim
var shards=[]
var hitch
var roller
var glints=[]
var bills=[]
var brakes=[]
var dust=[]

func build(factory,s):
    parts=factory
    view=factory.view
    for j in 2:
        var skid=parts._box(parts,Vector3.ZERO,Vector3.ONE,Color("502b30"))
        skid.cast_shadow=0
        brakes.append(skid)
    for j in 16:
        var rubber=Clay.new()
        rubber.oval(Vector3.ZERO,Vector3(.129,.086,.122),MILK if j%2 else Color("d3bdae"),Vector3.ZERO,.83,9)
        var mote=parts._batch(parts,rubber)
        mote.cast_shadow=0
        dust.append(mote)
    var foot=Clay.new()
    var axis=view.pos(Winch.POST+Vector2(.31,-.31))
    foot.rod(axis,axis+Vector3.UP*.139,.516,INK,-1.,20)
    foot.loop(axis+Vector3.UP*.114,.427,.042,STEEL)
    for j in 6:
        var v=Vector3(cos(j*PI/3.),0,sin(j*PI/3.))*.433
        foot.rod(axis+v+Vector3.UP*.127,axis+v+Vector3.UP*.162,.046,PALE,-1.,6)
    # Brushed rails and a sprung stop at the edge of the dock.
    for signum in [-1.,1.]:
        var x=-4.5+signum*.618
        foot.box(Vector3(x,.048,-1.798),Vector3(.13,.082,9.94),INK,.012)
        foot.box(Vector3(x,.094,-1.798),Vector3(.09,.03,9.94),PALE)
        for i in 11:
            foot.box(Vector3(x,.035,-6.54+i*.949),Vector3(.364,.065,.135),STEEL,.014)
    foot.box(Vector3(-4.5,.13,7.839),Vector3(3.91,.28,.44),INK,.07)
    for j in 10:
        foot.box(Vector3(-6.223+j*.379,.266,7.839),Vector3(.194,.035,.361),GOLD,.012,Vector3(0,.393,0))
    for signum in [-1.,1.]:
        for i in 5:
            foot.loop(Vector3(-4.5+1.11*signum,.224,7.741-i*.094),.113,.028,STEEL,Vector3(PI*.5,0,0))
    foot.box(Vector3(-4.5,.26,7.382),Vector3(2.84,.36,.16),RED,.049)
    for j in range(-3,4):foot.box(Vector3(-4.5+j*.391,.432,7.374),Vector3(.199,.031,.134),MILK,.012)
    parts._batch(parts,foot)
    var wheel=Clay.new()
    for h in [.211,.51]:
        wheel.rod(Vector3.UP*(h-.059),Vector3.UP*h,.39,OCHRE,-1.,20)
        wheel.rod(Vector3.UP*h,Vector3.UP*(h+.026),.368,GOLD,-1.,20)
    wheel.rod(Vector3.UP*.177,Vector3.UP*.445,.287,STEEL,-1.,20)
    wheel.rod(Vector3.UP*.53,Vector3.UP*.553,.269,GREEN,-1.,20)
    wheel.rod(Vector3.UP*.549,Vector3.UP*.626,.094,MILK,-1.,8)
    for i in 6:
        var v=Vector3(cos(i*PI/3.),0,sin(i*PI/3.))*.298
        wheel.rod(Vector3.UP*.568,Vector3.UP*.566+v,.022,GOLD)
    hub=parts._batch(parts,wheel)
    hub.position=axis
    var hook=Clay.new()
    hook.loop(Vector3(0,.437,.639),.134,.032,OCHRE)
    hook.rod(Vector3(0,.442,.72),Vector3(0,.457,.926),.057,GOLD)
    hook.rod(Vector3(0,.456,.896),Vector3(0,.47,1.03),.071,INK)
    hitch=parts._batch(view.props.loot,hook)
    var chassis=Clay.new()
    chassis.box(Vector3(0,.027,0),Vector3(1.23,.142,1.08),STEEL,.041)
    for side in [-1.,1.]:
        for end in [-1.,1.]:
            if side>0. and end>0.:continue
            var c=Vector3(side*.551,-.051,end*.352)
            chassis.rod(c-Vector3.RIGHT*.079,c+Vector3.RIGHT*.079,.153,INK,-1.,12)
            chassis.rod(c-Vector3.RIGHT*.086,c+Vector3.RIGHT*.086,.088,GOLD,-1.,8)
    wheels=parts._batch(view.props.loot,chassis)
    var axle=Clay.new()
    axle.rod(Vector3.LEFT*.22,Vector3.RIGHT*.17,.058,PALE,-1.,10)
    axle.rod(Vector3.LEFT*.091,Vector3.RIGHT*.092,.197,INK,-1.,14)
    axle.rod(Vector3.LEFT*.101,Vector3.RIGHT*.101,.137,GOLD,-1.,12)
    axle.rod(Vector3.LEFT*.112,Vector3.RIGHT*.112,.067,HOT,-1.,6)
    rim=parts._batch(parts,axle)
    for i in 3:
        var nut=Clay.new()
        nut.rod(Vector3.UP*.03,Vector3.DOWN*.03,.073,GOLD if i!=1 else PALE,-1.,6)
        nut.rod(Vector3.UP*.034,Vector3.DOWN*.034,.034,INK,-1.,8)
        shards.append(parts._batch(parts,nut))
    for j in 54:
        var link=parts._box(parts,Vector3.ZERO,Vector3.ONE,INK)
        var stripe=parts._box(parts,Vector3.ZERO,Vector3.ONE,GOLD)
        chain.append([link,stripe])
    var hook2=Clay.new()
    hook2.box(Vector3(0,.662,-1.198),Vector3(.72,.368,.231),INK,.051)
    for k in 7:hook2.loop(Vector3(-.27+.09*k,.692,-1.277),.176,.032,GOLD if k%3 else OCHRE,Vector3(0.,0.,PI*.5))
    roller=parts._batch(view.car,hook2)
    for k in 2:
        lamps.append(parts._cyl(parts,Vector3(-6.31+3.609*k,1.18,-3.474),.129,.264,RED))
    _clerks()

func _clerks():
    var poles=Clay.new()
    for i in 3:
        var z=-1.94+i*1.744
        for x in [-.672,4.28]:
            var p=Vector3(x,0,z)
            poles.rod(p,p+Vector3.UP*.078,.215,STEEL)
            poles.rod(p,p+Vector3.UP*.821,.065,OCHRE)
            poles.oval(p+Vector3.UP*.856,Vector3.ONE*.127,GOLD)
        for seg in 11:
            var a=float(seg)/11.
            var b=float(seg+1)/11.
            var p=Vector3(-.672+a*4.952,.77-.37*sin(PI*a),z)
            var q=Vector3(-.672+b*4.952,.77-.37*sin(PI*b),z)
            poles.rod(p,q,.046,RED)
    parts._batch(parts,poles)
    var counter=Clay.new()
    counter.box(Vector3(8.433,.49,-2.217),Vector3(3.62,1.,1.23),GREEN,.09)
    counter.box(Vector3(8.433,.984,-2.217),Vector3(3.76,.192,1.32),OCHRE,.04)
    counter.box(Vector3(8.433,1.086,-2.217),Vector3(3.71,.064,1.31),MILK,.02)
    for i in 2:
        var x=7.539+i*1.746
        counter.box(Vector3(x,.593,-1.606),Vector3(1.56,.526,.106),GOLD,.029)
        counter.box(Vector3(x,.59,-1.531),Vector3(1.4,.372,.065),GREEN,.01)
        for k in 3:counter.box(Vector3(x-.324+.318*k,1.164,-2.066),Vector3(.297,.097,.479),PALE if k!=1 else GOLD,.025,Vector3(0.,.135*(1-k),0.))
        var clerk=Clay.new()
        var coat=Color("d49559") if i else Color("69647c")
        clerk.oval(Vector3(0,.428,0),Vector3(.425,.619,.336),GREEN)
        clerk.oval(Vector3(0,.847,0),Vector3(.555,.496,.479),coat)
        for side in [-1.,1.]:
            clerk.oval(Vector3(.421*side,1.136,-.033),Vector3(.182,.187,.124),coat)
            clerk.oval(Vector3(.421*side,1.136,.068),Vector3(.106,.121,.057),Color("ffad91"))
            clerk.oval(Vector3(.191*side,.953,.409),Vector3(.142,.144,.073),MILK)
            clerk.oval(Vector3(.195*side,.961,.469),Vector3(.061,.089,.042),INK)
            clerk.oval(Vector3(.18*side,1.028,.497),Vector3(.021,.026,.019),Color.WHITE)
        clerk.oval(Vector3(0,.762,.453),Vector3(.242,.172,.183),MILK)
        clerk.oval(Vector3(0,.863,.617),Vector3(.105,.069,.051),INK)
        var model=parts._batch(parts,clerk)
        model.position=Vector3(x,.614,-3.18)
        tellers.append(model)
        for side in [-1.,1.]:
            var hand=parts._cyl(parts,Vector3(x+side*.392,1.293,-2.795),.131,.203,MILK,false,.158)
            faces.append(hand)
    parts._batch(parts,counter)
    for j in 18:
        var note=Clay.new()
        note.box(Vector3.ZERO,Vector3(.316,.016,.173),MINT,.006)
        note.box(Vector3(0,.011,0),Vector3(.264,.008,.139),GREEN,.004)
        note.rod(Vector3.UP*.014,Vector3.UP*.023,.056,MILK)
        bills.append(parts._batch(parts,note))

func _curve(a,b,side,y,u):
    return a.lerp(b,u)+side*sin(PI*u)+Vector3.UP*(y*sin(PI*u))

func _skates(f):
    var st=f.show
    var speed=st.get("skidding",.0)
    var start=st.get("tyre_start",Vector2.ZERO)
    var end=st.get("tyre_end",Vector2.ZERO)
    var distance=start.distance_to(end)
    var age=f.tick-st.braked
    for i in 2:
        var n=brakes[i]
        n.visible=distance>.043
        if not n.visible:continue
        var offset=Vector2((i*2-1)*.251,-.033)
        view._line(n,view.pos(start+offset,.041),view.pos(end+offset,.041),.084)
        n.scale.y=.015
    for i in dust.size():
        var p=dust[i]
        var u=(age-2*i)/18.
        p.visible=distance>.03 and u>0. and u<1. and (speed>.03 or age<43)
        if not p.visible:continue
        var q=end.lerp(start,minf(1.,u*.666))
        q.x+=(1. if i%2 else -1.)*(.464+u*.629)
        p.position=view.pos(q,.099+.44*u)
        p.scale=Vector3.ONE*(.991+1.181*sin(PI*u))*(1.-u)
        p.rotation=Vector3(1.7*u,i*.472,.723*u)
    if speed>.0 and st.snag>=0 and f.items.loot.owner==st.snag:
        var actor=view.burglars[st.snag]
        var power=smoothstep(.0,5.,speed)
        actor.trunk.rotation.x+=.328*power
        actor.pivot.position.y-=.147*power
        actor.mask.rotation.x-=.143*power
        for j in 2:
            actor.legs[j].rotation.z+=(.352 if j else -.352)*power
            actor.arms[j].rotation.x-=.217*power
    if st.get("buckle",-100)>0 and f.items.loot.owner!=-3:
        var clock=f.tick-st.buckle
        view.props.loot.rotation.z+=.147+.19*sin(clock*.48)*exp(-.104*clock)
        view.props.loot.position.y=maxf(.13,view.props.loot.position.y-.057)

func refresh(f,t):
    _skates(f)
    var st=f.show
    var span=st.strain
    var fly=f.tick-st.release if st.release>=0 else -1
    var unload=smoothstep(-.01,16.,fly)
    var money=f.items.loot
    var slack=.85 if span<=0. and not f.broken else .027
    var swing=sin(f.tick*.69)*span*.11+(.112 if f.broken else .0)*sin(f.tick*.42)
    var anchor=view.pos(Winch.POST,.43)
    var w1=view.props.loot.position+Vector3(0,.459,.91)
    var w2=view.car.position+view.car.basis*Vector3(0.,.691,-1.311)
    hub.rotation.y=st.draw*2.17+unload*7.
    hitch.visible=fly<4
    wheels.visible=not st.carted and money.owner!=-3
    # The outer roller separates from its stub at the actual point of
    # impact. Everything here is calculated from film time, including seeks.
    var broken=st.get("buckle",-100)>0 and f.tick>=st.buckle
    rim.visible=broken or wheels.visible
    for piece in shards:piece.visible=broken
    if broken:
        var age=clampf((f.tick-st.buckle)/60.,0.,1.64)
        var contact=st.get("buckle_from",Vector2(-4.5,Winch.LIMIT))
        var path=1.-pow(1.-age/1.64,2.)
        var hop=absf(sin(age*PI/.615))*maxf(0.,1.78-age*1.83)
        var topple=smoothstep(.88,1.54,age)
        rim.position=view.pos(contact+Vector2(.55+3.75*path,.18-1.81*path),.225+hop-.104*topple)
        rim.rotation=Vector3(17.*path,.86+1.14*path,.074+1.49*topple)
        for i in shards.size():
            var v=minf(1.,age/(.61+i*.188))
            var fling=Vector2(.91+i*.37,-1.82+i*.874)
            var bounce_y=absf(sin(v*TAU))*(1.37+i*.24)*(1.-v)
            shards[i].position=view.pos(contact+Vector2(.48,0.)+fling*(1.-(1.-v)*(1.-v)),.052+bounce_y)
            shards[i].rotation=Vector3(v*PI*3.,v*6.,0.)
    elif rim.visible:
        rim.transform=view.props.loot.transform.translated_local(Vector3(.551,-.032,.352))
    roller.visible=not f.car.loaded
    var count=0
    var phase=fposmod(-st.draw,.385)
    if fly<16:
        var retract=smoothstep(.09,.49,unload)
        var point=w1.lerp(anchor,retract)
        if unload>.49:
            point=anchor.lerp(w2,smoothstep(.49,1.,unload))
        var nodes=[point,anchor,w2] if unload<=.49 else [point,w2]
        for j in nodes.size()-1:
            var a=nodes[j]
            var b=nodes[j+1]
            var len_m=a.distance_to(b)
            if len_m<.03:continue
            var v=Vector3(-1.,0.,0.) if j==0 and nodes.size()==3 else Vector3(0.,0.,1.)
            var lift=.218 if fly>=0 else -.29*slack
            var side=v*(slack*.51+swing)
            var start=0.
            var dx=.385/(len_m+.001)
            var prev=a
            while start<1. and count<chain.size():
                var end=minf(1.,start+dx*(1. if start>0. else maxf(phase/.385,.20)))
                var next=_curve(a,b,side,lift,end)
                var pair=chain[count]
                for k in 2:pair[k].visible=true
                view._line(pair[0],prev,next,.141)
                view._line(pair[1],prev.lerp(next,.06),prev.lerp(next,.742),.153)
                parts._tint(pair[1],GOLD.lerp(HOT,span) if fly<0 else MILK,span>.22 or fly>=0)
                prev=next
                count+=1
                start=end
            phase=fposmod(phase-len_m,.385)
    for j in range(count,chain.size()):
        chain[j][0].visible=false
        chain[j][1].visible=false
    for j in lamps.size():
        var flash=f.broken and (f.tick/9+j)%2==0
        parts._tint(lamps[j],HOT if flash else RED,flash)
    var age=f.tick-f.alarm if f.alarm>=0 else -100.
    for i in tellers.size():
        var k=age-i*5.
        var flinch=smoothstep(0.,6.,k)-smoothstep(9.,18.,k)
        var peek=smoothstep(102.,135.,k)
        var duck=smoothstep(9.,19.,k)
        var clerk=tellers[i]
        clerk.position.y=.602+.29*flinch-.832*duck+.54*peek+.03*sin(t*4.2+i*1.36)
        clerk.rotation.x=.22+.045*cos(t*3.+i)-.5*flinch
        clerk.rotation.y=lerp_angle(-.12+.128*sin(t*1.83+i*3.),-.78,smoothstep(0.,9.,k))
        for j in 2:
            var hand=faces[2*i+j]
            hand.position.y=clerk.position.y+.637+.06*cos(t*9.+i+j)+.64*flinch
    for i in bills.size():
        var note=bills[i]
        var u=(age-i*.38)*.016
        note.visible=u>=0. and u<2.4
        if not note.visible:continue
        var h=1.+(5.+fmod(i*2.242,3.5))*u-7.6*u*u
        var v=Vector2.from_angle(i*2.399)*(.646+fmod(1.739*i,3.552))
        note.position=view.pos(Vector2(-4.5,-3.43)+v*minf(1.,u*.924),maxf(.057,h))
        note.rotation=Vector3(.624*sin(u*16.+i),u*2.752+i,1.04*cos(u*17.37+i)) if h>.057 else Vector3(0,i,0)
        note.scale=Vector3.ONE*(1.-smoothstep(1.8,2.45,u))
