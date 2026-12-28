extends SceneTree
# Repack the approved cells onto the original 100 px character scale.
func _initialize():
	var sheet=Image.load_from_file("res://source/combat70.png")
	var w=sheet.get_width()
	var h=sheet.get_height()
	var cuts=[0.,.25,.5,.75,1.]
	for i in 12:
		if i==8: cuts=[0.,.235,.487,.747,1.]
		var x=roundi(w*cuts[i%4])
		var right=roundi(w*cuts[i%4+1])
		var im=sheet.get_region(Rect2i(x+2,floori(i/4.)*int(h/3.)+5,right-x-4,int(h/3.)-10))
		for y in im.get_height():
			for j in im.get_width():
				if im.get_pixel(j,y).a<.51: im.set_pixel(j,y,Color.TRANSPARENT)
		im=im.get_region(im.get_used_rect())
		var height=[92,84,92,87,93,99,106,92,108,89,82,121][i]
		im.resize(roundi(float(im.get_width())*height/im.get_height()),height,Image.INTERPOLATE_LANCZOS)
		for y in height:
			for j in im.get_width():
				var c=im.get_pixel(j,y)
				im.set_pixel(j,y,Color(snappedf(c.r,.035),snappedf(c.g,.035),snappedf(c.b,.035),1) if c.a>.53 else Color.TRANSPARENT)
		if im.save_png("res://art/p%d.png"%(31+i))!=OK:
			quit(1)
			return
	quit()
