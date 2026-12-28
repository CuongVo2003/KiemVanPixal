extends "res://game/main.gd"
## Keep the real motor, combat, arts, UI and player alive across region swaps.
class LocalCrossing extends "res://game/crossing.gd":
	func nearby(_g) -> int: return -1
	func interact(_g) -> bool: return false

var board=preload("river_board.gd").new()
var atlas=preload("trail_map.gd").new()

func _ready() -> void:
	campaign=true
	demo=PackedStringArray()
	village=preload("region_host.gd").new()
	story=preload("narrative.gd").new()
	save_game=preload("campaign_save.gd").new()
	crossing=LocalCrossing.new()
	villagers=[]
	ai="dead"
	wolf_hp=0.
	super()
	atlas.bind(ui)
	atlas.visible=false
	ui.add_child(atlas)
	board.bind(ui)
	board.hide()
	ui.add_child(board)

func setup() -> void:
	super()
	if get_tree().has_meta("seen_opening"):
		get_tree().remove_meta("seen_opening")
		village.state.seen.opening=true
	mode="play"
	hero=village.current.spawns.start
	focus=hero
	var tree=get_tree()
	if tree.has_meta("campaign_slot"):
		var slot=tree.get_meta("campaign_slot")
		tree.remove_meta("campaign_slot")
		save_game.queue_load(self,save_game.AUTO if slot=="auto" else save_game.MANUAL)
		if save_game.confirm!="":
			tree.set_meta("load_error",save_game.confirm)
			tree.call_deferred("change_scene_to_file","res://game/campaign/launch.tscn")

func optional_encounter() -> bool: return village.current.encounter=="grey_wolf"

func enters_range() -> bool:
	if optional_encounter(): return village.current.detection.has_point(Vector2(hero.x,hero.z))
	return super()

func leaves_range() -> bool:
	if optional_encounter(): return not combat.arena.grow(.56).has_point(Vector2(hero.x,hero.z))
	return super()

func configure_encounter() -> void:
	var area=village.current
	combat.arena=area.arena
	combat.locked=false
	arts.reset_target()
	attack_no=0
	wolf_flash=0.
	counter_window=0.
	aim=Vector3.LEFT
	dying=0.
	timer=0.
	hit=false
	ai="dead"
	wolf_hp=0.
	var grey:=optional_encounter()
	encounter_name=story.FORAGE.data.hunt.title if grey else "Xích Diệm Lang"
	encounter_hp=story.FORAGE.data.hunt.life if grey else WOLF_HP
	if actors.size()>3:
		actors[3][0].material_override.set_shader_parameter("ash",grey)
		actors[3][0].pixel_size=.0175 if grey else .021
	if (grey and not story.found(self).get("grey_wolf",false)) or (area.encounter=="red_wolf" and quest==1):
		combat.home=area.spawns.wolf
		enemy=combat.home
		wolf_hp=encounter_hp
		ai="idle"

func retry() -> void:
	super()
	if village.current.encounter!="":
		hero=village.current.spawns.retry
		focus=hero
		configure_encounter()

func _unhandled_input(event):
	if mode=="trial_board":
		board.handle(event)
		return
	if mode=="atlas":
		atlas.handle(event)
		return
	if mode=="play" and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F2:
		if save_game.safe(self) and not pathway.sitting: atlas.open_map()
		return
	if mode=="story_cue":
		story.cue_input(self,event)
		return
	super(event)

func draw_residents() -> void: village.draw_residents(self)
func nearest() -> int: return -1
func step(dt):
	if story.flags.relic and mode not in ["pause","defeat"] and not story.river.done(self).has("register"):
		village.state.river_seconds=village.state.get("river_seconds",0.)+dt
	var breath:int=pathway.cycles
	var previous:int=pathway.realm
	super(dt)
	if pathway.cycles!=breath:
		story.river.on_breath(self)
		story.attend_lamp(self)
	if previous==0 and pathway.realm==1:
		notice_time=0.
		story.start_cue(self,"first_breath")
	if optional_encounter() and leaves_range(): combat.locked=false
	village.tick(dt)
