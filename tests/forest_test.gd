extends "res://tests/campaign_test.gd"
const FOREST="res://build/forest-hand.json"
const NEW_AUTO="res://build/forest-auto.json"
const OLD="res://tests/forest_v091.json"

func isolate() -> void:
	g=current_scene
	g.save_game.AUTO=NEW_AUTO
	g.save_game.MANUAL=FOREST
	g.save_game.legacy={FOREST:OLD}

func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	change_scene_to_file("res://game/campaign/campaign.tscn")
	await scene_changed
	isolate()
	await frames()
	if "reload" in OS.get_cmdline_user_args():
		await verify_forest()
	else:
		await run_forest()
	print("Forest checks ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func test_load(file:String) -> void:
	check(g.save_game.queue_load(g,file),"queue load "+file.get_file())
	if not has_meta(g.save_game.KEY): return
	reload_current_scene()
	await scene_changed
	isolate()
	await frames()

func cross_outer(x:float) -> void:
	check(g.village.current.region_id=="outer_grove","outer map between village and inner")
	if g.village.current.region_id!="outer_grove": return
	check(walk_to(0,0) and walk_to(x,0),"walk entire outer trail without aggro")
	await frames()
	tap(KEY_E)
	await frames()

func run_forest() -> void:
	await go(12.05,0)
	tap(KEY_E)
	await frames()
	await cross_outer(14.9)
	check(g.village.current.region_id=="thanh_truc" and g.quest==0 and g.wolf_hp==0,"explore before accepting")
	check(g.story.objective(g).subject=="outer_exit","early visit shows way back to elder")
	await test_load(NEW_AUTO)
	check(g.village.current.region_id=="thanh_truc" and g.quest==0,"restore early visit")
	await go(-13.1,0)
	tap(KEY_E)
	await frames()
	await cross_outer(-14.85)
	check(g.village.current.region_id=="truc_khe" and g.quest==0,"early return without false quest progress")
	await go(-6.35,.48)
	for i in 3: tap(KEY_E)
	await go(7.32,-.35)
	for i in 3: tap(KEY_E)
	await go(12.05,0)
	tap(KEY_E)
	await frames()
	await cross_outer(14.9)
	check(g.village.current.region_id=="thanh_truc" and g.ai=="idle","forest entry and safe spawn")
	if g.village.current.region_id!="thanh_truc": return
	check(g.save_game.read_data(g,NEW_AUTO).get("region")=="thanh_truc","autosave outside combat")
	check(walk_to(-7,-.9),"tracks reachable")
	tap(KEY_E)
	check(g.village.state.areas.thanh_truc.inspected.get("tracks",false),"inspect wolf tracks")
	check(walk_to(-5.2,0) and walk_to(-5.2,-4.5),"optional grove reachable")
	await frames()
	var herbs=g.pathway.herbs
	check(g.pathway.respawn[1]>40 and walk_to(-5.18,-5.68),"forest harvest and basket")
	tap(KEY_E)
	check(walk_to(-5.18,0) and walk_to(0,0),"return to bridge")
	check(not walk_to(0,2.8) and g.motor.is_on_floor(),"rails block river")
	check(walk_to(0,0) and walk_to(3.42,0) and walk_to(3.42,-1.74),"reach claw marks on far bank")
	await frames()
	tap(KEY_E)
	tap(KEY_F5)
	await test_load(FOREST)
	check(g.ai=="idle" and g.wolf_hp==g.WOLF_HP and g.village.current.region_id=="thanh_truc","restore live wolf")
	check(g.pathway.herbs==herbs and g.pathway.respawn[1]>0 and g.village.state.areas.thanh_truc.inspected.get("claw",false),"restore forest resources and clues")
	check(walk_to(3.42,0) and walk_to(7,0),"reach clearing")
	await frames()
	check(g.ai=="hunt" and not g.save_game.safe(g) and g.story.nearby(g)<0,"combat blocks saving and inspection")
	check(walk_to(2.86,0),"withdraw to bridge")
	await frames(100)
	check(g.ai=="idle" and g.wolf_hp==g.WOLF_HP,"wolf returns on retreat")
	check(walk_to(9.2,0),"re-enter clearing")
	for i in 1250:
		if g.mode=="defeat": break
		await physics_frame
	check(g.mode=="defeat","wolf can defeat player")
	tap(KEY_ENTER)
	await frames()
	check(g.mode=="play" and g.ai=="idle" and g.hero.distance_to(Vector3(2.83,0,0))<.1 and g.quest==1,"retry on forest bank")
	var points=g.arts.points
	check(walk_to(6.28,0),"reach lock range")
	await frames()
	tap(KEY_TAB)
	check(g.combat.locked,"lock real wolf")
	for frame in 1800:
		if g.quest==2 or g.mode!="play": break
		if g.move=="" and g.freeze<=0:
			if g.hp<64 and g.pathway.stock[0]>0: tap(KEY_H)
			if g.cooldown<=0 and g.qi>=40: tap(KEY_Q)
			elif g.hero.distance_to(g.enemy)<2.35: tap(KEY_J)
		await physics_frame
	await frames(80)
	check(g.quest==2 and g.wolf_hp==0 and g.arts.points==points+3,"win via player attacks and earn single reward")
	check(g.save_game.read_data(g,NEW_AUTO).get("journey",{}).get("quest")==2,"combat win autosaved")
	if g.quest!=2: return
	check(not g.story.available(g,"report"),"no report before discovery")
	await test_load(NEW_AUTO)
	check(g.ai=="dead" and g.story.objective(g).subject=="cave","load victory before discovery")
	var bad=g.save_game.capture(g).duplicate(true)
	bad.world.seen.cave=true
	check(not g.save_game.valid(g,bad),"reject unearned cave cue")
	check(walk_to(13.26,-2.5),"reach cave threshold")
	await frames()
	tap(KEY_E)
	check(g.mode=="story_cue","cue on discovery")
	tap(KEY_E)
	tap(KEY_ESCAPE)
	check(g.mode=="play" and g.village.state.seen.get("cave",false) and not g.story.flags.relic and g.pathway.realm==0,"skip retains clue without granting cultivation")
	tap(KEY_E)
	check(g.mode=="play","no repeated cinematic")
	tap(KEY_F5)
	check(g.save_game.read_data(g,FOREST).get("region")=="thanh_truc","manual save at cave")

func verify_forest() -> void:
	await test_load(FOREST)
	check(g.village.current.region_id=="thanh_truc" and g.quest==2 and g.ai=="dead" and g.village.state.seen.get("cave",false),"restore cleared encounter and cinematic")
	if g.quest!=2: return
	var points=g.arts.points
	check(walk_to(13,0) and walk_to(0,0) and walk_to(-13,0),"walk back to village gate")
	await frames()
	tap(KEY_E)
	await frames()
	await cross_outer(-14.85)
	check(g.village.current.region_id=="truc_khe" and g.hero.x>10 and g.wolf_hp==0,"return to village")
	var money=g.story.silver
	var pills=g.pathway.stock[1]
	check(walk_to(7.32,-.35),"return to headman")
	await frames()
	for i in 3: tap(KEY_E)
	check(g.story.flags.report and g.story.silver==money+36 and g.pathway.stock[1]==pills+1,"collect report reward")
	tap(KEY_E)
	tap(KEY_E)
	check(g.story.silver==money+36 and not g.story.available(g,"report"),"report reward cannot repeat")
	await frames(5)
	check(g.save_game.read_data(g,NEW_AUTO).get("receipts",{}).has("report"),"report saved automatically")
	tap(KEY_F5)
	await test_load(FOREST)
	check(g.story.flags.report and g.story.silver==money+36 and g.story.receipts.has("report"),"restore village report receipt")
	await go(12,0)
	tap(KEY_E)
	await frames()
	await cross_outer(14.9)
	check(g.village.current.region_id=="thanh_truc" and g.wolf_hp==0 and g.ai=="dead" and g.arts.points==points,"revisit without wolf or reward farming")
	check(g.story.record(g).quests["vol1.mortal"]=="active","chapter remains open until Luyen Khi")
	if FileAccess.file_exists(OLD):
		var original=FileAccess.get_sha256(OLD)
		var unused="res://build/forest-legacy-read-only.json"
		g.save_game.MANUAL=unused
		g.save_game.legacy={unused:OLD}
		await test_load(unused)
		check(g.village.current.indoor and g.quest==1 and g.story.flags.delivered,"load real 0.9.1 fixture")
		await go(0,2.14)
		tap(KEY_E)
		await frames()
		await go(12,0)
		tap(KEY_E)
		await frames()
		await cross_outer(14.9)
		check(g.village.current.region_id=="thanh_truc" and g.wolf_hp==g.WOLF_HP and original==FileAccess.get_sha256(OLD),"village save crosses gate and stays intact")
