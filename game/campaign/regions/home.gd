extends "region.gd"

func assemble() -> void:
	slab(0,0,10.6,6.4)
	fence(0,-2.46,11,.14)
	fence(0,3.13,11,.18)
	for side in [-1,1]: fence(side*5.2,0,.2,6.3)
	finish=Finish.PLANK
	for j in 19:
		for i in 4:
			box(Vector3((i-1.5)*2.67,-.103,-2.63+j*.323),Vector3(2.66,.2,.318),Color("a87649").darkened(r(.02,.2)))
	finish=Finish.PLASTER
	box(Vector3(0,2.,-2.83),Vector3(10.81,4.4,.28),Color("e8c481"))
	for side in [-1,1]:
		box(Vector3(side*5.43,1.25,.1),Vector3(.28,3.1,6.31),Color("b97f53"))
	finish=Finish.WOOD
	for h in [.15,.85,3.22,3.66,4.12]:
		box(Vector3(0,h,-2.59),Vector3(11,.16,.19),DARK)
		for side in [-1,1]: box(Vector3(5.32*side,h*.67,0),Vector3(.24,.15,6.7),WOOD)
	for x in [-5.25,-2.21,2.21,5.25]:
		box(Vector3(x,2,-2.48),Vector3(.24,4.34,.27),WOOD)
		for h in [.21,3.3,3.7]:
			box(Vector3(x,h,-2.48),Vector3(.34,.11,.35),GOLD)
	for x in [-1.46,0,1.46]:
		panel(Vector3(x,2.09,-2.62),1.37,2.17,Finish.SCREEN)
	for x in [-2.18,-.73,.73,2.18]: box(Vector3(x,2.01,-2.53),Vector3(.08,2.3,.16),DARK)
	panel(Vector3(0,3.46,-2.41),9.95,.29,Finish.ORNAMENT,Vector2(8,1))
	for x in [-4.84,-1.99,1.99,4.84]:
		lamp(Vector3(x,2.66,-1.96))
		light(Vector3(x,2.31,-1.56),3.65,1.16)
	for side in [-1,1]:
		var x: float=3.66*side
		fence(x,-2.03,2.49,1.19)
		for h in [.11,.92,1.74,2.57]:
			box(Vector3(x,h,-2.11),Vector3(2.64,.085,.76),WOOD)
			if h>2.: continue
			for i in 5:
				var c:= Vector3(x+(i-2)*.47,h+.25,-2.04)
				var color:Color=[JADE,RED,DARK,Color("ebd192")][seedgen.randi()%4]
				finish=Finish.BRONZE
				gem(c,Vector3(.181,r(.19,.27),.18),color,10)
				box(c+U*.228,Vector3(.17,.066,.16),GOLD)
			finish=Finish.WOOD
		for dx in [-1.24,1.24]: box(Vector3(x+dx,1.33,-1.83),Vector3(.09,2.69,.09),DARK)
	for x in [-4.99,4.99]:
		for z in [-1.19,1.46,3.12]:
			box(Vector3(x,1.79,z),Vector3(.22,3.64,.22),DARK)
			fence(x,z,.24,.24)
			box(Vector3(x,.12,z),Vector3(.42,.26,.42),STONE)
	# Apothecary work bench, with herb trays, a mortar and stacked papers.
	fence(-3.19,.09,2.16,1.32)
	box(Vector3(-3.19,.78,.09),Vector3(2.17,.13,1.28),Color("996541"))
	for x in [-4.08,-2.3]:
		for z in [-.42,.63]: box(Vector3(x,.37,z),Vector3(.13,.77,.14),DARK)
	for i in 24:
		gem(Vector3(r(-4.12,-3.54),.88,r(-.36,.32)),Vector3(.12,.05,.06),JADE.lightened(r(0,.3)),5)
	gem(Vector3(-3.11,.98,.28),Vector3(.26,.19,.26),STONE,12)
	beam(Vector3(-3.1,1,.26),Vector3(-2.89,1.44,.36),.09,.09,WOOD)
	for j in 4:
		box(Vector3(-2.53,.88+j*.053,-.11),Vector3(.53,.049,.57),Color("ecd898"),Basis(U,r(-.27,.27)))
	# Woven runner, a raised sleeping mat and a rolled quilt.
	finish=Finish.PLASTER
	for i in 3:
		box(Vector3(0,.004+i*.006,.21),Vector3(3.45-i*.18,.007,4.1-i*.19),[RED,GOLD,JADE.darkened(.46)][i])
	for side in [-1,1]:
		for i in 15:
			box(Vector3(-1.42+i*.203,.024,.21+1.7*side),Vector3(.09,.009,.09),GOLD,Basis(U,PI*.25))
	finish=Finish.WOOD
	fence(3.71,.41,1.81,3.11)
	box(Vector3(3.71,.26,.41),Vector3(1.81,.54,3.11),WOOD)
	box(Vector3(3.71,.56,.41),Vector3(1.73,.09,3.02),Color("edd29d"))
	box(Vector3(3.71,.65,.91),Vector3(1.69,.14,1.91),JADE.darkened(.32))
	for z in [.08,.18,1.68,1.78]:
		box(Vector3(3.71,.728,z),Vector3(1.7,.018,.04),GOLD)
	gem(Vector3(3.71,.72,-.74),Vector3(.67,.19,.27),Color("f9de9b"),12)
	flush("MedicineRoom")
	light(Vector3(0,3.03,.66),6.,1.32)
