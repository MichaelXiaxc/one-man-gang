extends "res://rules.gd"
## A wet bedsheet and the wind shadow of the rooftop. Airflow is strongest
## above the last line of laundry. The tiles below the parapet are still.
const WALL=Rect2(-12.6,-7.43,25.1,6.31)
const CLOTH=Vector2(-5.597,3.179)

static func gust(k):
    var t=posmod(k+8,516)
    var corner=smoothstep(402.,448.,t)*(1.-smoothstep(482.,514.,t))
    return Vector2(.935+.143*sin(.048*k)+.118*sin(.026*k)-1.98*corner,-.053*sin(.042*k))

func begin(s):
    s._item("sheet","quilt",CLOTH)
    s.show.merge({"wind":gust(0),"sweep":0.,"lee":false,"draft":0.,"escort":0,"last_gust":-99,
        "wake":-99,"heave":0,"flown":0.,"surf":0,"west":0.,"loose":false,"clipped":true})
    for a in s.actors:
        a.pull=Vector2.ZERO

static func sheltered(s,p):
    if not WALL.has_point(p):return true
    var o=s.items.sheet
    if o.owner<0 and o.get("fold",0)<=s.tick:return false
    var q=p-o.p
    var x=q.x*signf(s.show.wind.x)
    if x<-.441 or x>6.92:return false
    return absf(q.y)<1.76+x*.172

static func wind_at(st,p):
    if not WALL.has_point(p):return Vector2.ZERO
    return st.wind*(1.-smoothstep(-2.48,-1.12,p.y))

static func air_push(s,p):
    if sheltered(s,p):return Vector2.ZERO
    return wind_at(s.show,p)*21.75

func handle(s,a):
    if a.hand=="" and s.items.loot.owner==-1 and s.items.loot.air and s.within(a.p,s.items.loot.p,1.52):return "loot"
    return ""

func pickup(s,_a,key):
    if key=="loot":
        if s.show.clipped:s.event("gust",s.items.loot.p)
        s.show.clipped=false
        s.show.loose=false
    return true

func thrown(s,a,key,forced):
    if key=="sheet":
        var sheet=s.items.sheet
        sheet.fold=s.tick+(24 if sheet.air or forced else 118)
        return
    if key=="loot":
        s.show.loose=true
        var o=s.items.loot
        if o.air>0:
            o.vel=a.dir*12.4+a.motion*.24
            s.show.heave=s.tick
        s.event("gust",a.p,a.id)

func before(s,a,c):
    if a.hand!="loot" or a.dash or a.escaped:
        a.pull=Vector2.ZERO
        return false
    var st=s.show
    var draught=wind_at(st,a.p)
    var cover=sheltered(s,a.p)
    st.lee=cover and WALL.has_point(a.p)
    if st.lee:
        st.escort+=1
        st.wake=s.tick
    if not WALL.has_point(a.p):
        st.draft=0.
        a.pull=Vector2.ZERO
        return false
    if cover or s.tick-st.wake<19:draught=Vector2.ZERO
    var speed=8.67 if c.run or a.motion.length()<.11 else 7.88
    a.pull=a.pull.move_toward(draught*speed,(56. if cover else 21.53)*s.DT)
    if cover:a.pull*=.36
    st.draft=a.pull.length()*.119
    a.p=s.slide(a.p,a.pull*s.DT)
    if st.draft>.65 and s.tick-st.last_gust>89:
        st.last_gust=s.tick
        s.event("gust",a.p,a.id)
    return false

func move(s,_orders):
    var st=s.show
    var old=st.wind.x
    st.wind=gust(s.tick)
    st.sweep+=st.wind.x
    if old*st.wind.x<0:s.event("gust",Vector2(.7,-3.6))
    var o=s.items.loot
    if o.owner>=0:
        if st.wind.x<.0 and WALL.has_point(o.p):st.surf+=1
        return
    st.lee=false
    st.draft=0.
    if o.air:
        var d=air_push(s,o.p)
        o.vel=(o.vel+d*s.DT).limit_length(23.)
        return
    if not st.loose or sheltered(s,o.p):return
    var drift=wind_at(st,o.p)*s.DT*4.08
    o.p=s.slide(o.p,drift,.244)
    o.yaw=PI*.5*signf(st.wind.x)

func badge(s):return s.show.escort>53 or s.show.west>7.1 and s.passes>0

func note(s):
    if not s.show.escort:return "楼下渔具店收到投诉。金鱼从来没有飞过这么高。"
    return "据楼下住户反映，这条鱼飞过窗口时，身后还跟着一床被子。"
