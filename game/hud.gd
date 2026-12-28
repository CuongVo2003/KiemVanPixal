extends Control
const GOLD=Color("ffdb95")
const INK=Color("0b1d24e8")
const PAPER=Color("fff5df")
const TEAL=Color("8afae9")
const CENTER=Vector2(960,540)
var game
var jade=preload("res://game/ui/celestial_jade/jade_hud.gd").new()
var chapter_ui=preload("res://game/chapter_ui.gd").new()
var inner_ui=preload("res://game/inner_ui.gd").new()
var arts_ui=preload("res://game/arts_ui.gd").new()
var serif=SystemFont.new()
var sans=SystemFont.new()

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	serif.font_names=["Cambria","Times New Roman","Noto Serif"]
	sans.font_names=["Segoe UI","Arial","Noto Sans"]
	sans.font_weight=600
	size=Vector2(1920,1080)
	mouse_filter=MOUSE_FILTER_IGNORE
	add_child(jade)

func text_at(msg,at,fs=23,color=PAPER,align=0,book=false,out=4):
	var font=serif if book else sans
	var width=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var p=(at-Vector2(width*align,0)).round()
	if out>0: draw_string_outline(font,p,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,out,Color(.02,.055,.06,color.a*.72))
	draw_string(font,p,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,color)

func diamond(p,w,c):
	if w<.5: return
	draw_colored_polygon([p+Vector2.UP*w,p+Vector2.RIGHT*w,p+Vector2.DOWN*w,p+Vector2.LEFT*w],c)

func panel(x,y,w,h,a=.9):
	var base=Vector2(x,y)
	var pts=PackedVector2Array()
	for p in [Vector2(12,0),Vector2(w,0),Vector2(w-12,h),Vector2(0,h)]:
		pts.append(base+p)
	draw_colored_polygon(pts,Color(.024,.072,.092,a))
	draw_line(pts[0],pts[1],Color(GOLD,.78),1.6,true)
	draw_line(pts[2],pts[3],Color(GOLD,.63),1.6,true)

func bar(p,w,h,v,c):
	var skew=Vector2(-h*.42,h)
	var end=Vector2(w,0)
	draw_colored_polygon([p,p+end,p+end+skew,p+skew],Color("10131c"))
	if v>.001:
		var s=p+Vector2(2,2)
		var d=skew*float(h-4)/h
		var l=Vector2((w-4)*v,0)
		draw_colored_polygon([s,s+l,s+l+d,s+d],c)
		draw_line(s,s+l,c.lightened(.45),2.)
	draw_polyline([p,p+end,p+end+skew,p+skew,p],Color(GOLD,.87),1.25,true)

func ornament(p,radius):
	for s in [-1,1]:
		draw_line(p+Vector2(13*s,0),p+Vector2(radius*s,0),Color(GOLD,.74),1.4,true)
		diamond(p+Vector2(radius*s,0),3,GOLD)
	diamond(p,8,GOLD)
	diamond(p,5,INK)
	diamond(p,2,GOLD)

func project(p,h=0.):
	return game.cam.unproject_position(p+Vector3.UP*h)

func draw_effects():
	var g=game
	if g.combat.locked:
		var center=project(g.enemy,.8)
		var radius=106.+3.*sin(g.t*4.)
		for side in [-1,1]:
			var a=PI if side<0 else 0.
			draw_arc(center,radius,a-.52,a+.52,18,INK,9.,true)
			draw_arc(center,radius,a-.52,a+.52,18,TEAL,4.,true)
			var p=center+Vector2.RIGHT*side*radius
			diamond(p,10,INK)
			diamond(p,7,GOLD)
		if g.ai not in ["windup","sigil"]: diamond(center+Vector2.UP*86,10,TEAL)
	if g.ai in ["windup","sigil"]:
		var warning=project(g.enemy,1.91)
		diamond(warning,21,Color("ffcc7c"))
		diamond(warning,18,Color("ab2823"))
		text_at("!",warning+Vector2(0,9),26,PAPER,.5)
	for e in g.effects:
		var f=e.age/e.duration
		var pos=project(e.pos,.84)
		var vec=project(e.pos+e.dir,.84)-pos
		
		
		match e.kind:
			"trail":
				for i in 5:
					var p=pos+Vector2(0,21*i)
					draw_line(p-vec*(.6+f),p+vec*.49,Color(TEAL,.64*(1.-f)),2.,true)
			"burst","impact":
				for i in 26:
					var dir=Vector2.RIGHT.rotated(i*2.4)*(100+i%5*21)*(1.6 if e.kind=="burst" else 1.)
					var p=pos+dir*sqrt(f)
					draw_line(p,p+dir*.27*(1.-f),Color(GOLD,1.-f),3.,true)
					diamond(p,5*(1.-f),Color(PAPER,1.-f))
			"parry":
				text_at("Đỡ hoàn hảo",pos-Vector2(0,120+52*f),35,Color(TEAL,1.-f),.5,true,6)
			"number","wound","evade":
				var c=Color("ff735f") if e.kind=="wound" else (TEAL if e.kind=="evade" else GOLD)
				text_at("Né hoàn hảo" if e.kind=="evade" else str(e.value),pos-Vector2(0,132+92*f),42,Color(c,1.-f*f),.5,true,7)

