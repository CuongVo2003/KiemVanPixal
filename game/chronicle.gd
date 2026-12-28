extends RefCounted
## Volume I. Combat retains the original wolf quest states 0..2.
const OLD=Vector3(-9.36,0,-1.87)
const TRACE=Vector3(12.8,0,-2.42)
const GATE=Vector3(1.95,-2.16,1.46)
const COURT=Vector3(-.2,1.8,-9.04)
const SECRET=Vector3(0,0,-65)
const EXIT=SECRET+Vector3(0,0,2.65)
const STONES=[Vector3(-3.45,0,-.64),Vector3(0,0,-2.6),Vector3(3.45,0,-.64)]
const SEALS=["Trăng","Nước","Trúc"]
const TITLES=["Phàm Trần Vấn Đạo","Bát thuốc cuối ngày","Hang đá dưới cầu","Nhiệm vụ ngoại môn"]
const CHAPTERS=["Sơn dã phàm nhân","Thanh Vân Tiên Tông","Trúc Lâm dị biến","Phàm tâm vấn đạo","Đại đạo sơ khai"]
const QUEST_IDS=["vol1.mortal","vol1.exam","vol1.forest","vol1.farewell","vol1.foundation","side.medicine","side.jade","side.contribute"]
const ROUTES=["report_sect","investigate","cooperate","protect_village"]
const MOTIVES=["shelter","understand","live"]
const CONSEQUENCE=["Trưởng lão nhận ra một nét khắc, nhưng ông khép bản dập lại trước khi ta kịp hỏi.","Ta tự chép trận văn. Trong nét mực còn ướt hiện ra dấu chân một người thứ hai.","Người lạ giữ lời, chỉ lối ra cho người hái củi. Ta vẫn chưa biết họ tìm gì.","Người làng đã qua cầu an toàn. Khi ta quay lại, dấu chân bên trận đã bị mưa xóa."]
var logbook: Array[String]=[]
var history_index:=-1
var route:=-1
var motive:=-1
var donations:=0
const ITEMS=["Kiếm Trúc","Kiếm Lưu Vân","Áo vải","Áo Tùng Phong","Ngọc Vọng Nguyệt","Bùa Bình An"]
const ATTR=["Kiếm cũ của Lâm Vân.","Tăng 12% sát thương cận chiến.","Áo đi đường của Lâm Vân.","Giảm 12% sát thương nhận vào.","Tăng 15% sát thương chiêu và phép.","Hồi thêm 6 thể lực mỗi giây."]
const GOODS=["Hồi Nguyên Đan","Tụ Khí Đan","Linh thảo","Kiếm Lưu Vân","Áo Tùng Phong","Đổi linh thảo lấy bạc","Bùa Bình An","Góp 2 linh thảo"]
const PRICE=[12,16,5,48,42,-3,12,0]
var flags={"report":false,"healer":false,"delivered":false,"member":false,"relic":false,"lamp":false,"ending":false,"promise":false,"rescue":false,"trace":false,"visit":false,"remedy":false,"farewell":false}
var silver:=18
var merit:=0
var owned: Array[bool]=[true,false,true,false,false,false]
var gear: Array[int]=[0,2,-1]
var inside:=false
var sequence:=0
var choice:=0
var rows: Array=[]
var line:=""
var happy:=false
var tab:=0
var cursor:=0
var hint:=""
var autosave:=false

func record(g) -> Dictionary:
	var outcomes: Dictionary={}
	var current:=chapter(g)
	for i in 5:
		outcomes[QUEST_IDS[i]]="complete" if i<current or flags.ending else ("active" if i==current else "locked")
	outcomes[QUEST_IDS[5]]="complete" if flags.delivered else ("active" if flags.healer else "available")
	outcomes[QUEST_IDS[6]]="complete" if flags.relic else ("active" if flags.report else "locked")
	outcomes[QUEST_IDS[7]]=donations
	var events: Array=[]
	if flags.promise: events.append({"id":"village.inquire","subject":"healer"})
	if flags.delivered: events.append({"id":"village.medicine","subject":"healer"})
	if route>=0: events.append({"id":"forest."+ROUTES[route],"subject":["elder","protagonist","stranger","village"][route]})
	if motive>=0: events.append({"id":"resolve."+MOTIVES[motive],"subject":"protagonist"})
	return {"quests":outcomes,"events":events}

