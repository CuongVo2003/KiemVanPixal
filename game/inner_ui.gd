extends RefCounted
const GOLD=Color("ffdc95")
const LIGHT=Color("fff5e1")
const JADE=Color("88f5d2")
const DIM=Color("aac3bf")
const DARK=Color("10272b")
const PEACH=Color("ffa789")
const NODES=[Vector2(0,118),Vector2(-91,34),Vector2(91,34),Vector2(-112,-67),Vector2(112,-67),Vector2(0,-153)]

func path_line(ui,a: Vector2,b: Vector2,on: bool) -> void:
	ui.draw_line(a,b,Color(JADE,.8) if on else Color(GOLD,.22),2.,true)

func mandala(ui,g,c: Vector2) -> void:
	var p=g.pathway
	var t: float=g.t
	for radius in [202.,210.,237.]:
		ui.draw_arc(c,radius,0.,TAU,112,Color(GOLD,.23 if radius!=210. else .55),1.5,true)
	for i in 48:
		var v:=Vector2.UP.rotated(i*TAU/48.+t*.034)
		ui.draw_line(c+v*214.,c+v*(231. if i%4==0 else 221.),Color(GOLD,.65),1.5,true)
		if i%4==0: ui.diamond(c+v*237.,4,JADE)
	for i in 22:
		var v:=Vector2.UP.rotated(i*2.4+t*.18)
		ui.diamond(c+v*(128.+45.*sin(i+t*.65)),2.+sin(i+t),Color(JADE,.46))
	if p.tab==1:
		for i in range(1,6):
			path_line(ui,c+NODES[p.PARENT[i]],c+NODES[i],p.opened[i])
		path_line(ui,c+NODES[4],c+NODES[5],p.opened[5])
		for i in 6:
			var pos: Vector2=c+NODES[i]
			var ink: Color=JADE if p.opened[i] else GOLD
			if p.row==i: ui.draw_arc(pos,21.+2.*sin(t*4),0.,TAU,36,LIGHT,2.,true)
			ui.diamond(pos,14,ink)
			ui.diamond(pos,11,DARK)
			if p.opened[i]: ui.diamond(pos,8,ink)
			ui.text_at(p.NODES[i],pos+Vector2(0,39),20,LIGHT,.5)
	else:
		var image=g.textures[45 if p.tab==2 else 44]
		var size: Vector2=image.get_size()*3.25
		ui.draw_texture_rect(image,Rect2(c-size*.5+Vector2(0,7),size),false)
		for i in 3:
			var pos:=c+Vector2.DOWN.rotated(i*TAU/3.)*210.
			ui.diamond(pos,13,GOLD)
			ui.diamond(pos,10,DARK)
			if i<=p.realm: ui.diamond(pos,7,JADE)

func entry(ui,y: float,caption: String,detail: String,selected: bool,ink: Color) -> void:
	if selected:
		ui.draw_rect(Rect2(862,y-32,697,47),Color(ink,.12))
		ui.draw_rect(Rect2(862,y-32,4,47),ink)
	ui.diamond(Vector2(892,y-9),7,ink)
	ui.text_at(caption,Vector2(919,y),26,LIGHT if selected else DIM,0,true)
	ui.text_at(detail,Vector2(1535,y-1),21,ink,1)

