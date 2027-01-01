extends RefCounted
## The second star is tied to the incident that actually happened on this
## set. Receipts only appear after the van has left.
const DUTIES={
    6:"未触发警报",7:"未被抓拍",8:"零额外损失",9:"无人烫倒",10:"零额外损失",
    14:"钢琴未倾倒",17:"接力或三次反弹",18:"无人摔倒",20:"原瓶无损",21:"机台破万",22:"点心未落地",
    23:"未被夺回",24:"无人被撞倒",25:"瓷兔无损",26:"四脚腾空",27:"银盘未沾汤",28:"鱼骨雕未落水",29:"出水后未落水",30:"邮袋未进水",31:"海胆未落水",32:"一秒内全入篮",33:"钥匙未碰壁",34:"船头未撞球",35:"弹珠完好",36:"一只成交",37:"一弹之内",38:"玉蝉未落地",39:"冰花未化尽",40:"皇冠未漏接",41:"纸灯未进水",42:"纸翼无损",43:"没有再扣住",44:"游龙未绷停",45:"羊蹄踩稳",46:"没压过白版",47:"奶油未落地",48:"莲灯未翻",49:"银盘未沾汤",51:"一道金缝",52:"底片未过曝",53:"瓶身未碰壁",50:"小鸭无一扑空",54:"金扣未被夺回",55:"琴脚没打滑",56:"珍珠没有坠落"
}

# Collective feats are scored independently of the secret green seal.
# Keep their names on the receipt. Never preview an unplayed solution.
const TEAM={
    1:"同伙掩护",2:"分头发货与接鱼",3:"引猫与接猫分工",4:"空中接件",5:"蓝钻接力",6:"分头遮光与换画",
    7:"替身抢镜",8:"同乘货车",9:"多人传金",10:"拖车与接柜分工",11:"停摆时接力",12:"断电后接应",
    13:"驱赶与接猫分工",14:"同伙扶琴",15:"换手投件",16:"同伙托举与接力",17:"异手接球",18:"双人跷板",19:"一路护风",20:"两人传瓶",21:"分头击球与接珠",22:"并肩上桥",
    23:"引鸟与投币分工",24:"双枪合洗",25:"双人抖被",26:"抛球与快门分工",27:"双人转盘",28:"破冰与推车分工",
    29:"异手空接瓶中船",30:"两人换舵",31:"抛瓜与接盘分工",32:"双人领鸭乘筏",33:"钢盘与磁铁接力",34:"三人造浪",35:"拉棚与放珠分工",36:"撞车与挥槌分工",37:"拉绳与推垫分工",38:"三人合绕双塔",39:"双伞交班",40:"接皮箱又接皇冠",41:"掌灯与捞鱿分工",42:"蒸汽助飞",43:"两人撬出怀表",44:"龙头龙尾合舞",45:"引羊与接羊分工",46:"双人合印",47:"裱花与掌车分工",48:"合力接月",49:"席卡、捧花与餐巾分工",51:"一枪助两人",52:"引犬、掌镜与追光分工",53:"升水、掌浪与出船分工",50:"两人引鸭与推车",54:"引鸟、投币与逗猫",55:"水手、琴师和帮手",56:"合力传珠"
}

