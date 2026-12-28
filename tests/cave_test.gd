extends "res://tests/forest_test.gd"

func isolate() -> void:
	g=current_scene
	g.save_game.AUTO="res://build/cave-qa-auto.json"
	g.save_game.MANUAL="res://build/cave-qa-hand.json"

var shots:=false
const OUT="res://build/v0.9.5/Cave/"

func shot(label:String) -> void:
	if not shots: return
	g.focus=g.hero
	for frame in 12: await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	print(label," ",image.get_size()," ",image.save_png(OUT+label+".png"))
	await physics_frame

func resume_capture() -> void:
	if is_instance_valid(g) and g.mode=="pause": g.mode="play"

func _initialize() -> void:
	await process_frame
	shots="shots" in OS.get_cmdline_user_args()
	if shots:
		root.mode=Window.MODE_WINDOWED
		root.size=Vector2i(1920,1080)
		process_frame.connect(resume_capture)
		physics_frame.connect(resume_capture)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	change_scene_to_file("res://game/campaign/campaign.tscn")
	await scene_changed
	isolate()
	await frames()
	await run_cave()
	if shots:
		g.sounds.set_process(false)
		g.sounds.music_enabled=false
		g.sounds.music.stop()
		for channel in g.sounds.pool: channel.stop()
		g.sounds.brook.stop()
		# Allow the mixer to finish its last buffer when replaying on a fixed clock.
		var drain:=Time.get_ticks_msec()+1100
		while Time.get_ticks_msec()<drain: await process_frame
		g.queue_free()
		for i in 12: await process_frame
	print("Cave checks ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func step_to(x:float,z:float) -> void:
	check(walk_to(x,z),"walk "+str(Vector2(x,z)))
	if shots: g.focus=g.hero
	await frames()

func use_gate(x:float,z:float,dest:String) -> void:
	await step_to(x,z)
	tap(KEY_E)
	await frames(7)
	check(g.village.current.region_id==dest,"gate "+dest)

func reach(area:String) -> void:
	var route=g.story.river.PATH
	for i in 5:
		var here=g.village.current.region_id
		if here==area: return
		var right=route.find(area)>route.find(here)
		# Approach from the middle of the lane to avoid the stream rail and market stalls.
		if here=="herbalist_home":
			await go(0,2.31)
		else:
			var x=0.
			match here:
				"ancient_cave": x=-12.15
				"thanh_truc": x=13.26 if right else -13.19
				"outer_grove": x=14.9 if right else -14.85
				"truc_khe": x=12.28 if right else -8.
			await go(x,(-2.38 if right else -2.15) if (here=="thanh_truc" and right or here=="truc_khe" and not right) else 0.)
		tap(KEY_E)
		await frames(7)
		if g.village.current.region_id==here: break
	check(false,"cannot reach "+area)

func run_cave() -> void:
	var old:="res://tests/cave_v094.json"
	var digest:=FileAccess.get_sha256(old)
	var empty:="res://build/cave-legacy-read.json"
	g.save_game.MANUAL=empty
	g.save_game.legacy={empty:old}
	await test_load(empty)
	check(g.story.flags.report and g.quest==2 and g.story.goal(g)=="Trở lại khe đá","read v0.9.4 after report")
	if not g.story.flags.report: return
	await use_gate(12,0,"outer_grove")
	await step_to(0,0)
	await use_gate(14.82,0,"thanh_truc")
	await step_to(0,0)
	await step_to(12.4,0)
	await step_to(13.26,-2.43)
	await shot("01-Khe-da")
	tap(KEY_E)
	await frames(8)
	check(g.village.current.region_id=="ancient_cave" and g.village.state.visited.ancient_cave,"enter through rock")
	if g.village.current.region_id!="ancient_cave": return
	await shot("02-Cua-hang")
	tap(KEY_F2)
	check(g.atlas.page=="ancient_cave" and g.atlas.pins.size()>=2,"map and route back")
	await shot("03-Ban-do")
	tap(KEY_ESCAPE)
	await step_to(-5.35,-1.67)
	tap(KEY_E)
	check(g.story.sequence==0 and not g.story.flags.relic,"no blind solution before inscription")
	await step_to(-9.2,-1.88)
	tap(KEY_E)
	check(g.story.test(g,"verse"),"read stele")
	await step_to(-5.35,-1.85)
	tap(KEY_E)
	check(g.story.sequence==1,"moon")
	await shot("04-An-trang")
	await step_to(0,0)
	await step_to(8.6,-1.7)
	tap(KEY_E)
	check(g.story.sequence==0 and not g.village.state.areas.ancient_cave.inspected.has("moon"),"mistake resets lights and marks")
	await step_to(-5.35,-1.85)
	tap(KEY_E)
	await step_to(-9.6,0)
	await use_gate(-12.11,0,"thanh_truc")
	check(g.hero.distance_to(Vector3(12.5,0,-.92))<.1 and g.ai=="dead","return to eastern clearing")
	await use_gate(13.26,-2.49,"ancient_cave")
	check(g.village.current.last_level==1,"partial seal on revisit")
	await step_to(0,0)
	await step_to(0,-5.28)
	tap(KEY_E)
	await shot("05-An-nuoc")
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(g.story.sequence==2 and g.village.current.last_level==2,"restore second seal")
	var bad=g.save_game.capture(g).duplicate(true)
	bad.chapter.flags.relic=true
	check(not g.save_game.valid(g,bad),"reject early awakening")
	await step_to(0,-.25)
	await step_to(8.6,-1.75)
	var before=g.story.merit
	tap(KEY_E)
	check(g.mode=="story_cue" and g.story.flags.relic and g.story.owned[4] and g.pathway.realm==0,"awakening without giving realm")
	await shot("06-Thien-thu")
	tap(KEY_ESCAPE)
	tap(KEY_E)
	check(g.mode=="play" and g.story.merit==before+6,"reward once")
	tap(KEY_V)
	tap(KEY_ENTER)
	check(g.mode=="practice" and not g.pathway.breaking,"breakthrough blocked")
	tap(KEY_ESCAPE)
	await step_to(0,-1.63)
	await shot("07-Linh-tuyen")
	if not shots:
		tap(KEY_ESCAPE)
		var stopped:float=g.village.state.get("river_seconds",0.)
		await frames(16)
		check(g.mode=="pause" and g.village.state.get("river_seconds",0.)==stopped,"pause stops story timer")
		tap(KEY_ESCAPE)
	for i in g.story.river.BOOK.data.split:
		var part:Dictionary=g.story.river.current(g)
		if i==6:
			check(g.pathway.full() and g.story.gate_reason(g)!="","full energy alone cannot advance")
		if part.is_empty(): break
		await play_section(part)
		if failures: return
	check(g.story.river.done(g).size()==30 and g.pathway.realm==0,"all stages before breakthrough")
	if failures: return
	tap(KEY_V)
	tap(KEY_D)
	tap(KEY_ENTER)
	tap(KEY_A)
	tap(KEY_ENTER)
	check(g.pathway.opened[0] and g.pathway.breaking,"open Qi Sea and start breakthrough")
	await frames(270)
	await shot("11-Luyen-khi")
	check(g.pathway.realm==1 and g.mode=="story_cue" and g.story.record(g).quests["vol1.mortal"]=="complete","real cultivation completes chapter")
	tap(KEY_ESCAPE)
	await frames()
	await test_load(g.save_game.AUTO)
	check(g.pathway.realm==1 and g.story.river.current(g).id=="invite" and not g.story.flags.member,"no automatic membership")
	for i in 3:
		await play_section(g.story.river.current(g))
		if failures: return
	var final_time:float=g.village.state.river_seconds
	await frames()
	check(final_time>0. and g.village.state.river_seconds==final_time,"time frozen when registration accepted")
	await shot("12-Khao-hach")
	check(g.mode=="story_cue" and g.village.state.seen.exam,"exam begins")
	tap(KEY_ESCAPE)
	await frames(8)
	check(g.village.current.region_id=="outer_court","automatic crossing after registration")
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(absf(g.village.state.river_seconds-final_time)<.01,"timer saved and restored")
	check(g.story.river.current(g).is_empty() and g.story.record(g).quests["vol1.exam"]=="active" and not g.story.flags.member,"stop at start of exam")
	var invalid=g.save_game.capture(g).duplicate(true)
	invalid.world.river.erase("listen")
	check(not g.save_game.valid(g,invalid),"reject skipped milestone")
	await use_gate(-15.75,0,"truc_khe")
	await reach("ancient_cave")
	await go(8.6,-1.8)
	tap(KEY_E)
	check(g.mode=="play" and g.story.merit==before+6 and g.village.current.last_level==3,"return without replay")
	check(FileAccess.get_sha256(old)==digest,"legacy save untouched")

func play_section(part:Dictionary) -> void:
	await reach(part.area)
	if failures: return
	var region=g.village.current
	var where:Vector3
	if region.residents.has(part.site): where=region.residents[part.site]+Vector3.BACK
	else: where=region.signs[part.site].at
	await go(where.x,where.z)
	if shots: g.focus=g.hero
	print("Step ",part.id," ",g.mode," ",g.hero)
	if part.get("breath",false):
		tap(KEY_N)
		if shots and part.id=="pulse":
			await frames(93)
			await shot("08-Tho-nap")
			await frames(174)
		else: await frames(265)
		check(not g.pathway.sitting,"complete breath "+part.id)
	elif part.has("solution"):
		tap(KEY_E)
		check(g.mode=="trial_board","open "+part.id)
		if g.mode!="trial_board": return
		tap(KEY_H)
		if shots and part.id in ["split","decoct","source"]: await shot("09-"+part.id)
		var keys=[KEY_W,KEY_D,KEY_S,KEY_A] if part.has("grid") else [KEY_1,KEY_2,KEY_3]
		if part.id=="load":
			check(part.target==([5,5,0] if g.story.river.done(g).warning=="1" else [2,5,3]),"choice changes boat cargo")
		if part.id in ["first","load"] and not shots:
			tap(keys[int(part.solution[0])])
			tap(KEY_ESCAPE)
			tap(KEY_F5)
			await test_load(g.save_game.MANUAL)
			tap(KEY_E)
			check(g.board.moves.length()==1,"resume mid puzzle")
			tap(KEY_Z)
			check(g.board.moves.is_empty(),"undo")
		for m in part.solution: tap(keys[int(m)])
		check(g.mode=="play","solve "+part.id)
	else:
		tap(KEY_E)
		check(g.mode=="talk","story "+part.id)
		if g.mode!="talk": return
		if shots and part.id in ["fever","debt","register","parting"]: await shot("10-"+part.id)
		if part.has("opts") and part.correct<0 and "alternate" in OS.get_cmdline_user_args(): tap(KEY_S)
		if part.has("opts") and part.correct>=0:
			if part.correct>0:
				tap(KEY_E)
				check(not g.story.river.done(g).has(part.id),"incorrect inference can retry")
			if part.id=="register":
				tap(KEY_S)
				tap(KEY_E)
				check(g.mode=="play" and not g.story.river.done(g).has("register"),"decline registration")
				tap(KEY_E)
			for i in part.correct: tap(KEY_S)
		tap(KEY_E)
		if g.mode=="talk": tap(KEY_E)
	await frames()
	check(g.story.river.done(g).has(part.id),"record "+part.id)
	check(g.save_game.valid(g,g.save_game.capture(g)),"valid "+part.id)
