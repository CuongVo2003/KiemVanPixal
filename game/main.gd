extends Node3D
const Village=preload("res://game/world.gd")
var village=Village.new()
var cam=preload("res://game/village_camera.gd").new()
var vista=TextureRect.new()
var hero=Vector2(-2.92,.44)
var enemy=Vector2(11.3,-.3)
var villagers=[Vector2(-1.12,-1.64),Vector2(-6.3,-1.63)]
var actors=[]
var textures=[]
var t=0.
var focus=hero
var sword=preload("res://game/sword_fx.gd").new()
var shake=0.
var demo=OS.get_cmdline_user_args() if OS.has_feature('editor') else PackedStringArray()
var last=0
var frames=[]
var hud_layer=CanvasLayer.new()
var ui
var mode="title"
var opening=0.
var samples_changed=0
var previous_pixel=Color.BLACK

func _ready():
	var sky=CanvasLayer.new()
	sky.layer=-2
	add_child(sky)
	sky.add_child(vista)
	vista.texture=preload("res://art/vista.png")
	vista.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	vista.size=Vector2(2290,490)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	var e=env.environment
	e.background_mode=Environment.BG_CANVAS
	e.background_canvas_max_layer=-2
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("9bb9d0")
	e.ambient_light_energy=.52
	e.fog_enabled=true
	e.fog_mode=Environment.FOG_MODE_DEPTH
	cam.atmosphere=e
	e.fog_depth_curve=1.46
	e.fog_light_color=Color("bad8cf")
	e.fog_density=.8
	env.name="Atmosphere"
	add_child(env)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-34,-62,0)
	sun.light_color=Color("ffdfad")
	sun.light_energy=1.
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=43
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias=.045
	add_child(sun)
	add_child(cam)
	cam.current=true
	if "low" in demo: cam.select_view(cam.View.LOW,true)
	if "classic" in demo: cam.select_view(cam.View.CLASSIC,true)
	if "high" in demo: cam.select_view(cam.View.HIGH,true)
	add_child(village)
	village.build()
	add_child(sword)
	for i in 25:
		textures.append(load("res://art/p%d.png"%i))
	for i in 4:
		var body=Sprite3D.new()
		body.pixel_size=.0168 if i!=3 else .021
		body.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		body.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.material_override=village.shader("silk")
		body.material_override.render_priority=2
		add_child(body)
		var shadow=MeshInstance3D.new()
		shadow.mesh=PlaneMesh.new()
		shadow.mesh.size=Vector2(1.22,.67) if i!=3 else Vector2(2.24,1.12)
		shadow.material_override=village.shader("shadow")
		shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shadow)
		# Keep the shadow caster upright to stop the billboard turning towards the sun.
		var caster=Sprite3D.new()
		caster.pixel_size=body.pixel_size
		caster.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		caster.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		add_child(caster)
		actors.append([body,shadow,caster])
	var overlay=CanvasLayer.new()
	add_child(overlay)
	var grade=ColorRect.new()
	grade.size=Vector2(1920,1080)
	grade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	grade.material=village.shader("vignette")
	overlay.add_child(grade)
	if "arena" in demo: hero=Vector2(9.,0)
	if "bridge" in demo: hero=Vector2(3.,0)
	if "edge" in demo: hero=Vector2(15.45,-.08)
	focus=hero
	setup()
	show_scene(0)

func point(p):
	return Vector3(p.x,Village.deck(p.x),p.y)

func actor(i,p,frame,flip,lift=0.):
	var body=actors[i][0]
	if body.texture!=textures[frame]:
		body.texture=textures[frame]
		body.material_override.set_shader_parameter("sprite",body.texture)
	body.flip_h=flip
	body.material_override.set_shader_parameter("side",-1. if flip else 1.)
	body.offset=Vector2(0,body.texture.get_height()*.5)
	body.position=point(p)+Vector3.UP*(.018+lift)
	var caster=actors[i][2]
	caster.texture=body.texture
	caster.flip_h=flip
	caster.offset=body.offset
	caster.position=body.position
	actors[i][1].position=point(p)+Vector3.UP*.038
	actors[i][1].rotation.z=atan((Village.deck(p.x+.05)-Village.deck(p.x-.05))*10.)

