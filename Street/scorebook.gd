extends RefCounted
## 29–56。按关卡的内部编号选曲和音色，重播也读同一张表。
## 每行依次是乐曲、入拍秒数和原模拟事件到录音的映射。
const CASES := {
    29: ["ferry", 0., {"spring":"bubble", "splash":"wake"}],
    30: ["ferry", 20., {"car":"gunwale", "bell":"wharf", "boost":"wake"}],
    31: ["luna", 9.97, {"cart":"plates", "bump":"plates", "knock":"plates", "ratchet":"mokugyo", "bell":"wharf"}],
    32: ["ferry", 30., {"knock":"gunwale", "bell":"frost", "switch":"peck", "spring":"ducklet", "splash":"wake"}],
    33: ["gale", 0., {"power":"magnet", "ratchet":"tackle", "knock":"icehit"}],
    34: ["gale", 16., {"car":"gunwale", "bell":"wharf", "knock":"wake", "spring":"bubble"}],
    35: ["gale", 4., {"spring":"sail", "spool":"tug", "squash":"mokugyo"}],
    36: ["gale", 24., {"bump":"gavel", "bell":"change", "cart":"wheels"}],
    37: ["gale", 48., {"spool":"tackle", "ratchet":"magnet", "bell":"wharf"}],
    38: ["gale", 32., {"spool":"twine", "ratchet":"mokugyo", "spring":"paperwing"}],
    39: ["gale", 20., {"spool":"sail", "china":"frost", "cart":"wheels"}],
    40: ["gale", 56., {"cart":"wheels", "ratchet":"tackle", "spool":"wheels", "spring":"sail"}],
    41: ["luna", 0., {"bell":"frost", "splash":"bubble", "bump":"mokugyo"}],
    42: ["luna", 20., {"spring":"paperwing", "boost":"gust", "bump":"sail", "cart":"wheels"}],
    43: ["luna", 9.97, {"cart":"silk", "ratchet":"mokugyo", "knock":"silk", "bell":"frost"}],
    44: ["luna", 40., {"spool":"drum", "ratchet":"mokugyo", "boost":"sail", "power":"roll", "bell":"luo"}],
    # 上板时 bell 与 power 或 squash 同帧，只落一对蹄声，颈铃的尾音仍会响完。
    45: ["luna", 24.97, {"spring":"goatbell", "squash":"hooves", "power":"hooves", "bell":"hooves", "cart":"wheels"}],
    46: ["luna", 29.97, {"spool":"ink", "ratchet":"roller", "power":"proof", "bump":"gavel"}],
    47: ["luna", 44.97, {"spring":"flick", "ratchet":"skid", "squash":"splat", "power":"splat", "bell":"plates"}],
    48: ["luna", 4.97, {"car":"gunwale", "spool":"twine", "ratchet":"mokugyo", "power":"frost", "knock":"wake", "spring":"sail", "bell":"wharf"}],
    49: ["encore", 0., {"ratchet":"mokugyo", "boost":"sail", "spring":"sail", "bell":"plates"}],
    50: ["encore", 12., {"cart":"wheels", "knock":"gunwale", "ratchet":"mokugyo", "switch":"peck", "spring":"ducklet", "bell":"wharf", "splash":"wake"}],
    51: ["encore", 24., {"squash":"splat", "china":"plates", "splash":"wake", "boost":"sail"}],
    52: ["encore", 36., {"bell":"luo", "power":"proof", "cart":"wheels"}],
    53: ["encore", 48., {"spring":"bubble", "splash":"wake", "spool":"tug", "ratchet":"tackle", "crashbox":"crash", "knock":"gunwale", "power":"bubble", "bell":"wharf"}],
    54: ["encore", 6., {"bell":"plates", "gust":"paperwing", "ratchet":"change", "switch":"peck", "spring":"sail"}],
    55: ["encore", 30., {"ice":"frost", "icehit":"frost","steam":"wake", "knock":"ivories", "squash":"icehit", "splash":"wake", "beam":"bubble", "ratchet":"tackle", "catch":"wharf", "bell":"wharf"}],
    56: ["encore", 42., {"spool":"drum", "drum":"drum", "knock":"mokugyo", "ratchet":"mokugyo", "squash":"hooves", "boost":"sail", "splash":"wake", "catch":"roll", "power":"roll", "bell":"luo"}],
}

## 每个实体短音的播放增益 dB、同音最短间隔 ms、音高随机浮动比例。
const CONTACTS := {
    "latch": [-11, 133, 0.037],  # 同伙上车，尾门合闩
    "bubble": [-9, 198, 0.043],  # 水族箱冒泡，瓶子浮上来
    "wake": [-11, 215, 0.055],  # 船尾拍浪，推开小涟漪
    "gunwale": [-9, 141, 0.049],  # 跳上鸭船，木壳左右一晃
    "wharf": [-10, 199, 0.024],  # 换舵，黄铜小舰钟
    "plates": [-10, 179, 0.046],  # 餐碟在托盘上相撞
    "ducklet": [-10, 123, 0.079],  # 小鸭起跳，短叫一声
    "peck": [-14, 237, 0.077],  # 小鸭啄食脚印里的谷粒
    "sail": [-9, 141, 0.063],  # 兜风的雨棚，绷布回弹
    "gavel": [-7, 139, 0.026],  # 拍卖锤落到木砧上
    "change": [-9, 327, 0.031],  # 金猪裂开，硬币滚散
    "tackle": [-10, 248, 0.046],  # 钢索滑过吊臂，链节停止
    "twine": [-14, 196, 0.065],  # 风筝线滑过指缝
    "tug": [-13, 196, 0.069],  # 风筝的木线轮收紧
    "frost": [-12, 189, 0.024],  # 冰花躲进阴影，晶片轻轻碰动
    "wheels": [-10, 214, 0.049],  # 行李箱轮子滚过传送带
    "paperwing": [-10, 179, 0.06],  # 纸翼借气流翻身
    "mokugyo": [-11, 111, 0.045],  # 空心木鱼咚地一声
    "silk": [-10, 146, 0.059],  # 戏法帽翻扣，手绢钻出来
    "drum": [-8, 93, 0.059],  # 接住龙杆，鼓皮轻震
    "roll": [-8, 332, 0.022],  # 舞龙落架，两轻一重的滚奏
    "luo": [-9, 297, 0.021],  # 游龙入袋，小锣收尾
    "goatbell": [-8, 252, 0.032],  # 山羊腾空，颈铃前后摇两下
    "hooves": [-10, 151, 0.057],  # 羊蹄碰上木台
    "ink": [-12, 192, 0.057],  # 滚筒蘸湿墨，黏墨被拉开
    "smear": [-14, 192, 0.057],  # 墨辊留下纹理
    "roller": [-12, 182, 0.055],  # 纸在木辊上滚动
    "proof": [-8, 207, 0.031],  # 纸面压实，揭下年画
    "flick": [-8, 149, 0.046],  # 奶油被甩上空中
    "splat": [-9, 159, 0.057],  # 奶油落地或裱回蛋糕上
    "skid": [-12, 272, 0.048],  # 花车急拐，橡胶胎短促尖叫
    "ivories": [-9, 221, 0.013],  # 琴脚落上浮冰，几根弦同时震响
}

## 放线、滚印短时间连续触发。先按动作去重，再按次序交替接触声。
const VARIATIONS := {
    "twine": ["twine", "tug", "twine"],
    "ink": ["ink", "smear", "roller", "smear"],
}
