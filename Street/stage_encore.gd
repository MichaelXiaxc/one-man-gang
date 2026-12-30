extends "res://stage_dress.gd"
## Encore. Scenic construction for the four ensemble challenges.
const BRASS="db9847"
const JADE="57e7bb"
const MARBLE="f8dfbc"
const ROUGE="9d374b"
const BARK="773c2b"
const SAND="f4ad6d"
const TEAL="226475"

func prepare(manager,sim) -> void:
    super.prepare(manager,sim)
    if level==14: manager.centre=Vector2(.1,-.45)

func edge(g:Geo) -> void:
    match level:
        13:_alley(g)
        14:_concert(g)
        15:_ravine(g)
        16:_station(g)
    g.pose()

func solid(g:Geo,w:float,d:float,index:int,rect:Rect2) -> void:
    if level==13:
        if index<2:
            _rooftop(g,w,d,index)
        elif d>.8:
            _garden(g,w,d)
        else:
            g.box(0,.31,0,w,.62,d,"854333")
            _tiles(g,0,.68,0,w,d)
        return
    if level==15 and d>1.:
        _station_house(g,w,d)
        return
    var h:=.69 if level==14 else .82
    g.box(0,.32,0,w,.64,d,enamel)
    g.box(0,.27,0,w,.096,d+.015,trim,S)
    g.box(0,.46,0,w,.24,d+.025,wall,S)
    if level==14:
        g.box(0,h-.07,0,w,.205,d+.052,BLACK,S)
        var count:int=ceili(w/.28)
        for i in count:
            var x:float=-w*.5+(i+.5)*w/count
            g.box(x,h+.015,.01,w/count-.019,.102,d-.08,MARBLE,S)
            if i%7 in [0,1,3,4,5]:
                g.box(x+w/count*.5,h+.094,-.14,.148,.092,d*.52,BLACK,S)
        g.box(0,h+.06,-d*.5,w,.095,.082,BRASS,M)
    elif level==15:
        g.box(0,.59,0,w,.19,d+.019,"e8c59c")
        _hazard(g,0,0,w,trim,.693)
    else:
        g.box(0,.63,0,w,.174,d+.05,"325461",M)
        g.box(0,.716,0,w,.073,d*.57,trim,M)
        var count:=ceili(w/1.8)
        for j in count:
            g.box(-w*.5+(j+.5)*w/count,.749,0,.19,.099,d+.056,BRASS,S)

func stock(g:Geo,items:Geo,w:float,d:float,i:int) -> void:
    super.stock(g,items,w,d,i)
    var n:=maxi(1,int(w/.84))
    for j in n:
        var x:float=-w*.5+(j+.5)*w/n
        match level:
            13: _noodles(items,x,.76,0,.84)
            15: _crate(items,x,.76,0,w/n-.067,.46+(j%2)*.21,d*.86,["c39560","96764e","b55d41"][j%3])
            14:
                if i in [0,2] and j==0:
                    _blanket(items,x,.76,0,w/n-.07,d*.79)
                else:
                    _seat(items,x,.76,0,w/n)
            16:
                _suitcase(items,x,.75,0,w/n-.065,d*.77,j)
                if j%3==0:
                    items.soft(x-.032,1.308,.021,.21,.026,.382,"f4d797",S,Vector3(0,24,0))
                    items.tube(x-.071,1.326,-.068,.062,.016,.065,BARK,M)

# 13 • The roof garden above a night market.
func _rooftop(g:Geo,w,d,index) -> void:
    g.box(0,.52,0,w,1.04,d,"46233b")
    g.box(0,1.03,0,w+.062,.19,d+.03,NIGHT,M)
    g.box(0,.574,0,w+.09,.14,d+.066,JADE if index==0 else "ff4a7c",L)
    for dx in [-1.355,1.355]:
        g.box(dx,1.241,0,.102,.228,d,"66768a",M)
    stage._ac(g,0,1.14,-3.53)
    for z in [-1.42,1.21]:
        g.soft(0,1.35,z,w-.64,.413,2.29,"3a465a",M)
        g.tube(0,1.567,z,1.805,.084,1.805,"212638",S)
        var blade:=_motor(g.parent,0,1.643,z,1.42 if index==1 else -1.64)
        for i in 4:blade.soft(0,0,0,1.42,.064,.129,"768699",M,Vector3(0,45*i,0))
        blade.tube(0,.05,0,.22,.13,.22,"8896ae",M)
        blade.flush()
    _tiles(g,0,1.56,3.92,w,2.41)
    var c="ff3563" if index==1 else "60ffee"
    g.box(0,1.73,3.92,w-.31,.26,1.33,c,L)
    g.box(0,1.80,3.92,w-.42,.25,1.22,"331c3b",K)
    g.signboard("东巷" if index else "西巷",0,1.95,3.92,.77,BONE,TOP)

