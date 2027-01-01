extends RefCounted
## Connect the first six physical sets to the machinery the player can touch.
## No route ids, player positions or tutorial triggers are used by these props.
const Clay=preload("res://cast_mesh.gd")
const INK=Color("152338")
const STEEL=Color("536982")
const LIGHT=Color("b4d9e3")
const BRASS=Color("b66929")
const SUN=Color("ffbc2e")
const GREEN=Color("39f3b2")
const STRAW=Color("ffe899")
const PAPER=Color("ffeacb")
const RED=Color("fb3f4a")
const ICE=Color("69e5ff")
const CHERRY=Color("b6263b")
var factory
var view
var number:int
var trolley
var jaws=[]
var pushrod
var cuff
var motor
var van_tails=[]
var outriggers=[]
var flags=[]
var lamps=[]
var running=[]
var dial
var indicator
var driver

func build(set_builder,sim):
    factory=set_builder
    view=factory.view
    number=sim.level
    for signum in [-1.,1.]:
        var p=view.pos(sim.VAN+Vector2(-.22,1.12*signum),1.)
        van_tails.append(factory._box(factory,p,Vector3(.143,.33,.19),RED,true))
    if sim.truck:_dock(sim)
    match number:
        1:_shutter()
        2:_packing()
        3:_mirror()
        4:_letters(sim)
        11:
            if sim.vintage:_letters(sim)
        6:_scale(sim.items.loot.p)

func _dock(sim):
    for side in [-1.,1.]:
        var pivot=factory._node(factory,view.pos(sim.VAN+Vector2(-.24,side*.98),.136))
        var rack=Clay.new()
        rack.box(Vector3(.815,0,0),Vector3(1.73,.15,.195),INK,.044)
        rack.box(Vector3(.8,.055,0),Vector3(1.61,.096,.144),STEEL,.019)
        rack.box(Vector3(.835,.105,0),Vector3(1.53,.043,.127),SUN,.008)
        for i in 5:rack.box(Vector3(.274+i*.242,.13,0),Vector3(.096,.017,.157),INK,.006,Vector3(0,.36*side,0))
        rack.rod(Vector3(.043,0,-.153),Vector3(.043,0,.153),.115,BRASS)
        rack.rod(Vector3(1.605,.028,-.128),Vector3(1.605,.028,.128),.114,LIGHT)
        rack.box(Vector3(1.707,.086,side*.081),Vector3(.525,.21,.272),INK,.059,Vector3(0,-side*.345,0))
        factory._batch(pivot,rack)
        var tip=factory._box(pivot,Vector3(1.717,.233,side*.086),Vector3(.393,.106,.206),SUN,true)
        tip.rotation.y=-side*.345
        outriggers.append([pivot,tip,side])
        pivot.visible=false

func _open_dock(f,time):
    var d=f.car.p-view.sim.VAN
    var amount=1.-smoothstep(2.68,4.68,d.length())
    var active=f.car.loaded and f.items.loot.owner==-3 and amount>0. and d.x>-.18
    for rack in outriggers:
        var pivot=rack[0]
        pivot.visible=active
        if not active:continue
        pivot.scale.x=maxf(.008,amount)
        var off=d.y*rack[2]>.92
        var flash=off and sin(time*21.)>-.2
        factory._tint(rack[1],GREEN if f.receiving else (RED if flash else SUN),not off or flash)
        pivot.position.y=.136+.086*abs(sin(time*12.)) if off else .136

func _shutter():
    # Diodes sit in the conduit between the metal plates, not on the floor.
    for j in 4:
        var lamp=factory._box(factory,Vector3.ZERO,Vector3(.22,.075,.081),PAPER,true)
        lamps.append(lamp)
    var bracket=Clay.new()
    bracket.box(Vector3(-10.,1.76,.13),Vector3(.69,.135,.39),INK,.037)
    for i in [-1.,1.]:
        var p=Vector3(-10.+i*.141,1.927,.13)
        bracket.rod(p-Vector3.UP*.112,p-Vector3.UP*.06,.142,STEEL,-1.,12)
        running.append(factory._cyl(factory,p,.117,.156,CHERRY,false,.098))
    factory._batch(factory,bracket)

