extends RefCounted
const GOLD=Color("ffdc95")
const JADE=Color("8aebd4")
const LIGHT=Color("fff7e7")
const MUTED=Color("b5c7c4")
const FACES=preload("res://art/portraits90.png")

func talk(ui,g) -> void:
	var s=g.story
	ui.draw_rect(Rect2(0,0,1920,1080),Color(.02,.04,.06,.23))
	ui.panel(183,577,1554,442,.97)
	var speaker: String=["Trưởng làng","A Liên","Lão hái thuốc","Trưởng lão Thanh Vân","Lâm Vân"][g.npc]
	if g.campaign: speaker=s.names[s.speaker]
	if g.npc==2 and s.flags.farewell: speaker="Lâm Vân"
	if g.npc<2:
		var side:=FACES.get_size()*.5
		var cell:=Vector2(1 if s.happy else 0,g.npc)
		var region:=Rect2(cell*side+Vector2(8,4),side-Vector2(16,21))
		ui.draw_texture_rect_region(FACES,Rect2(222,620,364,361),region)
	else:
		var c:=Vector2(408,799)
		ui.draw_circle(c,151,Color("142e32"))
		for r in [146.,153.]: ui.draw_arc(c,r,0,TAU,80,Color(GOLD,.65),1.5,true)
		for j in 12: ui.diamond(c+Vector2.UP.rotated(j*TAU/12.)*150.,5,GOLD)
		if g.npc==3:
			ui.text_at("Thanh Vân",c+Vector2(0,-8),43,JADE,.5,true)
			ui.text_at("TIÊN TÔNG",c+Vector2(0,40),23,GOLD,.5)
		else:
			var tex=g.textures[21 if speaker=="Lâm Vân" else 1]
			var size: Vector2=tex.get_size()*2.54
			ui.draw_texture_rect(tex,Rect2(c-size*.5,size),false,Color.WHITE if speaker=="Lâm Vân" else Color(.56,.83,.78))
	if s.history_index>=0:
		ui.text_at("Hồi ức   •   %d / %d"%[s.history_index+1,s.logbook.size()],Vector2(625,650),34,GOLD,0,true)
		ui.draw_multiline_string(ui.sans,Vector2(626,728),s.logbook[s.history_index],HORIZONTAL_ALIGNMENT_LEFT,1008,26,5,LIGHT)
		ui.text_at("W / S   Xem lại       P   Trở về",Vector2(625,940),24,JADE)
		return
	ui.text_at(speaker,Vector2(625,648),37,GOLD,0,true)
	ui.text_at("W / S   Chọn     E   Trả lời     P   Lịch sử     Esc   Rời đi",Vector2(1663,644),19,MUTED,1)
	ui.draw_line(Vector2(625,671),Vector2(1663,671),Color(GOLD,.41),1.)
	ui.draw_multiline_string(ui.sans,Vector2(626,715),s.line,HORIZONTAL_ALIGNMENT_LEFT,1036,26,3,LIGHT)
	for i in s.rows.size():
		var y: float=813.+40.*i
		if i==s.choice: ui.draw_rect(Rect2(626,y-29,1038,37),Color(JADE,.12))
		ui.diamond(Vector2(646,y-9),7,JADE if i==s.choice else GOLD)
		ui.text_at(s.rows[i][0],Vector2(675,y),24,JADE if i==s.choice else LIGHT)

