extends "res://game/journey_save.gd"
## No implicit promotion of a Sandbox save to Campaign. Reuse safe write and backup.
# A missing court slot falls back to the most recent matching Campaign slot.
const AUTO_FILE="user://campaign-v2-court-auto.json"
const HAND_FILE="user://campaign-v2-court-hand.json"
var legacy={AUTO_FILE:"user://campaign-v2-cave-auto.json",HAND_FILE:"user://campaign-v2-cave-hand.json",
	"user://campaign-v2-cave-auto.json":"user://campaign-v2-trail-auto.json",
	"user://campaign-v2-cave-hand.json":"user://campaign-v2-trail-hand.json",
	"user://campaign-v2-trail-auto.json":"user://campaign-v2-grove-auto.json",
	"user://campaign-v2-trail-hand.json":"user://campaign-v2-grove-hand.json",
	"user://campaign-v2-grove-auto.json":"user://campaign-v2-forest-auto.json",
	"user://campaign-v2-grove-hand.json":"user://campaign-v2-forest-hand.json",
	"user://campaign-v2-forest-auto.json":"user://campaign-v2-auto.json",
	"user://campaign-v2-forest-hand.json":"user://campaign-v2-hand.json"}

static func slot_exists(file:String) -> bool:
	return FileAccess.file_exists(file) or FileAccess.file_exists(file+".bak")

func _init() -> void:
	format_version=2
	KEY="campaign_restore_v2"
	AUTO=AUTO_FILE
	MANUAL=HAND_FILE

func capture(g) -> Dictionary:
	g.village.flush_state()
	var data: Dictionary=super(g)
	data.mode="campaign"
	data.region=g.village.current.region_id
	data.spawn=g.village.entry
	data.world=g.village.state.duplicate(true)
	data.receipts=g.story.receipts.duplicate()
	data.path.erase("respawn")
	return data

func safe(g) -> bool:
	return not g.village.changing and not g.village.arrival and super(g)

func common(g,data: Dictionary) -> Dictionary:
	var copy:=data.duplicate(true)
	# Region harvest timers are identified by stable IDs, never by array index.
	copy.path.respawn=g.pathway.respawn.duplicate()
	copy.path.respawn.fill(0.)
	return copy

func valid(g,data) -> bool:
	if not data is Dictionary or data.get("mode")!="campaign" or data.get("version")!=2: return false
	if not data.get("path") is Dictionary or not super(g,common(g,data)): return false
	if not data.get("region") is String or not g.village.REGIONS.has(data.region): return false
	if not data.get("spawn") is String or not data.get("world") is Dictionary: return false
	if not g.village.known_spawn(data.region,data.spawn): return false
	var w: Dictionary=data.world
	if not number(w.get("clock")) or not number(w.get("river_seconds",0.)): return false
	for k in ["visited","areas","npcs","seen"]:
		if not w.get(k) is Dictionary: return false
	if not w.areas.has(data.region) or not w.areas.has("truc_khe") or w.visited.size()!=w.areas.size(): return false
	for cue in w.seen:
		if not g.story.CUES.data.has(cue) or not w.seen[cue] is bool: return false
	for key in w.areas:
		var a=w.areas[key]
		if not g.village.REGIONS.has(key) or not a is Dictionary or w.visited.get(key)!=true: return false
		if not a.get("plants") is Dictionary or not a.get("inspected") is Dictionary: return false
		for expiry in a.plants.values():
			if not number(expiry) or expiry>w.clock+45.01: return false
		for visited in a.inspected.values():
			if not visited is bool: return false
	for npc in g.village.SPEAKERS:
		var n=w.npcs.get(npc)
		if not n is Dictionary or not n.get("met") is bool or not w.areas.has(n.get("region")): return false
	if data.chapter.flags.rescue and not w.npcs.herbalist.met: return false
	if data.chapter.flags.healer and not w.npcs.healer.met: return false
	if data.journey.quest>0 and not w.npcs.headman.met: return false
	if not data.get("receipts") is Dictionary: return false
	for id in data.receipts:
		if not g.story.LINES.data.actions.has(id) or not g.story.LINES.data.actions[id].get("once",false) or data.receipts[id]!=true: return false
	for id in g.story.LINES.data.actions:
		var a: Dictionary=g.story.LINES.data.actions[id]
		if not a.get("once",false): continue
		if a.has("flag") and data.receipts.has(id)!=data.chapter.flags[a.flag]: return false
	if data.receipts.has("accept")!=(data.journey.quest>0): return false
	if data.chapter.flags.delivered and not data.chapter.flags.healer: return false
	if not data.chapter.flags.rescue and data.journey.quest>0: return false
	var forest:bool=w.visited.has("thanh_truc")
	if data.journey.quest==2 and not forest: return false
	var cave:bool=w.seen.get("cave",false)
	if cave and data.journey.quest!=2: return false
	if forest and cave!=w.areas.thanh_truc.inspected.get("cave",false): return false
	if data.chapter.flags.report and not cave: return false
	var seals:Dictionary=g.story.QUESTS.data["side.jade"]
	var steps:int=int(data.chapter.sequence)
	var cavern:bool=w.visited.has("ancient_cave")
	if cavern and not data.chapter.flags.report: return false
	var marks:Dictionary=w.areas.get("ancient_cave",{}).get("inspected",{})
	if steps>0 and not marks.get("verse",false): return false
	for i in seals.seals.size():
		if marks.get(seals.seals[i],false)!=(i<steps): return false
	var awake:bool=steps==seals.seals.size()
	if data.chapter.flags.relic!=awake or data.chapter.owned[seals.item]!=awake or w.seen.get(seals.cue,false)!=awake: return false
	if w.seen.get("first_breath",false)!=(data.path.realm>0): return false
	if data.path.realm>0 and (not data.path.opened[0] or data.path.realm>1): return false
	var found:Dictionary=g.story.all_samples(w.areas)
	if (found.strap or found.get("cord",false)) and not found.basket: return false
	for request in g.story.FORAGE.data.jobs.values():
		if data.receipts.has(request.action) and not g.story.collected(found,request): return false
	if not g.story.river.valid(w,awake,int(data.path.realm)): return false
	if not valid_court(g,data): return false
	if data.chapter.inside or not data.get("record") is Dictionary: return false
	return true