func panel(ui,g) -> void:
	var p=g.pathway
	var i: int=p.row
	ui.draw_rect(Rect2(0,0,1920,1080),Color(.01,.032,.052,.72))
	ui.panel(209,78,1502,924,.98)
	ui.text_at("Tu luyện",Vector2(295,170),51,GOLD,0,true)
	ui.text_at("Chân khí   %d       •       Linh thảo   %d       •       Linh lộ   %d"%[p.essence,p.herbs,p.dew],Vector2(1609,158),24,JADE,1)
	ui.draw_line(Vector2(290,198),Vector2(1610,198),Color(GOLD,.39),1.)
	for j in 4:
		var x:=460.+331.*j
		if p.tab==j:
			ui.draw_rect(Rect2(x-152,212,304,59),Color(GOLD,.09))
			ui.draw_line(Vector2(x-152,271),Vector2(x+152,271),GOLD,2.)
			ui.diamond(Vector2(x-116,242),6,GOLD)
		ui.text_at(p.TABS[j],Vector2(x,252),30,GOLD if p.tab==j else DIM,.5,true)
	ui.draw_line(Vector2(808,310),Vector2(808,868),Color(GOLD,.29),1.)
	mandala(ui,g,Vector2(548,553))
	ui.text_at(p.REALMS[p.realm],Vector2(548,853),39,GOLD,.5,true)
	var action:=""
	var info:=""
	var sub:=""
	match p.tab:
		0:
			var next_name: String=p.REALMS[mini(2,p.realm+1)]
			ui.text_at("Đột phá   ·   "+next_name if p.realm<2 else "Trúc Cơ đã thành",Vector2(874,363),42,LIGHT,0,true)
			ui.text_at("Tu vi",Vector2(874,428),24,JADE)
			ui.text_at("%d / %d"%[p.progress,p.cap()] if p.realm<2 else "Viên mãn",Vector2(1548,428),24,JADE,1)
			ui.bar(Vector2(878,453),665,16,float(p.progress)/maxi(1,p.cap()) if p.realm<2 else 1.,JADE)
			ui.text_at("Huyệt đã mở    %d / 6"%p.total(),Vector2(874,524),25,LIGHT)
			if p.realm<2: ui.text_at("Cần %d huyệt"%p.REQUIRED[p.realm],Vector2(1548,524),22,JADE,1)
			ui.text_at("Tâm pháp    "+p.METHODS[p.method],Vector2(874,570),25,LIGHT)
			ui.text_at("Sát thương cảnh giới    +%d%%"%(p.realm*5),Vector2(874,616),25,LIGHT)
			info="Mỗi nhịp thổ nạp cho 1 chân khí. Tu luyện ở linh địa giúp tích tu vi nhanh hơn." if g.campaign else "Mỗi nhịp thổ nạp cho 1 chân khí. Tu luyện ở Thủy Đình hoặc bến suối giúp tích tu vi nhanh hơn."
			if p.realm==1: info="Cần hoàn thành Phàm tâm vấn đạo. Khi đột phá thành công, Quyển I khép lại và game sẽ tự lưu."
			sub=p.requirement(g)
			action="Enter    Đột phá"
			if g.campaign and g.story.flags.relic and p.realm==0 and g.story.gate_reason(g)!="": action="N    Thổ nạp      ·      V    Trở lại hành trình"
			elif g.story.gate_reason(g)!="": action="V    Đóng sổ để tiếp tục hành trình"
			elif p.realm>=2: action="Đã hoàn thành Quyển I"
			elif not p.full(): action="N    Thổ nạp   •   +%d tu vi / nhịp"%p.yield_qi(g,false)
			elif p.total()<p.REQUIRED[p.realm]: action="D    Sang trang Kinh mạch"
			elif sub!="": action="A    Sang Đan phòng"
		1:
			for j in 6:
				entry(ui,348.+53.*j,p.NODES[j],"Đã thông" if p.opened[j] else "1 chân khí",i==j,JADE if p.opened[j] else GOLD)
			info=p.BENEFITS[i]
			sub=p.node_lock(i)
			action="Enter    Khai huyệt" if sub=="" else "W / S    Chọn huyệt đạo"
		2:
			ui.text_at("Vận hành tâm pháp",Vector2(873,364),39,GOLD,0,true)
			for j in 2:
				entry(ui,443.+74.*j,p.METHODS[j],"Đang dùng" if j==p.method else ("Đã lĩnh hội" if j<=p.realm else p.REALMS[j]),i==j,JADE if j<=p.realm else GOLD)
			info=p.METHOD_TEXT[i]
			sub="Mỗi lần chỉ vận hành một tâm pháp."
			action="Enter    Vận hành"
		3:
			ui.text_at("Luyện đan",Vector2(873,364),39,GOLD,0,true)
			for j in 2:
				entry(ui,434.+60.*j,p.PILLS[j],"Còn %d"%p.stock[j],i==j,GOLD)
			ui.text_at("Cần %d linh thảo   •   %d linh lộ"%[p.LEAVES[i],p.DROPS[i]],Vector2(874,619),24,JADE)
			info=p.PILL_TEXT[i]
			sub="Cứ 2 nhịp thu 1 linh lộ và 4 nhịp thu 1 linh thảo."
			action="Enter    Luyện một viên" if i==2 else "Enter    Luyện một viên        U    Dùng đan"
	ui.draw_multiline_string(ui.sans,Vector2(874,687),info,HORIZONTAL_ALIGNMENT_LEFT,688,24,3,LIGHT)
	ui.text_at(p.hint if p.hint!="" else sub,Vector2(874,788),22,JADE)
	ui.text_at(action,Vector2(874,851),26,GOLD,0,true)
	ui.draw_line(Vector2(286,896),Vector2(1610,896),Color(GOLD,.38),1.)
	ui.text_at("A / D    Chuyển trang        W / S    Chọn mục        N    Ngồi thiền",Vector2(302,953),23,DIM)
	ui.text_at("V / Esc    Trở lại",Vector2(1599,953),23,LIGHT,1)

