extends "res://game/chronicle.gd"
## Campaign only. Inherit journal navigation, trading, equipment and dialogue history.
const ORDERS=preload("content/court.tres")
const FORAGE=preload("content/forage.tres")
const QUESTS=preload("content/quests.tres")
const LINES=preload("content/dialogue.tres")
const FLAGS=preload("content/flags.tres")
const CUES=preload("content/cinematics.tres")
var river=preload("river.gd").new()
var names: Dictionary=LINES.data.names
var receipts: Dictionary={}
var speaker:=""
var cue:Dictionary={}
var subtitle:=0

func _init() -> void:
	flags=FLAGS.data.duplicate(true)

func all_samples(areas:Dictionary) -> Dictionary:
	# Read only the IDs owned by each region. Old saves may contain "shelter" (look only).
	var seen:Dictionary=areas.get("outer_grove",{}).get("inspected",{}).duplicate()
	for id in ["basket","strap"]:
		seen[id]=areas.get("thanh_truc",{}).get("inspected",{}).get(id,false)
	return seen

func found(g) -> Dictionary:
	return all_samples(g.village.state.areas)

func progress(seen:Dictionary,job:Dictionary) -> int:
	var count:=0
	for sample in job.samples:
		if seen.get(sample,false): count+=1
	return count

func revealed(seen:Dictionary,job:Dictionary) -> bool:
	return seen.get(job.trigger,false) if job.has("trigger") else progress(seen,job)>0

func collected(seen:Dictionary,job:Dictionary) -> bool:
	return revealed(seen,job) and progress(seen,job)==job.samples.size()

func discovered(g) -> Array:
	var result:=[]
	for job in FORAGE.data.jobs.values():
		if revealed(found(g),job): result.append(job)
	return result

func journal_size(g) -> int: return 4+discovered(g).size()+int(test(g,"exam_started"))

func court_page(g,i:int) -> bool:
	return test(g,"exam_started") and i==4+discovered(g).size()

func active_order() -> String:
	for key in ORDERS.data.jobs:
		if receipts.has("take_"+key) and not receipts.has("finish_"+key): return key
	return ""

func court_progress() -> int:
	var n:=0
	for key in ORDERS.data.jobs: n+=int(receipts.has("finish_"+key))
	return n

func attend_lamp(g) -> void:
	if not test(g,"at_court") or not receipts.has("exam") or flags.lamp: return
	var p:Vector3=g.village.current.signs.trial_lamp.at
	if g.hero.distance_to(p)>1.45: return
	g.pathway.stand()
	flags.lamp=true
	g.village.state.areas.outer_court.inspected.trial_lamp=true
	g.fx("ascend",p,Vector3.RIGHT,1.08)
	g.sounds.play("resonate")
	g.say("Lửa đã ổn định  ·  Trở lại gặp trưởng lão")
	autosave=true
	g.save_game.wait=0.


func mark_sample(g,id:String) -> void:
	var seen:=found(g)
	if seen.get(id,false): return
	g.village.state.areas[g.village.current.region_id].inspected[id]=true
	seen[id]=true
	g.save_game.wait=0.
	autosave=true
	for job in discovered(g):
		if id not in job.samples and id!=job.get("trigger",""): continue
		if receipts.has(job.action): continue
		var n:=progress(seen,job)
		g.say(job.ready if collected(seen,job) else job.hint%n)
		g.notice_time=3.4

func picked_herb(g,index:int) -> void:
	if g.village.current.region_id=="outer_grove":
		mark_sample(g,g.village.current.plants.keys()[index])

func finish_hunt(g) -> void:
	if found(g).get("grey_wolf",false): return
	g.village.state.areas.outer_grove.inspected.grey_wolf=true
	silver+=int(FORAGE.data.hunt.silver)
	g.say(FORAGE.data.hunt.message)
	autosave=true

