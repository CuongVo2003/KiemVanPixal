extends RefCounted
const Story=preload("res://game/chronicle.gd")
const U=Vector3.UP

func pedestal(w,p: Vector3) -> void:
	w.finish=w.Finish.ROCK
	w.box(p+U*.1,Vector3(.79,.2,.79),Color("77888a"))
	w.box(p+U*.38,Vector3(.44,.48,.44),Color("415062"))
	w.finish=w.Finish.BRONZE
	for h in [.22,.59]: w.box(p+U*h,Vector3(.51,.046,.51),w.GOLD)
	w.finish=w.Finish.ROCK
	w.box(p+U*.69,Vector3(.69,.13,.69),Color("91a49e"))
	w.barrier(p+U*.46,Vector3(.56,.94,.56))
	w.terrace_contact(p,.74,.74)

func build(w) -> void:
	var c:=Story.SECRET
	w.route.terrace(w,"MirrorCourt",Rect2(-6,c.z-4.5,12,9),0.,0.)
	w.finish=w.Finish.PAVING
	for i in 40:
		var theta:=i*TAU/40.
		var rot:=Basis(U,theta)
		w.finish=w.Finish.BRONZE
		w.box(c+rot.z*2.07+U*.009,Vector3(.332,.016,.045),w.GOLD,rot)
		w.box(c+rot.z*1.84+U*.011,Vector3(.041,.019,.22 if i%5==0 else .09),w.JADE,rot)
	for s in [-1.,1.]:
		w.barrier(c+Vector3(5.91*s,1,0),Vector3(.21,4,9.4))
		w.barrier(c+Vector3(0,1,4.41*s),Vector3(12,4,.21))
		w.route.railing(w,c+Vector3(5.78*s,0,-4.3),c+Vector3(5.78*s,0,4.3),6)
		w.route.railing(w,c+Vector3(-5.78,0,4.29*s),c+Vector3(5.78,0,4.29*s),8)
		for i in 5:
			w.tree(s*w.r(6.6,8.),c.z-5.+i*1.85,w.r(3.1,6.),3 if i!=2 else 1,.88,-.48)
		for z in [-3.78,3.76]: w.route.beacon(w,c+Vector3(5.27*s,0,z))
		w.finish=w.Finish.WOOD
		w.box(c+Vector3(1.85*s,1.99,-4.04),Vector3(.26,4.12,.26),w.RED)
		w.lamp(c+Vector3(1.36*s,3.17,-4.04))
		for j in 7:
			w.finish=w.Finish.ROOF
			w.box(c+Vector3(.43*j*s,4.12+.012*j*j,-4.04),Vector3(.49,.24,1.02),w.TILE)
	w.finish=w.Finish.WOOD
	w.box(c+Vector3(0,3.81,-4.04),Vector3(5.5,.2,.29),w.RED)
	w.panel(c+Vector3(0,3.68,-3.86),1.14,.62,w.Finish.ORNAMENT)
	for i in 23:
		var p:=c+Vector3(-15.+1.38*i,-.88,w.r(-10.,-6.6))
		w.finish=w.Finish.ROCK
		w.gem(p,Vector3(2,w.r(1.4,5.6),2.4),Color("497376"),9,true)
		if i%2==0: w.tree(p.x,p.z-.2,w.r(5.,9.),1 if i%4 else 3,.89)
	# Broken basalt arches surround the excavated terrace.
	for j in 21:
		var angle:=PI*j/20.
		var ledge:=c+Vector3(9.*cos(angle),.19,-6.4*sin(angle)-.7)
		w.finish=w.Finish.ROCK
		w.gem(ledge,Vector3(1.7,w.r(3.1,6.8),1.8),Color("435863"),8,true)
		w.gem(ledge+U*3.8,Vector3(1.94,w.r(.6,1.22),1.46),Color("364c59"),7,true)
	w.finish=w.Finish.WOOD
	w.gem(Story.OLD+Vector3(.56,.29,.12),Vector3(.34,.34,.34),w.WOOD,12)
	w.barrier(Story.OLD+U*.69,Vector3(.48,1.38,.48))
	for j in 9:
		var v:=Vector3.RIGHT.rotated(U,j*2.4)
		w.beam(Story.OLD+Vector3(.56,.48,.12),Story.OLD+Vector3(.56,.81,.12)+v*.32,.064,.065,w.JADE)
	for p in Story.STONES: pedestal(w,Story.SECRET+p)
	pedestal(w,Story.COURT)
	w.flush("MirrorShrine")
	var a:=c+Vector3(-22,-.61,-19)
	var b:=a+Vector3.RIGHT*44.
	w.quad(a,b,b+Vector3.BACK*36.,a+Vector3.BACK*36.,Color.WHITE)
	var mat=w.shader("water")
	mat.set_shader_parameter("stones",preload("res://art/tiles/slate.png"))
	w.flush("MirrorLake",mat,false)

func render(s,g) -> void:
	var story=g.story
	if story.inside:
		s.glyph(Story.EXIT+U*.05,.87,g.t*.3,s.JADE,.8)
		for i in 3:
			var p: Vector3=Story.SECRET+Story.STONES[i]+U*.8
			var tint: Color=s.JADE if story.flags.relic or i<story.sequence else s.AMBER
			s.glyph(p,.39,g.t*.45,tint,.82)
			s.ring(p+U*(.28+.085*sin(g.t*2+i)),.22,.156,tint)
	else:
		if story.flags.member and not g.trial.active and g.hero.distance_to(Story.TRACE)<9.:
			s.glyph(Story.TRACE+U*.074,.94,g.t*.35,s.JADE if story.route>=0 else s.AMBER,.87)
		if g.hero.distance_to(Story.GATE)<5. and g.hero.y< -1.:
			s.glyph(Story.GATE+U*.055,.72,g.t*.47,s.JADE,.88)
		if g.hero.distance_to(Story.COURT)<8.:
			var p:=Story.COURT+U*.83
			s.glyph(p,.39,g.t*.49,s.AMBER if story.flags.lamp else s.JADE,.83)
			if story.flags.lamp:
				for i in 5:
					s.ring(p+U*(i*.085),.18-.028*i,.1,s.AMBER)