static func third(s,escaped,special):
    var st=s.show
    if s.level not in TEAM:return escaped==s.actors.size()
    if s.actors.size()<2:return false
    match s.level:
        1:return st.get("covered",false) or s.events.any(func(e):return e.tag=="save" and e.id>=0 and e.id!=s.winner)
        2:return s.assist
        3:return s.handler>=0 and s.handler!=s.winner
        4:return s.relay
        5:return st.get("exchange",false)
        6:return st.get("shade",false) and s.swap_done
        7:return st.foil>=0
        8:return s.actors.any(func(a):return a.ride and a.id!=s.car.driver)
        9:return st.touched.size()>=2
        10:return s.assist or (st.puller>=0 and st.snag>=0 and st.snag!=st.puller)
        11:return not st.rescuers.is_empty()
        12:return s.late_source>=0 and s.events.any(func(e):return e.tag=="power" and e.id!=s.late_source)
        13:return st.cat_chase>=0 and st.cat_chase!=s.winner
        14:return st.held_ticks>=42 and not st.help_ids.is_empty()
        15:
            var driver=st.get("catch_driver",-1)
            return s.passes>=2 or (st.catch_tick>=0 and s.items.loot.src>=0 and (s.items.loot.src!=s.winner or driver>=0 and driver!=s.items.loot.src))
        16:
            var relay=st.get("tip_count",0)>0 and st.catch_tick>=st.tipped and st.coupler>=0 and st.coupler!=s.winner and st.loader>=0 and st.loader!=st.coupler
            var driver=st.get("catch_driver",-1)
            var received=st.catch_tick>=0 and driver>=0 and s.items.loot.src>=0 and driver!=s.items.loot.src
            return st.vaults>=1 and (s.passes>=1 or relay or received)
        17:return st.save>=0
        18:return st.jumper>=0 and st.spring>=0 and st.jumper!=st.spring and st.across and not st.load
        19:return st.escort>=25
        20:return s.events.any(func(e):return e.tag=="pass" and _relay(s,e))
        21:return st.knocker>=0 and st.catcher>=0 and st.knocker!=st.catcher
        22:return st.low>=18
        23:return st.flight>=0 and st.lure>=0 and st.flight!=st.lure
        24:return st.masters.size()>=2
        25:return st.sprung and st.help.size()>=2
        26:return st.fetch>=0 and st.charge>=0 and st.charge!=st.fetch
        27:return st.cut and st.nudge>=0 and st.starter>=0 and st.starter!=st.nudge
        28:return st.untied>=0 and st.cart>=0 and st.untied!=st.cart
        29:return st.pilot>=0 and st.catcher>=0 and st.pilot!=st.catcher
        30:return st.changes>0
        31:return st.heavy.size()>0 and st.captured>=0 and st.heavy.any(func(id):return id>=0 and id!=st.captured)
        32:return st.guides.size()>=2 and st.paddled>1.4
        33:return st.poles.size()>=2 and st.towed>1.8
        34:return st.sources.size()>=3
        35:return st.driver>=0 and st.starter>=0 and st.driver!=st.starter and st.cheek>0
        36:return st.block>=0 and st.hit_cart and st.striker>=0 and st.striker!=st.block
        37:return st.porter>=0 and st.thrower>=0 and st.porter!=st.thrower
        38:return st.threeway>=9 and st.joint>.827
        39:return st.clouds.size()>=2 and st.parasols.size()>=2
        40:return st.got>=0 and st.score>=0 and st.got!=st.score and st.got==st.delivery
        41:return st.ink>=0 and ((st.reel>=0 and st.fed>.46 and (st.guide!=st.reel or st.reel!=st.ink)) or (st.paddle>=0 and st.paddle!=st.ink and st.shore>.627))
        42:return st.tea>=0 and st.fly>=0 and st.tea!=st.fly and st.climb>.105
        43:return st.rich>=0 and st.released_by>=0 and st.rich!=st.released_by
        44:return st.troupe.size()>=2 and (st.duet>.668 or st.porters.size()>0)
        45:return st.guide_id>=0 and (st.driver_id>=0 and st.guide_id!=st.driver_id and st.seated or st.carrier_id>=0 and st.carrier_id!=st.guide_id)
        46:return st.together>10 and st.artist>=0 and st.caster>=0 and st.artist!=st.caster
        47:
            # Safe and slow is just as much teamwork as a flying transfer.
            # Park the base first, then let a second hand finish the cake.
            var driver=s.car.driver
            var parked=driver>=0 and driver!=st.server and st.get("drivers",{}).get(driver,.0)>.832
            return st.server>=0 and (parked or st.paired>.832 or st.catch_id>=0 and st.catch_id!=st.server and st.baker>=0)
        48:return st.airlift and st.skiff_id>=0 and st.skiff_id!=st.launch_id or preload("res://moonfall.gd").crew(st) or st.net and not st.tenders.has(-1) and st.tenders[0]!=st.tenders[1]
        49:return st.pusher>=0 and st.flinger>=0 and st.cushion>=0 and st.pusher!=st.flinger and st.cushion not in [st.pusher,st.flinger]
        51:return s.rule.teamed(st)
        52:return s.rule.complete(s)
        53:
            if st.surged>=0:return st.started>=0 and st.last>=0 and st.started!=st.last and (st.driver>=0 and st.driver!=st.started or st.crew.size()>=2)
            return st.shipper>=0 and st.started>=0 and st.started!=st.shipper and (st.hooked>=0 and st.hooked not in [st.shipper,st.started] or st.people.size()>=3)
        50:return st.team
        54:return st.team
        55:return s.rule.team(s)
        56:return s.rule.team(s)
    return special