func _garden(g:Geo,w,d) -> void:
    g.soft(0,.29,0,w,.58,d,"a35b37")
    g.box(0,.564,0,w,.136,d,"da966e",S)
    g.soft(0,.65,0,w-.18,.092,d-.19,"2f291d")
    var n:=maxi(1,int(w/.66))
    for j in n:
        for k in 4:
            var x:float=-w*.5+(j+.5)*w/n
            var z:float=-d*.5+(k+.5)*d/4
            for a in 4:
                g.orb(x,.86+.075*sin(j*2+k),z,.73,.43,.31,["338c69","2c644e","62ac5f","317950"][(j+k+a)%4],S,Vector3(-20,j*7+a*45,12))
            if (k*2+j)%4==0: g.orb(x,1.06,z,.24,.22,.26,"ff9a39",S)

func _lantern(g:Geo,x,y,z,r:=.62) -> void:
    g.orb(x,y,z,r,r*1.19,r,"ff5528",L)
    g.orb(x,y-.03,z,r*.91,r*1.06,r*.97,"ff871d",N)
    for j in [-1,1]:
        g.tube(x,y+j*r*.55,z,r*.54,r*.12,r*.54,BARK,S)
        g.tube(x,y+j*r*.31,z,r*.89,.023,r*.89,"dd3620",K)
    g.tube(x,y-r*.81,z,r*.099,r*.54,r*.099,"ff9326",K)
    g.light(x,y,z,r*3.4,r*3.4,"fd5712",.54)

func _noodles(g:Geo,x,y,z,u:=1.) -> void:
    g.tube(x,y+.085*u,z,.59*u,.17*u,.59*u,"b14228",S)
    g.cone(x,y+.15*u,z,.79*u,.22*u,.79*u,"fdedc6",S,Vector3(180,0,0))
    g.tube(x,y+.274*u,z,.72*u,.018*u,.72*u,"d87327",S)
    g.orb(x,y+.29*u,z,.48*u,.05*u,.49*u,"f4c448")
    g.tube(x-.106*u,y+.316*u,z,.28*u,.062*u,.28*u,MARBLE)
    g.tube(x-.106*u,y+.364*u,z,.148*u,.039*u,.148*u,"ff931c")
    for i in 3:
        g.soft(x+.16*u,y+.32*u,z+u*(i-1)*.14,.126*u,.072*u,.122*u,"529947")
    for i in 2:
        g.box(x+u*(.11+i*.109),y+.56*u,z-.107*u,.042*u,.73*u,.042*u,BARK,S,Vector3(-26,0,-6-i*7))

func _tiles(g:Geo,x,y,z,w,d) -> void:
    g.box(x,y,z,w,.174,d,NIGHT,S)
    var n:int=maxi(1,ceili(w/.205))
    for i in n:
        g.tube(x-w*.5+(i+.5)*w/n,y+.098,z,.16,d+.04,.168,"314768" if i%2 else "455978",S,FRONT)
    g.box(x,y-.013,z+d*.5,w,.117,.083,"84332a",S)

func _paw(g:Geo,x:float,z:float,yaw:float,shade:String) -> void:
    # A damp pad and four toes. Kept close to the threshold that caught them.
    g.pose(x,.012,z,Vector3(0,yaw,0))
    g.tube(0,0,.066,.232,.004,.18,shade,S)
    for j in 4:
        var dx:float=(j-1.5)*.097
        g.tube(dx,0,-.118+abs(dx)*.449,.079,.005,.099,shade,S)
    g.pose()

