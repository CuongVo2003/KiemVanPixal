extends "res://game/geometry.gd"
const WOOD=Color("804437")
const DARK=Color("492932")
const TILE=Color("294555")
const GOLD=Color("eaaa55")
const JADE=Color("36827a")
const RED=Color("98372b")
const STONE=Color("969688")
const U=Vector3.UP
const Motor=preload("res://game/character_motor.gd")
const BRIDGE_START := 0.2
const PLANK_LENGTH := 0.2
const PLANKS := 28
const RAIL_Z := 1.22
const BRIDGE_END := BRIDGE_START + PLANK_LENGTH * PLANKS
var obstacles := StaticBody3D.new()
var mirror_pool=preload("res://game/mirror_pool.gd").new()
var ridge=preload("res://game/ridge.gd").new()
var route = preload("res://game/river_walk.gd").new()
var bridge_material: ShaderMaterial

static func stream(z):
	return 3.0+.58*sin(z*.63)

static func deck(x):
	return maxf(0,.49-.065*(x-3)*(x-3))

func floor_surface(label: String, shape: Shape3D) -> void:
	var ground := StaticBody3D.new()
	ground.name = label
	ground.collision_layer = Motor.FLOOR_LAYER
	ground.collision_mask = 0
	var collider := CollisionShape3D.new()
	collider.shape = shape
	ground.add_child(collider)
	add_child(ground)

