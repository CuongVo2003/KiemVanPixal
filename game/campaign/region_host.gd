extends Node3D
## Session-owned region host. Only the registry can create a production map.
const REGIONS = {
	"outer_court":preload("regions/outer_court.tscn"),
	"ancient_cave":preload("regions/ancient_cave.tscn"),
	"outer_grove":preload("regions/outer_grove.tscn"),
	"thanh_truc":preload("regions/thanh_truc.tscn"),
	"truc_khe":preload("regions/truc_khe.tscn"),
	"herbalist_home":preload("regions/home.tscn")
}
const COURT_ACTORS={"elder":[7,1],"steward":[2,2]}
const ACTORS={"headman":[1,1],"healer":[2,2],"herbalist":[7,1]}
const SPEAKERS=["headman","healer","herbalist"]
var current
var session
var state: Dictionary={"visited":{},"areas":{},"clock":0.0,"npcs":{},"seen":{}}
var entry := "start"
var changing := false
var arrival := false
var targets: Array[Dictionary]=[]

func build() -> void:
	session=get_parent()
	mount("truc_khe","start")

func shader(file: String) -> ShaderMaterial:
	return current.shader(file)

func flush_state() -> void:
	if not current: return
	var area: Dictionary=state.areas[current.region_id]
	var path=session.pathway
	for i in current.plants.size():
		area.plants[current.plants.keys()[i]]=state.clock+maxf(0.,path.respawn[i])

func known_spawn(id:String,spawn:String) -> bool:
	if not REGIONS.has(id): return false
	var scene:SceneState=REGIONS[id].get_state()
	for i in scene.get_node_property_count(0):
		if scene.get_node_property_name(0,i)=="spawns":
			return scene.get_node_property_value(0,i).has(spawn)
	return false

func prepare(id: String,spawn: String):
	if not known_spawn(id,spawn): return null
	var scene=REGIONS[id].instantiate()
	scene.build()
	var ready_to_enter:bool=scene.region_id==id and scene.spawns.has(spawn) and scene.can_stand(scene.spawns[spawn])
	if scene.encounter!="":
		ready_to_enter=ready_to_enter and scene.arena.has_area() and scene.spawns.has("wolf") and scene.spawns.has("retry")
		if ready_to_enter:
			var wolf:Vector3=scene.spawns.wolf
			ready_to_enter=scene.can_stand(wolf) and scene.can_stand(scene.spawns.retry) and scene.arena.has_point(Vector2(wolf.x,wolf.z))
	if not ready_to_enter:
		scene.free()
		return null
	return scene

func mount(id: String,spawn: String,loaded: Dictionary={},at:=Vector3.INF) -> bool:
	if changing: return false
	changing=true
	var next=prepare(id,spawn)
	if next==null:
		changing=false
		return false
	var dest: Vector3=next.spawns[spawn]
	if next.can_stand(at): dest=Vector3(at.x,0,at.z)
	if loaded.is_empty(): flush_state()
	else: state=loaded.duplicate(true)
	if current:
		remove_child(current)
		current.free()
	current=next
	add_child(current)
	entry=spawn
	state.visited[id]=true
	if not state.areas.has(id): state.areas[id]={"plants":{},"inspected":{}}
	var area: Dictionary=state.areas[id]
	for npc in current.residents:
		if not state.npcs.has(npc): state.npcs[npc]={"region":id,"met":false}
	if current.has_method("sync_harvest"): current.sync_harvest(session.story.found(session))
	var path=session.pathway
	path.GARDEN=current.plants.values()
	path.respawn.clear()
	for key in current.plants:
		path.respawn.append(maxf(0.,area.plants.get(key,0.)-state.clock))
	targets.clear()
	for npc in current.residents: targets.append({"id":npc,"kind":"npc","at":current.residents[npc]})
	for pair in [[current.exits,"exit"],[current.signs,"sign"]]:
		for key in pair[0]:
			var point: Dictionary=pair[0][key].duplicate()
			point.merge({"kind":pair[1],"id":key})
			targets.append(point)
	session.hero=dest
	session.focus=dest
	session.combat.locked=false
	session.effects.clear()
	session.pending=""
	session.buffer=0.
	session.arts.guarding=false
	session.crossing.armed=-1
	session.rendering.sun.light_energy=.32 if current.indoor else 1.075
	session.rendering.atmosphere.ambient_light_energy=.36 if current.indoor else .51
	session.vista.visible=not current.indoor
	session.rendering.atmosphere.fog_enabled=not current.indoor
	session.rendering.atmosphere.background_color=Color("061c22")
	session.rendering.atmosphere.background_mode=Environment.BG_COLOR if current.indoor else Environment.BG_CANVAS
	session.rendering.band=Vector2.ZERO
	if loaded.is_empty(): session.configure_encounter()
	var forest:bool=current.region_id=="thanh_truc"
	session.rendering.atmosphere.fog_light_color=Color("7bb5aa") if forest else Color("afd3cc")
	session.rendering.sun.light_color=Color("ffeab7") if forest else Color("ffe1b5")
	if forest:
		session.rendering.sun.light_energy=.94
		session.rendering.atmosphere.ambient_light_energy=.46
	if current.has_method("sync_seals"): current.sync_seals(session.story.sequence)
	arrival=true
	changing=false
	return true

