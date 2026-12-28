extends SceneTree
# Only visit the title, village and first dialogue. Never accept a quest or save.
func tap(key: Key) -> void:
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=key
		event.pressed=down
		Input.parse_input_event(event)
	Input.flush_buffered_events()

func _initialize() -> void:
	await process_frame
	var game=load("res://game/village.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	await process_frame
	if not game.get("mode")=="title":
		push_error("Title did not load")
		quit(1)
		return
	tap(KEY_ENTER)
	for frame in 8: await physics_frame
	if game.mode!="play" or not game.motor.is_on_floor():
		push_error("Could not enter the village")
		quit(1)
		return
	print("Village loaded at ",game.hero)
	tap(KEY_E)
	await process_frame
	if game.mode!="talk" or game.npc!=2:
		push_error("First conversation unavailable")
		quit(1)
		return
	tap(KEY_ESCAPE)
	await process_frame
	print("First conversation closed, mode = ",game.mode)
	quit(0 if game.mode=="play" else 1)