func modal():
	var g=game
	if g.mode=="practice":
		inner_ui.panel(self,g)
		return
	if g.mode=="book":
		arts_ui.book(self,g)
		return
	if g.mode=="talk":
		chapter_ui.talk(self,g)
		return
	if g.mode in ["journal","trade"]:
		chapter_ui.panel(self,g)
		return
	draw_rect(Rect2(0,0,1920,1080),Color(.015,.065,.09,.66))
	panel(500,164,920,797,.92)
	var title={"defeat":"Kiếm tâm chưa tĩnh","victory":"Đại đạo sơ khai"}[g.mode]
	text_at(title,Vector2(960,269),60,GOLD,.5,true)
	ornament(Vector2(960,306),212)
	var rows=[]
	if g.mode=="victory":
		var why: String=["Để che chở những người còn ở lại.","Để hiểu điều gì nằm bên kia sinh tử.","Để sống trọn đời mình."][maxi(0,g.story.motive)]
		var result: String="Đã lưu kết thúc Quyển I" if not g.save_game.failed else "Chưa lưu được   •   Chờ thử lại"
		rows=["QUYỂN I     /     PHÀM TRẦN VẤN ĐẠO","Lâm Vân đã Trúc Cơ.",why,"","","","","","Thiên Thư mở trang đầu. Tinh tú nối thành một tấm bản đồ.","Nơi sâu thẳm giữa các vì sao, một ánh mắt chợt mở.","",result,"Enter    Về màn hình đầu      •      Esc    Thoát"]
		var stars: Array[Vector2]=[Vector2(688,603),Vector2(770,563),Vector2(882,610),Vector2(952,535),Vector2(1021,583),Vector2(1118,547),Vector2(1228,623)]
		for i in stars.size():
			if i>0: draw_line(stars[i-1],stars[i],Color(TEAL,.67),1.6,true)
			diamond(stars[i],8 if i%2 else 5,GOLD)
			diamond(stars[i],3,PAPER)
	else:
		rows=["Huyền Lân đã đánh bại bạn.","Lướt khỏi vòng ấn đỏ hoặc né lúc vòng sáng khép lại.","Dùng đòn diện rộng để hạ ảnh lang.","","Enter    Thử thách lại"] if g.trial.active else [g.encounter_name+" đã đánh bại bạn.","Đợi nó hạ thấp đầu rồi né sang bên khi nó vồ.","Sau cú vồ, áp sát và dùng đòn nặng.","","Enter    Thử lại bên đường mòn" if g.optional_encounter() else "Enter    Thử lại từ đầu cầu"]
	for i in rows.size():
		text_at(rows[i],Vector2(960,357+i*42),24,TEAL if i==rows.size()-1 else PAPER,.5)

func title_screen():
	var t=game.t
	draw_texture_rect(preload("res://art/vista.png"),Rect2(-160+sin(t*.12)*26,-8,2216,1108),false)
	draw_polygon([Vector2(0,0),Vector2(1920,0),Vector2(1920,1080),Vector2(0,1080)],[Color(.95,.99,.94,.09),Color(.95,.99,.94,.09),Color(.02,.17,.21,.75),Color(.02,.17,.21,.75)])
	draw_texture_rect(preload("res://art/idle-2.png"),Rect2(-610,407+sin(t*.7)*5,1300,1130),false,Color("293f44"))
	draw_texture_rect(preload("res://art/idle-3.png"),Rect2(1490,425+sin(t*.8)*7,703,912),false,Color("24414b"))
	draw_rect(Rect2(0,0,1920,48),Color("08171b"))
	draw_rect(Rect2(0,1032,1920,48),Color("08171b"))
	for i in 83:
		var p=Vector2(fposmod(i*527+t*56+cos(t+i)*74,1920),fposmod(i*439+t*49,970)+52)
		var dir=Vector2.RIGHT.rotated(t+i)*(2+i%5)
		draw_line(p-dir,p+dir,Color(1.,.81,.71,.52+sin(i+t)*.26),3.,true)
	text_at("K I Ế M   V Â N",Vector2(960,403),117,Color("f9dca6"),.5,true,0)
	text_at("K I Ế M   V Â N",Vector2(960,400),117,Color("142f34"),.5,true,0)
	ornament(Vector2(960,462),245)
	text_at("T R Ú C   K H Ê",Vector2(960,534),39,PAPER,.5,true,5)
	panel(772,785,376,74,.78+.08*cos(t*2.))
	text_at("Enter     •     Vào làng",Vector2(960,833),32,GOLD,.5,true)
	text_at("F8    Tải tự lưu       •       F9    Tải lưu tay       •       Esc    Thoát",Vector2(960,920),24,PAPER,.5)
	if game.save_game.confirm!="": text_at(game.save_game.confirm,Vector2(960,971),23,GOLD,.5)
	text_at("BẢN CHƠI THỬ     /     "+ProjectSettings.get_setting("application/config/version"),Vector2(1870,1002),17,Color(PAPER,.79),1)

func _draw():
	if game.mode in ["atlas","trial_board"]: return
	if game.campaign and game.mode=="story_cue":
		game.story.draw_cue(self)
		return
	if game.mode=="title":
		title_screen()
		return
	var g=game
	if g.mode=="play":
		draw_effects()
		if g.pathway.sitting:
			inner_ui.overlay(self,g)
			if g.notice_time>0.: text_at(g.notice,Vector2(960,733),26,GOLD,.5,true)
	elif g.mode!="pause": modal()
	if g.opening>0: draw_rect(Rect2(0,0,1920,1080),Color(.99,.93,.78,pow(g.opening/.72,2)))
