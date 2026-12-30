extends SceneTree
## Street input-only verification. Sim state is never written from the tests.
const Sim=preload("res://sim.gd")
const Routes=preload("res://routes.gd")
var failures=[]
var frames_checked=0
func _initialize():
	var first=Routes.new()
	first.recording=true
	if _check(first.solve(1),"base route"):
		_replays(first)
		_branch(first.old)
		_contest(first.old)
		_interrupted_handoff(first.old)
	_six()
	_capture()
	_dash()
	_missed_delivery()
	_crowd()
	_early()
	_mail()
	_clock()
	_double_duty()
	_no_helper()
	print("Checked %d frames | failures %d"%[frames_checked,failures.size()])
	quit(0 if failures.is_empty() else 1)
func _check(ok, reason:String) -> bool:
	if not ok and not failures.has(reason):
		failures.append(reason)
		printerr("FAIL | ",reason)
	return ok


func _log(start:int, description:String) -> void:
	if start == failures.size():
		print("PASS | ",description)


func _events(s,tag:String) -> Array:
	var hits = []
	for e in s.events:
		if e.tag == tag:
			hits.append(e)
	return hits


func _has_delivery_tape(s,id:int,stamp:int) -> bool:
	var tape = s.tapes[id] if id<s.tapes.size() else s.tape
	return stamp>=0 and stamp<tape.size() and tape[stamp].use and tape[stamp].target=="deliver"


func _integrity(s, keys:Array, name:String) -> bool:
	# A pickup must link the actor and item in both directions. Only the
	# museum's installed copy and the truck's safe have non-person owners.
	frames_checked += 1
	var why := ""
	if s.items.keys()!=keys or not s.items.has("loot"):
		why = "item list changed"
	var held := {}
	for a in s.actors:
		if a.hand == "":
			continue
		if held.has(a.hand) or not s.items.has(a.hand) or s.items[a.hand].owner!=a.id:
			why = "duplicate or orphaned item in hand of #%d" % (a.id+1)
		held[a.hand] = a.id
	for key in s.items:
		var o = s.items[key]
		if o.owner>=0:
			if held.get(key,-1)!=o.owner or o.air!=0 or o.p.distance_to(s.actors[o.owner].p)>.001:
				why = "invalid holder of %s" % key
		elif o.owner==-2:
			if key!="copy" or not s.swap_done:
				why = "unexpected installed item"
		elif o.owner==-3:
			if key!="loot" or not s.car.loaded or o.p!=s.car.p:
				why = "invalid vehicle cargo"
		elif o.owner!=-1 or not o.p.is_finite() or not Sim.BOUND.has_point(o.p):
			why = "invalid loose item %s" % key
	if why!="":
		return _check(false,"%s tick %d %s" % [name,s.tick,why])
	return true


func _replays(first) -> void:
	var start = failures.size()
	var tapes = first.old
	var original = tapes.duplicate(true)
	var frames = []
	for iteration in 10:
		var s = Sim.new(1,tapes)
		var keys = s.items.keys()
		for c in first.plans.back():
			s.step(c)
			if not _integrity(s,keys,"replay %d" % (iteration+1)):
				break
			if iteration==0:
				frames.append(s.photo())
			elif not _check(s.tick<=frames.size() and s.photo()==frames[s.tick-1],"replay %d differs at tick %d" % [iteration+1,s.tick]):
				break
		_check(s.events==first.s.events and s.report()==first.s.report() and s.won,"replay result %d" % (iteration+1))
		_check(tapes==original,"replay changed old tapes")
	_log(start,"10 identical replays | %d full snapshots/run + events, ownership, report" % frames.size())


