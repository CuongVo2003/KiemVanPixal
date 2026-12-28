extends "jade_control.gd"
const SILK = preload("silk.png")
const FADE = preload("silk.gdshader")
const ITEMS = ["Tiếp tục","Nhân vật","Cài đặt","Lưu / Tải","Chọn chế độ","Thoát"]
const SETTINGS = [KEY_F11,KEY_F6,KEY_R,KEY_F,KEY_M,KEY_F10]
var page := "Tạm dừng"
var index := 0
var origin := 0
var pending := KEY_NONE
var feedback := ""
var rows: Array[Button] = []
var entries: Array = []
var opened := false
var selection := 0.

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	size = Vector2(1920,1080)
	var shade := ColorRect.new()
	shade.size = size
	shade.color = Color("041e285c")
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	shade.show_behind_parent = true
	add_child(shade)
	var silk := TextureRect.new()
	silk.texture = SILK
	silk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	silk.size = Vector2(910,1080)
	silk.mouse_filter = MOUSE_FILTER_IGNORE
	silk.show_behind_parent = true
	var mat := ShaderMaterial.new()
	mat.shader = FADE
	silk.material = mat
	add_child(silk)
	var list := VBoxContainer.new()
	list.position = Vector2(130,244)
	list.size.x = 468
	list.add_theme_constant_override("separation",6)
	list.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(list)
	for i in 7:
		var row := Button.new()
		row.flat = true
		row.custom_minimum_size = Vector2(468,78)
		row.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		for state in ["normal","hover","pressed","focus","hover_pressed"]:
			row.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		list.add_child(row)
		rows.append(row)
		row.focus_entered.connect(func(): index=i)
		row.gui_input.connect(func(e):
			if e is InputEventMouseMotion and e.relative.length()>0.1 and row.visible: row.grab_focus())
		row.pressed.connect(func():
			if g.mode=="pause" and row.visible:
				index=i
				choose())

func change(next: String, at := 0) -> void:
	page=next
	index=at
	feedback=""
	g.save_game.confirm=""
	match page:
		"Tạm dừng": entries=ITEMS if g.get_tree().has_meta("mode_picker") or g.campaign else ITEMS.slice(0,4)+["Thoát"]
		"Nhân vật": entries=["Trở lại"]
		"Cài đặt": entries=["Toàn màn hình","Chiều sâu","Rung máy","Chớp sáng","Âm thanh","Nhạc nền","Trở lại"]
		"Lưu / Tải": entries=["Lưu tay","Tải tự lưu","Tải lưu tay","Trở lại"]
		_: entries=["Hủy","Xác nhận"]
	for i in rows.size():
		rows[i].visible=i<entries.size()
		if rows[i].visible: rows[i].accessibility_name=entries[i]
	rows[index].grab_focus()
	selection=float(index)
	queue_redraw()

func sync(dt: float) -> void:
	visible=g.mode=="pause"
	if not visible:
		opened=false
		return
	if not opened:
		opened=true
		origin=0
		change("Tạm dừng")
		modulate.a=0.
	modulate.a=minf(1.,modulate.a+dt*9.)
	selection=lerpf(selection,index,1.-exp(-dt*30.))
	queue_redraw()

func resume() -> void:
	g.save_game.confirm=""
	g.mode="play"
	hide()
	opened=false

func back() -> void:
	if page=="Tạm dừng": resume()
	elif page in ["Tải hành trình?","Ghi lưu tay?"]: change("Lưu / Tải",[KEY_F5,KEY_F8,KEY_F9].find(pending))
	else: change("Tạm dừng",origin)

func confirm_slot(key: Key) -> void:
	if g.has_meta("jade_preview"):
		feedback="Bản xem thử không truy cập ô lưu."
		return
	if key==KEY_F5 and not g.save_game.safe(g):
		feedback="Chỉ lưu khi đứng vững ngoài giao đấu."
		return
	pending=key
	origin=3
	change("Ghi lưu tay?" if key==KEY_F5 else "Tải hành trình?")

func perform() -> void:
	if page=="Về tựa game?":
		g.get_tree().change_scene_to_file("res://game/campaign/launch.tscn")
		return
	if page=="Thoát game?":
		g.get_tree().quit()
		return
	if pending==KEY_F5:
		g.save_game.manual(g)
		change("Lưu / Tải")
		feedback=g.notice
	else:
		var file: String = g.save_game.AUTO if pending==KEY_F8 else g.save_game.MANUAL
		g.save_game.load_slot(g,file)
		feedback=g.save_game.confirm

func choose() -> void:
	match page:
		"Tạm dừng":
			origin=index
			if index==0: resume()
			elif entries[index]=="Thoát": change("Thoát game?")
			else: change(["","Nhân vật","Cài đặt","Lưu / Tải","Về tựa game?","Thoát game?"][index])
		"Nhân vật": back()
		"Cài đặt":
			if index==6: back()
			else: command(SETTINGS[index])
		"Lưu / Tải":
			if index==3: back()
			else: confirm_slot([KEY_F5,KEY_F8,KEY_F9][index])
		_:
			if index==0: back()
			else: perform()