func panel(ui,g) -> void:
	var s=g.story
	var p=g.pathway
	var k: int=s.cursor
	ui.draw_rect(Rect2(0,0,1920,1080),Color(.01,.034,.05,.71))
	ui.panel(220,108,1480,863,.98)
	ui.text_at(["Nhật ký","Túi đồ","Hiệu thuốc","Thanh Vân Tiên Tông"][s.tab],Vector2(304,204),55,GOLD,0,true)
	ui.text_at("%d bạc      •      %d cống hiến      •      %d linh thảo"%[s.silver,s.merit,p.herbs],Vector2(1614,195),25,JADE,1)
	ui.draw_line(Vector2(306,242),Vector2(1614,242),Color(GOLD,.48),1.)
	ui.draw_line(Vector2(869,280),Vector2(869,828),Color(GOLD,.28),1.)
	var n: int=[s.journal_size(g),8,6,2][s.tab]
	var heading:=""
	var detail:=""
	var note:=""
	for i in n:
		var y:=331.+57.*i
		var item: String
		var state:=""
		if s.tab==0 and g.campaign and s.court_page(g,i):
			item="Sổ việc ngoại môn"
			state="%d / 3"%s.court_progress()
		elif s.tab==0 and i>=4:
			var job:Dictionary=s.discovered(g)[i-4]
			item=job.title
			state="Đã xong" if s.receipts.has(job.action) else "Việc ẩn"
		elif s.tab==0 and g.campaign and i==0 and s.test(g,"exam_started"):
			item="Thanh Vân Tiên Tông"
			state="Ngoại môn" if s.flags.member else "Khảo hạch"
		elif s.tab==0 and g.campaign and i==3 and s.flags.relic:
			item="Dòng nước trở về"
			state="Đã xong" if s.test(g,"exam_started") else "Hành trình"
		elif s.tab==0:
			item=s.QUESTS.data[s.QUEST_IDS[4+i]].title if g.campaign and i>0 else s.TITLES[i]
			state="Đã xong" if [s.flags.ending,s.flags.delivered,s.flags.relic,s.donations>0][i] else ["Chính","Phụ","Bí cảnh","Lặp lại"][i]
		elif s.tab==1:
			if i<6:
				item=s.ITEMS[i]
				state="Đang dùng" if i in s.gear else ("Sở hữu" if s.owned[i] else "Chưa có")
			else:
				item=p.PILLS[i-6]
				state="× %d"%p.stock[i-6]
		else:
			var j: int=i+(6 if s.tab==3 else 0)
			item=s.GOODS[j]
			state=["12 bạc","16 bạc","5 bạc","48 bạc","42 bạc","+3 bạc","12 điểm","+3 điểm"][j]
		if i==k:
			ui.draw_rect(Rect2(305,y-34,504,48),Color(JADE,.12))
			ui.draw_rect(Rect2(305,y-34,4,48),JADE)
			heading=item
		ui.diamond(Vector2(334,y-10),7,JADE if i==k else GOLD)
		ui.text_at(item,Vector2(360,y),24,LIGHT if k==i else MUTED,0,true)
		ui.text_at(state,Vector2(790,y-1),19,JADE if k==i else MUTED,1)
	if s.tab==0:
		var description: Array=s.quest_info(g,k)
		heading=description[0]
		detail=description[1]
		note=description[2]
	elif s.tab==1:
		detail=s.ATTR[k] if k<6 else p.PILL_TEXT[k-6]
		if k<6 and not s.owned[k]: note=["","Mua ở hiệu thuốc","","Mua ở hiệu thuốc","Giải ấn trong Hang động cổ" if g.campaign else "Giải ấn Kính Đàm","Đổi cống hiến tại Thanh Vân Tiên Tông"][k]
		else: note="Enter   Trang bị" if k<6 else "Enter   Dùng đan"
	else:
		var j: int=k+(6 if s.tab==3 else 0)
		detail=[p.PILL_TEXT[0],p.PILL_TEXT[1],"Nguyên liệu luyện đan và làm thuốc.",s.ATTR[1],s.ATTR[3],"Bán một nhánh linh thảo cho A Liên.",s.ATTR[5],"Gửi hai nhánh linh thảo cho đệ tử trực núi để nhận ba điểm cống hiến."][j]
		note="Enter   Giao dịch một lần"
	var location:String=g.village.current.title.to_upper() if g.campaign else "TRÚC KHÊ"
	ui.text_at(location+"     /     "+("THANH VÂN TIÊN TÔNG" if s.flags.member else "TÁN TU"),Vector2(938,335),20,JADE)
	ui.text_at(heading,Vector2(936,408),36,GOLD,0,true)
	ui.draw_multiline_string(ui.sans,Vector2(938,480),detail,HORIZONTAL_ALIGNMENT_LEFT,637,25,6,LIGHT)
	ui.text_at(note,Vector2(938,708),23,JADE)
	ui.text_at(s.hint,Vector2(938,776),23,GOLD)
	ui.draw_line(Vector2(305,853),Vector2(1614,853),Color(GOLD,.45),1.)
	ui.text_at("W / S   Chọn mục       "+("A / D   Nhật ký và túi đồ" if s.tab<2 else "Enter   Xác nhận"),Vector2(312,918),24,MUTED)
	ui.text_at("Esc   Trở lại",Vector2(1600,918),24,LIGHT,1)

func hint(ui,g) -> void:
	var s=g.story
	var id: int=s.nearby(g)
	if s.inside:
		for i in 3:
			ui.text_at(s.SEALS[i],ui.project(s.SECRET+s.STONES[i],1.53),24,JADE if i<s.sequence else GOLD,.5,true)
		ui.text_at("Trăng soi mặt nước, nước nuôi rừng trúc",Vector2(960,145),24,GOLD,.5,true)
	elif g.hero.distance_to(s.OLD)<7.5 and s.motive<0:
		ui.text_at("Lão hái thuốc" if not s.flags.farewell else "Chiếc giỏ cũ",ui.project(s.OLD,1.96),23,GOLD,.5,true)
	elif g.hero.distance_to(s.TRACE)<6. and s.flags.member and not g.trial.active:
		ui.text_at("Trận văn",ui.project(s.TRACE,1.32),22,GOLD,.5,true)
	elif g.hero.distance_to(s.COURT)<5.:
		ui.text_at("Thanh Vân Tiên Tông",ui.project(s.COURT,1.52),23,GOLD,.5,true)
	if id>=0:
		ui.panel(722,805,476,53,.93)
		ui.text_at("E    "+s.prompt(id),Vector2(960,840),26,JADE,.5)
	if g.save_game.saved_flash>0.:
		ui.text_at("Đã tự lưu",Vector2(1818,198),20,JADE,1)
	if not s.inside and not g.trial.active and g.ai in ["idle","dead"]:
		ui.text_at("L  Nhật ký      I  Túi đồ      F5  Lưu",Vector2(1818,166),20,GOLD,1)
