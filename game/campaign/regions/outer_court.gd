extends "region.gd"
## South-facing terrace above the valley. A clear lane connects the three courtyards.
const PALE=Color("c4d3c8")
const JADE_BLUE=Color("287483")
var flames:Dictionary={}
var lamps:Dictionary={}

func assemble() -> void:
	seedgen.seed=9631
	slab(0,0,34,8.7)
	fence(0,-4.1,34,.2)
	fence(0,4.25,34,.2)
	for side in [-1,1]: fence(16.75*side,0,.2,8.6)
	finish=Finish.PAVING
	box(Vector3(0,-.255,-.02),Vector3(34,.5,8.57),PALE)
	flush("CloudTerrace")
	finish=Finish.ROCK
	box(Vector3(0,-1.58,4.21),Vector3(34,3.1,.21),STONE)
	for side in [-1,1]:
		for i in 17:
			var x:=float(i-8)*2.
			box(Vector3(x,.009,1.47*side),Vector3(1.98,.016,.21),PALE)
			if absf(x)<3.: continue
			finish=Finish.BRONZE
			box(Vector3(x,.022,1.47*side),Vector3(1.95,.012,.041),GOLD)
			box(Vector3(x-1.,.028,1.47*side),Vector3(.145,.012,.145),GOLD,Basis(U,PI*.25))
			finish=Finish.ROCK
	for i in 24:
		var x:float=-17.25+1.5*i
		var p:=Vector3(x,0,4.24)
		box(p+U*.36,Vector3(.22,.81,.22),PALE)
		box(p+U*.74,Vector3(.33,.11,.33),PALE)
		gem(p+U*.86,Vector3(.124,.16,.124),GOLD,7)
		if i<23:
			for y in [.18,.6]: box(p+Vector3(.75,y,0),Vector3(1.5,.13,.14),PALE)
			for j in 3:
				box(p+Vector3(.38+j*.37,.37,0),Vector3(.11,.32,.11),PALE)
	flush("WhiteJadeRail")
	for i in 26:
		var x:=r(-27.,27.)
		tree(x,r(-19.,-13.),r(5.,11.),[2,3,4][i%3],r(.6,.95))
	for x in [-20.,-13.7,-7.,6.88,13.5,20.]:
		house(Vector3(x,r(.2,2.4),r(-15.8,-12.3)),r(-.32,.32),2.7,0)
	for p in [[-16.7,-6.6,7.,3],[-13.,-6.7,6.,2],[-7.4,-5.64,6.8,3],[5.61,-5.32,6.2,3],[11.86,-5.1,6.,4],[17.14,-6.5,7.,3],[18.32,0.,7.,2]]:
		tree(p[0],p[1],p[2],p[3])
	house(Vector3(-10.6,0,-7.64),.09,2.24,2)
	house(Vector3(14.48,0,-7.21),-.11,2.46,1)
	hall()
	gate()
	cliffs()
	notice_board()
	hearth()
	gardens()

func cliffs() -> void:
	# Stone foundations extend past the camera at both ends. The western bridge is scenery beyond the trigger.
	quad(Vector3(-62,-5.,-38),Vector3(62,-5.,-38),Vector3(62,-5.,46),Vector3(-62,-5.,46),Color.WHITE)
	var clouds=shader("campaign/regions/sea_of_clouds")
	clouds.set_shader_parameter("stone",preload("res://art/tiles/lime.png"))
	flush("CloudSea",clouds,false)
	finish=Finish.ROCK
	box(Vector3(0,-3.21,-3.68),Vector3(34.,5.98,15.82),STONE)
	for i in 56:
		var x:=r(-24.,24.)
		var h:=r(1.9,3.47)
		gem(Vector3(x,-h*.62,r(-10.,-6.6)),Vector3(2.45,h,2.07),Color("688079"),8,true)
	for i in 28:
		var x:float=i*1.32-17.8
		gem(Vector3(x,-3.95,4.18),Vector3(1.74,r(2.45,3.76),1.05),Color("40616b"),7,true)
	for i in 42:
		var x:=r(17.55,22.)
		var z:=r(-6.74,5.42)
		var h:=r(2.9,4.88)
		gem(Vector3(x,-3.75,z),Vector3(1.5,h,1.41),Color("436569"),7,true)
	for i in 25:
		var x:=r(-22.,-17.52)
		var z:=r(-7.4,-3.91)
		gem(Vector3(x,-1.7,z),Vector3(1.95,r(1.44,4.95),1.48),Color("4c6d62"),7,true)
	flush("PineCliffs")
	finish=Finish.PLANK
	for i in 38:
		var x:float=-17.08-i*.25
		box(Vector3(x,-.12,0),Vector3(.244,.2,3.57),WOOD)
	for side in [-1,1]:
		finish=Finish.WOOD
		for i in 9:
			var p:=Vector3(-17.21-i*1.19,0,side*1.73)
			box(p+U*.33,Vector3(.16,1.32,.16),RED)
			box(p+U*.96,Vector3(.21,.11,.21),GOLD)
			if i<8:
				for h in [.35,.78]: box(p+Vector3(-.595,h,0),Vector3(1.23,.1,.11),RED)
			if i%3==0: lamp(p+U*1.35)
	flush("ArrivalBridge")
	for x in [-21.,-19.,19.3,21.6]:
		tree(x,-3.8,r(4.62,6.45),3,.82)