func chapter(g) -> int:
	if g.pathway.realm==0: return 0
	if not flags.member: return 1
	if route<0: return 2
	if motive<0: return 3
	return 4

func goal(g) -> String:
	if flags.ending: return "Đã Trúc Cơ"
	if inside: return "Tìm lối về bến" if flags.relic else "Giải ba ấn ngọc"
	if g.trial.active: return "Hàng phục Huyền Lân"
	if not flags.rescue: return "Gặp lão hái thuốc"
	if g.quest==0: return "Gặp trưởng làng"
	if g.quest==1: return "Hạ Xích Diệm Lang"
	if not flags.report: return "Báo công với trưởng làng"
	if not flags.relic: return "Tới hang dưới cầu"
	if g.pathway.realm<1: return "Dẫn khí   ·   V"
	if not flags.member: return "Khảo hạch tại Thủy Đình"
	if not flags.trace: return "Tìm trận ở bãi phía đông"
	if not g.trial.cleared: return "Gọi Huyền Lân   ·   G"
	if route<0: return "Trở lại trận văn   ·   E"
	if not flags.visit: return "Thăm lão hái thuốc"
	if not flags.remedy: return "Tìm A Liên sắc thuốc"
	if motive<0: return "Về gặp lão hái thuốc"
	return "Chuẩn bị Trúc Cơ   ·   V"

func gate_reason(g) -> String:
	if not flags.relic: return "Cần dẫn khí từ hang đá. Xem nhật ký L."
	if g.pathway.realm==1 and motive<0: return "Hoàn thành Phàm tâm vấn đạo trước. Nhấn L."
	return ""

func quest_info(g,i: int) -> Array:
	match i:
		0:
			var n:=chapter(g)
			var detail: String=[
				"Lão cứu mạng ở phía tây hiệu thuốc. Gặp trưởng làng, trừ yêu phía đông rồi báo công. Xuống bến phía nam hiệu thuốc, tìm ấn dưới cầu. Sau khi giải ấn, dùng N và V để dẫn khí.",
				"Lên cầu thang cạnh trưởng làng tới Thủy Đình. Khảo hạch bằng cách dẫn khí vào đèn, sau đó nhận nhiệm vụ của Thanh Vân Tiên Tông.",
				"Tìm trận văn bên hàng trúc phía bắc bãi đấu. Nhấn E điều tra, G đối diện linh thú dị biến. Sau khi thắng hãy quay lại trận văn để chọn cách xử lý.",
				"Trở về phía tây hiệu thuốc thăm lão. Hỏi A Liên về thang thuốc. Mang thuốc về rồi tự chọn điều mình muốn tìm trên đường tu.",
				"Tu luyện bằng N. Mở V để xem tu vi và huyệt đạo. Khi đã sẵn sàng, chọn đột phá. Hành trình sẽ kết thúc ngay khi đạt Trúc Cơ."
			][n]
			return [CHAPTERS[n],detail,goal(g)]
		1:
			return ["Đã giao thuốc" if flags.delivered else ("Đưa A Liên 3 linh thảo" if flags.healer else "Hỏi A Liên ở hiệu thuốc"),"A Liên cần ba nhánh linh thảo cho người chèo đò. Đi qua hoa vàng để hái hoặc thổ nạp đủ bốn nhịp. Đang có %d nhánh."%g.pathway.herbs,"Thưởng    20 bạc  •  2 Hồi Nguyên Đan"]
		2:
			return ["Đã tìm được ngọc" if flags.relic else "Tìm ấn dưới cầu","Sau khi báo công, xuống bậc đá phía nam hiệu thuốc rồi rẽ đông. Tới bến, đi về phía bắc. Lời khắc trên đá kể rằng trăng soi mặt nước, nước nuôi rừng trúc.","Cơ duyên dẫn khí    •    Ngọc Vọng Nguyệt"]
		_:
			return ["Ngoại môn" if flags.member else "Chưa nhập môn","Sau khảo hạch, trở lại đèn ở Thủy Đình. Góp hai linh thảo để nhận ba cống hiến hoặc đổi bùa hộ thân. Đã góp %d lần."%donations,"Thanh Vân Tiên Tông"]