func barrier(center: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = center
	obstacles.add_child(collider)

func boundaries() -> void:
	obstacles.name = "RoadEdges"
	obstacles.collision_layer = Motor.SOLID_LAYER
	obstacles.collision_mask = 0
	add_child(obstacles)
	# Outer edges of the playable district and the market frontage.
	barrier(Vector3(-12.8,1,0), Vector3(.2,3,10))
	barrier(Vector3(15.85,1,0), Vector3(.2,3,10))
	barrier(Vector3(-8.,1,-3.62), Vector3(11.3,3,.2))
	barrier(Vector3(-5.1,1,-3.2), Vector3(5.5,3,1.16))
	barrier(Vector3(-9.55,1,4.3), Vector3(7,3,.2))
	barrier(Vector3(6.31,1,-3.62), Vector3(1.22,3,.2))
	barrier(Vector3(12.62,1,-3.62), Vector3(6.56,3,.2))
	barrier(Vector3(10.8,1,4.3), Vector3(10.2,3,.2))
	for side in [-1,1]:
		barrier(Vector3(BRIDGE_END,.6,side*(RAIL_Z+1.75)), Vector3(.12,2.4,3.5))
		var end_z=3.25 if side==1 else 2.55
		barrier(Vector3(BRIDGE_START,.6,side*(RAIL_Z+end_z)*.5),Vector3(.12,2.4,end_z-RAIL_Z))
		barrier(Vector3((BRIDGE_START+BRIDGE_END)*.5,.61,side*RAIL_Z),
			Vector3(BRIDGE_END-BRIDGE_START,1.32,.11))
	route.boundaries(self)

func frame_passage(at: Vector3, camera: Camera3D) -> void:
	# Only the bridge superstructure can fade. It remains solid and casts shadows.
	var cut := (1.-smoothstep(-1.55,-.25,at.y)) * (1.-smoothstep(1.1,2.2,at.z))
	bridge_material.set_shader_parameter("reveal",cut)
	if cut>0:
		var center=camera.unproject_position(at+camera.basis.y*.84)
		bridge_material.set_shader_parameter("focus_uv",center/get_viewport().get_visible_rect().size)

func shader(file):
	var m=ShaderMaterial.new()
	m.shader=load("res://game/"+file+".gdshader")
	return m

# One soft occlusion field for fixed objects. Coordinates match meadow.gdshader.
const DENSITY=16
var occlusion=Image.create(44*DENSITY,24*DENSITY,false,Image.FORMAT_R8)
var bank_material: ShaderMaterial
# Independent contact intensities for basin, village and upper terraces.
# This second field extends north past the waterfall. Preserve the original
# bank map and its UV coordinates for the road and market.
var terrace_ao:=Image.create(44*DENSITY,32*DENSITY,false,Image.FORMAT_RGB8)

func terrace_contact(p: Vector3,rx: float,rz: float,strength:=.68) -> void:
	var cx: float=(p.x+20.)*DENSITY
	var cz: float=(p.z+20.)*DENSITY
	var layer:=0 if p.y< -1.08 else (2 if p.y>.9 else 1)
	var sx:=maxf(1.,rx*DENSITY)
	var sz:=maxf(1.,rz*DENSITY)
	for z in range(maxi(0,floori(cz-sz)),mini(terrace_ao.get_height(),ceili(cz+sz))):
		var dz: float=(z+.5-cz)/sz
		for x in range(maxi(0,floori(cx-sx)),mini(terrace_ao.get_width(),ceili(cx+sx))):
			var dx: float=(x+.5-cx)/sx
			var f:=maxf(0.,1.-dx*dx-dz*dz)
			if f<=0.: continue
			var col:=terrace_ao.get_pixel(x,z)
			col[layer]+=(1.-col[layer])*strength*f*f
			terrace_ao.set_pixel(x,z,col)

func project_feet(at: Vector3,grounded: bool) -> void:
	var foot:=Vector4(at.x,at.y,at.z,1. if grounded else 0.)
	bank_material.set_shader_parameter("hero_foot",foot)
	built_material.set_shader_parameter("hero_foot",foot)
	bridge_material.set_shader_parameter("hero_foot",foot)

func shade_at(p:Vector3,sx:float,sz:float,weight:=.84):
	if absf(p.y)>.25:
		terrace_contact(p,sx,sz,weight)
		return
	var cx=(p.x+20.)*DENSITY
	var cy=(p.z+12.)*DENSITY
	var rx=maxf(1.,sx*DENSITY)
	var ry=maxf(1.,sz*DENSITY)
	for iy in range(maxi(0,int(cy-ry)),mini(occlusion.get_height(),ceili(cy+ry))):
		var dy=(iy+.5-cy)/ry
		for ix in range(maxi(0,int(cx-rx)),mini(occlusion.get_width(),ceili(cx+rx))):
			var dx=(ix+.5-cx)/rx
			var k=weight*pow(maxf(0.,1.-dx*dx-dy*dy),2.)
			if k>0.:
				var old=occlusion.get_pixel(ix,iy).r
				occlusion.set_pixel(ix,iy,Color(old+(1.-old)*k,0,0))

func build():
	seedgen.seed=199706
	boundaries()
	land()
	house(Vector3(-11,0,-6.25),.22,2.35,0)
	house(Vector3(-5.05,0,-6.1),-.14,2.34,1)
	house(Vector3(-.36,route.HIGH,-15.1),-.12,1.68,2)
	house(Vector3(13.7,0,-7.4),-.26,1.92,3)
	bridge()
	for i in [-14,-13,-8,-7,6,7,8,10,11,12,15,16,17]:
		var p=Vector3(i,0,-4.7+r(-.13,.13))
		if i in [7,8]: continue
		if i<0: p.z=-3.86
		box(p+U*.46,Vector3(.1,1.,.13),WOOD)
		for h in [.34,.73]:
			beam(p+U*h,p+Vector3(1,h,0),.085,.085,DARK)
	for p in [Vector3(-7.8,0,-2.9),Vector3(.12,0,-1.65),Vector3(6,0,-1.62),Vector3(15.8,0,-3.)]:
		barrier(p+U*1.24,Vector3(.33,2.48,.33))
		shade_at(p,.74,.55)
		box(p+U*1.24,Vector3(.12,2.48,.12),DARK)
		box(p+U*2.24,Vector3(1.1,.11,.15),WOOD)
		box(p+U*.22,Vector3(.33,.47,.33),STONE)
		lamp(p+Vector3(.42,1.85,0))
	flush("Lanterns")
	woods()
	field()
	route.build(self)
	ridge.build(self)
	street()
	undergrowth()
	petals()
	mirror_pool.build(self)
	bank_material.set_shader_parameter("contacts",ImageTexture.create_from_image(occlusion))
	var baked:=ImageTexture.create_from_image(terrace_ao)
	for mat in [bank_material,built_material,bridge_material]:
		mat.set_shader_parameter("terrace_contacts",baked)

func land():
	# The west bank is cut away around the stair well. No hidden plane under the span.
	for rect in route.banks():
		var a=Vector3(rect.position.x,0,rect.position.y)
		var dx=Vector3.RIGHT*rect.size.x
		var dz=Vector3.BACK*rect.size.y
		quad(a,a+dx,a+dx+dz,a+dz,Color.WHITE)
	var dirt=shader("meadow")
	bank_material=dirt
	for key in ["earth","turf","paving","moss"]:
		dirt.set_shader_parameter(key,load("res://art/tiles/%s.png"%key))
	var banks=flush("Banks",dirt,false)
	floor_surface("BankFloor",banks.mesh.create_trimesh_shape())
	quad(Vector3(-4,route.WATER,-23),Vector3(6.8,route.WATER,-23),Vector3(6.8,route.WATER,15),Vector3(-4,route.WATER,15),Color.WHITE)
	var river=shader("water")
	river.set_shader_parameter("stones",preload("res://art/tiles/slate.png"))
	flush("Stream",river,false)

var lanterns: Array[Vector3]=[]
func lamp(p):
	lanterns.append(origin+axes*p)
	box(p+U*.23,Vector3(.032,.48,.032),DARK)
	finish=Finish.LAMP
	gem(p,Vector3(.176,.27,.176),Color("cc301d"),14)
	finish=Finish.BRONZE
	for h in [-.23,.23]:
		box(p+U*h,Vector3(.2,.058,.2),GOLD)
	for h in [-.175,.175]:
		gem(p+U*h,Vector3(.14,.013,.14),Color("f8b74c"),12)
	finish=Finish.WOOD
	box(p-U*.34,Vector3(.045,.26,.045),RED)
	box(p-U*.42,Vector3(.06,.055,.06),GOLD)

func eave(x:float,z:float,w:float,d:float,y:float,rise:float):
	var t=absf(z)/d
	return Vector3(x,y+rise*pow(1.-t,1.75)+pow(absf(x)/w,5.)*(.14+.32*t*t),z)

func roof(y,w,d,rise):
	var count=int(w*11)
	for side in [-1,1]:
		for j in 7:
			var z0=side*d*j/7.
			var z1=side*d*(j+1)/7.
			for i in count:
				var x0=w*(2.*i/count-1.)
				var x1=x0+2.*w/count
				var a=eave(x0,z0,w,d,y,rise)
				var b=eave(x1,z0,w,d,y,rise)
				var c=eave(x1,z1,w,d,y,rise)
				var f=eave(x0,z1,w,d,y,rise)
				var col=TILE.lightened(r(.0,.075))
				var uv0=Vector2(i/8.,j/7.)
				var across=Vector2(1./8.,0.)
				var down=Vector2(0.,1./7.)
				finish=Finish.ROOF
				if side==1:
					tri(a,b,c,col,uv0,uv0+across,uv0+across+down)
					tri(a,c,f,col,uv0,uv0+across+down,uv0+down)
				else:
					tri(b,a,f,col,uv0+across,uv0,uv0+down)
					tri(b,f,c,col,uv0+across,uv0+down,uv0+across+down)
				finish=Finish.WOOD
				if i%24==0: beam(a,f,.026,.042,TILE)
				if i==0 or i==count-1:
					beam(a if i==0 else b,f if i==0 else c,.13,.135,GOLD)
				if j==6:
					beam(c-U*.09,f-U*.09,.17,.18,DARK)
					beam(c,f,.12,.068,JADE)
					beam(c-U*.16,f-U*.16,.14,.027,GOLD)
					beam(f-U*.21,f-U*.21-Vector3(0,0,.48*side),.068,.082,WOOD)
					gem(c+Vector3(0,0,.056*side),Vector3(.06,.056,.056),TILE.lightened(.21),5)
			for end in [-1,1]:
				var p=eave(w*end,d*side,w,d,y,rise)
				if j==0:
					beam(p,p+Vector3(end*.26,.27,side*.24),.10,.095,GOLD)
					gem(p+Vector3(end*.26,.27,side*.24),Vector3(.066,.105,.066),GOLD)
	box(U*(y+rise),Vector3(w*2,.19,.23),TILE)
	box(U*(y+rise+.1),Vector3(w*2,.056,.24),GOLD)
	for end in [-1,1]:
		var p=Vector3(w*end,y+rise,0)
		beam(p-Vector3(end*.39,0,0),p+Vector3(end*.11,.31,0),.18,.17,TILE)
		gem(p+Vector3(end*.1,.35,0),Vector3(.086,.19,.1),GOLD)

func house(pos,angle,w,kind):
	origin=pos
	axes=Basis(U,angle)
	var d=1.42 if kind==2 else 1.86
	for j in 8:
		shade_at(pos+axes*Vector3(w*(j/3.5-1.),0,d+.12),1.46,1.17,.72)
	var plaster=[Color("edce9d"),Color("fff0c3"),Color("965840"),Color("b74028")][kind]
	finish=Finish.BRICK
	box(U*.12,Vector3(2*w+.72,.28,2*d+.56),STONE)
	finish=Finish.ROCK
	box(U*.255,Vector3(2*w+.81,.075,2*d+.65),STONE)
	for i in 3:
		box(Vector3(0,.20-i*.08,d+.4+i*.22),Vector3(w*.99,.13,.32),STONE.lightened(i*.07))
	finish=Finish.WOOD
	if kind!=2:
		finish=Finish.PLASTER
		box(U*1.52,Vector3(2*w,2.56,2*d-.7),plaster)
		finish=Finish.BRICK
		box(U*.53,Vector3(2*w+.05,.51,2*d-.62),WOOD)
		finish=Finish.WOOD
		box(Vector3(0,1.38,d-.26),Vector3(1.76,2.21,.15),DARK)
		panel(Vector3(0,1.38,d-.173),1.65,2.15,Finish.DOOR)
		for j in 3:
			box(Vector3(0,.346+j*.052,d-.154),Vector3(1.74,.032,.075),WOOD)
		for side in [-1,1]:
			var x=side*w*.61
			var p=Vector3(x,1.59,d-.34)
			box(p,Vector3(w*.52,1.28,.1),DARK)
			panel(p+Vector3(0,0,.053),w*.47,1.14,Finish.SCREEN)
			box(p+Vector3(0,-.65,.048),Vector3(w*.58,.086,.27),WOOD)
			for beam_y in [.79,2.36]:
				box(Vector3(x,beam_y,d-.28),Vector3(w*.65,.068,.15),WOOD)
			for j in range(-2,3):
				box(Vector3(x+j*w*.128,.55,d-.247),Vector3(.038,.46,.088),DARK)
	for x in [-w,-.88,.88,w]:
		for z in [-d,d]:
			box(Vector3(x,1.55,z),Vector3(.162,2.7,.162),RED if kind>=2 else WOOD)
			for h in [.37,2.51,2.72]:
				box(Vector3(x,h,z),Vector3(.25,.15,.25),DARK)
				box(Vector3(x,h+.083,z),Vector3(.255,.027,.255),GOLD)
			beam(Vector3(x,2.17,z),Vector3(x-sign(x)*.45,2.71,z),.103,.097,WOOD)
	for h in [.32,2.62,2.83]:
		box(U*h,Vector3(2*w+.38,.155,2*d+.16),DARK)
	for side in [-1,1]:
		lamp(Vector3(side*(w-.2),2.32,d+.31))
	# Painted cloud panels, relief cornices and tiered dougong beneath the roof.
	panel(Vector3(0,2.671,d+.102),2*w+.19,.245,Finish.ORNAMENT,Vector2(5,1))
	for x in [-w,-.88,.88,w]:
		for i in 3:
			box(Vector3(x,2.45+i*.105,d+.09+i*.055),Vector3(.22+i*.145,.076,.32+i*.089),[DARK,RED,JADE][i])
			box(Vector3(x,2.435+i*.105,d+.251+i*.1),Vector3(.076,.078,.049),GOLD)
		for s in [-1,1]:
			beam(Vector3(x,2.26,d+.022),Vector3(x+s*.27,2.54,d+.11),.069,.069,DARK)
	if kind==1:
		for j in 7:
			var x=(j-3)*.434
			var y=.38+(.07 if j%2==0 else 0.)
			box(Vector3(x,2.51-y*.5,d+.194),Vector3(.423,y,.052),JADE.darkened(j%2*.12))
			panel(Vector3(x,2.59-y,d+.222),.423,.144,Finish.ORNAMENT)
			for k in 4:
				box(Vector3(x+(k-1.5)*.096,2.48-y,d+.195),Vector3(.012,.06,.021),GOLD)
	if kind==2:
		box(Vector3(0,.77,0),Vector3(2.45,.13,.7),WOOD)
		for x in [-1,1]: box(Vector3(x,.51,0),Vector3(.14,.53,.46),DARK)
	roof(2.94,w+.58,d+.56,1.02 if kind!=2 else .87)
	if kind==3 or kind==0:
		finish=Finish.PLASTER
		box(U*4.12,Vector3(w*1.38,1.45,d*1.29),plaster)
		finish=Finish.WOOD
		for j in range(-3,3):
			panel(Vector3((j+.5)*w*.213,4.39,d*.647),w*.203,.77,Finish.SCREEN)
		for x in range(-3,4):
			box(Vector3(x*w*.213,4.39,d*.65),Vector3(.095,.98,.11),DARK)
		roof(4.83,w+.12,d+.08,1.05)
	flush(["Inn","Apothecary","Pavilion","Shrine"][kind])
	origin=Vector3.ZERO
	axes=Basis.IDENTITY

func bridge():
	for x0 in [.52,5.48]: shade_at(Vector3(x0,0,0),1.24,1.94,.86)
	var faces := PackedVector3Array()
	for i in PLANKS:
		var x=BRIDGE_START+i*PLANK_LENGTH
		var h=deck(x)
		var h2=deck(x+PLANK_LENGTH)
		# Continuous walking surface across the seams between visible planks.
		var a=Vector3(x,h,-RAIL_Z)
		var b=Vector3(x+PLANK_LENGTH,h2,-RAIL_Z)
		var across=Vector3.BACK*RAIL_Z*2.
		faces.append_array(PackedVector3Array([a,b,b+across,a,b+across,a+across]))
		finish=Finish.PLANK
		beam(Vector3(x+.005,h-.085,0),Vector3(x+.195,h2-.085,0),2.56,.15,WOOD.lightened(r(.04,.23)))
		finish=Finish.WOOD
		for s in [-1,1]:
			var p=Vector3(x,h,RAIL_Z*s)
			if i%2==1:
				finish=Finish.BRONZE
				gem(p+Vector3(.095,.007,-s*.21),Vector3(.03,.013,.03),DARK,7)
				finish=Finish.WOOD
			if i%4:
				box(p+U*.36,Vector3(.052,.42,.052),RED)
			for y in [-.18,.13,.57]:
				beam(p+U*y,Vector3(x+PLANK_LENGTH,h2+y,RAIL_Z*s),.11,.095,RED if y>0 else DARK)
	for i in 8:
		for s in [-1,1]:
			var x=BRIDGE_START+i*4*PLANK_LENGTH
			var p=Vector3(x,deck(x),RAIL_Z*s)
			terrace_contact(p,.42,.38,.82)
			box(p+U*.1,Vector3(.14,1.24,.14),DARK)
			for y in [.13,.51]:
				box(p+U*y,Vector3(.198,.068,.198),RED)
			finish=Finish.BRONZE
			for y in [.165,.46,.65]: box(p+U*y,Vector3(.166,.035,.166),GOLD)
			gem(p+U*.758,Vector3(.086,.126,.086),Color("b28043"),10)
			finish=Finish.WOOD
	bridge_material=built_material.duplicate()
	flush("MoonBridge",bridge_material)
	var surface := ConcavePolygonShape3D.new()
	surface.set_faces(faces)
	floor_surface("BridgeFloor",surface)


func tree(x,z,h,type,shade=1.0,ground=0.):
	shade_at(Vector3(x,ground,z),h*.28,h*.15,.73)
	var sprite=Sprite3D.new()
	sprite.texture=load("res://art/idle-%d.png"%type)
	sprite.pixel_size=h/610.
	sprite.position=Vector3(x,ground+h*.515-.08,z)
	sprite.flip_h=seedgen.randi()%2==1
	sprite.modulate=Color(.92*shade,.88*shade,.87*shade,1)
	if type==3:
		sprite.material_override=shader("canopy")
		sprite.material_override.set_shader_parameter("grove",sprite.texture)
		sprite.material_override.set_shader_parameter("shade",shade)
		sprite.extra_cull_margin=.27
	sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold=.46
	sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(sprite)

func woods():
	for i in 29:
		var x=i*1.7-22
		tree(x,r(-21,-18) if x> -4 and x<11 else r(-14,-11),r(3.,7.),[2,3,2,4][i%4],r(.65,.91))
	for p in [[-13.7,-4.27,7,2],[-8.26,-4.57,5.6,1],[-3.97,-5.4,4.85,1],[10.82,-11.83,7.2,4],[5.7,-6.38,3.1,2],[11.45,-7.82,5.87,4],[16.34,-4.32,6.69,1],[19.65,-2.75,6,2],[-17.34,1.36,6,3]]:
		tree(p[0],p[1],p[2],p[3])
	for i in 16:
		var x=r(10.53,12.3) if i<8 else r(16.5,21)
		tree(x,r(-9,-5.3),r(4.,7.),3,r(.62,1.))
	finish=Finish.BAMBOO
	for i in 64:
		var p=Vector3(r(9.87,11.75) if i<44 else r(16.2,18.),0,r(-6.2,-4.1))
		shade_at(p,.53,.55,.83)
		var v=Vector3(r(-.21,.21),1,r(-.08,.08))
		var col=Color("316955").lerp(Color("92ae4e"),r(0.,.86))
		for j in seedgen.randi_range(7,11):
			beam(p,p+v*.68,.085,.085,col)
			box(p,Vector3(.096,.055,.096),Color("b6bd60"))
			p+=v*.68
			if j<3: continue
			for k in 5:
				var end=p+Vector3(r(-.61,.61),r(-.39,.23),r(-.17,.17))
				var mid=p.lerp(end,.5)+U*.08
				quad(p,mid+U*.043,end,mid-U*.043,col.lightened(r(0.,.26)))
	flush("Bamboo")

func field():
	finish=Finish.ROCK
	for i in 105:
		var z=r(-10.,8.)
		var x=stream(z)+(1 if i%2 else -1)*r(1.45,2.32)
		if absf(z)<1.4 or x<5.5: continue
		var s=r(.07,.48)
		shade_at(Vector3(x,0,z),s*1.91,s*1.6)
		gem(Vector3(x,-.24,z),Vector3(s*1.27,s,s*.82),Color("536669").lightened(r(0.,.22)),6,true)
	for i in 104:
		var x=r(-16.,19.)
		var z=r(4.5,8.) if i%2==0 else r(-5.5,-3.75)
		var s=r(.09,.6)
		shade_at(Vector3(x,0,z),s*1.65,s*1.32)
		if not route.cleared(x,z) and absf(x-stream(z))>2.25: gem(Vector3(x,.04,z),Vector3(s,s*.76,s*.73),Color("455e5c").lightened(r(0.,.22)),6,true)
	for i in 580:
		var x=r(-14.,18.)
		var z=.63*sin((x-3)*.51)+r(-1.57,1.57)
		if route.cleared(x,z) or absf(x-stream(z))<2.3: continue
		var s=r(.009,.046)
		gem(Vector3(x,0,z),Vector3(s,.024,s*.75),Color("ad8865").lightened(r(0.,.39)),4)
	flush("Stones")
	for i in 8500:
		var x=r(-16.,19.)
		var z=r(-5.6,7.8)
		if route.cleared(x,z) or absf(x-stream(z))<2.15: continue
		var distance=absf(z-.63*sin((x-3.)*.51))
		distance=minf(distance,Vector2((x-11.)*.67,z-.1).length()-1.65)
		distance=minf(distance,Vector2((x+3.4)*.72,z+1.).length()-.58)
		distance=minf(distance,absf(x+9.5)+maxf(0,z)*.7+.27)
		if distance<r(.9,1.86) or sin(x*3.3)+sin(z*5.+x*1.1)<-.84: continue
		var v=Vector3(x,0,z)
		var h=r(.06,.23)*clampf(distance-.63,.32,1.24)
		var col=Color("496d42").lerp(Color("aebf59"),r(0.,1.))
		for j in 4:
			var b=v+Vector3(r(-.1,.1),0,r(-.1,.1))
			var tip=b+Vector3(r(-.155,.155),h*r(.62,1.),r(-.11,.11))
			verts.append(b-Vector3(.022,0,0))
			verts.append(b+Vector3(.022,0,0))
			verts.append(tip)
			for k in 3:
				normals.append(U)
				shades.append(Color(col,1. if k==2 else 0.))
		if i%13==0:
			var c=[Color("fff7ba"),Color("ffc24d"),Color("ffacb6")][i%3]
			var a=v+U*h
			quad(a-Vector3(.038,0,0),a+U*.034,a+Vector3(.033,0,0),a-U*.025,c)
	flush("Grass",shader("blades"),false)

	finish=Finish.ROCK
	# Mark the limits of the playable road with scree and bamboo.
	for side in [-1,1]:
		var edge=16.53 if side==1 else -13.55
		for i in 34:
			var size=r(.22,.9)
			var p=Vector3(edge+side*r(0.,1.16),0,r(-3.45,3.9))
			shade_at(p,1.63*size,1.44*size,.98)
			gem(p,Vector3(size,size*r(.5,1.25),size*.73),Color("4c6361").lightened(r(.03,.19)),7,true)
		for j in 8:
			tree(edge+side*r(2.8,6.4),r(-4.4,-.82),r(3.97,7.32),3,r(.55,.96))
	flush("Outskirts")

func market(index:int,p:Vector3,h:float,flip:=false):
	shade_at(p,h*.87,h*.41,.74)
	var item=Sprite3D.new()
	item.texture=load("res://art/market%d.png"%index)
	item.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	item.pixel_size=h/item.texture.get_height()
	item.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	item.offset.y=item.texture.get_height()*.5
	item.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	item.position=p
	item.flip_h=flip
	item.modulate=Color("ebddc6")
	add_child(item)
	var foot=MeshInstance3D.new()
	foot.mesh=PlaneMesh.new()
	foot.mesh.size=Vector2(h*1.4,h*.5)
	foot.material_override=shader("shadow")
	foot.position=p+U*.026
	foot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(foot)

func street():
	finish=Finish.PETAL
	# Scattered blossom clusters around the two peach trees.
	for i in 550:
		var x=[-8.26,-2.08,16.34][i%3]+r(-3.,3.)
		var p=Vector3(x,.038,r(-3.6,1.8))
		if route.cleared(p.x,p.z): continue
		var s=r(.012,.042)
		quad(p-Vector3.RIGHT*s,p-Vector3.BACK*s*.65,p+Vector3.RIGHT*s,p+Vector3.BACK*s*.65,Color("ff8f90").lightened(r(0.,.54)))
	flush("Courtyard",null,false)
	market(1,Vector3(-6.36,.045,-3.09),2.18)
	market(2,Vector3(-3.52,.04,-3.11),.86)
	market(2,Vector3(-10.3,.04,-3.76),1.03,true)
	market(3,Vector3(-9.,.04,-3.72),1.5,true)
	market(3,Vector3(14.5,.03,-4.16),1.66)
	for p in [Vector3(-7.88,0,-3.23),Vector3(-2.86,0,-3.16),Vector3(-6.46,0,4.6),Vector3(-.06,0,2.52),Vector3(5.66,0,2.69),Vector3(9.81,0,-3.95),Vector3(12.1,0,-4.16),Vector3(14.75,0,4.59),Vector3(-11.86,0,4.38)]:
		market(4,p,r(.82,1.31),p.x>0)
	var halo=shader("lantern")
	var glow=MultiMeshInstance3D.new()
	glow.multimesh=MultiMesh.new()
	glow.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	glow.multimesh.mesh=QuadMesh.new()
	glow.multimesh.mesh.size=Vector2.ONE*1.63
	glow.multimesh.instance_count=lanterns.size()
	glow.material_override=halo
	glow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)
	for i in lanterns.size():
		var p=lanterns[i]
		glow.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
		if p.z> -2. or (p.y>2.5 and p.x>0. and p.z< -9.) or (p.z< -6.5 and p.x>6.):
			var light=OmniLight3D.new()
			light.position=p
			light.light_color=Color("ff9e47")
			light.omni_range=3.86
			light.light_energy=1.12
			add_child(light)

