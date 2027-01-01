extends RefCounted
## Layouts in world metres. The same coordinates build the set and the collisions.
const TITLE = ["","便利店夜班","冰鲜码头","金爪大酒店","航空邮局","双星珠宝","镜厅美术馆","午夜大剧院","货运车场","地下铸币厂","中央银行","钟塔档案馆","时间研究所","猫巷围捕","钢琴谢幕","飞车快递","零点换乘","北极星冰场","飞人马戏团","天台洗衣房","陶瓷夜窑","弹珠大王","醒狮茶楼","喜鹊典当行","泡沫洗车行","晒被子旅馆","灵缇摄影社","百年好合","白鲸冻港","鲸腹水族馆","水上邮局","龙宫回转寿司","三只小鸭","鹦鹉螺船坞","浪里捞月","雨棚回礼","打碎金猪","吊车在打盹","风筝绕塔","温室的影子","先到的行李","池底灯会","纸飞机返航","三只大帽子","长龙别回头","山羊认坡","长街滚印","奶油花车","月亮落在水上","喜宴上的飞人","一串脚印三班船","慢点，别粘上","别把底片晒了","请把保险柜还回去","猫背急件","钢琴拆船记","一条龙吞了珠子"]
const OBJECT = ["","收银机","冰蓝金枪鱼","百万名猫","绝密包裹","蓝钻","真迹","金唱片","原型发动机","金砖","保险柜","天文钟","时间机器","百万名猫","三角钢琴","特急邮包","末班车行李","冠军金饼","魔术王冠","金鱼风筝","青花瓶","夜明珠","天下第一包","皇帝的金纽扣","银招财猫","白瓷兔","冠军底片","新娘的银盘","千年鱼骨雕","玻璃瓶中船","蓝印邮袋","金海胆","三胞胎","船长的钥匙","月球仪","琉璃弹珠","开市纪念章","小铜鹿","玉蝉","一枝冰花","国王的冠冕","萤火鱿","镀金滑翔机","兔子怀表","百节游龙","铜铃羊","新年木版画","七层喜糕","莲花月灯","银质喜盘","一篮小鸭","金缮梅瓶","首映底片","小小航海家","皇帝的金纽扣","冰海大钢琴","龙宫的夜明珠"]
const KINDS = ["","till","fish","cat","parcel","diamond","painting","record","engine","ingot","gold","clock","machine","cat","piano","parcel","trunk","puck","crown","kite","vase","pearl","bao","goldbutton","luckycat","china_bunny","film","silver_plate","ivory","shipbottle","postbag","urchin","wicker","subkey","moonball","orb","medal","hart","cicada","frostbloom","royal_crown","glow_squid","glider","pocketwatch","dragonroll","kidgoat","woodprint","tallcake","moonlotus","silver_plate","wicker","vase","film","shipbottle","goldbutton","piano","pearl"]
const VALUE = [0,4280,62000,1000000,98000,375000,1290000,450000,670000,1840000,3200000,5320000,86400000,1550000,2150000,4680000,12250000,89000,752000,360000,2470000,508000,168888,128000,328888,567000,197000,360000,1750000,2300000,515000,1880000,888800,3200000,9120000,758800,833333,2450000,960000,814000,5890000,941000,1840000,1277000,2660000,1510000,6886000,3700000,10000000,520000,999000,3840000,1890000,3420000,6400000,8970000,99999999]
const TIME = [0,14,10,15,10,16,14,14,19,11,11,13,16,14,33,17,22,13,13,15,16,18,19,14,16,16,17,16,21,18,20,19,24,21,22,17,18,19,19,22,18,16,16,15,20,14,20,20,23,21,20,22,21,26,18,28,31]
const PAR = [0,3,2,2,2,3,2,2,2,2,2,2,3,3,3,3,6,2,2,2,3,3,3,2,3,3,3,3,4,3,3,3,4,3,4,3,3,4,4,4,4,3,3,3,4,3,4,4,5,4,3,4,4,4,3,5,6]
const SPECIAL= ["","购物车救援","冰上接杀","专属接送","空邮到手","钻石飞人","瞒天过海","抢镜风波","顺风车","趁热打铁","大力出奇迹","偷天换秒","未来的回声","后巷合围","四手联弹","接住快递","末班车全员到场","过人得分","空中飞人","逆风快递","完璧归赵","满贯球局","四平八稳","以小博大","滴水不漏","安稳着陆","四脚腾空","满堂彩","破冰之旅","阿基米德","半路换班","反客为主","一个也不少","隔空取物","乘风破浪","伞尖华尔兹","满地找钱","轻拿轻放","千里姻缘","一路清凉","错拿对了","一池星河","云端咖啡","大变活兔","金龙脱壳","脚不沾地","第一百张","空中裱花","摘星揽月","席间飞人","一印三吃","擦肩而过","星光追影","水落船起","急刹快递","两船并奏","六人一心"]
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
            var postal=preload("res://airmail.gd")
            goal=postal.point(postal.ENTRY)
            s.blocks=[Rect2(-12.9,-.23,6.9,.46),Rect2(-1.5,-.23,9.15,.46),Rect2(10.9,-.23,2.2,.46),Rect2(-12.9,-7.7,4.5,5.4)]
            s.fences=[Rect2(-6,-.23,4.5,.46)]
            s.shelves=[Rect2(-.9,-4.9,3.15,2.13),Rect2(1.45,2.2,4.15,1.34)]
            belt(7.63,-1.42,3.3,2.84,Vector2.UP)
        5:
            s.rule=preload("res://gemini.gd").new()
            goal=s.rule.layout(s)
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
            # A stage curtain rises as the performance starts. Crowds watch the light.
            goal=Vector2(0,-5.5)
            cart=Vector2(-8.25,2.65)
            cone=Vector2(6.95,3.56)
            s.blocks=[Rect2(-12.9,-7.8,7.95,3.65),Rect2(4.95,-7.8,8.1,3.65),Rect2(-5.38,-4.2,.5,4.4),Rect2(4.88,-4.2,.5,4.4),Rect2(-4.88,-.3,3.28,.5),Rect2(1.6,-.3,3.28,.5)]
            s.shelves=[Rect2(-5.96,2.05,3.6,1.04),Rect2(2.35,2.05,3.6,1.04)]
            gate(-1.6,-.3,3.2,.5,"shutter","帷幕")
            device(-8.25,-2.75,"bumper","低音锣",-1,128)
            device(7,-2.65,"bell","高音锣",-1,128)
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
            s.blocks=[Rect2(-12.9,-7.7,25.8,1.53),Rect2(-6.38,-3.5,5.85,5.6),Rect2(3.4,-3.5,4.04,5.8)]
            s.shelves=[Rect2(-11.52,-.64,2.38,1.41),Rect2(9.05,2.54,2.67,1.12)]
            belt(-9.95,-5.9,20.36,2.13,Vector2.LEFT)
        10:
            s.spawn=Vector2(-6.6333333,6.15)
            goal=Vector2(-4.5,-5.74)
            s.car.p=Vector2(-.82,3.87)
            s.car.dir=Vector2.RIGHT
            cart=Vector2(.66,6.32)
            s.blocks=[Rect2(-12.9,-7.8,5.95,10.05),Rect2(-2.05,-7.8,.6,10.05),Rect2(-6.96,-3.68,.64,.46),Rect2(-2.68,-3.68,.64,.46),Rect2(5.15,-7.8,.6,10.55),Rect2(10.7,-5.7,2.25,7.95)]
            s.shelves=[Rect2(.32,-5.2,3.32,1.45),Rect2(6.8,-6.5,3.18,1.36)]
            gate(-6.32,-3.68,3.64,.46,"brick","金库")
        11:
            var clock=preload("res://chronometer.gd")
            s.rule=clock.new()
            goal=clock.FACE
            # The winding passage curls around a single open clock face.
            s.blocks=[Rect2(-1.82,-7.82,.69,6.28),Rect2(-1.82,1.46,5.18,.87),Rect2(6.48,1.46,2.08,.87),Rect2(7.81,-2.41,.75,3.96)]
            s.shelves=[Rect2(2.27,-2.66,5.78,1.21),Rect2(-12.58,-6.83,4.39,1.54),Rect2(-12.58,1.62,2.38,1.45)]
            s.fences=[Rect2(3.36,1.63,3.12,.446)]
            belt(-3.15,-1.56,3.76,3.05,Vector2.LEFT)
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
            s.rule=preload("res://porter.gd").new()
            goal=Vector2(9.55,-4.83)
            s.car.p=Vector2(10.05,4.54)
            s.car.dir=Vector2.LEFT
            cone=Vector2(-1.05,6.57)
            s.blocks=[Rect2(-13,1.39,6.94,.42),Rect2(-2.91,1.39,6.78,.42),Rect2(7.34,1.39,5.6,.42),Rect2(-13,-2.66,6.94,.42),Rect2(-2.91,-2.66,2.52,.42),Rect2(2.91,-2.66,10.10,.42)]
            s.fences=[Rect2(-6.06,1.39,3.15,.42),Rect2(3.87,1.39,3.47,.42),Rect2(-6.06,-2.66,3.15,.42),Rect2(-.39,-2.66,3.3,.42),Rect2(3.52,-5.5,.3,2.84)]
            s.shelves=[Rect2(-11.24,-6.35,3.88,1.93),Rect2(-11.28,-1.26,3.6,1.55),Rect2(8.22,-.96,3.34,1.39)]
            gate(-6.67,1.8,.34,6.5,"laser","行李闸")
            device(-10.25,3.03,"bell","敲响发车铃",0,420)
        17,18,19,20,21,22:
            preload("res://atlas_expo.gd").layout(s,n)
            goal=[Vector2(5.58,-3.43),Vector2(5.75,-4.),Vector2(8.43,-3.56),Vector2(9.84,-2.3),Vector2(.61,-.43),Vector2(9.45,2.59)][n-17]
            if n==17:s.rule=preload("res://rink.gd").new()
            if n==18:s.rule=preload("res://circus.gd").new()
            if n==19:s.rule=preload("res://updraft.gd").new()
            if n==20:s.rule=preload("res://kiln.gd").new()
            if n==21:s.rule=preload("res://pachinko.gd").new()
            if n==22:
                s.spawn=Vector2(-6.31,6.15)
                s.rule=preload("res://swingbridge.gd").new()
        23,24,25,26,27,28:
            preload("res://atlas_river.gd").layout(s,n)
            goal=[Vector2(6.33,-3.71),Vector2(5.63,-3.18),Vector2(4.97,-5.28),Vector2(-6.22,3.71),Vector2(4.85,-.18),Vector2(2.45,-3.36)][n-23]
            if n==28:s.rule=preload("res://floe.gd").new()
            if n==27:s.rule=preload("res://wedding.gd").new()
            if n==26:s.rule=preload("res://shutter.gd").new()
            if n==25:s.rule=preload("res://laundry.gd").new()
            if n==24:s.rule=preload("res://autowash.gd").new()
            if n==23:s.rule=preload("res://magpie.gd").new()
        29,30,31,32,33,34:
            preload("res://atlas_tide.gd").layout(s,n)
            goal=[Vector2(4.36,-1.3),Vector2(6.93,-3.9),Vector2(2.6,-2.7),Vector2(-6.39,3.24),Vector2(6.49,-2.67),Vector2(1.36,-2.9)][n-29]
            if n==29:s.rule=preload("res://tanks.gd").new()
            if n==30:
                s.truck=true
                s.rule=preload("res://mailboat.gd").new()
            if n==31:s.rule=preload("res://platter.gd").new()
            if n==32:s.rule=preload("res://brood.gd").new()
            if n==33:s.rule=preload("res://induction.gd").new()
            if n==34:
                s.truck=true
                s.rule=preload("res://breakers.gd").new()
        35,36,37,38,39,40:
            preload("res://atlas_gale.gd").layout(s,n)
            goal=[Vector2(8.147,-3.699),Vector2(8.109,-2.67),Vector2(.895,-1.09),Vector2(8.22,-1.41),Vector2(8.21,3.72),Vector2(8.06,-4.312)][n-35]
            if n==35:s.rule=preload("res://awning.gd").new()
            if n==36:s.rule=preload("res://auction.gd").new()
            if n==37:s.rule=preload("res://skyhook.gd").new()
            if n==38:s.rule=preload("res://linekite.gd").new()
            if n==39:s.rule=preload("res://nursery.gd").new()
            if n==40:s.rule=preload("res://red_eye.gd").new()
        41,42,43,44,45,46,47,48:
            preload("res://atlas_luna.gd").layout(s,n)
            goal=[Vector2(1.3,-3.32),Vector2(7.15,-3.4),Vector2(.22,-.36),Vector2(7.22,-4.59),Vector2(6.02,-3.52),Vector2(-6.65,-3.11),Vector2(7.66,-1.87),Vector2(4.99,-2.91)][n-41]
            if n==41:s.rule=preload("res://reflections.gd").new()
            if n==42:s.rule=preload("res://thermal.gd").new()
            if n==43:s.rule=preload("res://shells.gd").new()
            if n==44:s.rule=preload("res://procession.gd").new()
            if n==45:s.rule=preload("res://crags.gd").new()
            if n==46:s.rule=preload("res://album.gd").new()
            if n==47:s.rule=preload("res://icing.gd").new()
            if n==48:s.rule=preload("res://moonfall.gd").new()
        49,50,51,52,53,54,55,56:
            preload("res://atlas_reprise.gd").layout(s,n)
            goal=[Vector2(-6.1,1.47),Vector2(1.63,5.85),Vector2(5.6,3.15),Vector2(3.18,1.1),Vector2(6.8,-.54),Vector2(6.02,-4.15),Vector2(10.89,.0),Vector2(11.02,-.98)][n-49]
            if n==49:s.rule=preload("res://banquet.gd").new()
            if n==51:s.rule=preload("res://splice.gd").new()
            if n==52:s.rule=preload("res://redcarpet.gd").new()
            if n==53:s.rule=preload("res://drydock.gd").new()
            if n==50:s.rule=preload("res://mill.gd").new()
            if n==54:s.rule=preload("res://courier.gd").new()
            if n==55:s.rule=preload("res://portage.gd").new()
            if n==56:s.rule=preload("res://pearl.gd").new()
    # Props in the scene keep their own time even in an empty rehearsal.
    match n:
        3:cue(8.69,-4.05,"客梯到站",270,390)
        7:cue(2.64,-2.08,"开演",92,847)
        8:cue(-4.48,-4.14,"回车",460,580)
        12:cue(7.50,3.33,"值夜铃",285,379)
        15:cue(2.76,-3.5,"发车",552,639)
        16:cue(-1.25,4.51,"发车",534,742)
    s._item("loot",KINDS[n],goal)
    s._item("cart","cart",cart)
    s._item("sign","sign",signpost)
    s._item("cone","cone",cone)
    s.items.cart.hidden=not n in [1,2,7,10,12,13,15]
    s.items.sign.hidden=n!=1
    s.items.cone.hidden=not n in [1,7,12,15,16]
    s.walls=[Rect2(-13.8,4.93,5.25,2.64)]
    if s.booth:s.walls.append(s.BOOTH)
    if n==9:s.walls.append_array([Rect2(-11.,-6.,1.12,2.36),Rect2(10.39,-6.,1.12,2.36)])
    if n==10:s.walls.append(Rect2(6.61,-3.67,3.69,2.10))
    s.walls.append_array(s.blocks)
    s.walls.append_array(s.shelves)
    if n==21:
        # The shallow apron is a launch rail at the height of a net.
        s.walls.erase(s.blocks[4])
        s.fences.append(s.blocks[4])
    s=null
