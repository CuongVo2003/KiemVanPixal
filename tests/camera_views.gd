extends SceneTree
# Capture the same locations from each preset without running combat between takes.
func _initialize():
	await process_frame
	var game=load("res://game/village.tscn").instantiate()
	game.demo.append("camera_views")
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	await physics_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(game.QA_DIR))
	game.start()
	game.opening=0.
	var route=game.village.route
	var locations={
		"village":Vector3(-2.92,0,.44),"bridge":Vector3(3,game.Village.deck(3.),0),
		"arena":Vector3(9.1,0,0),"south":Vector3(7.,0,3.9),"west":Vector3(-12.4,0,-3.22),
		"quay":Vector3(1.94,route.LOW,4.4),"below":Vector3(1.94,route.LOW,0),
		"slope":Vector3(1.94,route.ramp_y(-5.8),-5.8),"court":Vector3(-.32,route.HIGH,-11.36),
		"stairs":Vector3(-1.,route.HIGH*.5,-4.55),"steps":Vector3(-1.4,route.LOW*.5,4.45),
		"mouth":Vector3(1.94,route.LOW,-2.35),
		"jump":game.crossing.WEST,"shelf":game.crossing.EAST,"ladder":game.crossing.FOOT,
		"climb":game.crossing.FOOT,"flight":game.crossing.WEST,"lock":Vector3(7.75,0,.12)
	}
	for area in locations:
		game.crossing.reset(game.motor)
		game.hero=locations[area]
		game.motor.advance(Vector3.ZERO,1./60.)
		if area in ["climb","flight"]:
			game.crossing.begin(game)
			for i in (47 if area=="climb" else 31): game.crossing.advance(game,1./60.,-1.)
		game.combat.locked=area=="lock"
		game.focus=game.hero.lerp(game.enemy,.47) if game.combat.locked else game.hero
		game.ai="windup" if area=="arena" else ("hunt" if area=="lock" else "idle")
		game.quest=1 if area in ["arena","lock"] else 0
		game.timer=.32
		for view in 4:
			if "quick" in OS.get_cmdline_user_args() and view!=3: continue
			if "quick" in OS.get_cmdline_user_args() and area in ["west","south","mouth","quay","steps","stairs"]: continue
			game.cam.select_view(view,true)
			game.show_scene(0)
			game.ui.queue_redraw()
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			if img.save_png(game.QA_DIR+"%s-%d.png"%[area,view+1])!=OK:
				quit(1)
				return
	game.sounds.brook.stop()
	for i in 12: await process_frame
	quit()
