extends "jade_control.gd"
var fighting := false
var action := ""
var code := KEY_NONE
var area := ""
var dwell := 0.0
var hits: Array[Button] = []

func _ready() -> void:
	for i in 9:
		var b := Button.new()
		b.flat = true
		b.focus_mode = FOCUS_NONE
		b.mouse_force_pass_scroll_events = false
		b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		b.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
		b.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
		b.visible = false
		add_child(b)
		hits.append(b)
		b.pressed.connect(func():
			if g.mode!="play" or not b.visible: return
			var k: Key = [KEY_H,KEY_C,KEY_L,KEY_I,KEY_SPACE,code,KEY_V,KEY_ESCAPE,KEY_F2][i]
			if k!=KEY_NONE: command(k))

func location() -> String:
	if g.campaign: return g.village.current.title
	var h: Vector3 = g.hero
	if g.story.inside: return "Hang đá cổ"
	if h.z< -6.5 and h.x>3.3: return "Thác Bạch Vân"
	if h.z< -6.5 and h.y>1.65: return "Thủy Đình"
	if h.z< -2.58 and h.x>.65 and h.x<3.2: return "Dốc ven suối"
	if h.y<-.14: return "Bến Trúc Khê"
	if h.z< -2.58 and h.x> -2.35: return "Bậc Thủy Đình"
	if h.x<.28: return "Trúc Khê"
	return "Cầu Vọng Nguyệt" if h.x<5.8 else "Rừng Thanh Trúc"

func update_context(dt: float, battle: bool) -> void:
	fighting = battle
	if not visible: return
	var place := location()
	if area!=place:
		area = place
		dwell = 2.
	dwell = maxf(0.,dwell-dt)
	action = ""
	code = KEY_NONE
	var s = g.story
	var path = g.crossing
	var id: int = s.nearby(g)
	var site: int = path.nearby(g)
	if g.counter_window>0.:
		action = "Phản kích"
		code = KEY_K
	elif path.on_ladder(): action = "W   Leo lên     ·     S   Leo xuống"
	elif id>=0:
		action = s.describe(g,id) if g.campaign else s.prompt(id)
		code = KEY_N if g.campaign and s.river.at(g,g.village.targets[id].id) and s.river.current(g).get("breath",false) else KEY_E
	elif site>=0:
		action = path.PROMPTS[site]
		code = KEY_E
		if path.armed==site: action = ("Giữ W để lên" if site==3 else "Giữ S để xuống")+"   ·   Hủy"
	elif not path.active and g.move=="" and g.nearest()>=0:
		code = KEY_E
		action = "Trò chuyện"
	elif g.trial.available(g):
		code = KEY_G
		action = "Tái đấu Huyền Lân" if g.trial.cleared else "Thử thách Huyền Lân"
	var free: bool = not path.active
	var book: bool = free and not fighting and g.ai in ["idle","dead"] and g.move==""
	var enabled := [free,free and fighting and g.move=="",book,book,free and fighting,code!=KEY_NONE,free,true,book and g.campaign and not g.pathway.sitting]
	var boxes := [Rect2(48,947,177,92),Rect2(234,948,134,90),Rect2(1514,959,178,79),Rect2(1698,959,183,79),Rect2(1675,959,196,79),Rect2(738,770,444,68),Rect2(197,36,327,149),Rect2(35,36,162,159),Rect2(1300,959,196,79)]
	for i in hits.size():
		hits[i].position = boxes[i].position
		hits[i].size = boxes[i].size
		hits[i].visible = enabled[i]
	queue_redraw()

