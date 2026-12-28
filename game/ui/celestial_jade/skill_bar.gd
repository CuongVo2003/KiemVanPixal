extends "jade_control.gd"
const SKILL_ICONS = [5,8,9,6,10,11,7]
const KEYS = [KEY_Q,KEY_R,KEY_T,KEY_Y]
var hover := -1

func _ready() -> void:
	for i in 4:
		var button := Button.new()
		button.name = "Slot"+OS.get_keycode_string(KEYS[i])
		button.flat = true
		button.focus_mode = FOCUS_NONE
		button.position = Vector2(i*138,0)
		button.size = Vector2(122,150)
		button.mouse_force_pass_scroll_events = false
		button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		button.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
		button.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
		button.mouse_entered.connect(func(): hover=i)
		button.mouse_exited.connect(func(): hover=-1)
		button.pressed.connect(func():
			if g.mode=="play" and not g.crossing.active: command(KEYS[i]))
		add_child(button)

func _draw() -> void:
	var a = g.arts
	ink(-127,35,790,130)
	line_gold(-43,122,622)
	cloud(-101,73,122)
	cloud(515,73,122,true)
	for i in 4:
		var id: int = -1 if i==0 else a.slots[i-1]
		var c := Vector2(61+i*138,60)
		var cd: float = g.cooldown if i==0 else a.cd[id]
		var duration: float = g.WAVE_COOLDOWN if i==0 else a.COOLDOWN[id]
		var cost: float = g.WAVE_COST if i==0 else a.COST[id]
		var active := i==hover
		var poor: bool = g.qi<cost
		medal(4 if i==0 else SKILL_ICONS[id],c,54 if active else 51,active)
		if cd>0.:
			var sector := PackedVector2Array([c])
			for j in 49:
				sector.append(c+Vector2.from_angle(-PI*.5+TAU*cd/duration*j/48.)*49)
			if cd>.01: draw_colored_polygon(sector,Color("021729bb"))
			caption("%.1f"%cd,c.x,c.y+10,30,PAPER,.5,false)
		if poor:
			draw_circle(c+Vector2(39,-30),17,INK)
			draw_texture_rect_region(MARKS,Rect2(c+Vector2(26,-43),Vector2(26,26)),Rect2(72,0,72,72))
			draw_line(c+Vector2(29,-20),c+Vector2(49,-40),Color("ff9974"),3,true)
		keycap(OS.get_keycode_string(KEYS[i]),c.x,121,48,active)
		if i<3: jewel(c+Vector2(69,62),8)
		if active:
			var title: String = "Vân Trảm" if i==0 else a.NAMES[id]
			ink(c.x-212,-54,424,58)
			caption("%s  ·  %d linh lực"%[title,cost],c.x,-17,25,Color("ffb586") if poor else GOLD,.5)
