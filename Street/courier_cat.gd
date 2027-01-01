extends RefCounted
## The concierge keeps one level serving tray even as its hips turn.
## All limb phases are taken from distance along the sill. Looking,
## leaning into a sprint and digging the claws in are separate poses.
const Clay=preload("res://cast_mesh.gd")
const Run=preload("res://courier.gd")
const INK=Color("211731")
const FUR=Color("f58b25")
const ORANGE=Color("ffac36")
const BAND=Color("ad4324")
const CHEEK=Color("ffc563")
const WHEAT=Color("ffdca2")
const WHITE=Color("fff3d2")
const CORAL=Color("ec805b")
const NOSE=Color("86362f")
const GOLD=Color("ffb63d")
const LIGHT=Color("fff2a1")
const BRONZE=Color("b46827")
const VEST=Color("136568")
const JADE=Color("269991")
const EDGE=Color("103749")
const PURPLE=Color("552151")
const MILK=Color("fff9e9d8")
const CORK=Color("e0a063")
const GLINT=Color("fffeb5c0")
const IRIS=Color("238468")
var view
var body
var root
var thigh=[]
var fore=[]
var paws=[]
var claws=[]
var ears=[]
var eyes=[]
var lids=[]
var pupils=[]
var head
var jaw
var bell
var tail=[]
var silk
var tray
var harness
var dust=[]
var shock=[]
var scarf=[]
var latches=[]
var cap
var blot
var contact

func build(k):
    view=k.view
    root=view.props.tabby
    root.get_node("Model").visible=false
    contact=k._node(k)
    view.cast._shadow(contact,Vector2(1.93,.936))
    blot=k._node(k)
    view.cast._shadow(blot,Vector2(.976,.789))
    body=k._node(root)
    var m=Clay.new()
    m.oval(Vector3(0.,.442,-.249),Vector3(.344,.323,.48),FUR,Vector3(.104,0.,0.),.861,18)
    m.oval(Vector3(.0,.453,.215),Vector3(.319,.294,.49),CHEEK,Vector3(-.107,.0,.0),.813,16)
    for side in [-1.,1.]:
        for j in 3:
            var p=Vector3(side*.297,.521-.045*j,-.328-.088*j)
            m.oval(p,Vector3(.051,.142,.077),BAND,Vector3(-.41,.35*side,-.276*side),.892,9)
    # Short teal waistcoat, folded lapels and a brass service bell.
    m.oval(Vector3(.0,.493,.293),Vector3(.348,.331,.361),VEST,Vector3(-.169,.0,.0),.80,16)
    m.oval(Vector3(.0,.454,.537),Vector3(.235,.264,.189),WHITE,Vector3(-.231,.0,.0),.86,14)
    m.loop(Vector3(.0,.637,.384),.278,.055,BRONZE,Vector3(-.104,0.,0.),20)
    m.loop(Vector3(.0,.653,.384),.281,.044,GOLD,Vector3(-.104,0.,0.),20)
    for side in [-1.,1.]:
        var p=Vector3(.224*side,.532,.525)
        m.oval(p,Vector3(.114,.149,.088),JADE,Vector3(-.26,side*.708,-side*.468),.681,10)
        m.oval(p+Vector3(-.052*side,-.107,.063),Vector3(.127,.065,.067),GOLD,Vector3(.13,-side*.374,side*.21),.87,9)
        m.oval(p+Vector3(.073*side,-.071,.046),Vector3.ONE*.038,LIGHT,Vector3.ZERO,.93,7)
    k._batch(body,m)
    var chime=Clay.new()
    chime.rod(Vector3.ZERO,Vector3(0.,-.087,.016),.022,INK)
    chime.loft(Vector3(.0,-.128,.013),[[-.079,.092,.091],[-.047,.074,.075],[.031,.061,.063],[.063,.025,.025]],GOLD,Vector3.ZERO,1.,12)
    chime.loop(Vector3(.0,-.187,.013),.083,.019,LIGHT)
    chime.oval(Vector3(.0,-.206,.008),Vector3.ONE*.035,BRONZE)
    bell=k._batch(body,chime)
    bell.position=Vector3(0.,.593,.728)
    _legs(k)
    _tail(k)
    _face(k)
    _saddle(k)
    _skid(k)

