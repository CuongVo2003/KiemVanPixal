extends Node3D
# Batch opaque primitives into a single static surface per district.
enum Finish { WOOD, ROOF, PLASTER, ROCK, DOOR, SCREEN, ORNAMENT, BRICK, BRONZE, LAMP, BAMBOO, PETAL, PLANK, PAVING, TREAD }
var finish=Finish.WOOD
var uv := PackedVector2Array()
var ids := PackedVector2Array()
var built_material: ShaderMaterial
var verts := PackedVector3Array()
var shades := PackedColorArray()
var normals := PackedVector3Array()
var origin := Vector3.ZERO
var axes := Basis.IDENTITY
var seedgen := RandomNumberGenerator.new()

func r(a:float,b:float)->float:
	return seedgen.randf_range(a,b)

func tri(a:Vector3,b:Vector3,c:Vector3,col:Color,ua:=Vector2.ZERO,ub:=Vector2.ZERO,uc:=Vector2.ZERO):
	uv.append(ua)
	uv.append(ub)
	uv.append(uc)
	var tag=Vector2(finish,0)
	ids.append(tag)
	ids.append(tag)
	ids.append(tag)
	var normal = axes * (c-a).cross(b-a).normalized()
	for v in [a,b,c]:
		verts.append(origin+axes*v)
		shades.append(col)
		normals.append(normal)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color):
	var w=a.distance_to(b)
	var h=a.distance_to(d)
	var shift=Vector2(.65*(a.x+.73*a.z),.31*(a.y+a.x))
	var x=Vector2(w,0.)
	var y=Vector2(0.,h)
	if h>w:
		x=Vector2(0.,w)
		y=Vector2(h,0.)
	tri(a,b,c,tint,shift,shift+x,shift+x+y)
	tri(a,c,d,tint,shift,shift+x+y,shift+y)

func panel(p:Vector3,w:float,h:float,kind:int,repeats:=Vector2.ONE):
	# The facade's local +Z face and its image share a single wood frame.
	var last=finish
	finish=kind
	var right=Vector3.RIGHT*w*.5
	var top=Vector3.UP*h*.5
	var a=p+right-top
	var b=p-right-top
	var c=p-right+top
	var d=p+right+top
	tri(a,b,c,Color.WHITE,repeats,Vector2(0,repeats.y),Vector2.ZERO)
	tri(a,c,d,Color.WHITE,repeats,Vector2.ZERO,Vector2(repeats.x,0))
	finish=last

func box(center:Vector3,size:Vector3,tint:Color,rot:=Basis.IDENTITY):
	var x = rot.x * size.x * .5
	var y = rot.y * size.y * .5
	var z = rot.z * size.z * .5
	var a = center-x-y-z
	var b = center+x-y-z
	var c = center+x-y+z
	var d = center-x-y+z
	var h = 2*y
	quad(a,d,c,b,tint)
	quad(a+h,b+h,c+h,d+h,tint)
	quad(a,b,b+h,a+h,tint)
	quad(b,c,c+h,b+h,tint)
	quad(c,d,d+h,c+h,tint)
	quad(d,a,a+h,d+h,tint)

func beam(a:Vector3,b:Vector3,w:float,h:float,tint:Color):
	var axis = (b-a).normalized()
	var up = Vector3.UP if absf(axis.y)<.99 else Vector3.FORWARD
	var side = up.cross(axis).normalized()
	box((b+a)*.5,Vector3(w,h,a.distance_to(b)+.01),tint,Basis(side,axis.cross(side),axis))

func gem(center:Vector3,rad:Vector3,col:Color,n:=7,irregular:=false):
	var first=verts.size()
	var tiers = []
	for j in 4:
		var ring = []
		var s = [.66,1.0,.83,.44][j]
		for i in n:
			var a = TAU*i/n+j*.15
			var pt = Vector3(cos(a)*s,[-.95,-.23,.52,.9][j],sin(a)*s)
			ring.append(center+pt*rad*(r(.76,1.22) if irregular else 1.0))
		tiers.append(ring)
	for i in n:
		var k=(i+1)%n
		for j in 3:
			quad(tiers[j][i],tiers[j][k],tiers[j+1][k],tiers[j+1][i],col)
		tri(tiers[3][i],tiers[3][k],center+Vector3.UP*rad.y,col.lightened(.04))
		tri(tiers[0][k],tiers[0][i],center-Vector3.UP*rad.y,col)

	# Spatially soften the normals of individual rocks while retaining their silhouettes.
	if irregular and finish==Finish.ROCK:
		for i in range(first,verts.size()):
			var outward=((verts[i]-center)/(rad*rad)).normalized()
			normals[i]=normals[i].lerp(outward,.78).normalized()

func flush(label:String,material:Material=null,cast:=true):
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=verts
	a[Mesh.ARRAY_COLOR]=shades
	a[Mesh.ARRAY_NORMAL]=normals
	if uv.size()==verts.size():
		a[Mesh.ARRAY_TEX_UV]=uv
		a[Mesh.ARRAY_TEX_UV2]=ids
	var item=MeshInstance3D.new()
	item.name=label
	item.mesh=ArrayMesh.new()
	item.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	if material==null:
		if not built_material:
			built_material=ShaderMaterial.new()
			built_material.shader=preload("res://game/surfaces.gdshader")
			for key in ["timber","tile","lime","slate","door","lattice","cloud","masonry","paving"]:
				built_material.set_shader_parameter(key,load("res://art/tiles/%s.png"%key))
		material=built_material
	item.material_override=material
	if not cast: item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	uv.clear()
	ids.clear()
	finish=Finish.WOOD
	verts.clear()
	normals.clear()
	shades.clear()
	return item