func test(g,key: String) -> bool:
	match key:
		"basket_ready": return collected(found(g),FORAGE.data.jobs["hidden.basket"])
		"basket_found": return found(g).basket
		"underground": return g.village.current.region_id=="ancient_cave"
		"indoors": return g.village.current.region_id=="herbalist_home"
		"verse": return g.village.state.areas.get("ancient_cave",{}).get("inspected",{}).get("verse",false)
		"full": return g.pathway.full()
		"meridians": return g.pathway.total()>=g.pathway.REQUIRED[g.pathway.realm]
		"at_court": return g.village.current.region_id=="outer_court"
		"in_village": return g.village.current.region_id=="truc_khe"
		"exam_taken": return receipts.has("exam")
		"free_order": return flags.member and active_order()==""
		"all_orders": return court_progress()==ORDERS.data.jobs.size()
		"patrolling": return active_order()=="watch"
		"gathering": return active_order()=="garden"
		"carrying": return active_order()=="parcel"
		"enough_herbs": return g.pathway.herbs>=2
		"received": return receipts.has("hand_parcel")
		"west_lit","east_lit": return g.village.state.areas.get("outer_court",{}).get("inspected",{}).get(key.trim_suffix("_lit")+"_light",false)
		"exam_started": return river.done(g).has("register")
		"outer": return g.village.current.region_id=="outer_grove"
		"caps_ready": return collected(found(g),FORAGE.data.jobs["hidden.mushrooms"])
		"dew_ready": return collected(found(g),FORAGE.data.jobs["hidden.dew"])
		"in_forest": return g.village.current.region_id=="thanh_truc"
		"cave_found": return g.village.state.seen.get("cave",false)
		"accepted": return g.quest>0
		"defeated": return g.quest==2
		"reported": return flags.report
		"cultivating": return g.pathway.realm>0
		"routed": return route>=0
		"resolved": return motive>=0
	return flags.get(key,false)

func matches(g,keys: Array) -> bool:
	for key in keys:
		if test(g,key.trim_prefix("!"))==key.begins_with("!"): return false
	return true

func objective(g) -> Dictionary:
	if test(g,"exam_started"):
		for stage in ORDERS.data.stages:
			if matches(g,stage.when): return stage
	var part:Dictionary=river.current(g)
	if not part.is_empty(): return river.objective(g,part)
	var q: Dictionary=QUESTS.data[QUEST_IDS[chapter(g)]]
	for stage in q.get("stages",[]):
		if not matches(g,stage.when): continue
		if stage.get("subject")=="spring" and not flags.relic:
			var jade:Dictionary=QUESTS.data["side.jade"]
			var next:Dictionary=stage.duplicate()
			next.subject=jade.seals[sequence]
			next.goal="Chạm ấn "+SEALS[sequence]+"  ·  %d/3"%sequence
			next.detail=jade.verse+" "+jade.hint
			return next
		return stage
	return q

func record(g) -> Dictionary:
	var out:=super(g)
	for id in river.done(g):
		out.events.append({"id":"river."+id,"result":river.done(g)[id]})
	for key in QUESTS.data:
		var q: Dictionary=QUESTS.data[key]
		if q.has("repeat"): continue
		var unlocked: bool=not q.has("unlock") or test(g,q.unlock)
		out.quests[key]="complete" if test(g,q.complete) else ("active" if unlocked else ("available" if key=="side.medicine" else "locked"))
	for key in ORDERS.data.jobs:
		out.quests["court."+key]="complete" if receipts.has("finish_"+key) else ("active" if active_order()==key else ("available" if flags.member else "locked"))
	for key in FORAGE.data.jobs:
		var job:Dictionary=FORAGE.data.jobs[key]
		if revealed(found(g),job): out.quests[key]="complete" if receipts.has(job.action) else "active"
	return out

func goal(g) -> String:
	return "Đã Trúc Cơ" if flags.ending else objective(g).goal

func gate_reason(g) -> String:
	if not flags.relic: return "Giải ba ấn trong Hang động cổ. Nhấn L."
	if g.pathway.realm==1: return "Đã đạt Luyện Khí. Chưa mở Trúc Cơ."
	if river.done(g).size()<river.BOOK.data.split: return "Hoàn thành "+river.current(g).title+"  ·  L"
	return super(g)