func _cat_door(g:Geo,x:float,z:float,night:bool) -> void:
    # The little cut-out under the stall counter is too low for a burglar.
    # The same chipped ear silhouette returns at the central gap.
    var width:float=.491 if night else .347
    var top:float=.813 if night else .667
    g.shade(x,.024,z+.178,width*3.58,1.06,.86)
    if night:
        g.soft(x,.475,z-.044,1.408,.942,.159,"703737",S)
        g.soft(x,.323,z+.052,.915,.664,.064,BLACK,K)
        g.orb(x,.602,z+.061,.952,.499,.089,BLACK,K)
        g.box(x,.034,z+.129,1.058,.066,.441,"3e3444",M)
    for side in [-1.,1.]:
        var u:float=x+side*width
        g.box(u,top*.42,z+.107,.098,top*.812,.157,"bd8858",K)
        g.soft(x+side*width*.853,top-.04,z+.119,.112,.358,.168,"cb976b",K,Vector3(0,0,side*29.))
        g.cone(x+side*width*.705,top+.128,z+.058,.216,.259,.17,"734337",S,Vector3(0,0,-side*16.))
    g.soft(x,top+.104,z+.092,width*1.56,.114,.159,"dfac72",K)
    for j in range(3):
        g.box(x+width+.18+j*.071,.324+j*.032,z+.016,.034,.222,.033,"d39a73",S,Vector3(0,0,-19.))

func _alley_details(g:Geo) -> void:
    for side in [-1.,1.]:
        var x:float=side*8.24
        _cat_door(g,x,-7.319,true)
        _paw(g,x+side*.19,-6.394,side*16.,"917978")
        _paw(g,x-side*.113,-6.027,side*12.,"796673")
        # Pale scuffs at the narrow sides where the flower beds meet the lane.
        for j in range(3):
            g.box(side*(9.944-.102*j),.007,-2.86+.154*j,.038,.007,.794-.143*j,"5e6477",S,Vector3(0,side*8,0))
    _cat_door(g,.0,-1.792,false)
    _paw(g,.18,-1.093,176,"8d8493")
    _paw(g,-.068,-.748,184,"797686")
    # Folded bedding at the street end of the west planter, and a torn
    # cardboard shelter tucked into the corner of the east service roof.
    g.soft(-5.394,.856,1.062,1.522,.295,.876,"9b6442",S)
    g.soft(-5.394,1.009,1.048,1.453,.107,.812,"dfb683",S)
    g.soft(-5.394,1.061,1.027,1.29,.131,.679,"97303e",S)
    g.orb(-5.113,1.178,1.029,.713,.146,.437,"df704b",S)
    for j in 4:
        g.box(-5.9+.094*j,.929,1.513,.061,.354,.027,"ab3541" if j%2 else "d39063",S)
    g.soft(10.971,.559,2.739,1.584,1.076,.14,"a56645",S)
    _cat_door(g,10.955,2.823,true)
    _paw(g,10.12,3.321,-62.,"946b7d")
    _paw(g,9.787,3.257,-101.,"806172")