func _legs(k):
    for j in 4:
        var s=-1. if j%2==0 else 1.
        var back=j<2
        var thigh_m=Clay.new()
        thigh_m.oval(Vector3(.0,-.09,-.024 if back else .0),Vector3(.147,.201,.184 if back else .147),FUR,Vector3(-.16,.0,.0),.794,12)
        thigh_m.oval(Vector3(.083*s,-.053,-.062),Vector3(.077,.046,.127),BAND,Vector3(.33,.0,.029),.758,9)
        thigh_m.oval(Vector3(.061*s,-.138,-.027),Vector3(.083,.042,.124),BAND,Vector3(.27,.0,.087),.738,9)
        thigh.append(k._batch(root,thigh_m))
        var calf=Clay.new()
        calf.rod(Vector3.ZERO,Vector3(.0,-.168,.0),.102,CHEEK,.083,12)
        calf.loop(Vector3(.0,-.115,.0),.083,.028,WHITE,Vector3.ZERO,12)
        fore.append(k._batch(root,calf))
        var paw=Clay.new()
        paw.oval(Vector3(.0,.074,.019),Vector3(.126,.078,.151),WHITE,Vector3.ZERO,.72,12)
        for i in 3:
            paw.oval(Vector3(.064*(i-1),.038,.136-.018*abs(i-1)),Vector3(.053,.053,.068),MILK,Vector3.ZERO,.788,8)
        paws.append(k._batch(root,paw))
        var points=Clay.new()
        for i in 3:
            var q=Vector3(.064*(i-1),.041,.127-.018*abs(i-1))
            points.rod(q,q+Vector3(.0,-.03,.148),.023,INK,.004,6)
        claws.append(k._batch(root,points))

func _tail(k):
    var radius=.112
    for j in 9:
        var m=Clay.new()
        var width=radius-(.009 if j>5 else .002)
        var color=WHITE if j>=7 else BAND if j%2 else ORANGE
        m.rod(Vector3.ZERO,Vector3.UP*.161,radius,color,width,10)
        m.oval(Vector3.UP*.157,Vector3(width,width,.998*width),color,Vector3.ZERO,.947,9)
        radius=width
        tail.append(k._batch(root,m))

