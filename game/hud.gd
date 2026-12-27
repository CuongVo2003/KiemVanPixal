extends Control
const GOLD=Color("ffdb95")
const INK=Color("0b1d24e8")
const PAPER=Color("fff5df")
const TEAL=Color("8afae9")
const CENTER=Vector2(960,540)
var game
var serif=SystemFont.new()
var sans=SystemFont.new()

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	serif.font_names=["Cambria","Times New Roman","Noto Serif"]
	sans.font_names=["Segoe UI","Arial","Noto Sans"]
	sans.font_weight=600
	size=Vector2(1920,1080)
	mouse_filter=MOUSE_FILTER_IGNORE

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

func status():
	var g=game
	var p=Vector2(99,100)
	draw_polygon([Vector2(78,29),Vector2(548,29),Vector2(498,155),Vector2(78,155)],[Color(INK,.72),Color(INK,0.),Color(INK,0.),Color(INK,.72)])
	draw_circle(p,57,INK)
	for j in 3:
		draw_arc(p,52.-j*3.,-2.9+j*.7,2.55+j*.68,80,Color(GOLD,.92-j*.23),2,true)
	diamond(p,43,Color("215557"))
	diamond(p,40,INK)
	# Crop the front-facing portrait directly from the same pixel sprite.
	draw_circle(p,47,Color("295057"))
	draw_texture_rect_region(game.textures[21],Rect2(p-Vector2(43,47),Vector2(86,94)),Rect2(24,0,28,31))
	diamond(p-Vector2(0,54),6,GOLD)
	diamond(p+Vector2(0,54),6,GOLD)
	text_at("Lâm Vân",Vector2(166,63),33,PAPER,0,true,7)
	text_at("%d / 120"%ceil(g.hp),Vector2(480,62),20,PAPER,1,false,6)
	bar(Vector2(163,76),330,20,g.hp/g.MAX_HP,Color("e54841"))
	bar(Vector2(163,103),277,14,g.qi/100.,Color("36bfe8"))
	bar(Vector2(163,124),237,13,g.stamina/100.,Color("72ce83"))
	var label=["Gặp trưởng làng bên cầu","Qua cầu phía đông trừ yêu","Trở về gặp trưởng làng"][g.quest]
	if g.quest==1 and g.hero.x>5.4: label="Hạ Xích Diệm Lang"
	panel(1486,44,389,90,.78)
	diamond(Vector2(1522,86),11,GOLD)
	diamond(Vector2(1522,86),6,INK)
	text_at("Lời thỉnh cầu",Vector2(1549,80),28,GOLD,0,true)
	text_at(label,Vector2(1549,112),22)
	if g.ai!="idle" and g.wolf_hp>0:
		text_at("Xích Diệm Lang",Vector2(960,76),36,PAPER,.5,true,7)
		bar(Vector2(715,93),490,16,g.wolf_hp/g.WOLF_HP,Color("ec4c30"))
		for s in [-1,1]: diamond(Vector2(960+s*255,101),7,GOLD)
	else:
		var area="TRÚC KHÊ" if g.hero.x<.28 else ("CẦU VỌNG NGUYỆT" if g.hero.x<5.8 else "RỪNG THANH TRÚC")
		text_at(area,Vector2(960,74),31,PAPER,.5,true,6)
		ornament(Vector2(960,95),109)
	for i in 2:
		# Anchor to the top of the billboard rather than vertical world height.
		var top=g.point(g.villagers[i])+g.cam.basis.y*1.75
		var p0=g.cam.unproject_position(top)
		if p0.x<48 or p0.x>1872 or p0.y<176: continue
		if g.nearest()==i:
			panel(p0.x-101,p0.y-36,202,44)
			text_at("E   Trò chuyện",p0-Vector2(0,6),22,GOLD,.5)
		elif i==0 and g.quest!=1:
			p0.y-=sin(g.t*3)*4
			diamond(p0,22,GOLD)
			diamond(p0,19,INK)
			text_at("!",p0+Vector2(0,9),26,GOLD,.5)
		else: text_at(["Trưởng làng","A Liên"][i],p0,20,PAPER,.5,false,6)
	if g.notice_time>0: text_at(g.notice,Vector2(960,899),28,GOLD,.5,true,6)
	if g.cam.hint_time>0:
		var label_cam=g.cam.TITLES[g.cam.selected]
		panel(820,144,280,48,.78)
		text_at("%d    •    %s"%[g.cam.selected+1,label_cam],Vector2(960,176),24,GOLD,.5)
	if g.combo>0:
		for i in 3:
			var mark=Vector2(176+i*28,162)
			diamond(mark,9,INK)
			diamond(mark,6,GOLD if g.combo>i else Color("506265"))
	if g.counter_window>0.:
		panel(814,830,292,54,.89)
		text_at("K    Phản kích",Vector2(960,865),27,TEAL,.5)
		draw_line(Vector2(826,883),Vector2(826+266*g.counter_window/1.14,883),TEAL,3.)
	var info=[["WASD","Di chuyển"],["J","Đánh nhẹ"],["K","Đánh nặng"],["Space","Né"],["Q","Vân Trảm"],["1 2 3 4","Góc nhìn"],["Esc","Tạm dừng"]]
	var x=305.
	panel(x-30,975,1370,62,.82)
	for i in info.size():
		var key=info[i][0]
		var w=36 if key.length()==1 else (103 if i==5 else (83 if i!=6 else 53))
		var c=GOLD
		var label0=info[i][1]
		if i==4:
			c=TEAL
			if g.cooldown>0: label0="%.1f s"%g.cooldown
			elif g.qi<40: c=Color("f1a584")
		draw_rect(Rect2(x,989,w,34),Color(c,.14))
		draw_rect(Rect2(x,989,w,34),Color(c,.83),false,1.4)
		text_at(key,Vector2(x+w*.5,1013),19,c,.5)
		text_at(label0,Vector2(x+w+12,1014),21,PAPER)
		x+=[238,181,195,156,176,219,175][i]