func undergrowth():
	# Clusters follow the outside of each river bend and the base of the groves.
	# The four MultiMeshes use separate silhouettes, all rooted on the same ground plane.
	var stands=[[],[],[],[]]
	for side in [-1,1]:
		for i in 29:
			var z=-9.+i*.57+r(-.21,.21)
			if absf(z)<1.62: continue
			var type=seedgen.randi_range(0,3)
			var x=stream(z)+side*r(1.74,2.19)
			if x>5.5: stands[type].append(Vector4(x,-.07,z,r(.57,1.25)))
		for i in 22:
			var x=side*r(.18,16.3)+2.
			var z=r(-4.5,-3.61) if side==1 else r(4.42,6.34)
			if route.cleared(x,z) or absf(x-stream(z))<2.35: continue
			stands[[0,2,3][i%3]].append(Vector4(x,-.035,z,r(.58,1.62)))
	for i in 138:
		var x=r(-14.,17.)
		var z=r(-3.84,6.5)
		if route.cleared(x,z) or absf(x-stream(z))<2.52 or absf(z-.63*sin((x-3.)*.51))<1.5: continue
		if x>6. and z<3.95: continue
		if x<0. and z<0. and z> -2.58: continue
		if absf(x+9.5)<1.: continue
		var kind=0 if i%4 else 2
		stands[kind].append(Vector4(x,-.032,z,r(.36,.84)))
	for side in [-1,1]:
		var rim=16.26 if side==1 else -13.29
		for j in 34:
			var x=rim+side*r(.12,1.58)
			stands[[0,2,3][j%3]].append(Vector4(x,-.03,r(-3.7,4.4),r(.67,1.63)))
		for j in 12:
			var x=1.65+side*r(1.3,15.4)
			var z=r(5.47,8.8)
			if not route.cleared(x,z) and absf(x-stream(z))>2.43:
				stands[j%4].append(Vector4(x,-.01,z,r(1.03,2.3)))
	route.plant_banks(self,stands)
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