func _alley(g:Geo) -> void:
    # Outdoor food counter and tiled eaves, beyond the northern parapet.
    g.box(0,.27,-8.42,25.3,1.18,1.91,"3d2e40")
    g.box(0,.448,-7.50,25.3,.85,.138,"893626")
    g.box(0,.917,-7.54,25.3,.108,.227,"e89e57",M)
    for i in range(-10,11):
        g.box(i*1.22,.35,-7.42,.096,.854,.108,BARK)
    for i in range(4):
        var x:float=-9.54+6.31*i
        for dx in [-2.94,2.94]:
            g.box(x+dx,1.44,-8.06,.134,1.33,.123,CRIMSON)
        g.box(x,1.83,-8.04,6.29,.64,.13,"ffb342",L)
        g.box(x,1.81,-7.956,6.16,.56,.05,"441933")
        _tiles(g,x,2.22,-8.57,6.27,1.12)
        g.signboard(["鱼丸面","猫 巷 夜 市","冰 果 室","月 亮 客 栈"][i],x,1.81,-7.902,.465,["ffc77d","ffe6cc","96fff6","ffa6cb"][i])
        for dx in [-2.63,2.63]:_lantern(g,x+dx,1.31,-7.54,.52)
        for j in 4:
            _noodles(g,x-1.69+1.12*j,.895,-7.754,.85)
    for i in [-1.,1.]:
        var x:float=i*13.08
        g.box(x,.08,.41,.84,.74,15.72,enamel)
        g.box(x-i*.35,.51,.41,.131,.16,15.72,"7985ab",M)
        for j in range(12):
            g.box(x,.54,-6.69+j*1.294,.62,.13,1.26,wall)
        for z in [-5.37,5.52,8.05]:
            _lantern(g,x,.89,z)
    for i in [-1.,1.]:
        var x:float=i*13.72
        var col:String="ff3078" if i>0 else "40fff1"
        var z:float=1.83 if i>0 else -.22
        g.pose(x,2.08,z+.66,Vector3(-64,0,0))
        g.soft(0,0,0,1.52,5.8,.22,NIGHT)
        g.soft(0,0,.14,1.43,5.67,.096,col,N)
        g.soft(0,0,.217,1.26,5.51,.113,"45172f" if i>0 else "13254d",K)
        stage._cat(g,0,1.94,.295,1.05)
        for j in 4:
            g.signboard(("月亮客栈" if i>0 else "深夜鱼丸")[j],0,.735-j*.923,.29,.822,MARBLE)
        g.pose()
        g.light(x-i*.66,.85,z,2.86,6.8,col,.54)
    stage._lamp(Vector3(-8.8,1.4,-7.18),"ff6e22",3.8,5.)
    stage._lamp(Vector3(4.64,1.8,-7.24),JADE,2.87,4.6)
    for z in [-5.75,3.35]:
        for j in 3:
            g.box(-13.86,.51,z+.293*j,1.31,.071,.065,JADE,L)
    _tiles(g,-.03,.024,8.74,25.39,1.09)
    g.box(-.03,.066,8.266,25.34,.085,.106,"49e1cc",L)
    for x in [-11.64,-8.6,-2.63,.88,4.34,7.8,11.24]:
        _lantern(g,x,.06,9.4,.44)
    # Drain grilles set flush with the slate. No collision outside the plan.
    for x in [-11.9,11.78]:
        for z in [-3.91,3.44]:
            g.box(x,.002,z,.422,.004,1.23,NIGHT)
            for j in 8:g.box(x,.008,z-.532+j*.15,.372,.006,.054,"63718a",M)
    _alley_details(g)

# 14 • An ivory ballroom between the cathedral organ and the opera boxes.
func _blanket(g:Geo,x:float,y:float,z:float,w:float,d:float) -> void:
    # Stacked felt sleeves and a padded instrument case, all part of the
    # loose shelf contents rather than another obstacle in the corridor.
    g.soft(x,y+.216,z,w,.426,d,"433d51",S)
    for side in [-1.,1.]:
        g.soft(x+w*.377*side,y+.224,z,.065,.431,d+.015,"ad8052",M)
        g.box(x+side*.133,y+.233,z+d*.5,.047,.113,.133,GOLD,M)
    g.box(x,y+.229,z+d*.5+.068,.315,.076,.085,BLACK)
    for j in range(3):
        g.soft(x,y+.49+j*.122,z,w*.94,.138,d*.823,["466262","8c9e92","59736f"][j],0,Vector3(0,2.4*j,0))
    for j in 4:
        g.box(x,y+.811,z-.33*d+j*.197*d,w*.79,.022,.027,"899689",0,Vector3(0,4,0))

func _bumper(g:Geo,x:float,z:float,s:float) -> void:
    # The exposed end of each divider has padded corners. Old caster marks
    # on the floor, alongside numerous scratches in the brass end plates.
    g.soft(x,.358,z,.197,.662,.723,"4f625e")
    g.soft(x,.732,z,.24,.183,.761,"66736b")
    for dz in [-.228,.228]:
        g.box(x,.46,z+dz,.231,.746,.073,BRASS,M)
    for j in 4:
        g.box(x+.149*s,.739,z-.286+j*.152,.027,.097,.016,"302b33",S,Vector3(16,0,-3))

