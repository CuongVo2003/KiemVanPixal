extends "res://game/world.gd"
## Reuse mesh, material, foliage and house builders only. Never call Sandbox.build().
@export var region_id: String
@export var title: String
@export var encounter := ""
@export var arena := Rect2()
@export var indoor := false
@export var spawns: Dictionary
@export var exits: Dictionary
@export var residents: Dictionary
@export var plants: Dictionary
@export var signs: Dictionary
@export var walkable: Array[Rect2]

func build() -> void:
	seedgen.seed=91805
	obstacles.name="Walls"
	obstacles.collision_layer=Motor.SOLID_LAYER
	obstacles.collision_mask=0
	add_child(obstacles)
	assemble()
	var ao:=ImageTexture.create_from_image(terrace_ao)
	built_material.set_shader_parameter("terrace_contacts",ao)
	if bank_material:
		bank_material.set_shader_parameter("contacts",ImageTexture.create_from_image(occlusion))
		bank_material.set_shader_parameter("terrace_contacts",ao)
	for at in residents.values():
		var body:=StaticBody3D.new()
		body.collision_layer=Motor.NPC_LAYER
		body.collision_mask=0
		body.add_child(Motor.capsule(.33,1.55))
		body.position=at
		add_child(body)

func assemble() -> void: pass

func basket_prop(p:Vector3,repaired:bool):
	finish=Finish.WOOD
	for i in 9:
		var radius:=.39+i*.008
		gem(p+U*(.07+i*.082),Vector3(radius,.074,radius),Color("a97338").lightened(.15*(i%2)),12)
	for i in 30:
		gem(p+Vector3(r(-.31,.31),r(.77,.92),r(-.31,.31)),Vector3(.122,.11,.14),JADE.lightened(r(.03,.31)),5)
	for side in [-1,1]:
		var a:=p+Vector3(.19*side,.7,.4)
		var b:=a+Vector3(.09*side,-.27,.19)
		beam(a,b,.095,.06,RED)
		if repaired or side<0:
			beam(b,a-U*.48,.095,.06,RED)
			gem(b,Vector3(.075,.068,.068),Color("f7d484"),7)
	return flush("MendedBasket" if repaired else "LostBasket")

func woven_loop(p:Vector3,strap:bool):
	finish=Finish.WOOD
	for j in (1 if strap else 3):
		var center:=p+U*(.08+.074*j)
		for i in 18:
			var a:=TAU*i/18.
			var b:=TAU*(i+1)/18.
			var start:=center+Vector3(.39*cos(a),0,.25*sin(a))
			var end:=center+Vector3(.39*cos(b),0,.25*sin(b))
			beam(start,end,.116,.083,RED if strap else Color("f4c26f").darkened(.16*(i%2)))
	box(p+Vector3(.36,.14,0),Vector3(.18,.25,.18),Color("ffdb72") if strap else RED)
	gem(p+U*.43,Vector3(.058,.17,.058),Color("fff2b0"),5)


func can_stand(at: Vector3) -> bool:
	if not at.is_finite() or absf(at.y)>.16: return false
	var xz:=Vector2(at.x,at.z)
	var on_floor:=false
	for rect in walkable:
		if rect.has_point(xz): on_floor=true
	if not on_floor: return false
	for pos in residents.values():
		if xz.distance_to(Vector2(pos.x,pos.z))<.61: return false
	for col in obstacles.get_children():
		var d: Vector3=(col.position-at).abs()-col.shape.size*.5
		if Vector2(maxf(0,d.x),maxf(0,d.z)).length()<.284: return false
	return true

func slab(x: float,z: float,w: float,d: float) -> void:
	var shape:=BoxShape3D.new()
	shape.size=Vector3(w,.32,d)
	floor_surface("WalkingSurface",shape)
	get_child(-1).position=Vector3(x,-.16,z)

func fence(x: float,z: float,w: float,d: float) -> void:
	barrier(Vector3(x,1,z),Vector3(w,3,d))

func light(at: Vector3,radius:float,power:float,tint:=Color("ffbd76")) -> void:
	var point:=OmniLight3D.new()
	point.position=at
	point.light_color=tint
	point.light_energy=power
	point.omni_range=radius
	add_child(point)

func project_feet(at: Vector3, grounded: bool) -> void:
	var foot:=Vector4(at.x,at.y,at.z,1. if grounded else 0.)
	if bank_material: bank_material.set_shader_parameter("hero_foot",foot)
	built_material.set_shader_parameter("hero_foot",foot)

func plant_clusters(stands: Array) -> void:
	for kind in 4:
		var group=MultiMeshInstance3D.new()
		var tex=load("res://art/tiles/plant%d.png"%kind)
		var mat=shader("leaves")
		mat.set_shader_parameter("plant",tex)
		mat.set_shader_parameter("sway",[.026,.078,.018,0.][kind])
		var card=QuadMesh.new()
		card.size=Vector2(1.,float(tex.get_height())/tex.get_width())
		card.center_offset.y=card.size.y*.5
		group.material_override=mat
		var batch=MultiMesh.new()
		batch.mesh=card
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.use_colors=true
		batch.instance_count=stands[kind].size()
		for i in batch.instance_count:
			var pt=stands[kind][i]
			var pos=Vector3(pt.x,pt.y,pt.z)
			var w=pt.w
			var b=Basis(Vector3.RIGHT,deg_to_rad(-18.)).scaled(Vector3(w,w,w))
			batch.set_instance_transform(i,Transform3D(b,pos))
			batch.set_instance_color(i,Color(r(.65,.91),r(.79,1.),r(.77,.95),float(i%2)))
			shade_at(pos,.65*w,.35*w,.92)
		group.multimesh=batch
		add_child(group)