func show_scene(dt):
	var target=hero
	if cam.selected==cam.View.JOURNEY and ai not in ["idle","dead"]:
		target += (enemy-hero).limit_length(4.)*.27
	focus=focus.lerp(target,1.-exp(-dt*6.8))
	cam.follow(dt,point(focus),opening,shake,vista)
	actor(1,villagers[0],1,true)
	actor(2,villagers[1],2,false)
	pose()
	for group in actors:
		group[0].material_override.set_shader_parameter("tint",group[0].modulate)
	sword.refresh(self)

func _process(dt):
	var f=Engine.get_process_frames()
	t+=dt
	step(minf(dt,.05))
	sounds.distance_to_water(absf(hero.x-3.))
	show_scene(dt)
	if "shot" in demo and f==14 and sounds.brook.is_inside_tree():
		sounds.brook.stop()
	if "shot" in demo and f==24:
		get_viewport().get_texture().get_image().save_png("res://build/"+demo[-1].get_file()+".png")
		get_tree().quit()
	if "bench" in demo:
		if "readback" in demo:
			var pix=get_viewport().get_texture().get_image().get_pixel(1161,571)
			if pix!=previous_pixel: samples_changed+=1
			previous_pixel=pix
		RenderingServer.force_sync()
		var now=Time.get_ticks_usec()
		if f>50: frames.append(now-last)
		last=now
		if f==350:
			var total=frames.reduce(func(a,b): return a+b,0)
			frames.sort()
			print("sample changes ",samples_changed," BENCH ",get_viewport().get_texture().get_size()," frames ",frames.size()," mean FPS ",frames.size()*1e6/total," p95 ms ",frames[284]/1000.," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			get_tree().quit()



const MAX_HP=120.
const WOLF_HP=360.
const LEAP_SPAN=3.22
const WAVE_TIME=.19
const MOVES={
	"counter":[.5,.108,79.,3.72,0.,1.32],
	"light":[.35,.106,25.,2.36,10.,.43],
	"heavy":[.76,.39,59.,2.96,26.,.7],
	"skill":[.7,.175,90.,6.7,0.,.19],
	"dodge":[.32,.0,0.,0.,22.,2.62]
}
var hp=MAX_HP
var qi=100.
var stamina=100.
var cooldown=0.
var rest=0.
var immune=0.
var flash=0.
var freeze=0.
var move=""
var elapsed=0.
var facing=Vector2.RIGHT
var run=false
var stride=0.
var wolf_hp=WOLF_HP
var ai="idle"
var timer=0.
var aim=Vector2.LEFT
var warning_time=.65
var wolf_flash=0.
var hit=false
var attack_no=0
var dying=0.
var quest=0
var npc=-1
var page=0
var lines=[]
var notice=""
var notice_time=0.
var pending=""
var buffer=0.
var effects=[]
var sounds=preload("res://game/sound.gd").new()
var battle_time=0.
var dodges=0
var damage_taken=0
var retries=0
var shake_enabled=true
var after=0.
var combo=0
var combo_time=0.
var counter_window=0.
var feedback=true

func setup():
	if not demo.is_empty() and not "angles" in demo: mode="play"
	add_child(sounds)
	ui=preload("res://game/hud.gd").new()
	ui.game=self
	hud_layer.layer=3
	add_child(hud_layer)
	hud_layer.add_child(ui)
	if "combat" in demo:
		hero=Vector2(9.32,.3)
		focus=hero
		quest=1
		begin("skill")
	if "bench" in demo: quest=1
	if "pause" in demo: mode="pause"
	if "title" in demo: mode="title"
	if "dialog" in demo:
		hero=Vector2(-2,-1)
		talk()

func start():
	mode="play"
	opening=.72
	sounds.play("menu")

func nearest():
	var best=-1
	var dist=2.04
	for i in 2:
		var d=hero.distance_to(villagers[i])
		if d<dist:
			dist=d
			best=i
	return best

func talk():
	if mode=="talk":
		page+=1
		if page==lines.size():
			mode="play"
			if npc==0:
				if quest==0: quest=1
				elif quest==2: mode="victory"
			else:
				hp=MAX_HP
				stamina=100.
				qi=100.
				say("Đã hồi phục sinh lực, linh lực và thể lực")
				sounds.play("skill",.78)
		return
	if move!="": return
	npc=nearest()
	if npc<0: return
	page=0
	mode="talk"
	facing=hero.direction_to(villagers[npc])
	if npc==1:
		lines=["Ta vẫn hái thuốc bên kia suối, cho đến khi nghe tiếng tru trong rặng trúc. Uống chén này đi, đường còn dài."]
	elif quest==2:
		lines=["Tiếng sáo của bọn trẻ lại vang bên cầu rồi. Ân tình này, người Trúc Khê sẽ ghi nhớ."]
	elif quest==0:
		lines=["Đêm qua, một con Xích Diệm Lang từ núi xuống. Sáng nay, chẳng ai dám qua cầu hái thuốc.","Thiếu hiệp, hãy qua cầu phía đông trừ yêu giúp dân làng. Khi nó hạ thấp đầu, hãy né sang bên."]
	else:
		lines=["Qua cầu đỏ về phía đông sẽ tới rừng trúc. Hãy chờ nó vồ hụt rồi dùng trọng kiếm."]
	sounds.play("menu")

func say(s):
	notice=s
	notice_time=2.

func _unhandled_input(e):
	if mode=="title":
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			start()
			return
		if e is InputEventKey and e.pressed and not e.echo:
			if e.keycode in [KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:
				start()
				return
			if e.keycode==KEY_ESCAPE:
				get_tree().quit()
				return
	if e is InputEventMouseButton and e.pressed and mode=="play":
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: cam.cycle(1)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: cam.cycle(-1)
		if e.button_index==MOUSE_BUTTON_LEFT: queue_move("light")
		if e.button_index==MOUSE_BUTTON_RIGHT: queue_move("heavy")
	if not e is InputEventKey or not e.pressed or e.echo: return
	var k=e.keycode
	if k==KEY_F11:
		var win=get_window()
		win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		if win.mode==Window.MODE_WINDOWED:
			win.size=Vector2i(1280,720)
			win.move_to_center()
		return
	if k==KEY_M:
		AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
		return
	if k==KEY_ESCAPE or k==KEY_F1:
		if mode=="play": mode="pause"
		elif mode=="pause": mode="play"
		elif mode=="talk": mode="play"
		elif mode in ["victory","defeat"]: get_tree().quit()
		return
	if mode=="pause":
		if k==KEY_X: get_tree().quit()
		if k==KEY_R: shake_enabled=not shake_enabled
		if k==KEY_F: feedback=not feedback
		if k==KEY_ENTER: mode="play"
		return
	if mode=="defeat" or mode=="victory":
		if k==KEY_ENTER or k==KEY_R:
			if mode=="defeat": retry()
			else: get_tree().reload_current_scene()
		return
	if k==KEY_E or k==KEY_ENTER:
		talk()
		return
	if mode!="play": return
	match k:
		KEY_1,KEY_KP_1: cam.select_view(cam.View.LOW)
		KEY_2,KEY_KP_2: cam.select_view(cam.View.CLASSIC)
		KEY_3,KEY_KP_3: cam.select_view(cam.View.HIGH)
		KEY_4,KEY_KP_4: cam.select_view(cam.View.JOURNEY)
		KEY_J: queue_move("light")
		KEY_K: queue_move("heavy")
		KEY_Q: queue_move("skill")
		KEY_SPACE: queue_move("dodge")

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and demo.is_empty() and is_node_ready() and DisplayServer.get_name()!="headless":
		mode="pause"

func retry():
	retries+=1
	combo=0
	combo_time=0.
	counter_window=0.
	buffer=0.
	rest=0.
	shake=0.
	notice_time=0.
	timer=0.
	run=false
	hit=false
	hero=Vector2(5.99,0)
	focus=hero
	enemy=Vector2(11.3,-.3)
	hp=MAX_HP
	wolf_hp=WOLF_HP
	qi=100.
	stamina=100.
	cooldown=0.
	flash=0.
	immune=0.
	freeze=0.
	wolf_flash=0.
	move=""
	pending=""
	effects.clear()
	ai="idle"
	attack_no=0
	facing=Vector2.RIGHT
	aim=Vector2.LEFT
	mode="play"

func input_dir():
	return Vector2(float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))).normalized()