func remember(text: String) -> void:
	if not text.is_empty(): logbook.append(text)
	if logbook.size()>36: logbook.pop_front()

func option(label: String,id: String) -> void:
	rows.append([label,id])

func greet(g) -> void:
	choice=0
	rows.clear()
	history_index=-1
	happy=false
	if g.npc==2:
		if not flags.rescue:
			line="Tỉnh rồi à? Lúc ta tìm thấy con bên suối, tay con nắm chặt mảnh vỡ ấy. Uống chút nước đi. Khi đứng vững, qua cây đào hỏi thăm trưởng làng nhé."
			option("Đa tạ lão trượng đã cứu mạng.","rescue")
		elif route<0:
			line="Con cứ mang giỏ đi. Cây thuốc có hoa vàng, đừng nhổ cả rễ. Năm sau ta còn cần hái đấy."
		elif not flags.visit:
			line="Con về rồi. Đặt giỏ xuống cạnh ta đi. Dạo này ngay cả quãng từ giường ra hiên, ta cũng phải nghỉ giữa đường."
			option("Để con đi tìm A Liên.","visit")
		elif not flags.remedy:
			line="A Liên ở ngay hiệu thuốc phía đông. Con cứ đi thong thả."
		elif not flags.farewell:
			line="Thuốc ấm lắm. Con còn nhớ hôm ta nhặt con về không? Hôm ấy ta cũng chỉ mong con qua được một đêm. Giờ thì… để ta ngủ một lát."
			option("Ngồi lại bên lão.","farewell")
		else: reflect()
	elif g.npc==3:
		if not flags.lamp:
			line="Đặt tay lên đèn. Khí đi chậm, nhưng lửa không tắt. Tư chất bình thường. Có người muốn chọn kẻ tiến nhanh, ta lại muốn xem ai đi hết đường."
			option("Xin nhận khảo hạch ngoại môn.","exam")
		elif not flags.member:
			line="Con đã qua khảo hạch. Nếu vào Thanh Vân Tiên Tông, hãy nhận việc đầu tiên. Linh thú ở Trúc Lâm đang đổi tính. Tìm hiểu rồi hãy rút kiếm."
			option("Xin làm đệ tử ngoại môn.","join")
		else:
			line="Có đệ tử muốn phong tỏa rừng trúc. Người khác lo dân làng hết đường hái thuốc. Con đã tận mắt nhìn thấy gì?"
			if route>=0: line=CONSEQUENCE[route]
			option("Góp linh thảo hoặc đổi cống hiến.","sect")
	elif g.npc==4:
		if not flags.trace:
			line="Dưới lớp lá là một trận pháp cổ. Mảnh Thiên Thư nóng lên. Mấy tu sĩ lạ đang lật từng phiến đá. Một tiếng gầm cắt ngang rừng trúc."
			option("Ghi lại trận văn. Chuẩn bị nghênh chiến.","trace")
		elif not g.trial.cleared: line="Huyền Lân đang giằng xích trận. Ra giữa bãi và nhấn G."
		elif route<0:
			line="Linh thú đã bình tĩnh. Một người lạ chìa tay xin bản dập. Ngoài bìa rừng, có tiếng người gọi cứu. Ta chỉ kịp chọn một việc trước."
			for i in 4: option(["Báo về tông môn.","Tự lần theo trận văn.","Cùng người lạ điều tra.","Đưa dân làng ra ngoài."][i],ROUTES[i])
			return
		else: line=CONSEQUENCE[route]
	elif g.npc==0:
		happy=flags.report or g.quest==2
		if not flags.rescue:
			line="Lão hái thuốc vẫn đang đợi ở phía tây hiệu thuốc. Hãy để ông ấy biết con đã tỉnh táo."
		elif g.quest==0:
			line="Mọi chiều, con bé nhà lão vẫn thổi sáo gọi đò. Đêm qua, Xích Diệm Lang chặn mất lối qua cầu. Thiếu hiệp có thể đưa bà con sang bờ đông chăng?"
			option("Ta sẽ trừ yêu. Xin chỉ đường.","accept")
			option("Còn ai mắc kẹt bên ấy?","ask")
		elif g.quest==1:
			line="Cứ theo cầu đỏ sang rừng trúc. Khi nó hạ đầu, tránh sang bên rồi hãy phản kích."
		elif not flags.report:
			line="Nghe kìa, con bé lại thổi sáo rồi! Dưới chân cầu có một vệt sáng lạ. Trên vách đá hiện ra hình móng vuốt."
			option("Báo công và hỏi về dị biến.","report")
		else:
			line="Người của Thanh Vân Tiên Tông đang đợi ở sân Thủy Đình. Muốn dẫn khí, hãy tìm dấu ấn dưới gầm cầu trước."
			option("Kể chuyện ngọc dưới cầu." if flags.relic else "Hỏi thăm dấu ấn dưới cầu.","seal")
	else:
		happy=flags.delivered
		line="Cha ta chèo đò cả đêm, áo vẫn còn ướt sương. Ta chỉ thiếu ba nhánh linh thảo là đủ sắc thuốc cho ông."
		if flags.delivered: line="Cha đã khỏe rồi. Ông dặn nếu gặp ân nhân thì chở qua sông, dù có là nửa đêm."
		if flags.promise and not flags.delivered: line="Ông lão kể thiếu hiệp đã hỏi thăm cha ta. Ta còn thiếu ba nhánh linh thảo cho thang thuốc tối nay."
		if flags.visit and not flags.remedy:
			line="Ta đã xem mạch cho lão. Thuốc này giúp ông dễ thở hơn. Ta không biết ông còn bao nhiêu thời gian. Đừng để ông đợi."
			option("Nhận thuốc, trở về bên lão.","remedy")
		elif flags.visit: line="Chiếc giỏ cứ để lại đấy. Sang xuân ta sẽ mang nó lên núi."
		if not flags.visit or flags.remedy: option("Xin một chén thuốc hồi sức.","heal")
		if not flags.healer: option("Để ta lo phần linh thảo.","herbs")
		elif not flags.delivered: option("Giao ba nhánh linh thảo.","give")
		option("Xem hàng ở hiệu thuốc.","shop")
	option("Cáo từ.","leave")

