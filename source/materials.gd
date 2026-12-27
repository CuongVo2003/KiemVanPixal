extends SceneTree
# Import the 3 material sheets as cropped samplers, keeping mips isolated.
func _initialize():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/tiles"))
	var sheets={"ground":["earth","turf","paving","moss"],"joinery":["door","lattice","cloud","masonry"],"surfaces":["timber","tile","lime","slate"]}
	for sheet in sheets:
		var im=Image.load_from_file("res://source/"+sheet+".png")
		for i in 4:
			var key=sheets[sheet][i]
			var rect=Rect2i((i%2)*627+3,(i/2)*627+3,621,621)
			if key=="tile": rect=Rect2i(659,9,548,571)
			if key=="cloud": rect=Rect2i(5,656,616,198)
			var sample=im.get_region(rect)
			var n=128 if key in ["door","lattice","cloud"] else 192
			sample.resize(n,n/3 if key=="cloud" else n,Image.INTERPOLATE_LANCZOS)
			sample.save_png("res://art/tiles/"+key+".png")
	for i in 4:
		var im=Image.load_from_file("res://source/understory/idle-%d.png"%(i+1))
		im=im.get_region(im.get_used_rect())
		var w=[90,88,100,120][i]
		im.resize(w,roundi(float(im.get_height())*w/im.get_width()),Image.INTERPOLATE_LANCZOS)
		im.save_png("res://art/tiles/plant%d.png"%i)
	quit()