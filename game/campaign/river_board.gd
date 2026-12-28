extends "res://game/ui/celestial_jade/jade_control.gd"
const SILK=preload("res://game/ui/celestial_jade/silk.png")
const River=preload("river.gd")
const CONTROLS=[KEY_Z,KEY_R,KEY_H,KEY_ESCAPE]
var model
var entry:Dictionary
var moves:=""
var hint:=""
var hover:=-1
var cell:=0.
var corner:Vector2

func _ready() -> void:
	size=Vector2(1920,1080)
	mouse_filter=MOUSE_FILTER_STOP

func open_trial(part:Dictionary) -> void:
	entry=part
	moves=g.village.state.get("strokes","")
	g.motor.stop_running()
	g.arts.guarding=false
	g.mode="trial_board"
	hover=-1
	hint=""
	show()
	rebuild()

func rebuild() -> void:
	model=River.Board.replay(entry,moves)
	if entry.has("grid"):
		cell=658./maxi(entry.grid.size(),entry.grid[0].length())
		corner=Vector2(592,510)-Vector2(entry.grid[0].length(),entry.grid.size())*cell*.5
	g.village.state.strokes=moves
	g.story.autosave=true
	g.save_game.wait=0.
	queue_redraw()

func close_trial() -> void:
	hide()
	g.mode="play"
	g.save_game.tick(g,0.)

