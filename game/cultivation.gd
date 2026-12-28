extends RefCounted
## Skill ranks are owned by a run. Retrying only clears encounter state.
const SLOTS=[KEY_R,KEY_T,KEY_Y]
const LABELS=["R","T","Y"]
const NAMES=["Tam Tài Kiếm","Kim Quang","Mộc Sinh","Hàn Triều","Ly Hỏa","Thạch Giáp","Pháp Tướng"]
const GROUPS=["Phi kiếm","Kim","Mộc","Thủy","Hỏa","Thổ","Thần thông"]
const TONES=[Color("a7efff"),Color("ffda78"),Color("90ee8f"),Color("73ccff"),Color("ff834c"),Color("e5b17b"),Color("72ffe2")]
const COST=[26.,24.,32.,28.,34.,32.,60.]
const COOLDOWN=[3.2,3.,6.,4.5,5.,8.,13.]
const POWER=[25,53,37,55,49,32,76]
const NOTES=[
	"Ba thanh phi kiếm nối tiếp nhau bay theo hướng xuất chiêu. Mỗi thanh có thể trúng một lần.",
	"Xuyên giáp. Mục tiêu trúng kiếm chịu thêm 25% sát thương trong 4 giây.",
	"Hút sinh khí từ mục tiêu. Hồi 22 sinh lực khi đòn đánh trúng đích.",
	"Làm chậm chuyển động và nhịp ra đòn của mục tiêu trong 3 giây.",
	"Gây bỏng thêm ba lần, mỗi lần cách nhau 0,7 giây.",
	"Tạo giáp hấp thụ 36 / 44 / 52 sát thương trong 7 giây. Chấn động đánh trúng địch trong bán kính 3 bước.",
	"Triệu hồi pháp tướng trong 6 giây. Tăng 35% sát thương và đánh trúng địch trong bán kính 4 bước."
]
var ranks: Array[int]=[1,0,0,1,0,0,1]
var slots: Array[int]=[0,3,6]
var cd: Array[float]=[0.,0.,0.,0.,0.,0.,0.]
var points:=4
var cursor:=0
var hint:=""
var unarmed:=false
var guarding:=false
var guard_time:=0.
var parry_delay:=0.
var broken:=0.
var dash_cd:=0.
var spell:=-1
var avatar:=0.
var ward:=0.
var ward_time:=0.
var slow:=0.
var exposed:=0.
var burn:=0
var burn_time:=0.
var poise:=0.
var poise_delay:=0.
var repelled:=0.

func reset_target():
	slow=0.
	exposed=0.
	burn=0
	poise=0.
	poise_delay=0.

func reset_fight():
	reset_target()
	guarding=false
	guard_time=0.
	parry_delay=0.
	broken=0.
	dash_cd=0.
	avatar=0.
	ward=0.
	ward_time=0.
	repelled=0.
	cd.fill(0.)

func book_input(g,k):
	hint=""
	if k in [KEY_ESCAPE,KEY_B]:
		g.mode="play"
		return
	if k in [KEY_UP,KEY_W]: cursor=posmod(cursor-1,NAMES.size())
	elif k in [KEY_DOWN,KEY_S]: cursor=(cursor+1)%NAMES.size()
	elif k in [KEY_ENTER,KEY_KP_ENTER]:
		if ranks[cursor]>=3: hint="Đã luyện tới tầng cao nhất"
		elif points<1: hint="Cần thêm điểm ngộ tính"
		else:
			points-=1
			ranks[cursor]+=1
			g.story.autosave=true
			hint="Đã luyện "+NAMES[cursor]+" lên tầng "+str(ranks[cursor])
			g.sounds.play("skill",1.22)
	elif k in SLOTS:
		if ranks[cursor]==0:
			hint="Nhấn Enter để học trước khi trang bị"
			return
		var slot:=SLOTS.find(k)
		var previous:=slots.find(cursor)
		if previous>=0: slots[previous]=slots[slot]
		slots[slot]=cursor
		g.story.autosave=true
		hint="Đã trang bị "+NAMES[cursor]+" vào ô "+LABELS[slot]
		g.sounds.play("menu",1.14)

func amount(id: int) -> int:
	return roundi(POWER[id]*(1.+.2*(ranks[id]-1)))

func cast(g,slot: int):
	var id:=slots[slot]
	if g.move!="" or g.crossing.active or broken>0.: return
	if cd[id]>0. or g.qi<COST[id]:
		g.say("Chiêu đang hồi" if cd[id]>0. else "Không đủ linh lực")
		return
	g.crossing.armed=-1
	g.qi-=COST[id]
	cd[id]=COOLDOWN[id]
	spell=id
	g.begin("cast")
	g.sounds.play("invoke",.91+.044*id)

