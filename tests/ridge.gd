extends SceneTree
## Input-only route. This runner doubles as the gameplay recording.
var g
var failures:=0
var checks:=0

func check(ok: bool,label: String):
	checks+=1
	if not ok:
		failures+=1
		push_error("%s at %s" % [label,g.hero])
	else: print("OK ",label," ",g.hero)

func key(k,down):
	var ev:=InputEventKey.new()
	ev.keycode=k
	ev.physical_keycode=k
	ev.pressed=down
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func tap(k):
	key(k,true)
	key(k,false)

func ticks(n):
	for i in n: await physics_frame

func walk(k,goal: float):
	var axis:=0 if k in [KEY_A,KEY_D] else 2
	var sign_dir:=1 if k in [KEY_S,KEY_D] else -1
	key(k,true)
	for i in 235:
		if (goal-g.hero[axis])*sign_dir<.036: break
		await physics_frame
	key(k,false)
	await ticks(3)
	check(absf(g.hero[axis]-goal)<.065,"Walk to %s"%goal)

func cross(site: int):
	check(g.crossing.nearby(g)==site,"Prompt %d"%site)
	await ticks(16)
	var origin: Vector3=g.hero
	var climb_key:=KEY_W if site==3 else KEY_S
	tap(KEY_E)
	if site>=2:
		await ticks(9)
		check(g.crossing.armed==site and not g.crossing.active and origin.distance_to(g.hero)<.01,"E alone waits at the ladder")
		key(climb_key,true)
	await ticks(27)
	check(g.crossing.active and not g.combat.locked,"Traversal started")
	if site>=2:
		key(climb_key,false)
		await ticks(2)
		var held: Vector3=g.hero
		var pose: int=g.crossing.frame()
		await ticks(9)
		check(g.hero==held and g.crossing.frame()==pose,"Releasing input holds pose and position")
		var reverse_key:=KEY_S if site==3 else KEY_W
		key(reverse_key,true)
		await ticks(6)
		key(reverse_key,false)
		check(g.hero.distance_to(origin)<held.distance_to(origin),"Reverse on the same ladder")
		key(climb_key,true)
	tap(KEY_J)
	check(g.move=="","Block conflicting input")
	for i in 95:
		await physics_frame
		if not g.crossing.active: break
	if site>=2: key(climb_key,false)
	await ticks(5)
	check(g.hero.distance_to(g.crossing.SITES[site^1])<.025 and g.motor.is_on_floor() and g.motor.get_collision_mask_value(5),"Safe grounded arrival")

func _initialize():
	await process_frame
	g=load("res://game/village.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	tap(KEY_ENTER)
	await ticks(52)
	await walk(KEY_D,-1.)
	await walk(KEY_W,-11.6)
	await walk(KEY_D,2.53)
	await cross(0)
	await walk(KEY_D,8.1)
	await walk(KEY_S,-8.48)
	await cross(2)
	await cross(3)
	await walk(KEY_W,-11.6)
	await walk(KEY_A,6.22)
	await cross(1)
	await cross(0)
	await walk(KEY_D,8.1)
	await walk(KEY_S,-8.48)
	await cross(2)
	await walk(KEY_S,-2.66)
	tap(KEY_TAB)
	await ticks(4)
	check(g.combat.locked,"Tab acquires")
	tap(KEY_TAB)
	check(not g.combat.locked,"Tab releases")
	tap(KEY_TAB)
	tap(KEY_Q)
	await ticks(45)
	check(g.wolf_hp<g.WOLF_HP,"Skill follows locked target")
	tap(KEY_SPACE)
	await ticks(4)
	check(g.move=="dodge","Space remains dodge")
	await ticks(40)
	print("Ridge: ",checks-failures,"/",checks)
	g.sounds.brook.stop()
	for i in 12: await process_frame
	quit(1 if failures else 0)