func unlocked(door:String) -> bool:
	var rule:Dictionary=session.story.QUESTS.data["vol1.mortal"].sites.get(door,{})
	return session.story.matches(session,rule.get("when",[]))

func travel(door: String) -> bool:
	var g=session
	if arrival or changing or g.mode!="play" or not current.exits.has(door) or not unlocked(door): return false
	var link: Dictionary=current.exits[door]
	if g.hero.distance_to(link.at)>1.32 or g.pathway.sitting or not g.save_game.safe(g): return false
	if not mount(link.target,link.spawn):
		g.say("Không thể mở lối đi. Bạn vẫn ở khu vực cũ.")
		return false
	if door=="forest": state.areas.truc_khe.inspected.forest=true
	g.notice_time=0.
	if door=="forest" and g.quest==0: g.say(g.story.LINES.data.signs.forest)
	g.save_game.wait=0.
	g.story.autosave=true
	g.sounds.play("wood")
	return true

func tick(dt: float) -> void:
	if not changing and session.mode=="play":
		state.clock+=dt
		if current.has_method("sync_seals"): current.sync_seals(session.story.sequence)
		if session.motor.is_on_floor(): arrival=false

func spring(p: Vector3) -> String:
	if current.region_id=="ancient_cave" and p.distance_to(current.signs.spring.at)<2.2: return "Linh tuyền"
	if current.signs.has("ferry") and p.distance_to(current.signs.ferry.at)<1.65: return "Bến Trúc Khê"
	return ""

func frame_passage(_p: Vector3,_camera: Camera3D) -> void: pass

func project_feet(at: Vector3, grounded: bool) -> void:
	current.project_feet(at,grounded)

func ambient(sound,at: Vector3) -> void:
	if sound.brook.is_inside_tree():
		sound.brook.volume_db=-47. if current.indoor else -20.-clampf(4.-at.z,0.,8.)*1.75
		if current.region_id=="thanh_truc": sound.brook.volume_db=-19.-minf(18.,absf(at.x)*1.85)
		sound.brook.pitch_scale=.98

func draw_residents(g) -> void:
	if current.has_method("sync_river"): current.sync_river(g.story.flags.relic,g.story.river.done(g))
	if current.region_id=="truc_khe": current.returned.visible=g.story.receipts.has("basket_home")
	var at_court:bool=current.region_id=="outer_court"
	if at_court:
		for item in g.actors[1]: item.visible=false
		current.sync_lamps(state.areas.outer_court.inspected)
	var cast:Dictionary=COURT_ACTORS if at_court else ACTORS
	for key in cast:
		var pair: Array=cast[key]
		var placed: bool=current.residents.has(key) and not (key=="herbalist" and g.story.flags.farewell)
		for item in g.actors[pair[0]]: item.visible=placed
		if placed:
			g.actor(pair[0],current.residents[key],pair[1],key=="headman",.009*sin(g.t*2.))
			var body=g.actors[pair[0]][0]
			body.modulate=Color(.56,.83,.78) if key=="herbalist" else Color.WHITE
			body.material_override.set_shader_parameter("tint",Color("a3ebff") if at_court else Color.WHITE)
			body.material_override.set_shader_parameter("ash",at_court and key=="elder")

func markers(fx,g) -> void:
	if current.region_id=="outer_court":
		var target:String=g.story.objective(g).get("subject","")
		if current.signs.has(target):
			fx.glyph(current.signs[target].at+Vector3.UP*.042,.61,g.t*.45,fx.JADE,.88)
	if current.signs.has("cave") and g.quest==2 and not state.seen.get("cave",false):
		fx.glyph(current.signs.cave.at+Vector3.UP*.032,.54,-g.t*.35,fx.JADE,.9)
	for id in current.exits:
		if not unlocked(id): continue
		var door:Dictionary=current.exits[id]
		if g.hero.distance_to(door.at)<6:
			fx.glyph(door.at+Vector3.UP*.034,.42,g.t*.43,fx.JADE,.69)

func labels(ui,g) -> void:
	for point in targets:
		var d: float=g.hero.distance_to(point.at)
		if d>7.4 or not g.story.point_visible(g,point): continue
		if point.get("hidden",false) or (point.id=="roster" and d>1.31): continue
		var is_npc: bool=point.kind=="npc"
		var p: Vector2=ui.hud.project(point.at,2.07 if is_npc else 1.38)
		if p.y<226 or p.y>839 or p.x<130 or p.x>1790: continue
		var title:String=g.story.describe(g,targets.find(point))
		if point.id==g.story.objective(g).get("subject") and (is_npc or d>=2.25):
			ui.jewel(p-Vector2(0,45+4*sin(g.t*3.)),15)
		if not is_npc and d<2.25: continue
		ui.ink(p.x-133,p.y-37,266,52,Color("062328bc"))
		ui.caption(title,p.x,p.y,24,ui.GOLD if is_npc else ui.JADE,.5,true,5,248)