func project(p,h=0.):
	return game.cam.unproject_position(game.point(p)+Vector3.UP*h)

func draw_effects():
	var g=game
	if g.ai=="windup":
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
			"number","wound","evade":
				var c=Color("ff735f") if e.kind=="wound" else (TEAL if e.kind=="evade" else GOLD)
				text_at("Né hoàn hảo" if e.kind=="evade" else str(e.value),pos-Vector2(0,132+92*f),42,Color(c,1.-f*f),.5,true,7)

func modal():
	var g=game
	if g.mode=="talk":
		panel(354,795,1212,210,.96)
		text_at(["Trưởng làng","A Liên"][g.npc],Vector2(420,850),36,GOLD,0,true)
		draw_multiline_string(sans,Vector2(420,898),g.lines[g.page],HORIZONTAL_ALIGNMENT_LEFT,1086,26,3,PAPER)
		text_at("E    Tiếp tục",Vector2(1493,977),21,TEAL,1)
		return
	draw_rect(Rect2(0,0,1920,1080),Color(.015,.065,.09,.66))
	panel(541,257,838,558,.92)
	var title={"pause":"Kiếm Vân","defeat":"Kiếm tâm chưa tĩnh","victory":"Bình yên về Trúc Khê"}[g.mode]
	text_at(title,Vector2(960,381),60,GOLD,.5,true)
	ornament(Vector2(960,418),212)
	var rows=[]
	if g.mode=="pause":
		rows=["WASD    Di chuyển       •       E    Trò chuyện","J × 3    Liên kích       •       K sau khi né đúng lúc    Phản kích","J / Chuột trái    Đánh nhẹ       •       K / Chuột phải    Đánh nặng","Space    Né tránh       •       Q    Vân Trảm  (40 linh lực)","M    Âm thanh "+("tắt" if AudioServer.is_bus_mute(0) else "bật")+"       •       R    Rung hình "+("bật" if g.shake_enabled else "tắt"),"1 – 4 hoặc lăn chuột    Đổi góc nhìn       •       F    Chớp sáng "+("bật" if g.feedback else "tắt"),"F11    Toàn màn hình       •       X    Thoát","Esc    Trở lại"]
	elif g.mode=="victory":
		rows=["Đã hoàn thành bản chơi thử","Thời gian giao đấu    %.1f giây"%g.battle_time,"Né hoàn hảo    %d       •       Thử lại    %d"%[g.dodges,g.retries],"","Enter    Chơi lại       •       Esc    Thoát"]
	else:
		rows=["Xích Diệm Lang đã đánh bại bạn.","Đợi nó hạ thấp đầu rồi né sang bên khi nó vồ.","Sau cú vồ, áp sát và dùng đòn nặng.","","Enter    Thử lại từ đầu cầu"]
	for i in rows.size():
		text_at(rows[i],Vector2(960,468+i*43),24,TEAL if i==rows.size()-1 else PAPER,.5)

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
	text_at("Esc    Thoát",Vector2(960,915),22,PAPER,.5)
	text_at("BẢN CHƠI THỬ     /     0.4",Vector2(1870,1002),17,Color(PAPER,.79),1)

func _draw():
	if game.mode=="title":
		title_screen()
		return
	var g=game
	draw_effects()
	if g.mode=="play": status()
	else: modal()
	if g.opening>0: draw_rect(Rect2(0,0,1920,1080),Color(.99,.93,.78,pow(g.opening/.72,2)))