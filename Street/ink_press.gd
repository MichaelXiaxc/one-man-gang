extends Control
## Two-colour press, paper, type and shared drawing tools. The artwork is drawn
## in the project's 1600 x 900 canvas, including under viewport scaling.
const Sim = preload("res://sim.gd")
const Book = preload("res://lineup.gd")
const NIGHT = Color("090f20")
const INK = Color("111c30")
const BLUE = Color("1c3047")
const PAPER = Color("fff1cf")
const CREAM = Color("f0dfbb")
const CHALK = Color("fff7e8")
const MUTED = Color("b7c3cb")
const GOLD = Color("ffd054")
const RED = Color("fa513c")
const SEAL = Color("c43325")
const MINT = Color("72e6cc")
const FADE = Color("08142bb0")
const BLACK = Color("080e1a")
const BROWN = Color("78512f")
const SHADOW = Color("050c1a8e")
const CENTER = 1
const RIGHT = 2
const PAD = {"E":"A","F":"X","SPACE":"B","R":"Y","SHIFT":"RT","Q":"LT","Z":"LB","T":"RB","ESC":"B","ENTER":"A","TAB":"X","V":"Y"}
const PAD_INK = {"A":Color("87d995"),"X":Color("75b5ff"),"Y":GOLD,"B":Color("ff8166")}
var g
var main
var heavy
var title
var hand
var cond
var mono
var serif
var _stack: Array[Transform2D]=[Transform2D.IDENTITY]
var _fades={}
var _grain: Texture2D
var _dots: Texture2D
var _cover_dots: Texture2D
var _still_cache={}

func _face(names:Array,weight=500):
    var f=SystemFont.new()
    f.font_names=PackedStringArray(names)
    f.font_weight=weight
    f.allow_system_fallback=true
    return f

