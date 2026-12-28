extends "jade_control.gd"

func _draw() -> void:
	var boss: bool = g.trial.active
	var title: String = ("Huyền Lân   ·   "+("I" if g.trial.phase==1 else "II")) if boss else g.encounter_name
	ink(626,6,668,149)
	ink(705,12,504,106)
	medal(2 if boss else 1,Vector2(802,57),34)
	caption(title,855,70,35)
	gauge(708,94,504,23,g.wolf_hp/(g.trial.MAX_LIFE if boss else g.encounter_hp),Color("ff5437"))
	gauge(765,126,390,8,g.arts.poise/(130. if boss else 100.),Color("ffbe4e"))
	for side in [-1,1]:
		cloud(608 if side<0 else 1210,71,102,side>0)
		jewel(Vector2(960+255*side,106),13,GOLD)
	var alerts: Array[String] = []
	if g.ai=="sigil": alerts.append("Không thể đỡ   ·   Né khỏi ấn đỏ")
	elif g.arts.slow>0.: alerts.append("Hàn khí")
	elif g.arts.exposed>0.: alerts.append("Phá giáp")
	elif g.arts.burn>0: alerts.append("Thiêu đốt")
	if alerts:
		ink(686,140,548,61)
		caption(alerts[0],960,180,28,Color("ffb088"),.5)
	for echo in g.trial.echoes:
		if echo.hp>0:
			var p: Vector2 = hud.project(echo.pos,1.43)
			gauge(p.x-44,p.y,88,9,echo.hp/65.,JADE)
