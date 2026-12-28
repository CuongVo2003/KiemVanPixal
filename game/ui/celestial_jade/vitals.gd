extends "jade_control.gd"

func _draw() -> void:
	var p = g.pathway
	var a = g.arts
	var center := Vector2(116,113)
	ink(-30,11,637,198)
	ink(66,24,500,176,Color("07272cbd"))
	var values := [g.hp,g.qi,g.stamina]
	var limits := [g.MAX_HP,100.,100.]
	var colors := [Color("ff5549"),Color("58bcff"),Color("60e699")]
	caption("Lâm Vân",205,61,36)
	jewel(Vector2(373,50),8,GOLD)
	caption(p.REALMS[p.realm],392,59,25,GOLD)
	for i in 3:
		var y := 76+i*38
		gauge(237,y,281,24,float(values[i])/limits[i],colors[i])
		draw_texture_rect_region(MARKS,Rect2(198,y-5,34,34),Rect2(i*72,0,72,72))
		caption("%d / %d"%[ceili(values[i]),limits[i]],498,y+20,23,PAPER,1,false,5)
	medal(0,center,70)
	var angle := lerpf(1.54,4.95,clampf(float(p.progress)/maxi(1,p.cap()),0.,1.))
	for radius in [79,92]:
		draw_arc(center,radius,1.54,4.95,80,SHADOW,5,true)
		draw_arc(center,radius,1.54,4.95,80,GOLD,2,true)
	draw_arc(center,85,1.54,4.95,72,INK,11,true)
	draw_arc(center,85,1.54,angle,72,JADE,10,true)
	draw_arc(center,88,1.54,angle,72,PAPER,1,true)
	for i in 7:
		var ray := Vector2.from_angle(1.54+i*3.41/6)
		draw_line(center+ray*78,center+ray*93,GOLD,2,true)
	jewel(center+Vector2(0,83),19)
	jewel(center+Vector2.from_angle(4.95)*85,9)
	var status: Array[String] = []
	if a.guarding: status.append("Đỡ đòn")
	if a.broken>0.: status.append("Vỡ thế thủ")
	if a.ward>0.: status.append("Giáp %d"%ceili(a.ward))
	if a.avatar>0.: status.append("Pháp tướng %.1f"%a.avatar)
	if not status.is_empty(): caption("  ·  ".join(status),200,226,24,JADE)
	if g.combo>0:
		for i in 3: jewel(Vector2(224+i*26,194),9,GOLD if g.combo>i else INK)
