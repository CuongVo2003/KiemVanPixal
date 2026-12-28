extends "region.gd"
## A road along the river. The landing projects south, the bamboo gate faces east.
var returned

func assemble() -> void:
	slab(0,0,29,8.1)
	slab(0,5.43,3.2,3.2)
	fence(0,-3,30,.18)
	for side in [-1,1]:
		fence(side*14,0,.18,9)
		fence(side*8,4.04,13,.15)
		fence(side*1.6,5.52,.14,3.1)
	fence(0,7,3.3,.12)
	quad(Vector3(-24,0,-23),Vector3(24,0,-23),Vector3(24,0,4.08),Vector3(-24,0,4.08),Color.WHITE)
	bank_material=shader("meadow")
	for key in ["earth","turf","paving","moss"]:
		bank_material.set_shader_parameter(key,load("res://art/tiles/%s.png"%key))
	flush("VillageRoad",bank_material,false)
	quad(Vector3(-40,-.43,3.8),Vector3(40,-.43,3.8),Vector3(40,-.43,28),Vector3(-40,-.43,28),Color.WHITE)
	var river=shader("water")
	river.set_shader_parameter("stones",preload("res://art/tiles/slate.png"))
	flush("GreenRiver",river,false)
	finish=Finish.BRICK
	box(Vector3(0,-.43,3.98),Vector3(47,.82,.23),STONE.darkened(.38))
	flush("Quay")
	house(Vector3(-8,0,-5.43),.025,2.12,1)
	house(Vector3(-.14,0,-5.64),-.05,2.47,1)
	house(Vector3(7.6,0,-5.8),.08,2.26,0)
	house(Vector3(-15.6,0,-5.8),.32,2.35,2)
	house(Vector3(3.63,1.84,-13.7),-.2,1.9,3)
	for i in 40:
		var x: float=-24.+i*1.22
		tree(x,r(-16,-10),r(4.1,9.),[2,3,4,2][i%4],r(.66,.95))
	for p in [[-12,-3.3,6.5,3],[-11,-4.6,6.4,2],[-4.46,-3.8,6.7,1],[3.81,-3.9,5.9,1],[10.66,-4.35,6.8,2],[12.2,-5.44,6.,3],[-16.,.86,6.1,1],[16.,.9,6.,4]]:
		tree(p[0],p[1],p[2],p[3])
	for i in 30:
		tree(r(13.2,20.),r(-9,-1.4),r(3.4,6.1),3,r(.72,1.))
	market(1,Vector3(-1.63,.015,-2.43),2.06)
	market(2,Vector3(5.37,.03,-2.47),1.53,true)
	market(3,Vector3(-10.15,.01,-2.56),1.25)
	for x in [-10.15,-1.63,5.37]: fence(x,-2.73,1.95,.95)
	for x in [-11.38,-4.18,3.76,10.58]:
		var p:=Vector3(x,0,-2.22)
		fence(x,p.z,.36,.4)
		shade_at(p,.86,.56)
		post(p,2.52)
		box(p+U*2.43,Vector3(1.39,.09,.14),WOOD)
		for side in [-1,1]: lamp(p+Vector3(.56*side,1.99,0))
	# A garland over the lane between the herbalist and apothecary.
	for i in 12:
		var x: float=-11.38+i*7.2/12.
		var a:=Vector3(x,3.04-.45*sin(PI*i/12.),-2.27)
		var b:=Vector3(x+.6,3.04-.45*sin(PI*(i+1)/12.),-2.27)
		beam(a,b,.025,.025,DARK)
		if i%3==1: lamp(a-U*.36)
	flush("VotiveLanterns")
	landing()
	gate()
	gardens()
	returned=basket_prop(Vector3(-6.59,0,-1.6),true)
	returned.visible=false
	petals()

func post(p: Vector3,h: float) -> void:
	finish=Finish.ROCK
	box(p+U*.16,Vector3(.36,.36,.36),STONE)
	finish=Finish.WOOD
	box(p+U*h*.5,Vector3(.155,h,.155),WOOD)
	finish=Finish.BRONZE
	for y in [.37,h-.16,h-.05]: box(p+U*y,Vector3(.195,.055,.195),GOLD)
	finish=Finish.WOOD

