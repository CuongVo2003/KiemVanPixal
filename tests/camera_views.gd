extends SceneTree
# Capture the same locations from each preset without running combat between takes.
func _initialize():
	await process_frame
	var game=load("res://game/village.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.start()
	game.opening=0.
	for area in ["village","bridge","arena","south","west"]:
		game.hero={"village":Vector2(-2.92,.44),"bridge":Vector2(3,0),"arena":Vector2(9.1,0),"south":Vector2(7.,3.9),"west":Vector2(-12.4,-3.22)}[area]
		game.focus=game.hero
		game.ai="windup" if area=="arena" else "idle"
		game.quest=1 if area=="arena" else 0
		game.timer=.32
		for view in 4:
			game.cam.select_view(view,true)
			game.show_scene(0)
			game.ui.queue_redraw()
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			if img.save_png("res://build/%s-%d.png"%[area,view+1])!=OK:
				quit(1)
				return
	game.sounds.brook.stop()
	for i in 12: await process_frame
	quit()