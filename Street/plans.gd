extends RefCounted
## Layouts in world metres. The same coordinates build the set and the collisions.
const TITLE = ["","便利店夜班","冰鲜码头","金爪大酒店","航空邮局","双星珠宝","镜厅美术馆","午夜大剧院","货运车场","地下铸币厂","中央银行","钟塔档案馆","时间研究所","猫巷围捕","钢琴谢幕","飞车快递","零点换乘"]
const OBJECT = ["","收银机","冰蓝金枪鱼","百万名猫","绝密包裹","蓝钻","真迹","金唱片","原型发动机","金砖","金库","天文钟","时间机器","百万名猫","三角钢琴","特急邮包","末班车行李"]
const KINDS = ["","till","fish","cat","parcel","diamond","painting","record","engine","ingot","gold","clock","machine","cat","piano","parcel","trunk"]
const VALUE = [0,4280,62000,1000000,98000,375000,1290000,450000,670000,1840000,3200000,5320000,86400000,1550000,2150000,4680000,12250000]
const TIME = [0,14,10,15,15,16,14,14,19,14,15,20,16,14,33,17,22]
const PAR = [0,3,2,2,2,3,2,3,2,3,3,3,4,4,5,5,6]
const SPECIAL=["","购物车救援","冰上接杀","专属接送","空邮到手","钻石飞人","瞒天过海","双声部","顺风车","换轨接金","午夜金库","先抛后接","未来的回声","后巷合围","巡演乐团","接住快递","末班车全员到场"]
const SHOT=["","推车堵住岗亭，救同伙上车","同伙推车发鱼，在西端接住","一人引猫，另一人把猫带走","同伙在空中接住包裹","让控锁人接住钻石","同伙遮光，无警报换画","两种声音在同一时刻响起","载着乘客一起运走发动机","购物车变轨，另一个人接金","购物车开路，响铃后安全驶出","天文钟在空中交接两次","断电后由旧同伙制造声响","翻墙驱赶，守住岔路，空手接猫","四名不同的同伙曾托住钢琴","让货物落到行驶的车上","两次搭手、三次空接、飞车装货"]
var s
var goal
func gate(x,y,w,h,kind,label):
    s.gates.append({"rect":Rect2(x,y,w,h),"kind":kind,"label":label,"v":0.0,"live":false})
func device(x,y,kind,label,gate_id=-1,cap=0,aim=Vector2.ZERO):
    s.devices.append({"p":Vector2(x,y),"kind":kind,"label":label,"gate":gate_id,"lit":false,"time":0,"cap":cap,"aim":aim})
func cue(x,y,name,start,end):
    device(x,y,"pulse",name,-1,start)
    var d=s.devices.back()
    d["start"]=start
    d["end"]=end
    d["name"]=name
    d.time=start

func belt(x,y,w,h,d):
    s.belts.append({"rect":Rect2(x,y,w,h),"d":d})