func _start_press(game):
    g=game
    main=_face(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans SC","Noto Sans CJK SC","PingFang SC"])
    heavy=_face(["Noto Sans SC","Noto Sans CJK SC","Microsoft YaHei","PingFang SC","SimHei"],900)
    hand=_face(["KaiTi","STKaiti","Kaiti SC","Noto Serif SC","SimSun"],700)
    serif=_face(["Noto Serif SC","Noto Serif CJK SC","STZhongsong","SimSun"],900)
    title=FontVariation.new()
    title.base_font=heavy
    title.variation_embolden=.09
    title.variation_transform=Transform2D(Vector2(1.,0.),Vector2(-.09,1.),Vector2.ZERO)
    cond=_face(["Impact","Bahnschrift","Arial Black","DejaVu Sans Condensed"],800)
    mono=_face(["Consolas","Menlo","Courier New","DejaVu Sans Mono"],700)
    anchor_right=1.
    anchor_bottom=1.
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
    # Small, seamless textures. No screen copies, post-processing or
    # per-frame random noise; flecks stay attached to the printed sheet.
    var rng=RandomNumberGenerator.new()
    rng.seed=58314497
    var grain=Image.create_empty(192,192,false,Image.FORMAT_RGBA8)
    for y in 192:
        for x in 192:
            var a=rng.randf()
            if a<.35:continue
            var value=1. if a>.68 else .08
            grain.set_pixel(x,y,Color(value,value,value,rng.randf_range(.08,.68)))
    _grain=ImageTexture.create_from_image(grain)
    var dots=Image.create_empty(12,12,false,Image.FORMAT_RGBA8)
    for y in 12:
        for x in 12:
            var d=Vector2(x+.5,y+.5)
            var r=minf(d.distance_to(Vector2(3,3)),d.distance_to(Vector2(9,9)))
            dots.set_pixel(x,y,Color(1.,1.,1.,1.-smoothstep(1.55,2.45,r)))
    _dots=ImageTexture.create_from_image(dots)
    var strip=Image.create_empty(540,12,false,Image.FORMAT_RGBA8)
    for y in 12:
        for x in 540:
            var c=dots.get_pixel(x%12,y)
            c.a*=1.-smoothstep(45.,524.,x)
            strip.set_pixel(x,y,c)
    _cover_dots=ImageTexture.create_from_image(strip)

func _still(n:int):
    if _still_cache.has(n):return _still_cache[n]
    var path="res://stills/%02d.jpg"%n
    var tex=null
    if ResourceLoader.exists(path):tex=load(path)
    elif FileAccess.file_exists(path):
        var img=Image.load_from_file(path)
        if img and not img.is_empty():tex=ImageTexture.create_from_image(img)
    if _still_cache.size()>=4:_still_cache.erase(_still_cache.keys()[0])
    _still_cache[n]=tex
    return tex

func ink(c:Color,a:float)->Color:
    return Color(c,c.a*clampf(a,0.,1.))

func push(x:float,y:float,angle:float=0.,sx:float=1.,sy:float=1.,shear:float=0.):
    var t=Transform2D(angle,Vector2(x,y))
    t.y+=t.x*shear
    t.x*=sx
    t.y*=sy
    t=_stack.back()*t
    _stack.append(t)
    draw_set_transform_matrix(t)

func pop():
    _stack.pop_back()
    draw_set_transform_matrix(_stack.back())

func rect(x,y,w,h,c):
    if w>0. and h>0.:draw_rect(Rect2(x,y,w,h),c)

func edge(x,y,w,h,c,t=2.):
    draw_rect(Rect2(x,y,w,h),c,false,t,true)

func line(x,y,u,v,c,w=2.):
    var t=_stack.back()
    var zoom=t.x.length()
    if zoom>1.6:
        draw_set_transform_matrix(Transform2D.IDENTITY)
        draw_line(t*Vector2(x,y),t*Vector2(u,v),c,w*zoom,true)
        draw_set_transform_matrix(t)
    else:
        draw_line(Vector2(x,y),Vector2(u,v),c,w,true)

func dash(x,y,u,v,c,w=1.5,step=7.):
    draw_dashed_line(Vector2(x,y),Vector2(u,v),c,w,step,true,true)

func dot(x,y,r,c):
    if r<=0.:return
    # Godot expands the AA fringe with the transform. Project large marks
    # once in canvas space so the same eyes look crisp at 20 and 200 px.
    var t=_stack.back()
    var sx=t.x.length()
    var sy=t.y.length()
    if maxf(sx,sy)<1.4:
        draw_circle(Vector2(x,y),r,c,true,-1.,true)
        return
    var centre=t*Vector2(x,y)
    draw_set_transform_matrix(Transform2D.IDENTITY)
    if absf(sx-sy)<.05:
        draw_circle(centre,r*sx,c,true,-1.,true)
    else:
        var contour=PackedVector2Array()
        var n=clampi(ceili(PI*sqrt(maxf(sx,sy)*r)*2.6),14,80)
        for i in n:
            var v=Vector2.from_angle(TAU*i/n)*r
            contour.append(centre+t.x*v.x+t.y*v.y)
        draw_colored_polygon(contour,c)
        contour.append(contour[0])
        draw_polyline(contour,c,.81,true)
    draw_set_transform_matrix(t)

func ring(x,y,r,c,w=2.,a=0.,b=TAU):
    if r>0. and b>a:draw_arc(Vector2(x,y),r,a,b,maxi(9,mini(140,ceili((b-a)*r*.42*_stack.back().x.length()))),c,w,true)

func pts(coords:Array):
    var shape=PackedVector2Array()
    for i in range(0,coords.size()-1,2):
        shape.append(Vector2(coords[i],coords[i+1]))
    return shape

func shape(coords:Array,c:Color):
    var t=_stack.back()
    if t.x.length()>1.6:
        var path=t*pts(coords)
        draw_set_transform_matrix(Transform2D.IDENTITY)
        draw_colored_polygon(path,c)
        path.append(path[0])
        draw_polyline(path,c,.73,true)
        draw_set_transform_matrix(t)
    else:
        draw_colored_polygon(pts(coords),c)

func stroke(coords:Array,c:Color,w=2.,rounded=true):
    var path=pts(coords)
    var t=_stack.back()
    var zoom=t.x.length()
    if zoom>1.6:
        draw_set_transform_matrix(Transform2D.IDENTITY)
        draw_polyline(t*path,c,w*zoom,true)
        draw_set_transform_matrix(t)
    else:
        draw_polyline(path,c,w,true)
    if rounded:
        dot(path[0].x,path[0].y,w*.48,c)
        dot(path[-1].x,path[-1].y,w*.48,c)

func slab(x,y,w,h,c,sk=9.):
    shape([x+sk,y,x+w,y,x+w-sk,y+h,x,y+h],c)

func cut(x,y,w,h,c,s=5.):
    shape([x+s,y,x+w-s,y,x+w,y+s,x+w,y+h-s,x+w-s,y+h,x+s,y+h,x,y+h-s,x,y+s],c)

func grain(x,y,w,h,alpha=.09):
    draw_texture_rect(_grain,Rect2(x,y,w,h),true,Color(1.,1.,1.,alpha))

func dots(x,y,w,h,c):
    draw_texture_rect(_dots,Rect2(x,y,w,h),true,c)

func fade(x,y,w,h,c,dir=0):
    # Solid edge is left, top, right or bottom respectively.
    if not _fades.has(dir):
        var tex=GradientTexture2D.new()
        tex.gradient=Gradient.new()
        tex.gradient.offsets=PackedFloat32Array([0.,.2,.5,.79,1.])
        tex.gradient.colors=PackedColorArray([Color.WHITE,Color(1.,1.,1.,.94),Color(1.,1.,1.,.68),Color(1.,1.,1.,.18),Color(1.,1.,1.,0.)])
        tex.width=256 if dir%2==0 else 4
        tex.height=4 if dir%2==0 else 256
        tex.fill_from=Vector2.ZERO if dir<2 else Vector2.ONE
        tex.fill_to=tex.fill_from+[Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP][dir]
        _fades[dir]=tex
    var grad=_fades[dir]
    draw_texture_rect_region(grad,Rect2(x,y,w,h),Rect2(1.,1.,grad.width-2.,grad.height-2.),c)

func txt(s,x,y,sz=24,col=CHALK,f=null,align=0,outline=0,border=INK):
    if not f:f=heavy
    var width=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    var base=Vector2(roundf(x-width*align*.5),roundf(y+(f.get_ascent(sz)-f.get_descent(sz))*.5))
    if outline>0: draw_string_outline(f,base,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,outline,border)
    draw_string(f,base,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
    return width

func fit(s,x,y,limit,sz=22,col=CHALK,f=null,align=0):
    if not f:f=heavy
    var wide=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
    if wide>limit:sz=maxi(12,floori(sz*limit/wide))
    return txt(s,x,y,sz,col,f,align)

func lettering(s,x,y,sz,col,f,space=2.,align=0):
    var advances=[]
    var w=-space
    for ch in s:
        var amount=f.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+space
        advances.append(amount)
        w+=amount
    var cursor=x-w*align*.5
    for i in s.length():
        txt(s[i],cursor,y,sz,col,f)
        cursor+=advances[i]
    return w

func star(x,y,r,c,rot=0.,outline=false):
    var poly=PackedVector2Array()
    for k in 10:
        poly.append(Vector2(x,y)+Vector2.from_angle(rot+k*PI/5.-PI/2.)*r*(1. if k%2==0 else .48))
    if outline:
        poly.append(poly[0])
        draw_polyline(poly,c,1.8,true)
    else:
        draw_colored_polygon(poly,c)
        poly.append(poly[0])
        draw_polyline(poly,c,.9,true)

func glint(x,y,r,c):
    shape([x-r,y,x-.19*r,y-.15*r,x,y-r*1.2,x+.18*r,y-.14*r,x+r,y,x+.18*r,y+.14*r,x,y+r*1.2,x-.18*r,y+.15*r],c)

func dotscreen(x,y,w,h,c,dir=0):
    dots(x,y,w,h,c)
    fade(x,y,w,h,INK,dir)

func ticket(x,y,w,h,c,stub=0.,radius=7.):
    var path=PackedVector2Array()
    var end=x+w-stub
    var mid=y+h*.5
    var r=radius
    path.append(Vector2(x,y))
    if stub>0:
        for i in 11:path.append(Vector2(end,y)+Vector2.from_angle(PI-i*PI*.1)*r)
    path.append(Vector2(x+w,y))
    for i in 13:path.append(Vector2(x+w,mid)+Vector2.from_angle(-PI*.5-i*PI/12.)*r)
    path.append(Vector2(x+w,y+h))
    if stub>0:
        for i in 11:path.append(Vector2(end,y+h)+Vector2.from_angle(-i*PI*.1)*r)
    path.append(Vector2(x,y+h))
    for i in 13:path.append(Vector2(x,mid)+Vector2.from_angle(PI*.5-i*PI/12.)*r)
    draw_colored_polygon(path,c)
    path.append(path[0])
    draw_polyline(path,c,.85,true)

func tape_strip(x,y,w,a=-.15):
    push(x,y,a)
    var h=14.
    var path=PackedVector2Array()
    for side in [-1,1]:
        for i in 11:
            path.append(Vector2(side*(w*.5-(i%2)*3.),side*(h-i*2.*h/10.)))
    draw_colored_polygon(path,Color("ecd4a7b3"))
    line(-w*.46,-h+3,w*.47,-h+3,Color("fff3cc54"),1.)
    line(-w*.48,h-2,w*.49,h-2,Color("705b4733"),1.)
    grain(-w*.48,-h,w*.96,h*2.,.18)
    pop()

func codebar(x,y,w,h,col):
    var u=0.
    for i in 200:
        var step=.9+3.1*pow(absf(sin(i*38.27)),3.)
        if u+step>w:break
        rect(x+u,y,step,h,col)
        u+=step+1.6+(i%5)*.31

func key_name(label,gamepad=""):
    if not g.pad_mode:return label
    return gamepad if gamepad!="" else PAD.get(label,label)

func key_width(label,h=30.,gamepad=""):
    var s=key_name(label,gamepad)
    if g.pad_mode and PAD_INK.has(s):return h
    if s=="START":return h*1.23
    return h*(1.08 if s.length()==1 else .5+.415*s.length())

func key(label,x,y,col=PAPER,h=30.,filled=false,gamepad="",base=INK):
    var s=key_name(label,gamepad)
    var width=key_width(label,h,gamepad)
    var fg=base if filled else col
    if g.pad_mode and PAD_INK.has(s):
        dot(x,y+1.2,h*.53,INK)
        dot(x,y,h*.46,PAD_INK[s])
        txt(s,x,y,h*.66,INK,heavy,CENTER)
        return width
    var top=y-h*.5
    var left=x-width*.5
    if filled:
        cut(left,top+2.,width,h,ink(base,.64),h*.14)
        cut(left,top,width,h,col,h*.14)
    else:
        var k=h*.12
        var path=pts([left+k,top,left+width-k,top,left+width,top+k,left+width,top+h-k,left+width-k,top+h,left+k,top+h,left,top+h-k,left,top+k,left+k,top])
        draw_polyline(path,col,1.8,true)
        line(left+k+1.,top+h-3.3,left+width-k-1.,top+h-3.3,ink(col,.65),1.)
    if s=="START":
        for i in [-1,0,1]:line(x-h*.23,y+i*h*.15,x+h*.23,y+i*h*.15,fg,2.1)
    elif s in ["LEFT","RIGHT","DOWN","UP"]:
        var rotation={"LEFT":PI,"RIGHT":0.,"DOWN":PI*.5,"UP":-PI*.5}[s]
        push(x,y,rotation,h/30.,h/30.)
        stroke([-8,0,8,0],fg,2.5)
        stroke([2,-6,8,0,2,6],fg,2.5)
        pop()
    else:
        txt(s,x,y-(.6 if filled else 1.5),roundi(h*(.72 if s.length()<3 else .61)),fg,mono,CENTER)
    return width

func money(value):
    var s=str(value)
    var out=""
    for i in s.length():
        if i>0 and (s.length()-i)%3==0:out+=","
        out+=s[i]
    return "$"+out

