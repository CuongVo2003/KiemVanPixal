extends RefCounted
## Personal progression is scoped to the current journey, independent of encounter resets.
const REALMS=["Phàm Nhân","Luyện Khí","Trúc Cơ"]
const LIMITS=[60,130,0]
const REQUIRED=[1,3,3]
const TABS=["Cảnh giới","Kinh mạch","Tâm pháp","Đan phòng"]
const NODES=["Khí Hải","Đản Trung","Mệnh Môn","Thần Môn","Dũng Tuyền","Bách Hội"]
const BENEFITS=["Thổ nạp thêm 3 tu vi mỗi nhịp","Hồi thêm 2 linh lực mỗi giây","Giảm 10% sát thương phải chịu","Đánh cận chiến hồi thêm 4 linh lực","Hồi thêm 9 thể lực mỗi giây","Tăng 8% sát thương mọi đòn đánh"]
const PARENT=[-1,0,0,1,2,3]
const NEED_REALM=[0,0,0,1,1,1]
const METHODS=["Thanh Tâm Quyết","Kiếm Tâm Kinh"]
const METHOD_TEXT=["Tăng 40% tu vi mỗi nhịp thở. Hợp để tĩnh tu bên dòng suối.","Tăng 12% sát thương kiếm, quyền, cước và chưởng. Hợp với lối đánh áp sát."]
const PILLS=["Hồi Nguyên Đan","Tụ Khí Đan"]
const PILL_TEXT=["Hồi ngay 45 sinh lực và 35 linh lực. Dùng phím H trong trận, hồi sau 12 giây.","Tăng gấp đôi tu vi nhận được trong 4 nhịp thổ nạp tiếp theo."]
const LEAVES=[1,1]
const DROPS=[1,2]
var GARDEN=[Vector3(-5.18,0,.44),Vector3(-4.33,0,3.94),Vector3(2.36,-2.16,3.57),Vector3(-.48,1.8,-7.54),Vector3(1.8,1.8,-11.13),Vector3(7.42,0,2.66)]
const BREATH=3.6
const WINDOW=.21
var realm:=0
var progress:=0
var essence:=1
var opened: Array[bool]=[false,false,false,false,false,false]
var method:=0
var herbs:=2
var dew:=1
var stock: Array[int]=[1,0]
var respawn: Array[float]=[0.,0.,0.,0.,0.,0.]
var potion_cd:=0.
var boosted:=0
var cycles:=0
var tab:=0
var row:=0
var hint:=""
var sitting:=false
var breaking:=false
var elapsed:=0.
var phase:=0.
var attempted:=false
var aligned:=false
var last_gain:=0
var pulse:=0.

func total() -> int:
	return opened.count(true)

func cap() -> int:
	return LIMITS[realm]

func full() -> bool:
	return realm<2 and progress>=cap()

func damage_factor(close: bool) -> float:
	return 1.+realm*.05+(.08 if opened[5] else 0.)+(.12 if method==1 and close else 0.)

func safe(g) -> bool:
	return not g.trial.active and g.ai in ["idle","dead"] and not g.crossing.active and g.move=="" and g.motor.is_on_floor() and g.motor.floor_up.y>.97 and g.arts.broken<=0. and (g.wolf_hp<=0. or g.hero.x<5.44 or g.hero.y>.75)

func spring(g) -> String:
	if g.campaign: return g.village.spring(g.hero)
	if g.story.inside: return "Hang cổ"
	if g.hero.y>1.55 and g.hero.z< -6.6: return "Thủy Đình"
	if g.hero.y< -1.92: return "Bến Trúc Khê"
	return ""

func yield_qi(g,perfect: bool) -> int:
	var n:=10+(3 if opened[0] else 0)+(5 if spring(g)!="" else 0)+(5 if perfect else 0)
	return roundi(n*(1.4 if method==0 else 1.)*(2. if boosted>0 else 1.))

