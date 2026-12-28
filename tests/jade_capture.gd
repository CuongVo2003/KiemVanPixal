extends SceneTree
## Render through the preview's real camera, physics, enemy and Controls.
const TARGET="res://build/v0.9.1/Golden/"
var g
var fails := 0
func check(ok: bool, msg: String) -> void:
	print("PASS " if ok else "FAIL ",msg)
	if not ok: fails+=1

func key(code: Key, down: bool) -> void:
	var event:=InputEventKey.new()
	event.keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code,true)
	key(code,false)

func wait_frames(count: int) -> void:
	for i in count: await process_frame

func snap(label: String) -> void:
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	var actual:=root.size
	print(label,"  window=",actual," viewport=",image.get_size()," hero=",g.hero," ai=",g.ai," mode=",g.mode)
	if image.get_size()!=actual: image.resize(actual.x,actual.y,Image.INTERPOLATE_BILINEAR)
	check(image.save_png(TARGET+label+"-"+str(actual.y)+".png")==OK,label+" written")

func _initialize() -> void:
	await process_frame
	var args:=OS.get_cmdline_user_args()
	if args.size()>0 and args[0].is_valid_int():
		var h:=int(args[0])
		root.mode=Window.MODE_WINDOWED
		root.size=Vector2i(roundi(h*16./9.),h)
		await wait_frames(4)
		check(root.size.y==h,"actual output height "+str(h))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TARGET))
	g=load("res://tests/jade_preview.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	if "film" in OS.get_cmdline_user_args():
		await movie()
	else: await gallery()
	print("JADE COMPLETE errors=",fails)
	g.sounds.music.stop()
	g.sounds.brook.stop()
	for channel in g.sounds.pool: channel.stop()
	await wait_frames(3)
	g.queue_free()
	await wait_frames(5)
	quit(1 if fails>0 else 0)

func gallery() -> void:
	await wait_frames(14)
	check(g.ui.jade.vitals.visible and not g.ui.jade.enemy.visible,"exploration")
	await snap("Exploration")
	tap(KEY_ESCAPE)
	await wait_frames(8)
	check(g.mode=="pause" and g.ui.jade.menu.rows[0].has_focus(),"pause and focus")
	await snap("Pause")
	tap(KEY_ESCAPE)
	await wait_frames(3)
	tap(KEY_F3)
	await wait_frames(13)
	check(g.ai=="windup" and g.ui.jade.skills.visible and g.ui.jade.enemy.visible,"combat and windup")
	await snap("Combat")
	tap(KEY_T)
	await wait_frames(3)
	check(g.arts.cd[g.arts.slots[1]]>0. and g.qi<50.,"T uses real equipped skill")
	await snap("Cooldown")
	await interaction()
	
func click(at: Vector2) -> void:
	var motion:=InputEventMouseMotion.new()
	motion.position=at
	motion.relative=Vector2(12,16)
	root.push_input(motion,true)
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=at
		e.pressed=down
		root.push_input(e,true)
	await wait_frames(2)

func interaction() -> void:
	tap(KEY_F3)
	await wait_frames(4)
	await click(Vector2(891,950))
	check(g.arts.cd[g.arts.slots[0]]>0. and g.move=="cast" and g.pending=="","mouse R cast, no leaked attack")
	tap(KEY_ESCAPE)
	await wait_frames(2)
	var prior: float=g.arts.cd[g.arts.slots[0]]
	await click(Vector2(260,455))
	check(g.ui.jade.menu.page=="Cài đặt" and g.arts.cd[g.arts.slots[0]]==prior,"settings, pause freezes cooldown")
	tap(KEY_ESCAPE)
	await wait_frames(2)
	check(g.ui.jade.menu.rows[2].has_focus(),"focus restored")
	tap(KEY_DOWN)
	tap(KEY_ENTER)
	check(g.ui.jade.menu.page=="Lưu / Tải","keyboard navigation")
	tap(KEY_ESCAPE)
	tap(KEY_X)
	check(g.ui.jade.menu.page=="Thoát game?" and g.ui.jade.menu.index==0,"cancel by default")
	tap(KEY_ESCAPE)
	var before: bool=g.feedback
	key(KEY_F,true)
	tap(KEY_ESCAPE)
	await wait_frames(2)
	check(g.feedback!=before and not g.held(KEY_F) and g.mode=="play","F stays released after pause")
	key(KEY_F,false)
	tap(KEY_F2)
	await wait_frames(3)
	await click(Vector2(110,107))
	check(g.mode=="pause","pause by portrait")
	await wait_frames(3)
	await click(Vector2(249,278))
	check(g.mode=="play" and g.move=="","resume by mouse without attack")
	await click(Vector2(1580,987))
	check(g.mode=="journal","mouse journal")
	tap(KEY_ESCAPE)
	await wait_frames(2)
	check(g.mode=="play","close journal")
	tap(KEY_F3)
	await wait_frames(4)
	g.quest=2
	g.story.flags.trace=true
	g.trial.start(g)
	g.trial.telegraph(g)
	tap(KEY_1)
	await wait_frames(2)
	check(g.cam.hint_time>0 and g.ai=="sigil" and g.ui.jade.enemy.visible,"camera and sigil warning")
	await snap("Sigil")
	for k in [KEY_2,KEY_3,KEY_4]:
		tap(k)
		await wait_frames(2)
		check(g.cam.selected==k-KEY_1 and g.ui.jade.enemy.visible and g.ai=="sigil","warning with camera "+OS.get_keycode_string(k))

func movie() -> void:
	await wait_frames(34)
	key(KEY_D,true)
	await wait_frames(48)
	key(KEY_D,false)
	await wait_frames(10)
	check(g.ui.jade.enemy.visible,"walk from bridge into battle, hero "+str(g.hero))
	tap(KEY_T)
	await wait_frames(32)
	check(g.arts.cd[g.arts.slots[1]]>0.,"movie casts T")
	tap(KEY_SPACE)
	await wait_frames(17)
	tap(KEY_ESCAPE)
	await wait_frames(28)
	check(g.mode=="pause","movie pause")
	tap(KEY_DOWN)
	await wait_frames(13)
	tap(KEY_UP)
	await wait_frames(14)
	tap(KEY_ENTER)
	await wait_frames(16)
