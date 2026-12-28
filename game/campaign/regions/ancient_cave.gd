extends "region.gd"
## A dry gallery facing a flooded grotto. The northern recess holds the second seal.
const TEAL=Color("68fff0")
const BASALT=Color("2c485b")
var runes:Array=[]
var halos:Array=[]
var glints:Array=[]
var last_level:=-1

func assemble() -> void:
	seedgen.seed=9527
	slab(0,0,26.4,8.4)
	slab(0,-5.47,7.44,3.48)
	fence(0,4.17,26.5,.18)
	fence(0,-7.18,7.6,.16)
	for side in [-1,1]:
		fence(side*13.18,0,.16,8.5)
		fence(side*8.39,-4.16,9.55,.16)
		fence(side*3.68,-5.59,.16,3.22)
	terrain()
	sanctuary()
	stele()
	for i in 3:
		var id:String=["moon","water","bamboo"][i]
		altar(signs[id].at+Vector3.FORWARD*.86,i)
	for side in [-1,1]:
		for x in [-12.7,-3.95,4.03,12.72]:
			var p:=Vector3(x,0,side*2.83)
			if side==1 and x<6.: continue
			column(p)
	flush("GatePillars")
	light(Vector3(-12,2.5,0),5.,2.4,Color("81d4fd"))
	for x in [-9.2,6.6,11.3]:
		light(Vector3(x,2.,-.11),4.3,1.66)
	for x in [-6.4,1.2,8.8]:
		light(Vector3(x,1.12,3.64),5.,2.2,TEAL)
	sync_seals(0)

func terrain() -> void:
	finish=Finish.ROCK
	for x in range(-18,19):
		var z:float=-10.48 if abs(x)<5 else -7.33
		for j in 2:
			var h:=r(3.9,8.7)
			gem(Vector3(x+r(-.5,.5),h*.43,z-1.44*j),Vector3(r(1.25,2.66),h,r(1.2,2.24)),BASALT.lightened(r(.03,.29)),9,true)
		for i in 4:
			var ry:=r(.38,1.35)
			gem(Vector3(x+r(-.8,.8),ry*.3,z+r(.92,1.83)),Vector3(r(.55,1.2),ry,r(.52,.94)),Color("315869"),7,true)
		for i in 3:
			var cx:=x+r(-.66,.66)
			var deep:=r(4.5,5.17)
			var tall:=r(.35,.78) if absf(cx)<13 else r(1.,3.)
			gem(Vector3(cx,-.27,deep),Vector3(r(.4,.86),tall,r(.42,.72)),BASALT,7,true)
	for side in [-1,1]:
		for i in 19:
			var z:=r(-4.,4.8)
			var h:=r(1.16,4.91)
			if side<0 and z> -1.76: continue
			if z>1.2: h*=.34
			gem(Vector3(side*r(14.55,15.6),h*.28,z),Vector3(1.49,h,1.03),BASALT,9,true)
	# A broken approach fading into the western tunnel, outside the travel trigger.
	for i in 18:
		var x:float=-14.-i*.47
		for side in [-1,1]:
			var h:=r(.35,.96) if side==1 else r(1.4,3.2)
			gem(Vector3(x,.18,side*2.13),Vector3(.81,h,.76),BASALT,7,true)
		box(Vector3(x,-.15,0),Vector3(.49,.28,3.9),STONE)
	flush("BasaltGallery")
	finish=Finish.PAVING
	box(Vector3(0,-.21,0),Vector3(26.4,.41,8.36),Color("637782"))
	box(Vector3(0,-.21,-5.69),Vector3(7.39,.41,3.02),Color("586c78"))
	for x in range(-12,13):
		for side in [-1,1]:
			finish=Finish.BRONZE
			box(Vector3(x,.003,1.23*side),Vector3(.941,.013,.08),GOLD)
	var floor_mat:=built_material.duplicate() as ShaderMaterial
	floor_mat.set_shader_parameter("cavern",true)
	bank_material=floor_mat
	flush("PavedCauseway",floor_mat,false)
	quad(Vector3(-30,-.39,-16),Vector3(30,-.39,-16),Vector3(30,-.39,24),Vector3(-30,-.39,24),Color.WHITE)
	var pool=shader("water")
	pool.set_shader_parameter("stones",preload("res://art/tiles/slate.png"))
	flush("UndergroundLake",pool,false)
	for i in 51:
		var x:=r(-14,14)
		var z:float=4.32 if i%3==0 else (-7.7 if absf(x)<4. else -4.51)
		for j in 5:
			var h:=r(.19,1.48)*(1. if z<0 else .47)
			var p:=Vector3(x+r(-.42,.42),-.13,z+r(-.17,.17))
			var peak:=p+Vector3(r(-.32,.32),h,0)
			for face in 5:
				var a:=p+Vector3.RIGHT.rotated(U,TAU*face/5.)*.167
				var b:=p+Vector3.RIGHT.rotated(U,TAU*(face+1)/5.)*.167
				tri(a,b,peak,TEAL)
	var crystal=shader("campaign/regions/luminance")
	crystal.set_shader_parameter("crystal",true)
	flush("Quartz",crystal,false)
	for i in 450:
		var x:=r(-13,13)
		var z:=r(-3.85,3.91)
		if absf(z)<1.4: continue
		var p:=Vector3(x,.017,z)
		var dx:=Vector3.RIGHT.rotated(U,r(0.,PI))*r(.022,.11)
		var dz:=dx.cross(U)*.32
		finish=Finish.PETAL
		quad(p+dx,p+dz,p-dx,p-dz,Color("cc9b45").darkened(r(0.,.43)))
	flush("GoldenLeaves",null,false)

