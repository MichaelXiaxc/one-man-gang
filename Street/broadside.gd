extends RefCounted
## A single carved triptych, in x and longitudinal metres on the sloping
## press. Front and back use the same woodcut, registered strip for strip.
const Album=preload("res://album.gd")
const Clay=preload("res://cast_mesh.gd")
const PLUM=Color("d32c30")
const RUST=Color("a4202e")
const VERM=Color("f74a32")
const TEA=Color("102c37")
const VERDIGRIS=Color("078276")
const CREAM=Color("fff1cc")
const SUN=Color("f6a230")
const BARK=Color("54212d")
const JADE=Color("0d5458")
const PEACH=Color("f4a883")
const WAVE=Color("35b69c")
var m=Clay.new()
var cut=0
func at(p:Vector2):
    return Vector3(p.x,.696+cut*.000074,Album.mid(p.x)+p.y)
func patch(ps,c):
    cut+=1
    var path=[]
    for p in ps:path.append(at(p))
    m.face(path,c,Vector3.UP)
func ell(p,r,c,turn=.0,n=24):
    var path=[]
    for j in n:
        path.append(p+(Vector2.from_angle(TAU*j/n)*r).rotated(turn))
    patch(path,c)
func dot(p,r,c):ell(p,Vector2.ONE*r,c,.0,14)
func bar(p,q,w,c):
    var d=(q-p).normalized().orthogonal()*w*.5
    patch([p-d,p+d,q+d,q-d],c)
func arc(p,r,a,b,w,c,n=14):
    for j in n:
        var u=Vector2.from_angle(lerpf(a,b,float(j)/n))
        var v=Vector2.from_angle(lerpf(a,b,float(j+1)/n))
        var w2=Vector2.ONE*w
        patch([p+u*(r+w2),p+u*(r-w2),p+v*(r-w2),p+v*(r+w2)],c)
func bloom(p,r,c):
    for j in 5:
        var d=Vector2.from_angle(j*TAU/5.-.382)
        ell(p+d*r*.619,r*Vector2(.508,.429),c,d.angle(),12)
    dot(p,r*.379,SUN)
    dot(p,r*.193,CREAM)
func cloud(p,s,c):
    bar(p+Vector2(-.642,.102)*s,p+Vector2(.717,.102)*s,s*.076,c)
    for j in 3:
        var r=(.19 if j!=1 else .322)*s
        arc(p+Vector2((j-1)*.33,.094)*s,Vector2.ONE*r,PI,TAU,.036*s,c)
func rabbit():
    var p=Vector2(.0,.113)
    dot(p,1.427,PLUM)
    arc(p,Vector2.ONE*1.34,.0,TAU,.026,SUN,40)
    for j in 21:
        var d=Vector2.from_angle(j*TAU/21.-.214)
        dot(p+d*1.218,.035,CREAM)
    ell(Vector2(.639,.298),Vector2(.626,.534),TEA,-.028)
    dot(Vector2(1.123,.114),.212,CREAM)
    ell(Vector2(.477,.203),Vector2(.645,.49),CREAM,.088)
    ell(Vector2(.874,.712),Vector2(.471,.14),CREAM,-.191)
    ell(Vector2(-.191,.631),Vector2(.437,.172),CREAM,.341)
    var neck=Vector2(-.398,.11)
    for j in 2:
        var a=-1.321 if j==0 else -.823
        var v=Vector2.from_angle(a)
        ell(neck+v*.679,Vector2(.862,.238),TEA,a)
        ell(neck+v*.686,Vector2(.801,.194),CREAM,a)
        ell(neck+v*.762,Vector2(.569,.086),PEACH,a)
    ell(neck,Vector2(.622,.506),TEA,.047)
    ell(neck,Vector2(.588,.474),CREAM,.047)
    dot(neck+Vector2(-.237,-.016),.094,PLUM)
    dot(neck+Vector2(-.272,-.045),.029,CREAM)
    dot(neck+Vector2(-.553,.123),.054,PLUM)
    ell(neck+Vector2(.012,.154),Vector2(.126,.065),PEACH)
    arc(neck,Vector2(.491,.485),-.147,1.099,.064,VERDIGRIS)
    dot(Vector2(-.079,.569),.124,SUN)
    dot(Vector2(-.079,.58),.049,RUST)
    bloom(Vector2(-1.128,-.695),.211,CREAM)
    bloom(Vector2(.979,-.595),.272,CREAM)
    bloom(Vector2(-.818,.776),.152,CREAM)
    cloud(Vector2(-1.383,1.138),.859,JADE)
    cloud(Vector2(1.358,-1.016),.776,VERDIGRIS)
