extends "region.gd"
## The open shore bypasses the northern hunting ground entirely.
@export var detection:Rect2
var pickups:Dictionary={}
var oar
var ledger_mesh

func assemble() -> void:
	seedgen.seed=16713
	slab(0,-.15,31.8,9.48)
	slab(7.2,-7.39,10.1,5.72)
	for side in [-1,1]: fence(15.65*side,0,.16,10)
	fence(0,4.44,31.6,.16)
	fence(-6.69,-4.77,18.15,.17)
	fence(13.84,-4.77,3.82,.17)
	for x in [2.33,12.05]: fence(x,-7.44,.15,5.5)
	fence(7.19,-10.11,9.9,.16)
	fence(-3.26,-4.09,3.58,1.66)
	fence(-10.52,-2.63,3.25,.61)
	fence(-6.77,-3.62,.83,.92)
	fence(4.91,-2.48,.21,.21)
	fence(10.29,3.93,1.48,.6)
	for side in [-1,1]:
		for z in [-1.8,1.8]: fence(side*14.94,z,.37,.37)
	shore()
	pavilion()
	bamboo()
	pickup_meshes()
	var reed:Vector3=signs.reedbed.at+Vector3.BACK*.26
	finish=Finish.WOOD
	beam(reed+Vector3(-.56,.12,.26),reed+Vector3(.54,.12,-.24),.11,.11,WOOD)
	box(reed+Vector3(-.48,.13,.23),Vector3(.54,.09,.32),Color("c88639"),Basis(U,.42))
	for j in 4: box(reed+Vector3(.27+.047*j,.13,-.13-.021*j),Vector3(.026,.147,.141),RED,Basis(U,.42))
	oar=flush("BrokenOar",null,false)
	var p:Vector3=signs.ledger.at+Vector3(.65,0,-.31)
	box(p+U*.1,Vector3(.72,.12,.47),Color("21414e"))
	finish=Finish.PLASTER
	for k in [-1,1]:
		box(p+Vector3(k*.17,.18,0),Vector3(.329,.04,.41),Color("fae3a6"))
		for j in 4: box(p+Vector3(k*.17-.09+.06*j,.21,0),Vector3(.021,.01,.25),DARK)
	ledger_mesh=flush("FerryLedger",null,false)
	oar.visible=false
	ledger_mesh.visible=false

func sync_river(awake:bool,progress:Dictionary) -> void:
	oar.visible=awake and not progress.has("reed")
	ledger_mesh.visible=awake

func sync_harvest(seen:Dictionary) -> void:
	for id in pickups:
		pickups[id].visible=not seen.get(id,false) and (id!="cord" or seen.basket)

func shore() -> void:
	quad(Vector3(-29,0,-25),Vector3(29,0,-25),Vector3(29,0,4.56),Vector3(-29,0,4.56),Color.WHITE)
	bank_material=shader("campaign/regions/forest_floor")
	bank_material.set_shader_parameter("shore",true)
	for key in ["earth","turf","paving","moss"]:
		bank_material.set_shader_parameter(key,load("res://art/tiles/%s.png"%key))
	flush("ShorePath",bank_material,false)
	quad(Vector3(-32,-.31,4.2),Vector3(32,-.31,4.2),Vector3(32,-.31,24),Vector3(-32,-.31,24),Color.WHITE)
	var lake=shader("water")
	lake.set_shader_parameter("stones",preload("res://art/tiles/slate.png"))
	flush("LotusLake",lake,false)
	finish=Finish.ROCK
	box(Vector3(0,-.49,4.45),Vector3(50,.96,.2),Color("34483e"))
	for i in 75:
		var x:float=-21.+i*.57
		gem(Vector3(x,-.29,r(4.37,4.66)),Vector3(r(.36,.72),r(.31,.62),r(.32,.64)),Color("678375").darkened(r(.16,.52)),7,true)
	flush("ShoreStones")
	finish=Finish.PETAL
	for j in 155:
		var center:float=[-13.,-8.48,-1.,5.,11.][j%5]
		var pos:=Vector3(center+r(-1.83,1.83),-.264,r(5.,7.9))
		var size:=r(.143,.36)
		var tint:=Color("437d51").lerp(Color("91b950"),r(.05,.84))
		for i in 11:
			var a:=Vector3.RIGHT.rotated(U,i*PI/6.)*size
			tri(pos,pos+a,pos+a.rotated(U,PI/6.),tint)
		if j%5: continue
		for i in 9:
			var axis:=Vector3.RIGHT.rotated(U,i*TAU/9.)
			var mid:=pos+axis*.092+U*.132
			var width:=axis.cross(U)*.069
			quad(pos,mid+width,pos+axis*.18+U*r(.16,.32),mid-width,Color("ffb3bb").lightened(r(.01,.43)))
		gem(pos+U*.15,Vector3(.064,.061,.064),GOLD,5)
	flush("WaterLilies",null,false)

