extends SceneTree
func _initialize():
	var path=ProjectSettings.globalize_path("res://../review4/")
	var imgs=OS.get_cmdline_user_args()
	var cols=3
	var w=500
	var h=281
	var sheet=Image.create(w*cols,h*ceili(float(imgs.size())/cols),false,Image.FORMAT_RGB8)
	for i in imgs.size():
		var img=Image.load_from_file(path+imgs[i]+".png")
		if not img:continue
		img.resize(w,h,Image.INTERPOLATE_LANCZOS)
		img.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(img,Rect2i(0,0,w,h),Vector2i(i%cols*w,(i/cols)*h))
	sheet.save_png(path+"cast_sheet.png")
	quit()