func _face(k):
    head=k._node(body)
    var m=Clay.new()
    m.oval(Vector3.ZERO,Vector3(.431,.382,.363),ORANGE,Vector3.ZERO,.802,22)
    m.oval(Vector3(.0,-.063,.204),Vector3(.388,.283,.238),CHEEK,Vector3.ZERO,.743,18)
    for j in 3:
        var x=(j-1)*.101
        m.oval(Vector3(x,.311,.172),Vector3(.038,.062,.159),BAND,Vector3(.521,.0,x*.861),.716,10)
    for j in 2:
        var side=j*2.-1.
        for h in 2:
            m.oval(Vector3(.378*side,-.066-.071*h,.115),Vector3(.055,.043,.126),BAND,Vector3(.26,.26*side,.09),.93,9)
        m.oval(Vector3(.104*side,-.116,.406),Vector3(.146,.114,.096),WHITE,Vector3(.061,side*.324,.0),.91,14)
        for n in 3:
            var q=Vector3(side*(.142+.039*(n%2)),-.092-.046*n,.491-.012*(n%2))
            m.oval(q,Vector3.ONE*.012,BRONZE,Vector3.ZERO,1.,6)
            var tip=q+Vector3(side*(.316-.025*n),.049-.049*n,-.041)
            m.rod(q+Vector3(.047*side,.0,.0),tip,.008,WHITE,.004,5)
        var ear=Clay.new()
        ear.loft(Vector3.ZERO,[[.0,.166,.108],[.126,.161,.106],[.337,.026,.022]],BAND,Vector3.ZERO,.896,12)
        ear.loft(Vector3(.0,.018,.021),[[.0,.167,.105],[.064,.16,.104],[.3,.017,.019]],ORANGE,Vector3.ZERO,.902,12)
        ear.loft(Vector3(.0,.074,.103),[[.0,.104,.032],[.08,.079,.024],[.219,.015,.011]],CORAL,Vector3.ZERO,.904,10)
        ear.oval(Vector3(.0,.107,.117),Vector3(.05,.065,.029),WHEAT,Vector3.ZERO,.879,7)
        var node=k._batch(head,ear)
        node.position=Vector3(side*.255,.194,-.08)
        ears.append(node)
        var socket=k._node(head,Vector3(side*.194,.042,.377))
        socket.rotation.y=side*.457
        eyes.append(socket)
        var pupil=Clay.new()
        pupil.oval(Vector3.ZERO,Vector3(.131,.142,.049),INK,Vector3.ZERO,.788,14)
        pupil.oval(Vector3(.0,-.007,.022),Vector3(.114,.125,.042),WHITE,Vector3.ZERO,.79,14)
        k._batch(socket,pupil)
        var iris=Clay.new()
        iris.oval(Vector3.ZERO,Vector3(.082,.103,.033),IRIS,Vector3.ZERO,.78,11)
        iris.oval(Vector3(.0,.009,.013),Vector3(.063,.089,.03),INK,Vector3.ZERO,.791,10)
        iris.oval(Vector3(-.026,.044,.042),Vector3(.024,.027,.013),MILK,Vector3.ZERO,.91,7)
        iris.oval(Vector3(.031,-.019,.041),Vector3(.012,.013,.012),MILK,Vector3.ZERO,.93,6)
        pupils.append(k._batch(socket,iris))
        var arch=Clay.new()
        arch.cord([Vector3(-.105,.0,.0),Vector3(.0,.031,.032),Vector3(.109,.0,.0)],.023,INK)
        var blink=k._batch(head,arch)
        blink.position=Vector3(side*.189,.031,.405)
        blink.rotation.y=side*.436
        lids.append(blink)
        m.oval(Vector3(.184*side,.199,.334),Vector3(.102,.023,.037),BAND,Vector3(.0,.18*side,.13*side),.809,8)
    m.oval(Vector3(.0,-.065,.493),Vector3(.061,.042,.031),NOSE,Vector3.ZERO,.741,10)
    m.rod(Vector3(.0,-.077,.49),Vector3(.0,-.156,.481),.012,NOSE)
    k._batch(head,m)
    var mouth=Clay.new()
    mouth.oval(Vector3(.0,.0,.0),Vector3(.113,.046,.064),INK,Vector3.ZERO,.783,11)
    mouth.oval(Vector3(.0,-.027,.043),Vector3(.076,.047,.052),CORAL,Vector3.ZERO,.898,9)
    jaw=k._batch(head,mouth)
    # A jaunty pillbox hat, the same enamel as the hotel's key tags.
    var hat=Clay.new()
    hat.loft(Vector3.ZERO,[[.0,.205,.175],[.12,.20,.173],[.139,.171,.151]],EDGE,Vector3.ZERO,.898,18)
    hat.loft(Vector3.ZERO,[[.028,.209,.179],[.09,.205,.177]],JADE,Vector3.ZERO,.884,18)
    hat.loop(Vector3.UP*.118,.179,.019,GOLD,Vector3.ZERO,18)
    hat.oval(Vector3(.0,.144,.0),Vector3(.128,.023,.109),VEST,Vector3.ZERO,.93,14)
    hat.oval(Vector3(.0,.081,.174),Vector3(.061,.062,.028),LIGHT,Vector3.ZERO,.922,9)
    hat.oval(Vector3(.0,.082,.195),Vector3(.035,.034,.012),BRONZE,Vector3.ZERO,.92,8)
    cap=k._batch(head,hat)

