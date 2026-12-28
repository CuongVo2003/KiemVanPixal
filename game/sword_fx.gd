extends Node3D
# Geometry is in world units. The red warning and blade tracks rotate with the attack.
var mesh := ImmediateMesh.new()
var warning := MeshInstance3D.new()
var flash := OmniLight3D.new()
var plain := StandardMaterial3D.new()
var lit := StandardMaterial3D.new()
const U=Vector3.UP
const JADE=Color("48ffe0")
const AMBER=Color("ffb449")

var circle: Array[Vector3]=[]

func _ready():
	for i in 65:
		var angle:=TAU*i/64.
		circle.append(Vector3(cos(angle),0,sin(angle)))
	var model=MeshInstance3D.new()
	model.mesh=mesh
	model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(model)
	for mat in [plain,lit]:
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.vertex_color_use_as_albedo=true
		mat.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
	lit.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	lit.render_priority=3
	warning.mesh=PlaneMesh.new()
	warning.material_override=ShaderMaterial.new()
	warning.material_override.shader=preload("res://game/warning.gdshader")
	warning.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	warning.visible=false
	add_child(warning)
	flash.omni_range=3.7
	flash.visible=false
	add_child(flash)

func vertex(p:Vector3,c:Color):
	mesh.surface_set_color(c)
	mesh.surface_add_vertex(p)

func ring(p:Vector3,radius:float,width:float,col:Color):
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,plain)
	var step_size:=4 if radius<.4 else (2 if radius<1.45 else 1)
	var inner:=maxf(0.,radius-width)
	var fade:=Color(col,0.)
	for i in range(0,65,step_size):
		var radial:=circle[i]
		vertex(p+radial*radius,col)
		vertex(p+radial*inner,fade)
	mesh.surface_end()

func ribbon(center:Vector3,axis:Vector3,radius:float,phase:float,tint:Color,angle:float,tilt:float,width:float,arc:float,alpha:float):
	# Three strips share a cutting edge and taper to both ends.
	var side=axis.cross(U)
	for layer in 3:
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,lit)
		for i in 49:
			var u=i/48.
			var a=lerpf(-arc,arc,u)+angle
			var rad=axis*cos(a)+side*sin(a)
			var tail=pow(maxf(0.,sin(PI*u)),.72)
			var edge=center+rad*(radius+.035*layer)+U*(tilt*sin(a))
			var w=width*tail*[1.85,.93,.19][layer]
			var color=Color.WHITE if layer==2 else tint
			var power=alpha*tail*(1.-phase*phase)*[.27,.84,1.][layer]
			vertex(edge,Color(color,power))
			vertex(edge-rad*w-U*w*.31,Color(color,power*(.72 if layer==2 else .02)))
		mesh.surface_end()

func show_warning(g):
	warning.visible=g.ai=="windup"
	if not warning.visible: return
	var start=g.enemy
	var end=g.limit_wolf(start+g.aim*g.LEAP_SPAN)
	var delta=end-start
	var length=delta.length()
	warning.mesh.size=Vector2(length+2.8,2.8)
	warning.position=(start+end)*.5+U*.074
	warning.rotation.y=-atan2(delta.z,delta.x)
	warning.material_override.set_shader_parameter("distance_run",length)
	warning.material_override.set_shader_parameter("progress",clampf(1.-g.timer/g.warning_time,0.,1.))

func disk(center: Vector3,radius: float,progress: float,tint: Color):
	var p:=center+U*.08
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,plain)
	var rim:=Color(tint,.28+.16*progress)
	var core:=Color(tint,.1)
	for i in range(0,65,2 if radius<1.45 else 1):
		vertex(p,core)
		vertex(p+circle[i]*radius,rim)
	mesh.surface_end()
	ring(p+U*.01,radius,.09,Color(tint,.96))
	ring(p+U*.012,radius*maxf(.06,progress),.05,Color("ffe8ab"))

func glyph(center: Vector3,radius: float,angle: float,tint: Color,alpha: float):
	ring(center,radius,.068,Color(tint,alpha))
	ring(center,radius*.78,.027,Color(tint,alpha*.82))
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,lit)
	for i in 8:
		var v:=Vector3.RIGHT.rotated(U,angle+TAU*i/8.)
		var side:=v.cross(U)
		vertex(center+v*radius*1.13,Color(tint,alpha))
		vertex(center+v*radius*.82+side*.09,Color(tint,alpha*.67))
		vertex(center+v*radius*.82-side*.09,Color(tint,alpha*.67))
	mesh.surface_end()

