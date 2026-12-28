extends SceneTree
## Run twice with -- seed then -- verify. QA saves are confined to build/.
const HAND="res://build/test-campaign-hand.json"
const AUTO="res://build/test-campaign-auto.json"
var failures:=0
var checks:=0
var g

func check(value:bool,label:String) -> void:
	checks+=1
	if not value: failures+=1
	print("PASS " if value else "FAIL ",label)

func frames(n:=5) -> void:
	for frame in n: await physics_frame

func tap(key:Key) -> void:
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=key
		event.pressed=down
		Input.parse_input_event(event)
	Input.flush_buffered_events()

func go(x:float,z:float) -> void:
	g.hero=Vector3(x,0,z)
	await frames()

func walk_to(x:float,z:float) -> bool:
	var end:=Vector3(x,0,z)
	for tick in 320:
		var diff:Vector3=end-g.hero
		if diff.length()<.06: return true
		g.motor.advance(diff.limit_length(g.Motor.SPEED/60.),1./60.)
	return false

func isolate() -> void:
	g=current_scene
	g.save_game.AUTO=AUTO
	g.save_game.MANUAL=HAND

func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	if "verify" in OS.get_cmdline_user_args():
		change_scene_to_file("res://game/campaign/campaign.tscn")
		await scene_changed
		isolate()
		check(g.save_game.queue_load(g,HAND),"valid manual slot in fresh process")
		if has_meta(g.save_game.KEY):
			reload_current_scene()
			await scene_changed
			isolate()
			await frames()
			await verify()
	else:
		change_scene_to_file("res://game/campaign/launch.tscn")
		await scene_changed
		tap(KEY_ENTER)
		if current_scene.confirming:
			tap(KEY_S)
			tap(KEY_ENTER)
		check(current_scene.cue==0,"new game opening")
		tap(KEY_ESCAPE)
		await scene_changed
		isolate()
		await frames()
		await seed_run()
	print("Campaign checks ",checks-failures,"/",checks)
	quit(1 if failures>0 else 0)

func seed_run() -> void:
	var host=g.village
	check(g.mode=="play" and g.motor.is_on_floor() and host.state.seen.get("opening")==true,"arrive at Truc Khe")
	check(g.save_game.safe(g) and g.story.goal(g)=="Gặp lão hái thuốc","safe starting point")
	var old=host.current
	check(not host.mount("future","unknown") and not host.mount("truc_khe","missing") and host.current==old,"reject unknown destinations in place")
	check(not host.travel("home"),"cannot teleport from afar")
	check(walk_to(0,.48) and walk_to(0,6.14) and g.village.spring(g.hero)!="","walk down pier")
	check(walk_to(0,.48) and walk_to(7.32,.48) and walk_to(7.32,-.35),"walk from pier to headman")
	await frames()
	tap(KEY_E)
	check(g.mode=="talk" and g.story.rows.size()==1 and g.quest==0,"headman requires rescue")
	tap(KEY_ESCAPE)
	await go(-6.35,.48)
	for i in 3: tap(KEY_E)
	check(g.mode=="play" and g.story.flags.rescue and g.story.receipts.has("rescue"),"rescue")
	await go(7.32,-.35)
	var points=g.arts.points
	for i in 3: tap(KEY_E)
	check(g.mode=="play" and g.quest==1 and g.arts.points==points+2,"accept village quest")
	check(walk_to(7.32,0) and walk_to(12,0),"walk through lane to forest gate")
	await frames()
	tap(KEY_E)
	await frames()
	check(host.current.region_id=="outer_grove" and g.optional_encounter(),"forest gate opens after acceptance")
	await go(-14.86,0)
	tap(KEY_E)
	await frames()
	check(host.current.region_id=="truc_khe" and g.wolf_hp==0,"return to safe village")
	await go(.8,-.45)
	for k in [KEY_E,KEY_S,KEY_E,KEY_E]: tap(k)
	check(g.story.flags.healer and not g.story.flags.delivered,"receive medicine errand")
	var silver=g.story.silver
	for k in [KEY_E,KEY_S,KEY_E,KEY_E]: tap(k)
	check(g.pathway.herbs==2 and g.story.silver==silver and not g.story.receipts.has("give"),"insufficient herbs")
	await go(-2.65,2.71)
	check(g.pathway.herbs==3 and g.pathway.respawn[1]>40,"harvest")
	await go(.8,-.45)
	for k in [KEY_E,KEY_S,KEY_E,KEY_E]: tap(k)
	check(g.story.flags.delivered and g.pathway.herbs==0 and g.story.silver==silver+20,"complete medicine errand")
	check(not g.story.available(g,"give") and not g.story.available(g,"accept"),"no duplicate rewards")
	check(walk_to(.8,0) and walk_to(-8,0) and walk_to(-8,-1.95),"walk to house entrance")
	await frames()
	g.hp=83
	tap(KEY_E)
	check(host.current.indoor and host.arrival and not host.travel("lane"),"enter home and guard against immediate return")
	await frames()
	check(g.hp==83 and g.pathway.GARDEN.is_empty() and host.state.visited.size()==3,"retain character and swap resources")
	check(walk_to(0,-1.42),"walk to window")
	await frames()
	tap(KEY_E)
	await frames(85)
	var auto=g.save_game.read_data(g,AUTO)
	check(auto.get("region")=="herbalist_home" and auto.world.areas.herbalist_home.inspected.has("window"),"autosave after arrival")
	tap(KEY_F5)
	var data=g.save_game.read_data(g,HAND)
	check(data.get("region")=="herbalist_home" and data.journey.hp==83 and data.record.quests["side.medicine"]=="complete","manual indoor save")
	if data.is_empty(): return
	for key in ["region","spawn","mode","version"]:
		var wrong=data.duplicate(true)
		wrong[key]=99 if key=="version" else "bad"
		check(not g.save_game.valid(g,wrong),"reject invalid "+key)
	check(not g.save_game.queue_load(g,"user://sandbox-auto.json"),"reject sandbox slot")

