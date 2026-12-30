extends SceneTree
## Input-only changes in position, direction, timing and choice of props.
## No frame of game state or tape is patched and no artwork is read for hit testing.
const Sim=preload("res://sim.gd")
const Routes=preload("res://routes.gd")
var errors=0
func test(ok,label):
    print("PASS " if ok else "FAIL ",label)
    if not ok:errors+=1
func _initialize():
    for direction in [-1,1]:
        cat_alley(direction)
    for x in [-5.35,.81]:
        second_window(x)
    gallery()
    gong()
    throw_range()
    print("Discovery failures ",errors)
    quit(int(errors>0))

func cat_alley(side):
    var r=Routes.new()
    r.begin(13)
    var x=-3.58 if side==1 else -2.33
    r.go(x,2.06)
    r.go(x,-1.)
    r.use_key()
    r.hold_until(164)
    r.go(x,2.06)
    r.go(-7.55,2.06)
    r.go(-7.55,-3.8)
    r.rewind()
    r.go(x,2.06)
    r.go(x,-1.)
    r.until(101)
    r.use_key()
    r.wait(34)
    r.go(-5.7,-4.9)
    r.until(303)
    r.go(-1.68,-4.9)
    r.wait(63)
    r.rewind()
    r.push_up(8.25,4.42)
    r.until(275)
    r.go(-2.25*side,3.67)
    r.wait(10)
    r.rewind()
    var point=5.47*side
    r.go(point,3.18)
    for k in 550:
        if r.s.show.cat_ready:break
        r.wait(1)
    var cat=r.s.items.loot.p
    if r.s.show.cat_ready:
        r.use_key()
        r.street()
    test(r.s.won and signf(cat.x)==side and r.errors.is_empty(),"13 | launch x=%s, cat meets actual catcher at %s, tick=%d, cat=%d"%[x,cat,r.s.tick,r.s.show.cat])

func second_window(x):
    var r=Routes.new()
    r.begin(15)
    r.go(x,.31)
    r.use_key()
    r.hold_until(211)
    r.go(-1.2,5.6)
    r.use_key()
    r.go(-5.85,2.)
    r.look(Vector2.LEFT)
    r.until(510)
    r.toss()
    r.go(-5.7,.11)
    r.rewind()
    r.go(x,.31)
    r.until(95)
    r.use_key()
    r.wait(34)
    var actual=r.s.me().p.x
    r.go(.42,-3.15)
    r.look(Vector2.DOWN)
    r.until(535)
    r.toss()
    r.wait(40)
    r.rewind()
    r.go(x,.31)
    r.until(152)
    r.use_key()
    r.wait(34)
    r.go(-9.1,-4.32)
    r.use_key()
    r.go(-3.67,-3.16)
    r.look(Vector2.RIGHT)
    r.until(478)
    r.toss()
    r.wait(47)
    r.rewind()
    r.go(5.97,7.06)
    r.look(Vector2.UP)
    r.until(311)
    r.push()
    r.wait(43)
    r.rewind()
    r.dispatch(9.12,3.48,483)
    test(r.s.won and r.s.show.rolling and absf(actual-x)<.13 and r.s.show.vaults==2 and r.errors.is_empty(),"15 | new vault x=%s, actual x=%.2f, moving catch=%s, win=%s, errors=%s"%[x,actual,r.s.show.rolling,r.s.won,r.errors])

func gallery():
    var r=Routes.new()
    r.begin(6)
    r.go(2.75,4.52)
    r.use_key()
    r.go(3.5,-.89)
    var before=r.s.eye_blocked
    r.go(-2.8,-.89)
    var far=r.s.eye_blocked and r.s.eye_end.x< -2.6
    r.go(-2.8,1.86)
    r.wait(16)
    test(before and far and not r.s.eye_blocked and r.s.gates[0].v<.72,"06 | canvas blocks at both ends of a 6.3 m walk and reveals beam when carried away")

func gong():
    var r=Routes.new()
    r.begin(7)
    r.go(6.96,5.55)
    r.go(6.96,3.65)
    r.use_key()
    r.go(6.96,1.38)
    r.go(-8.19,1.32)
    r.look(Vector2.UP)
    r.toss()
    r.wait(43)
    test(r.s.devices[0].lit and r.s.items.cart.src<0 and r.s.devices[0].src==0,"07 | cone sounds bass gong with trolley untouched and no assigned target")

func throw_range():
    var distances=[]
    for moving in [false,true]:
        var r=Routes.new()
        r.begin(7)
        r.go(6.96,5.55)
        r.go(6.96,3.65)
        r.use_key()
        r.go(6.96,5.8)
        r.look(Vector2.LEFT)
        var x=r.s.me().p.x
        r.frame(Sim.command(Vector2.LEFT if moving else Vector2.ZERO,moving,false,false,true))
        r.wait(37)
        distances.append(x-r.s.items.cone.p.x)
    test(distances[1]>distances[0]+.5,"07 | standstill vs moving throw, metres %s"%[distances])