func handle(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key:Key=event.keycode
		if key in River.Board.KEYS or key in [KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT]: g.consumed_keys[key]=true
		match key:
			KEY_ESCAPE: close_trial()
			KEY_H: suggest()
			KEY_R:
				moves=""
				hint="Đã sắp lại từ đầu."
				rebuild()
			KEY_Z,KEY_BACKSPACE:
				moves=moves.left(maxi(0,moves.length()-1))
				hint=""
				rebuild()
			_:
				if entry.has("grid"):
					var i:=River.Board.KEYS.find(key)
					if i<0: i=[KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT].find(key)
					if i>=0: play(i)
				elif key in [KEY_1,KEY_2,KEY_3]: play(key-KEY_1)

func suggest() -> void:
	var route:String=entry.solution
	var same:=0
	while same<moves.length() and same<route.length() and moves[same]==route[same]: same+=1
	if same<moves.length():
		hint="Lối mẫu khác từ bước %d. Z lùi %d bước."%[same+1,moves.length()-same]
	elif entry.has("grid"):
		hint="Gợi ý  ·  "+["Lên  W","Sang phải  D","Xuống  S","Sang trái  A"][int(route[same])]
	else:
		var n:=same-same%2
		hint="Gợi ý  ·  Rót từ bình %d sang bình %d"%[int(route[n])+1,int(route[n+1])+1]
	queue_redraw()

func play(i:int) -> void:
	if moves.length()>=4096:
		hint="Nhấn Z để lùi hoặc R để làm lại."
	elif model.move(i):
		moves+=str(i)
		hint=""
		g.sounds.play("wood",1.08)
		if model.won():
			hide()
			g.mode="play"
			g.story.river.complete(g)
			g.save_game.tick(g,0.)
			return
		g.village.state.strokes=moves
		g.story.autosave=true
	else: hint="Không thể đi bước này. Z để lùi."
	queue_redraw()

func hit(p:Vector2) -> int:
	for i in 4:
		if Rect2(153+i*414,908,382,91).has_point(p): return i+4
	if entry.has("grid"):
		var dir:Vector2i=Vector2i(((p-corner)/cell).floor())-model.player
		return River.Board.DIR.find(dir)
	for i in 3:
		if Rect2(147+i*303,244,282,571).has_point(p): return i
	return -1

func _gui_input(e:InputEvent) -> void:
	if e is InputEventMouse:
		hover=hit(e.position)
		mouse_default_cursor_shape=CURSOR_POINTING_HAND if hover>=0 else CURSOR_ARROW
		if e is InputEventMouseButton and e.pressed:
			if e.button_index==MOUSE_BUTTON_RIGHT: command(KEY_Z)
			elif e.button_index==MOUSE_BUTTON_LEFT:
				if hover>=4: command(CONTROLS[hover-4])
				elif hover>=0: play(hover)
		accept_event()
		queue_redraw()

func draw_grid() -> void:
	for y in entry.grid.size():
		for x in entry.grid[y].length():
			var tile:=Vector2i(x,y)
			var p:=corner+(Vector2(tile)+Vector2.ONE*.5)*cell
			var rect:=Rect2(p-Vector2.ONE*cell*.5,Vector2.ONE*cell).grow(-2.)
			if entry.grid[y][x]=="#":
				draw_rect(rect,Color("173d40"))
				draw_rect(rect.grow(-5),Color("557163"),false,1.4)
				draw_line(rect.position,Vector2(rect.end.x,rect.position.y),BRONZE,2.)
				if (x+y)%3==0: cloud(p.x-cell*.31,p.y-cell*.14,cell*.62)
				continue
			var hot:bool=hover>=0 and hover<4 and tile==model.player+River.Board.DIR[hover]
			draw_rect(rect,Color("27625a") if hot else Color("071c25d2"))
			var goal:bool=tile in model.goals
			if goal:
				draw_circle(p,cell*.38,GOLD,false,3,true)
				draw_circle(p,cell*.3,BRONZE,false,2,true)
				for side in River.Board.DIR: draw_circle(p+Vector2(side)*cell*.37,4.,GOLD)
			if tile in model.stones:
				if goal: draw_circle(p,cell*.31,Color("387d66"))
				jewel(p,cell*.32,JADE if not goal else GOLD)
			if tile==model.player:
				draw_circle(p,cell*.29,Color("a63626"))
				draw_circle(p,cell*.29,PAPER,false,2,true)
				caption("氣",p.x,p.y+10,31,PAPER,.5)

func draw_jars() -> void:
	for i in 3:
		var center:=Vector2(284+i*303,645)
		var h:float=190.+float(entry.cap[i])/entry.cap[0]*160.
		var color:=JADE if i==model.source or i==hover else GOLD
		var outline:=PackedVector2Array()
		for v in [Vector2(-86,0),Vector2(-105,-h*.68),Vector2(-54,-h*.88),Vector2(-54,-h),Vector2(54,-h),Vector2(54,-h*.88),Vector2(105,-h*.68),Vector2(86,0),Vector2(-86,0)]: outline.append(center+v)
		draw_colored_polygon(outline,INK)
		var u:float=h*.65/entry.cap[i]
		var amount:float=model.volume[i]*u
		if amount>0:
			draw_rect(Rect2(center-Vector2(83,amount),Vector2(166,amount)),Color("228f89"))
			draw_line(center-Vector2(83,amount),center+Vector2(83,-amount),JADE,4,true)
		for j in entry.cap[i]: draw_line(center-Vector2(81,u*j),center-Vector2(59,u*j),PAPER,2)
		draw_polyline(outline,color,4,true)
		cloud(center.x-46,center.y-h*.78,92)
		caption("%d / %d"%[model.volume[i],entry.cap[i]],center.x,590,39,PAPER,.5)
		keycap(str(i+1),center.x,715,54,i==model.source)
		caption("Cần  "+str(entry.target[i]),center.x,798,32,JADE if entry.target[i]==model.volume[i] else GOLD,.5)

func _draw() -> void:
	if not model: return
	draw_rect(Rect2(0,0,1920,1080),Color("031118ef"))
	draw_texture_rect(SILK,Rect2(0,0,1920,1080),false,Color(1,1,1,.76))
	caption(entry.arc,131,112,41,GOLD)
	line_gold(130,145,1652)
	caption("VẠN ĐẠO THIÊN THƯ" if entry.has("grid") else "LINH LỘ",1775,106,26,JADE,1,false)
	if entry.has("grid"): draw_grid()
	else: draw_jars()
	ink(1022,179,816,686,Color("03171deb"))
	caption(entry.title,1426,295,42,GOLD,.5)
	line_gold(1150,331,550)
	draw_multiline_string(hud.serif,Vector2(1150,393),entry.line,HORIZONTAL_ALIGNMENT_LEFT,556,28,5,PAPER)
	var rule:="Dùng WASD, phím mũi tên hoặc bấm ô kề để đưa quân đỏ đi. Đẩy từng viên ngọc lên vòng vàng. Không thể kéo ngọc." if entry.has("grid") else "Bấm bình hoặc phím 1–3. Chọn bình nguồn rồi bình nhận. Rót đến khi nguồn cạn hoặc bình nhận đầy. Chia đúng lượng ghi dưới cả ba bình."
	draw_multiline_string(hud.sans,Vector2(1150,603),rule,HORIZONTAL_ALIGNMENT_LEFT,550,24,6,JADE)
	caption(hint if hint!="" else "Có thể rời đi và tiếp tục sau.",1426,795,25,GOLD,.5,false,4,569)
	line_gold(130,890,1652)
	for i in 4:
		keycap(["Z","R","H","Esc"][i],222+i*414,953,72,hover==i+4)
		caption(["Lùi một bước","Làm lại","Gợi ý","Để sau"][i],277+i*414,963,28)