func quest_info(g,i: int) -> Array:
	if court_page(g,i):
		var lines:=PackedStringArray()
		for id in ORDERS.data.jobs:
			var state:String="Đã xong" if receipts.has("finish_"+id) else ("Đang làm" if active_order()==id else ("Có thể nhận" if flags.member else "Chưa mở"))
			lines.append(ORDERS.data.jobs[id]+"  ·  "+state)
		if active_order()=="garden": lines.append("Trong túi có %d nhánh linh thảo."%g.pathway.herbs)
		if active_order()=="watch": lines.append("Đèn đã châm  %d / 2"%(int(test(g,"west_lit"))+int(test(g,"east_lit"))))
		return ["Sổ việc ngoại môn","\n".join(lines),"%d / 3 việc  ·  %d cống hiến"%[court_progress(),merit]]
	if i>=4:
		var job:Dictionary=discovered(g)[i-4]
		var seen:=found(g)
		var done:=receipts.has(job.action)
		var note:String="Đã nhận "+job.reward_text if done else job.reward_text
		var description:String=job.description
		var remaining:=PackedStringArray()
		for sample in job.samples.size():
			if not seen.get(job.samples[sample],false): remaining.append(job.clues[sample])
		if remaining.size()>0: description+="\nCòn thiếu ở "+", ".join(remaining)+"."
		if collected(seen,job):
			description=job.ready if not done else "Đã trao cho "+names[job.actor]+"."
			if job.action=="remedies" and not done: description+=" Đang có %d nhánh."%g.pathway.herbs
		return [job.title,description,"%d/%d   ·   "%[progress(seen,job),job.samples.size()]+note]
	if i==3 and flags.relic:
		var steps:Dictionary=river.done(g)
		var p:Dictionary=river.current(g)
		var info:String="Đã ghi danh tại bến Trúc Khê." if test(g,"exam_started") else objective(g).detail
		if not p.is_empty(): info=p.arc+"\n"+p.detail
		var sec:=int(g.village.state.get("river_seconds",0.))
		return ["Dòng nước trở về",info,"%d / %d bước   ·   %d phút %02d giây"%[steps.size(),river.BOOK.data.acts.size(),floori(sec/60.),sec%60]]
	if i==0:
		var stage:=objective(g)
		return [QUESTS.data["vol1.exam" if test(g,"exam_started") else QUEST_IDS[chapter(g)]].title,stage.get("detail",stage.goal),stage.goal]
	var q: Dictionary=QUESTS.data[QUEST_IDS[4+i]]
	if i==2:
		if flags.relic: return [q.title,"Thiên Thư đã thức tỉnh. Dùng N để thổ nạp và V để mở sổ tu luyện. Có thể trang bị ngọc trong túi đồ (I).",q.reward]
		if test(g,"verse"): return [q.title,q.verse+" "+q.hint,"Đã mở %d/3  ·  Ấn tiếp theo là "%sequence+SEALS[sequence]]
		return [q.title,q.detail,"Đọc bia trong hang" if flags.report else "Chưa mở"]
	if i==1:
		var r: Dictionary=LINES.data.actions.give.reward
		return ["Đã giao thuốc" if flags.delivered else (q.goal if flags.healer else "Hỏi A Liên ở hiệu thuốc"),q.detail+" Đang có %d nhánh."%g.pathway.herbs,"%d bạc  ·  %d Hồi Nguyên Đan  ·  %d cống hiến"%[r.silver,r.pill,r.merit]]
	return [q.title,q.detail,"Chưa mở"]

func point_visible(g,point:Dictionary) -> bool:
	if point.get("lesson",false) and not river.at(g,point.id): return false
	if point.id=="claw" and river.at(g,"shard"): return false
	if point.id in QUESTS.data["side.jade"].seals and flags.relic and not river.at(g,point.id): return false
	if point.get("collect",false) and found(g).get(point.id,false): return false
	if point.id=="den" and found(g).get("grey_wolf",false): return false
	var rule:Dictionary=QUESTS.data[QUEST_IDS[0]].sites.get(point.id,{})
	return matches(g,rule.get("when",[])) and g.ai in ["idle","dead"] and g.dying<=0.

