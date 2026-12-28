extends SceneTree
const DIR="res://build/v0.9.1/Campaign/"
var g
func shot(label:String) -> void:
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	print(label," ",image.get_size()," ",image.save_png(DIR+label+".png"))

func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1920,1080)
	if ResourceLoader.exists("res://game/campaign/launch.tscn"):
		var menu=load("res://game/campaign/launch.tscn").instantiate()
		root.add_child(menu)
		await shot("00-Launch")
		menu.queue_free()
		await process_frame
	g=load("res://game/campaign/campaign.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.save_game.AUTO="res://build/qa.json"
	g.save_game.MANUAL="res://build/qa-hand.json"
	await shot("01-Truc-Khe")
	g.hero=Vector3(.25,0,.48)
	g.focus=g.hero
	await shot("02-Hieu-thuoc")
	g.hero=Vector3(0,0,4.72)
	g.focus=g.hero
	await shot("03-Ben-nuoc")
	g.hero=Vector3(9.33,0,.42)
	g.focus=g.hero
	await shot("04-Cong-thon")
	g.village.mount("herbalist_home","from_lane")
	await shot("05-Nha-lao")
	g.village.mount("truc_khe","start")
	await wait_physics()
	g.story.interact(g)
	await shot("06-Hoi-thoai")
	g.sounds.music_enabled=false
	g.sounds.music.stop()
	for channel in g.sounds.pool: channel.stop()
	g.sounds.brook.stop()
	await create_timer(.32,true,false,true).timeout
	g.queue_free()
	for i in 4: await process_frame
	quit()

func wait_physics() -> void:
	for i in 6: await physics_frame
