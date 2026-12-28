extends "res://tests/forest_test.gd"

func isolate() -> void:
	g=current_scene
	g.save_game.AUTO="res://build/trail-qa-auto.json"
	g.save_game.MANUAL="res://build/trail-qa-hand.json"

func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	change_scene_to_file("res://game/campaign/campaign.tscn")
	await scene_changed
	isolate()
	await frames()
	await run_trail()
	print("Trail checks ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func click(at:Vector2) -> void:
	var motion:=InputEventMouseMotion.new()
	motion.position=at
	root.push_input(motion,true)
	for press in [true,false]:
		var e:=InputEventMouseButton.new()
		e.position=at
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=press
		root.push_input(e,true)

func walk(x:float,z:float) -> void:
	check(walk_to(x,z),"reach "+str(Vector2(x,z)))
	await frames()

func run_trail() -> void:
	var atlas=g.atlas
	var clock:float=g.village.state.clock
	click(Vector2(1410,997))
	await frames()
	check(g.mode=="atlas" and atlas.pages==["truc_khe"],"HUD mouse opens only visited village")
	if g.mode!="atlas": return
	check(g.village.state.clock==clock,"world clock paused")
	tap(KEY_D)
	tap(KEY_S)
	check(atlas.page=="truc_khe" and atlas.selected==1,"keyboard wraps one visited page and selects pin")
	click(Vector2(1690,975))
	await frames()
	check(g.mode=="play" and g.move=="","mouse close without attack")
	await go(-8,-2.04)
	tap(KEY_E)
	await frames()
	tap(KEY_F2)
	check(atlas.page=="herbalist_home" and atlas.pins.size()==2,"indoor window and doorway without residents or plants")
	tap(KEY_F2)
	await go(0,2.14)
	tap(KEY_E)
	await frames()
	await go(12,0)
	tap(KEY_E)
	await frames()
	check(g.story.objective(g).subject=="village","early walk shows way home")
	check(not g.village.current.pickups.cord.visible,"cord hidden before discovery")
	await walk(-1.46,-2.75)
	tap(KEY_E)
	check(not g.story.found(g).get("cord",false),"no early pickup")
	await walk(0,0)
	await walk(14.83,0)
	tap(KEY_E)
	await frames()
	tap(KEY_F2)
	check(atlas.page=="thanh_truc" and atlas.pages.size()==4,"all four areas visited")
	check(not atlas.pins.any(func(item): return item.id in ["strap","basket","cave"]),"no spoilers")
	check(atlas.pins.any(func(item): return item.id=="bridge"),"inner bridge landmark")
	click(atlas.tab(2).get_center())
	check(atlas.pins.any(func(item): return item.id=="pond"),"outer pond landmark")
	check(atlas.page=="outer_grove" and g.village.current.region_id=="thanh_truc","view other area without travel")
	click(atlas.pins[1].at)
	check(atlas.selected==1,"click map pin")
	tap(KEY_ESCAPE)
	await frames()
	await walk(-5.18,0)
	await walk(-5.18,-5.59)
	check(g.village.current.carrier.visible and not g.village.current.strap_mesh.visible,"basket before quest")
	g.village.state.areas.thanh_truc.inspected.shelter=true
	tap(KEY_E)
	check(g.story.journal_size(g)==5 and not g.village.current.carrier.visible and g.village.current.strap_mesh.visible,"old look marker distinct from new pickup")
	tap(KEY_E)
	check(g.story.quest_info(g,4)[2].begins_with("1/3") and not g.story.available(g,"basket_home"),"single discovery")
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(g.story.found(g).basket and g.village.current.strap_mesh.visible and not g.village.current.carrier.visible,"save at waterfall")
	await walk(-5.18,0)
	await walk(-3.26,1.79)
	tap(KEY_E)
	check(not g.village.current.strap_mesh.visible and g.story.found(g).strap,"strap collected")
	tap(KEY_F2)
	check(g.atlas.pins.any(func(item): return item.id=="strap"),"show discovered trail")
	tap(KEY_F2)
	await walk(-13.13,0)
	tap(KEY_E)
	await frames()
	check(g.village.current.pickups.cord.visible,"outer cord available")
	await walk(-1.46,0)
	await walk(-1.46,-2.77)
	tap(KEY_E)
	check(not g.village.current.pickups.cord.visible and g.story.available(g,"basket_home"),"ready across regions")
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(g.story.available(g,"basket_home") and not g.village.current.pickups.cord.visible,"all parts restored")
	await walk(-1.46,0)
	await walk(-14.8,0)
	tap(KEY_E)
	await frames()
	await go(-6.35,.48)
	for i in 3: tap(KEY_E)
	var money:int=g.story.silver
	var stock:int=g.pathway.stock[0]
	tap(KEY_E)
	for i in 5:
		if g.story.rows[g.story.choice][1]=="basket_home": break
		tap(KEY_S)
	tap(KEY_E)
	tap(KEY_E)
	await frames()
	check(g.story.silver==money+8 and g.pathway.stock[0]==stock+1 and g.quest==0,"reward separate from main quest")
	check(g.village.current.returned.visible,"basket under eaves after return")
	tap(KEY_F2)
	click(g.atlas.BOOK.get_center())
	check(g.mode=="journal","journal directly from map")
	tap(KEY_ESCAPE)
	await frames()
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(g.village.current.returned.visible and g.story.record(g).quests["hidden.basket"]=="complete","return persists")
	check(not g.story.available(g,"basket_home") and g.story.silver==money+8,"no repeated payment")
	var data=g.save_game.capture(g)
	data.world.areas.thanh_truc.inspected.erase("strap")
	check(not g.save_game.valid(g,data),"reject receipt without strap")
	data.receipts.erase("basket_home")
	data.world.areas.thanh_truc.inspected.erase("basket")
	check(not g.save_game.valid(g,data),"reject cord without basket")
	var legacy:="res://tests/grove_v093.json"
	if FileAccess.file_exists(legacy):
		var original:=FileAccess.get_sha256(legacy)
		var empty:="res://build/trail-legacy-read-only.json"
		g.save_game.MANUAL=empty
		g.save_game.legacy={empty:legacy}
		await test_load(empty)
		check(g.story.receipts.has("soup") and g.story.receipts.has("remedies") and g.quest==1,"0.9.3 deliveries and main progress restored")
		check(not g.story.found(g).basket and g.story.found(g).grey_wolf and g.story.journal_size(g)==6,"0.9.3 hunt retained, new quest hidden")
		tap(KEY_F5)
		check(FileAccess.get_sha256(legacy)==original,"new save leaves old fixture unchanged")