func _branch(tapes) -> void:
	var start = failures.size()
	var original = tapes.duplicate(true)
	var idle = Sim.new(1,tapes)
	for k in 500:
		idle.step(Sim.command())
	_check(idle.actors[1].caught and not idle.won and idle.items.loot.owner==-1,"no intervention should lose")
	var rescue = Routes.new()
	rescue.s = Sim.new(1,tapes)
	rescue.save_fox()
	_check(rescue.s.guard.blocked and rescue.s.won and rescue.s.winner==1,"cart intervention should save fox")
	# Interrupt the recorded plate-holder before the shutters clear.
	var door = Routes.new()
	door.s = Sim.new(1,tapes)
	door.walk(7.65,1.9,true)
	door.walk(7.65,1.32,true)
	door.wait(maxi(0,142-door.s.tick))
	door.push()
	door.wait(260)
	_check(door.s.crashes==1 and door.s.actors[1].off and not door.s.won and door.s.items.loot.owner==-1,"struck rabbit should block replayed fox at gate")
	_check(not _events(door.s,"diverge").is_empty(),"missing first divergence notice")
	# Same tapes, but knock the loaded fox down after blocking the guard.
	var backup = Routes.new()
	backup.s = Sim.new(1,tapes)
	backup.walk(-5.05,3.55)
	backup.push()
	backup.walk(-4.5,.25)
	backup.wait(maxi(0,252-backup.s.tick))
	_check(backup.s.items.loot.owner==1,"fox must be carrying before the shove")
	backup.push()
	_check(backup.s.crashes==1 and backup.s.actors[1].fallen>0 and backup.s.items.loot.owner==-1 and backup.s.actors[1].hand=="","collision forces a real drop")
	backup.use_key()
	_check(backup.s.items.loot.owner==2 and backup.s.me().hand=="loot","backup can retrieve dropped register")
	backup.walk(-4.5,3.55)
	backup.wait(maxi(0,tapes[1].size()+10-backup.s.tick))
	_check(not backup.s.won and _events(backup.s,"handoff").is_empty() and backup.s.nearest(backup.s.me())=="deliver","old E cannot transfer to the new holder")
	backup.deliver()
	_check(backup.s.won and backup.s.winner==2 and backup.s.actors[1].fallen==0 and backup.s.report().crashes==1,"recovered teammate and backup delivery")
	_check(tapes==original,"branch altered existing commands")
	_log(start,"same tapes | idle: caught | cart: fox wins | hit rabbit: door blocks | hit fox: backup wins")


func _contest(tapes) -> void:
	var start = failures.size()
	var s = Sim.new(1,tapes)
	var keys = s.items.keys()
	var raced = false
	# Mirror the fox's raw controls for the active player, frame for frame.
	for cmd in tapes[1]:
		if cmd.use and cmd.target=="loot":
			raced = s.nearest(s.me())=="loot" and s.nearest(s.actors[1])=="loot"
		s.step(cmd)
		if not _integrity(s,keys,"contest") or raced:
			break
	_check(raced and s.items.loot.owner==1 and s.me().hand=="" and _events(s,"take").size()==1,"simultaneous pickup is unique, ordered by actor ID")
	_log(start,"simultaneous E on one register | 1 owner, 1 pickup")


func _interrupted_handoff(tapes) -> void:
	var start = failures.size()
	var r = Routes.new()
	r.s = Sim.new(1,tapes)
	r.walk(-5.05,3.55)
	r.push()
	r.walk(-5.05,6.15)
	r.walk(-6.93,6.15)
	r.wait(tapes[1].size()-1-r.s.tick)
	_check(r.s.nearest(r.s.actors[1])=="deliver","recorded holder ready for handoff")
	# At this exact tick the fox presses E, then the shark knocks it down.
	# Scoring must wait for all same-step collisions to resolve.
	r.push()
	var attempts = _events(r.s,"handoff")
	_check(attempts.size()==1 and r.s.crashes==1 and r.s.actors[1].fallen>0 and r.s.items.loot.owner==-1,"same-frame interruption dropped register")
	_check(not r.s.won and _events(r.s,"win").is_empty(),"same-tick possession loss must veto delivery")
	r.use_key()
	r.walk(-7.7,6.15)
	r.deliver()
	_check(r.s.won and r.s.winner==2 and _events(r.s,"handoff").size()==2 and _events(r.s,"win").size()==1,"only new owner's E counts after interruption")
	_log(start,"same-frame shove cancels recorded E | recovery and second request give one win")


func _six() -> void:
	var start = failures.size()
	var r = Routes.new()
	var success = r.solve(1,3)
	_check(success and r.s.actors.size()==6 and r.s.winner==1 and r.s.items.loot.owner==1 and r.s.report().count==6,"six live actors and remote victory")
	_log(start,"6 actors | recorded fox wins, current player #%02d" % (r.s.me().id+1))


func _capture() -> void:
	var start = failures.size()
	var r = Routes.new()
	r.begin(1)
	r.on_pad(r.s.pads[0])
	r.runner()
	var caught = _events(r.s,"caught")
	_check(caught.size()==1 and r.s.me().caught and r.s.me().zone and r.s.tape.size()==caught[0].t+1,"capture frame retained, spectating does not record")
	var attempts = _events(r.s,"handoff")
	_check(attempts.size()==1 and caught.size()==1 and attempts[0].t==caught[0].t and _events(r.s,"win").is_empty(),"intercepted E can only emit handoff and caught")
	_check(not r.s.won and r.s.me().p.distance_to(Sim.VAN)<=.95 and _has_delivery_tape(r.s,1,r.s.tape.size()-1),"guard blocked attempted E in range, preserving its target")
	var before = r.s.tape.duplicate(true)
	for k in 20:
		r.frame(Sim.command(Vector2.RIGHT,true,k==0,true,k==1,k==2))
	_check(r.s.tape==before,"post-capture controls entered tape")
	r.rewind()
	r.save_fox()
	_check(r.s.won and r.s.winner==1 and r.s.me().p.distance_to(Sim.VAN)>6,"rescue after spectator E/F/space")
	_check(r.s.tick==before.size() and r.s.tapes[1]==before and _has_delivery_tape(r.s,1,r.s.tick-1),"rescued fox must win on the exact original E frame")
	_log(start,"guard intercepts E | spectator commands ignored | cart saves the delivery on the same recorded frame")