static func _relay(s,e):
    for tag in s.events:
        if tag.t>e.t:break
        if tag.tag=="throw" and tag.id!=e.id and tag.text=="loot" and e.t-tag.t<=32:return true
    return false

static func quality(s):
    var st=s.show
    if s.level not in DUTIES or s.level in [8,10]:return s.damage<=(89000 if s.level in [8,10] else 0)
    match s.level:
        6:return s.alarm<0
        7:return st.misses==0
        9:return st.burnt==0
        14:return not s.events.any(func(e):return e.tag=="crash" or e.text=="琴脚打滑")
        17:return st.save>=0 or st.banks>=3
        18:return not s.events.any(func(e):return e.tag=="crash")
        20:return st.crashes==0
        21:return st.score>=10000
        34:return st.kicked==0
        35:return st.shards==0
        33:return st.chips==0
        32:return st.filled==3 and st.packed-st.earliest<=60
        31:return st.pool==0
        30:return not st.swamped
        29:return not st.spilled
        28:return st.flood<0
        27:return st.spoiled==0
        25:return st.count==0
        26:return st.over>=1.086
        24:return st.slips==0 and s.crashes==0
        23:return st.rob==0 and st.miss==0
        22:return not s.events.any(func(e):return e.tag=="drop" and e.text=="loot")
        36:return st.sink==0 and s.damage<=35
        37:return st.hit<=1
        38:return st.dip<0 and st.caught_at>=0
        39:return st.ruin==0
        40:return st.miss==0
        41:return st.misses==0 and st.soaked==0
        42:return st.dents==0
        43:return st.caught_under==0
        44:return st.jam<52
        45:return st.misses==0
        46:return st.dry_count==0
        47:return st.splats==0
        48:return st.dents==0
        49:return st.soup==0
        51:return st.crashes<=1
        52:return st.waste==0
        53:return st.banks==0
        50:return st.misses==0
        54:return st.rob==0
        55:return st.lost==0 and s.damage==0
        56:return st.lost==0
    return true

static func number(s,id):
    if id<0:return "—"
    return "%02d 号  %s"%[id+1,s.MASKS[id%6]]

