extends RefCounted
## The challenge shares the original combat slot. A completed village quest
## survives retreat, defeat and retry. Echoes attack at staggered intervals.
const MAX_LIFE=920.
var active:=false
var cleared:=false
var phase:=1
var marks: Array[Vector3]=[]
var radius:=0.
var volley:=0
var sidestep:=Vector3.ZERO
var evade_cd:=0.
var echoes: Array[Dictionary]=[]
var next_echo:=0.

func available(g) -> bool:
	return g.story.flags.trace and g.quest==2 and not active and g.dying<=0. and g.move=="" and not g.crossing.active and g.hero.x>6.45 and g.hero.z> -3.1 and absf(g.hero.y)<.12

func start(g):
	if not available(g): return
	active=true
	phase=1
	evade_cd=3.
	volley=0
	g.enemy=Vector3(13.55,0.,-.5) if g.hero.x<10.8 else Vector3(7.65,0.,-.5)
	g.hp=g.MAX_HP
	g.stamina=100.
	g.qi=100.
	g.effects.clear()
	g.arts.reset_fight()
	g.cooldown=0.
	g.immune=.8
	g.flash=0.
	g.combo=0
	g.combo_time=0.
	g.pending=""
	g.buffer=0.
	g.rest=0.
	g.crossing.armed=-1
	g.counter_window=0.
	g.attack_no=0
	g.wolf_hp=MAX_LIFE
	g.ai="recover"
	g.timer=1.
	g.aim=g.heading(g.enemy,g.hero)
	g.combat.locked=g.combat.can_lock(g)
	g.sounds.play("roar")
	g.fx("sigil",g.enemy,g.aim,.88,6)
	g.say("Huyền Lân thức giấc")

func end(g,won: bool):
	active=false
	phase=1
	echoes.clear()
	marks.clear()
	g.combat.locked=false
	g.arts.reset_target()
	g.quest=2
	g.ai="dead"
	g.wolf_hp=0.
	if won:
		if not cleared:
			g.arts.points+=4
			g.pathway.reward(true)
			g.say("Hàng phục Huyền Lân   ·   +4 ngộ tính")
		else:
			g.say("Đã hoàn thành tái đấu")
		cleared=true
	else:
		g.dying=0.
		g.effects.clear()
		g.say("Đã rời thử thách")

func summon(g):
	phase=2
	g.ai="recover"
	g.timer=.95
	g.arts.poise=0.
	g.sounds.play("roar",.78)
	g.say("Huyền Lân   ·   Song ảnh")
	g.fx("sigil",g.enemy,Vector3.RIGHT,.84,6)
	next_echo=1.55
	for side in [-1.,1.]:
		var p:=Vector3(11.+side*2.8,0,side*2.28)
		echoes.append({"pos":p,"hp":65.,"side":side,"warn":0.,"target":p,"flash":0.})

func echo_hit(g,echo,damage):
	if g.arts.avatar>0.: damage*=1.35
	damage=roundf(damage)
	echo.hp-=damage
	echo.flash=.14
	g.fx("number",echo.pos,Vector3.RIGHT,.6,int(damage))
	if echo.hp<=0:
		g.fx("burst",echo.pos,Vector3.RIGHT,.38)
		g.qi=minf(100.,g.qi+14.)

func sweep_echoes(g,origin: Vector3,dir: Vector3,reach: float,cone: float,damage: float):
	for echo in echoes:
		if echo.hp<=0 or origin.distance_to(echo.pos)>reach: continue
		if dir.dot(g.heading(origin,echo.pos))<cone or not g.combat.visible(g,origin,echo.pos): continue
		if g.combat.spirit_melee(g,origin,echo.pos,reach): echo_hit(g,echo,damage*g.pathway.damage_factor(cone>=0.)*g.story.damage(cone>=0.))

func projectile(g,e,a: float,b: float,damage: float):
	for echo in echoes:
		if echo.hp<=0: continue
		var flag="right_echo" if echo.side>0 else "left_echo"
		if e.has(flag): continue
		var delta: Vector3=echo.pos-e.pos
		var along: float=delta.dot(e.dir)
		if along<a-.75 or along>b+.75 or along>e.reach: continue
		if not g.combat.sweep_target(g,e,a,b,echo.pos,g.combat.ECHO_LAYER): continue
		e[flag]=true
		echo_hit(g,echo,damage*g.pathway.damage_factor(false)*g.story.damage(false))