func column(p:Vector3) -> void:
	fence(p.x,p.z,.65,.65)
	finish=Finish.ROCK
	box(p+U*1.44,Vector3(.5,2.88,.5),BASALT)
	for y in [.13,.31,2.51,2.84]:
		box(p+U*y,Vector3(.78,.15,.78),STONE)
	finish=Finish.BRONZE
	for y in [.43,2.39,2.68]:
		box(p+U*y,Vector3(.57,.063,.57),GOLD)
	lamp(p+Vector3(0,1.84,.391))

func disc(p:Vector3,rad:float,w:float,color:Color,flat:=false) -> void:
	var v:=Vector3.RIGHT*rad
	var axis:=U if flat else Vector3.BACK
	for i in 48:
		beam(p+v.rotated(axis,i*TAU/48.),p+v.rotated(axis,(i+1)*TAU/48.),w,w,color)

func glow(p:Vector3,s:float) -> void:
	var halo:=MeshInstance3D.new()
	halo.mesh=QuadMesh.new()
	halo.mesh.size=Vector2(s,s)
	halo.position=p
	halo.material_override=shader("campaign/regions/halo")
	halo.material_override.set_shader_parameter("mantle",s>4.)
	halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(halo)
	halos.append(halo.material_override)

func sanctuary() -> void:
	for side in [-1,1]:
		var cx:float=side*2.59
		quad(Vector3(3.22,-2.55,-.5),Vector3(5.46,-2.55,-.5),Vector3(5.46,6.87,-1.2),Vector3(3.22,6.87,-1.2),Color.WHITE)
		flush("SpringFalls",shader("falls"),false).position=Vector3(cx-4.34,1.96,-7.14)
		light(Vector3(cx,2.,-6.75),6.2,3.4,TEAL)
		for i in 2:
			var p:=Vector3(side*(2.22+i*.72),0,-6.54)
			column(p)
	var center:=Vector3(0,2.61,-7.56)
	finish=Finish.ROCK
	disc(center,2.36,.4,BASALT)
	finish=Finish.BRONZE
	disc(center,2.09,.081,GOLD)
	disc(center,2.55,.084,GOLD)
	for j in 32:
		var offset:=Vector3.RIGHT.rotated(Vector3.BACK,TAU*j/32)
		box(center+offset*2.32+Vector3.BACK*.22,Vector3(.3,.11,.1),GOLD,Basis(Vector3.BACK,TAU*j/32))
	flush("MoonGate")
	disc(center,1.84,.04,TEAL)
	for i in 8:
		var angle:=TAU*i/8.
		var v:=Vector3.RIGHT.rotated(Vector3.BACK,angle)
		for j in 3:
			box(center+v*(1.23+.16*j),Vector3(.074,.51,.07),TEAL,Basis(Vector3.BACK,angle))
	var mat=shader("campaign/regions/luminance")
	runes.append(mat)
	flush("CelestialWheel",mat,false)
	glow(center+Vector3.BACK*.24,7.)
	finish=Finish.BRONZE
	for rad in [1.32,1.51,1.93]:
		disc(Vector3(0,.023,-1.63),rad,.032,GOLD,true)
	for i in 12:
		var v:=Vector3.RIGHT.rotated(U,TAU*i/12)
		box(Vector3(0,.024,-1.63)+v*1.72,Vector3(.19,.026,.19),GOLD,Basis(U,PI*.25+TAU*i/12))
	flush("MeditationInlay",null,false)
	light(Vector3(0,2.5,-1.65),5.7,2.3,TEAL)

