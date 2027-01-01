extends "res://ink_press.gd"
## Cut lettering and portraits are vector originals, in local coordinates.
## Keeping the dark, spot and paper impressions separate makes the tiny
## registration error on the poster visible even on a small display.
const HUMAN=[22,0,39,4,29,26,30,99,11,101,12,49,4,59,-3,39,11,21]
const POSTER=[
    [
        [1,5,96,1,99,16,2,20],
        [1,5,17,7,17,97,3,101],
        [81,6,98,3,97,99,80,99],
        [7,85,93,82,92,96,7,99],
        [23,35,75,32,75,42,23,45],
        [58,23,69,22,69,69,65,76,47,77,45,66,57,65],
        [50,37,57,43,46,56,30,70,23,61,37,51],
    ],
    [
        HUMAN,
        [57,3,76,0,74,38,80,56,89,71,103,84,92,101,77,87,66,68,57,84,40,102,28,87,44,72,53,57,57,33],
        [33,23,46,15,55,42,40,49],
        [90,13,105,20,90,47,77,39],
    ],
    [
        HUMAN,
        [48,0,66,3,62,14,101,11,99,28,73,30,73,37,96,36,96,50,73,52,73,61,99,59,99,74,73,76,73,101,53,101,54,31,45,47,30,37,42,19],
    ],
    [
        [39,-5,57,-7,63,2,97,1,97,19,81,19,81,11,19,14,19,21,3,22,3,5,43,4],
        [0,26,100,23,100,31,1,35],
        [38,14,52,16,39,36,89,46,79,55,18,41],
        [67,29,82,30,71,42,51,50,17,57,10,49,40,44,57,38],
        [0,64,100,60,100,72,1,76],
        [41,55,59,53,59,101,41,101],
        [33,68,45,77,28,91,8,102,-2,90,18,82],
        [65,68,84,78,103,83,93,99,73,92,55,78],
    ]
]
const MASK_HUES=[Color("ff85a0"),Color("ff9247"),Color("62bee9"),Color("b6a4ee"),Color("ff9d95"),Color("aeda71")]
const SHAPES=[Color("fff4e2"),Color("ff8633"),Color("56b4e5"),Color("a39bdf"),Color("ff9da9"),Color("fff9e7")]

func _letter(i,col):
    for coords in POSTER[i]:
        var path=pts(coords)
        draw_colored_polygon(path,col)
        path.append(path[0])
        draw_polyline(path,col,1.,true)

func masthead(x,y,scale,clock_time):
    push(x,y,-.088,scale,scale,-.129)
    # Screenprint in four cuts; a brief rattle settles each glyph.
    for i in 4:
        var t=clampf(clock_time*2.25-i*.11,0.,1.)
        var bounce=(1.-t)*sin(PI*t*1.75)
        var w=[1.02,1.06,1.01,1.08][i]
        var h=[1.04,1.12,1.05,1.11][i]
        push([0.,111.,234.,349.][i],[1.,-2.,-2.,-6.][i]-7.*bounce,[-.029,.018,-.021,.035][i]-.022*bounce,w,h)
        for layer in [[2,8,NIGHT],[1,5.8,SEAL],[-2.3,3.2,RED],[0,0,PAPER]]:
            push(layer[0],layer[1])
            _letter(i,layer[2])
            pop()
        if i==3:
            shape([43,34,60,33,51,39],INK)
        pop()
    # A few chips in the rubber block.
    for v in [[6,63,8,61],[53,11,57,10],[81,38,85,37],[128,49,130,48],[189,70,194,69],[244,71,247,70],[288,28,292,27],[378,14,384,12],[421,64,429,62]]:
        stroke(v,ink(BROWN,.22),.87,false)
    pop()

func oval(x,y,rx,ry,c,r=0.):
    push(x,y,r,1.,ry/rx)
    dot(0.,0.,rx,c)
    pop()