func carp(p,side):
    var dir=Vector2(side,.0)
    var v=Vector2.DOWN
    var q=p-dir*1.159
    for j in [-1.,1.]:
        patch([p-dir*.629,q-dir*.619+v*j*.638,q-dir*.087+v*j*.081],VERM if j<0 else PLUM)
        bar(q+dir*.043+v*j*.117,q-dir*.432+v*j*.464,.048,SUN)
    patch([p-dir*.881+v*.082,p-dir*.501-v*.845,p+dir*.316-v*.499,p+dir*.759],PLUM)
    ell(p,Vector2(1.269,.703),RUST,-.117*side)
    ell(p-v*.068,Vector2(1.163,.638),VERM,-.117*side)
    for j in 4:
        for i in 3:
            var offset=Vector2(-.827+.288*j+(i%2)*.116,-.318+.268*i)
            arc(p+dir*offset.x+v*offset.y,Vector2(.176,.151),.591,2.571,.021,CREAM,7)
    ell(p+dir*.672-v*.137,Vector2(.563,.564),SUN)
    ell(p+dir*.764-v*.163,Vector2(.519,.49),VERM)
    var eye=p+dir*.829-v*.291
    dot(eye,.171,CREAM)
    dot(eye,.118,TEA)
    dot(eye+Vector2(.034,-.05),.03,CREAM)
    ell(p+dir*.106+v*.475,Vector2(.465,.176),SUN,-.621*side)
    for j in 3:dot(p+dir*(1.415+.083*j)-v*(.328+.208*j),.045+j*.019,VERDIGRIS)
    for j in 6:
        var x=-1.336+j*.53
        arc(p+Vector2(x,1.161),Vector2(.314,.279),PI,TAU,.053,JADE)
        arc(p+Vector2(x,1.176),Vector2(.201,.166),PI,TAU,.031,WAVE)
func branch(p):
    var knots=[Vector2(-1.436,1.307),Vector2(-.738,.848),Vector2(-.127,.126),Vector2(.754,-.011),Vector2(1.338,-.738)]
    for j in 4:bar(p+knots[j],p+knots[j+1],.207-j*.041,BARK)
    bar(p+knots[2],p+Vector2(-.722,-.567),.116,BARK)
    bar(p+Vector2(-.722,-.567),p+Vector2(-1.286,-.681),.083,BARK)
    bar(p+knots[3],p+Vector2(1.142,.543),.086,BARK)
    for j in 9:
        var src=[[-1.351,-.656,.292],[-.636,-.532,.469],[.027,-.994,.267],[.269,-.028,.511],[1.309,-.653,.358],[1.115,.682,.334],[-.886,.414,.244],[-.248,.77,.317],[.47,.943,.14]][j]
        var q=p+Vector2(src[0],src[1])
        var a=j*.619
        ell(q+Vector2.from_angle(a)*.346,Vector2(.288,.131),VERDIGRIS if j%2 else JADE,a)
        bloom(q,src[2],VERM if not j%3 else PLUM)
func design():
    patch([Vector2(-6.77,-1.783),Vector2(6.77,-1.783),Vector2(6.77,1.783),Vector2(-6.77,1.783)],CREAM)
    for j in 3:
        var x=(j-1)*4.338
        for a in [-1.,1.]:
            var c=Vector2(x+a*2.071,.0)
            bar(c-Vector2.DOWN*1.611,c+Vector2.DOWN*1.611,.052,JADE)
            c=Vector2(x,1.583*a)
            bar(c-Vector2.RIGHT*2.073,c+Vector2.RIGHT*2.073,.057,JADE)
            for b in [-1.,1.]:
                var p=Vector2(x+b*1.935,a*1.453)
                dot(p,.117,PLUM)
                dot(p,.052,SUN)
    carp(Vector2(-4.274,.0),1.)
    cloud(Vector2(-4.991,-.887),.547,JADE)
    cloud(Vector2(-3.376,-1.067),.813,VERDIGRIS)
    rabbit()
    branch(Vector2(4.288,.0))
    return m
