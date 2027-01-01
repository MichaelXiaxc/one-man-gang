extends RefCounted
## Map a gamepad to the same button edges as the keyboard. The only thing
## remembered in a tape is the resulting action. Hardware never enters a replay.
var device=-1
var axes=Vector2.ZERO
var aim=Vector2.ZERO
var held={}
var bindings={}
var repeat_key=0
var repeat_after=0.
var tilting=false
var pointing=false
var mouse_hold=false

const DPAD={
    JOY_BUTTON_DPAD_UP:KEY_UP, JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
    JOY_BUTTON_DPAD_LEFT:KEY_LEFT, JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT
}
const PLAY={
    JOY_BUTTON_A:KEY_E, JOY_BUTTON_X:KEY_F, JOY_BUTTON_B:KEY_SPACE,
    JOY_BUTTON_Y:KEY_R, JOY_BUTTON_LEFT_SHOULDER:KEY_Z, JOY_BUTTON_RIGHT_SHOULDER:KEY_T,
    JOY_BUTTON_START:KEY_ESCAPE, JOY_BUTTON_BACK:KEY_ESCAPE,
    JOY_BUTTON_LEFT_STICK:KEY_SHIFT
}
const MENU={
    JOY_BUTTON_A:KEY_ENTER, JOY_BUTTON_B:KEY_ESCAPE, JOY_BUTTON_X:KEY_TAB,
    JOY_BUTTON_START:KEY_ESCAPE, JOY_BUTTON_BACK:KEY_ESCAPE
}
const FILM={
    JOY_BUTTON_A:KEY_SPACE, JOY_BUTTON_B:KEY_ESCAPE, JOY_BUTTON_X:KEY_V,
    JOY_BUTTON_Y:KEY_R, JOY_BUTTON_START:KEY_ENTER, JOY_BUTTON_BACK:KEY_ESCAPE,
    JOY_BUTTON_RIGHT_STICK:KEY_Q,
    JOY_BUTTON_LEFT_SHOULDER:KEY_LEFT, JOY_BUTTON_RIGHT_SHOULDER:KEY_RIGHT
}

func release_pointer():
    pointing=false
    mouse_hold=false

func clear():
    axes=Vector2.ZERO
    aim=Vector2.ZERO
    held.clear()
    bindings.clear()
    repeat_key=0
    tilting=false
    release_pointer()

func engaged():
    return not held.is_empty() or axes.length()>.27 or aim.length()>.3

func leave_menu():
    # Shoulder buttons bound to a menu direction must not continue moving
    # a burglar when the same physical button means restart on the set.
    for btn in bindings.keys():
        if btn in DPAD:continue
        var key=bindings[btn]
        bindings.erase(btn)
        if not bindings.values().has(key):held.erase(key)
    repeat_key=0

func _axis_to_key(v:Vector2)->int:
    if absf(v.x)>absf(v.y):return KEY_RIGHT if v.x>0. else KEY_LEFT
    return KEY_DOWN if v.y>0. else KEY_UP

func direction(value:Vector2)->Vector2:
    # Mechanical octants have wide flats so a held axis does not slowly
    # slide a player off a narrow pier. The diagonal transition remains smooth.
    if value.length()<.22:return Vector2.ZERO
    var v=value.normalized()
    var theta=v.angle()
    var snap=snappedf(theta,PI/4)
    if absf(theta-snap)<.178:v=Vector2.from_angle(snap).snapped(Vector2.ONE*.000001)
    return v*minf(1.,(value.length()-.22)/.57)

func event(e,mode:String)->Array:
    var play=mode=="play"
    var key=0
    var down=false
    if e is InputEventJoypadButton:
        device=e.device
        var btn=e.button_index
        down=e.pressed
        if down:
            var map=PLAY if play else (FILM if mode=="movie" else MENU)
            key=DPAD.get(btn,map.get(btn,0))
            if mode=="pause":
                if btn==JOY_BUTTON_LEFT_SHOULDER:key=KEY_Z
                if btn==JOY_BUTTON_RIGHT_SHOULDER:key=KEY_T
            if mode=="intro" and btn in [JOY_BUTTON_B,JOY_BUTTON_START]:key=KEY_ENTER
            if mode=="rewind" and btn==JOY_BUTTON_Y:key=KEY_R
            if mode=="win" and btn==JOY_BUTTON_A:key=KEY_ENTER
            if mode=="cases" and btn==JOY_BUTTON_Y:key=KEY_F
            if mode=="cases" and btn==JOY_BUTTON_LEFT_SHOULDER:key=KEY_LEFT
            if mode=="cases" and btn==JOY_BUTTON_RIGHT_SHOULDER:key=KEY_RIGHT
            bindings[btn]=key
        else:
            key=bindings.get(btn,0)
            bindings.erase(btn)
        if key==0:return []
        if down:held[key]=true
        else:held.erase(key)
        if btn in DPAD:
            if down:
                repeat_key=key
                repeat_after=.38
            elif key==repeat_key:repeat_key=0
        return [key,down]
    if not (e is InputEventJoypadMotion):return []
    if device!=-1 and e.device!=device and absf(e.axis_value)<.38:return []
    if absf(e.axis_value)>.26:device=e.device
    match e.axis:
        JOY_AXIS_LEFT_X:axes.x=e.axis_value
        JOY_AXIS_LEFT_Y:axes.y=e.axis_value
        JOY_AXIS_RIGHT_X:aim.x=e.axis_value
        JOY_AXIS_RIGHT_Y:aim.y=e.axis_value
        JOY_AXIS_TRIGGER_RIGHT,JOY_AXIS_TRIGGER_LEFT:
            key=KEY_SHIFT if e.axis==JOY_AXIS_TRIGGER_RIGHT else KEY_Q
            if e.axis_value>.47:held[key]=true
            elif e.axis_value<.27:held.erase(key)
            return []
        _:return []
    if e.axis not in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:return []
    if tilting and axes.length()<.36:
        tilting=false
        repeat_key=0
    if tilting and not play and axes.length()>.62 and repeat_key:
        var next=_axis_to_key(axes)
        var opposite=(next in [KEY_LEFT,KEY_RIGHT])==(repeat_key in [KEY_LEFT,KEY_RIGHT])
        if next!=repeat_key and (opposite or absf(absf(axes.x)-absf(axes.y))>.168):
            repeat_key=next
            repeat_after=.39
            return [repeat_key,true]
    if not tilting and axes.length()>.62:
        tilting=true
        if not play:
            repeat_key=_axis_to_key(axes)
            repeat_after=.39
            return [repeat_key,true]
    return []

func repeat(dt:float,mode:String)->int:
    if not repeat_key or mode not in ["menu","cases","report","settings","pause","end"]:return 0
    repeat_after-=dt
    if repeat_after>0.:return 0
    repeat_after=.145
    return repeat_key

func shake(tag:String):
    if device<0 or not Input.get_connected_joypads().has(device):return
    match tag:
        "take","drop","switch","boost":Input.start_joy_vibration(device,.14,.0,.052)
        "throw","cart","pass":Input.start_joy_vibration(device,.26,.15,.084)
        "crash","smash","caught":Input.start_joy_vibration(device,.36,.49,.12)
        "win":Input.start_joy_vibration(device,.41,.22,.23)
        "rewind":Input.start_joy_vibration(device,.25,.06,.27)
