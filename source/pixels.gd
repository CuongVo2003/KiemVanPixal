extends SceneTree
# Import the keyed Sprite Forge poses onto a consistent logical pixel lattice.
func _initialize():
	var heights = [100,92,90,77,88,86,88,87,74,86,109,69,100,67,72,79,70,100,97,94,97,100,97,94,97]
	for i in heights.size():
		var path = "castGrid/idle-%s" % (i+1) if i < 4 else "posesGrid/idle-%s" % (i-3)
		if i>=13: path="wolf/idle-%s" % (i-12)
		if i>=17: path="vertical/idle-%s" % (i-16)
		var im = Image.load_from_file("res://source/"+path+".png")
		im = im.get_region(im.get_used_rect())
		im.resize(roundi(float(im.get_width())*heights[i]/im.get_height()), heights[i],Image.INTERPOLATE_LANCZOS)
		for x in im.get_width():
			for y in im.get_height():
				var c = im.get_pixel(x,y)
				im.set_pixel(x,y,Color(snappedf(c.r,.035),snappedf(c.g,.035),snappedf(c.b,.035),1) if c.a>.53 else Color.TRANSPARENT)
		im.save_png("res://art/p%s.png"%i)
		print(i," ",im.get_size())
	for j in range(1,5):
		var src=Image.load_from_file("res://source/marketsGrid/idle-%d.png"%j)
		src=src.get_region(src.get_used_rect())
		var h=[204,86,152,108][j-1]
		src.resize(roundi(h*float(src.get_width())/src.get_height()),h,Image.INTERPOLATE_LANCZOS)
		src.save_png("res://art/market%d.png"%j)
	quit()