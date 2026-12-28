extends SceneTree
const DT=1./60.
var g
var checks:=0
var errors:=0

func check(ok: bool,label: String):
	checks+=1
	if not ok:
		errors+=1
		push_error(label)
	else: print("OK ",label)

func key(k):
	var ev:=InputEventKey.new()
	ev.keycode=k
	ev.pressed=true
	g._unhandled_input(ev)

func warp(p: Vector3):
	g.hero=p
	g.motor.advance(Vector3.ZERO,DT)

func _initialize():
	await process_frame
	g=load("res://game/village.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	await physics_frame
	g.start()
	g.opening=0.
	key(KEY_TAB)
	check(not g.combat.locked,"No lock from village")
	warp(Vector3(4.4,g.Village.deck(4.4),0))
	key(KEY_TAB)
	check(g.combat.locked and g.facing.x>.99,"Sight across the bridge")
	for view in 4:
		g.cam.select_view(view,true)
		g.show_scene(.9)
		var visible:=Rect2(60,132,1800,810)
		check(visible.has_point(g.cam.unproject_position(g.hero+Vector3.UP)) and visible.has_point(g.cam.unproject_position(g.enemy+Vector3.UP)),"Pair framed in preset %d"%view)
	key(KEY_ESCAPE)
	key(KEY_TAB)
	check(g.combat.locked,"Menu blocks retargeting")
	key(KEY_ESCAPE)
	warp(Vector3(1.9,g.village.route.LOW,0))
	g.step(DT)
	check(not g.combat.locked,"Release when out of sight")
	g.enemy=Vector3(1.9,g.Village.deck(1.9),0)
	key(KEY_TAB)
	check(not g.combat.locked and not g.combat.pounce(g),"No lock or pounce across stacked floors")
	g.move="counter"
	g.strike()
	check(g.wolf_hp==360,"Counter cannot penetrate the deck")
	g.retry()
	warp(Vector3(6,0,-.8))
	g.enemy=Vector3(6,0,-2.4)
	key(KEY_TAB)
	check(not g.combat.locked,"Lantern breaks sight")
	var wave={"dir":Vector3.FORWARD,"pos":g.hero,"landed":false,"age":.12}
	g.check_wave(wave,0.)
	check(not wave.landed,"Barrier blocks wave")
	g.retry()
	warp(g.crossing.TOP)
	g.enemy=g.crossing.FOOT
	for i in 40: g.step(DT)
	check(g.ai=="idle" and not g.combat.can_lock(g),"No aggro on shelf")
	for i in 18: g.motor.advance(Vector3.BACK*.08,DT)
	check(g.hero.z< -8.1 and g.hero.y>1.79,"Safe lip on foot")
	warp(g.crossing.WEST)
	g.facing=Vector3.RIGHT
	key(KEY_SPACE)
	for i in 25: g.step(DT)
	check(g.hero.x<2.9 and g.hero.y>1.79,"Dodge cannot fall into the gap")
	warp(g.crossing.WEST)
	key(KEY_E)
	for i in 22: g.step(DT)
	var air=g.hero
	key(KEY_ESCAPE)
	for i in 10: g.step(DT)
	check(g.hero==air and g.crossing.active,"Pause freezes the jump")
	g.retry()
	check(not g.crossing.active and g.motor.get_collision_mask_value(5),"Retry restores the gates")
	warp(Vector3(8.1,0,-5.8))
	for i in 156: g.step(DT)
	check(g.enemy.z< -3.2 and absf(g.enemy.x-8.1)<.9,"Pursue down the bamboo passage")
	g.retry()
	warp(Vector3(9.5,0,-.3))
	key(KEY_TAB)
	g.wolf_hp=1
	key(KEY_J)
	for i in 12: g.step(DT)
	check(g.ai=="dead" and not g.combat.locked,"Drop lock on death")
	print("Engagement: ",checks-errors,"/",checks)
	g.queue_free()
	await process_frame
	quit(1 if errors else 0)
