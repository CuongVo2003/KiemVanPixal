extends SceneTree

var g
var checks=0
var failed=0

func check(ok,label):
	checks+=1
	if not ok:
		failed+=1
		push_error(label)
	else:
		print("OK ",label)

func key(k):
	var ev=InputEventKey.new()
	ev.pressed=true
	ev.keycode=k
	g._unhandled_input(ev)

func scroll(button):
	var ev=InputEventMouseButton.new()
	ev.button_index=button
	ev.pressed=true
	g._unhandled_input(ev)

func camera_checks():
	var c=g.cam
	var home=g.hero
	check(c.selected==3 and is_equal_approx(c.rotation_degrees.x,-32.),"HD-2D default")
	check(c.fov>20. and c.fov<21. and is_equal_approx(c.rotation_degrees.y,-8.),"Long lens and oblique framing")
	check(c.atmosphere.fog_depth_begin>26. and c.atmosphere.fog_depth_end>40.,"Fog tracks dolly distance")
	var lamp=g.village.occlusion.get_pixel(roundi(20.12*16),roundi(10.35*16)).r
	var lane=g.village.occlusion.get_pixel(17*16,12*16).r
	check(lamp>.7 and lane<.2,"Lantern base darkened, path clear")
	check(g.actors[0][0].material_override.get_shader_parameter("sprite")==g.textures[0],"Silk shader uses active sprite")
	key(KEY_2)
	g.show_scene(.6)
	var old=Vector3(home.x,5.18,13.2+home.z*.83)
	check(c.position.distance_to(old)<.001 and is_equal_approx(c.rotation_degrees.x,-17.7),"Original framing")
	key(KEY_1)
	g.show_scene(.2)
	var pose=c.transform
	check(c.rotation_degrees.x>-17.7 and c.rotation_degrees.x< -9.,"Smooth transition")
	key(KEY_3)
	g.show_scene(0)
	check(c.transform.is_equal_approx(pose),"Reverse during transition without jumping")
	g.show_scene(.56)
	check(is_equal_approx(c.rotation_degrees.x,-45.),"High angle")
	scroll(MOUSE_BUTTON_WHEEL_UP)
	check(c.selected==2,"Wheel upper limit")
	scroll(MOUSE_BUTTON_WHEEL_DOWN)
	check(c.selected==3,"Wheel steps through HD-2D")
	scroll(MOUSE_BUTTON_WHEEL_DOWN)
	check(c.selected==1,"Wheel selects classic")
	scroll(MOUSE_BUTTON_WHEEL_DOWN)
	scroll(MOUSE_BUTTON_WHEEL_DOWN)
	g.show_scene(.6)
	check(c.selected==0 and is_equal_approx(c.rotation_degrees.x,-9.),"Wheel lower limit")
	key(KEY_ESCAPE)
	key(KEY_3)
	scroll(MOUSE_BUTTON_WHEEL_UP)
	check(c.selected==0,"No view changes while paused")
	key(KEY_ESCAPE)
	for view in 4:
		var lag=[]
		for hz in [30,144]:
			g.focus=home
			key(KEY_1+view)
			for n in hz:
				g.hero=home+Vector3.RIGHT*4.32*(n+1)/hz
				g.show_scene(1./hz)
			lag.append(g.hero.x-c.position.x)
		check(absf(lag[0]-lag[1])<.065,"Follow lag at 30 and 144 Hz, view %d"%(view+1))
	g.hero=home
	g.focus=home
	key(KEY_2)
	g.show_scene(.6)
	check(c.position.distance_to(old)<.001 and g.hp==120 and g.qi==100 and g.move=="","Restore framing without combat input")

func tick(n):
	for i in n:
		g.step(1./60.)

func sword_checks():
	g.retry()
	g.hero=Vector3(9.5,0,-.3)
	g.ai="recover"
	g.timer=3.
	key(KEY_J)
	tick(16)
	key(KEY_J)
	tick(26)
	check(g.combo==2 and g.wolf_hp==305,"Queued follow-through on the second swing")
	key(KEY_J)
	tick(26)
	check(g.combo==3 and g.wolf_hp==262 and g.ai=="recover","Third hit staggers the wolf")
	tick(55)
	check(g.combo==0,"Combo expires")
	g.retry()
	g.hero=Vector3(9.3,0,-.3)
	key(KEY_SPACE)
	g.hurt()
	tick(20)
	g.stamina=0.
	key(KEY_K)
	tick(9)
	check(g.move=="counter" and g.counter_window==0. and g.wolf_hp==281,"Perfect dodge grants one free counter")
	g.retry()
	g.hero=Vector3(5.8,0,0.)
	key(KEY_Q)
	tick(12)
	check(g.wolf_hp==360,"Wave still travelling")
	tick(14)
	check(g.wolf_hp==270,"Swept wave contact")
	tick(25)
	check(g.wolf_hp==270,"Wave deals damage once")
	g.retry()
	g.hero=Vector3(6.,0,-.3)
	key(KEY_Q)
	tick(12)
	g.enemy.z=3.5
	tick(20)
	check(g.wolf_hp==360,"Wolf can leave the wave path")
	g.retry()
	g.hero=Vector3(6.,0,-.3)
	key(KEY_J)
	tick(16)
	check(g.wolf_hp==360,"Melee misses out of reach")
	g.retry()
	g.hero=Vector3(-2.92,0,.44)
	g.facing=Vector3.FORWARD
	g.pose()
	check(g.actors[0][0].texture==g.textures[17],"Back pose")
	g.facing=Vector3.BACK
	g.pose()
	check(g.actors[0][0].texture==g.textures[21],"Front pose")
	g.quest=0
	g.dodges=0

