extends Control
## Shared palette, type and nine independent atlas / vector resources at 1080p.
const ICONS = preload("medallions.png")
const CLOUD = preload("cloud.svg")
const CREST = preload("crest.svg")
const MARKS = preload("sigils.svg")
const KEYCAP = preload("keycap.svg")
const STROKE = preload("stroke.svg")
const METER = preload("meter.svg")
const SCROLL = preload("scroll.svg")
const PAPER = Color("fff4de")
const GOLD = Color("ffe0a1")
const BRONZE = Color("b38043")
const JADE = Color("87f5d4")
const INK = Color("062229")
const SHADOW = Color("020d14db")
var g
var hud

func bind(host: Control) -> void:
	hud = host
	g = host.game
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func caption(msg: String, x: float, y: float, fs := 26, color := PAPER, anchor := 0.0, serif := true, outline := 5, limit := -1) -> void:
	var font: Font = hud.serif if serif else hud.sans
	var width := font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	while limit > 0 and width > limit and fs > 20:
		fs -= 1
		width = font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var at := Vector2(roundf(x-anchor*width),roundf(y))
	if outline > 0: draw_string_outline(font,at,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,outline,SHADOW)
	draw_string(font,at,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,color)

func ink(x: float,y: float,w: float,h: float,tint := Color("041923ef")) -> void:
	draw_texture_rect(STROKE,Rect2(x,y,w,h),false,tint)

func cloud(x: float,y: float,w: float,mirror := false) -> void:
	draw_texture_rect(CLOUD,Rect2(x,y,-w if mirror else w,w*.45),false)

func jewel(p: Vector2,r: float,col := JADE) -> void:
	var shape := PackedVector2Array([Vector2.UP,Vector2.RIGHT*.78,Vector2.DOWN,Vector2.LEFT*.78])
	draw_colored_polygon(Transform2D(0,Vector2(r,r),0,p)*shape,GOLD)
	draw_colored_polygon(Transform2D(0,Vector2(r*.79,r*.79),0,p)*shape,INK)
	draw_polygon(Transform2D(0,Vector2(r*.57,r*.57),0,p)*shape,[PAPER,col.darkened(.58),col,col.darkened(.18)])

func line_gold(x: float,y: float,w: float) -> void:
	draw_line(Vector2(x,y+2),Vector2(x+w,y+2),SHADOW,3,true)
	draw_line(Vector2(x,y),Vector2(x+w,y),BRONZE,2.4,true)
	draw_line(Vector2(x,y-.6),Vector2(x+w,y-.6),GOLD,1.2,true)

func medal(index: int, c: Vector2, r: float, hot := false) -> void:
	var cell := ICONS.get_width()/4.0
	var xy := Vector2(index%4,floori(index/4.))*cell
	draw_circle(c+Vector2(0,3),r+5,SHADOW,true,-1,true)
	draw_circle(c,r+3,JADE if hot else BRONZE,true,-1,true)
	draw_circle(c,r+1.4,INK,true,-1,true)
	draw_texture_rect_region(ICONS, Rect2(c-Vector2.ONE*r,Vector2.ONE*r*2),Rect2(xy,Vector2.ONE*cell))
	draw_arc(c,r-.5,0,TAU,96,GOLD,1.6,true)
	draw_arc(c,r+3,3.3,5.57,44,PAPER,1.3,true)

func keycap(key: String,x: float,y: float,w := 46., on := false) -> void:
	draw_texture_rect(KEYCAP,Rect2(x-w*.5,y-20,w,40),false,JADE if on else Color.WHITE)
	caption(key,x,y+7,23,INK,.5,false,0)

func gauge(x: float,y: float,w: float,h: float,portion: float,col: Color) -> void:
	var box := Rect2(x,y,w,h)
	draw_texture_rect(METER,box.grow(4),false,SHADOW)
	draw_texture_rect(METER,box.grow(2),false,GOLD)
	draw_texture_rect(METER,box,false,Color("101e24"))
	var fill := box.grow(-2)
	fill.size.x *= clampf(portion,0.,1.)
	if fill.size.x > 0:
		draw_texture_rect(METER,fill,false,col)
		draw_line(fill.position+Vector2(6,2),fill.position+Vector2(maxf(6,fill.size.x-2),2),Color(1,1,.86,.52),1.6,true)

func command(code: Key) -> void:
	# Mouse and hotkeys use the very same command path and gameplay gates.
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	g._unhandled_input(event)
