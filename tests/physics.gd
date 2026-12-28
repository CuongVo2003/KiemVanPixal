extends SceneTree
## Exercise the same capsule, static shapes and fixed tick used during play.
const DT := 1.0 / 60.0
const Motor=preload("res://game/character_motor.gd")
var game
var body: Motor
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("%s at %s, velocity %s" % [label, body.position, body.velocity])
	else:
		print("OK ",label)

func travel(direction: Vector3, ticks: int) -> void:
	for i in ticks:
		body.advance(direction * Motor.SPEED * DT, DT)

func floor_checks() -> void:
	body.spawn(Vector3(-4,2,0))
	travel(Vector3.ZERO,5)
	check(body.state==Motor.State.FALLING and body.velocity.y<0 and game.hero.y<2,"Gravity while idle")
	var contacts := 0
	for i in 60:
		travel(Vector3.ZERO,1)
		if body.landed: contacts+=1
	check(contacts==1 and body.is_on_floor() and absf(game.hero.y)<.01 and body.velocity.y==0,"Single landing, stable feet")
	var start: Vector3=game.hero
	travel(Vector3.RIGHT,60)
	check(absf(game.hero.x-start.x-Motor.SPEED)<.01,"Flat ground run speed")
	for side in [1,-1]:
		body.spawn(Vector3(-.6 if side==1 else 6.6,0,.37))
		var grounded := true
		var peak := 0.
		var max_step := 0.
		for i in 105:
			var before := body.position.y
			travel(Vector3.RIGHT*side,1)
			peak=maxf(peak,body.position.y)
			max_step=maxf(max_step,absf(body.position.y-before))
			grounded=grounded and body.is_on_floor()
		check(grounded and absf(peak-.49)<.015 and max_step<.035,"Smooth grounded arch in direction %d"%side)
		check((body.position.x-3.)*side>3.55 and absf(body.position.y)<.01,"Reach the opposite bank %d"%side)
	body.spawn(Vector3(1.4,.6,0))
	travel(Vector3.ZERO,25)
	var rest := body.position
	travel(Vector3.ZERO,90)
	check(body.position.distance_to(rest)<.005 and body.floor_up.x<-.1,"Hold position on a slope")
	# A second floor in the test only. Both landings use identical XZ.
	body.spawn(Vector3(-5,1,2))
	travel(Vector3.ZERO,45)
	check(body.is_on_floor() and absf(body.position.y)<.01,"Walkable ground below a platform")
	travel(Vector3.RIGHT,24)
	check(body.position.x>-3.4 and absf(body.position.y)<.01,"Pass below an overhead floor")
	body.spawn(Vector3(-5,4,2))
	travel(Vector3.ZERO,45)
	check(body.is_on_floor() and absf(body.position.y-2.5)<.01,"Land on the upper surface")
	travel(Vector3.RIGHT,22)
	check(body.state==Motor.State.FALLING,"Leave a ledge without snapping to the lower floor")
	travel(Vector3.ZERO,45)
	check(body.is_on_floor() and absf(body.position.y)<.01,"Land after dropping off a ledge")
	body.spawn(Vector3(-11,0,2))
	travel(Vector3.RIGHT,65)
	check(body.position.x< -9 and body.position.y<.05,"Cannot run up a 60 degree slope")