func _input(e: InputEvent) -> void:
	if g.mode!="pause" or not (e is InputEventKey) or not e.pressed: return
	get_viewport().set_input_as_handled()
	if e.echo: return
	if not opened: sync(0.)
	g.block_until_release(e.keycode)
	match e.keycode:
		KEY_ESCAPE: back()
		KEY_F1: resume()
		KEY_A,KEY_LEFT,KEY_W,KEY_UP,KEY_S,KEY_DOWN,KEY_D,KEY_RIGHT,KEY_TAB:
			var previous: bool = e.keycode in [KEY_A,KEY_LEFT,KEY_W,KEY_UP] or (e.keycode==KEY_TAB and e.shift_pressed)
			index=posmod(index+(-1 if previous else 1),entries.size())
			rows[index].grab_focus()
		KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: choose()
		KEY_X:
			origin=entries.size()-1 if page=="Tạm dừng" else origin
			change("Thoát game?")
		KEY_F8,KEY_F9:
			if page=="Tải hành trình?" and pending==e.keycode: perform()
			else: confirm_slot(e.keycode)
		KEY_R,KEY_F,KEY_M,KEY_F6,KEY_F10,KEY_F11:
			command(e.keycode)
			feedback=setting(SETTINGS.find(e.keycode))

func setting(i: int) -> String:
	var on: bool = [get_window().mode==Window.MODE_FULLSCREEN,g.rendering.enabled,g.shake_enabled,g.feedback,not AudioServer.is_bus_mute(0),g.sounds.music_enabled][i]
	return ["Toàn màn hình","Chiều sâu","Rung máy","Chớp sáng","Âm thanh","Nhạc nền"][i]+"    ·    "+("Bật" if on else "Tắt")

func _draw() -> void:
	draw_texture_rect(CREST,Rect2(144,90,92,94),false)
	caption(page,261,161,60,GOLD,0,true,4,423)
	line_gold(151,200,396)
	jewel(Vector2(351,200),12)
	cloud(545,173,67,true)
	var active_y := 283.+selection*84
	ink(109,active_y-46,523,92,Color("8be3baac"))
	ink(100,active_y-47,495,94,Color("ceffdaee"))
	for i in entries.size():
		var y := 283+i*84
		var item: String = setting(i) if page=="Cài đặt" and i<6 else entries[i]
		if i==index:
			jewel(Vector2(163,y),19,Color("22d39b"))
			cloud(536,y-21,67,true)
		else: jewel(Vector2(163,y),9,GOLD)
		caption(item,201,y+12,35 if page!="Cài đặt" else 30,INK if i==index else PAPER,0,true,0 if i==index else 4,341)
	if page=="Cài đặt":
		ink(804,117,1060,843,Color("031b23ef"))
		caption("Điều khiển",1324,245,41,GOLD,.5)
		line_gold(1010,275,628)
		var help := [
			["WASD","Di chuyển    ·    1–4   Góc máy"],
			["E","Trò chuyện, nhảy, bám thang"],
			["J  /  K","Đòn nhẹ, nặng    ·    Chuột trái, phải"],
			["F  /  Space","Đỡ, né    ·    Shift   Khinh công"],
			["Q  /  R T Y","Vân Trảm và ba chiêu đã gán"],
			["C  /  Tab","Đổi thế, khóa địch    ·    G   Thử thách"],
			["V  /  N  /  B","Tu luyện, thiền, công pháp"],
			["H  /  L  /  I","Dùng đan, nhật ký, túi đồ"],
			["F5  /  F8  /  F9","Lưu khi chơi, tải tự lưu, tải lưu tay"],
			["F11  /  F6","Toàn màn hình, chiều sâu"],
			["R  /  F","Khi tạm dừng    ·    Rung, chớp sáng"],
			["M  /  F10","Âm thanh, nhạc nền"]]
		for i in help.size():
			caption(help[i][0],1005,324+i*47,25,JADE,0,false)
			caption(help[i][1],1206,324+i*47,25)
	elif page=="Nhân vật":
		var p = g.pathway
		medal(0,Vector2(218,425),61)
		caption("Lâm Vân",316,415,39,GOLD)
		caption(p.REALMS[p.realm]+"   ·   "+p.METHODS[p.method],316,459,26,JADE)
		var stats := ["Sinh lực   %d / %d"%[ceili(g.hp),g.MAX_HP],"Linh lực   %d / 100"%ceili(g.qi),"Thể lực    %d / 100"%ceili(g.stamina),"Tu vi        %d / %d"%[p.progress,p.cap()]]
		for i in stats.size(): caption(stats[i],175,550+i*52,30)
	elif page in ["Về tựa game?","Thoát game?","Tải hành trình?","Ghi lưu tay?"]:
		var msg := "Tiến độ chưa lưu sẽ mất."
		if page=="Ghi lưu tay?": msg="Ô lưu tay hiện tại sẽ được thay thế."
		elif page=="Tải hành trình?":
			caption("Ô tự lưu" if pending==KEY_F8 else "Ô lưu tay",163,466,30,GOLD)
		caption(msg,163,513,27)
	elif page=="Lưu / Tải" and g.has_meta("jade_preview"):
		caption("Xem thử   ·   Đã cách ly ô lưu",160,653,25,GOLD)
	if feedback!="": caption(feedback,142,877,26,GOLD,0,true,5,494)
	ink(52,915,620,98,Color("051d28d9"))
	keycap("Enter",182,964,96)
	caption("Chọn",243,973,27)
	keycap("Esc",381,964,70)
	caption("Trở lại",431,973,27)
