extends RefCounted
## Shares the village HUD's typefaces, ornaments and fixed 1920 x 1080 canvas.
const GOLD=Color("ffdb95")
const PALE=Color("fff6e6")
const JADE=Color("8afae9")
const MUTED=Color("a1bcb5")
const ALERT=Color("ff9167")

func book(ui,g):
	var a=g.arts
	var id: int=a.cursor
	var tint: Color=a.TONES[id]
	ui.draw_rect(Rect2(0,0,1920,1080),Color(.01,.046,.06,.69))
	ui.panel(248,112,1424,844,.97)
	ui.text_at("Tàng Kinh Các",Vector2(322,207),55,GOLD,0,true,6)
	ui.text_at("Ngộ tính    %d"%a.points,Vector2(1586,201),32,JADE,1,true)
	ui.draw_line(Vector2(324,241),Vector2(1592,241),Color(GOLD,.48),1.6)
	ui.draw_line(Vector2(914,278),Vector2(914,817),Color(GOLD,.32),1.4)
	for i in a.NAMES.size():
		var row:=Vector2(322,280+76*i)
		var ink: Color=a.TONES[i] if a.ranks[i]>0 else MUTED
		if i==id:
			ui.draw_rect(Rect2(row,Vector2(552,64)),Color(ink,.135))
			ui.draw_rect(Rect2(row,Vector2(4,64)),ink)
		ui.diamond(row+Vector2(34,32),12,ink)
		ui.diamond(row+Vector2(34,32),8,Color("0e242b"))
		if a.ranks[i]>0: ui.diamond(row+Vector2(34,32),5,ink)
		ui.text_at(a.NAMES[i],row+Vector2(65,42),30,PALE if a.ranks[i]>0 else MUTED,0,true)
		var slot: int=a.slots.find(i)
		if slot>=0: ui.text_at(a.LABELS[slot],row+Vector2(394,40),22,GOLD,.5)
		for j in 3: ui.diamond(row+Vector2(456+27*j,32),8,ink if a.ranks[i]>j else Color("374849"))
	ui.text_at(a.GROUPS[id].to_upper(),Vector2(987,319),21,tint)
	ui.text_at(a.NAMES[id],Vector2(985,386),48,PALE,0,true,5)
	ui.text_at("Tầng %d / 3"%a.ranks[id] if a.ranks[id]>0 else "Chưa học",Vector2(1580,381),24,GOLD,1)
	ui.draw_line(Vector2(986,414),Vector2(1588,414),Color(tint,.46),1.)
	ui.text_at("%d linh lực      •      Hồi %.1f giây"%[int(a.COST[id]),a.COOLDOWN[id]],Vector2(986,464),25,JADE)
	ui.draw_multiline_string(ui.sans,Vector2(986,523),a.NOTES[id],HORIZONTAL_ALIGNMENT_LEFT,583,25,5,PALE)
	var damage: int=a.amount(id) if a.ranks[id]>0 else a.POWER[id]
	var desc="Sát thương     "+str(damage)+("  ×  3" if id==0 else "")
	ui.text_at(desc,Vector2(986,681),26,tint)
	var unlock="Đã đạt tầng cao nhất"
	if a.ranks[id]==0: unlock="Enter     Học công pháp     •     1 ngộ tính"
	elif a.ranks[id]<3: unlock="Enter     Luyện tầng tiếp     •     1 ngộ tính"
	ui.text_at(unlock,Vector2(986,740),24,GOLD)
	ui.text_at(a.hint if a.hint!="" else "R  /  T  /  Y     Trang bị vào ô tương ứng",Vector2(986,794),23,JADE)
	ui.draw_line(Vector2(324,844),Vector2(1592,844),Color(GOLD,.36),1.4)
	ui.text_at("W  /  S     Chọn công pháp",Vector2(326,903),23,MUTED)
	ui.text_at("Mỗi tầng tăng 20% sát thương gốc",Vector2(960,903),23,MUTED,.5)
	ui.text_at("B  /  Esc     Trở lại",Vector2(1580,903),23,PALE,1)