func _organ(g:Geo,x,z,w) -> void:
    g.box(x,.31,z,w,.94,1.47,enamel)
    g.box(x,.63,z+.728,w,.26,.144,"661931")
    g.box(x,.83,z+.683,w,.115,.281,BRASS,M)
    var n:int=ceili(w/.324)
    for j in n:
        var f:float=(j+.5)/n
        var u:float=x+w*(f-.5)
        var h:float=1.18+1.06*pow(abs(2*f-1.),1.31)
        g.tube(u,.81+h*.5,z,.287,h,.287,"c89762",M)
        g.tube(u,.808+h,z,.308,.087,.308,GOLD,S)
        g.tube(u,.859+h,z,.212,.035,.212,BLACK)
        g.box(u,1.21,z+.138,.167,.124,.021,NIGHT)
        g.box(u,1.108,z+.131,.176,.067,.028,BONE,M)
        g.tube(u,1.02,z,.32,.091,.32,BRASS,M)
    for s in [-1.,1.]:
        var u:float=x+w*s*.5
        g.box(u,1.47,z,.214,3.08,.997,"812c2c")
        g.box(u,2.93,z,.331,.228,1.18,BRASS,M)
        g.orb(u,3.19,z,.368,.398,.368,"ffca72",L)

func _harp(g:Geo,x,z,yaw) -> void:
    g.pose(x,.54,z,Vector3(0,yaw,0))
    g.orb(0,.016,0,1.91,.28,2.42,BRASS,M)
    g.orb(0,.11,0,1.72,.283,2.22,"602742",S)
    g.soft(0,.28,-.73,1.38,.19,.388,GOLD,M)
    g.soft(-.58,.28,0,.264,.321,2.04,GOLD,S,Vector3(0,2,0))
    g.soft(.06,.28,.02,.236,.337,2.35,BRASS,S,Vector3(0,-33,0))
    g.orb(-.586,.27,1.03,.37,.29,.37,BRASS,M)
    for i in 9:
        g.box(-.476+.12*i,.27,.147-i*.086,.031,.053,1.51-.167*i,BONE,L)
    g.pose()

func _concert(g:Geo) -> void:
    for j in 5:_organ(g,(j-2)*4.88,-8.19,4.88)
    for hand in [-1.,1.]:
        var x:float=hand*13.64
        g.box(x,.016,.39,1.73,.772,15.98,"5a102f")
        g.box(x-hand*.86,.38,.39,.108,.106,15.99,"fab45f",K)
        for i in 62:
            var z:float=-7.41+i*.255
            g.tube(x+hand*.684,.59,z,.712,.435,.368,"c52a38" if i%2 else "842037",S)
        for z in [-6.01,-2.91,.24,3.38,6.51]:
            g.tube(x,.99,z,1.48,.137,1.48,BRASS,S)
            g.tube(x,.51,z,1.17,.934,1.19,enamel)
            g.tube(x,1.11,z,1.27,.114,1.27,"9c2047",S)
            g.tube(x,1.21,z,.74,.086,.74,BRASS,M)
            for a in 7:
                var v:=Vector2.from_angle(a*TAU/7.)*.493
                g.orb(x+v.x,1.287,z+v.y,.223,.231,.223,"ffbc6a",N)
            g.gem(x,1.39,z,.611,.387,.611,BONE,S)
            g.light(x,1.485,z,2.16,2.16,"ff9e53",.37)
        _harp(g,x,-4.7,180 if hand<0 else 0)
        _harp(g,x,1.57,180 if hand>0 else 0)
    g.box(-.05,-.223,8.91,25.45,.483,1.54,"55152e")
    for z in [8.24,9.56]:g.box(-.05,.064,z,25.47,.117,.106,BRASS,S)
    for i in 34:
        var x:float=-12.48+i*.757
        _seat(g,x,0.,9.02,.667)
        g.orb(x,.212,8.28,.115,.124,.115,"ffc56f",N)
    for x in [-10.43,-3.84,3.84,10.43]:
        g.tube(x,.043,8.122,.69,.091,.382,BLACK,M)
        g.tube(x,.097,8.06,.524,.069,.227,"ffb451",N)
        g.light(x,.017,7.59,3.41,2.18,"ffbc64",.57)
    _bumper(g,-5.55,-3.18,-1.)
    _bumper(g,5.35,.84,1.)
    for x in [-10.,9.4]:
        stage._lamp(Vector3(x,2.2,-1.54),"ffc053",1.78,4.)
    stage._lamp(Vector3(-.45,2.38,-6.84),"fba253",1.82,4.72)