func build(state,n):
    s=state
    s.blocks=[]
    s.fences=[]
    s.belts=[]
    s.gates=[]
    s.devices=[]
    s.dog=n in [1,6,12]
    s.booth=n in [1,12]
    s.truck=n in [8,10,15,16]
    var cart=Vector2(-6.6,3.58)
    var cone=Vector2(5.85,6.18)
    var signpost=Vector2(8.6,3.85)
    match n:
        1:
            s.shelves=[Rect2(-1.9,-0.85,6.6,1.4)]
            s.pads=[Vector2(7.65,0.05)]
            s.blocks=[Rect2(-8.21,-7.8,0.32,10.72),Rect2(10.87,-7.8,0.32,10.72),Rect2(-8.0,-2.75,1.75,0.30),Rect2(-2.75,-2.75,13.75,0.30)]
            goal=Vector2(-4.5,-5.2)
        2:
            # West ice pier. The catch comes flying out of a sealed chute.
            goal=Vector2(7.7,-4.55)
            cart=Vector2(7.7,2.65)
            s.blocks=[Rect2(-12.9,-7.6,25.8,1.75),Rect2(-6.0,-3.18,11.5,4.48),Rect2(9.85,-3.2,3.2,5.6)]
            s.shelves=[Rect2(-11.8,0.6,2.8,1.6),Rect2(-3.3,2.85,5.6,1.0)]
            belt(-8.75,-5.68,17.45,2.23,Vector2.LEFT)
            device(7.7,-2.15,"bumper","撞击发货",-1,185)
            device(-8.4,-4.55,"receiver","接鱼")
        3:
            # The mirror room spans the north mezzanine. Cat alone rides down.
            goal=Vector2(-8.2,-5.15)
            s.blocks=[Rect2(-13,-2.75,17.45,.42),Rect2(7.95,-2.75,5.25,.42),Rect2(-2.1,-.8,4.35,4.35),Rect2(9.35,-2.4,3.6,5.3),Rect2(-13,-2.4,2.55,5.2)]
            s.shelves=[Rect2(4.3,2.24,3.8,1.06),Rect2(-8.45,1.37,2.93,1.1)]
            s._item("laser","laser",Vector2(-3.6,2.0))
            gate(4.45,-2.75,3.5,.42,"lift","客梯")
            device(6.2,-4.1,"spot","镜面感应器",0)
            device(6.2,-.66,"receiver","接猫")
        4:
            goal=Vector2(5.15,-5.15)
            s.blocks=[Rect2(-12.9,-.23,6.9,.46),Rect2(-1.5,-.23,9.15,.46),Rect2(10.9,-.23,2.2,.46),Rect2(-12.9,-7.7,4.5,5.4)]
            s.fences=[Rect2(-6,-.23,4.5,.46)]
            s.shelves=[Rect2(-.2,-5.1,2.1,3.15),Rect2(1.45,2.2,4.15,1.34)]
            belt(7.63,-1.42,3.3,2.84,Vector2.UP)
        5:
            goal=Vector2(4.43,-4.95)
            s.blocks=[Rect2(2.1,-7.9,.5,4.1),Rect2(2.1,-.5,.5,2.2),Rect2(6.65,1.2,6.5,.5),Rect2(-1.8,-3.3,1.95,3.4),Rect2(-9.8,-1.6,4.65,1.15)]
            s.fences=[Rect2(2.6,1.2,4.05,.5)]
            s.shelves=[Rect2(5.15,-4.04,1.56,2.77),Rect2(-5.3,-5.18,3.12,1.35)]
            gate(2.1,-3.8,.5,3.3,"glass","西门")
            device(4.75,3.62,"hold","东锁 · 展柜 E")
            device(-9.35,-4.95,"hold","西锁 · 大门 E",0)
        6:
            goal=Vector2(-8.25,-5.3)
            s.blocks=[Rect2(-12.9,-1.75,4.98,.4),Rect2(-4.18,-1.75,17.2,.4),Rect2(-1.9,.15,3.2,2.9),Rect2(7.2,.4,1.7,3.7)]
            s.shelves=[Rect2(-4.5,-5.3,3.2,1.12),Rect2(2.2,-5.62,4.0,1.55),Rect2(-11.2,1.06,2.08,1.5)]
            s.guard.p=Vector2(5.15,4.22)
            s._item("copy","copy",Vector2(-4.22,1.68))
            s._item("screen","portrait",Vector2(2.75,4.1))
            gate(-7.92,-1.75,3.74,.4,"laser","光幕")
            device(6.4,-1.55,"beam","光幕",0)
        7:
            # Orchestra pit, two timed gongs. Low apron lets an accomplice take a throw.
            goal=Vector2(0,-5.5)
            cart=Vector2(-8.25,2.65)
            cone=Vector2(6.95,3.56)
            s.blocks=[Rect2(-12.9,-7.8,7.95,3.65),Rect2(4.95,-7.8,8.1,3.65),Rect2(-5.38,-4.2,.5,4.4),Rect2(4.88,-4.2,.5,4.4),Rect2(-4.88,-.3,3.28,.5),Rect2(1.6,-.3,3.28,.5)]
            s.shelves=[Rect2(-5.96,2.05,3.6,1.04),Rect2(2.35,2.05,3.6,1.04)]
            gate(-1.6,-.3,3.2,.5,"shutter","帷幕")
            device(-8.25,-2.75,"bumper","低音锣",0,345)
            device(7,-2.65,"bell","高音锣",0,345)
        8:
            # East-west test strip. A lift bridge before the weak brick gate.
            goal=Vector2(9.7,-1.75)
            s.car.p=Vector2(-4.45,-1.75)
            s.car.dir=Vector2.RIGHT
            s.blocks=[Rect2(-1.45,-7.7,2.5,4.02),Rect2(-1.45,.18,2.5,8.5),Rect2(5.45,-7.7,.46,4.02),Rect2(5.45,.18,.46,8.5)]
            s.shelves=[Rect2(-11.7,-2.55,3.1,1.42),Rect2(-7.2,-6.62,4.9,1.05),Rect2(6.95,2.78,4.5,1.5)]
            gate(-1.45,-3.68,2.5,3.86,"glass","吊桥")
            gate(5.45,-3.68,.46,3.86,"brick","撞破")
            device(-10.15,-5.28,"hold","按住 E",0)
        9:
            goal=Vector2(9.35,-4.85)
            cart=Vector2(1.35,3.36)
            s.blocks=[Rect2(-12.9,-7.7,25.8,1.53),Rect2(-6.38,-3.5,5.85,5.6),Rect2(3.4,-3.5,4.04,5.8)]
            s.shelves=[Rect2(-11.52,-.64,2.38,1.41),Rect2(9.05,2.54,2.67,1.12)]
            belt(-9.95,-5.9,20.36,2.13,Vector2.LEFT)
            belt(.25,-4.1,2.2,6.05,Vector2.DOWN)
            device(1.35,-2.28,"bumper","撞击换轨",-1,360)
            device(9.48,-.5,"hold","按住供料")
            device(1.35,2.25,"receiver","接金")
        10:
            # Sealed vault on north-west, two remotely operated barriers to the south.
            goal=Vector2(-4.5,-5.74)
            s.car.p=Vector2(-4.5,2.32)
            cart=Vector2(8.7,2.55)
            cone=Vector2(2.58,5.67)
            s.blocks=[Rect2(-12.9,-7.8,5.95,10.05),Rect2(-2.05,-7.8,.6,10.05),Rect2(-6.96,-3.68,.64,.46),Rect2(-2.68,-3.68,.64,.46),Rect2(5.15,-7.8,.6,10.55),Rect2(10.7,-5.7,2.25,7.95)]
            s.shelves=[Rect2(.32,-5.2,3.32,1.45),Rect2(6.8,-6.5,3.18,1.36)]
            gate(-6.32,-3.68,3.64,.46,"brick","撞破")
            gate(-6.95,-1.85,4.9,.38,"glass","内闸")
            gate(-6.95,.43,4.9,.38,"laser","外闸")
            device(8.7,-2.78,"bumper","撞开内闸",1,420)
            device(2.25,-1.3,"bell","外闸解锁",2,300)
        11:
            # A spiral with two one-way stairs. Two passes to reach the street.
            goal=Vector2(-6.28,-5.25)
            s.blocks=[Rect2(-9.18,-2.42,5.83,.42),Rect2(1.12,-2.42,11.9,.42),Rect2(-12.95,1.8,9.6,.42),Rect2(1.12,1.8,7.95,.42)]
            s.fences=[Rect2(-3.35,-2.42,4.47,.42),Rect2(-3.35,1.8,4.47,.42)]
            s.shelves=[Rect2(3.25,-5.75,6.42,1.55),Rect2(4.68,-1.43,1.65,1.42)]
            belt(9.02,.87,3.75,2.55,Vector2.UP)
            belt(-12.85,-3.34,3.72,2.5,Vector2.UP)
        12:
            goal=Vector2(2.55,-5.35)
            cart=Vector2(8.47,2.59)
            cone=Vector2(5.98,5.23)
            s.blocks=[Rect2(-8.21,-7.8,.32,10.72),Rect2(-8,-2.75,1.75,.36),Rect2(-2.75,-2.75,8.22,.36),Rect2(5.47,-7.8,.5,7.75),Rect2(-1.82,-.8,3.25,3.4),Rect2(10.82,-7.8,2.18,8.42)]
            s.shelves=[Rect2(2.9,.6,2.7,1.35),Rect2(-1.3,-5.93,1.46,1.67)]
            s._item("socket","socket",Vector2(-5.25,-5.38))
            gate(-6.25,-2.75,3.5,.36,"shutter","隔离门")
            device(8.47,-3.86,"pad","压住踏板",0)
            device(3.54,3.57,"hold","按住 E",0)
            device(8.24,.84,"bell","走廊警铃",-1,270)
        13:
            goal=Vector2(0,-4.79)
            cart=Vector2(8.25,3.15)
            s.blocks=[Rect2(-12.85,-7.65,2.85,10.36),Rect2(10.01,-7.65,2.9,10.36),Rect2(-6.6,-2.15,2.4,.4),Rect2(-1.22,-2.15,.92,.4),Rect2(.30,-2.15,6.3,.4),Rect2(-6.6,-1.76,2.24,3.06),Rect2(1.76,-1.76,4.84,3.06)]
            s.fences=[Rect2(-4.2,-2.15,2.98,.4)]
            s.shelves=[Rect2(-6.28,-6.99,4.0,.94),Rect2(2.4,-6.99,3.8,.94)]
        14:
            goal=Vector2(8.8,-5.29)
            s.blocks=[Rect2(-5.6,-3.52,18.5,.68),Rect2(-13,.48,18.4,.72)]
            s.shelves=[Rect2(-11.85,-6.63,2.75,1.82),Rect2(-11.75,-2.18,2.67,1.25),Rect2(9.8,-1.65,2.27,2.22),Rect2(9.86,4.6,2.06,1.9)]
        15:
            goal=Vector2(-9.1,-4.32)
            s.car.p=Vector2(9.12,3.48)
            s.car.dir=Vector2.LEFT
            cart=Vector2(5.97,5.69)
            cone=Vector2(-1.2,5.6)
            s.blocks=[Rect2(-12.9,-1.1,6.96,.42),Rect2(-2.96,-1.1,1.69,.42),Rect2(2.22,-1.1,10.67,.42),Rect2(7,-6.8,5.9,3.6)]
            s.fences=[Rect2(-5.94,-1.1,2.98,.42),Rect2(-1.27,-1.1,3.49,.42)]
            s.shelves=[Rect2(-9.93,-6.9,5.25,1.15),Rect2(1.45,-5.81,3.42,1.39)]
            gate(4.16,-.65,.32,8.95,"glass","发车")
            gate(-6.75,-.68,.34,8.98,"laser","放行")
            device(5.97,.5,"bumper","撞开发车闸",0,320)
            device(-10.22,2.0,"bell","放行铃",1,360)
        16:
            goal=Vector2(9.55,-4.83)
            s.car.p=Vector2(10.05,4.54)
            s.car.dir=Vector2.LEFT
            cone=Vector2(-1.05,6.57)
            s.blocks=[Rect2(-13,1.39,6.94,.42),Rect2(-2.91,1.39,6.78,.42),Rect2(7.34,1.39,5.6,.42),Rect2(-13,-2.66,6.94,.42),Rect2(-2.91,-2.66,2.52,.42),Rect2(2.91,-2.66,10.10,.42)]
            s.fences=[Rect2(-6.06,1.39,3.15,.42),Rect2(3.87,1.39,3.47,.42),Rect2(-6.06,-2.66,3.15,.42),Rect2(-.39,-2.66,3.3,.42),Rect2(3.52,-5.5,.3,2.84)]
            s.shelves=[Rect2(-11.24,-6.35,3.88,1.93),Rect2(-11.28,-1.26,3.6,1.55),Rect2(8.22,-.96,3.34,1.39)]
            gate(-6.67,1.8,.34,6.5,"laser","行李闸")
            device(-10.25,3.03,"bell","敲响发车铃",0,420)
    # Props in the scene keep their own time even in an empty rehearsal.
    match n:
        3:cue(8.69,-4.05,"客梯到站",270,390)
        7:cue(2.64,-2.08,"开演",192,410)
        8:cue(-4.48,-4.14,"回车",460,580)
        10:cue(2.34,-3.52,"交班铃",280,365)
        11:cue(3.04,-.59,"整点",610,729)
        12:cue(7.50,3.33,"值夜铃",285,379)
        15:cue(2.76,-3.5,"发车",468,579)
        16:cue(-1.25,4.51,"发车",781,929)
    s._item("loot",KINDS[n],goal)
    s._item("cart","cart",cart)
    s._item("sign","sign",signpost)
    s._item("cone","cone",cone)
    s.items.cart.hidden=not n in [1,2,7,9,10,12,13,15]
    s.items.sign.hidden=n!=1
    s.items.cone.hidden=not n in [1,7,10,12,15,16]
    s.walls=[Rect2(-13.8,4.93,5.25,2.64)]
    if s.booth:s.walls.append(s.BOOTH)
    s.walls.append_array(s.blocks)
    s.walls.append_array(s.shelves)
    s=null