func reflect() -> void:
	rows.clear()
	choice=0
	line="Đến canh tư, tiếng thở của lão ngừng hẳn. Chiếc giỏ vẫn còn vương mùi lá thuốc. Ta muốn đi tiếp con đường này vì điều gì?"
	option("Để che chở những người còn ở lại.","shelter")
	option("Để hiểu điều gì nằm bên kia sinh tử.","understand")
	option("Để sống trọn đời mình.","live")

func answer(message: String,glad:=true) -> void:
	line=message
	happy=glad
	rows.clear()
	choice=0
	option("Tiếp tục","leave")

func dialogue(g,k: int) -> void:
	if k==KEY_P and not logbook.is_empty():
		history_index=logbook.size()-1 if history_index<0 else -1
		return
	if history_index>=0:
		if k in [KEY_UP,KEY_W]: history_index=maxi(0,history_index-1)
		elif k in [KEY_DOWN,KEY_S]: history_index=mini(logbook.size()-1,history_index+1)
		else: history_index=-1
		return
	if k==KEY_ESCAPE:
		g.mode="play"
		return
	if k in [KEY_W,KEY_UP]: choice=posmod(choice-1,rows.size())
	elif k in [KEY_S,KEY_DOWN]: choice=(choice+1)%rows.size()
	elif k in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:
		var id: String=rows[choice][1]
		remember(line)
		if id!="leave": remember("Lâm Vân   ·   "+rows[choice][0])
		match id:
			"leave": g.mode="play"
			"ask":
				flags.promise=true
				line="Cha A Liên vừa đưa chuyến đò cuối về. Ông ấy dầm mưa cả đêm. Có dịp, nhờ thiếu hiệp ghé hiệu thuốc hỏi thăm."
				rows.remove_at(choice)
				choice=0
			"accept":
				g.quest=1
				g.arts.points+=2
				g.mode="play"
				g.say("Tiếng sáo qua cầu   ·   +2 ngộ tính")
			"report":
				flags.report=true
				silver+=36
				g.pathway.stock[1]+=1
				answer("Dưới cầu có lối vào một hang cổ. Trăng soi mặt nước, nước nuôi rừng trúc. Con cứ theo lời ấy mà tìm. Cầm lấy 36 bạc và viên Tụ Khí Đan này.")
			"rescue":
				flags.rescue=true
				answer("Nhớ nhé, qua cầu phải nhìn dưới chân. Nước trong không có nghĩa là nước nông.")
			"exam":
				flags.lamp=true
				g.fx("ascend",COURT,Vector3.RIGHT,1.1)
				greet(g)
			"trace":
				flags.trace=true
				g.mode="play"
				g.say("Ra bãi trống   ·   G gọi Huyền Lân")
			"visit":
				flags.visit=true
				g.mode="play"
			"remedy":
				flags.remedy=true
				g.mode="play"
			"farewell":
				flags.farewell=true
				reflect()
			"report_sect","investigate","cooperate","protect_village":
				route=ROUTES.find(id)
				answer(CONSEQUENCE[route]+" Ta phải về thăm lão.",false)
			"shelter","understand","live":
				motive=MOTIVES.find(id)
				answer("Ta đặt chiếc giỏ bên hiên. Trời đã sáng. Lần này, ta tự mình bước xuống bậc cửa.",false)
			"join":
				flags.member=true
				merit+=6
				answer("Từ nay con là đệ tử ngoại môn. Lão thay mặt Thanh Vân Tiên Tông ghi cho con sáu điểm cống hiến. Đến bãi đấu, tìm trận văn sát rừng trúc phía bắc.")
			"seal": answer("Một viên ngọc, ba bóng hình. Hóa ra lời ru của mẹ lão là chìa khóa. Con giữ ngọc đi, để lần sau qua cầu còn nhớ đường về." if flags.relic else "Xưa có người khắc câu này dưới chân cầu. Trăng soi mặt nước, nước nuôi rừng trúc. Đến bến mà xem.",false)
			"shop","sect":
				tab=3 if id=="sect" else 2
				cursor=0
				hint=""
				g.mode="trade"
				return
			"heal":
				g.hp=g.MAX_HP
				g.qi=100.
				g.stamina=100.
				g.mode="play"
				g.say("Đã hồi phục sinh lực, linh lực và thể lực")
			"herbs":
				flags.healer=true
				answer("Cỏ có hoa vàng mọc gần bến. Ta đợi ở đây. Nếu thiếu, hãy thử ngồi thiền đủ bốn nhịp.")
			"give":
				if g.pathway.herbs<3:
					answer("Vẫn chưa đủ ba nhánh. Thiếu hiệp cứ giữ lấy, khi nào đủ hãy mang tới.",false)
					return
				flags.delivered=true
				g.pathway.herbs-=3
				silver+=20
				merit+=4
				g.pathway.stock[0]+=2
				answer("Vừa kịp lúc nhóm lửa. Ta để phần thiếu hiệp hai viên Hồi Nguyên Đan, 20 bạc và ghi công cho môn phái.")
		g.sounds.play("menu")
		if id not in ["leave","seal"]: autosave=true