func _power(f):
    var time=f.tick
    var charged=f.pressed[0]
    var return_current=time-f.show.get("rattle",-120)
    var knocking=return_current>=0 and return_current<=43
    for j in lamps.size():
        var bit=lamps[j]
        bit.visible=charged or knocking
        if not bit.visible:continue
        factory._tint(bit,PAPER if charged else SUN,true)
        var d=fposmod(time*.31-j*.3,14.54) if charged else clampf(14.54-return_current*.37+j*.41,0.,14.54)
        var p=Vector2(7.65,.05-d)
        var moving_z=true
        if d>=1.87:
            p=Vector2(7.65-d+1.87,-1.82)
            moving_z=false
        if d>=14.02:
            moving_z=true
            p=Vector2(-4.5,-1.82-d+14.02)
        bit.position=view.pos(p,.121)
        bit.rotation.y=PI*.5 if moving_z else 0.
    for j in running.size():
        var live=f.alarm>=0 and ((time/8)%2)==j
        factory._tint(running[j],(RED if j==0 else ICE) if live else CHERRY,live)

func _packing():
    # A sprung piston touches the right-hand end of the packing belt.
    var deck=Clay.new()
    deck.box(Vector3(9.31,.078,-4.53),Vector3(1.42,.127,1.61),INK,.051)
    deck.box(Vector3(9.59,.184,-4.53),Vector3(.57,.282,1.47),STEEL,.063)
    for z in [-5.12,-3.94]:
        deck.rod(Vector3(8.29,.253,z),Vector3(9.78,.253,z),.065,LIGHT)
        deck.rod(Vector3(9.29,.234,z),Vector3(9.89,.234,z),.126,BRASS,-1.,12)
        deck.rod(Vector3(9.26,.234,z),Vector3(9.38,.234,z),.132,SUN,-1.,12)
    deck.box(Vector3(8.11,.055,-3.37),Vector3(.344,.081,1.43),INK,.026)
    for i in 6:
        deck.box(Vector3(8.11,.122,-2.85-i*.17),Vector3(.252,.057,.057),SUN,.009)
    # Both jaws pivot on the same axle as the loading spring. Pulling at
    # the fish rattles the linkage all the way back to the yellow fender.
    for side in [-1.,1.]:
        var hinge=factory._node(factory,Vector3(7.607,.119,-4.53+side*.679))
        var claw=Clay.new()
        claw.rod(Vector3(-.238,0,0),Vector3(.238,0,0),.112,INK,-1.,12)
        claw.box(Vector3(0,.16,0),Vector3(.238,.382,.155),BRASS,.041)
        claw.box(Vector3(0,.237,0),Vector3(.19,.201,.174),SUN,.035)
        claw.box(Vector3(0,.436,-side*.13),Vector3(.211,.168,.433),SUN,.043,Vector3(side*.18,0,0))
        claw.box(Vector3(0,.398,-side*.321),Vector3(.215,.16,.133),INK,.036)
        claw.rod(Vector3(-.141,.244,0),Vector3(.141,.244,0),.058,LIGHT)
        factory._batch(hinge,claw)
        jaws.append([hinge,side])
    pushrod=factory._node(factory,Vector3(8.13,.113,-3.43))
    var link=Clay.new()
    link.box(Vector3(0,.022,0),Vector3(.246,.09,1.48),BRASS,.015)
    for j in 5:link.box(Vector3(.0,.064,.119+j*.196-.54),Vector3(.217,.091,.084),SUN,.015)
    factory._batch(pushrod,link)
    var lid=Clay.new()
    lid.box(Vector3(0,.291,0),Vector3(.214,.527,1.634),INK,.033)
    lid.box(Vector3(-.022,.558,0),Vector3(.22,.065,1.622),SUN,.012)
    for j in range(-2,3):
        lid.box(Vector3(0,.612,.289*j),Vector3(.107,.027,.163),INK,.003,Vector3(0,.44,0))
    trolley=factory._batch(factory,lid)
    motor=factory._node(factory,Vector3(9.68,.292,-4.52))
    var wheel=Clay.new()
    wheel.rod(Vector3.ZERO,Vector3.UP*.311,.36,INK,-1.,18)
    wheel.loop(Vector3.UP*.29,.337,.043,SUN)
    for j in 3:
        var phi=j*TAU/3.
        wheel.rod(Vector3.UP*.321,Vector3(.271*cos(phi),.318,.271*sin(phi)),.056,CHERRY)
    wheel.rod(Vector3.UP*.33,Vector3.UP*.43,.103,LIGHT)
    factory._batch(motor,wheel)
    var plate=Clay.new()
    plate.box(Vector3(.0,.278,.0),Vector3(.219,.51,1.25),INK,.06)
    plate.box(Vector3(.093,.291,.0),Vector3(.126,.418,1.132),CHERRY,.059)
    plate.box(Vector3(.0,.556,.0),Vector3(.249,.101,1.151),SUN,.034)
    for i in [-1.,0.,1.]:plate.box(Vector3(0,.61,.327*i),Vector3(.26,.037,.119),INK,.008,Vector3(0,.31,0))
    cuff=factory._batch(factory,plate)
    var spring=factory._node(factory,Vector3(9.38,.291,-4.53))
    var loops=Clay.new()
    for i in 7:
        loops.loop(Vector3(-i*.143-.059,0,0),.207,.033,PAPER,Vector3(0,0,PI*.5),12)
    factory._batch(spring,loops)
    driver=spring
    # Cooling spindles are a natural place to watch the contents whip round.
    for i in 6:
        var z=-5.34+i*.315
        deck.rod(Vector3(-8.73,.137,z),Vector3(-8.12,.137,z),.102,STEEL if i%2 else LIGHT,-1.,10)
    factory._batch(factory,deck)
    lamps.append(factory._box(factory,Vector3(7.88,.1,-3.36),Vector3(.086,.056,1.31),ICE,true))

