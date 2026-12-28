extends Node3D
const Village=preload("res://game/world.gd")
var village
var campaign := false
var rendering=preload("res://game/hd_render.gd").new()
var cam=preload("res://game/village_camera.gd").new()
var vista=TextureRect.new()
const Motor=preload("res://game/character_motor.gd")
var motor=Motor.new()
var story=preload("res://game/chronicle.gd").new()
var save_game=preload("res://game/journey_save.gd").new()
var pathway=preload("res://game/inner_path.gd").new()
var arts=preload("res://game/cultivation.gd").new()
var trial=preload("res://game/qilin_trial.gd").new()
var combat=preload("res://game/engagement.gd").new()
var crossing=preload("res://game/crossing.gd").new()
var hero: Vector3:
	get: return motor.position
	set(value): motor.spawn(value)
var enemy=Vector3(11.3,0,-.3)
var villagers=[Vector3(-1.94,0,-1.64),Vector3(-6.3,0,-1.63)]
var actors=[]
var textures=[]
var t=0.
var focus:=Vector3.ZERO
var sword=preload("res://game/sword_fx.gd").new()
var shake=0.
var demo=OS.get_cmdline_user_args() if OS.has_feature('editor') else PackedStringArray()
var last=0
var frames=[]
var physics_samples: Array[int]=[]
var hud_layer=CanvasLayer.new()
var ui
var mode="title"
var opening=0.
var samples_changed=0
var previous_pixel=Color.BLACK
const QA_DIR="res://build/v0.9.0/"

func _ready():
	if get_tree().has_meta("mode_picker"): demo=PackedStringArray()
	if not demo.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(QA_DIR))
	var sky=CanvasLayer.new()
	sky.layer=-2
	add_child(sky)
	sky.add_child(vista)
	vista.texture=preload("res://art/vista.png")
	vista.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	vista.size=Vector2(2290,490)
	add_child(cam)
	rendering.install(self,cam)
	cam.atmosphere=rendering.atmosphere
	cam.current=true
	if "low" in demo: cam.select_view(cam.View.LOW,true)
	if "classic" in demo: cam.select_view(cam.View.CLASSIC,true)
	if "high" in demo: cam.select_view(cam.View.HIGH,true)
	if village==null: village=Village.new()
	add_child(village)
	village.build()
	add_child(motor)
	add_child(combat.wolf)
	add_child(combat.player)
	add_child(combat.spirit)
	hero=Vector3(-2.92,0,.44)
	for at in villagers:
		var npc_body=StaticBody3D.new()
		npc_body.position=at
		npc_body.collision_layer=Motor.NPC_LAYER
		npc_body.collision_mask=0
		npc_body.add_child(Motor.capsule(.33,1.55))
		add_child(npc_body)
	add_child(sword)
	for i in 47:
		textures.append(load("res://art/p%d.png"%i))
	# Hero, villagers, main enemy, two spirit wolves and the avatar.
	for i in 8:
		var body=Sprite3D.new()
		body.pixel_size=[.0168,.0168,.0168,.021,.015,.015,.032,.0158][i]
		body.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		body.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.material_override=village.shader("hero_silk" if i==0 else "silk")
		body.material_override.render_priority=2 if i<4 else 1
		add_child(body)
		var shadow=MeshInstance3D.new()
		shadow.mesh=PlaneMesh.new()
		shadow.mesh.size=Vector2(2.24,1.12) if i==3 else Vector2(1.22,.67)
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
		if i>=4:
			body.visible=false
			shadow.visible=false
			caster.visible=false
	if "arena" in demo: hero=Vector3(9.,0,0)
	if "bridge" in demo: hero=Vector3(3.,Village.deck(3.),0)
	if "edge" in demo: hero=Vector3(15.45,0,-.08)
	focus=hero
	setup()
	save_game.restore(self)
	show_scene(0)

func heading(start: Vector3, end: Vector3) -> Vector3:
	var delta=end-start
	delta.y=0.
	return delta.normalized()