func missile(e,age: float,tint: Color):
	var distance_run:=age*18.
	if age<0. or distance_run>e.reach: return
	var side: Vector3=e.dir.cross(U)
	var p: Vector3=e.pos+U*.88+e.dir*distance_run+side*e.lane*.26
	if e.value==0:
		var h:=U*.07
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,lit)
		vertex(p-e.dir*1.48,Color(tint,0.))
		vertex(p-e.dir*.68+h,Color(tint,.85))
		vertex(p-e.dir*.68-h,Color(tint,.85))
		vertex(p-e.dir*.16+h*.5,Color.WHITE)
		vertex(p-e.dir*.16-h*.5,Color.WHITE)
		vertex(p,Color.WHITE)
		mesh.surface_end()
		ring(p-e.dir*.75,.16,.06,AMBER)
	else:
		ribbon(p-e.dir*.46,e.dir,.5,.18,tint,0.,.34,.21,1.16,.9)
		ring(p,.24,.16,Color(tint,.89))

# Draw the nearby collectables together in one surface.
func herbs(g) -> void:
	var path=g.pathway
	var drawing:=false
	var stem:=Color("60ab73")
	var tip:=Color("b9ffb4")
	for i in path.GARDEN.size():
		var p: Vector3=path.GARDEN[i]
		if path.respawn[i]>0. or g.hero.distance_squared_to(p)>100.: continue
		if not drawing:
			mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,plain)
			drawing=true
		var sway: float=.038*sin(g.t*2.2+i)
		for j in 7:
			var dir:=Vector3.RIGHT.rotated(U,j*2.4)
			var side:=dir.cross(U)*.049
			var mid:=p+dir*.13+U*.16
			var top:=mid+dir*(.07+.023*(j%3))+U*(.06+.075*(j%3))+Vector3.RIGHT*sway
			vertex(p,stem)
			vertex(mid-side,stem)
			vertex(mid+side,tip)
			vertex(mid-side,stem)
			vertex(top,tip)
			vertex(mid+side,tip)
		var flower:=p+U*(.49+sway)+Vector3.RIGHT*sway
		var gold:=Color("ffe59b")
		for j in 4:
			var v:=Vector3.RIGHT.rotated(Vector3.FORWARD,j*PI*.5)
			var edge:=v.cross(Vector3.FORWARD)*.036
			vertex(flower+edge,gold)
			vertex(flower-edge,gold)
			vertex(flower+v*(.13 if j%2 else .077),Color.WHITE)
	if drawing: mesh.surface_end()

func meditation(g) -> void:
	var path=g.pathway
	var p: Vector3=g.hero+U*.07
	var u: float=path.phase
	var tone: Color=AMBER if path.breaking else JADE
	if path.aligned: tone=Color("deffbf")
	var radius:=1.06+.16*sin(PI*u)
	glyph(p,radius,path.elapsed*.37,tone,.75)
	ring(p+U*.018,1.56-u*1.24,.07,Color(tone,.76))
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,lit)
	for i in 28:
		var t: float=fposmod(u+i*.618,1.)
		var radial:=Vector3.RIGHT.rotated(U,i*2.4+t*1.53)
		var v:=p+radial*lerpf(1.87,.28,t)+U*(.19+.84*t+.15*sin(i*4.+t*PI))
		var size:=sin(PI*t)*(.047 if path.breaking else .032)
		vertex(v+U*size*2.,Color(tone,.98))
		vertex(v+Vector3.RIGHT*size,Color(tone,.68))
		vertex(v-U*size-radial*size*3.,Color(tone,0.))
	mesh.surface_end()
	if g.feedback:
		flash.visible=true
		flash.position=p+U*.94
		flash.light_color=tone
		flash.light_energy=.36+.46*sin(u*PI)+path.pulse*1.55