func obstacle_checks() -> void:
	body.spawn(Vector3(6,0,0))
	travel(Vector3.FORWARD,35)
	check(body.position.z> -1.18 and body.position.z< -1.1 and not game.run,"East lamp stops movement and run animation")
	body.spawn(Vector3(game.villagers[0].x,0,0))
	travel(Vector3.FORWARD,25)
	check(body.position.distance_to(game.villagers[0])>=.629,"NPC capsule blocks the player")
	body.spawn(Vector3(-2.8,0,-1.5))
	travel(Vector3.RIGHT,3)
	check(game.run,"Running before dialogue")
	game.talk()
	game.pose()
	check(game.mode=="talk" and not game.run and game.actors[0][0].texture==game.textures[0],"Dialogue returns to idle immediately")
	# Dialogue stays modal until dismissed. Reopening it would freeze both dodges.
	var close := InputEventKey.new()
	close.keycode = KEY_ESCAPE
	close.pressed = true
	game._unhandled_input(close)
	for side in [-1,1]:
		body.spawn(Vector3(3,.49,0))
		game.facing=Vector3.BACK*side
		game.begin("dodge")
		for i in 21: game.step(DT)
		check(body.is_on_floor() and body.position.z*side>.84 and body.position.z*side<.89,"Dodge stops at rail %d"%side)
		body.knockback(Vector3.BACK*side*.48)
		check(absf(body.position.z)<.89,"Knockback respects rail %d"%side)
	body.spawn(Vector3(-.6,0,2.8))
	body.advance(Vector3.RIGHT*1.32,DT)
	check(body.position.x<0,"Fast strike cannot cross bank guard")
	body.spawn(Vector3(-10,0,1))
	travel(Vector3.LEFT,60)
	check(absf(body.position.x+12.4)<.02,"West boundary")
	travel(Vector3(1,0,1).normalized(),100)
	check(absf(body.position.z-3.9)<.02 and body.position.x> -8,"Slide along boundary")
	game.retry()
	check(body.velocity==Vector3.ZERO and body.previous==game.hero and body.state==Motor.State.IDLE,"Retry resets motion and render history")

func riverside_checks() -> void:
	var route=game.village.route
	for x in [1.12,2.81]:
		body.spawn(Vector3(x,route.LOW,2.1))
		travel(Vector3.FORWARD,60)
		check(body.position.z< -2.1 and body.is_on_floor() and absf(body.position.y-route.LOW)<.01,"Clear the bridge supports at x=%s"%x)
	for z in [4.,0.,-2.4,-6.,-10.,-11.]:
		body.spawn(Vector3(1.94,route.ramp_y(z),z))
		travel(Vector3.ZERO,3)
		body.advance(Vector3.RIGHT*1.32,DT)
		check(body.position.x>2.8 and body.position.x<2.85 and body.is_on_floor(),"Riverside rail at z=%s"%z)
	for pos in [Vector3(-3.65,0,4.4),Vector3(-1,route.HIGH,-6.6),Vector3(1.94,route.HIGH,-10.3)]:
		body.spawn(pos)
		travel(Vector3.ZERO,3)
		var direction:=Vector3.RIGHT if pos.x< -3. else Vector3.BACK
		body.advance(direction*.7,DT)
		check(body.is_on_floor() and body.position.y<pos.y-.18,"Heavy strike remains on descending ground")

func contact_checks() -> void:
	game.hero=Vector3(9,0,0)
	game.enemy=Vector3(10,1.5,0)
	game.move="heavy"
	game.facing=Vector3.RIGHT
	game.strike()
	check(game.wolf_hp==game.WOLF_HP,"Melee rejects vertical separation")
	var wave={"pos":game.hero,"dir":Vector3.RIGHT,"age":.06,"landed":false}
	game.check_wave(wave,0.)
	check(not wave.landed and game.wolf_hp==game.WOLF_HP,"Wave rejects vertical separation")
	game.hero=Vector3(6,0,-.8)
	game.enemy=Vector3(6,0,-2.4)
	game.facing=Vector3.FORWARD
	game.strike()
	check(game.wolf_hp==game.WOLF_HP,"Lamp blocks a direct strike")
	game.hero=game.villagers[0]+Vector3.UP*1.4
	check(game.nearest()==-1,"Dialogue rejects vertical separation")

func _initialize():
	await process_frame
	game=load("res://game/village.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	body=game.motor
	var slab:=BoxShape3D.new()
	slab.size=Vector3(2,.2,2)
	game.village.floor_surface("TestPlatform",slab)
	game.village.get_node("TestPlatform").position=Vector3(-5,2.4,2)
	var steep:=BoxShape3D.new()
	steep.size=Vector3(3,.2,2)
	game.village.floor_surface("Steep",steep)
	var hill=game.village.get_node("Steep")
	hill.position=Vector3(-9,1,2)
	hill.rotation_degrees.z=60
	await physics_frame
	game.start()
	floor_checks()
	obstacle_checks()
	riverside_checks()
	contact_checks()
	print("Physics: ",checks-failures," passed, ",failures," failed")
	game.queue_free()
	await process_frame
	quit(1 if failures or checks!=41 else 0)