func queue_move(action):
	if move=="" or (action=="dodge" and move!="dodge" and elapsed>=MOVES[move][1]):
		begin(action)
	else:
		pending=action
		buffer=.24 if action=="light" else .16

func begin(action):
	if action=="heavy" and counter_window>0. and wolf_hp>0: action="counter"
	var data=MOVES[action]
	if stamina<data[4]:
		say("Thể lực chưa hồi đủ")
		return
	if action=="skill":
		if cooldown>0 or qi<40:
			say("Kiếm chiêu đang hồi" if cooldown>0 else "Cần 40 linh lực")
			return
		qi-=40
		cooldown=3.8
	if action=="counter":
		counter_window=0.
		sounds.play("skill",1.25)
	if action=="light":
		combo=(combo%3)+1 if combo_time>0. else 1
		combo_time=.81
	else:
		combo=0
		combo_time=0.
	var dir=input_dir()
	if dir!=Vector2.ZERO: facing=dir
	if action!="dodge" and wolf_hp>0 and hero.distance_to(enemy)<data[3]+1.5 and hero.distance_to(enemy)>.01:
		facing=hero.direction_to(enemy)
	if facing==Vector2.ZERO: facing=Vector2.RIGHT
	if action=="dodge":
		immune=.31
		sounds.play("swing",1.4)
	if action=="heavy": sounds.play("swing",.54)
	stamina-=data[4]
	rest=.58
	move=action
	elapsed=0.
	run=false
	pending=""

