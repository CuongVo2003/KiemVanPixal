extends SceneTree
# Anchor the face to the same axis even when ribbons widen the silhouette.
func _initialize() -> void:
	var sheet:=Image.load_from_file("res://source/meditation80.png")
	var half:=sheet.get_size()/2
	for i in 4:
		var cell:=sheet.get_region(Rect2i(Vector2i(i%2,i/2)*half,half))
		for y in half.y:
			for x in half.x:
				if cell.get_pixel(x,y).a<.51: cell.set_pixel(x,y,Color.TRANSPARENT)
		var box:=cell.get_used_rect()
		var h: int=[77,69,70,71][i]
		var factor:=float(h)/box.size.y
		var frame:=cell.get_region(box)
		frame.resize(roundi(box.size.x*factor),h,Image.INTERPOLATE_LANCZOS)
		var aligned:=Image.create(104,h,false,Image.FORMAT_RGBA8)
		var pivot: float=[.522,.483,.503,.487][i]
		aligned.blit_rect(frame,Rect2i(Vector2i.ZERO,frame.get_size()),Vector2i(52-roundi((half.x*pivot-box.position.x)*factor),0))
		for y in h:
			for x in 104:
				var c:=aligned.get_pixel(x,y)
				aligned.set_pixel(x,y,Color(snappedf(c.r,.035),snappedf(c.g,.035),snappedf(c.b,.035),1) if c.a>.53 else Color.TRANSPARENT)
		if aligned.save_png("res://art/p%d.png"%(43+i))!=OK:
			quit(1)
			return
	quit()