func _packing_tick(f):
    var stroke=clampf((185-f.devices[0].time)/60.,0.,4.)
    var force=sin(minf(.42,stroke)*PI/.42) if f.devices[0].lit else 0.
    var hand=f.show.has("manual")
    var amount=(.77 if hand else .95)*force*force
    var age=f.tick-f.show.get("tug",-120)
    var knock=1.-smoothstep(.0,32.,age)
    var unlatched=f.conveyor!=0
    var falling=f.conveyor<0
    var release=1. if unlatched else .0
    if falling:release=1.-smoothstep(6.87,7.65,f.items.loot.p.x)
    if f.conveyor==1:release=clampf((7.78-f.items.loot.p.x)*.96,.0,1.)
    for pair in jaws:
        var swing=1.35*release+.205*sin(age*.864)*knock
        pair[0].rotation.x=pair[1]*swing
    var tremor=sin(age*.613)*knock
    trolley.position=Vector3(8.48-amount+.133*tremor,0,-4.53)
    motor.rotation.y=-6.*stroke+.315*tremor
    driver.scale.x=.96+amount-.12*tremor
    cuff.position=Vector3(10.156-(.25 if hand else .087)*force+.08*tremor,.0,-4.53)
    pushrod.position.z=-3.43-.52*force+.16*tremor
    var pulse=age>6 and age<31 and sin((age-6)*.41)>.03
    factory._tint(lamps[0],SUN if pulse else GREEN if f.conveyor>0 else STEEL,pulse or f.conveyor>0)

func _mirror():
    # Two brass paws on the electric mirror and a working pilot LED.
    var trim=Clay.new()
    for side in [-1.,1.]:
        var p=Vector3(.583*side,1.46,-2.41)
        trim.oval(p,Vector3(.087,.087,.063),STRAW)
        for j in 3:
            trim.oval(p+Vector3((j-1)*.09,.106+(.038 if j==1 else 0.),0),Vector3(.043,.058,.043),STRAW)
    factory._batch(factory,trim)
    lamps.append(factory._box(factory,Vector3.ZERO,Vector3(.097,.079,.16),RED,true))
    indicator=view._light(factory,Vector3.ZERO,RED,.05,1.13)