func requirement(g) -> String:
	if realm>=2: return "Đã đạt cảnh giới cao nhất của bản này"
	if g.story.gate_reason(g)!="": return g.story.gate_reason(g)
	if not full(): return "Cần thêm %d tu vi"%(cap()-progress)
	if total()<REQUIRED[realm]: return "Khai thông thêm %d huyệt đạo"%(REQUIRED[realm]-total())
	return ""

func node_lock(i: int) -> String:
	if opened[i]: return "Đã khai thông"
	if realm<NEED_REALM[i]: return "Cần đạt "+REALMS[NEED_REALM[i]]
	if PARENT[i]>=0 and not opened[PARENT[i]]: return "Mở "+NODES[PARENT[i]]+" trước"
	if i==5 and not opened[4]: return "Mở Dũng Tuyền trước"
	if essence<1: return "Hãy thổ nạp để tích thêm chân khí"
	return ""

func settle(g,advance: bool) -> void:
	if realm>=2: return
	if not g.story.flags.relic:
		if g.campaign:
			if g.mode=="practice": hint=g.story.gate_reason(g)
			else: g.say(g.story.gate_reason(g))
			return
		if g.mode=="practice": hint="Tìm cơ duyên trong hang dưới cầu. Nhấn L."
		else: g.say("Cần tìm cơ duyên dẫn khí   ·   L xem nhật ký")
		return
	sitting=true
	breaking=advance
	elapsed=0.
	phase=0.
	last_gain=0
	pulse=0.
	aligned=false
	attempted=false
	g.mode="play"
	g.notice_time=0.
	g.crossing.armed=-1
	g.combat.locked=false
	g.arts.guarding=false
	g.pending=""
	g.buffer=0.
	g.combo=0
	g.combo_time=0.
	g.counter_window=0.
	g.facing=Vector3.BACK
	g.motor.stop_running()
	g.sounds.play("breath")

func stand() -> void:
	sitting=false
	breaking=false
	phase=0.
	elapsed=0.
	pulse=0.

func frame() -> int:
	if elapsed<.36: return 43
	if phase<.24: return 44
	if phase<.63: return 45
	if phase<.88: return 46
	return 44

func harmonize(g) -> void:
	if elapsed<.45 or attempted or (realm>=2 and not breaking): return
	attempted=true
	aligned=absf(phase-.72)<=WINDOW*.5
	if aligned:
		g.sounds.play("resonate",1.08)
		pulse=.4
	else:
		g.sounds.play("wood",.86)

func breakthrough(g) -> void:
	if requirement(g)!="":
		stand()
		return
	realm+=1
	g.story.autosave=true
	progress=0
	essence+=1
	g.arts.points+=1
	g.hp=g.MAX_HP
	g.qi=100.
	g.stamina=100.
	stand()
	g.fx("ascend",g.hero,Vector3.RIGHT,1.32,realm)
	g.sounds.play("ascend")
	if g.shake_enabled: g.shake=.074
	if realm==2:
		g.story.flags.ending=true
		g.mode="victory"
		g.save_game.tick(g,0.)
	else: g.say("Luyện Khí   ·   Tới Thủy Đình khảo hạch")

func breathe(g,d: float) -> void:
	elapsed+=d
	pulse=maxf(0.,pulse-d)
	if elapsed<.45: return
	phase+=d/BREATH
	if phase<1.: return
	phase-=1.
	if breaking:
		breakthrough(g)
		return
	else:
		last_gain=mini(cap()-progress,yield_qi(g,aligned))
		progress+=last_gain
		if last_gain>0 and boosted>0: boosted-=1
		cycles+=1
		essence+=1
		if cycles%2==0: dew+=1
		if cycles%4==0: herbs+=1
		g.hp=minf(g.MAX_HP,g.hp+6.)
		g.qi=minf(100.,g.qi+16.)
		if full() and last_gain>0: g.say("Đã đầy tu vi   ·   V mở Cảnh giới")
		elif aligned and last_gain==0:
			g.qi=minf(100.,g.qi+8.)
			g.hp=minf(g.MAX_HP,g.hp+4.)
		if aligned: g.fx("ripple",g.hero,Vector3.RIGHT,.72,1)
	g.sounds.play("breath",1.08 if aligned else .93)
	aligned=false
	attempted=false