func fx(kind,p,dir,life,value=0):
	effects.append({"kind":kind,"pos":p,"dir":dir,"duration":life,"age":0.,"value":value,"landed":false})

func strike():
	var data=MOVES[move]
	var special=move=="skill"
	fx(move,hero,facing,.31 if special else (.28 if move!="light" else .21),combo)
	sounds.play("skill" if special else "swing",.69 if move=="heavy" else 1.)
	if special or wolf_hp<=0 or hero.distance_to(enemy)>data[3]: return
	if hero.distance_to(enemy)>.4 and hero.direction_to(enemy).dot(facing)<.25: return
	land_hit(move,facing,combo)

func wave_distance(age):
	return MOVES.skill[3]*clampf(age/WAVE_TIME,0.,1.)

func check_wave(e,previous):
	if e.landed or wolf_hp<=0 or previous>=WAVE_TIME: return
	# Swept contact avoids missing targets when a frame spans the wave front.
	var delta=enemy-e.pos
	var along=delta.dot(e.dir)
	if along<maxf(0.,wave_distance(previous)-.75) or along>minf(MOVES.skill[3],wave_distance(e.age)+.36): return
	if absf(delta.dot(e.dir.orthogonal()))>1.32: return
	e.landed=true
	land_hit("skill",e.dir,0)