func _saddle(k):
    var rig=Clay.new()
    for side in [-1.,1.]:
        var p=Vector3(.28*side,.524,.0)
        rig.cord([p+Vector3(.0,-.13,-.266),p+Vector3(.0,.303,-.222),p+Vector3(.0,.312,.227),p+Vector3(.0,-.13,.282)],.044,GOLD)
        rig.rod(p+Vector3(.0,.258,-.189),p+Vector3(.0,.438,-.336),.042,EDGE)
        rig.rod(p+Vector3(.0,.258,.191),p+Vector3(.0,.438,.335),.042,EDGE)
    rig.loft(Vector3(.0,.676,.0),[[.0,.432,.382],[.121,.438,.38],[.134,.39,.356]],VEST,Vector3.ZERO,.46,12)
    rig.rod(Vector3.UP*.793,Vector3.UP*.964,.327,BRONZE,-1.,20)
    rig.loop(Vector3.UP*.869,.323,.034,GOLD,Vector3.ZERO,20)
    harness=k._batch(body,rig)
    tray=k._node(k)
    var m=Clay.new()
    m.loft(Vector3.ZERO,[[-.155,.859,.405],[-.118,1.096,.502],[-.06,1.141,.541],[-.028,1.118,.527]],EDGE,Vector3.ZERO,.334,28)
    m.loft(Vector3.ZERO,[[-.128,1.062,.481],[-.082,1.137,.541]],BRONZE,Vector3.ZERO,.334,28)
    m.loft(Vector3.ZERO,[[-.084,1.146,.549],[-.039,1.133,.542]],GOLD,Vector3.ZERO,.334,28)
    m.loft(Vector3.ZERO,[[-.028,1.107,.499],[.0,1.064,.469]],CORK,Vector3.ZERO,.344,28)
    m.loft(Vector3.ZERO,[[.001,.983,.416],[.016,.963,.399]],VEST,Vector3.ZERO,.391,28)
    for j in 18:
        var x=(j-8.5)*.097
        for side in [-1.,1.]:
            m.rod(Vector3(x,.022,.341*side),Vector3(x+.061,.023,.341*side),.011,WHEAT)
    for side in [-1.,1.]:
        var bar=Vector3(.0,.0,.492*side)
        m.rod(bar-Vector3.RIGHT*.988,bar+Vector3.RIGHT*.988,.042,BRONZE)
        m.rod(bar-Vector3.RIGHT*.952+Vector3.UP*.019,bar+Vector3.RIGHT*.952+Vector3.UP*.019,.028,LIGHT)
        var end=Vector3(side*1.092,.029,.0)
        m.rod(end+Vector3.BACK*.359,end-Vector3.BACK*.359,.079,BRONZE,-1.,12)
        for edge in [-1.,1.]:
            var marker=end+Vector3(.0,.0,edge*.341)
            m.oval(marker,Vector3(.084,.086,.099),GOLD,Vector3.ZERO,.887,10)
            m.oval(marker+Vector3(.0,.063,.0),Vector3(.042,.036,.046),LIGHT,Vector3.ZERO,.872,8)
        m.rod(end+Vector3.BACK*.27,end-Vector3.BACK*.27,.085,JADE,-1.,12)
    for j in 5:
        var q=Vector3((j-2)*.387,.025,.0)
        m.oval(q,Vector3(.102,.013,.048),JADE,Vector3(0.,.53,.0),.812,8)
    silk=k._batch(tray,m)
    # A pair of spring-hinged handles. The load pops the two paw-shaped
    # tabs upright. Their silhouettes stay visible behind the magpie.
    for side in [-1.,1.]:
        var plate=Clay.new()
        var pivot=Vector3(side*1.093,.04,.0)
        plate.rod(Vector3(0.,.012,.0),Vector3(0.,.294,.0),.063,GOLD,.058,10)
        var hub=Vector3(.0,.279,.0)
        plate.oval(hub,Vector3(.206,.209,.052),BRONZE,Vector3.ZERO,.73,16)
        plate.oval(hub+Vector3(.0,.019,.054),Vector3(.18,.188,.035),LIGHT,Vector3.ZERO,.78,16)
        plate.oval(hub+Vector3(.0,.025,.08),Vector3(.163,.16,.026),JADE,Vector3.ZERO,.79,14)
        plate.oval(hub+Vector3(.0,-.009,.106),Vector3(.079,.056,.013),LIGHT,Vector3.ZERO,.77,12)
        for j in [-1.,.0,1.]:
            plate.oval(hub+Vector3(j*.071,.100-absf(j)*.027,.104),Vector3(.031,.038,.014),LIGHT,Vector3(0.,0.,-j*.32),.86,9)
        var latch=k._batch(tray,plate)
        latch.position=pivot
        latches.append(latch)
    for i in [-1.,1.]:
        var tassel=Clay.new()
        var o=Vector3(.0,-.069,.0)
        tassel.rod(Vector3.ZERO,o,.022,LIGHT)
        tassel.oval(o,Vector3.ONE*.055,GOLD,Vector3.ZERO,.84,8)
        tassel.loft(o,[[-.212,.067,.064],[-.119,.063,.061],[-.061,.031,.031]],PURPLE,Vector3.ZERO,.851,10)
        tassel.loop(o-Vector3.UP*.095,.048,.016,GOLD)
        var n=k._batch(tray,tassel)
        n.position=Vector3(i*.927,-.045,.453)
        scarf.append(n)