func _dash() -> void:
	var start = failures.size()
	for toss in [false,true]:
		var r = Routes.new()
		r.begin(1)
		r.on_pad(r.s.pads[0])
		r.walk(-4.5,-4.83)
		r.use_key()
		r.walk(-4.5,3.7)
		_check(r.s.me().dash,"runner enters dash")
		_check(not r.s.at_van(r.s.me()) and r.s.nearest(r.s.me())!="deliver","no early delivery prompt")
		if toss:
			r.frame(Sim.command(Vector2.ZERO,false,false,false,true))
			r.wait(150)
			var bag = r.s.items.loot
			_check(not r.s.won and r.s.winner<0 and bag.owner==-1 and bag.air==0 and bag.p.distance_to(Sim.VAN)<=.95 and r.s.me().p.distance_to(Sim.VAN)>3.,"throwing the register into the van must not complete the case")
		else:
			r.use_key()
			_check(not r.s.won and not r.s.me().dash and r.s.me().hand=="" and r.s.items.loot.owner==-1 and r.s.tape.back().target=="drop","E during sprint drops the item")
	_log(start,"premature E drops loot | F lands inside the van radius without a win")


func _missed_delivery() -> void:
	var start = failures.size()
	var r = Routes.new()
	r.begin(1)
	r.on_pad(r.s.pads[0])
	r.walk(-4.5,-4.83)
	r.use_key()
	r.walk(-4.5,3.7)
	# A held key, without a fresh edge, must not fire at the edge of the zone.
	for k in 125:
		r.frame(Sim.command(Vector2.ZERO,false,false,true))
	_check(r.s.at_van(r.s.me()) and not r.s.won and not r.s.me().caught and r.s.me().hand=="loot","arrival and held E must not count as a fresh delivery")
	r.rewind()
	r.walk(-5.05,3.55)
	r.push()
	r.walk(-8.0,6.25)
	r.wait(505)
	var fox = r.s.actors[1]
	_check(not r.s.won and r.s.guard.blocked and r.s.items.loot.owner==1 and r.s.at_van(fox) and r.s.nearest(fox)=="deliver","saved fox without a recorded E must keep waiting")
	_check(r.s.at_van(r.s.me()) and not r.s.me().escaped and r.s.nearest(r.s.me())!="deliver","empty-handed partner standing at the van cannot deliver")
	r.use_key()
	r.wait(60)
	_check(not r.s.won and r.s.me().escaped and r.s.items.loot.owner==1 and _events(r.s,"handoff").is_empty() and _events(r.s,"win").is_empty(),"other person's E only exits, never delivers")
	_log(start,"arrival, held E, blocked guard, and bystander's E cannot replace the carrier's E")

func _crowd():
	var r=Routes.new()
	var start=failures.size()
	var ok=r.solve(1,9)
	_check(ok and r.s.actors.size()==12 and r.s.winner==1 and r.s.tick==r.old[1].size(),"12-person run")
	_log(start,"12 actors | exact same rescued delivery at tick %d"%r.s.tick)

func _early():
	var start=failures.size()
	for level in range(1,Sim.TOTAL+1):
		var r=Routes.new()
		r.recording=true
		_check(r.solve(level),"solve %d"%level)
		var tapes=[]
		for j in r.plans.size():
			var s=Sim.new(level,tapes)
			var last=j==r.plans.size()-1
			var keys=s.items.keys()
			for i in r.plans[j].size():
				var c=r.plans[j][i]
				var ending=last and i==r.plans[j].size()-1
				if ending:
					var a=s.actors[r.s.winner]
					var button=c if r.s.winner==s.me().id else tapes[a.id][s.tick]
					_check(button.use and s.can_deliver(a) and s.nearest(a)=="deliver","only eligible E %d"%level)
				s.step(c)
				_check(s.won==ending,"no premature completion %d/%d"%( [level,j] ))
				if not _integrity(s,keys,"L%d"%level):break
			tapes.append(s.tape.duplicate(true))
			if not last:
				for i in 260:s.step(Sim.command())
				_check(not s.won,"unplanned win idle after tape %d/%d"%[level,j])
	_log(start,"16 cases | all intermediate attempts and 260 extra idle frames each | no unintended win")