func land_hit(action,dir,stage):
	var damage=MOVES[action][2]
	if action=="light": damage+=[0,0,5,18][stage]
	var finish=action=="counter" or (action=="light" and stage==3)
	wolf_hp=maxf(0.,wolf_hp-damage)
	if action!="skill": qi=minf(100.,qi+9.)
	wolf_flash=.14
	freeze=.044 if action=="light" and not finish else .083
	if shake_enabled: shake=.037 if action=="light" and not finish else .095
	fx("impact",enemy,dir,.31)
	fx("number",enemy,dir,.65,int(damage))
	sounds.play("hit",randf_range(.84,1.07))
	if wolf_hp<=0:
		ai="dead"
		quest=2
		dying=.72
		fx("burst",enemy,dir,.78)
		counter_window=0.
		say("Đã trừ Xích Diệm Lang")
	elif finish:
		ai="recover"
		timer=.86
		enemy=limit_wolf(enemy+dir*.65)
		say("Phản kích" if action=="counter" else "Tam liên kích")
	elif ai!="windup" and ai!="leap":
		enemy=limit_wolf(enemy+dir*(.14 if action=="light" else .44))

func limit_wolf(p):
	return p.clamp(Vector2(6.6,-3.12),Vector2(15.32,3.66))

func hurt():
	hit=true
	if immune>0:
		if move=="dodge":
			dodges+=1
			counter_window=1.14
			qi=minf(100.,qi+16.)
			fx("evade",hero,aim,.71)
		return
	var amount=30 if attack_no%3==0 else 23
	hp=maxf(0.,hp-amount)
	damage_taken+=amount
	immune=.66
	flash=.28
	freeze=.073
	if shake_enabled: shake=.12
	fx("wound",hero,aim,.57,amount)
	sounds.play("hit",.57)
	hero=Village.walk(hero,aim*.48)
	if hp<=0:
		mode="defeat"
		move=""

func wolf_step(d):
	var dist=hero.distance_to(enemy)
	timer-=d
	if ai=="idle":
		if hero.x>=5.44 or wolf_hp<WOLF_HP:
			ai="hunt"
			quest=1
		return
	battle_time+=d
	if hero.x<3.25:
		ai="idle"
		enemy=Vector2(11.3,-.3)
		aim=Vector2.LEFT
		wolf_hp=WOLF_HP
		return
	if ai=="hunt":
		aim=enemy.direction_to(hero)
		if dist>2.58:
			enemy=limit_wolf(enemy+aim*d*3.18)
		else:
			ai="windup"
			attack_no+=1
			warning_time=.79 if attack_no%3==0 else .59
			timer=warning_time
			sounds.play("growl",.8)
	elif ai=="windup" and timer<=0:
		timer=.26
		hit=false
		ai="leap"
		sounds.play("swing",.82)
	elif ai=="leap":
		enemy=limit_wolf(enemy+aim*minf(d,d+timer)*LEAP_SPAN/.26)
		if not hit and hero.distance_to(enemy)<1.28: hurt()
		if timer<=0:
			ai="recover"
			timer=.73 if wolf_hp>140 else .47
	elif ai=="recover" and timer<=0:
		ai="hunt"