func touch_seal(g,id:String) -> void:
	var jade:Dictionary=QUESTS.data["side.jade"]
	if flags.relic: return
	if not test(g,"verse"):
		g.say("Bia đá bên lối vào có khắc ba hình. Hãy đọc bia trước.")
		return
	var marks:Dictionary=g.village.state.areas.ancient_cave.inspected
	if id!=jade.seals[sequence]:
		sequence=0
		for key in jade.seals: marks.erase(key)
		g.say(jade.wrong)
		g.sounds.play("wood")
	else:
		marks[id]=true
		sequence+=1
		g.sounds.play("resonate",1.+sequence*.08)
		g.fx("ripple",g.hero,Vector3.RIGHT,.8,1)
		if sequence==jade.seals.size():
			flags.relic=true
			owned[jade.item]=true
			merit+=jade.merit
			remember("Thiên Thư  ·  "+jade.reward)
			g.fx("ascend",g.hero,Vector3.RIGHT,1.28)
			start_cue(g,jade.cue)
		else: g.say("Ấn "+SEALS[sequence-1]+"  ·  %d/3"%sequence)
	g.village.current.sync_seals(sequence)
	autosave=true
	g.save_game.wait=0.

func inspect(g,point:Dictionary) -> void:
	if point.id=="trial_lamp":
		if flags.lamp: g.say("Đèn thử khí đã sáng.")
		elif receipts.has("exam"): g.pathway.settle(g,false)
		else: g.say(LINES.data.signs.trial_lamp)
		return
	if point.id in ["west_light","east_light"]:
		g.sounds.play("resonate")
		g.fx("ripple",point.at,Vector3.RIGHT,.8,1)
		g.save_game.wait=0.
	if point.id in QUESTS.data["side.jade"].seals:
		touch_seal(g,point.id)
		return
	if point.get("collect",false):
		mark_sample(g,point.id)
		g.village.current.sync_harvest(found(g))
		g.sounds.play("resonate",1.2)
		return
	var world:Dictionary=g.village.state
	world.areas[g.village.current.region_id].inspected[point.id]=true
	autosave=true
	var rule:Dictionary=QUESTS.data[QUEST_IDS[0]].sites.get(point.id,{})
	var id:String=rule.get("cue","")
	if id=="" or world.seen.get(id,false):
		g.say(LINES.data.signs[point.id])
		return
	start_cue(g,id)

func start_cue(g,id:String) -> void:
	if g.village.state.seen.get(id,false): return
	cue=CUES.data[id]
	g.village.state.seen[id]=true
	autosave=true
	subtitle=0
	g.mode="story_cue"
	g.motor.stop_running()
	g.arts.guarding=false
	g.save_game.wait=0.

