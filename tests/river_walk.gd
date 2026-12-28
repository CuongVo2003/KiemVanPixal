extends SceneTree
## Traverse both ways using only keyboard events, including the two stacked routes.
var g
var frames: Array[int]=[]
var last_frame := 0
var checks := 0
var errors := 0
var airborne := 0
var largest_step := 0.
var bridge_low := Vector3.ZERO

func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		errors+=1
		push_error("%s at %s" % [label,g.hero])

func key(code: int,down: bool) -> void:
	var event:=InputEventKey.new()
	event.keycode=code
	event.physical_keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func walk(code: int,target: float,height: float,label: String) -> void:
	var axis:=0 if code in [KEY_A,KEY_D] else 2
	var dir:=1 if code in [KEY_D,KEY_S] else -1
	key(code,true)
	for i in 240:
		if (target-g.hero[axis])*dir<.036: break
		var last: Vector3=g.hero
		await physics_frame
		if not g.motor.is_on_floor(): airborne+=1
		largest_step=maxf(largest_step,absf(g.hero.y-last.y))
	key(code,false)
	await physics_frame
	check(absf(g.hero[axis]-target)<.06 and absf(g.hero.y-height)<.055,label)
	print(label," ",g.hero)

func sample() -> void:
	RenderingServer.force_sync()
	var now:=Time.get_ticks_usec()
	if last_frame>0: frames.append(now-last_frame)
	last_frame=now

func _initialize():
	await process_frame
	g=load("res://game/village.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	key(KEY_ENTER,true)
	key(KEY_ENTER,false)
	for i in 4: await physics_frame
	check(g.mode=="play" and g.motor.is_on_floor(),"start on road")
	var low: float=g.village.route.LOW
	var high: float=g.village.route.HIGH
	var profile:="profile" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	if profile: process_frame.connect(sample)
	await walk(KEY_A,-4.75,0.,"apothecary")
	await walk(KEY_S,4.45,0.,"entrance")
	await walk(KEY_D,-1.4,low*.5,"lower steps")
	await walk(KEY_D,1.94,low,"quay")
	await walk(KEY_W,0.,low,"under bridge")
	bridge_low=g.hero
	await walk(KEY_W,-6.375,(low+high)*.5,"slope")
	var still: Vector3=g.hero
	for i in 60: await physics_frame
	check(g.hero.distance_to(still)<.01 and not g.run,"stationary on slope")
	await walk(KEY_W,-11.4,high,"upper terrace")
	await walk(KEY_A,-1.,high,"court")
	await walk(KEY_S,-4.55,high*.5,"upper steps")
	await walk(KEY_S,.44,0.,"elder")
	await walk(KEY_W,-11.4,high,"reverse steps")
	await walk(KEY_D,1.94,high,"reverse court")
	await walk(KEY_S,0.,low,"reverse slope")
	await walk(KEY_S,4.45,low,"reverse quay")
	await walk(KEY_A,-4.75,0.,"reverse lower steps")
	await walk(KEY_W,0.,0.,"reverse entrance")
	await walk(KEY_D,1.94,g.Village.deck(1.94),"over bridge")
	if profile:
		process_frame.disconnect(sample)
		frames.sort()
		var total=frames.reduce(func(a,b): return a+b,0)
		print("River FPS ",frames.size()*1e6/total," frames ",frames.size()," p95 ms ",frames[ceili(.95*frames.size())-1]/1000.)
	check(Vector2(g.hero.x,g.hero.z).distance_to(Vector2(bridge_low.x,bridge_low.z))<.08 and
		g.hero.y-bridge_low.y>2.5,"two independent floors")
	check(airborne==0,"continuous floor contact")
	check(largest_step<.06,"smooth steps")
	check(g.quest==0 and g.ai=="idle" and g.mode=="play","quest and wolf unchanged")
	key(KEY_S,true)
	key(KEY_SPACE,true)
	key(KEY_SPACE,false)
	for i in 28: await physics_frame
	key(KEY_S,false)
	check(g.hero.z>.72 and g.hero.z<.92 and g.hero.y>.3 and g.motor.is_on_floor(),"dodge into bridge rail")
	print("River: ",checks-errors,"/",checks," airborne ticks ",airborne," max vertical step ",largest_step)
	g.sounds.brook.stop()
	for i in 12: await process_frame
	quit(1 if errors else 0)