func _eyes(id,blink):
    for side in [-1.,1.]:
        var px=side*[5.,5.6,7.2,5.4,5.7,5.6][id]
        var py=[1.,1.,-3.,-1.,0.,.3][id]
        if id==3:
            dot(px,py,4.4,Color("c96b30"))
            dot(px,py,3.85,PAPER)
        if id==5:oval(px,py,3.9,4.6,INK,.42*side)
        if blink:
            line(px-2.4,py,px+2.4,py,INK,1.8)
        else:
            oval(px,py,1.9 if id!=3 else 1.55,2.72,PAPER if id==5 else INK,.16*side)
            dot(px-.44,py-.91,.71,INK if id==5 else CHALK)
        if id!=5:
            var ey=py-(4.8 if id==3 else 2.35)
            stroke([px-2.35*side,ey+.82,px+2.8*side,ey-.95],INK,1.7)

func mask(id,x,y,size=32.,blink=false):
    var i=posmod(id,6)
    var c=SHAPES[i]
    var s=size/32.
    push(x,y,0.,s,s)
    match i:
        0:
            oval(-5.25,-8.7,3.2,7.85,c,-.21)
            oval(5.5,-8.4,3.1,6.,c,.18)
            oval(-5.25,-8.7,1.61,6.,MASK_HUES[i],-.21)
            oval(5.5,-8.4,1.56,4.8,MASK_HUES[i],.18)
            oval(6.35,-12.45,3.2,2.13,c,.18)
            line(2.5,-9.8,8.2,-8.6,MASK_HUES[i],1.5)
            oval(0.,2.2,11.65,9.1,c)
            for b in [-1.,1.]:
                oval(b*8.38,4.36,1.76,.95,MASK_HUES[i])
                oval(b*5.,.8,3.7,3.6,Color("d2d1d7"))
            shape([-2,3.,2.,3.,.2,5.],Color("9b3752"))
            rect(-1.67,6.,3.3,2.5,Color.WHITE)
            line(0.,6.,0.,8.5,INK,.56)
        1:
            shape([-13,-13,-5,-7,5,-7,13,-13,11,.5,15,4.,0,12.,-15,4.,-11,.5],c)
            for b in [-1.,1.]:
                shape([b*11,-9,b*7,-5,b*10,-3],Color("743040"))
                oval(b*4.2,-4.7,2.,.78,CHALK,.28*b)
            shape([-14,4,-5,5,-1,2,5,5,14,4,0,12],CHALK)
            oval(0,4.5,2.75,1.75,INK)
        2:
            shape([-3,-9,-3,-16,4,-9,14,4,15,8,9,6,-9,6,-15,8,-14,4],c)
            oval(0.,0.,11.75,11.2,c)
            oval(0.,5.2,10.,6.7,PAPER)
            oval(0.,5.2,7.8,4.9,INK)
            for k in [-6.,-3.,0.,3.,6.]:
                shape([k-1.42,.44,k+1.42,.44,k,3.3],PAPER)
            oval(0.,8.,4.,1.45,Color("ed6881"))
            dot(-1.5,-2.,.61,INK)
            dot(1.5,-2.,.61,INK)
        3:
            oval(0.,5.5,9.6,6.8,Color("47b6bc"))
            oval(0.,3.5,10.12,6.8,Color("4375b6"))
            for side in [-1.,0.,1.]:oval(side*2.21,-10.5,1.25,3.38,c,side*.27)
            oval(0.,-.88,11.1,9.9,c)
            shape([-3.4,3.,0.,1.,3.4,3.,0.,8.5],Color("b66218"))
            shape([-3.4,3.,0.,1.,3.4,3.,0.,6.2],GOLD)
        4:
            for b in [-1.,1.]:
                oval(9.1*b,-6.65,4.6,3.92,c,.62*b)
                dot(11.*b,-6.88,2.8,Color("e55a83"))
            oval(0.,1.3,11.5,10.53,c)
            oval(0.,5.,5.89,4.32,Color("ef567e"))
            for b in [-1.,1.]:oval(2.08*b,4.7,1.13,1.75,Color("74243d"))
            ring(12.8,-3.,2.13,GOLD,.93)
        5:
            for b in [-1.,1.]:
                dot(8.78*b,-7.23,4.55,c)
                dot(8.78*b,-7.23,3.9,INK)
            oval(0.,1.1,11.8,10.1,c)
            stroke([-10.,-4.9,10.,-4.9],MASK_HUES[i],2.65)
            rect(-2.,-6.,4.,2.4,INK)
            oval(0.,4.,2.1,1.23,INK)
            stroke([2.,6.25,10.,8.],Color("86bd47"),1.54)
            oval(9.,6.,2.87,1.16,MASK_HUES[i],-.36)
    _eyes(i,blink)
    pop()

