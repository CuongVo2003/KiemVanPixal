extends "res://game/main.gd"
## Editor-only. F2 returns to the bridge, F3 starts a wolf encounter.
class PreviewSave extends "res://game/journey_save.gd":
	func tick(_g,_d: float) -> void: pass
	func restore(_g) -> void: pass
	func manual(g) -> void: g.say("Xem thử   ·   Đã cách ly ô lưu")
	func load_slot(_g,_file: String) -> void: pass

func _ready() -> void:
	set_meta("jade_preview",true)
	save_game=PreviewSave.new()
	demo=PackedStringArray()
	super()
	demo=PackedStringArray(["jade"])
	place(false)

func place(battle: bool) -> void:
	trial.active=false
	trial.marks.clear()
	trial.echoes.clear()
	story=preload("res://game/chronicle.gd").new()
	pathway=preload("res://game/inner_path.gd").new()
	arts=preload("res://game/cultivation.gd").new()
	retry()
	mode="play"
	hero=Vector3(8.26,0,0.32) if battle else Vector3(-.32,0,.57)
	focus=hero
	facing=Vector3.RIGHT
	story.flags.rescue=battle
	quest=1 if battle else 0
	hp=96.
	qi=60.
	stamina=78.
	pathway.progress=22
	pathway.stock[0]=2
	ai="idle"
	wolf_hp=WOLF_HP
	enemy=Vector3(11.3,0,-.3)
	notice_time=0.
	opening=0.
	cooldown=0.
	ui.jade.linger=0.

func _unhandled_input(e: InputEvent) -> void:
	if mode=="play" and e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_F2,KEY_F3]:
		place(e.keycode==KEY_F3)
		return
	super(e)
