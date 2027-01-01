extends RefCounted
## Share the actual hose nozzle and jet profile across the wash and harbour.
const Clay=preload("res://cast_mesh.gd")
const River=preload("res://cast_river.gd")
const AQUA=Color("30d7f7")
const ICE=Color("89f4ff")
const SKY=Color("1e8ec4")
const FOAM=Color("f7fffc")
var tubes={}
var mist={}
var view
func build(k,keys):
    view=k.view
    var bead=Clay.new()
    bead.oval(Vector3.ZERO,Vector3(.081,.069,.073),FOAM,Vector3.ZERO,.69,7)
    bead.oval(Vector3(.011,-.026,.024),Vector3(.108,.069,.082),ICE,Vector3.ZERO,.71,6)
    for g in keys:
        var rows=[]
        var bubbles=[]
        for i in 7:
            var line=k._node(k)
            k._box(line,Vector3.ZERO,Vector3(1.105,.91,1.),AQUA,true)
            k._box(line,Vector3(0.,.36,.24),Vector3(1.04,.318,.435),FOAM,true)
            k._box(line,Vector3(0.,-.39,.21),Vector3(1.12,.32,.67),SKY)
            rows.append(line)
        for i in 24:bubbles.append(k._batch(k,bead))
        tubes[g]=rows
        mist[g]=bubbles

func flow(g,key,t):
    var node=view.props[key]
    var rows=tubes[key]
    var bits=mist[key]
    for line in rows:line.visible=g.wet>0
    for ball in bits:ball.visible=g.wet>0
    if not g.wet:return
    if g.air>0:node.rotation.z=.11*sin(t*13.)
    var p=node.transform*River.NOZZLE
    var finish=view.pos(g.end,1.12 if g.hit=="saloon" else .78 if g.hit!="" else .115)
    if g.air:finish.y+=g.height*.57
    var diff=p.distance_to(finish)
    var prev=p
    var lateral=Vector3(g.dir.y,0.,-g.dir.x)
    var width=.08 if g.wet==2 else .174
    for i in rows.size():
        var u=float(i+1)/rows.size()
        var v=p.lerp(finish,u)
        v.y+=sin(PI*u)*diff*.043
        v+=lateral*.025*cos(u*8.-25.*t)
        var amount=width*(.908+.16*sin(t*26.-i))
        view._line(rows[i],prev,v,amount)
        prev=v
    for i in bits.size():
        var h=fposmod(i*.347-t*(-1.65 if i>10 else -2.97),1.)
        var q=finish
        if i<9:
            q=p.lerp(finish,h)+lateral*sin(i*7.)*width
            q.y+=sin(PI*h)*diff*.043+width*.53
        else:
            var v=Vector3(sin(i*4.11),0.,cos(i*4.11))
            q+=v*h*(.76+.14*sin(i))
            q.y+=sin(PI*h)*(.38+.128*cos(i))-h*h*finish.y*.91
        bits[i].position=q
        bits[i].scale=Vector3.ONE*maxf(.006,sin(h*PI)*(1.31 if g.hit!="" else .82))