func _letters(sim):
    for b in sim.belts:
        var piece=Clay.new()
        var cream=PAPER if number==4 else STRAW
        piece.box(Vector3.ZERO,Vector3(.56,.043,.366),cream,.013)
        for side in [-1.,1.]:
            piece.rod(Vector3(.258*side,.019,-.178),Vector3(0,.019,.039),.014,BRASS)
        piece.box(Vector3(-.187,.028,.102),Vector3(.082,.018,.073),CHERRY)
        var n=factory._batch(factory,piece)
        flags.append([n,b])

func _scale(pos):
    var base=factory._node(factory,view.pos(pos))
    var bronze=Clay.new()
    bronze.box(Vector3(0,.082,0),Vector3(1.96,.147,1.02),INK,.069)
    bronze.box(Vector3(0,.177,0),Vector3(1.879,.091,.966),BRASS,.038)
    var tray=Clay.new()
    tray.box(Vector3.ZERO,Vector3(1.75,.132,.84),SUN,.041)
    tray.box(Vector3.UP*.077,Vector3(1.64,.054,.786),Color("722248"),.031)
    trolley=factory._batch(base,tray)
    for j in [-1.,1.]:
        for k in 4:
            bronze.loop(Vector3(j*.627,.221+k*.062,0),.115,.028,LIGHT)
    bronze.box(Vector3(0,.217,.487),Vector3(1.09,.372,.191),INK,.075)
    bronze.box(Vector3(0,.348,.523),Vector3(.97,.174,.326),PAPER,.027)
    for j in range(-3,4):
        bronze.box(Vector3(.129*j,.443,.423),Vector3(.03,.029,.116),GREEN if j<=0 else RED)
    factory._batch(base,bronze)
    dial=factory._node(base,Vector3(0,.471,.617))
    factory._box(dial,Vector3(0,0,-.136),Vector3(.037,.052,.329),INK)
    for j in [-1.,1.]:
        lamps.append(factory._box(base,Vector3(j*.733,.321,.461),Vector3(.243,.082,.12),GREEN,true))

func animate(f,time:float,clock:float):
    var o=f.items.loot
    if not outriggers.is_empty():_open_dock(f,time)
    for lamp in van_tails:
        factory._tint(lamp,GREEN if f.receiving else SUN,f.receiving)
    match number:
        1:_power(f)
        2:_packing_tick(f)
        3:
            var pen=f.items.laser
            lamps[0].visible=pen.owner==-1 and not pen.air
            lamps[0].position=view.pos(pen.p,.24)
            var where=f.dot if f.laser_on else pen.p
            indicator.position=view.pos(where,.313)
            indicator.light_energy=.81 if f.laser_on else (.47+.34*sin(clock*5.) if lamps[0].visible else 0.)
        4,11:
            for pair in flags:
                var parcel=pair[0]
                var belt=pair[1]
                var belt_time=minf(f.tick,1112.-f.tick)/60. if number==11 and view.sim.vintage else time
                var u=fposmod((clock if f.tick==0 else belt_time)*.536+.19,1.)
                parcel.position=view.pos(belt.rect.get_center()+belt.d*(u-.5)*((belt.rect.size.x if belt.d.x!=0 else belt.rect.size.y)-.1),.112)
                parcel.rotation.y=u*.28
                parcel.scale=Vector3.ONE*maxf(.007,smoothstep(0.,.115,u)*(1.-smoothstep(.89,1.,u)))
        6:
            var full=(f.items.loot.owner==-1 and f.items.loot.src<0) or f.items.copy.owner==-2
            var life=f.tick-f.alarm if f.alarm>=0 else 0
            var relax=clampf(life/9.,0.,1.) if not full else 0.
            trolley.position.y=.277+.193*relax
            dial.rotation.y=.721-relax*1.65+.16*sin(13.*time)*relax
            for lamp in lamps:
                factory._tint(lamp,GREEN if full else RED,full or sin(22.*time)>.0)
