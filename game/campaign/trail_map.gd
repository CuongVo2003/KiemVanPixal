extends "res://game/ui/celestial_jade/jade_control.gd"
## Location pins read the scene's exported positions without mounting a second world.
const ATLAS=preload("content/trails.tres")
const SILK=preload("res://game/ui/celestial_jade/silk.png")
const VISTA=preload("res://art/vista.png")
const BOOK=Rect2(1410,758,375,79)
const CLOSE=Rect2(1580,920,280,90)
const SEA=Color("0a3539")
const LAND=Color("abc6a0")
const RED=Color("a03b26")
const CENTER=Vector2(714,550)
var pages:Array=[]
var page:String
var pins:Array=[]
var selected:=0
var pivot:Vector2
var factor:float
var elapsed:=0.
var hover:=-1
var over_tab:=-1
var closing:=false
var book_hover:=false

func open_map() -> void:
	g.mode="atlas"
	g.motor.stop_running()
	g.arts.guarding=false
	g.village.flush_state()
	pages.clear()
	for id in ATLAS.data.areas:
		if g.village.state.visited.has(id): pages.append(id)
	closing=false
	book_hover=false
	over_tab=-1
	mouse_default_cursor_shape=CURSOR_ARROW
	show_area(g.village.current.region_id)
	g.sounds.play("menu")
	show()

func close_map() -> void:
	hide()
	g.mode="play"
	g.sounds.play("menu")

func journal() -> void:
	close_map()
	g.story.open(g,0)

func projected(p:Vector2) -> Vector2:
	return CENTER+(p-pivot)*factor

func pos(v:Vector3) -> Vector2: return projected(Vector2(v.x,v.z))

func chain(data:Array) -> PackedVector2Array:
	var points:=PackedVector2Array()
	for p in data: points.append(projected(Vector2(p[0],p[1])))
	return points

func pin(id:String,label:String,at:Vector2,kind:String,info:String) -> void:
	# Preserve the world anchor while separating pins in crowded locations.
	var mark:=at
	for ring in 3:
		var blocked:=false
		for item in pins:
			if mark.distance_to(item.at)<56.: blocked=true
		if not blocked: break
		mark=at+Vector2.RIGHT.rotated(ring*PI*.5)*(62+ring*6)
	pins.append({"id":id,"label":label,"origin":at,"at":mark,"kind":kind,"info":info})

func show_area(id:String) -> void:
	if not pages.has(id): return
	page=id
	hover=-1
	selected=0
	pins.clear()
	var place:Dictionary=ATLAS.data.areas[id]
	var scene:SceneState=g.village.REGIONS[id].get_state()
	# Exported scenes can omit dictionaries equal to the script defaults.
	var props:Dictionary={"residents":{},"signs":{},"plants":{},"exits":{}}
	for i in scene.get_node_property_count(0):
		props[scene.get_node_property_name(0,i)]=scene.get_node_property_value(0,i)
	var bounds:Rect2=props.walkable[0]
	for rect in props.walkable: bounds=bounds.merge(rect)
	pivot=bounds.get_center()
	factor=minf(1160./bounds.size.x,472./bounds.size.y)
	var area:Dictionary=g.village.state.areas[id]
	for key in props.exits:
		if not g.village.unlocked(key): continue
		var exit:Dictionary=props.exits[key]
		pin(key,exit.text,pos(exit.at),"exit","Nhấn E tại lối đi")
	for key in props.residents:
		if g.village.state.npcs[key].met or id=="outer_court":
			pin(key,g.story.names[key],pos(props.residents[key]),"npc","Người đã gặp" if g.village.state.npcs[key].met else "Chưa trò chuyện")
	for site in place.landmarks:
		if site[3]=="ferry" and g.story.test(g,"exam_started"): continue
		pin(site[3],site[0],projected(Vector2(site[1],site[2])),"site","Địa danh")
	for key in area.inspected:
		if not area.inspected[key] or not ATLAS.data.names.has(key): continue
		if key=="cave" and g.story.flags.report: continue
		if props.signs.has(key):
			var sign:Dictionary=props.signs[key]
			pin(key,ATLAS.data.names[key],pos(sign.at),"find","Đã thu nhặt" if sign.get("collect",false) else "Đã xem xét")
		elif props.plants.has(key):
			var wait:int=ceili(area.plants.get(key,0.)-g.village.state.clock)
			pin(key,ATLAS.data.names[key],pos(props.plants[key]),"find","Có thể hái" if wait<=0 else "Mọc lại sau %d giây"%wait)
	var target:String=g.story.objective(g).get("subject","")
	if page=="outer_court" and target=="garden":
		pin("task.garden","Hái linh thảo",pos(props.plants.jade_leaf),"task","Dược viên phía đông")
	if page=="outer_court" and props.signs.has(target):
		pin("task."+target,g.story.goal(g),pos(props.signs[target].at),"task","Việc ngoại môn")
	var task:Dictionary=g.story.river.current(g)
	if task.get("area")==page and props.signs.has(task.site):
		pin("task."+task.site,task.title,pos(props.signs[task.site].at),"task","Việc đang làm")
	if here():
		for i in pins.size():
			if pins[i].id.trim_prefix("task.")==g.story.objective(g).get("subject"): selected=i
	queue_redraw()