func nearby(g) -> int:
	if g.move!="" or g.crossing.active or g.pathway.sitting or g.trial.active: return -1
	if inside:
		if g.hero.distance_to(EXIT)<1.42: return 2
		for j in 3:
			if not flags.relic and g.hero.distance_to(SECRET+STONES[j])<1.5: return 3+j
	elif g.hero.distance_to(OLD)<1.64 and motive<0: return 6
	elif g.hero.distance_to(TRACE)<1.6 and flags.member: return 7
	elif g.hero.distance_to(GATE)<1.25: return 0
	elif g.hero.distance_to(COURT)<1.35: return 1
	return -1

func prompt(id: int) -> String:
	if id==0: return "Vào hang đá"
	if id==1: return "Thanh Vân Tiên Tông"
	if id==6: return "Lão hái thuốc" if not flags.farewell else "Vấn tâm"
	if id==7: return "Xem trận văn"
	if id==2: return "Trở về bến"
	return "Chạm ấn "+SEALS[id-3]

func interact(g) -> bool:
	var id:=nearby(g)
	if id<0: return false
	if id in [1,6,7]:
		if id==1 and g.pathway.realm<1:
			g.say("Cần đạt Luyện Khí   ·   L xem nhật ký")
			return true
		g.npc=3 if id==1 else (2 if id==6 else 4)
		g.mode="talk"
		g.motor.stop_running()
		g.arts.guarding=false
		greet(g)
		return true
	if id==0 and not flags.report:
		g.say("Trừ yêu và báo công để tìm lối vào")
		return true
	if id in [0,2]:
		inside=id==0
		sequence=0
		g.hero=SECRET+Vector3(0,0,1.65) if inside else GATE+Vector3.BACK*.74
		g.focus=g.hero
		g.combat.locked=false
		g.effects.clear()
		g.say("Trăng soi mặt nước, nước nuôi rừng trúc" if inside else "Bến Trúc Khê")
	else:
		if id-3!=sequence:
			sequence=0
			g.say("Ấn tan   ·   Hãy bắt đầu từ ánh trăng")
			return true
		sequence+=1
		g.say("Ấn "+SEALS[id-3]+"   ·   %d / 3"%sequence)
		if sequence==3:
			owned[4]=true
			flags.relic=true
			merit+=6
			g.say("Nhận Ngọc Vọng Nguyệt   ·   I để trang bị")
			g.mode="talk"
			g.npc=4
			history_index=-1
			remember("Hang đá   ·   Ba ấn đã mở")
			answer("Một hàng chữ nổi trên mảnh Vạn Đạo Thiên Thư. Khí vừa tới ngực đã tán. Hãy thở chậm hơn. Ta thử dẫn khí lần đầu. Dùng N thổ nạp và V khai huyệt.",false)
			g.fx("ascend",g.hero,Vector3.RIGHT,1.28)
	g.sounds.play("resonate")
	autosave=true
	return true

