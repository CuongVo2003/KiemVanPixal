extends RefCounted
## Lighting and lens for the diorama. No gameplay state is advanced here.
var lens: ShaderMaterial
var grade: ShaderMaterial
var atmosphere: Environment
var field: MeshInstance3D
var sun: DirectionalLight3D
var band:=Vector2.ZERO
var enabled:=true

func install(host: Node3D, camera: Camera3D) -> void:
	var sky_light:=WorldEnvironment.new()
	sky_light.name="Atmosphere"
	atmosphere=Environment.new()
	atmosphere.background_mode=Environment.BG_CANVAS
	atmosphere.background_canvas_max_layer=-2
	atmosphere.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	atmosphere.ambient_light_color=Color("98bcc7")
	atmosphere.ambient_light_energy=.51
	atmosphere.fog_enabled=true
	atmosphere.fog_mode=Environment.FOG_MODE_DEPTH
	atmosphere.fog_depth_curve=1.52
	atmosphere.fog_light_color=Color("afd3cc")
	atmosphere.fog_density=.58
	sky_light.environment=atmosphere
	host.add_child(sky_light)

	sun=DirectionalLight3D.new()
	sun.name="AfternoonSun"
	sun.rotation_degrees=Vector3(-36,-58,0)
	sun.light_color=Color("ffe1b5")
	sun.light_energy=1.075
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=43.
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_blend_splits=true
	sun.shadow_bias=.037
	sun.shadow_normal_bias=.86
	host.add_child(sun)
	install_motes(host)

	# Opaque geometry is copied by Godot before transparent sprites and VFX.
	# A single quad receives that copy. Its priority leaves even the foot
	# shadows, which are transparent, above the lens treatment.
	lens=ShaderMaterial.new()
	lens.shader=preload("res://game/depth_field.gdshader")
	lens.render_priority=-120
	var quad:=QuadMesh.new()
	quad.size=Vector2(2.,2.)
	field=MeshInstance3D.new()
	field.name="DioramaDepth"
	field.mesh=quad
	field.material_override=lens
	field.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	field.extra_cull_margin=32.
	field.position=Vector3.FORWARD
	camera.add_child(field)

	var overlay:=CanvasLayer.new()
	overlay.name="ColourGrade"
	overlay.layer=1
	var rect:=ColorRect.new()
	rect.size=Vector2(1920,1080)
	rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
	grade=ShaderMaterial.new()
	grade.shader=preload("res://game/vignette.gdshader")
	rect.material=grade
	overlay.add_child(rect)
	host.add_child(overlay)

func install_motes(host: Node3D) -> void:
	# Local random sequence leaves the map, animation and combat RNG untouched.
	var rng:=RandomNumberGenerator.new()
	rng.seed=600
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=QuadMesh.new()
	batch.instance_count=172
	var centers: Array[Vector3]=[Vector3(-6.,1.8,-1.),Vector3(2.9,.35,1.),Vector3(9.7,2.2,-2.),Vector3(4.3,3.4,-11.75)]
	for i in batch.instance_count:
		var center:=centers[i%centers.size()]
		var offset:=Vector3(rng.randf_range(-4.,4.),rng.randf_range(-1.25,2.05),rng.randf_range(-2.75,2.75))
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,center+offset))
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1.))
	var motes:=MultiMeshInstance3D.new()
	motes.name="SunMotes"
	motes.multimesh=batch
	var material:=ShaderMaterial.new()
	material.shader=preload("res://game/sun_motes.gdshader")
	motes.material_override=material
	motes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	motes.extra_cull_margin=.65
	host.add_child(motes)

func toggle() -> void:
	enabled=not enabled
	field.visible=enabled

func update(camera: Camera3D, player: Vector3, enemy: Vector3, fighting: bool, dt: float) -> void:
	var forward: Vector3=-camera.global_basis.z
	var distance:=forward.dot(player+Vector3.UP*.82-camera.global_position)
	var other:=distance
	if fighting:
		other=forward.dot(enemy+Vector3.UP*.72-camera.global_position)
	var target:=Vector2(minf(distance,other)-1.22,maxf(distance,other)+1.35)
	# Widen immediately when turning toward an enemy, recover gradually.
	if dt<=0. or band==Vector2.ZERO:
		band=target
	else:
		band=band.lerp(target,1.-exp(-dt*5.))
		band.x=minf(band.x,target.x)
		band.y=maxf(band.y,target.y)
	lens.set_shader_parameter("sharp_depth",band)
	lens.set_shader_parameter("sun_axis",sun.global_basis.z)
	# Tune focus falloff to the world size of one pixel, even while dollying.
	var half_span:=maxf(1.,distance)*tan(deg_to_rad(camera.fov*.5))
	lens.set_shader_parameter("spread",clampf(5.2/half_span,.62,1.1))
	var shade: float=(1.-smoothstep(-1.9,-.1,player.y))*(1.-smoothstep(1.,3.,absf(player.z)))
	grade.set_shader_parameter("shelter",shade)
	grade.set_shader_parameter("battle",1. if fighting else 0.)