func here() -> bool: return page==g.village.current.region_id

func tab(i:int) -> Rect2:
	var step_width:=205 if pages.size()>5 else (248 if pages.size()>4 else 310)
	return Rect2(94+step_width*i,154,step_width-8,68)

func point_at(mouse:Vector2) -> void:
	hover=-1
	over_tab=-1
	closing=CLOSE.has_point(mouse)
	book_hover=BOOK.has_point(mouse)
	for i in pages.size():
		if tab(i).has_point(mouse): over_tab=i
	var best:=30.
	for i in pins.size():
		var d:=mouse.distance_to(pins[i].at)
		if d<best:
			best=d
			hover=i
	mouse_default_cursor_shape=CURSOR_POINTING_HAND if closing or book_hover or hover>=0 or over_tab>=0 else CURSOR_ARROW

func handle(e:InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_F2,KEY_ESCAPE: close_map()
			KEY_L: journal()
			KEY_A,KEY_LEFT: show_area(pages[wrapi(pages.find(page)-1,0,pages.size())])
			KEY_D,KEY_RIGHT: show_area(pages[(pages.find(page)+1)%pages.size()])
			KEY_W,KEY_UP: selected=wrapi(selected-1,0,pins.size())
			KEY_S,KEY_DOWN,KEY_TAB: selected=(selected+1)%pins.size()
		if e.keycode in [KEY_A,KEY_D,KEY_W,KEY_S,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
			g.consumed_keys[e.keycode]=true
		hover=-1

func _gui_input(e:InputEvent) -> void:
	if e is InputEventMouse:
		point_at(e.position)
		if e is InputEventMouseButton and e.pressed:
			if e.button_index==MOUSE_BUTTON_RIGHT: close_map()
			elif e.button_index==MOUSE_BUTTON_LEFT:
				if closing: close_map()
				elif book_hover: journal()
				elif over_tab>=0: show_area(pages[over_tab])
				elif hover>=0: selected=hover
		accept_event()

func _ready() -> void:
	size=Vector2(1920,1080)
	mouse_filter=MOUSE_FILTER_STOP

func _process(dt:float) -> void:
	if not visible: return
	elapsed+=dt
	queue_redraw()

func path(vertices:PackedVector2Array) -> void:
	if vertices.size()<2: return
	draw_polyline(vertices,Color("79664190"),14,true)
	draw_polyline(vertices,Color("fff0b3"),9,true)

func grove(at:Vector2) -> void:
	for i in 3:
		var p:=at+Vector2((i-1)*16,5*abs(i-1))
		draw_line(p,p+Vector2.UP*42,SEA,3,true)
		for j in 3:
			var v:=p-Vector2(0,12+j*10)
			draw_colored_polygon(PackedVector2Array([v+Vector2(-12,4),v+Vector2(0,-17),v+Vector2(12,4)]),Color("256356").lightened(.065*j))

func ridge(p:Vector2,w:float,h:float) -> void:
	var summit:=p-Vector2(w*.13,h)
	var base:=p-Vector2(w*.67,0)
	var left:=summit.lerp(base,.57)+Vector2(5,0)
	var right:=summit.lerp(p+Vector2(w*.67,0),.38)-Vector2(3,0)
	draw_colored_polygon(PackedVector2Array([base,left,summit,right,p+Vector2(w*.67,0)]),Color("6c957f"))
	draw_colored_polygon(PackedVector2Array([base,left,summit,p-Vector2(w*.09,0)]),Color("346a60"))
	draw_polyline(PackedVector2Array([left.lerp(summit,.53),summit,right.lerp(summit,.26)]),Color("fff3c7"),3,true)

func pagoda(p:Vector2) -> void:
	draw_rect(Rect2(p-Vector2(28,28),Vector2(56,33)),Color("b45936"))
	for i in [-1,1]:
		draw_rect(Rect2(p+Vector2(18*i-5,-21),Vector2(10,19)),GOLD)
		draw_line(p+Vector2(31*i,-27),p+Vector2(31*i,4),INK,5,true)
	for level in 2:
		var edge:=43-level*12
		var apex:=p-Vector2(0,46+level*17)
		var roof:=PackedVector2Array([apex+Vector2(-edge,11),apex+Vector2(-edge*.58,9),apex,apex+Vector2(edge*.58,9),apex+Vector2(edge,11),apex+Vector2(edge*.77,19),apex+Vector2(-edge*.77,19)])
		draw_colored_polygon(roof,SEA)
		draw_polyline(roof,GOLD,2,true)

func terrain() -> void:
	match page:
		"outer_grove":
			for i in 3: ridge(projected(Vector2(4+i*2,-8)),73,45+18*(i%2))
			pagoda(projected(Vector2(-5,-2.5)))
			for i in 6:
				var p:=projected(Vector2(-10.8+i*.73,3.5+.28*sin(i*2.5)))
				draw_circle(p,22,Color("538d83"))
				draw_arc(p,16,.1,PI,9,Color("97d4bf"),2,true)
		"truc_khe":
			for x in [-10.7,-2.3,5.6]: pagoda(projected(Vector2(x,-1.4)))
		"thanh_truc":
			for i in 3: ridge(projected(Vector2(10.4+i*1.6,-1.6)),82,42+15*(i%2))
			for x in [-.65,.65]:
				for y in [-5.,-3.9,2.2,3.3,4.4]:
					var water:=projected(Vector2(x,y))
					draw_arc(water,22,.24,PI-.24,9,Color("95e4d189"),2,true)
		"outer_court":
			for x in [-8,3.8,10.]: pagoda(projected(Vector2(x,-1.6)))
		"ancient_cave":
			for x in [-8,5,10]:
				for i in 3: ridge(projected(Vector2(x+i,-1.92)),64,39+17*(i%2))
			pagoda(projected(Vector2(0,-5.9)))
		"herbalist_home":
			for i in range(-4,5):
				var v:=projected(Vector2(i,-2.1))
				draw_line(v,projected(Vector2(i,2.7)),Color("34493740"),3,true)
			pagoda(projected(Vector2(-2.4,-.8)))

func coastline(data:Array) -> PackedVector2Array:
	var shape:=chain(data)
	if page=="herbalist_home": return shape
	var edge:=PackedVector2Array()
	for i in shape.size():
		var a:=shape[i]
		var b:=shape[(i+1)%shape.size()]
		var slices:=maxi(1,int(a.distance_to(b)/15))
		for j in slices:
			var t:=float(j)/slices
			var normal:=a.direction_to(b).orthogonal()
			edge.append(a.lerp(b,t)+normal*(3.*sin(j*2.24)+6.*sin(j*.7))*sin(PI*t))
	return edge

func cartography(place:Dictionary) -> void:
	var coast:=coastline(place.shore)
	var loop:=coast.duplicate()
	loop.append(coast[0])
	draw_polyline(loop,Color("9cffe426"),38,true)
	draw_polyline(loop,Color("89cdaf"),13,true)
	draw_colored_polygon(coast,LAND)
	var uv:=PackedVector2Array()
	for v in coast: uv.append(v/Vector2(1420,1000))
	draw_colored_polygon(coast,Color(1,1,1,.25),uv,VISTA)
	draw_polyline(loop,Color("f2dc94"),4,true)
	terrain()
	for point in place.woods: grove(projected(Vector2(point[0],point[1])))
	path(chain(place.route))
	path(chain(place.branch))
	if page=="thanh_truc":
		for i in range(-7,8):
			var p:=projected(Vector2(.27*i,0))
			draw_line(p-Vector2(0,34),p+Vector2(0,34),Color("865838"),8,true)
	var active:=hover if hover>=0 else selected
	for item in pins:
		if item.at!=item.origin:
			draw_line(item.at,item.origin,INK,4,true)
			draw_circle(item.origin,5,INK)
			draw_circle(item.origin,3,GOLD)
	for i in pins.size():
		var item:Dictionary=pins[i]
		var p:Vector2=item.at
		var tint:Color={"task":RED,"npc":RED,"find":Color("246854"),"exit":INK,"site":SEA}[item.kind]
		if active==i: draw_circle(p,29.,RED,false,4.,true)
		draw_circle(p,21,INK,true,-1,true)
		draw_circle(p,19,GOLD,true,-1,true)
		draw_circle(p,16,tint,true,-1,true)
		match item.kind:
			"task": caption("!",p.x,p.y+9,27,GOLD,.5)
			"find": draw_polyline(PackedVector2Array([p+Vector2(-9,-1),p+Vector2(-3,6),p+Vector2(9,-7)]),JADE,4,true)
			"npc":
				draw_circle(p+Vector2.UP*5,5,PAPER)
				draw_arc(p+Vector2.DOWN*10,8,PI,TAU,16,PAPER,4,true)
			"exit":
				var dir:=Vector2.DOWN if page=="herbalist_home" or item.id=="to_court" else (Vector2.UP if item.id=="home" else (Vector2.RIGHT if p.x>CENTER.x else Vector2.LEFT))
				draw_line(p-dir*9,p+dir*9,GOLD,3,true)
				for side in [-1,1]: draw_line(p+dir*10,p+dir.rotated(PI*.5)*side*8,GOLD,3,true)
			_: jewel(p,13)
		if item.kind=="site" or item.kind=="exit":
			var y:=p.y+56 if p.y>=CENTER.y-60 else p.y-34
			if page=="outer_grove" and item.id=="pavilion": y=p.y-39
			caption(item.label,clampf(p.x,196,1218),y,25,PAPER,.5,true,8,219)
	if here():
		var player:=pos(g.hero)
		draw_circle(player,24.+4.*sin(elapsed*4),Color("ab422a"),false,2,true)
		draw_circle(player,12,PAPER,true,-1,true)
		draw_circle(player,10,RED,true,-1,true)
		draw_circle(player,4,GOLD)

func _draw() -> void:
	var view:=Rect2(0,0,1920,1080)
	draw_rect(view,INK)
	draw_texture_rect(VISTA,view,false,Color(.49,.73,.69,.59))
	draw_texture_rect(SILK,view,false,Color(1,1,1,.51))
	ink(24,210,1370,693,Color("073239ac"))
	cloud(84,59,125)
	caption("Thanh Vân" if page=="outer_court" else "Đường rừng",232,107,57,GOLD)
	line_gold(584,90,697)
	jewel(Vector2(1291,90),15)
	caption("BẢN ĐỒ HÀNH TRÌNH",1810,100,26,PAPER,1,false)
	for i in pages.size():
		var t:=tab(i)
		var hot:bool=pages[i]==page or i==over_tab
		ink(t.position.x,t.position.y,t.size.x,t.size.y,Color("186055") if hot else SHADOW)
		if pages[i]==g.village.current.region_id: jewel(t.position+Vector2(31,34),12)
		caption(ATLAS.data.areas[pages[i]].label,t.get_center().x+6,t.get_center().y+10,29,GOLD if hot else PAPER,.5,true,4,int(t.size.x)-47)
		if pages[i]==page: line_gold(t.position.x+25,219,t.size.x-50)
	cartography(ATLAS.data.areas[page])
	ink(1315,151,569,758,Color("041b22fa"))
	cloud(1544,192,110)
	caption(ATLAS.data.areas[page].label,1599,298,44,GOLD,.5)
	caption("Bạn đang ở đây" if here() else "Đã ghé qua",1599,347,26,JADE,.5)
	line_gold(1430,389,338)
	var item:Dictionary=pins[hover if hover>=0 else selected]
	jewel(Vector2(1599,443),19)
	caption(item.label,1599,512,34,PAPER,.5,true,5,402)
	caption(item.info,1599,561,25,JADE,.5)
	line_gold(1430,613,338)
	caption("VIỆC ĐANG LÀM",1599,680,22,GOLD,.5,false)
	caption(g.story.goal(g),1599,734,31,PAPER,.5,true,5,391)
	keycap("L",1492,797,48,book_hover)
	caption("Mở nhật ký",1534,806,26,GOLD if book_hover else JADE)
	draw_circle(Vector2(121,877),12,PAPER)
	draw_circle(Vector2(121,877),9,RED)
	caption("Vị trí của bạn",147,886,26)
	caption("✓   Đã khám phá",394,886,25,JADE,0,false)
	caption("↑   Lối đi",702,886,25,GOLD,0,false)
	caption("Bắc ↑",1230,886,25,GOLD,1,false)
	line_gold(100,921,1710)
	caption("A / D    Đổi khu vực             W / S    Chọn địa điểm             Chuột trái    Xem dấu mốc",112,986,26)
	keycap("Esc",1651,977,74,closing)
	caption("Đóng",1709,987,30,JADE if closing else GOLD)