func hall() -> void:
	origin=Vector3(-.8,0,-7.6)
	finish=Finish.ROCK
	for i in 4: box(Vector3(0,.09+i*.15,1.74-i*.2),Vector3(9.66-i*.29,.17,4.98),PALE)
	finish=Finish.PLASTER
	box(Vector3(0,2.05,0),Vector3(8.56,3.11,3.6),Color("eec782"))
	for j in range(-4,5):
		var x:=j*.98
		finish=Finish.WOOD
		box(Vector3(x,1.98,1.86),Vector3(.98,2.75,.19),DARK)
		panel(Vector3(x,1.95,1.975),.87,2.42,Finish.DOOR if abs(j)<2 else Finish.SCREEN)
	for j in range(-3,4):
		var x:=j*1.46
		if j==0: continue
		finish=Finish.WOOD
		box(Vector3(x,2.16,2.68),Vector3(.23,3.28,.25),RED)
		for y in [.68,.89,3.22,3.49]:
			finish=Finish.BRONZE
			box(Vector3(x,y,2.68),Vector3(.32,.1,.33),GOLD)
		if abs(j)!=2: lamp(Vector3(x,2.77,3.04))
	finish=Finish.WOOD
	box(Vector3(0,3.52,2.64),Vector3(9.44,.4,.44),JADE_BLUE)
	panel(Vector3(0,3.56,2.88),8.78,.26,Finish.ORNAMENT,Vector2(8.,1.))
	roof(3.93,5.34,3.42,1.6)
	finish=Finish.WOOD
	box(Vector3(0,5.36,0),Vector3(6.24,1.83,3.2),DARK)
	for j in range(-3,4):
		panel(Vector3(j*.85,5.67,1.63),.74,1.1,Finish.SCREEN)
	roof(6.19,4.12,2.36,1.28)
	flush("HallOfTheOuterCourt")
	origin=Vector3.ZERO
	for x in [-4.99,3.41]: light(Vector3(x,2.,-3.8),3.75,1.45)
	for x in [-6.65,4.92]: standard(Vector3(x,0,-3.36))

func standard(p:Vector3) -> void:
	fence(p.x,p.z,.44,.4)
	finish=Finish.BRONZE
	box(p+U*1.93,Vector3(.068,3.85,.068),GOLD)
	box(p+U*3.61,Vector3(1.25,.08,.08),GOLD)
	gem(p+U*3.89,Vector3(.12,.22,.12),GOLD,8)
	finish=Finish.PLASTER
	box(p+Vector3(0,2.38,.06),Vector3(.93,2.36,.04),JADE_BLUE)
	finish=Finish.BRONZE
	for side in [-1,1]:
		box(p+Vector3(.42*side,2.38,.1),Vector3(.04,2.35,.04),GOLD)
		beam(p+Vector3(0,2.7,.14),p+Vector3(.33*side,2.21,.14),.058,.054,GOLD)
		beam(p+Vector3(0,1.73,.14),p+Vector3(.33*side,2.21,.14),.058,.054,GOLD)
		for i in 3: beam(p+Vector3(.12*side*i,1.19,.06),p+Vector3(.12*side*i,.93+i*.07,.06),.039,.041,GOLD)
	gem(p+Vector3(0,2.22,.14),Vector3(.137,.19,.072),PALE,7)
	flush("JadePennant")

func gate() -> void:
	origin=Vector3(-15.95,0,0)
	axes=Basis(U,PI*.5)
	for side in [-1,1]:
		var x:float=side*2.2
		fence(origin.x,-x,.49,.49)
		finish=Finish.WOOD
		box(Vector3(x,1.9,0),Vector3(.28,3.85,.28),RED)
		finish=Finish.ROCK
		box(Vector3(x,.25,0),Vector3(.71,.54,.72),STONE)
		lamp(Vector3(x*.74,2.75,.27))
	finish=Finish.WOOD
	box(Vector3(0,3.58,0),Vector3(5.5,.32,.29),DARK)
	roof(3.93,3.15,1.09,1.02)
	flush("ReceivingGate")
	axes=Basis.IDENTITY
	origin=Vector3.ZERO
	standard(Vector3(-13.48,0,-2.45))
	light(Vector3(-15,2.,0),4.,1.87)