func _station_house(g:Geo,w,d) -> void:
    g.box(0,.7,0,w,1.4,d,"954525")
    g.box(0,.79,0,w+.066,.79,d+.056,"32999b",S)
    g.box(0,1.28,0,w+.129,.118,d+.12,MARBLE,S)
    for i in 6:g.box(-2.52+i,1.02,d*.51,.061,.77,.058,BLACK)
    g.soft(0,1.55,0,w+.16,.358,d+.12,"f8a357",S)
    for j in 4:
        g.box(0,1.767,-1.61+j*1.,w,.062,.068,"894224",S)
    g.soft(0,1.826,0,w-.52,.18,d-1.37,TEAL)
    g.signboard("EXPRESS",0,1.947,-.257,1.14,"ffebb9",TOP,0,.97,1)
    g.signboard("西  部  速  运",0,1.949,.591,.493,"ffe494",TOP)

# 15 • Raised highway through the red-rock badlands.
func _mesa(g:Geo,x,z,r,h,angle) -> void:
    var colors:=["7b3529","af4831","ce5b2e","8d3d32","e48546"]
    var steps:=[.11,.28,.56,.71,1.]
    var last:=0.
    for i in 5:
        var span:float=(steps[i]-last)*h
        var y:float=-.76+.5*(last+steps[i])*h
        var w:float=r*(1.-i*.092)
        if angle>0:
            g.gem(x,y,z,w*1.14,span+.07,w*1.079,colors[i],0,Vector3(0,angle,0))
        else:
            g.soft(x,y,z,w,span+.037,w*.88,colors[i],0,Vector3(0,angle,0))
            if i==4:g.soft(x,y+span*.5,z,w*.946,.112,w*.784,"d56c38",0,Vector3(0,angle,0))
        last=steps[i]
    g.gem(x-.24,h-.72,z-.18,.32,.21,.31,"e18645")
    g.gem(x+.19,h-.72,z+.17,.173,.19,.18,"eca65b")

func _cactus(g:Geo,x,y,z,s:=1.) -> void:
    g.tube(x,y+.875*s,z,.34*s,1.75*s,.34*s,"387652",S)
    g.orb(x,y+1.75*s,z,.341*s,.42*s,.346*s,"508552")
    for i in [-1.,1.]:
        var h:float=.91+i*.21
        g.tube(x+i*.223*s,y+.61*h*s,z,.26*s,.487*s,.26*s,"3d8357",0,SIDE)
        g.orb(x+i*.421*s,y+.66*h*s,z,.288*s,.34*s,.272*s,"36704d")
        g.tube(x+i*.433*s,y+1.03*h*s,z,.251*s,.72*h*s,.251*s,"35704d")
        g.orb(x+i*.433*s,y+1.39*h*s,z,.255*s,.322*s,.255*s,"62a05f")
    g.orb(x-.058*s,y+1.96*s,z,.13*s,.18*s,.13*s,"fd6886",S)

