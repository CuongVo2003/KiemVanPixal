extends "res://game/ui/celestial_jade/jade_control.gd"
const VISTA = preload("res://art/vista.png")
const SILK = preload("res://game/ui/celestial_jade/silk.png")
const CUES = preload("content/cinematics.tres")
const SaveSlots=preload("campaign_save.gd")
const PICKS=["Khởi hành","Tiếp tục   ·   Tự lưu","Tải ô lưu tay","Development Sandbox","Thoát"]
var serif:=SystemFont.new()
var sans:=SystemFont.new()
var tick:=0.
var index:=0
var controls: Array[Button]=[]
var pending:=false
var cue:=-1
var confirming:=false
var note:=""
var items:=PICKS

func _ready() -> void:
	hud=self
	get_tree().set_meta("mode_picker",true)
	serif.font_names=["Cambria","Times New Roman"]
	sans.font_names=["Segoe UI","Arial"]
	if get_tree().has_meta("load_error"):
		note=get_tree().get_meta("load_error")
		get_tree().remove_meta("load_error")
	for i in PICKS.size():
		var b:=Button.new()
		b.position=Vector2(129,386+89*i)
		b.size=Vector2(532,83)
		b.flat=true
		b.mouse_default_cursor_shape=CURSOR_POINTING_HAND
		for key in ["focus","hover","pressed","hover_pressed"]: b.add_theme_stylebox_override(key,StyleBoxEmpty.new())
		b.focus_entered.connect(func(): index=i)
		b.gui_input.connect(func(e):
			if e is InputEventMouseMotion and e.relative.length()>.1: b.grab_focus())
		b.pressed.connect(func(): choose(i))
		controls.append(b)
		add_child(b)
	show_options(PICKS)

func show_options(labels: Array) -> void:
	items=labels
	for i in controls.size():
		controls[i].visible=i<items.size()
		if i<items.size(): controls[i].accessibility_name=items[i]
	if items.size(): controls[0].grab_focus()

func launch(slot: String) -> void:
	if pending: return
	pending=true
	if slot=="sandbox":
		get_tree().call_deferred("change_scene_to_file","res://game/village.tscn")
		return
	if slot!="new": get_tree().set_meta("campaign_slot",slot)
	else: get_tree().set_meta("seen_opening",true)
	get_tree().call_deferred("change_scene_to_file","res://game/campaign/campaign.tscn")

func choose(i: int) -> void:
	if pending: return
	note=""
	if confirming:
		confirming=false
		if i==0:
			show_options(PICKS)
			return
		i=0
	elif i==0 and SaveSlots.slot_exists(SaveSlots.AUTO_FILE):
		confirming=true
		show_options(["Hủy","Bắt đầu hành trình mới"])
		return
	match i:
		0:
			cue=0
			show_options([])
		1: launch("auto")
		2: launch("hand")
		3: launch("sandbox")
		4: get_tree().quit()

func _input(e:InputEvent) -> void:
	if pending: return
	var click:bool=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var k:Key=KEY_NONE
	if e is InputEventKey and e.pressed and not e.echo: k=e.keycode
	if cue>=0:
		if k==KEY_ESCAPE and CUES.data.opening.skippable: cue=CUES.data.opening.subtitles.size()
		elif click or k in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: cue+=1
		else: return
		if cue>=CUES.data.opening.subtitles.size(): launch("new")
	elif k in [KEY_W,KEY_UP,KEY_DOWN,KEY_S,KEY_TAB]:
		controls[posmod(index+(-1 if k in [KEY_W,KEY_UP] else 1),items.size())].grab_focus()
	elif k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: choose(index)
	elif k==KEY_ESCAPE and confirming: choose(0)
	elif k in [KEY_F8,KEY_F9] and not confirming: choose(1 if k==KEY_F8 else 2)
	else: return
	get_viewport().set_input_as_handled()

func _process(dt:float) -> void:
	tick+=dt
	queue_redraw()

func _draw() -> void:
	draw_texture_rect(VISTA,Rect2(-120+sin(tick*.12)*60,-32,2160,1190),false)
	draw_rect(Rect2(0,0,1920,1080),Color("08252e6b"))
	for i in 65:
		var p:=Vector2(fposmod(i*173.+tick*18.,1920.),fposmod(i*309.-tick*11.,1080.))
		draw_circle(p,1+i%3,Color(1,.86,.55,.55+.34*sin(i+tick)))
	if cue>=0:
		if cue>=CUES.data.opening.subtitles.size(): return
		ink(62,332,1796,382)
		draw_texture_rect(CREST,Rect2(912,356,96,98),false)
		caption(CUES.data.opening.subtitles[cue],960,532,42,PAPER,.5,true,4,1458)
		caption("E   Tiếp tục       ·       Esc   Bỏ qua",960,630,25,GOLD,.5)
		return
	draw_texture_rect(SILK,Rect2(0,0,804,1080),false)
	draw_texture_rect(CREST,Rect2(139,108,87,91),false)
	caption("Kiếm Vân",246,187,83,GOLD)
	caption("Quyển I    ·    Phàm Trần Vấn Đạo",152,275,34)
	line_gold(153,310,450)
	cloud(602,275,86,true)
	caption("STORY CAMPAIGN     /     RỪNG THANH TRÚC",156,359,22,JADE,0,false)
	for i in items.size():
		var y:=427+i*89
		if i==index: ink(108,y-46,574,92,Color("b1f0cb"))
		jewel(Vector2(164,y),16 if i==index else 9)
		caption(items[i],202,y+12,36,INK if i==index else PAPER,0,true,0 if i==index else 4)
	if confirming: caption("Lần tự lưu tới sẽ thay thế ô tự lưu cũ.",151,659,27,GOLD)
	if note!="": caption(note,155,881,26,GOLD)
	caption("W / S    Chọn       ·       Enter    Xác nhận",154,984,25,PAPER)
	caption("V0.9.6    /    BẢN DUYỆT",1845,1018,23,GOLD,1,false)