func _skid(k):
    var fluff=Clay.new()
    fluff.oval(Vector3.ZERO,Vector3(.087,.066,.045),WHITE,Vector3(.09,.204,.0),.74,7)
    for j in 13:dust.append(k._batch(k,fluff))
    var flash=Clay.new()
    flash.oval(Vector3.ZERO,Vector3(.027,.157,.031),GLINT,Vector3(.726,.0,.0),.757,7)
    for j in 5:shock.append(k._batch(k,flash))

func _walk(f,pace,t):
    var st=f.show
    var skid=sin(PI*clampf((f.tick-st.stop)/18.,0.,1.))
    var crouch=sin(PI*clampf((f.tick-st.windup)/22.,0.,1.))
    var tap=sin(PI*clampf((f.tick-st.treat_bounce)/24.,0.,1.)) if st.treat_bounce>=0 else 0.
    var phase=st.travel*5.13
    for j in 4:
        var side=j%2*2.-1.
        var forward=-1. if j<2 else 1.
        var u=phase+PI*(j%2)+(.0 if j<2 else PI*.83)
        var swing=maxf(0.,-sin(u))*pace
        var hx=.22*side
        var hz=.389*forward-.051
        var foot=Vector3(hx,.009+.166*swing,hz+.237*cos(u)*pace+.027)
        foot.z+=skid*(.226 if j>=2 else -.164)+.066*crouch*forward
        if j==3:foot+=Vector3(.068,.143,.28)*tap
        var hip=Vector3(hx,.424+.034*cos(u*2.)*pace-.056*skid-.084*crouch,hz)
        var elbow=hip.lerp(foot,.57)+Vector3(.032*side,.018,.112*forward)
        _limb(thigh[j],hip,elbow,.237)
        _limb(fore[j],elbow,foot+Vector3.UP*.061,.169)
        paws[j].position=foot
        paws[j].rotation=Vector3(-.244*swing,side*.127,.0)
        claws[j].position=foot
        claws[j].scale=Vector3.ONE*maxf(.008,skid)
    body.position=Vector3(.0,.029*pace*absf(cos(phase))-.057*skid-.069*crouch,.053*pace-.038*skid)
    body.rotation=Vector3(.038*pace+.119*skid+.053*crouch,.019*sin(phase),.057*sin(phase)*pace)
    bell.rotation.x=.173*sin(phase*1.333)*pace+.164*sin(t*8.3)+.754*skid

func _limb(n,a,b,length):
    var axis=(b-a).normalized()
    n.position=a
    n.quaternion=Quaternion(Vector3.DOWN,axis)
    n.scale=Vector3(1.,maxf(.34,a.distance_to(b)/length),1.)

func _tail_pose(st,pace,t):
    var p=Vector3(.0,.489,-.57)
    for j in tail.size():
        var u=float(j)/8.
        var angle=-.088+u*u*(2.49-1.56*pace)+.226*sin(t*5.36-.64*j)
        var d=Vector3(.294*sin(t*5.148-.37*j)+.124*st.stalk,sin(angle),-cos(angle)).normalized()
        tail[j].position=p
        tail[j].quaternion=Quaternion(Vector3.UP,d)
        p+=d*.152