func refresh(g):
	mesh.clear_surfaces()
	show_warning(g)
	flash.visible=false
	herbs(g)
	if g.campaign: g.village.markers(self,g)
	else: g.village.mirror_pool.render(self,g)
	if g.pathway.sitting: meditation(g)
	if g.arts.guarding:
		ribbon(g.hero+U*.78,g.facing,.93,.13,JADE,0.,.5,.095,1.12,.65)
	if g.arts.ward>0. or g.arts.avatar>0.:
		glyph(g.hero+U*.068,1.09,g.t,JADE if g.arts.avatar>0. else AMBER,.81)
	if g.trial.active:
		if g.ai=="sigil":
			for mark in g.trial.marks:
				disk(mark,g.trial.radius,1.-g.timer/g.warning_time,Color("ff4b36"))
		for echo in g.trial.echoes:
			if echo.hp>0 and echo.warn>0.:
				disk(echo.target,1.05,1.-echo.warn/.84,Color("ff9752"))
	if g.move=="heavy" and g.elapsed<g.MOVES.heavy[1]:
		var power=g.elapsed/g.MOVES.heavy[1]
		ring(g.hero+U*.083,1.2-power*.69,.08,Color(AMBER,.86))
	if g.counter_window>0.:
		ring(g.hero+U*.07,.86+.045*sin(g.t*10.),.085,Color(JADE,.9))
	for e in g.effects:
		var phase=clampf(e.age/e.duration,0.,1.)
		var axis=e.dir
		var center=e.pos
		if e.kind=="ascend" or e.kind=="ripple":
			var major=e.kind=="ascend"
			var ink=AMBER if major else (JADE if e.value>0 else Color("ffa48a"))
			var power=1.-phase
			ring(center+U*.082,.36+sqrt(phase)*(3.14 if major else 1.08),.14,Color(ink,power))
			if major:
				glyph(center+U*.094,1.32+phase,phase*1.67,ink,power)
				for j in 3:
					ring(center+U*(.11+phase*(1.36+j)),1.14-.22*j,.106,Color(JADE,power))
				if g.feedback:
					flash.visible=true
					flash.position=center+U*1.5
					flash.light_color=ink
					flash.light_energy=2.5*power
		elif e.kind=="bolt":
			missile(e,e.age-e.delay,g.arts.TONES[e.value])
		elif e.kind=="sigil":
			var glow=g.arts.TONES[e.value]
			glyph(center+U*.095,.53+phase*1.04,phase*1.86,glow,1.-phase)
			if g.feedback and e.age<.25:
				flash.position=center+U*.95
				flash.light_color=glow
				flash.light_energy=1.4*(1.-phase)
				flash.visible=true
		elif e.kind=="eruption":
			ring(center+U*.095,e.value,.28,Color(AMBER,1.-phase))
			for j in 4:
				ring(center+U*(.09+phase*j*.85),e.value*(1.-j*.17),.16,Color(Color("ff7755"),1.-phase))
		elif e.kind in ["punch","kick","palm","block","parry"]:
			var h=.98 if e.kind=="kick" else .78
			var reach=1.05+phase*.45
			if e.kind=="palm": reach+=phase*1.65
			ribbon(center+U*h,axis,reach,phase,AMBER if e.kind in ["punch","kick"] else JADE,0.,.48,.21,1.37 if e.kind!="punch" else .46,.93)
		elif e.kind in ["light","heavy","counter","skill"]:
			var tint=JADE
			var loc=center+U*.82
			if e.kind=="skill":
				var reach=e.get("reach",g.MOVES.skill[3])
				if reach<g.MOVES.skill[3] and g.wave_distance(e.age)>reach: continue
				loc+=axis*g.wave_distance(e.age)
				ribbon(loc-axis*.93,axis,1.14,phase,JADE,0,.18,.54,1.42,1.)
				ribbon(loc-axis*.99+U*.17,axis,1.15,phase,Color("78cfff"),0,-.23,.24,1.32,.74)
			else:
				var heavy=e.kind!="light"
				var sign_arc=-1. if e.value==2 else 1.
				var spin=heavy or e.value==3
				tint=AMBER if heavy else JADE
				var a=sign_arc*(phase-.32)*1.7
				var reach=g.MOVES[e.kind][3]
				ribbon(loc,axis,reach*(.68+.19*phase),phase,tint,a,sign_arc*.43,.43 if spin else .31,1.91 if spin else 1.28,1.)
				if spin:
					ribbon(loc,axis,reach*.71,phase,Color("ffdfab"),a,-.51,.22,1.57,.74)
			flash.position=loc+axis*.58
			flash.light_color=tint
			flash.light_energy=1.8*pow(1.-phase,2.)
			flash.visible=g.feedback
		elif e.kind=="impact" or e.kind=="burst":
			ring(center+U*.075,(.36+phase*1.24)*(1.6 if e.kind=="burst" else 1.),.08,Color(AMBER,.95*(1.-phase)))