func step(d):
	ui.queue_redraw()
	opening=maxf(0.,opening-d)
	if mode!="play":
		shake=0.
		return
	shake=move_toward(shake,0.,d*.58)
	if freeze>0:
		freeze-=d
		return
	counter_window=maxf(0.,counter_window-d)
	combo_time=maxf(0.,combo_time-d)
	if combo_time<=0.: combo=0
	for e in effects.duplicate():
		e.age+=d
		if e.kind=="skill": check_wave(e,e.age-d)
		if e.age>=e.duration-.00001: effects.erase(e)
	notice_time-=d
	rest-=d
	buffer-=d
	flash-=d
	dying-=d
	immune-=d
	wolf_flash-=d
	cooldown=maxf(0.,cooldown-d)
	qi=minf(100.,qi+d*3.5)
	if rest<=0: stamina=minf(100.,stamina+d*31.)
	if "bench" in demo:
		hero=Vector2(1.+10.*sin(Engine.get_process_frames()*.037),0)
		immune=1.
	if move=="" and buffer>0 and pending!="":
		var next=pending
		pending=""
		begin(next)
	if move=="":
		var dir=input_dir()
		run=dir!=Vector2.ZERO
		if run:
			facing=dir
			hero=Village.walk(hero,dir*d*4.32)
			var before=int(stride)
			stride+=d*11.6
			if int(stride)!=before and int(stride)%2==0: sounds.play("step",randf_range(.83,1.12))
	else:
		var data=MOVES[move]
		var prev=elapsed
		elapsed+=d
		if move=="dodge":
			after-=d
			if after<=0.:
				after=.045
				fx("trail",hero,facing,.16)
			hero=Village.walk(hero,facing*data[5]*(pow(1.-prev/data[0],2)-pow(maxf(0.,1.-elapsed/data[0]),2)))
		elif prev<data[1] and elapsed>=data[1]:
			hero=Village.walk(hero,facing*minf(data[5],maxf(0.,hero.distance_to(enemy)-1.05)))
			strike()
		if elapsed>=data[0]: move=""
	for p in villagers:
		if p.distance_to(hero)<.63:
			hero=Village.walk(hero,p.direction_to(hero)*(.63-p.distance_to(hero)))
	if wolf_hp>0:
		wolf_step(d)
		if hero.distance_to(enemy)<1.04 and move!="dodge" and ai!="leap":
			enemy=limit_wolf(enemy+hero.direction_to(enemy)*(1.04-hero.distance_to(enemy)))
	if "combat" in demo and not effects.is_empty() and effects[0].age>.12:
		get_viewport().get_texture().get_image().save_png("res://build/combat.png")
		get_tree().quit()

func pose():
	var id=0
	var lift=.009+.012*sin(t*3.)
	if move!="":
		var a=MOVES[move]
		match move:
			"light":
				if combo==2: id=9 if elapsed<a[1] else (7 if elapsed<.23 else 8)
				elif combo==3: id=10 if elapsed<a[1] else (9 if elapsed<.25 else 8)
				else: id=7 if elapsed<a[1] else (8 if elapsed<.24 else 9)
			"counter": id=11 if elapsed<a[1] else (8 if elapsed<.3 else 9)
			"heavy": id=10 if elapsed<a[1] else (9 if elapsed<.62 else 7)
			"dodge": id=11
			"skill": id=7 if elapsed<a[1] else 12
	elif run:
		id=[4,5,6,5][int(stride)%4]
		lift=.055*absf(sin(stride*PI*.5))
	# Full front/back poses for movement on the depth axis.
	var vertical=absf(facing.y)>.88 and move==""
	if vertical:
		id=17 if facing.y<0 else 21
		if run: id+=[1,2,3,2][int(stride)%4]
	if mode=="defeat": id=11
	actor(0,hero,id,facing.x<0 and not vertical,lift)
	actors[0][0].modulate=Color("ff7867") if flash>0 and feedback else (Color(.56,1.,1.,.73) if move=="dodge" else Color.WHITE)
	var beast=3
	if ai=="hunt": beast=13+int(t*8.)%2
	elif ai=="windup": beast=15
	elif ai=="leap": beast=16
	actor(3,enemy,beast,aim.x<0,.35*sin(clampf(timer/.26,0,1)*PI) if ai=="leap" else .018*sin(t*4.))
	for item in actors[3]: item.visible=wolf_hp>0 or dying>0
	actors[3][0].modulate=Color(1.8,.46,.35) if (wolf_flash>0 and feedback) or ai=="windup" else Color.WHITE
	if dying>0: actors[3][0].modulate=Color(2.,1.2,.7,dying/.72)