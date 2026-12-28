extends SceneTree
# Same pixel grid and colour quantization as pixels.gd. Keep the six original cells.
func _initialize():
	var sheet=Image.load_from_file("res://source/traversal.png")
	for i in 6:
		var im=sheet.get_region(Rect2i(i%3*512,floori(i/3.)*512,512,512))
		for y in im.get_height():
			for x in im.get_width():
				if im.get_pixel(x,y).a<.45: im.set_pixel(x,y,Color.TRANSPARENT)
		im=im.get_region(im.get_used_rect())
		var h=[108,98,108,68,86,70][i]
		im.resize(roundi(float(im.get_width())*h/im.get_height()),h,Image.INTERPOLATE_LANCZOS)
		for x in im.get_width():
			for y in im.get_height():
				var c=im.get_pixel(x,y)
				im.set_pixel(x,y,Color(snappedf(c.r,.035),snappedf(c.g,.035),snappedf(c.b,.035),1) if c.a>.53 else Color.TRANSPARENT)
		if im.save_png("res://art/p%d.png"%(25+i))!=OK:
			quit(1)
			return
	quit()