func pavilion() -> void:
	origin=Vector3(-3.26,0,-4.76)
	finish=Finish.PLANK
	for j in 10: box(Vector3(0,.086,-1.21+j*.264),Vector3(3.81,.21,.257),Color("ac7342"))
	for x in [-1.67,1.67]:
		for z in [-1.14,1.16]:
			box(Vector3(x,1.55,z),Vector3(.17,3.12,.19),RED)
			for y in [.38,.57,2.59,2.85]:
				box(Vector3(x,y,z),Vector3(.264,.072,.264),GOLD)
		lamp(Vector3(x*.7,2.07,1.08))
		box(Vector3(x,.55,0),Vector3(.11,.19,2.43),WOOD)
	box(Vector3(0,2.75,1.16),Vector3(3.72,.23,.2),WOOD)
	box(Vector3(0,.67,-1.12),Vector3(3.62,.21,.16),WOOD)
	panel(Vector3(0,2.78,1.28),2.94,.2,Finish.ORNAMENT,Vector2(4,1))
	roof(2.85,2.46,1.71,.89)
	flush("TeaShelter")
	origin=Vector3.ZERO
	light(Vector3(-3.2,1.97,-3.33),4.1,1.24)
	for side in [-1,1]:
		for z in [-1.8,1.8]:
			var p:=Vector3(14.94*side,0,z)
			var east:bool=side>0
			finish=Finish.BRICK if east else Finish.WOOD
			box(p+U*1.28,Vector3(.36,2.56,.36),STONE if east else WOOD)
			for y in [.26,.44,2.27,2.47]:
				box(p+U*y,Vector3(.51,.12,.51),TILE if east else GOLD)
			box(p+U*2.57,Vector3(1.15,.096,.13),DARK)
			lamp(p+U*2.14-Vector3.RIGHT*side*.43)
	for j in 14:
		var z:float=-1.8+j*3.6/14.
		var a:=Vector3(14.94,2.68-.43*sin(PI*j/14.),z)
		var b:=Vector3(14.94,2.68-.43*sin(PI*(j+1)/14.),z+3.6/14.)
		beam(a,b,.035,.035,GOLD)
		if j%3==1:
			var low:=a-U*.39
			beam(a,low,.068,.018,RED)
			gem(low,Vector3(.062,.087,.062),GOLD,6)
	finish=Finish.WOOD
	box(Vector3(4.91,.78,-2.48),Vector3(.17,1.56,.16),WOOD)
	box(Vector3(4.91,1.34,-2.48),Vector3(1.26,.31,.16),DARK,Basis(Vector3.BACK,.11))
	for j in 3:
		beam(Vector3(4.68+j*.116,1.21,-2.39),Vector3(4.85+j*.116,1.46,-2.39),.035,.03,GOLD)
	beam(Vector3(-12,.27,-2.58),Vector3(-9,.34,-2.64),.58,.58,DARK)
	beam(Vector3(-11.16,.34,-2.61),Vector3(-11.53,.98,-2.62),.19,.19,WOOD)
	gem(Vector3(10.32,.12,3.96),Vector3(.88,.61,.53),Color("516b51"),7,true)
	flush("Waymarks")