func overlay(ui,g) -> void:
	var p=g.pathway
	var portion: float=float(p.progress)/maxi(1,p.cap()) if p.realm<2 else 1.
	if not p.sitting:
		ui.panel(91,237,358,89,.8)
		ui.text_at("V   "+p.REALMS[p.realm],Vector2(112,265),21,GOLD,0,true)
		ui.text_at("Đã đầy" if p.full() else ("%d / %d"%[p.progress,p.cap()] if p.realm<2 else "Viên mãn"),Vector2(423,265),19,JADE,1)
		ui.bar(Vector2(113,277),308,7,portion,JADE)
		ui.text_at("H  Đan × %d"%p.stock[0] if p.potion_cd<=0 else "H  %.1f s"%p.potion_cd,Vector2(112,309),18,LIGHT)
		ui.text_at("N   Ngồi thiền" if g.ai in ["idle","dead"] else p.METHODS[p.method],Vector2(423,309),18,DIM,1)
		return
	ui.panel(476,766,968,243,.94)
	var name_text: String=p.spring(g)
	if name_text=="": name_text="Tĩnh tâm"
	var title: String=name_text+"    •    "+p.METHODS[p.method]
	if p.breaking: title="Đột phá   •   "+p.REALMS[p.realm+1]
	ui.text_at(title,Vector2(960,814),31,GOLD,.5,true)
	var lo: float=.72-p.WINDOW*.5
	var x:=576.
	ui.draw_rect(Rect2(x,838,768,12),Color("415456"))
	if not p.breaking: ui.draw_rect(Rect2(x+768.*lo,838,768.*p.WINDOW,12),JADE)
	ui.diamond(Vector2(x+p.phase*768.,844),13,PEACH if p.attempted and not p.aligned else LIGHT)
	var tip: String="E    Hòa nhịp khi dấu thoi vào vùng ngọc"
	if not p.breaking and p.realm>=2: tip="Tĩnh tọa   •   Hồi phục và tích lũy nguyên liệu"
	if p.attempted: tip="Đúng nhịp" if p.aligned else "Lệch nhịp"
	if p.breaking: tip="Ngưng thần   •   Giữ yên đến hết nhịp"
	ui.text_at(tip,Vector2(960,885),22,JADE,.5)
	var line: String="Tu vi  %d / %d"%[p.progress,p.cap()] if p.realm<2 else "Trúc Cơ"
	if p.last_gain>0: line+="   (+%d)"%p.last_gain
	line+="      Chân khí  %d      Linh lộ  %d      Linh thảo  %d"%[p.essence,p.dew,p.herbs]
	if p.boosted>0: line+="     ×2  %d nhịp"%p.boosted
	ui.text_at(line,Vector2(960,933),21,LIGHT,.5)
	ui.text_at("N   Đứng dậy          V   Tu luyện          Space   Né",Vector2(960,978),20,DIM,.5)
