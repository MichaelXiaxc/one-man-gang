extends SceneTree
const Sim=preload("res://sim.gd")
const Director=preload("res://scene.gd")
const Routes=preload("res://routes.gd")
var view
var shots=0
var fails=[]
func _initialize():run.call_deferred()
func save(s,name,cinema=false):
	var file="cast_%02d_%s"%[s.level,name]
	var photo=s.photo()
	for i in 2:
		view.show_frame(photo if cinema else s,s.tick/60.,0.,false,0.,Vector2.ZERO,cinema)
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review4/"+file+".png"))
	print(file," tick ",s.tick)
	shots+=1
func run():
	view=Director.new()
	root.add_child(view)
	for n in [13,14,15,16,1,2,3,4,5,6,7,8,9,10,11,12]:
		if OS.get_cmdline_user_args().has("short") and n<13:break
		var test=Routes.new()
		test.recording=true
		if not test.solve(n):
			fails.append([n,test.errors])
			continue
		var tapes=[]
		for j in test.plans.size():
			var s=Sim.new(n,tapes)
			var final=j==test.plans.size()-1
			view.set_case(s)
			var recorded=[]
			for command in test.plans[j]:
				if n>=15 and command.toss:
					await save(s,"toss_%d"%j)
				s.step(command)
				if s.tick%15==0:view.show_frame(s,s.tick/60.)
				if not final:continue
				if n in [1,2,4,5,6,9]:
					if n==1 and s.tick==133 or n!=1 and s.items.loot.owner>=0 and "active" not in recorded:
						await save(s,"active")
						recorded.append("active")
				if not s.devices.is_empty() and s.devices.back().kind=="pulse" and s.tick==s.devices.back().start+12:await save(s,"pulse")
				if n>=13:
					if s.tick in {13:[185,325,397,454],14:[631,870,1424],15:[493,541,555,590],16:[205,658,718,776,833,858]}[n]:
						await save(s,"at_%d"%s.tick)
					if n==13 and s.show.cat_ready and "ready" not in recorded:
						await save(s,"ready")
						recorded.append("ready")
					if n>=15 and s.show.catch_tick>=0 and not "rolling" in recorded:
						await save(s,"rolling",true)
						recorded.append("rolling")
			tapes.append(s.tape)
			if final:
				if s.won and s.photo()==test.s.photo():print("PASS level ",n," tick ",s.tick," special ",s.report().special)
				else:fails.append([n,s.tick])
	print("Rendered ",shots," frames, failures ",fails)
	quit(int(not fails.is_empty()))
