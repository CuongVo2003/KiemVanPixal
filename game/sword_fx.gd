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

func _ready():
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
	for i in 65:
		var a=TAU*i/64.
		var radial=Vector3(cos(a),0,sin(a))
		vertex(p+radial*radius,col)
		vertex(p+radial*(radius-width),Color(col,0.))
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
	warning.position=g.point((start+end)*.5)+U*.074
	warning.rotation.y=-delta.angle()
	warning.material_override.set_shader_parameter("distance_run",length)
	warning.material_override.set_shader_parameter("progress",clampf(1.-g.timer/g.warning_time,0.,1.))

func refresh(g):
	mesh.clear_surfaces()
	show_warning(g)
	flash.visible=false
	if g.move=="heavy" and g.elapsed<g.MOVES.heavy[1]:
		var power=g.elapsed/g.MOVES.heavy[1]
		ring(g.point(g.hero)+U*.083,1.2-power*.69,.08,Color(AMBER,.86))
	if g.counter_window>0.:
		ring(g.point(g.hero)+U*.07,.86+.045*sin(g.t*10.),.085,Color(JADE,.9))
	for e in g.effects:
		var phase=clampf(e.age/e.duration,0.,1.)
		var axis=Vector3(e.dir.x,0,e.dir.y)
		var center=g.point(e.pos)
		if e.kind in ["light","heavy","counter","skill"]:
			var tint=JADE
			var loc=center+U*.82
			if e.kind=="skill":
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