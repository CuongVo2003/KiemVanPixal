extends SceneTree
const DIR="res://build/v0.9.4/Trails/"
var g

# QA capture windows can lose focus while the scene is being generated.
func resume_capture() -> void:
	if is_instance_valid(g) and g.mode=="pause": g.mode="play"

func shot(label:String) -> void:
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	print(label," ",image.get_size()," ",image.save_png(DIR+label+".png"))

func tap(k:Key) -> void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)

func place(x:float,z:float) -> void:
	g.hero=Vector3(x,0,z)
	g.focus=g.hero
	for i in 5: await physics_frame

func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1920,1080)
	g=load("res://game/campaign/campaign.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	process_frame.connect(resume_capture)
	physics_frame.connect(resume_capture)
	g.save_game.AUTO="res://build/forest-view-qa.json"
	g.save_game.MANUAL="res://build/forest-view-qa-hand.json"
	await place(-6.35,.48)
	for i in 3: tap(KEY_E)
	await place(7.32,-.35)
	for i in 3: tap(KEY_E)
	await place(12.05,0)
	await shot("00-Cong-thon")
	tap(KEY_E)
	await shot("01-Ngoai-vi")
	print(g.village.current.region_id," quest ",g.quest," mode ",g.mode)
	await place(-9.91,-.64)
	await shot("02-Nam-vang")
	tap(KEY_E)
	await place(-4.01,.53)
	await shot("03-Choi-truc")
	await place(-3.23,-2.68)
	tap(KEY_E)
	await place(-.12,-4.22)
	tap(KEY_L)
	tap(KEY_W)
	await shot("04-Nhat-ky")
	tap(KEY_ESCAPE)
	await place(-8.44,3.3)
	await shot("05-Ho-sen")
	tap(KEY_F2)
	await shot("05b-Dia-do")
	tap(KEY_ESCAPE)
	for i in 210: await physics_frame
	await place(4.91,-6.68)
	tap(KEY_TAB)
	await shot("06-Soi-xam")
	await place(6.,0)
	for i in 167: await physics_frame
	await place(14.18,0)
	await shot("07-Loi-vao")
	tap(KEY_E)
	await shot("08-Noi-vi")
	await place(-6.86,.13)
	await shot("09-Dau-chan")
	tap(KEY_E)
	await place(-6.08,-5.36)
	await shot("09b-Gui-thuoc")
	tap(KEY_E)
	tap(KEY_L)
	tap(KEY_W)
	await shot("09c-Nhat-ky")
	tap(KEY_ESCAPE)
	await place(-3.26,2.62)
	await shot("09d-Quai-gui")
	tap(KEY_E)
	tap(KEY_F2)
	tap(KEY_S)
	await shot("09e-Noi-vi")
	tap(KEY_ESCAPE)
	await place(-.39,.01)
	await shot("10-Cau-truc")
	await place(8.08,.53)
	tap(KEY_TAB)
	for i in 50:
		if g.ai=="windup": break
		await physics_frame
	await shot("11-Xich-Diem-Lang")
	for frame in 1600:
		if g.quest==2 or g.mode!="play": break
		if g.move=="" and g.freeze<=0:
			if g.hp<64 and g.pathway.stock[0]>0: tap(KEY_H)
			if g.cooldown<=0 and g.qi>=40: tap(KEY_Q)
			elif g.hero.distance_to(g.enemy)<2.35: tap(KEY_J)
		await physics_frame
	if g.quest!=2:
		print("Failed to clear wolf")
		quit(1)
		return
	for i in 112: await physics_frame
	await place(12.82,.48)
	await shot("12-Cua-hang")
	await place(13.24,-1.85)
	tap(KEY_E)
	tap(KEY_E)
	await shot("13-Khe-da")
	tap(KEY_ESCAPE)
	await place(-13.1,0)
	tap(KEY_E)
	await place(-.43,-2.27)
	await shot("13b-Day-may")
	tap(KEY_E)
	await place(-14.8,0)
	tap(KEY_E)
	await place(7.32,-.35)
	tap(KEY_E)
	await shot("14-Bao-tin")
	tap(KEY_ESCAPE)
	await place(-6.35,.48)
	tap(KEY_E)
	for i in 5:
		if g.story.rows[g.story.choice][1]=="basket_home": break
		tap(KEY_S)
	tap(KEY_E)
	await shot("15-Tra-gui")
	tap(KEY_E)
	await shot("16-Hien-nha")
	tap(KEY_F2)
	await shot("17-Truc-Khe")
	tap(KEY_ESCAPE)
	await place(-8,-2.04)
	tap(KEY_E)
	await place(0,.64)
	tap(KEY_F2)
	await shot("18-Nha-lao")
	tap(KEY_ESCAPE)
	g.sounds.set_process(false)
	g.sounds.music_enabled=false
	g.sounds.music.stop()
	for channel in g.sounds.pool: channel.stop()
	g.sounds.brook.stop()
	var finish:=Time.get_ticks_msec()+640
	while Time.get_ticks_msec()<finish: await process_frame
	g.queue_free()
	for i in 4: await process_frame
	quit()