func stele() -> void:
	var p:Vector3=signs.verse.at+Vector3.FORWARD*.96
	fence(p.x,p.z,1.66,.51)
	finish=Finish.ROCK
	box(p+U*1.19,Vector3(1.54,2.38,.51),BASALT)
	box(p+U*.17,Vector3(1.91,.33,.74),STONE)
	finish=Finish.BRONZE
	for x in [-.65,.65]:
		box(p+Vector3(x,1.3,.28),Vector3(.04,1.92,.04),GOLD)
		lamp(p+Vector3(x*1.48,1.67,.16))
	for y in [.39,2.2]:
		box(p+Vector3(0,y,.28),Vector3(1.34,.04,.04),GOLD)
	for i in 3: emblem(p+Vector3(0,1.83-i*.54,.31),i,.2)
	flush("Poem")

func emblem(p:Vector3,id:int,scale_by:float) -> void:
	var x:=Vector3.RIGHT*scale_by
	var y:=U*scale_by
	var w:=scale_by*.14
	if id==0:
		disc(p,scale_by*.88,w,GOLD)
		disc(p+x*.14,.72*scale_by,w*.66,GOLD)
	elif id==1:
		for j in 3:
			var prev:=p-x+y*(j-1)*.54
			for i in 12:
				var pt:=p+x*((i+1.)/6.-1.)+y*((j-1)*.54+.18*sin((i+1)*PI/6.))
				beam(prev,pt,w,w,GOLD)
				prev=pt
	else:
		beam(p-y,p+y,w,w,GOLD)
		for j in 4:
			var a:=p+y*(j-1.5)*.42
			var b:=a+x*(1 if j%2==0 else -1)*.76+y*.41
			beam(a,b,w,w,GOLD)
			beam(b,a+x*(1 if j%2==0 else -1)*.42,w*.63,w*.63,GOLD)

func altar(p:Vector3,i:int) -> void:
	fence(p.x,p.z,1.33,.86)
	finish=Finish.ROCK
	for j in 4:
		box(p+U*(.09+.21*j),Vector3(1.65-j*.21,.206,1.13-j*.09),STONE.darkened(.13*j))
	finish=Finish.BRONZE
	box(p+U*.87,Vector3(1.19,.09,.91),GOLD)
	var mid:=p+U*1.84
	disc(mid,.89,.11,GOLD)
	flush("Shrine"+str(i))
	emblem(mid,i,.49)
	disc(mid,.74,.032,TEAL)
	var mat=shader("campaign/regions/luminance")
	runes.append(mat)
	flush("Seal"+str(i),mat,false)
	glow(mid+Vector3.BACK*.11,2.9)
	light(mid+Vector3.BACK*.74,4.23,2.2)
	glints.append(get_child(-1))

func sync_seals(level:int) -> void:
	if level==last_level: return
	last_level=level
	for i in runes.size():
		var on:bool=level==3 if i==0 else level>=i
		runes[i].set_shader_parameter("lit",on)
		halos[i].set_shader_parameter("lit",on)
		if i>0: glints[i-1].light_color=TEAL if on else Color("ffbd76")