func _initialize():
	await process_frame
	g=load("res://game/village.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	await physics_frame
	check(g.mode=="title","Title")
	key(KEY_ENTER)
	check(g.mode=="play","Start")
	camera_checks()
	sword_checks()
	g.hero=Vector3(-.6,0,2)
	for i in 30: g.motor.advance(Vector3.RIGHT*.07,1./60.)
	check(g.hero.x<0. and g.motor.is_on_floor(),"Stream blocks movement")
	g.hero=Vector3.ZERO
	# The arch is longer than its X projection. Use the actual run speed.
	for i in 100: g.motor.advance(Vector3.RIGHT*g.Motor.SPEED/60.,1./60.)
	check(g.hero.x>6.9 and g.motor.is_on_floor(),"Cross bridge")
	g.hero=Vector3(-2,0,-1)
	key(KEY_E)
	key(KEY_E)
	key(KEY_E)
	check(g.quest==1 and g.mode=="play","Elder quest")
	g.hp=42
	g.hero=Vector3(-6,0,-1)
	key(KEY_E)
	key(KEY_E)
	check(g.hp==120 and g.quest==1,"Herbalist")
	key(KEY_ESCAPE)
	key(KEY_Q)
	tick(12)
	check(g.mode=="pause" and g.qi==100,"Pause locks combat")
	key(KEY_ESCAPE)
	g.hero=Vector3(9.6,0,-.3)
	key(KEY_J)
	tick(12)
	check(g.wolf_hp==335 and g.stamina==90,"Light attack lands once")
	tick(14)
	key(KEY_K)
	tick(27)
	check(g.hp<120 and g.elapsed<.39 and g.wolf_hp==335,"Incoming leap delays heavy contact during hit stop")
	g.retry()
	g.hero=Vector3(9.6,0,-.3)
	key(KEY_K)
	tick(27)
	check(g.wolf_hp==301 and g.stamina==74,"Heavy attack connects during windup")
	g.retry()
	g.hero=Vector3(6,0,0)
	key(KEY_Q)
	tick(21)
	check(g.wolf_hp==270 and g.cooldown>3.3 and g.qi<63,"Skill cost and damage")
	tick(30)
	key(KEY_Q)
	check(g.move!="skill","Cooldown")
	g.stamina=1
	key(KEY_SPACE)
	check(g.move!="dodge","Stamina gate")
	g.stamina=100
	key(KEY_SPACE)
	g.hurt()
	check(g.hp==120 and g.dodges==1,"Invulnerable dodge")
	g.retry()
	g.hero=Vector3(10,0,0)
	tick(5)
	check(g.ai=="windup","Windup")
	for i in 1200:
		g.step(1./60.)
		if g.mode=="defeat": break
	check(g.mode=="defeat","Wolf can defeat idle player")
	key(KEY_ENTER)
	check(g.mode=="play" and g.hp==g.MAX_HP and g.wolf_hp==g.WOLF_HP,"Retry")
	# A simulated player uses the real action handlers against an active wolf.
	for i in 1800:
		if g.mode!="play" or g.wolf_hp<=0: break
		if g.move=="":
			if g.ai=="windup" and g.timer<.17: key(KEY_SPACE)
			elif g.qi>=40 and g.cooldown<=0: key(KEY_Q)
			elif g.hero.distance_to(g.enemy)<2.7 and g.stamina>=26: key(KEY_K)
			elif g.hero.distance_to(g.enemy)<2.1 and g.stamina>=10: key(KEY_J)
		g.step(1./60.)
	check(g.quest==2 and g.hp>0,"Full encounter won")
	tick(75)
	g.hero=Vector3(-2,0,-1)
	key(KEY_E)
	key(KEY_E)
	check(g.mode=="victory","Report back and finish")
	print("Results: ",checks-failed," passed, ",failed," failed")
	g.queue_free()
	await process_frame
	quit(1 if failed else 0)