func _draw() -> void:
	ink(1430,32,492,107)
	ink(1449,39,450,91)
	draw_texture_rect(SCROLL,Rect2(1467,52,54,64),false)
	caption(g.story.goal(g),1534,94,29,PAPER,0,true,6,300)
	cloud(1825,75,66,true)
	line_gold(1520,113,308)
	jewel(Vector2(1826,113),8)
	if g.cam.hint_time>0:
		caption("%d   ·   %s"%[g.cam.selected+1,g.cam.TITLES[g.cam.selected]],1850,163,24,GOLD,1)
	if g.save_game.saved_flash>0.: caption("Đã tự lưu",1850,200,24,JADE,1)
	if not fighting and dwell>0 and not g.story.inside:
		ink(749,35,422,81,Color("052027be"))
		caption(area,960,86,32,PAPER,.5)
		line_gold(857,102,206)
		jewel(Vector2(960,102),10)
	if hits[7].is_hovered():
		ink(24,225,362,64)
		caption("Esc   ·   Tạm dừng",205,265,25,GOLD,.5)
	elif hits[6].is_hovered():
		ink(42,223,492,61)
		caption("V   Tu luyện    ·    Tu vi   %d / %d"%[g.pathway.progress,g.pathway.cap()],287,264,25,JADE,.5)
	if not fighting: world_labels()
	if g.notice_time>0.:
		if fighting:
			ink(1270,212,660,71)
			caption(g.notice,1600,258,25,GOLD,.5,true,5,521)
		else:
			ink(430,664,1060,74)
			caption(g.notice,960,712,26,GOLD,.5,true,5,880)
	if action!="":
		ink(661,755,598,94)
		if code!=KEY_NONE:
			var w: float = hud.serif.get_string_size(action,HORIZONTAL_ALIGNMENT_LEFT,-1,29).x
			keycap(OS.get_keycode_string(code),927-w*.5,803,47,hits[5].is_hovered())
			caption(action,994,812,29,JADE,.5)
		else: caption(action,960,812,28,JADE,.5)
		if code==KEY_K: gauge(827,833,266,6,g.counter_window/1.14,JADE)
	if g.crossing.active: return
	ink(-46,920,476 if fighting else 352,151)
	cloud(15,998,83)
	line_gold(98,1030,235 if fighting else 115)
	medal(3,Vector2(93,985),39,hits[0].is_hovered())
	keycap("H",164,995,44,hits[0].is_hovered())
	caption("%.1f"%g.pathway.potion_cd if g.pathway.potion_cd>0. else "×%d"%g.pathway.stock[0],189,1004,25)
	if fighting:
		medal(13 if g.arts.unarmed else 12,Vector2(285,985),38,hits[1].is_hovered())
		keycap("C",350,995,44,hits[1].is_hovered())
	if hits[8].visible:
		ink(1215,934,760,139)
		keycap("F2",1345,995,57,hits[8].is_hovered())
		caption("Bản đồ",1385,1004,26)
	else: ink(1427,934,537,139)
	line_gold(1523,1030,317)
	cloud(1836,1003,67,true)
	if fighting:
		keycap("F",1571,995,44,g.arts.guarding)
		caption("Đỡ",1605,1004,28)
		keycap("Space",1731,995,104,hits[4].is_hovered())
		caption("Né",1792,1004,28)
		if g.arts.dash_cd>0: caption("Shift   %.1f"%g.arts.dash_cd,1840,946,23,GOLD,1)
	else:
		keycap("L",1547,995,44,hits[2].is_hovered())
		caption("Nhật ký",1582,1004,27)
		keycap("I",1731,995,44,hits[3].is_hovered())
		caption("Túi đồ",1764,1004,27)

func world_labels() -> void:
	if g.campaign:
		g.village.labels(self,g)
		return
	var s = g.story
	if s.inside:
		for i in 3:
			var pos: Vector2 = hud.project(s.SECRET+s.STONES[i],1.53)
			caption(s.SEALS[i],pos.x,pos.y,24,JADE if i<s.sequence else GOLD,.5)
		caption("Trăng soi mặt nước, nước nuôi rừng trúc",960,147,25,GOLD,.5)
		return
	for i in 2:
		var pos: Vector2 = g.cam.unproject_position(g.villagers[i]+g.cam.basis.y*1.75)
		if pos.x<68 or pos.x>1852 or pos.y<220: continue
		if (i==0 and g.quest!=1 and s.flags.rescue and not s.flags.report) or (i==1 and not s.flags.delivered):
			pos.y += 4*sin(g.t*3)
			jewel(pos,24,INK)
			caption("!",pos.x,pos.y+8,26,GOLD,.5)
		elif g.hero.distance_to(g.villagers[i])<4:
			caption(["Trưởng làng","A Liên"][i],pos.x,pos.y,24,PAPER,.5)
	for item in [[s.OLD, s.motive<0,"Chiếc giỏ cũ" if s.flags.farewell else "Lão hái thuốc"],[s.TRACE,s.flags.member,"Trận văn"],[s.COURT,true,"Thanh Vân Tiên Tông"]]:
		if item[1] and g.hero.distance_to(item[0])<5:
			var pos: Vector2 = hud.project(item[0],1.9)
			if pos.y>215: caption(item[2],pos.x,pos.y,24,GOLD,.5)