func actor(i,p,frame,flip,lift=0.):
	var body=actors[i][0]
	if body.texture!=textures[frame]:
		body.texture=textures[frame]
		body.material_override.set_shader_parameter("sprite",body.texture)
	body.flip_h=flip
	body.material_override.set_shader_parameter("side",-1. if flip else 1.)
	body.offset=Vector2(0,body.texture.get_height()*.5)
	body.position=p+Vector3.UP*(.018+lift)
	var caster=actors[i][2]
	caster.texture=body.texture
	caster.flip_h=flip
	caster.offset=body.offset
	caster.position=body.position
	var shadow=actors[i][1]
	shadow.position=p+Vector3.UP*.038
	if i==3:
		shadow.material_override.set_shader_parameter("lift",maxf(0.,lift))
		shadow.material_override.set_shader_parameter("strength",clampf(dying/.72,0.,1.) if wolf_hp<=0 else 1.)
	if i==0:
		# The terrain shaders project the hero's shadow onto individual steps.
		shadow.visible=false
		shadow.basis=Basis(Quaternion(Vector3.UP,motor.floor_up))

func show_scene(dt, alpha=1.0):
	var rendered=motor.previous.lerp(hero,alpha)
	var target=rendered
	if combat.locked:
		target+=(enemy-rendered)*.47
	elif crossing.on_ladder():
		target+=((crossing.TOP+crossing.FOOT)*.5-rendered)*.2
	elif crossing.active:
		target+=(crossing.finish-rendered)*.18
	elif cam.selected==cam.View.JOURNEY and ai not in ["idle","dead","return"]:
		target += (enemy-rendered).limit_length(4.)*.27
	focus=focus.lerp(target,1.-exp(-dt*6.8))
	cam.duel=hero.distance_to(enemy) if combat.locked else 0.
	cam.traverse=crossing.active
	cam.follow(dt,focus,opening,shake,vista)
	var duel=trial.active or combat.locked or ai in ["hunt","windup","leap","recover"]
	rendering.update(cam,rendered,enemy,duel,dt)
	village.frame_passage(rendered,cam)
	village.project_feet(rendered,not crossing.active and motor.state!=Motor.State.FALLING)
	draw_residents()
	pose(rendered)
	for group in actors:
		group[0].material_override.set_shader_parameter("tint",group[0].modulate)
	sword.refresh(self)

func draw_residents() -> void:
	actor(1,villagers[0],1,true)
	actor(2,villagers[1],2,false)
	for item in actors[7]: item.visible=not story.flags.farewell
	if not story.flags.farewell:
		actor(7,story.OLD,1,false,.012*sin(t*2.))
		actors[7][0].modulate=Color(.56,.83,.78)

func _physics_process(dt):
	motor.previous=hero
	var profiling="bench" in demo and Engine.get_process_frames()>50
	var started=Time.get_ticks_usec() if profiling else 0
	step(dt)
	if profiling:
		physics_samples.append(Time.get_ticks_usec()-started)

func _process(dt):
	var f=Engine.get_process_frames()
	t+=dt
	if "bench" in demo:
		# Preserve the original GPU benchmark path at render rate.
		var x=1.+10.*sin(f*.037)
		hero=Vector3(x,Village.deck(x),0.)
		immune=1.
	if campaign: village.ambient(sounds,hero)
	else: sounds.distance_to_water(hero)
	show_scene(dt,Engine.get_physics_interpolation_fraction())
	ui.queue_redraw()
	if "shot" in demo and f==14 and sounds.brook.is_inside_tree():
		sounds.brook.stop()
	if "shot" in demo and f==24:
		get_viewport().get_texture().get_image().save_png(QA_DIR+demo[-1].get_file()+".png")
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
			if not physics_samples.is_empty():
				physics_samples.sort()
				var index=ceili(.95*physics_samples.size())-1
				print("Gameplay step samples ",physics_samples.size()," p95 us ",physics_samples[index])
			# Allow the audio mixer to release its streams after the measured frames.
			set_physics_process(false)
			set_process(false)
			for channel in sounds.pool: channel.stop()
			if sounds.brook.is_inside_tree(): sounds.brook.stop()
			await get_tree().create_timer(.2).timeout
			get_tree().quit()



