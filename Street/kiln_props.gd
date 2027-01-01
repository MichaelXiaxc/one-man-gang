extends RefCounted
## Maintenance shutters are light bamboo hanging from a brass shaft.
## Their slats lift where a crouching performer actually rolls through.
const Clay=preload("res://cast_mesh.gd")
const INK=Color("2a1a36")
const WOOD=Color("9b4e2f")
const BAMBOO=Color("ecab50")
const BRASS=Color("9e6a37")
const MILK=Color("fce1a7")
const JADE=Color("27b497")
const MINT=Color("67ffdd")
const BLUE=Color("295ea5")
const FOAM=Color("d6f0ff")
const GOLD=Color("ffca19")
const SEAM=Color("ffe5629e")
var kit
var view
var slats=[]
var chips=[]
var gold=[]
var bowl
var seam

func build(factory,s):
    kit=factory
    view=kit.view
    bowl=view.cast.prop("bowl")
    kit.add_child(bowl)
    var m=Clay.new()
    for j in s.fences.size():
        if s.level==51 and j>0:break
        var rect=s.fences[j]
        var x=rect.get_center().x
        var top=rect.position.y+.013
        var bottom=rect.end.y-.013
        for side in [-1.,1.]:
            for k in [top,bottom]:
                var base=Vector3(x+side*.159,0.,k)
                m.rod(base,base+Vector3.UP*1.153,.124,WOOD)
                m.rod(base+Vector3.UP*1.114,base+Vector3.UP*1.247,.159,BAMBOO)
                m.rod(base+Vector3.UP*.116,base+Vector3.UP*.229,.138,BRASS)
            m.rod(Vector3(x+side*.21,1.173,top),Vector3(x+side*.21,1.173,bottom),.064,BRASS)
        m.rod(Vector3(x,1.186,top),Vector3(x,1.186,bottom),.105,WOOD)
        var pieces=roundi((bottom-top)/.411)
        var w=(bottom-top)/pieces
        for i in pieces:
            var c=Clay.new()
            for k in 3:
                var offset=(k-1)*w*.31
                c.rod(Vector3(0.,-.507,offset),Vector3(.025,0.,offset),w*.149,BAMBOO if k%2 else MILK)
            c.box(Vector3(0,-.49,0),Vector3(.18,.083,w*.91),JADE,.02)
            c.box(Vector3(0,-.167,0),Vector3(.19,.041,w*.919),WOOD,.01)
            var leaf=kit._batch(kit,c)
            var z=top+(i+.5)*w
            leaf.position=Vector3(x,1.129,z)
            slats.append([leaf,j,z])
        for y in [top+.16,bottom-.16]:
            m.box(Vector3(x,.243,y),Vector3(.662,.079,.111),BRASS,.026)
    kit._batch(kit,m)
    var wire=Clay.new()
    var path=[]
    for i in 29:
        var d=Vector3(sin(i*TAU/28.),0.,cos(i*TAU/28.))
        var h=.642+.036*cos(17.*i*TAU/28.)+.067*sin(9.*i*TAU/28.)
        path.append(Vector3.UP*h+d*.507)
        if i%7==4:
            var root=path.back()
            wire.cord([root,root-d*.027+Vector3.UP*.112,root-d*.162+Vector3.UP*.263],.023,SEAM)
    wire.cord(path,.035,SEAM)
    seam=kit._batch(view.props.loot,wire)
    for i in 26:
        var part=Clay.new()
        part.rod(Vector3.ZERO,Vector3(0,.127,.031),.104,[FOAM,BLUE,FOAM,MILK][i%4],.017,3)
        chips.append(kit._batch(kit,part))
    for i in 12:
        var star=Clay.new()
        star.rod(Vector3(0,-.127,0),Vector3(0,.127,0),.016,SEAM)
        star.rod(Vector3(-.089,0,0),Vector3(.089,0,0),.013,SEAM)
        gold.append(kit._batch(kit,star))

func refresh(f,t):
    var st=f.show
    for l in slats:
        var age=f.tick-st.racks[l[1]]
        var reach=1.-smoothstep(.186,1.139,absf(st.rattle_y[l[1]]-l[2]))
        var hit=sin(PI*clampf(age/34.,0.,1.))
        var ripple=sin(age*.47)*exp(-maxf(0.,age)*.064) if age>=0 else 0.
        l[0].rotation.z=.036*sin(l[2]*2.3+t*1.66)+reach*(hit*1.21+ripple*.46)
    for a in f.actors:
        var b=view.burglars[a.id]
        if a.duck<=0. or a.escaped:continue
        var depth=sin(PI*a.duck)
        b.pivot.rotation.x+=TAU*smoothstep(.06,.93,a.duck)
        b.pivot.position.y+=.213*depth
        b.trunk.rotation.x+=.391*depth
        b.mask.rotation.x-=.42*depth
        b.mask.position.y-=.19*depth
        for i in 2:
            b.legs[i].rotation.x-=depth
            b.arms[i].rotation.x-=1.41*depth
        if a.hand!="":view.props[a.hand].position.y-=.31*depth
    var loot=view.props.loot
    var o=f.items.loot
    var mat=view.props.rag
    var rag=f.items.rag
    var cloth=mat.get_node("Model")
    cloth.scale=Vector3.ONE
    var impact=f.tick-st.soft
    if f.level==20 and rag.owner==-1 and not rag.air and o.owner<0 and not o.air and not st.cracked and absf(o.p.x-rag.p.x)<1.53 and absf(o.p.y-rag.p.y)<1.09:
        var spring=sin(impact*.44)*exp(-impact*.116) if impact>=0 else 0.
        cloth.scale=Vector3(1.+.125*spring,1.-.419*spring,1.+.128*spring)
        loot.position.y+=.266-.113*spring
        loot.rotation.z-=spring*.113
    elif rag.owner>=0:cloth.scale=Vector3(.726,.908,.551)
    loot.get_node("Model").visible=not st.cracked
    bowl.visible=st.cracked
    seam.visible=not st.cracked and st.mended>=0
    if st.cracked:
        bowl.transform=loot.transform
        view.cast.shadow(bowl,false)
        var bounce=clampf((f.tick-st.shatter)/23.,0.,1.)
        var lid=view.props.lid
        if f.items.lid.owner<0 and bounce<1.:
            var start=view.pos(st.chip)
            lid.position=start.lerp(lid.position,bounce)+Vector3.UP*(.635*(1.-bounce)+sin(PI*bounce)*.817)
            lid.rotation.z=TAU*bounce
    var age=f.tick-st.shatter
    for i in chips.size():
        var chip=chips[i]
        var u=clampf(age/(18.+i*.886),0.,1.)
        chip.visible=u>0. and u<1.
        if not chip.visible:continue
        var v=Vector2.from_angle(i*2.417+st.shatter*.16)
        chip.position=view.pos(st.chip+v*u*(.761+.429*(i%5)),.067+.248*(1.-u)+(.267+.272*(i%5))*sin(PI*u))
        chip.scale=Vector3.ONE*(1.-smoothstep(.71,1.,u)*.98)
        chip.rotation=Vector3(7.*u,i*.442,u*9.)
    for i in gold.size():
        var p=gold[i]
        var u=clampf((f.tick-st.mended-i*.771)/26.,0.,1.)
        p.visible=u>0. and u<1.
        if not p.visible:continue
        p.position=loot.position+view.pos(Vector2.from_angle(2.4*i)*(.16+.98*u),.23+(i%4)*.278+sin(PI*u)*.818)
        p.rotation.z=u*3.7
        p.scale=Vector3.ONE*maxf(.01,1.56*sin(PI*u))
