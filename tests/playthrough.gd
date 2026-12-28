extends SceneTree
# Send only player inputs. No mutations of the scene, combat variables or actors.
var g
var held={}
var f=0
var ended=0
var talked=0
var returning=false

var combat_started=false
var light=false
var heavy=false
var dodge=false
var skill=false
var combo_seen=false
var counter_seen=false
var capture=false
const SHOTS={180:"dialogue",340:"crossing",390:"dodge",660:"return",820:"victory"}

func _initialize():
	await process_frame
	g=load("res://game/village.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	capture="capture" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	process_frame.connect(advance)

func press(k,down):
	if held.get(k,false)==down: return
	held[k]=down
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.physical_keycode=k
	ev.pressed=down
	Input.parse_input_event(ev)

func tap(k):
	press(k,true)
	press(k,false)
	Input.flush_buffered_events()

func walk(x=0,y=0):
	press(KEY_A,x<0)
	press(KEY_D,x>0)
	press(KEY_S,y>0)
	press(KEY_W,y<0)
	Input.flush_buffered_events()

func advance():
	f+=1
	if capture and SHOTS.has(f):
		var path=g.QA_DIR+"play-"+SHOTS[f]+".png"
		if root.get_texture().get_image().save_png(path)!=OK:
			quit(1)
			return
	if g.combo==3: combo_seen=true
	if g.move=="counter": counter_seen=true
	if f%30==0: print(f," ",g.mode," ",g.quest," ",g.hero," ",g.enemy," HP ",g.hp," wolf ",g.wolf_hp," ",g.ai," ",g.move)
	if f>1380 or g.mode=="defeat":
		quit(1)
		return
	if f==62: tap(KEY_ENTER)
	if "angles" in OS.get_cmdline_user_args():
		match f:
			80, 500: tap(KEY_1)
			306, 718: tap(KEY_2)
			365, 562, 784: tap(KEY_3)
	if f==86: walk(0,-1)
	if f==97: walk()
	if f==105: walk(0,1)
	if f==116: walk()
	if f<129: return
	if g.mode=="victory":
		ended+=1
		if ended==70 and DisplayServer.get_name()!="headless":
			g.sounds.brook.stop()
		if ended>=81:
			print("COMPLETE ",f," J ",light," K ",heavy," Q ",skill," dodge ",dodge," triple ",combo_seen," counter ",counter_seen)
			quit(0 if light and heavy and skill and dodge and combo_seen and counter_seen else 1)
		return
	if g.mode=="talk":
		talked+=1
		if talked%84==0: tap(KEY_E)
		return
	if g.quest==0:
		if g.nearest()!=0: walk(1,-1)
		else:
			walk()
			tap(KEY_E)
	elif g.quest==2:
		if not returning:
			ended+=1
			walk()
			if ended<49: return
			ended=0
			returning=true
		if g.nearest()==0:
			walk()
			tap(KEY_E)
		elif absf(g.hero.z)>.26: walk(0,-sign(g.hero.z))
		else: walk(-1,0)
	elif not combat_started:
		if g.hero.x<7.6: walk(1,0)
		else:
			walk()
			combat_started=true
	else:
		var d=g.hero.distance_to(g.enemy)
		if g.ai=="windup" and g.timer<.115 and g.move=="" and g.stamina>=22:
			walk(1,0)
			tap(KEY_SPACE)
			dodge=true
		elif g.counter_window>0 and not counter_seen and g.move=="":
			walk()
			tap(KEY_K)
		elif not combo_seen and g.combo in [1,2] and g.move=="light" and g.elapsed>.22 and g.pending=="":
			walk()
			tap(KEY_J)
		elif d>2.28 and g.ai!="windup" and g.move=="":
			walk(sign(g.enemy.x-g.hero.x),0)
		else:
			walk()
			if g.move=="" and g.ai!="windup" and g.ai!="leap":
				if not combo_seen and d<2.18 and g.stamina>=30:
					tap(KEY_J)
					light=true
				elif g.qi>=40 and g.cooldown<=0:
					tap(KEY_Q)
					skill=true
				elif g.stamina>=35 and d<2.72 and g.ai=="recover":
					tap(KEY_K)
					heavy=true
				elif g.stamina>14 and d<2.18:
					tap(KEY_J)
					light=true