func bamboo() -> void:
	for i in 44:
		tree(i*1.09-22.,r(-19.,-14.2),r(6.4,10.6),3 if i%3 else 2,r(.48,.86))
	for i in 41:
		var x:=r(-19,20)
		var z:=r(-14,-11) if x>1.55 and x<13 else r(-8.7,-5.65)
		tree(x,z,r(5.8,9.7),3 if i%5 else 2,r(.62,1.02))
	for p in [[-12.5,-4.7,6.4,4],[-6.83,-3.98,5.5,2],[.96,-5.1,6.52,1],[12.84,-5.81,7.3,4],[7.31,-11.8,6.56,1]]:
		tree(p[0],p[1],p[2],p[3])
	for side in [-1,1]:
		for j in 10: tree(side*r(18.35,20.8),r(-5.2,1.5),r(5,8),3,r(.72,1.))
	var stands:=[[],[],[],[]]
	for i in 530:
		var x:=r(-18.,18.)
		var z:=r(4.,4.54) if i%2 else r(-5.5,-4.34)
		if z<0 and x>2.1 and x<12.35: z-=5.57
		if z<0 and absf(x+3.3)<2.2: continue
		stands[i%4].append(Vector4(x,-.032,z,r(.41,1.02)))
	for side in [2.11,12.31]:
		for i in 72:
			stands[i%4].append(Vector4(side+r(-.22,.22),-.032,r(-10.,-4.7),r(.36,1.33)))
	plant_clusters(stands)
	finish=Finish.ROCK
	for i in 76:
		var x:=r(-17.,19.)
		var z:=r(-5.26,-4.97)
		if x>1.83 and x<12.54: z-=5.76
		if absf(x+3.2)<2.27: continue
		gem(Vector3(x,0,z),Vector3(r(.33,1.2),r(.28,1.35),r(.34,.66)),Color("64836a").darkened(r(.1,.54)),7,true)
	flush("GroveRocks")
	finish=Finish.BAMBOO
	for j in 72:
		var x:=r(-16,17)
		if absf(x+3.22)<2.: continue
		var p:=Vector3(x,0,r(-6.3,-5.2)- (5.55 if x>1.7 and x<12.6 else 0.))
		var v:=Vector3(r(-.12,.12),.73,r(-.04,.04))
		for i in 10:
			beam(p,p+v,.096,.096,Color("568152"))
			box(p,Vector3(.115,.046,.115),Color("b1ba69"))
			p+=v
	flush("Canes")

func pickup_meshes() -> void:
	for id in signs:
		var p:Vector3=signs[id].at
		if not signs[id].get("collect",false): continue
		if id=="cord": woven_loop(p,false)
		elif id=="recipe":
			finish=Finish.PLASTER
			box(p+U*.04,Vector3(.67,.052,.49),Color("f6d78c"),Basis(U,.24))
			for i in 5: box(p+Vector3(-.18+i*.093,.075,0),Vector3(.026,.014,.21),DARK)
			gem(p+Vector3(.18,.082,.065),Vector3(.082,.013,.076),RED,8)
			light(p+U*.46,1.35,.72)
		else:
			for i in 5:
				var at:=p+Vector3.RIGHT.rotated(U,i*TAU/5.)*(.18+i*.051)
				var h:=.38 if i==0 else r(.16,.27)
				finish=Finish.PLASTER
				beam(at,at+U*h,.098,.084,Color("ffe2a4"))
				finish=Finish.PETAL
				gem(at+U*h*.92,Vector3(h*.82,h*.17,h*.82),Color("ffda89"),9)
				gem(at+U*h*1.08,Vector3(h*.78,h*.375,h*.78),Color("ff9225"),9)
				finish=Finish.PETAL
				for j in 5:
					var offset:=Vector3.RIGHT.rotated(U,TAU*j/5.)*h*.49
					gem(at+U*h*1.396+offset,Vector3(.026,.016,.025),Color("fff1b4"),5)
				shade_at(at,h,h)
		pickups[id]=flush(id,null,false)