const MAX_HP=120.
const WOLF_HP=360.
const LEAP_SPAN=3.22
const WAVE_TIME=.19
const WAVE_COST=40
const WAVE_COOLDOWN=3.8
const MOVES={
	"punch":[.29,.09,23.,1.94,7.,.52],
	"kick":[.39,.145,34.,2.34,10.,.54],
	"palm":[.51,.19,52.,3.13,13.,.33],
	"dash":[.39,0.,0.,0.,28.,4.45],
	"cast":[.6,.215,0.,7.8,0.,0.],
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
var facing=Vector3.RIGHT
var run: bool:
	get: return mode=="play" and move=="" and motor.state==Motor.State.RUNNING
var stride=0.
var encounter_hp=WOLF_HP
var encounter_name="Xích Diệm Lang"
var wolf_hp=WOLF_HP
var ai="idle"
var timer=0.
var aim=Vector3.LEFT
var warning_time=.65
var wolf_flash=0.
var hit=false
var attack_no=0
var dying=0.
var quest=0
var npc=-1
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
	if not campaign and get_tree().has_meta("mode_picker"):
		save_game.MANUAL="user://sandbox-hand.json"
		save_game.AUTO="user://sandbox-auto.json"
	ui=preload("res://game/hud.gd").new()
	ui.game=self
	hud_layer.layer=3
	add_child(hud_layer)
	hud_layer.add_child(ui)
	if "combat" in demo:
		hero=Vector3(9.32,0,.3)
		focus=hero
		quest=1
		begin("skill")
	if "bench" in demo: quest=1
	if "pause" in demo: mode="pause"
	if "title" in demo: mode="title"
	if "dialog" in demo:
		hero=Vector3(-2,0,-1)
		talk()

func start():
	if demo.is_empty():
		hero=Vector3(-8.91,0,-.44)
		focus=hero
	mode="play"
	save_game.confirm=""
	opening=.72
	sounds.play("menu")

func nearest():
	var best=-1
	var dist=2.04
	for i in 2:
		var d=hero.distance_to(villagers[i])
		if not crossing.active and d<dist and combat.visible(self,hero,villagers[i]):
			dist=d
			best=i
	return best

func talk():
	if move!="" or crossing.active: return
	npc=nearest()
	if npc<0: return
	combat.locked=false
	mode="talk"
	motor.stop_running()
	arts.guarding=false
	facing=heading(hero,villagers[npc])
	story.greet(self)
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
				if get_tree().has_meta("mode_picker"): get_tree().change_scene_to_file("res://game/campaign/launch.tscn")
				else: get_tree().quit()
				return
	if e is InputEventMouseButton and e.pressed and mode=="play":
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: cam.cycle(1)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: cam.cycle(-1)
		if e.button_index==MOUSE_BUTTON_LEFT: queue_move("light")
		if e.button_index==MOUSE_BUTTON_RIGHT: queue_move("heavy")
	if not e is InputEventKey or not e.pressed or e.echo: return
	var k=e.keycode
	if k==KEY_F10:
		sounds.music_enabled=not sounds.music_enabled
		if mode=="play": say("Nhạc nền   •   "+("Bật" if sounds.music_enabled else "Tắt"))
		return
	if mode in ["title","pause"] and k in [KEY_F8,KEY_F9]:
		var file: String=save_game.AUTO if k==KEY_F8 else save_game.MANUAL
		if mode=="pause" and save_game.confirm!=file:
			save_game.confirm=file
		else: save_game.load_slot(self,file)
		return
	save_game.confirm=""
	if k==KEY_F5 and mode=="play":
		save_game.manual(self)
		return
	if k==KEY_F6:
		rendering.toggle()
		if mode=="play": say("Chiều sâu HD-2D   •   "+("Bật" if rendering.enabled else "Tắt"))
		return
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
	if mode=="talk":
		story.dialogue(self,k)
		return
	if mode in ["trade","journal"]:
		story.menu(self,k)
		return
	if mode=="practice":
		pathway.panel_input(self,k)
		return
	if mode=="book":
		arts.book_input(self,k)
		return
	if k==KEY_ESCAPE or k==KEY_F1:
		if mode=="play": mode="pause"
		elif mode=="pause": mode="play"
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
	if mode=="play":
		if k in [KEY_L,KEY_I]:
			story.open(self,0 if k==KEY_L else 1)
			return
		if k==KEY_V:
			pathway.open_panel(self)
			return
		if k==KEY_N:
			if pathway.sitting: pathway.stand()
			elif pathway.safe(self): pathway.settle(self,false)
			else: say("Tìm nền bằng phẳng ngoài giao đấu để ngồi thiền")
			return
		if pathway.sitting:
			if k==KEY_E:
				if not pathway.breaking: pathway.harmonize(self)
				return
			if k in [KEY_B,KEY_C,KEY_G,KEY_R,KEY_T,KEY_Y,KEY_SHIFT,KEY_SPACE,KEY_Q,KEY_J,KEY_K,KEY_TAB,KEY_ENTER]:
				pathway.stand()
		if k==KEY_H and not crossing.active:
			say(pathway.consume(self,0))
			return
	if k==KEY_E or k==KEY_ENTER:
		if crossing.active: return
		if mode=="play" and story.interact(self): return
		if mode=="play" and k==KEY_E and crossing.interact(self): return
		talk()
		return
	if mode!="play": return
	if k==KEY_B and not crossing.active and move=="":
		mode="book"
		arts.hint=""
		motor.stop_running()
		return
	if k==KEY_G:
		trial.start(self)
		return
	if k==KEY_C and move=="" and not crossing.active:
		arts.unarmed=not arts.unarmed
		combo=0
		combo_time=0.
		sounds.play("swing",1.22)
		say("Quyền • Cước • Chưởng" if arts.unarmed else "Kiếm thuật")
		return
	if k in arts.SLOTS:
		arts.cast(self,arts.SLOTS.find(k))
		return
	match k:
		KEY_SHIFT: queue_move("dash")
		KEY_TAB:
			if not crossing.active: combat.toggle(self)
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
	pathway.stand()
	var challenge: bool=trial.active
	arts.reset_fight()
	combat.locked=false
	crossing.reset(motor)
	retries+=1
	combo=0
	combo_time=0.
	counter_window=0.
	buffer=0.
	rest=0.
	shake=0.
	notice_time=0.
	timer=0.
	motor.stop_running()
	hit=false
	hero=Vector3(5.99,0,0)
	focus=hero
	enemy=Vector3(11.3,0,-.3)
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
	facing=Vector3.RIGHT
	aim=Vector3.LEFT
	mode="play"
	if challenge:
		trial.active=false
		trial.echoes.clear()
		trial.marks.clear()
		hero=Vector3(7.55,0,.21)
		focus=hero
		dying=0.
		trial.start(self)

# Do not turn pause-menu navigation or the flash toggle into held gameplay input.
var consumed_keys: Dictionary = {}

func block_until_release(key: Key) -> void:
	if key in [KEY_F,KEY_W,KEY_S,KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
		consumed_keys[key]=true

func _input(event: InputEvent) -> void:
	if event is InputEventKey and not event.pressed: consumed_keys.erase(event.keycode)

func held(key: Key) -> bool:
	if not Input.is_key_pressed(key):
		consumed_keys.erase(key)
		return false
	return not consumed_keys.has(key)

func input_dir():
	var right=held(KEY_D) or held(KEY_RIGHT)
	var left=held(KEY_A) or held(KEY_LEFT)
	var down=held(KEY_S) or held(KEY_DOWN)
	var up=held(KEY_W) or held(KEY_UP)
	return Vector3(float(right)-float(left),0.,float(down)-float(up)).normalized()

func queue_move(action):
	if pathway.sitting: pathway.stand()
	if crossing.active or arts.broken>0.: return
	crossing.armed=-1
	if move=="" or (action=="dodge" and move!="dodge" and elapsed>=MOVES[move][1]):
		begin(action)
	else:
		pending=action
		buffer=.24 if action=="light" else .16

func begin(action):
	if action=="dash" and arts.dash_cd>0.:
		say("Khinh công đang hồi")
		return
	if action=="light" and arts.unarmed:
		action=["punch","kick","palm"][combo%3 if combo_time>0. else 0]
	if action=="heavy" and counter_window>0. and wolf_hp>0: action="counter"
	var data=MOVES[action]
	if stamina<data[4]:
		say("Thể lực chưa hồi đủ")
		return
	if action=="skill":
		if cooldown>0 or qi<WAVE_COST:
			say("Kiếm chiêu đang hồi" if cooldown>0 else "Cần 40 linh lực")
			return
		qi-=WAVE_COST
		cooldown=WAVE_COOLDOWN
	if action=="counter":
		counter_window=0.
		sounds.play("skill",1.25)
	if action in ["light","punch","kick","palm"]:
		combo=(combo%3)+1 if combo_time>0. else 1
		combo_time=.81
	else:
		combo=0
		combo_time=0.
	var dir=input_dir()
	if dir!=Vector3.ZERO: facing=dir
	if action not in ["dodge","dash"] and combat.can_lock(self,9.5 if combat.locked else data[3]+1.5) and hero.distance_to(enemy)>.01:
		facing=heading(hero,enemy)
	if facing==Vector3.ZERO: facing=Vector3.RIGHT
	arts.guarding=false
	if action=="dash":
		arts.dash_cd=1.9
		immune=.15
		sounds.play("swing",.78)
	if action=="dodge":
		immune=.31
		sounds.play("swing",1.4)
	if action=="heavy": sounds.play("swing",.54)
	stamina-=data[4]
	rest=.58
	move=action
	elapsed=0.
	motor.stop_running()
	pending=""

func fx(kind,p,dir,life,value=0):
	effects.append({"kind":kind,"pos":p,"dir":dir,"duration":life,"age":0.,"value":value,"landed":false})

func strike():
	if move=="cast":
		arts.release(self)
		return
	var data=MOVES[move]
	var special=move=="skill"
	fx(move,hero,facing,.31 if special else (.28 if move!="light" else .21),combo)
	if special: effects.back().reach=combat.wave_limit(self,hero,facing,data[3])
	sounds.play("skill" if special else "swing",.69 if move=="heavy" else 1.)
	if special: return
	var force: float=data[2]
	if move=="light": force+=[0,0,5,18][combo]
	trial.sweep_echoes(self,hero,facing,data[3],.18,force)
	if wolf_hp<=0 or hero.distance_to(enemy)>data[3]: return
	if hero.distance_to(enemy)>.4 and heading(hero,enemy).dot(facing)<.25: return
	if combat.melee(self,data[3]): land_hit(move,facing,combo)

func wave_distance(age):
	return MOVES.skill[3]*clampf(age/WAVE_TIME,0.,1.)

func check_wave(e,previous):
	if wolf_hp<=0 or previous>=WAVE_TIME: return
	trial.projectile(self,e,wave_distance(previous),minf(wave_distance(e.age),e.get("reach",MOVES.skill[3])),90.)
	if e.landed: return
	# Swept contact avoids missing targets when a frame spans the wave front.
	var delta=enemy-e.pos
	var along=delta.dot(e.dir)
	if along>e.get("reach",MOVES.skill[3]): return
	if along<maxf(0.,wave_distance(previous)-.75) or along>minf(MOVES.skill[3],wave_distance(e.age)+.36): return
	if absf(delta.dot(e.dir.cross(Vector3.UP)))>1.32: return
	if not combat.wave(self,e,wave_distance(previous),wave_distance(e.age)): return
	e.landed=true
	land_hit("skill",e.dir,0)

func land_hit(action,dir,stage,base_damage: float=-1.,pressure: float=-1.):
	if wolf_hp<=0: return
	var damage: float=base_damage if base_damage>=0. else MOVES[action][2]
	if action=="light": damage+=[0,0,5,18][stage]
	var close=action not in ["skill","spell","burn"]
	damage*=pathway.damage_factor(close)*story.damage(close)
	if arts.exposed>0.: damage*=1.25
	if arts.avatar>0.: damage*=1.35
	damage=roundf(damage)
	var finisher=action in ["counter","palm"] or (action=="light" and stage==3)
	if pressure<0.: pressure=42. if action in ["heavy","counter","palm"] else 18.
	arts.poise+=pressure
	arts.poise_delay=2.
	var stagger=arts.poise>=(130. if trial.active else 100.)
	if stagger:
		arts.poise=0.
		trial.marks.clear()
	wolf_hp=maxf(0.,wolf_hp-damage)
	if action not in ["spell","skill","burn"]: qi=minf(100.,qi+(13. if pathway.opened[3] else 9.))
	wolf_flash=.14
	fx("number",enemy,dir,.65,int(damage))
	if action!="burn":
		freeze=.044 if not finisher and action!="heavy" else .083
		if shake_enabled: shake=.037 if not finisher else .095
		fx("impact",enemy,dir,.31)
		sounds.play("hit",randf_range(.84,1.07))
	if wolf_hp<=0:
		ai="dead"
		combat.locked=false
		if not optional_encounter(): quest=2
		story.autosave=true
		dying=.72
		fx("burst",enemy,dir,.78)
		counter_window=0.
		if trial.active: trial.end(self,true)
		elif optional_encounter():
			arts.reset_target()
			story.finish_hunt(self)
		else:
			arts.points+=3
			pathway.reward(false)
			arts.reset_target()
			say("Đã trừ Xích Diệm Lang   ·   +3 ngộ tính")
	elif stagger or (finisher and not trial.active):
		ai="recover"
		timer=1.32 if stagger else .86
		enemy=limit_wolf(enemy+dir*(.28 if trial.active else .65))
		say("Phá thế" if stagger else ("Phản kích" if action=="counter" else "Tam liên kích"))
	elif ai not in ["windup","leap","sigil"] and not trial.active and action!="burn":
		enemy=limit_wolf(enemy+dir*(.14 if action in ["light","punch","spell"] else .44))

func limit_wolf(p):
	return combat.constrain(enemy,p)

func hurt():
	hit=true
	var amount:=30. if attack_no%3==0 else 23.
	if trial.active: amount+=4. if trial.phase==1 else 8.
	receive(amount,enemy,true)

func receive(incoming: float,source: Vector3,blockable: bool):
	if hp<=0. or crossing.active: return
	if immune>0:
		if move=="dodge":
			dodges+=1
			counter_window=1.14
			qi=minf(100.,qi+16.)
			fx("evade",hero,aim,.71)
		return
	if pathway.sitting: pathway.stand()
	if pathway.opened[2]: incoming=roundf(incoming*.9)
	if story.gear[1]==3: incoming=roundf(incoming*.88)
	var amount: float=arts.defend(self,incoming,source,blockable)
	if amount<=0.:
		immune=maxf(immune,.15)
		return
	var away=heading(source,hero)
	if away==Vector3.ZERO: away=aim
	hp=maxf(0.,hp-amount)
	damage_taken+=amount
	immune=.66
	flash=.28
	freeze=.073
	if shake_enabled: shake=.12
	fx("wound",hero,away,.57,int(amount))
	sounds.play("hit",.57)
	motor.knockback(away*(.12 if arts.guarding else .48))
	if not arts.guarding: arts.repelled=.16
	if hp<=0:
		mode="defeat"
		combat.locked=false
		move=""

func optional_encounter() -> bool: return false

func enters_range() -> bool:
	return hero.x>=5.44 and hero.y<.75 and hero.z> -6.6

func leaves_range() -> bool:
	return hero.x<3.25 or hero.y>1.2 or hero.y< -1.

func wolf_step(d):
	var dist=hero.distance_to(enemy)
	if trial.active: battle_time+=d
	if arts.slow>0.: d*=.68
	timer-=d
	if trial.active and trial.update(self,d): return
	if ai=="idle":
		if enters_range() or wolf_hp<encounter_hp:
			ai="hunt"
			if not optional_encounter(): quest=1
		return
	if leaves_range() or crossing.active:
		ai="return"
	if ai=="return":
		var home:Vector3=combat.home
		var waypoint:=Vector3(8.1,0,-2.86) if not combat.arena.has_area() and enemy.z<combat.MOUTH else home
		aim=heading(enemy,waypoint)
		enemy=limit_wolf(enemy.move_toward(waypoint,3.18*d))
		if enemy.distance_to(home)<.01:
			ai="idle"
			aim=Vector3.LEFT
			wolf_hp=encounter_hp
			arts.reset_target()
		elif not crossing.active and enters_range():
			ai="hunt"
		return
	if not trial.active: battle_time+=d
	if ai=="hunt":
		aim=heading(enemy,combat.pursuit(self))
		if dist>2.58 or not combat.visible(self,enemy,hero):
			enemy=limit_wolf(enemy+aim*d*(4.18 if trial.active and trial.phase==2 else 3.18))
		else:
			ai="windup"
			attack_no+=1
			warning_time=.79 if attack_no%3==0 else .59
			if trial.active and trial.phase==2: warning_time=.47
			timer=warning_time
			sounds.play("growl",.8)
	elif ai=="windup" and timer<=0:
		timer=.26
		hit=false
		ai="leap"
		sounds.play("swing",.82)
	elif ai=="leap":
		enemy=limit_wolf(enemy+aim*minf(d,d+timer)*LEAP_SPAN/.26)
		if not hit and hero.distance_to(enemy)<1.28 and combat.pounce(self): hurt()
		if timer<=0:
			ai="recover"
			timer=.73 if wolf_hp>140 else .47
	elif ai=="recover" and timer<=0:
		ai="hunt"

func step(d):
	opening=maxf(0.,opening-d)
	if mode in ["play","victory","journal","trade","talk","practice","book"]: save_game.tick(self,d)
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
	pathway.tick(self,d)
	arts.tick(self,d)
	for e in effects.duplicate():
		e.age+=d
		if e.kind=="skill": check_wave(e,e.age-d)
		elif e.kind=="bolt": arts.bolt(self,e,e.age-d)
		if e.age>=e.duration-.00001: effects.erase(e)
	notice_time-=d
	rest-=d
	buffer-=d
	flash-=d
	dying-=d
	immune-=d
	wolf_flash-=d
	cooldown=maxf(0.,cooldown-d)
	qi=minf(100.,qi+d*(5.5 if pathway.opened[1] else 3.5))
	if rest<=0: stamina=minf(100.,stamina+d*((40. if pathway.opened[4] else 31.)+(6. if story.gear[2]==5 else 0.)))
	var dir=input_dir()
	if not crossing.active and crossing.armed>=0:
		crossing.try_grip(self,dir)
	if crossing.active:
		arts.guarding=false
		crossing.advance(self,d,dir.z)
		if wolf_hp>0 and ai!="idle": wolf_step(d)
		return
	if combat.locked:
		if not combat.can_lock(self,9.5): combat.locked=false
		elif move=="": facing=heading(hero,enemy)
	if move=="" and buffer>0 and pending!="" and arts.broken<=0.:
		var next=pending
		pending=""
		begin(next)
	var motion:=Vector3.ZERO
	var contact=false
	if move=="":
		if dir!=Vector3.ZERO:
			if not combat.locked and not arts.guarding: facing=dir
			motion=dir*d*Motor.SPEED*(.43 if arts.guarding or arts.broken>0. else 1.)
	else:
		var data=MOVES[move]
		var prev=elapsed
		elapsed+=d
		if move in ["dodge","dash"]:
			after-=d
			if after<=0.:
				after=.045
				fx("trail",hero,facing,.16)
			motion=facing*data[5]*(pow(1.-prev/data[0],2)-pow(maxf(0.,1.-elapsed/data[0]),2))
		elif prev<data[1] and elapsed>=data[1]:
			motion=facing*minf(data[5],maxf(0.,hero.distance_to(enemy)-1.05))
			contact=true
	motor.advance(motion,d)
	if run:
		var before=int(stride)
		stride+=motor.get_position_delta().length()*11.6/Motor.SPEED
		if int(stride)!=before and int(stride)%2==0: sounds.play("step",randf_range(.83,1.12))
	if contact: strike()
	if move!="" and elapsed>=MOVES[move][0]: move=""
	if wolf_hp>0:
		wolf_step(d)
		if hero.distance_to(enemy)<1.04 and move not in ["dodge","dash"] and ai!="leap":
			enemy=limit_wolf(enemy+heading(hero,enemy)*(1.04-hero.distance_to(enemy)))
	if "combat" in demo and not effects.is_empty() and effects[0].age>.12:
		get_viewport().get_texture().get_image().save_png(QA_DIR+"combat.png")
		get_tree().quit()

func pose(rendered=hero):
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
			"dash":
				id=29
				lift=.38*sin(PI*clampf(elapsed/a[0],0.,1.))
			"punch","kick","palm":
				id=31 if elapsed<a[1]*.64 or elapsed>a[0]*.86 else {"punch":32,"kick":33,"palm":34}[move]
			"cast": id=36 if elapsed<a[1] else (37 if arts.spell in [5,6] else 34)
			"skill": id=7 if elapsed<a[1] else 12
	elif run:
		id=[4,5,6,5][int(stride)%4]
		lift=.055*absf(sin(stride*PI*.5))
	# Full front/back poses for movement on the depth axis.
	var vertical=absf(facing.z)>.88 and move==""
	if vertical:
		id=17 if facing.z<0 else 21
		if run: id+=[1,2,3,2][int(stride)%4]
	if move=="":
		if arts.unarmed and not run: id=31
		if arts.guarding: id=35
		if arts.repelled>0.: id=38
	if crossing.active:
		id=crossing.frame()
		lift=0.
	if pathway.sitting:
		id=pathway.frame()
		lift=.012+.024*pow(sin(PI*pathway.phase),2.)
	if mode=="defeat": id=11
	var mirror=facing.x<0 and not vertical
	if crossing.on_ladder(): mirror=crossing.phase()>=2
	actor(0,rendered,id,mirror,lift)
	actors[0][0].modulate=Color("ff7867") if flash>0 and feedback else (Color(.56,1.,1.,.73) if move=="dodge" else Color.WHITE)
	for j in 2:
		var show_echo=trial.active and j<trial.echoes.size() and trial.echoes[j].hp>0
		actors[4+j][0].visible=show_echo
		actors[4+j][1].visible=show_echo
		if show_echo:
			var echo=trial.echoes[j]
			actor(4+j,echo.pos,15 if echo.warn>0. else 13+int(t*7.)%2,hero.x<echo.pos.x)
			actors[4+j][0].modulate=Color.WHITE if echo.flash>0 else Color(.52,1.15,1.45,.79)
	actors[6][0].visible=arts.avatar>0. and not crossing.active
	if actors[6][0].visible:
		actor(6,rendered+Vector3.FORWARD*.41,37,facing.x<0,.22+.08*sin(t*3.))
		actors[6][0].modulate=Color(.38,1.48,1.35,.38*minf(1.,arts.avatar))
	var beast=3
	if ai in ["hunt","return"]: beast=13+int(t*8.)%2
	elif ai=="windup": beast=15
	elif ai=="leap": beast=16
	if trial.active or (trial.cleared and dying>0.):
		beast=39
		if ai in ["hunt","sidestep"]: beast=40 if int(t*8.)%2 else 39
		elif ai=="windup": beast=41
		elif ai in ["leap","sigil"]: beast=42
	actor(3,enemy,beast,aim.x<0,.35*sin(clampf(timer/.26,0,1)*PI) if ai=="leap" else .018*sin(t*4.))
	for item in actors[3]: item.visible=wolf_hp>0 or dying>0
	actors[3][0].modulate=Color(1.8,.46,.35) if (wolf_flash>0 and feedback) or ai=="windup" else Color.WHITE
	if trial.active and trial.phase==2 and wolf_flash<=0. and ai!="windup":
		actors[3][0].modulate=Color(1.39,.91,1.24)
	if dying>0: actors[3][0].modulate=Color(2.,1.2,.7,dying/.72)