func landing() -> void:
	finish=Finish.PLANK
	for i in 14: box(Vector3(0,-.072,4.+i*.215),Vector3(3.16,.14,.21),Color("af7048").darkened(r(0,.14)))
	for side in [-1,1]:
		for j in 3:
			var p:=Vector3(1.54*side,0,4.+j*1.42)
			post(p,1.56 if j==2 else .85)
			if j==2: lamp(p+Vector3(.23*side,1.15,0))
			if j<2: beam(p+U*.65,p+U*.65+Vector3.BACK*1.42,.086,.1,WOOD)
		for j in 10:
			var p:=Vector3(side*(1.56+j*1.31),0,4.)
			post(p,.73)
			beam(p+U*.55,p+Vector3(side*1.31,.55,0),.077,.09,DARK)
			beam(p+U*.27,p+Vector3(side*1.31,.27,0),.048,.05,WOOD)
		for i in 99:
			var size:=r(.16,.54)
			finish=Finish.ROCK
			gem(Vector3(side*r(1.81,20),-.32,r(4.02,4.64)),Vector3(size,.98*size,size*.92),STONE.darkened(r(.07,.43)),7,true)
	flush("Landing")
	# Shallow fishing skiff, seen from the landing.
	origin=Vector3(3.65,-.38,6.53)
	axes=Basis(U,.34)
	for i in 15:
		var a: float=(i-7.)/7.
		var z: float=.12+.54*(1.-a*a)
		box(Vector3(a*2,.04+a*a*.21,0),Vector3(.305,.16,z*2),DARK)
		for side in [-1,1]:
			box(Vector3(a*2,.18+a*a*.33,z*side),Vector3(.31,.34,.085),WOOD)
	for x in [-1.,0.,1.]: box(Vector3(x,.33,0),Vector3(.33,.08,1.),Color("c78d5e"))
	beam(Vector3(-.6,.49,-.54),Vector3(1.9,.14,1.1),.083,.067,WOOD)
	beam(Vector3(-1.33,.16,0),Vector3(-1.33,1.65,0),.046,.053,DARK)
	lamp(Vector3(-1.18,1.26,0))
	flush("Skiff")
	axes=Basis.IDENTITY
	origin=Vector3.ZERO

func gate() -> void:
	for side in [-1,1]:
		post(Vector3(12.74,0,side*1.83),3.58)
		fence(12.74,side*1.83,.37,.37)
		lamp(Vector3(12.48,2.51,side*1.36))
	for h in [2.91,3.23,3.46]:
		box(Vector3(12.74,h,0),Vector3(.33,.15,4.95),RED)
	origin=Vector3(12.74,0,0)
	axes=Basis(U,-PI/2)
	roof(3.58,2.61,.79,.58)
	flush("ForestGate")
	axes=Basis.IDENTITY
	origin=Vector3.ZERO

func gardens() -> void:
	var stands:=[[],[],[],[]]
	for i in 270:
		var x:=r(-17,17)
		var z:=r(3.35,4.04) if i%2==0 else r(-3.51,-2.5)
		if absf(x)<1.9 or absf(x+8)<1.34 or absf(x-7.5)<1.45: continue
		stands[i%4].append(Vector4(x,-.045,z,r(.42,1.12)))
	for i in 95:
		stands[i%4].append(Vector4(r(-18,-13.56) if i%2 else r(14.2,19.),-.035,r(-3.,4.),r(.75,1.83)))
	plant_clusters(stands)
	for i in 400:
		var x:=r(-2,2)+(-4.48 if i%2 else 3.81)
		var p:=Vector3(x,.016,r(-2.85,1.52))
		var dx:=Vector3.RIGHT.rotated(U,r(0,TAU))*r(.017,.064)
		var dz:=dx.cross(U)*.55
		finish=Finish.PETAL
		quad(p+dx,p+dz,p-dx,p-dz,Color("df6977").lerp(Color("ffe6ba"),r(0.,1.)))
	flush("PeachPetals",null,false)