# Menu, transport and action marks all share a 32-unit optical square.
func glyph(symbol,x,y,size=30.,c=PAPER,ground=INK,angle=0.):
    var sc=size/32.
    push(x,y,angle,sc,sc)
    match symbol:
        "play":shape([-8,-12,12,0,-8,12],c)
        "freeze":
            rect(-10,-11,7,22,c)
            rect(3,-11,7,22,c)
        "stop":cut(-10,-10,20,20,c,1.8)
        "rec":dot(0,0,9,c)
        "prev","next","up","down":
            push(0,0,{"prev":PI,"up":-PI*.5,"down":PI*.5}.get(symbol,0.))
            stroke([-5,-10,5,0,-5,10],c,4.)
            pop()
        "forward","rewind":
            push(0,0,PI if symbol=="forward" else 0.)
            shape([0,-11,-14,0,0,11],c)
            shape([14,-11,0,0,14,11],c)
            pop()
        "undo":
            shape([-14,-4,-3,-13,-3,-7,3,-7,9,-4,12,1,12,7,9,11,8,5,4,0,-3,-1,-3,5],c)
        "retry","again":
            ring(0,1,9,c,3.8,-2.02,2.64)
            shape([-10,-5,-3,-14,0,-4],c)
        "cases":
            shape([-14,11,-14,-10,-10,-12,-3,-12,0,-9,12,-9,14,-6,14,10,11,12,-12,12],c)
            line(-11,-5,13,-5,ground,2.5)
            line(2,7,9,7,ground,2.)
        "movie","cinema","reel":
            dot(-1,-.85,12.5,c)
            dot(-1,-.85,1.63,ground)
            for j in 5:
                var q=Vector2.from_angle(j*TAU/5.-PI*.5)*7.3+Vector2(-1,-.85)
                dot(q.x,q.y,2.61,ground)
            stroke([-2,10.5,14,10.5],c,2.35)
        "preview":
            cut(-12,-10,24,21,c,2)
            for j in [-7,0,7]:line(j-1,-5,j+2,-10,ground,2.05)
            line(-13,-4,13,-4,ground,1.7)
            shape([-3,-1,4,3,-3,7],ground)
        "settings":
            for col in 3:
                var u=col*9.-9.
                var v=[-4.,4.,-1.][col]
                stroke([u,-10.,u,10.],c,2.21)
                cut(u-3.25,v-3.7,6.5,7.2,c,1.4)
        "quit","exit":
            stroke([3,-11,-11,-11,-11,11,3,11],c,3.2)
            stroke([-2,0,13,0],c,3.2)
            stroke([7,-6,13,0,7,6],c,3.2)
        "return","back":
            stroke([-10,-1,6,-1,10,2,10,5,8,8,0,8],c,3.5)
            stroke([-4,-8,-12,-1,-4,6],c,3.5)
        "arrow":
            stroke([-11,0,11,0],c,3.8)
            stroke([3,-8,11,0,3,8],c,3.8)
        "home":
            shape([-14,0,0,-12,14,0,10,0,10,12,3,12,3,3,-3,3,-3,12,-10,12,-10,0],c)
        "lock":
            ring(0,-3,7,c,3.9,PI,TAU)
            cut(-11,-4,22,17,c,2.8)
            dot(0,3,2.5,ground)
            rect(-1.4,4,2.8,4,ground)
        "time":
            ring(0,1,10.,c,2.8)
            stroke([0,-4,0,1,5,3],c,2.53)
            line(-4,-13,4,-13,c,3.)
            line(7,-9,10,-6,c,3.)
        "check":stroke([-10,0,-3,7,11,-7],c,4.)
        "cross":
            stroke([-8,-8,8,8],c,3.7)
            stroke([8,-8,-8,8],c,3.7)
        "plus":
            stroke([0,-8,0,8],c,3.1)
            stroke([-8,0,8,0],c,3.1)
        "minus":stroke([-8,0,8,0],c,3.1)
        "full","window","view":
            for a in 4:
                push(0,0,a*PI*.5)
                if symbol=="window":stroke([-11,-4,-4,-4,-4,-11],c,3.)
                else:stroke([-11,-4,-11,-11,-4,-11],c,3.)
                pop()
            if symbol=="view":dot(0,0,4.1,c)
        "camera":
            cut(-13,-9,19,18,c,2.5)
            shape([8,-4,14,-8,14,8,8,4],c)
            dot(-8,-4,2,ground)
        "target":
            shape([-14,-4,-7,-11,7,-11,14,-4,0,12],c)
            stroke([-12,-4,12,-4],ground,1.7)
            stroke([-1,9,-5,-4,-2,-11],ground,1.5)
            stroke([1,9,5,-4,2,-11],ground,1.5)
        "case","load":
            cut(-13,-7,26,19,c,2.)
            stroke([-5,-7,-5,-11,5,-11,5,-7],c,2.8)
            line(-13,-1,13,-1,ground,1.6)
            rect(-2,-2,4,5,ground)
        "siren":
            shape([-12,7,-10,-4,-8,-8,-4,-11,4,-11,8,-8,10,-4,12,7],c)
            rect(-14,9,28,3.,c)
            stroke([-4,2,-4,-3,-2,-5],ground,2.5)
            for d in [-1,1]:stroke([d*11,-10,d*14,-13],c,2.)
        "caught":
            ring(-8,-6,5.95,c,3.2)
            ring(8,6,5.95,c,3.2)
            rect(-10,-1,6,4,c)
            rect(4,-3,6,4,c)
            stroke([-7,1,-6,6,0,8,3,7],c,2.7)
        "person":
            dot(0,-6,5.8,c)
            shape([-12,11,-10,5,-6,2,6,2,10,5,12,11],c)
        "clear":
            shape([-10,-5,10,-5,8,12,-8,12],c)
            rect(-12,-10,24,3.3,c)
            rect(-4,-13,8,3,c)
            for m in [-3.4,3.4]:line(m,-2,m*.8,8,ground,1.76)
        "step","run":
            if symbol=="run":
                for i in 3:line(-15+i*1.8,-8+i*4.,-7+i*1.2,-8+i*4.,c,1.82)
            for h in [-1,1]:
                push(5.*h+1.5,4.*h,h*.16)
                oval(0,-2.,3.73,5.47,c)
                oval(0,6.,2.63,2.1,c)
                pop()
        "move":
            for k in 4:
                push(0,0,k*PI*.5)
                shape([-5,-8,0,-14,5,-8,2,-8,2,-4,-2,-4,-2,-8],c)
                pop()
        "lantern":
            ring(0.,-8.,6.,c,2.21,PI,TAU)
            rect(-6.,-9.,12.,2.68,c)
            oval(0.,.39,9.7,6.7,c)
            for k in [-1.,1.]:stroke([k*3.,-4.8,k*4.,.2,k*3.,5.1],ground,1.72)
            rect(-6.,7.4,12.,2.,c)
            for k in [-3.,0.,3.]:line(k,9.,k*1.4,13.83,c,1.74)
        "squid":
            shape([-10,-4,-6,-11,0,-15,6,-11,10,-4],c)
            oval(0.,-.63,9.04,8.26,c)
            for k in [-1.,1.]:
                dot(k*4.,-.3,3.,ground)
                dot(k*3.5,-1.2,1.05,c)
                stroke([k*6.,4.,k*8.,10.,k*12.,9.],c,3.22)
                stroke([k*1.7,5.,k*2.3,10.,k*1.1,13.],c,2.62)
        "slider","clasp":
            # A closed hand wrapped around a bar, unlike an open palm.
            rect(-14.,-2.8,28.,5.6,c)
            rect(-8.4,-4.,16.8,13.6,ground)
            for i in 4:
                var u=-6.6+i*4.3
                stroke([u,-6.+absf(u)*.24,u,.7],c,3.4)
            shape([-8,-.4,-4,1.5,7,1.5,6,6.4,4,8,-5,8,-9,4],c)
            if symbol=="slider":
                stroke([-6,-10,0,-15,6,-10],c,2.8)
                stroke([-6,11,0,15,6,11],c,2.8)
            else:rect(-5.6,9.2,11.4,3.,c)
        "hand","hold","boost":
            # Mitten, palm creases and cuff.
            push(0,0,-.27)
            for i in 4:
                var xx=i*4.22-6.
                var yy=[-8.,-11.,-9.,-6.][i]
                stroke([xx,yy,xx,1.],c,3.57)
            shape([-8,-1,9,-1,8,5,5,10,-5,10,-8,7,-13,0,-12,-2,-10,-2,-8,0],c)
            rect(-5.3,11.,10.9,2.5,c)
            if symbol=="hold":ring(.6,3.,3.,ground,1.4)
            pop()
            if symbol=="boost":stroke([-1,-12,6,-16,13,-13],c,2.)
        "toss":
            dot(8.5,-7.2,4.6,c)
            ring(3,3,11,c,2.,PI*1.04,PI*1.49)
            shape([-14,5,-11,0,-7,3,-3,5,4,3,7,5,1,10,-6,11,-9,14],c)
            line(1,1,10,1,c,1.8)
        "ram":
            # A shoulder lowered into a box that is already tipping.
            dot(-5.,-8.,4.65,c)
            stroke([-14,-3,-6,0,1,-4],c,4.)
            stroke([-5,1,-8,6,-14,8],c,4.)
            stroke([-6,4,-1,6,1,12],c,3.7)
            shape([3,-3,12,-6,15,4,6,7],c)
            line(6,-1,11,-2.7,ground,1.52)
            line(1,-7,1,-12,c,2.)
            line(4,-8,7,-12,c,2.)
        "descend":
            # A figure vaulting a low fence has a different silhouette
            # from unpacking a box or passing it into the loading bay.
            line(-14.,-2.,-4.,-2.,c,3.3)
            line(-10.,-2.,-10.,13.,c,3.1)
            line(-14.,8.,-5.,8.,c,2.4)
            dot(3.,-11.,4.35,c)
            stroke([-6,-3,-.5,-6,6,-4,11,-6],c,2.9)
            stroke([1,-4,4,2,2,7,-2,10],c,3.4)
            stroke([4,2,10,5,12,11],c,3.)
            line(6.,14.,15.,14.,c,2.2)
        "drop":
            shape([-2,-13,2,-13,2,-2,8,-2,0,6,-8,-2,-2,-2],c)
            stroke([-11,5,-11,11,11,11,11,5],c,2.63)
        "ride","deliver":
            shape([-14,-8,4,-8,4,-5,10,-5,14,1,14,7,-14,7],c)
            shape([6,-3,9,-3,12,1,6,1],ground)
            for m in [-8.,8.]:
                dot(m,7.,4.84,ground)
                dot(m,7.,3.1,c)
            if symbol=="deliver":stroke([-10,-1,-6,2,0,-5],ground,2.)
        "swap":
            stroke([-11,-5,10,-5,5,-10],c,2.85)
            stroke([11,5,-10,5,-5,10],c,2.85)
        "socket":
            shape([0,-13,-9,2,-1,2,-3,13,10,-3,3,-3,6,-13],c)
        "music":
            stroke([-5,7,-5,-7,10,-11,10,3],c,3.2)
            oval(-8,8.,5.,3.37,c,-.27)
            oval(7.,4.,5.,3.37,c,-.27)
        "effects":
            shape([-13,-4,-8,-4,0,-11,0,11,-8,4,-13,4],c)
            ring(0,0,6.,c,2.65,-.85,.85)
            ring(0,0,11.,c,2.65,-.85,.85)
        "star":star(0,0,12.,c)
        "paw":
            oval(0,5.2,8.68,5.88,c)
            for m in [-1.,1.]:
                oval(3.6*m,-7.1,2.64,4.,c,.23*m)
                oval(10.4*m,-2.84,2.34,3.3,c,.46*m)
    pop()