func _ravine(g:Geo) -> void:
    # Uneven sandstone stacks along the northern ravine wall.
    for j in 15:
        var x:float=-13.7+j*1.98
        var h:float=1.56+.44*cos(j*1.48)+.83*sin(.68*j)
        _mesa(g,x,-9.04,2.64+.26*cos(j*.9),h,(j%4)*16-24)
        if j%4==1:_cactus(g,x,h-.712,-8.91,.94)
    for hand in [-1.,1.]:
        var x:float=hand*13.94
        g.box(x,-.334,3.48,2.78,.649,3.51,"655553")
        g.box(x,-.006,3.48,2.78,.015,.086,"fbe0a3",S)
        for z in [1.913,5.047]:
            g.box(x,.095,z,2.78,.23,.215,"ffe1ae",S)
            for j in 4:g.box(x+(.96-j*.65),.11,z,.336,.221,.234,"c0442d")
        for i in 4:
            var z:float=-6.41+i*2.24
            _mesa(g,x,z,2.37,1.27+.92*cos(1.75*i),17-8*i)
        _cactus(g,x,1.48,-6.38,.912)
        _cactus(g,x,1.,.28,1.26)
        _mesa(g,x,7.96,2.6,1.92,27)
        _cactus(g,x,1.23,7.96,1.2)
        for i in range(6):
            g.box(hand*12.56,.189,-6.77+i*1.39,.193,.439,1.31,"f3dec1" if i%2 else "bd3031")
    for j in 18:
        var x:float=-13.53+j*1.63
        _mesa(g,x,9.91,1.95,.87+.48*cos(j*2.46),17+j*31)
    for j in 17:
        var x:float=-12.19+j*1.51
        g.box(x,.095,8.246,1.49,.39,.28,"c4a07f")
        g.box(x,.26,8.246,.77,.119,.301,"a43d2b")
        if j%3==0:g.box(x,.364,8.246,.26,.093,.125,"ff8e29",L)
    for x in [-10.16,10.08]:
        for j in range(6):g.box(x,.005,5.8+j*.278,3.1,.009,.085,"eaaf84",S)
    for x in [-11.68,-7.23,6.2]:
        g.box(x,.004,-3.95,.058,.008,4.61,"ecc593",S)
    g.box(-9.44,.005,-1.659,4.54,.009,.068,"edce9f",S)
    for j in range(4):g.box(-12.+j*.227,.007,-2.6,.121,.009,1.62,"e7a746",S)
    for x in [6.6,11.48]:
        stage._lamp(Vector3(x,2.7,-4.54),"ffd084",1.82,5.5)

# 16 • Art deco terminal, the last departure of the night.
func _clock(g:Geo,x,y,z,sz) -> void:
    g.pose(x,y,z,Vector3(-62,0,0))
    for a in [[0.,1.14,"a97338",M],[.08,1.038,"39252a",S],[.162,.97,"ffdfa2",L]]:
        g.tube(0,0,a[0],sz*a[1],.102,sz*a[1],a[2],a[3],FRONT)
    for i in 12:
        var v:Vector2=Vector2.from_angle(i*PI/6.)*sz*.395
        g.box(v.x,v.y,.23,.105*sz,.044*sz,.018,BLACK,K,Vector3(0,0,i*30))
    g.box(0,sz*.14,.276,.041*sz,.33*sz,.024,NIGHT,S)
    g.box(-.042*sz,.195*sz,.26,.04*sz,.407*sz,.026,"8a1f22",S,Vector3(0,0,12))
    g.tube(0,0,.297,.093*sz,.043,.093*sz,BLACK,S,FRONT)
    g.pose()

func _train(g:Geo) -> void:
    var x:=13.87
    # Along the east platform the train sits lower than the passenger deck.
    for j in 20:
        g.box(x,-.513,-7.52+j*.905,2.51,.25,.315,"63372e")
    for hand in [-1.,1.]:
        g.box(x+hand*.666,-.31,.56,.098,.167,18.77,GREY,M)
    g.soft(x,.41,-1.06,2.27,1.724,14.27,"10323f",S)
    g.soft(x,1.06,-1.03,2.34,1.35,14.26,"23626a",S)
    g.box(x,.623,-1.03,2.388,.144,14.29,"ffbd5c",S)
    g.soft(x,1.68,-1.03,2.31,.218,14.27,BRASS,M)
    for j in 10:
        var z:float=-7.7+j*1.326
        g.soft(x-1.155,1.23,z,.065,.71,.99,"ffcb69",L)
        g.soft(x-.996,1.139,z,.092,.716,.071,TEAL,S)
    g.soft(x,1.864,-2.58,2.18,.34,11.12,"244455",M)
    for j in 6:
        g.box(x-.764+j*.298,2.044,-2.56,.062,.092,11.05,"637785",M)
    for z in [-5.69,-1.9,1.52]:
        g.soft(x,2.15,z,1.59,.21,1.72,"39556a",M)
        for j in range(6):
            g.box(x,2.286,z-.64+j*.255,1.261,.072,.117,NIGHT,M)
    # Streamlined locomotive nose with split windscreen and twin headlamps.
    g.tube(x,.626,6.028,2.39,1.355,2.39,"17525f",S)
    for h in [.49,.67,1.25]:
        g.tube(x,h,6.092,2.419,.096,2.411,BRASS,M)
    g.tube(x,1.336,5.946,2.336,.253,2.327,"efc284",S)
    g.tube(x,1.501,5.93,2.184,.234,2.165,"177985",M)
    g.soft(x,1.992,4.257,2.16,1.167,2.586,"1f5265",S)
    g.soft(x,2.355,4.373,2.22,.399,2.318,BRASS,S)
    g.soft(x,2.516,4.293,2.138,.437,2.233,"123b4d",M)
    for s in [-1.,1.]:
        g.soft(x+s*.477,1.974,5.572,.815,.66,.131,NIGHT,M,Vector3(-15,0,0))
        g.soft(x+s*.477,2.017,5.647,.726,.56,.124,"8ee8f1",K,Vector3(-15,0,0))
        g.tube(x+s*.579,.924,7.01,.471,.255,.471,NIGHT,M,FRONT)
        g.tube(x+s*.579,.925,7.185,.331,.136,.331,"ffcd71",N,FRONT)
        g.light(x+s*.58,.18,7.637,1.73,3.57,"ffcc65",.78)
    g.signboard("00",x,2.762,4.29,1.06,BONE,TOP,0,1.,1)
    stage._lamp(Vector3(x,1.9,7.236),"ffaf51",2.5,4.15)