func echo_step(g,d: float):
	next_echo-=d
	var turn: int=-1
	for i in echoes.size():
		var echo:=echoes[i]
		if echo.hp<=0: continue
		echo.flash-=d
		if echo.warn>0.:
			echo.warn-=d
			if echo.warn<=0.:
				g.fx("sigil",echo.target,Vector3.RIGHT,.3,1)
				if echo.target.distance_to(g.hero)<1.05 and g.combat.visible(g,echo.pos,g.hero):
					g.receive(13.,echo.pos,true)
			continue
		var flank: Vector3=g.hero+Vector3(echo.side*1.7,0,1.4*echo.side)
		flank=Vector3(clampf(flank.x,6.85,15.),0,clampf(flank.z,-2.98,3.53))
		echo.pos=echo.pos.move_toward(flank,d*2.6)
		if next_echo<=0. and g.ai!="sigil" and echo.pos.distance_to(g.hero)<3.7 and g.combat.visible(g,echo.pos,g.hero):
			echo.warn=.84
			echo.target=g.hero
			next_echo=1.9
			g.sounds.play("growl",1.46)
			# Rotate priority rather than letting the first spirit monopolise casts.
			turn=i
	if turn>=0: echoes.append(echoes.pop_at(turn))

func telegraph(g):
	volley+=1
	marks.clear()
	radius=2.72 if volley%2 else 1.45
	if volley%2:
		marks.append(g.enemy)
		g.say("Chấn địa   ·   Rời vòng đỏ hoặc né")
	else:
		marks.append(g.hero)
		if phase==2:
			var lateral: Vector3=g.heading(g.hero,g.enemy).cross(Vector3.UP)*2.05
			for sign_dir in [-1,1]:
				var p: Vector3=g.hero+lateral*sign_dir
				if p.x>6.5 and p.z> -3.15 and g.combat.visible(g,g.enemy,p): marks.append(p)
		g.say("Thiên lôi   ·   Tránh ấn đỏ")
	g.ai="sigil"
	g.warning_time=1.12 if phase==1 else .88
	g.timer=g.warning_time
	g.sounds.play("roar",1.21)

func update(g,d: float) -> bool:
	evade_cd-=d
	if not active: return false
	if g.crossing.active or g.hero.x<4.65 or g.hero.y>.85:
		end(g,false)
		return true
	if phase==1 and g.wolf_hp<=MAX_LIFE*.5: summon(g)
	echo_step(g,d)
	if g.mode!="play": return true
	if g.ai=="sigil":
		if g.timer<=0.:
			var inside:=false
			for target in marks:
				g.fx("eruption",target,g.aim,.43,radius)
				if g.hero.distance_to(target)<=radius: inside=true
			if inside and g.combat.visible(g,g.enemy,g.hero):
				g.receive(32. if phase==2 else 27.,g.enemy,false)
			marks.clear()
			g.sounds.play("rupture")
			g.ai="recover"
			g.timer=.91
		return true
	if g.ai=="sidestep":
		g.enemy=g.limit_wolf(g.enemy+sidestep*d*6.4)
		if g.timer<=0.: g.ai="hunt"
		return true
	if g.ai!="hunt" or not g.combat.visible(g,g.enemy,g.hero): return false
	if g.move=="heavy" and g.elapsed<.22 and evade_cd<=0. and g.hero.distance_to(g.enemy)<3.05:
		sidestep=g.heading(g.enemy,g.hero).cross(Vector3.UP)
		if g.limit_wolf(g.enemy+sidestep*1.25).distance_to(g.enemy)<.75: sidestep=-sidestep
		evade_cd=5.4
		g.ai="sidestep"
		g.timer=.19
		return true
	if (g.attack_no%2==1 and g.hero.distance_to(g.enemy)<2.6) or g.hero.distance_to(g.enemy)>4.65:
		if g.hero.distance_to(g.enemy)>4.65 and volley%2==0: volley+=1
		g.attack_no+=1
		telegraph(g)
		return true
	return false