func cue_input(g,event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE and cue.skippable: subtitle=cue.subtitles.size()
		elif event.keycode in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: subtitle+=1
		else: return
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		subtitle+=1
	else: return
	if subtitle>=cue.subtitles.size():
		g.mode="play"
		if cue.trigger=="vol1.exam":
			if not g.village.travel("to_court"): g.say("Nhấn E ở bến để tới ngoại môn.")
		if cue.trigger=="side.jade": g.say(QUESTS.data["side.jade"].reward)
		g.save_game.tick(g,0.)

func draw_cue(ui) -> void:
	ui.draw_rect(Rect2(0,0,1920,84),Color("06161cee"))
	ui.draw_rect(Rect2(0,996,1920,84),Color("06161cee"))
	ui.draw_texture_rect(ui.jade.context.STROKE,Rect2(24,711,1872,280),false,Color("041b22ef"))
	ui.ornament(Vector2(960,751),201)
	ui.text_at(cue.title,Vector2(960,809),39,ui.GOLD,.5,true)
	ui.text_at(cue.subtitles[subtitle],Vector2(960,880),33,ui.PAPER,.5,true)
	ui.text_at("E   Tiếp tục      ·      Esc   Bỏ qua",Vector2(960,949),23,ui.TEAL,.5)

func nearby(g) -> int:
	if g.move!="" or g.pathway.sitting or g.mode!="play" or g.crossing.active or g.trial.active or g.village.arrival: return -1
	var best:=-1
	var dist:=INF
	for i in g.village.targets.size():
		var point: Dictionary=g.village.targets[i]
		if not point_visible(g,point): continue
		var distance: float=g.hero.distance_to(point.at)
		if distance<dist and distance<(1.69 if point.kind=="npc" else 1.31):
			dist=distance
			best=i
	return best

func describe(g,id: int) -> String:
	var point: Dictionary=g.village.targets[id]
	if river.at(g,point.id) and point.kind!="npc":
		return "Tĩnh tâm" if river.current(g).get("breath",false) else river.current(g).title
	if point.id=="trial_lamp" and receipts.has("exam") and not flags.lamp: return "Ngồi thử đèn"
	if point.kind=="npc":
		if point.id=="herbalist" and flags.farewell: return "Vấn tâm"
		return names[point.id]
	return point.text

func interact(g) -> bool:
	var id:=nearby(g)
	if id<0: return false
	var point: Dictionary=g.village.targets[id]
	if river.at(g,point.id):
		river.encounter(g,river.current(g))
		return true
	match point.kind:
		"exit": g.village.travel(point.id)
		"sign": inspect(g,point)
		"npc":
			speaker=point.id
			g.npc=3 if speaker in g.village.COURT_ACTORS else g.village.SPEAKERS.find(speaker)
			g.village.state.npcs[speaker].met=true
			g.mode="talk"
			g.motor.stop_running()
			g.arts.guarding=false
			g.facing=g.heading(g.hero,point.at)
			greet(g)
			autosave=true
	return true

func available(g,id:String) -> bool:
	var a: Dictionary=LINES.data.actions[id]
	return not receipts.has(id) and matches(g,a.get("when",[]))

func greet(g) -> void:
	choice=0
	rows.clear()
	history_index=-1
	happy=flags.delivered if speaker=="healer" else flags.report
	for node in LINES.data.nodes[speaker]:
		if not matches(g,node.when): continue
		line=node.text
		for key in node.choices:
			if available(g,key): option(LINES.data.actions[key].label,key)
		break
	for job in discovered(g):
		if speaker==job.actor and available(g,job.action):
			option(LINES.data.actions[job.action].label,job.action)
	if rows.size()<4: option("Cáo từ.","leave")

func dialogue(g,k: int) -> void:
	if history_index>=0 or k not in [KEY_E,KEY_ENTER,KEY_KP_ENTER] or rows[choice][1]=="leave":
		super(g,k)
		return
	var id: String=rows[choice][1]
	if id.begins_with("river."):
		river.respond(g,id)
		return
	if not available(g,id): return
	var a: Dictionary=LINES.data.actions[id]
	remember(line)
	remember("Lâm Vân   ·   "+a.label)
	var cost:=int(a.get("herbs",0))
	if g.pathway.herbs<cost:
		answer(LINES.data.shortage%cost,false)
		return
	g.pathway.herbs-=cost
	if a.has("flag"): flags[a.flag]=true
	if a.has("quest"): g.quest=int(a.quest)
	if a.has("motive"): motive=int(a.motive)
	if a.get("once",false):
		receipts[id]=true
		g.save_game.wait=0.
	var reward: Dictionary=a.get("reward",{})
	silver+=int(reward.get("silver",0))
	merit+=int(reward.get("merit",0))
	g.arts.points+=int(reward.get("points",0))
	g.pathway.stock[0]+=int(reward.get("pill",0))
	g.pathway.stock[1]+=int(reward.get("qi_pill",0))
	match a.get("command",""):
		"sect":
			g.mode="trade"
			tab=3
			cursor=0
			hint=""
		"shop":
			g.mode="trade"
			tab=2
			cursor=0
			hint=""
		"heal":
			g.hp=g.MAX_HP
			g.qi=100.
			g.stamina=100.
			g.mode="play"
			g.say("Đã hồi phục sinh lực, linh lực và thể lực")
		"reflect": greet(g)
		_:
			if a.has("response"): answer(a.response)
			else: g.mode="play"
	g.sounds.play("menu")
	autosave=true