func verify() -> void:
	var host=g.village
	check(host.current.indoor and absf(g.hero.z+1.42)<.05 and g.hp==83,"restore room, position and HP")
	check(g.quest==1 and g.story.flags.delivered and not g.story.available(g,"give") and g.pathway.herbs==0,"restore quest, receipts and inventory")
	check(host.state.npcs.healer.met and host.state.npcs.headman.met and host.state.npcs.herbalist.met,"restore NPCs")
	check(host.state.seen.get("opening")==true and host.state.areas.truc_khe.inspected.has("forest"),"restore opening and sign")
	check(walk_to(0,2.14),"walk to room exit")
	await frames()
	tap(KEY_E)
	await frames()
	check(host.current.region_id=="truc_khe" and g.hero.distance_to(Vector3(-8,0,-.4))<.1,"return at linked door")
	if host.current.indoor: return
	await go(-2.65,2.71)
	check(g.pathway.herbs==0 and g.pathway.respawn[1]>0 and g.pathway.respawn[1]<44,"cooldown continues indoors")
	await go(-8,-1.95)
	tap(KEY_E)
	await frames()
	check(host.current.indoor and host.state.areas.herbalist_home.inspected.get("window")==true,"revisit home")
	check(g.save_game.store_game(g,AUTO) and g.save_game.store_game(g,AUTO),"rotate backup")
	var out:=FileAccess.open(AUTO,FileAccess.WRITE)
	out.store_string("{}")
	out.close()
	check(g.save_game.queue_load(g,AUTO) and get_meta(g.save_game.KEY)[1],"recover corrupt primary from backup")
	var info=get_meta(g.save_game.KEY)
	info[0].at=[99.,0.,99.]
	g.save_game.restore(g)
	check(g.hero.distance_to(host.current.spawns.from_lane)<.01,"unsafe position falls back to entry")
	await frames()
	tap(KEY_ESCAPE)
	await frames()
	check(g.mode=="pause","pause")
	for i in 4: tap(KEY_S)
	tap(KEY_ENTER)
	tap(KEY_S)
	tap(KEY_ENTER)
	await frames(12)
	check(current_scene.scene_file_path.ends_with("launch.tscn"),"return to mode selection")
	if not current_scene.scene_file_path.ends_with("launch.tscn"): return
	for i in 3: tap(KEY_S)
	check(current_scene.index==3,"select Sandbox by keyboard")
	tap(KEY_ENTER)
	await scene_changed
	check(not current_scene.campaign and current_scene.mode=="title" and current_scene.save_game.AUTO=="user://sandbox-auto.json","separate sandbox title and slots")
	tap(KEY_ESCAPE)
	await frames()
	check(current_scene.scene_file_path.ends_with("launch.tscn"),"exit sandbox to mode selection")