func tick(g,d: float):
	for i in cd.size(): cd[i]=maxf(0.,cd[i]-d)
	dash_cd=maxf(0.,dash_cd-d)
	broken=maxf(0.,broken-d)
	avatar=maxf(0.,avatar-d)
	ward_time-=d
	if ward_time<=0.: ward=0.
	slow=maxf(0.,slow-d)
	exposed=maxf(0.,exposed-d)
	poise_delay-=d
	if poise_delay<=0.: poise=maxf(0.,poise-14.*d)
	repelled=maxf(0.,repelled-d)
	parry_delay=maxf(0.,parry_delay-d)
	var was_guarding:=guarding
	guarding=not g.pathway.sitting and g.held(KEY_F) and g.move=="" and not g.crossing.active and broken<=0. and g.stamina>0.
	if guarding:
		guard_time=guard_time+d if was_guarding else 0.
		g.rest=.24
		if g.combat.can_lock(g,5.): g.facing=g.heading(g.hero,g.enemy)
		elif not g.combat.locked and g.input_dir()!=Vector3.ZERO: g.facing=g.input_dir()
	else: guard_time=0.
	if burn>0 and g.wolf_hp>0:
		burn_time-=d
		if burn_time<=0.:
			burn_time=.7
			burn-=1
			g.fx("sigil",g.enemy,Vector3.RIGHT,.23,4)
			g.land_hit("burn",Vector3.ZERO,0,roundi(amount(4)*.26),0.)

func defend(g,amount_in: float,source: Vector3,blockable: bool) -> float:
	var damage:=amount_in
	var to_source: Vector3=g.heading(g.hero,source)
	if blockable and guarding and g.move=="" and (to_source==Vector3.ZERO or g.facing.dot(to_source)>.05):
		if guard_time<=.17 and parry_delay<=0.:
			parry_delay=.7
			g.counter_window=1.14
			g.qi=minf(100.,g.qi+13.)
			g.immune=.24
			g.freeze=.075
			g.fx("parry",g.hero,g.facing,.4)
			g.sounds.play("parry")
			return 0.
		if g.stamina>=16.:
			g.stamina-=16.
			damage=ceilf(damage*.22)
			g.fx("block",g.hero,g.facing,.25)
			g.sounds.play("parry",.73)
		else:
			g.stamina=0.
			broken=.82
			g.pending=""
			g.buffer=0.
			guarding=false
			g.say("Vỡ thế thủ")
	var absorbed:=minf(damage,ward)
	ward-=absorbed
	if absorbed>0.: g.fx("block",g.hero,g.facing,.26)
	return damage-absorbed

func release(g):
	var id:=spell
	var dir: Vector3=g.facing
	g.fx("sigil",g.hero,dir,.58,id)
	g.sounds.play("invoke",1.06+.08*id)
	if id==5 or id==6:
		var reach:=3. if id==5 else 4.
		if id==5:
			ward=36.+8.*(ranks[id]-1)
			ward_time=7.
		else: avatar=6.
		g.trial.sweep_echoes(g,g.hero,dir,reach,-1.,amount(id))
		if g.wolf_hp>0 and g.combat.melee(g,reach):
			g.land_hit("spell",g.heading(g.hero,g.enemy),0,amount(id),35.)
		return
	for i in (3 if id==0 else 1):
		var delay:=float(i)*.095
		g.fx("bolt",g.hero,dir,.46+delay,id)
		var e=g.effects.back()
		e.delay=delay
		e.reach=g.combat.wave_limit(g,g.hero,dir,7.8)
		e.lane=i-1 if id==0 else 0
		e.damage=amount(id)

func bolt(g,e,previous: float):
	if e.landed or e.age<e.delay: return
	var a:=maxf(0.,previous-e.delay)*18.
	var b:=minf(e.reach,(e.age-e.delay)*18.)
	if a>e.reach: return
	g.trial.projectile(g,e,a,b,e.damage)
	if g.wolf_hp<=0 or not g.combat.wave(g,e,a,b): return
	e.landed=true
	var id: int=e.value
	g.fx("sigil",g.enemy,e.dir,.34,id)
	match id:
		1: exposed=4.
		2: g.hp=minf(g.MAX_HP,g.hp+22.)
		3: slow=3.
		4:
			burn=3
			burn_time=.7
	g.land_hit("spell",e.dir,0,e.damage,9. if id==0 else 22.)