func strip(ui,g):
	var a=g.arts
	var fighting: bool=g.trial.active or g.ai not in ["idle","dead","return"]
	var info=[["J","Liên quyền" if a.unarmed else "Liên kiếm"],["K","Trọng kiếm"],["F","Đỡ"],["Shift","Khinh công"],["Space","Né"],["Tab","Bỏ khóa" if g.combat.locked else "Khóa địch"],["C","Đổi thế"],["B","Công pháp"]]
	if not fighting:
		info[2]=["E","Tương tác"]
		info[5]=["1–4","Góc nhìn"]
		info[6]=["C","Đổi thế"]
	ui.panel(161,986,1598,60,.86)
	var x:=189.
	for i in info.size():
		var key: String=info[i][0]
		var w:=42. if key.length()==1 else 82.
		var ink=JADE if (i==2 and a.guarding) else GOLD
		ui.draw_rect(Rect2(x,999,w,33),Color(ink,.12))
		ui.draw_rect(Rect2(x,999,w,33),Color(ink,.74),false,1.4)
		ui.text_at(key,Vector2(x+w*.5,1023),19,ink,.5)
		var label: String=info[i][1]
		if i==3 and a.dash_cd>0.: label="%.1f s"%a.dash_cd
		ui.text_at(label,Vector2(x+w+11,1024),20,PALE)
		x+=[187,201,179,224,169,214,164,190][i]
	ui.panel(508,914,904,58,.91)
	for i in 4:
		var id: int=-1 if i==0 else a.slots[i-1]
		var key: String="Q" if i==0 else a.LABELS[i-1]
		var label: String="Vân Trảm" if i==0 else a.NAMES[id]
		var remaining: float=g.cooldown if i==0 else a.cd[id]
		var cost: float=40. if i==0 else a.COST[id]
		var cooldown: float=3.8 if i==0 else a.COOLDOWN[id]
		var tint: Color=JADE if i==0 else a.TONES[id]
		var at:=Vector2(539+i*216,943)
		ui.diamond(at+Vector2(13,0),21,tint)
		ui.diamond(at+Vector2(13,0),18,Color("122933"))
		ui.text_at(key,at+Vector2(13,7),19,PALE,.5)
		if remaining>0.: label="%.1f s"%remaining
		ui.text_at(label,at+Vector2(44,7),20,tint if g.qi>=cost else ALERT)
		ui.draw_line(at+Vector2(42,20),at+Vector2(42+139*(1.-remaining/cooldown),20),tint,2.)
	var status: Array[String]=[]
	if a.guarding: status.append("Đỡ đòn")
	if a.broken>0.: status.append("Vỡ thế thủ")
	if a.ward>0.: status.append("Giáp %d"%ceili(a.ward))
	if a.avatar>0.: status.append("Pháp tướng %.1f"%a.avatar)
	if not status.is_empty(): ui.text_at("   •   ".join(status),Vector2(163,212),23,JADE)
	if g.trial.available(g):
		ui.panel(663,737,594,58,.9)
		ui.text_at("G     Tái đấu Huyền Lân" if g.trial.cleared else "G     Thử thách Huyền Lân",Vector2(960,775),28,GOLD,.5,true)
	if g.wolf_hp<=0: return
	for echo in g.trial.echoes:
		if echo.hp<=0: continue
		ui.bar(ui.project(echo.pos,1.43)-Vector2(44,0),88,7,echo.hp/65.,Color("69dfc3"))
	if not fighting: return
	var state_text:=""
	if g.ai=="sigil": state_text="Không thể đỡ   •   Né khỏi ấn đỏ"
	elif a.slow>0.: state_text="Hàn khí"
	elif a.exposed>0.: state_text="Phá giáp"
	elif a.burn>0: state_text="Thiêu đốt"
	ui.bar(Vector2(765,118),390,6,clampf(a.poise/(130. if g.trial.active else 100.),0.,1.),GOLD)
	if state_text!="" and g.cam.hint_time<=0.: ui.text_at(state_text,Vector2(960,157),21,ALERT if g.ai=="sigil" else GOLD,.5)