static func facts(s):
    var st=s.show
    var air=["徒手空接","%d 次"%s.passes]
    var dents=["被本人撞倒","%d 次"%s.crashes]
    match s.level:
        1:return [["岗亭出口","封死" if s.guard.blocked else "畅通"],["获救记录","%d 次"%s.saves]]
        2:return [["冷库发货人",number(s,s.freight)],["接鱼人",number(s,s.winner)]]
        3:return [["逗猫人",number(s,s.handler)],["猫的去向","已上车"]]
        5:return [["展柜相撞","%.1f 米/秒"%st.get("impact",0.)],["空中接钻","%d 次"%s.passes]]
        6:return [["画框","已调包" if s.swap_done else "空置"],["警铃","响过" if s.alarm>=0 else "无声"]]
        7:return [["底片上留下的脸","%d 张"%st.misses],["追光灯下","%.2f 秒"%(st.exposed/60.)]]
        8:return [["货车乘员","%d 人"%s.actors.filter(func(a):return a.ride).size()],["登记司机",number(s,s.car.driver)]]
        9:return [["手套烫穿","%d 次"%st.burnt],["冷却方式","水淬" if st.wet else "风冷"]]
        10:
            var wall=["金库外墙","$89,000" if s.broken else "$0"]
            var other=s.damage-(89000 if s.broken else 0)-(3300 if st.chipped else 0)
            if other>0:
                var cause="购物车碰撞" if other%210==0 else "街面损失"
                var value="$%d"%other if other<1000 else "$%d,%03d"%[floori(other/1000.),other%1000]
                if st.chipped:
                    cause="车轴 / "+cause
                    value="$3,300 / "+value
                return [wall,[cause,value]]
            var row=["车轴损失","$3,300" if st.chipped else "$0"]
            if not st.chipped and st.snag>=0:row=["截停保险柜",number(s,st.snag)]
            if not st.chipped and st.puller>=0 and st.snag>=0 and st.puller!=st.snag:
                row=["牵引 / 截停","%02d %s / %02d %s"%[st.puller+1,s.MASKS[st.puller%6],st.snag+1,s.MASKS[st.snag%6]]]
            return [wall,row]
        11:return [["从同伙手里接钟","%d 次"%st.snatched],["摘下悬钟","%d 次"%st.air_pick]]
        12:return [["断电时刻","%.2f 秒"%(s.power_at/60.)],["断电后声源",number(s,s.late_source)]]
        13:return [["追猫人",number(s,st.cat_chase)],["翻墙","%d 次"%(st.vaults+st.get("dropovers",0))]]
        14:return [["合力托琴","%.2f 秒"%(st.held_ticks/60.)],["合力转弯","%d 次"%st.bends]]
        16:
            if not st.get("passengers",[]).is_empty():return [["乘行李车","%d 人次"%st.passengers.size()],air]
            if st.get("tip_count",0)>0 and st.catch_tick>=0:return [["轨车接驳","%.1f 米"%st.crosshaul],["飞车接货","%.2f 秒"%(st.catch_tick/60.)]]
            if st.catch_tick>=0 and not s.passes:
                var driver=st.get("catch_driver",-1)
                return [["投件人",number(s,s.items.loot.src)],["接件司机",number(s,driver)] if driver>=0 else ["空车接件","%.2f 秒"%(st.catch_tick/60.)]]
            return [["翻墙","%d 次"%(st.vaults+st.get("dropovers",0))],air]
        15:
            if st.catch_tick>=0:
                var who=["投件人",number(s,s.items.loot.src)]
                if st.get("catch_driver",-1)>=0 and st.catch_driver!=s.winner:who=["中途换驾","成功"]
                elif s.passes>0:who=air
                return [["行驶中接件" if st.rolling else "车斗接件","%.2f 秒"%(st.catch_tick/60.)],who]
            return [["翻墙","%d 次"%(st.vaults+st.get("dropovers",0))],air]
        4:return [["翻墙","%d 次"%(st.vaults+st.get("dropovers",0))],air]
        17:return [["击球","%d 次"%st.strikes],["反弹","%d 次"%st.banks]]
        18:return [["空中飞人",number(s,st.jumper)],["起跳助力","秤砣" if st.load else number(s,st.spring)]]
        19:
            var wind=["被单挡风","%.2f 秒"%(st.escort/60.)] if st.escort else ["借顺风","%.2f 秒"%(st.surf/60.)]
            return [wind,["脱手飞行","%.1f 米"%st.flown] if st.flown>.06 else ["风筝","全程在手"]]
        20:return [["瓷器破损","%d 次"%st.crashes],["事后修复","金缮" if st.mended>=0 else "无"]]
        21:return [["机台得分","%05d"%st.score],["最高连击","× %d"%st.highest]]
        22:return [["最大倾角","%.1f°"%rad_to_deg(st.slant)],["两人同桥","%.2f 秒"%(st.low/60.)]]
        23:return [["换嘴","%d 次"%st.swaps],["挥手赶鸟","%d 次"%st.brave] if st.brave else ["镜光吸引",number(s,st.lure)]]
        24:return [["滑行里程","%.1f 米"%st.drift],["最后一撞","购物车" if st.carted else "防撞墙"]]
        25:return [["瓷兔破损","%d 只"%st.count],["接住瓷兔","枕头" if st.cushion else "被单" if st.cradled else number(s,st.caught)]]
        26:return [["冠军腾空","%.2f 米"%st.over],["摄影方式","横向追拍" if st.moving else "正面特写"]]
        27:return [["碰倒席卡","%d 张"%st.cards],["擦去汤汁","已擦净" if st.washed>=0 else "无"] if st.spoiled else ["转向后空接" if st.cut else "银盘空接",number(s,st.recipient) if st.recipient>=0 else "无"]]
        28:return [["冰排漂移","%.1f 米"%st.path],["撞击速度","%.1f 米/秒"%st.force]]
        29:return [["水面上升","%.2f 米"%(st.high+.881)],["从哪儿出水",["西堰","南堰","小池"][st.mouth] if st.mouth>=0 else "—"]]
        30:return [["掌舵交班","%d 次"%st.changes],["空船漂流","%.1f 米"%st.float_dist] if st.float_dist>1. else ["末班船长",number(s,st.captain)]]
        31:return [["最高转速","%.1f 转/分"%(st.fast*60./TAU)],["海胆离桌","甩出" if st.away else "端走"]]
        34:return [["船浪 · 桶浪","%d · %d 次"%( [st.craft,st.shot])],["球速峰值","%.1f 米/秒"%st.crest]]
        33:return [["钥匙滑行","%.1f 米"%st.route],["钢盘吸引","%.1f 米"%st.towed]]
        32:return [["小鸭乘筏","%.1f 米"%st.paddled],["引路人","%d 人"%st.guides.size()]]
        35:return [["滚过雨棚","%.1f 米"%st.travel],["伞面反弹","%d 次"%st.pops]]
        36:return [["存钱罐破损","%d 只"%(st.sink+1)],["落槌人",number(s,st.striker)]]
        37:return [["最大摆角","%.0f°"%rad_to_deg(st.max_swing)],["推垫路程","%.1f 米"%st.haul]]
        38:return [["绕过烟囱","%d 根"%st.wound.size()],["地面用线","%.1f 米"%st.best]]
        39:return [["伞荫随行","%.2f 秒"%(st.held/60.)],["最薄冰层","%d%%"%roundi(maxf(0.,st.valley)*100.)]]
        40:return [["棕色行李箱",number(s,st.got)],["冠冕出箱",number(s,st.score)]]
        41:return [["灯船滑行","%.1f 米"%st.sail],["萤火鱿追船","%.1f 米"%st.fed]] if st.sail>.1 else [["萤火鱿追灯","%.1f 米"%st.shore],["纸灯落水","%d 次"%st.soaked]]
        42:return [["热流抬升","%.2f 米"%st.climb],["推来茶车",number(s,st.tea)] if st.climb>.0 else ["擦旗改向","%d 次"%st.turns]]
        43:return [["换帽","%d 次"%st.shifts],["解围","双帽对撞" if st.duel else "帽檐跷起"]]
        44:return [["托龙过鼓","%d 次"%st.unhook] if st.unhook else ["首尾合舞","%.1f 米"%st.duet],["龙身绷紧","%.2f 秒"%(st.jam/60.)]]
        45:return [["落蹄","%d 跳"%st.hops],["搭车","%.1f 米"%st.riding]]
        46:return [["合印","%.1f 米"%(st.together*.23754)],["漏印返工","%d 次"%st.dry_count]]
        47:return [["甩出顶层","%d 次"%st.launches],["合层车速","%.1f 米/秒"%st.glaze]] if st.launches else [["裱花师",number(s,st.server)],["花车司机",number(s,s.car.driver)]]
        48:return [["放飞月灯",number(s,st.launch_id)],["船尾空接",number(s,st.skiff_id)]] if st.airlift else [["乘船浪","%d 道"%st.hull],["越坎","%d 次"%st.ramp]]
        49:return [["腾空","%d 回"%st.somersault],["临空接盘","%d 人"%st.midair.size()]]
        51:return [["逆流","%.1f 米"%st.held],["借流","%.1f 米"%st.pushed]]
        52:return [["追光同框","%.2f 秒"%(st.coverage/60.)],["遮光","%.2f 秒"%((st.shade+st.covered)/60.)]]
        53:return [["越过浅脊","%.2f 秒"%(maxi(0,st.crossed)/60.)],["叉臂运船","%.1f 米"%st.tow] if st.surged<0 else ["越过南堰","%.2f 秒"%(st.surged/60.)]]
        50:return [["登盘的小鸭","%d 只"%st.boarded],["一枚脚印喂饱","%d 只"%st.shared]]
        54:
            if st.pop>0 and st.riding<.17:return [["银币弹起","%.2f 秒"%(st.pop/60.)],["空中换物","%d 次"%st.swaps]]
            var second=["离盘速度","%.1f 米/秒"%st.speed]
            if st.lure>=0:second=["引开喜鹊",number(s,st.lure)] if st.post_lure>=15 else ["喜鹊回头","%d 次"%st.rob] if st.rob else ["追镜时长","%.2f 秒"%(st.post_lure/60.)]
            return [["猫背送件","%.1f 米"%st.riding],second]
        55:return [["船身相碰","%.1f 米/秒"%st.impact],["两人抬琴","%.1f 秒"%(st.held_ticks/60.)]]
        56:
            var dive=["空中跨越","%d 节"%st.skips]
            if st.skips==0:
                dive=["接珠人",number(s,st.caught_by)]
                if st.get("self_save",false):dive=["松杆到接珠","%.2f 秒"%(st.save_span/60.)]
            return [["绸上滚过","%.1f 米"%st.conveyed],dive]
    return [dents,air]