func _mail():
	var start=failures.size()
	var r=Routes.new()
	r.begin(4)
	r.go(9.22,4.95)
	r.go(9.22,-5.1)
	r.go(5.14,-5.1)
	r.use_key()
	r.go(9.22,-5.1)
	r.go(9.22,2.75)
	_check(r.s.me().hand=="loot" and r.s.me().p.y<0.,"reverse postal belt blocked")
	r.go(9.22,-1.65)
	r.go(-3.85,-1.65)
	r.go(-3.85,-.58)
	r.look(Vector2.DOWN)
	r.use_key()
	var dropped=r.s.items.loot.p
	r.rewind()
	r.go(-3.85,.58)
	r.until(r.old[0].size()+5)
	r.use_key()
	var dist=dropped.distance_to(r.s.me().p)
	_check(dist<1.38 and r.s.me().hand=="" and r.s.items.loot.owner==-1 and r.s.items.loot.p.y<0.,"no pickup through postal fence")
	_log(start,"postal belt cannot be reversed | drop-to-picker distance %.3fm blocked by net"%dist)

func _clock():
	var r=Routes.new()
	r.begin(11)
	r.go(10.51,4.68)
	r.go(10.51,.48)
	r.go(3.2,.48)
	r.go(-10.53,.48)
	r.go(-10.53,-5.25)
	r.go(-6.28,-5.25)
	r.use_key()
	r.go(-1.14,-5.25)
	r.go(-1.14,-2.77)
	r.look(Vector2.DOWN)
	var origin=r.s.me().p
	r.toss()
	r.wait(40)
	var end=r.s.items.loot.p
	r.rewind()
	r.go(-1.14,2.59)
	r.until(r.old[0].size()+5)
	if r.s.me().hand=="":r.use_key()
	r.street()
	if _check(r.s.won and r.s.actors.size()==2 and r.s.passes==1 and not r.s.report().special and end.y>2.22,"speedrun across both nets"):
		print("PASS | clock across two nets with one F | start ",origin," landed ",end," | won ",r.s.won," crew ",r.s.actors.size()," passes ",r.s.passes," special ",r.s.report().special," tick ",r.s.tick)

func _double_duty():
	# First thief opens the west door, runs to the case, then back to let the second out.
	var r=Routes.new()
	r.begin(5)
	r.go(-10.95,3.14)
	r.go(-10.95,-4.94)
	r.go(-9.35,-4.94)
	r.use_key()
	while r.s.tick<207:r.frame(Sim.command(Vector2.ZERO,false,false,true))
	r.go(-9.35,-6.15)
	r.go(.94,-6.15)
	r.go(.94,3.62)
	r.go(4.75,3.62)
	r.use_key()
	var opens=r.s.tick
	for i in 37:r.frame(Sim.command(Vector2.ZERO,false,false,true))
	r.go(.94,3.62)
	r.go(.94,-6.15)
	r.go(-9.35,-6.15)
	r.go(-9.35,-4.94)
	r.fix_switch()
	r.go(.98,2.74)
	r.go(.98,-2.)
	r.wait_gate(0)
	r.go(4.44,-2.)
	r.go(4.44,-4.87)
	r.until(opens+10)
	var sealed=r.s.gates[0].v<=.01
	r.use_key()
	r.go(4.44,-2.)
	r.wait_gate(0)
	r.go(.98,-2.)
	r.go(.98,3.37)
	r.street()
	if _check(r.s.won and r.s.actors.size()==2 and r.s.winner==1 and sealed and not r.s.report().special and r.s.passes==0 and r.errors.is_empty(),"dual switch route"):
		print("PASS | two-person jewelry | locked in ",sealed," east switch ",opens," winner ",r.s.winner," tick ",r.s.tick," special ",r.s.report().special)

func _no_helper():
	var start=failures.size()
	for lv in [5,6,8]:
		var route=Routes.new()
		route.recording=true
		route.solve(lv)
		var s=Sim.new(lv,[route.old[0]] if lv==5 else [])
		var script=route.plans[1] if lv==5 else route.plans.back()
		for c in script:s.step(c)
		_check(not s.won and s.items.loot.owner==-1 and not s.car.loaded,"locked goods without helper %d"%lv)
		if lv==5:_check(not _events(s,"denied").is_empty(),"east-lock refusal")
		if lv==8:_check(not s.broken and s.car.p.x<0.,"bridge blocks solo driver")
		if lv==6:_check(not s.swap_done and s.gates[0].v<.72,"solo gallery worker blocked")
	_log(start,"without helper | diamond refused, swap blocked, bridge blocks vehicle")