func open(g,index: int) -> void:
	if g.move!="" or g.crossing.active or g.trial.active or g.ai not in ["idle","dead"]: return
	g.pathway.stand()
	g.arts.guarding=false
	g.motor.stop_running()
	tab=index
	cursor=0
	hint=""
	g.mode="journal"

func trade(g) -> void:
	var i:=cursor+(6 if tab==3 else 0)
	if tab==3 and not flags.member: return
	if i in [3,4,6] and owned[5 if i==6 else (1 if i==3 else 3)]:
		hint="Đã sở hữu"
		return
	if i==7:
		if g.pathway.herbs<2:
			hint="Cần 2 linh thảo"
			return
		g.pathway.herbs-=2
		merit+=3
		donations+=1
	elif i==6:
		if merit<PRICE[i]:
			hint="Chưa đủ cống hiến"
			return
		merit-=PRICE[i]
		owned[5]=true
	else:
		if silver<PRICE[i] or (i==5 and g.pathway.herbs<1):
			hint="Thiếu bạc hoặc linh thảo"
			return
		silver-=PRICE[i]
		match i:
			0,1: g.pathway.stock[i]+=1
			2: g.pathway.herbs+=1
			3: owned[1]=true
			4: owned[3]=true
			5: g.pathway.herbs-=1
	hint="Đã giao dịch   ·   "+GOODS[i]
	autosave=true
	g.sounds.play("brew")

func journal_size(_g) -> int: return 4

func menu(g,k: int) -> void:
	hint=""
	if k in [KEY_ESCAPE,KEY_I,KEY_L]:
		g.mode="play"
		return
	if tab<2 and k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
		tab=1-tab
		cursor=0
		return
	var count: int=[journal_size(g),8,6,2][tab]
	if k in [KEY_W,KEY_UP]: cursor=posmod(cursor-1,count)
	elif k in [KEY_S,KEY_DOWN]: cursor=(cursor+1)%count
	elif k in [KEY_ENTER,KEY_KP_ENTER,KEY_E]:
		if tab>=2: trade(g)
		elif tab==1:
			if cursor>=6:
				hint=g.pathway.consume(g,cursor-6)
			elif owned[cursor]:
				var slot:=floori(cursor/2.)
				gear[slot]=-1 if slot==2 and gear[slot]==cursor else cursor
				g.sounds.play("menu")
				hint="Đã cập nhật trang bị"
			else:
				hint="Chưa sở hữu"
				return
			autosave=true

func damage(close: bool) -> float:
	if close and gear[0]==1: return 1.12
	if not close and gear[2]==4: return 1.15
	return 1.
