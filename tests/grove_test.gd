extends "res://tests/forest_test.gd"

func isolate() -> void:
	g=current_scene
	g.save_game.AUTO="res://build/grove-qa-auto.json"
	g.save_game.MANUAL="res://build/grove-qa-hand.json"

func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	change_scene_to_file("res://game/campaign/campaign.tscn")
	await scene_changed
	isolate()
	await frames()
	await run_grove()
	print("Grove checks ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func walk(x:float,z:float) -> void:
	check(walk_to(x,z),"reach "+str(Vector2(x,z)))
	await frames()

func run_grove() -> void:
	for i in 3: tap(KEY_E)
	await go(7.32,-.35)
	for i in 3: tap(KEY_E)
	check(g.quest==1,"work accepted before side quest")
	await go(12,0)
	tap(KEY_E)
	await frames()
	check(g.village.current.region_id=="outer_grove" and g.story.journal_size(g)==4,"jobs hidden at entry")
	if not g.optional_encounter(): return
	await walk(-10.12,-1.56)
	tap(KEY_E)
	check(g.story.journal_size(g)==5 and not g.village.current.pickups.cap_oak.visible,"first cap discovers recipe")
	tap(KEY_E)
	check(g.story.progress(g.story.found(g),g.story.discovered(g)[0])==1,"no duplicate from same cap")
	await walk(-8.48,3.31)
	check(g.pathway.herbs==3 and g.story.journal_size(g)==5,"lotus gathered before finding note")
	await walk(-6.25,-2.81)
	tap(KEY_E)
	await walk(-3.22,-2.84)
	tap(KEY_E)
	check(g.story.journal_size(g)==6 and g.story.found(g).recipe,"read forgotten paper")
	tap(KEY_L)
	tap(KEY_W)
	check(g.story.cursor==5 and g.story.quest_info(g,5)[2].begins_with("1/2"),"journal wraps and shows prior find")
	tap(KEY_ESCAPE)
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(g.story.journal_size(g)==6 and not g.village.current.pickups.recipe.visible and not g.village.current.pickups.cap_pine.visible,"restore two discoveries and depleted meshes")
	check(not g.story.available(g,"soup") and not g.story.available(g,"remedies"),"no early delivery")
	await walk(-.12,-2.81)
	await walk(-.12,-4.22)
	check(g.story.available(g,"remedies") and g.pathway.herbs==4,"both herb sites count")
	await walk(0,0)
	await walk(9.58,3.36)
	tap(KEY_E)
	check(g.story.available(g,"soup") and g.story.available(g,"remedies"),"both deliveries ready without fighting")
	await walk(6.63,0)
	await walk(6.63,-6.75)
	check(g.ai=="hunt" or g.ai=="windup","optional grey encounter")
	tap(KEY_F2)
	check(g.mode=="play","cannot open map during combat")
	tap(KEY_TAB)
	await walk(6.63,-1.4)
	await frames(127)
	check(not g.combat.locked and g.ai=="idle" and g.quest==1,"return to trail releases lock and keeps main quest")
	await walk(6.63,-6.75)
	tap(KEY_TAB)
	for frame in 1050:
		if g.wolf_hp<=0 or g.mode!="play": break
		if g.move=="" and g.freeze<=0:
			if g.cooldown<=0: tap(KEY_Q)
			elif g.hero.distance_to(g.enemy)<2.36: tap(KEY_J)
		await physics_frame
	await frames(88)
	check(g.story.found(g).get("grey_wolf",false) and g.wolf_hp==0 and g.quest==1,"grey kill never completes red wolf quest")
	if g.wolf_hp>0: return
	await walk(7,0)
	await walk(14.87,0)
	tap(KEY_E)
	await frames()
	check(g.village.current.region_id=="thanh_truc" and g.wolf_hp==360. and g.quest==1,"inner boss independent of grey")
	await walk(-13.12,0)
	tap(KEY_E)
	await frames()
	check(g.village.current.region_id=="outer_grove" and g.wolf_hp==0 and g.story.available(g,"soup"),"return keeps cleared den and harvest")
	await walk(0,0)
	await walk(-14.78,0)
	tap(KEY_E)
	await frames()
	var silver=g.story.silver
	var stock=g.pathway.stock.duplicate()
	await go(.8,-.45)
	tap(KEY_E)
	select_job("remedies")
	check(g.story.receipts.has("remedies") and g.pathway.herbs==2 and g.pathway.stock[1]==stock[1]+1,"deliver herbs and spend two")
	await go(-6.35,.48)
	tap(KEY_E)
	select_job("soup")
	check(g.story.receipts.has("soup") and g.pathway.stock[0]==stock[0]+1 and g.story.silver==silver+22,"deliver mushrooms once")
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(not g.story.available(g,"soup") and not g.story.available(g,"remedies") and g.story.silver==silver+22,"no reward replay after restore")
	var record=g.story.record(g).quests
	check(record["hidden.mushrooms"]=="complete" and record["hidden.dew"]=="complete" and g.quest==1,"quest records remain separate")
	var bad=g.save_game.capture(g).duplicate(true)
	bad.world.areas.outer_grove.inspected.erase("cap_oak")
	check(not g.save_game.valid(g,bad),"reject rewards with missing samples")

func select_job(id:String) -> void:
	var n=0
	while g.story.rows[g.story.choice][1]!=id and n<6:
		tap(KEY_S)
		n+=1
	if n>=6:
		check(false,"missing action "+id)
		tap(KEY_ESCAPE)
		return
	tap(KEY_E)
	tap(KEY_E)