func _expression(f,t):
    var st=f.show
    var pace=st.stride
    var tick=f.tick
    var hop=sin(PI*clampf((tick-st.saddle)/14.,.0,1.))
    var startled=sin(PI*clampf((tick-st.drink)/24.,.0,1.))
    if st.treat_bounce>=0:
        startled=maxf(startled,.91*sin(PI*clampf((tick-st.treat_bounce)/17.,0.,1.)))
    var blink=sin(PI*clampf((tick-st.stop)/21.,.0,1.))
    if st.treat_off>=0:
        blink=maxf(blink,.83*sin(PI*clampf((tick-st.treat_off)/14.,0.,1.)))
    var target=st.aim-f.items.tabby.p
    var gaze=atan2(target.x,.231+absf(target.y)*.37)
    var neck=clampf(wrapf(gaze-st.facing,-PI,PI),-.774,.774)
    head.position=Vector3(.0,.749-.046*pace+.089*startled-.079*blink,.934+.102*pace+.076*st.stalk)
    head.rotation=Vector3(-.345+.034*sin(6.*t)+.157*pace-.296*startled+.167*blink,neck*.784-.132*st.facing,-.134*hop+.115*blink+.016*sin(3.08*t))
    for i in 2:
        var side=i*2.-1.
        ears[i].rotation=Vector3(-.084-.238*pace+.148*blink,.102*side+.087*sin(4.8*t+i),side*(-.396+.053*startled-.211*hop-.062*sin(8.127*t+i)))
        var closed=posmod(tick+32,179)<5 or blink>.636 or hop>.912
        eyes[i].visible=not closed
        lids[i].visible=closed
        pupils[i].position=Vector3(.029*neck-.011*side,.012-.042*st.stalk,.060)
        pupils[i].scale=Vector3(1.+.189*startled-.123*pace,1.+.059*st.stalk,1.)
    cap.position=Vector3(.0,.346+.039*hop,-.064)
    cap.rotation=Vector3(.071+blink*.156,.045*tanh(sin(t)),.145+.141*hop-.072*pace)
    jaw.position=Vector3(.0,-.166-.053*pace-.069*startled,.426)
    jaw.scale=Vector3(1.,.41+pace*.762+startled*.882,1.)

func refresh(f,t):
    var st=f.show
    var tick=f.tick
    var c=f.items.tabby
    view.cast.shadow(root,false)
    root.rotation.y=st.facing
    var pace=st.stride
    _walk(f,pace,t)
    _tail_pose(st,pace,t)
    _expression(f,t)
    var ram=maxf(0.,float(tick-st.saddle))
    var kick=maxf(0.,float(tick-st.stop))
    var impact=sin(.496*ram)*exp(-.173*ram)
    var skid=sin(.462*kick)*exp(-.104*kick)
    tray.position=view.pos(c.p,Run.TRAY+.016*sin(st.travel*9.72)*pace-.081*impact)
    tray.rotation=Vector3(.011*cos(t*3.45),.017*sin(st.travel*5.1)*pace,.092*skid+.059*impact)
    for j in 2:
        var side=2.*j-1.
        var lifted=smoothstep(.0,6.,ram) if st.seat else .0
        var latch=latches[j]
        latch.visible=st.seat
        latch.rotation=Vector3(-.674,.0,side*lerpf(1.53,-.161,lifted)+.276*impact)
        latch.scale=Vector3.ONE*(1.+.197*impact)
    for i in 2:scarf[i].rotation.z=-c.vel.x*.113+.147*sin(t*9.+i*2.)+.649*skid
    contact.position=view.pos(c.p,Run.TOP)
    contact.scale=Vector3(1.+pace*.106,1.,1.)
    blot.position=view.pos(c.p+Vector2(sin(st.facing),cos(st.facing))*.886,Run.TOP)
    for j in dust.size():
        var u=(tick-st.stop-j%4)/23.
        var n=dust[j]
        n.visible=u>=0. and u<1.
        if not n.visible:continue
        var p=st.skid.lerp(st.skid_from,.574+.61*sin(j*1.921))+Vector2(.274*sin(2.235*j),.217*cos(j*2.184))*(1.+u)
        n.position=view.pos(p,Run.TOP+.084+(.289+.204*(j%3))*sin(PI*u))
        n.scale=Vector3.ONE*(1.-u*u)
        n.rotation=Vector3(u*4.524,j*.31,.673*j)
    for j in shock.size():
        var u=(tick-st.saddle)/15.
        var n=shock[j]
        n.visible=u>=0. and u<1.
        if not n.visible:continue
        var angle=PI*(-.456+.23*j)
        var d=Vector3(sin(angle),cos(angle)*.62,-cos(angle)*.79)
        n.position=tray.position+d*(.419+.611*u)+Vector3.UP*.121
        n.scale=Vector3.ONE*(1.-u)
        n.rotation=Vector3(.772,.0,-angle)