func petals():
	# Petals settle near the trees, with smaller drifts along the side of the road.
	finish=Finish.PETAL
	for base in [Vector2(-8.26,-2.09),Vector2(-2.08,-2.32),Vector2(15.6,-2.45),Vector2(-6.,1.26),Vector2(-.52,1.49)]:
		for j in 10:
			var at=base+Vector2(r(-1.7,1.72),r(-.55,.74))
			for i in 7:
				var pos=at+Vector2(r(-.4,.4),r(-.36,.36))
				if route.cleared(pos.x,pos.y) or absf(pos.x-stream(pos.y))<2.35: continue
				var center=Vector3(pos.x,.012,pos.y)
				var dx=Vector3.RIGHT.rotated(U,r(0.,TAU))*r(.02,.055)
				var dz=dx.cross(U)*.54
				quad(center+dx,center+dz,center-dx,center-dz,Color("df6977").lerp(Color("ffe6ba"),r(0.,1.)))
	flush("FallenBlossoms",null,false)
	var petals_in_air=MultiMeshInstance3D.new()
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	var flake=QuadMesh.new()
	flake.size=Vector2(.118,.074)
	batch.mesh=flake
	batch.instance_count=213
	for j in batch.instance_count:
		var x=r(-14.,17.)
		var z=r(-4.05,6.17)
		var size=r(.41,1.27)
		batch.set_instance_transform(j,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),Vector3(x,route.LOW if x>.7 and x<5.5 else 0.,z)))
		batch.set_instance_custom_data(j,Color(r(0.,1.),r(0.,1.),r(0.,1.),float(x>6. and x<13.)))
	petals_in_air.multimesh=batch
	petals_in_air.material_override=shader("petals")
	petals_in_air.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	petals_in_air.extra_cull_margin=7.
	add_child(petals_in_air)
