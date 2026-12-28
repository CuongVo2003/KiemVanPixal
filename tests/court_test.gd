extends "res://tests/forest_test.gd"

func isolate() -> void:
	g=current_scene
	g.save_game.AUTO="res://build/court-qa-auto.json"
	g.save_game.MANUAL="res://build/court-qa-hand.json"

var shots:=false
const OUT="res://build/v0.9.6/Court/"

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
	await run_court()
	if shots:
		g.sounds.set_process(false)
		g.sounds.music_enabled=false
		g.sounds.music.stop()
		for channel in g.sounds.pool: channel.stop()
		g.sounds.brook.stop()
		var drain:=Time.get_ticks_msec()+1100
		while Time.get_ticks_msec()<drain: await process_frame
		g.queue_free()
		for i in 12: await process_frame
	print("Court checks ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func walk(x:float,z:float) -> void:
	check(walk_to(x,z),"walk "+str(Vector2(x,z)))
	g.focus=g.hero
	await frames(6)

func respond(id:String) -> void:
	tap(KEY_E)
	if g.mode!="talk":
		check(false,"talk for "+id)
		return
	for i in g.story.rows.size():
		if g.story.rows[g.story.choice][1]==id: break
		tap(KEY_S)
	check(g.story.rows[g.story.choice][1]==id,"offer "+id)
	if g.story.rows[g.story.choice][1]!=id:
		print(g.story.rows)
		tap(KEY_ESCAPE)
		return
	tap(KEY_E)
	if g.mode=="talk": tap(KEY_E)
	await frames()

func run_court() -> void:
	await go(0,6.1)
	check(not g.village.unlocked("to_court") and not g.village.travel("to_court"),"locked before registration")
	tap(KEY_E)
	check(g.village.current.region_id=="truc_khe","old ferry preserved")
	var old:="res://tests/court_v095.json"
	var digest:=FileAccess.get_sha256(old)
	var empty:="res://build/legacy-court-test.json"
	g.save_game.MANUAL=empty
	g.save_game.legacy={empty:old}
	await test_load(empty)
	check(g.village.current.region_id=="outer_court","registered v0.9.5 arrives at western gate")
	if g.village.current.region_id!="outer_court": return
	check(not g.story.flags.member and not g.story.flags.lamp and g.story.objective(g).subject=="elder","exam needed before membership")
	await shot("01-Tiep-dan")
	tap(KEY_F2)
	check(g.atlas.page=="outer_court" and g.atlas.pins.any(func(p):return p.id=="steward"),"court map with NPCs")
	await shot("02-Ban-do")
	tap(KEY_ESCAPE)
	await walk(7.4,-.18)
	tap(KEY_E)
	check(g.mode=="talk" and g.story.rows.size()==1,"orders locked before joining")
	tap(KEY_ESCAPE)
	await walk(-4.43,-.7)
	if shots: await frames(134)
	await shot("03-Chinh-dien")
	await respond("exam")
	check(g.story.receipts.has("exam") and not g.story.available(g,"join"),"lamp needed")
	await walk(0,-.58)
	tap(KEY_N)
	if shots:
		await frames(90)
		await shot("04-Thu-den")
		await frames(179)
	else: await frames(269)
	check(g.story.flags.lamp and not g.pathway.sitting,"full breath lights lamp")
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(g.story.flags.lamp and g.story.available(g,"join"),"passed exam persists")
	if shots: await frames(140)
	await shot("05-Den-sang")
	await walk(-4.43,-.7)
	tap(KEY_E)
	await shot("06-Nhap-mon")
	tap(KEY_ESCAPE)
	var merit:int=g.story.merit
	await respond("join")
	check(g.story.flags.member and g.story.merit==merit+6 and not g.story.available(g,"join"),"join once with six merit")
	check(g.story.record(g).quests["vol1.exam"]=="complete" and g.story.record(g).quests["vol1.forest"]=="locked","chapter ends at outer court")
	await walk(6.31,-.52)
	if shots: await frames(141)
	await shot("07-Bang-viec")
	tap(KEY_E)
	await shot("08-Nhan-viec")
	tap(KEY_ESCAPE)
	await respond("take_watch")
	check(g.story.active_order()=="watch" and not g.story.available(g,"take_parcel"),"one active commission")
	await walk(8,2.85)
	tap(KEY_E)
	await frames()
	check(g.story.test(g,"east_lit") and not g.story.available(g,"finish_watch"),"east first and no early hand in")
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(g.story.test(g,"east_lit") and g.story.active_order()=="watch","watch saved")
	await shot("09-Den-dong")
	tap(KEY_L)
	tap(KEY_W)
	check(g.story.court_page(g,g.story.cursor),"journal opens last page")
	await shot("10-So-viec")
	tap(KEY_ESCAPE)
	await walk(-11,2.85)
	tap(KEY_E)
	await frames()
	check(g.story.available(g,"finish_watch"),"both lamps")
	await walk(6.31,-.52)
	var silver:int=g.story.silver
	await respond("finish_watch")
	check(g.story.merit==merit+10 and g.story.silver==silver+10 and not g.story.available(g,"take_watch"),"watch reward once")
	await respond("take_garden")
	var herbs:int=g.pathway.herbs
	await walk(12.48,2.74)
	await shot("11-Duoc-vien")
	await walk(15.1,2.42)
	check(g.pathway.herbs>=herbs+2,"harvest both beds")
	await walk(6.31,-.52)
	var count:int=g.pathway.herbs
	var stock:int=g.pathway.stock[0]
	await respond("finish_garden")
	check(g.pathway.herbs==count-2 and g.pathway.stock[0]==stock+1 and g.story.merit==merit+15,"spend two herbs")
	await respond("take_parcel")
	check(g.story.active_order()=="parcel" and not g.story.available(g,"finish_parcel"),"parcel requires delivery")
	await walk(0,0)
	await walk(-15.75,0)
	tap(KEY_E)
	await frames(8)
	check(g.village.current.region_id=="truc_khe" and g.story.objective(g).subject=="healer","return to pier")
	if g.village.current.region_id!="truc_khe": return
	await walk(0,2)
	await walk(.8,-.5)
	tap(KEY_E)
	await shot("12-A-Lien")
	tap(KEY_ESCAPE)
	await respond("hand_parcel")
	check(g.story.receipts.has("hand_parcel") and g.story.available(g,"finish_parcel"),"parcel accepted")
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(g.village.current.region_id=="truc_khe" and g.story.objective(g).subject=="to_court","return trip survives reload without forced travel")
	await walk(0,2.8)
	await walk(0,6.03)
	await shot("13-Ben-do")
	tap(KEY_E)
	await frames(9)
	check(g.village.current.region_id=="outer_court" and g.story.test(g,"west_lit"),"back to sect without exam replay")
	if g.village.current.region_id!="outer_court": return
	await walk(6.31,-.52)
	stock=g.pathway.stock[1]
	await respond("finish_parcel")
	check(g.story.merit==merit+23 and g.pathway.stock[1]==stock+1 and g.story.court_progress()==3,"all three commissions")
	await respond("sect")
	check(g.mode=="trade" and g.story.tab==3,"contribution exchange")
	await shot("14-Cong-hien")
	tap(KEY_ENTER)
	tap(KEY_ESCAPE)
	check(g.story.owned[5] and g.story.merit==merit+11,"purchase protective charm")
	tap(KEY_F5)
	await test_load(g.save_game.MANUAL)
	check(g.story.court_progress()==3 and g.story.owned[5] and g.story.merit==merit+11 and not g.story.available(g,"finish_parcel"),"persist rewards and trade")
	var bad=g.save_game.capture(g).duplicate(true)
	bad.world.areas.outer_court.inspected.erase("east_light")
	check(not g.save_game.valid(g,bad),"reject missing watch marker")
	bad=g.save_game.capture(g).duplicate(true)
	bad.receipts.erase("hand_parcel")
	check(not g.save_game.valid(g,bad),"reject fake parcel payment")
	bad=g.save_game.capture(g).duplicate(true)
	bad.receipts.erase("exam")
	check(not g.save_game.valid(g,bad),"reject invalid admission")
	check(FileAccess.get_sha256(old)==digest,"v0.9.5 fixture unchanged")