func notice_board() -> void:
	origin=Vector3(9.34,0,-3.42)
	fence(origin.x,origin.z,3.51,.46)
	finish=Finish.WOOD
	box(U*1.57,Vector3(3.32,1.66,.18),DARK)
	for side in [-1,1]:
		box(Vector3(side*1.51,1.4,.05),Vector3(.17,2.8,.22),RED)
		lamp(Vector3(side*1.86,1.89,.1))
	for i in 5:
		var p:=Vector3((i-2)*.51,1.53+r(-.08,.08),.13)
		finish=Finish.PLASTER
		box(p,Vector3(.44,1.19,.042),Color("ffe2a4"))
		finish=Finish.WOOD
		for j in 4:
			box(p+Vector3(-.129+.085*j,.11,.05),Vector3(.035,r(.34,.73),.018),DARK)
		box(p+Vector3(.09,-.36,.053),Vector3(.11,.11,.024),RED)
	roof(2.6,2.08,.57,.55)
	flush("DutyBoard")
	origin=Vector3.ZERO

func hearth() -> void:
	finish=Finish.BRONZE
	var center:Vector3=signs.trial_lamp.at+U*.044
	for rad in [1.13,1.34,1.77]:
		for i in 64:
			beam(center+Vector3.RIGHT.rotated(U,TAU*i/64)*rad,center+Vector3.RIGHT.rotated(U,TAU*(i+1)/64)*rad,.043,.029,GOLD)
	for i in 8:
		var v:=Vector3.RIGHT.rotated(U,TAU*i/8)
		for j in 3:
			box(center+v*(1.43+.124*j),Vector3(.053,.019,.59),GOLD,Basis(U,TAU*i/8))
	flush("EightTrigrams",null,false)
	for id in ["trial_lamp","west_light","east_light"]:
		var ritual:bool=id=="trial_lamp"
		var p:Vector3=signs[id].at+Vector3.FORWARD*2.25 if ritual else signs[id].at+Vector3.BACK*.82
		fence(p.x,p.z,.85,.64)
		finish=Finish.ROCK
		box(p+U*.45,Vector3(.49,.88,.51),PALE)
		for h in [.12,.89]:
			box(p+U*h,Vector3(.77,.18,.77),STONE)
		finish=Finish.BRONZE
		gem(p+U*1.07,Vector3(.51,.22,.5),GOLD,12)
		for side in [-1,1]:
			beam(p+Vector3(side*.31,1.08,0),p+Vector3(side*.6,1.41,0),.077,.075,GOLD)
		flush("OfferingLamp")
		for i in 5:
			gem(p+U*(1.33+.109*i)+Vector3.RIGHT*sin(i*.8)*.06,Vector3(.21-.03*i,.21,.19-.026*i),PALE,8)
		var flame=shader("campaign/regions/luminance")
		flame.set_shader_parameter("lit",ritual)
		flames[id]=flush("LampFlame",flame,false)
		light(p+U*1.59,3.75,2.14,Color("74ffd9") if ritual else Color("ffd17d"))
		lamps[id]=get_child(-1)
	sync_lamps({})

func sync_lamps(seen:Dictionary) -> void:
	for key in flames:
		flames[key].visible=seen.get(key,false)
		lamps[key].visible=flames[key].visible

func gardens() -> void:
	var foliage:=[[],[],[],[]]
	for i in 155:
		var x:=r(11.91,16.28)
		var z:=r(1.73,3.96)
		if absf(z-2.55)<.58: continue
		foliage[i%4].append(Vector4(x,.02,z,r(.36,.81)))
	for i in 144:
		var x:=r(-16.3,16.3)
		if absf(x)<5.4 or absf(x+9.14)<.63: continue
		foliage[i%4].append(Vector4(x,.02,r(-3.97,-3.43),r(.46,1.03)))
	plant_clusters(foliage)
	finish=Finish.ROCK
	for z in [1.68,3.94]: box(Vector3(14.07,.04,z),Vector3(4.32,.1,.164),STONE)
	for i in 420:
		var p:=Vector3(r(-15.3,15.5),.022,r(-3.47,3.4))
		if absf(p.x)<3. or absf(p.z)<1.38: continue
		var dx:=Vector3.RIGHT.rotated(U,r(0.,PI))*r(.035,.116)
		var dz:=dx.cross(U)*.36
		finish=Finish.PETAL
		quad(p+dx,p+dz,p-dx,p-dz,Color("ed9094"))
	flush("ApothecaryBeds",null,false)