func reward(boss: bool) -> void:
	progress=mini(cap(),progress+(48 if boss else 30))
	essence+=2 if boss else 1
	herbs+=2 if boss else 1
	dew+=2 if boss else 1

func tick(g,d: float) -> void:
	potion_cd=maxf(0.,potion_cd-d)
	for i in GARDEN.size():
		if respawn[i]>0.:
			respawn[i]-=d
		elif not g.crossing.active and g.hero.distance_to(GARDEN[i])<.81:
			respawn[i]=45.
			herbs+=1
			g.sounds.play("resonate",1.35)
			g.fx("ripple",GARDEN[i],Vector3.RIGHT,.52,1)
			g.say("Đã hái linh thảo   ·   +1")
			if g.campaign: g.story.picked_herb(g,i)
	if not sitting: return
	if not safe(g) or g.input_dir()!=Vector3.ZERO or g.held(KEY_F):
		stand()
		return
	breathe(g,d)

func brew(g) -> void:
	if herbs<LEAVES[row] or dew<DROPS[row]:
		hint="Thiếu nguyên liệu. Hái cỏ và thổ nạp để tích lũy."
		return
	herbs-=LEAVES[row]
	dew-=DROPS[row]
	stock[row]+=1
	g.story.autosave=true
	hint="Luyện thành một viên "+PILLS[row]
	g.sounds.play("brew")

func consume(g,id: int) -> String:
	if id<0 or id>=stock.size(): return "Không có đan dược"
	if stock[id]<=0: return "Chưa có "+PILLS[id]
	if id==0:
		if potion_cd>0.: return "Đan dược đang hồi   ·   %.1f giây"%potion_cd
		if g.hp>=g.MAX_HP and g.qi>=100.: return "Sinh lực và linh lực đã đầy"
		g.hp=minf(g.MAX_HP,g.hp+45.)
		g.qi=minf(100.,g.qi+35.)
		potion_cd=12.
	else:
		if boosted>0: return "Tụ Khí Đan vẫn còn hiệu lực"
		if full() or realm>=2: return "Tu vi đã đầy"
		boosted=4
	stock[id]-=1
	g.sounds.play("resonate")
	g.fx("ripple",g.hero,Vector3.RIGHT,.8,1)
	return "Đã dùng "+PILLS[id]

func open_panel(g) -> void:
	if not safe(g):
		g.say("Tìm nền bằng phẳng ngoài giao đấu để tu luyện")
		return
	stand()
	g.crossing.armed=-1
	g.arts.guarding=false
	g.motor.stop_running()
	g.mode="practice"
	tab=0
	row=0
	hint=""

func panel_input(g,k: int) -> void:
	hint=""
	if k in [KEY_ESCAPE,KEY_V]:
		g.mode="play"
		return
	if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		tab=posmod(tab+(-1 if k in [KEY_A,KEY_LEFT] else 1),4)
		row=0
		g.sounds.play("menu",1.2)
		return
	if k==KEY_N:
		settle(g,false)
		return
	var count: int=[1,6,2,2][tab]
	if k in [KEY_W,KEY_UP]: row=posmod(row-1,count)
	elif k in [KEY_S,KEY_DOWN]: row=(row+1)%count
	elif tab==3 and k==KEY_U: hint=consume(g,row)
	elif k in [KEY_ENTER,KEY_KP_ENTER]:
		match tab:
			0:
				hint=requirement(g)
				if hint=="": settle(g,true)
			1:
				hint=node_lock(row)
				if hint!="": return
				essence-=1
				opened[row]=true
				g.story.autosave=true
				hint="Đã thông huyệt "+NODES[row]
				g.sounds.play("resonate",1.2)
			2:
				if row>realm:
					hint="Cần đạt "+REALMS[row]
					return
				method=row
				g.story.autosave=true
				hint="Đang vận hành "+METHODS[row]
				g.sounds.play("resonate")
			3: brew(g)