func _station(g:Geo) -> void:
    _train(g)
    # Ticket booths and brass-studded overhead departure board.
    g.box(0,.271,-8.47,25.33,1.438,2.026,enamel)
    g.box(0,1.01,-7.86,25.34,.18,.869,BRASS,M)
    for i in range(-5,6):
        var x:float=i*2.279
        g.soft(x,.632,-7.418,1.945,.619,.137,"77bbc0",S)
        g.box(x,.658,-7.345,.098,.62,.041,BRASS,M)
        for s in [-1.,1.]:
            g.box(x+s*.407,.68,-7.341,.086,.53,.046,"97c9cb",L,Vector3(0,0,-23))
        g.box(x,1.227,-8.153,1.967,.62,.37,"0f4649",S)
        for j in 5:g.box(x-.78+j*.387,1.231,-7.947,.269,.407,.063,"efb970",L)
    for i in range(-6,6):
        var x:float=(i+.5)*2.279
        g.tube(x,.92,-7.715,.341,1.913,.34,TEAL,M)
        for h in [.32,1.48,1.84]:
            g.tube(x,h,-7.715,.456,.143,.43,GOLD,S)
        g.orb(x,2.049,-7.715,.477,.493,.477,"fff3b6",N)
    g.box(0,1.32,-7.818,8.5,.917,.881,BRASS,M)
    g.box(0,1.373,-7.31,8.31,.774,.211,enamel,S)
    for hand in [-1.,1.]:
        g.signboard("午夜车站" if hand<0 else "末班直达",hand*2.408,1.369,-7.191,.566,MARBLE)
    _clock(g,0,1.87,-7.202,1.772)
    # Western platform canopy; glowing Art Deco fan ornaments.
    g.box(-13.79,.218,.41,2.104,1.28,16.76,enamel)
    for i in range(5):
        var z:float=-6.52+i*2.817
        g.box(-13.829,1.007,z,1.913,.376,2.676,"226168",S)
        for j in 5:
            var angle:float=(j-2)*16.33
            var dz:float=cos(deg_to_rad(angle))*.552
            var dx:float=sin(deg_to_rad(angle))*.592
            g.soft(-13.832+dx,1.234,z+dz-.36,.123,.15,1.112,BRASS,M,Vector3(0,angle,0))
        g.tube(-13.829,1.334,z-.396,.73,.231,.72,"18303c",S)
        g.tube(-13.829,1.46,z-.396,.51,.12,.51,"ffd26f",N)
    _clock(g,-13.68,1.31,6.588,1.57)
    for j in range(8):
        var x:float=-11.8+j*3.193
        g.soft(x,-.174,9.126,2.876,.582,1.208,"31545b",S)
        g.soft(x,.091,9.122,2.91,.104,1.278,BRASS,S)
        for k in 3:_suitcase(g,x-.893+k*.912,.123,9.097,.774,.94,j+k)
    for x in [-8.17,-2.24,3.69,9.62]:
        g.box(x,.123,8.232,4.63,.129,.116,"ffe098",L)
    stage._lamp(Vector3(-4.3,1.89,-7.1),"ffcf72",1.66,3.79)