func valid_court(g,data:Dictionary) -> bool:
	var w:Dictionary=data.world
	var visited:bool=w.visited.has("outer_court")
	var paid:Dictionary=data.receipts
	var flags:Dictionary=data.chapter.flags
	if visited and not w.seen.get("exam",false): return false
	for id in g.village.COURT_ACTORS:
		var npc=w.npcs.get(id)
		if visited:
			if not npc is Dictionary or npc.get("region")!="outer_court" or not npc.get("met") is bool: return false
		elif w.npcs.has(id): return false
	if paid.has("exam") and (not visited or not w.npcs.elder.met): return false
	var lit:Dictionary=w.areas.get("outer_court",{}).get("inspected",{})
	if flags.lamp!=lit.get("trial_lamp",false) or (flags.lamp and not paid.has("exam")): return false
	if flags.member and not flags.lamp: return false
	if not flags.member and (data.chapter.donations>0 or data.chapter.owned[5]): return false
	var active:=0
	for job in g.story.ORDERS.data.jobs:
		var take:bool=paid.has("take_"+job)
		if take and (not flags.member or not w.npcs.steward.met): return false
		if paid.has("finish_"+job):
			if not take: return false
		elif take: active+=1
	if active>1: return false
	if (lit.has("west_light") or lit.has("east_light")) and not paid.has("take_watch"): return false
	if paid.has("finish_watch") and not (lit.get("west_light",false) and lit.get("east_light",false)): return false
	if paid.has("hand_parcel") and (not paid.has("take_parcel") or not w.npcs.healer.met): return false
	if paid.has("finish_parcel") and not paid.has("hand_parcel"): return false
	return true

func queue_load(g,file: String) -> bool:
	if file not in [AUTO,MANUAL]: return false
	while legacy.has(file) and not slot_exists(file): file=legacy[file]
	var data:=read_data(g,file)
	var backup:=data.is_empty()
	if backup: data=read_data(g,file+".bak")
	if data.is_empty():
		confirm="Ô Campaign bị lỗi hoặc khác phiên bản" if FileAccess.file_exists(file) or FileAccess.file_exists(file+".bak") else "Ô Campaign chưa có dữ liệu"
		return false
	confirm=""
	g.get_tree().set_meta(KEY,[data,backup])
	return true

func load_slot(g,file: String) -> void:
	if queue_load(g,file): g.get_tree().reload_current_scene()

func restore(g) -> void:
	var tree=g.get_tree()
	if not tree.has_meta(KEY): return
	var info=tree.get_meta(KEY)
	tree.remove_meta(KEY)
	var data: Dictionary=info[0]
	var at:=Vector3(data.at[0],data.at[1],data.at[2])
	if not valid(g,data) or not g.village.mount(data.region,data.spawn,data.world,at):
		tree.set_meta("load_error","Không tìm được điểm đến của ô lưu")
		tree.call_deferred("change_scene_to_file","res://game/campaign/launch.tscn")
		return
	var values:=common(g,data)
	values.path.respawn=g.pathway.respawn.duplicate()
	apply_sections(g,values)
	g.story.receipts=data.receipts.duplicate()
	if g.village.current.has_method("sync_seals"): g.village.current.sync_seals(g.story.sequence)
	g.configure_encounter()
	# A registered v0.9.5 character has not yet made the first crossing.
	if data.world.seen.get("exam",false) and not data.world.visited.has("outer_court") and data.region=="truc_khe" and at.distance_to(g.village.current.exits.to_court.at)<1.32:
		if g.village.mount("outer_court","landing"):
			g.story.autosave=true
			wait=0.
	g.mode="victory" if g.story.flags.ending else "play"
	g.say("Đã khôi phục từ bản dự phòng" if info[1] else "Đã tải hành trình")
