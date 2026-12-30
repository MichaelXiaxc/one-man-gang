extends SceneTree
const Sim=preload("res://sim.gd")
const Scene=preload("res://scene.gd")
func _initialize():run.call_deferred()
func run():
	var view=Scene.new()
	root.add_child(view)
	for n in range(1,17):
		var s=Sim.new(n)
		view.set_case(s)
		for tick in 4:
			view.show_frame(s,tick*.025)
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../review4/cast_map_%02d.png"%n))
		print("Rendered ",n)
	quit()


