extends RefCounted
## A film-only camera. Compose an editable track from the actual places
## where people met, never from a predetermined route or a level number.
## Store centres in world space, not rotations: scrubbing backwards must
## give the same view as watching a shot at full speed.
const Sim=preload("res://sim.gd")
const WEIGHTS={"save":1.42,"cart":.83,"caught":1.02,"crash":1.03,"smash":1.,
    "shatter":.86,"power":.83,"cat":.78,"pass":1.17,"shutter":.83,
    "prism":.79,"spring":.75,"splash":.64,"boost":.59,"throw":.84,"take":.89}
var track=PackedVector3Array()
var stamp=-1

func _compose(events,frames,t,last,won):
    var f=frames[mini(t>>1,frames.size()-1)]
    var o=f.items.loot
    var cargo=o.p
    if o.owner<0 and o.get("height",.0)>.8:
        cargo.y-=clampf((o.height-.8)*.65,0.,1.98)
    var weight=.0
    var power=.0
    var p=Vector2.ZERO
    var spread=.0
    for e in events:
        var delta=t-e.t
        if delta>82:continue
        if delta< -56:break
        var fade=1.-smoothstep(6.,82. if delta>=0 else 56.,absf(float(delta)))
        var gain=e.gain*fade
        var focal=e.p
        if e.carry:
            # Follow the actual arc across a catch instead of waiting on
            # the thrower and jumping to the other side on impact.
            focal+=((cargo-focal)*.84).limit_length(4.)
        elif e.tag=="save":
            focal=focal.lerp(f.guard.p,.18)
        elif e.id>=0 and e.id<f.actors.size():
            focal+=((f.actors[e.id].p-focal)*.42).limit_length(1.6)
        p+=focal*gain
        power=maxf(gain,power)
        weight+=gain
        spread+=gain*focal.length_squared()
    var z=.0
    if weight>.0001:
        p/=weight
        # Widely separated simultaneous actions need the whole stage.
        var variance=maxf(.0,spread/weight-p.length_squared())
        z=(.805-.635*smoothstep(2.5,31.,variance))*clampf(power/.902,.0,1.)
        z*=smoothstep(39.,89.,t)
    var centre=p*z
    if won:
        var final=smoothstep(float(last)-117.,float(last)-16.,t)
        var target=cargo.lerp(Sim.VAN,.154*smoothstep(float(last)-62.,float(last)-16.,t))
        centre=centre.lerp(target,final)
        z=lerpf(z,1.,final)
    return Vector3(centre.x,centre.y,z)

func _smooth(values,radius):
    var result=PackedVector3Array()
    var end=values.size()-1
    var sum=Vector3.ZERO
    for i in range(-radius,radius+1):sum+=values[clampi(i,0,end)]
    var scale=1./(radius*2+1)
    for i in values.size():
        result.append(sum*scale)
        sum-=values[maxi(0,i-radius)]
        sum+=values[mini(end,i+radius+1)]
    return result

func load_track(s,frames):
    stamp=s.get_instance_id()
    # Keep the lens at a fixed 30 Hz even on prints that also expose
    # an extra odd frame for a single-tick event.
    var film=[]
    for f in frames:
        if not (f.tick&1) or f.tick==s.tick:film.append(f)
    var cues=[]
    var prior={}
    for e in s.events:
        if not WEIGHTS.has(e.tag):continue
        var item=e.tag in ["throw","take"]
        var loot=item and e.text=="loot"
        var prev=prior.get(e.tag)
        var same_station=prev!=null and e.t-prev.t<24 and e.p.distance_to(prev.p)<2.89 and e.tag not in ["pass","save"]
        if same_station or (item and not loot and e.tag!="throw"):continue
        prior[e.tag]=e
        var h=film[clampi((e.t+1)>>1,0,film.size()-1)]
        var follow=loot or e.tag in ["spring","pass","cat","splash","prism"] and e.p.distance_to(h.items.loot.p)<2.14
        var value=WEIGHTS[e.tag]
        if item and not loot:value=.56
        if e.tag=="pass" and not follow:value=.72
        cues.append({"t":e.t,"p":e.p,"id":e.id,"tag":e.tag,"carry":follow,"gain":value})
    var raw=PackedVector3Array()
    for t in range(0,s.tick+3,2):raw.append(_compose(cues,film,t,s.tick,s.won))
    track=_smooth(_smooth(raw,7),6)

func pose(s,film,at):
    if stamp!=s.get_instance_id():load_track(s,film)
    var i=clampf(at*.5,0.,float(track.size()-1))
    var k=floori(i)
    var point=track[k].lerp(track[mini(k+1,track.size()-1)],i-k)
    var z=clampf(point.z,.0,1.)
    if z<.001:return [.0,Vector2.ZERO]
    return [z,Vector2(point.x,point.y)/z]
