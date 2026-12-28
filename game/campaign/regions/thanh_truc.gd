extends "region.gd"
## A sheltered herb path, a single crossing and an open eastern clearing.
var carrier
var strap_mesh

func sync_harvest(seen:Dictionary) -> void:
	carrier.visible=not seen.basket
	strap_mesh.visible=seen.basket and not seen.strap

func assemble() -> void:
	seedgen.seed=82017
	slab(-8.1,.13,12.1,7.6)
	slab(-5.16,-5.03,3.55,3.66)
	slab(0,0,4.56,2.76)
	slab(9.21,.13,14.21,7.6)
	fence(-14,0,.17,8)
	fence(16.28,0,.17,8)
	fence(3.6,-2.88,.21,.21)
	for z in [-1.42,1.42]: fence(-13.48,z,.22,.22)
	fence(-10.45,-3.53,7.14,.16)
	fence(-2.8,-3.53,1.36,.16)
	fence(-5.16,-6.78,3.6,.16)
	for x in [-6.93,-3.39]: fence(x,-5.1,.17,3.34)
	fence(9.2,-3.53,14.34,.16)
	fence(-8.1,3.81,12.,.18)
	fence(9.22,3.81,14.32,.18)
	for side in [-1,1]:
		for k in [-1,1]:
			fence(2.2*side,2.56*k,.16,2.55)
		fence(0,1.36*side,4.54,.14)
	floor_and_stream()
	crossing_deck()
	stone_mouth()
	grove()
	traces()

func floor_and_stream() -> void:
	for pair in [[-29.,-2.14],[2.14,29.]]:
		var a:float=pair[0]
		var b:float=pair[1]
		quad(Vector3(a,0,-25),Vector3(b,0,-25),Vector3(b,0,19),Vector3(a,0,19),Color.WHITE)
	bank_material=shader("campaign/regions/forest_floor")
	for key in ["earth","turf","paving","moss"]:
		bank_material.set_shader_parameter(key,load("res://art/tiles/%s.png"%key))
	flush("MossPath",bank_material,false)
	# The stream and spray shaders use local coordinates around their original axis.
	quad(Vector3(1.2,-.55,-17),Vector3(7.4,-.55,-17),Vector3(7.4,-.55,17),Vector3(1.2,-.55,17),Color.WHITE)
	var stream_mat=shader("water")
	stream_mat.set_shader_parameter("stones",preload("res://art/tiles/slate.png"))
	flush("BambooRun",stream_mat,false).position.x=-4.34
	quad(Vector3(3.22,-2.55,-.5),Vector3(5.46,-2.55,-.5),Vector3(5.46,4.27,-1.2),Vector3(3.22,4.27,-1.2),Color.WHITE)
	flush("Falls",shader("falls"),false).position=Vector3(-4.34,1.8,-6.94)
	var spray:=MeshInstance3D.new()
	spray.mesh=QuadMesh.new()
	spray.mesh.size=Vector2(4.21,2.33)
	spray.position=Vector3(0,.18,-7.17)
	spray.material_override=shader("spray")
	add_child(spray)
	finish=Finish.ROCK
	for side in [-1,1]:
		box(Vector3(side*2.26,-.61,0),Vector3(.34,1.2,36),Color("374743"))
		for i in 31:
			var z:float=-9.+i*.63
			var high:=r(.36,.83) if absf(z)>1.72 else .17
			gem(Vector3(side*r(1.84,2.19),-.43,z),Vector3(r(.44,.65),high,r(.53,.88)),Color("657763").darkened(r(.08,.44)),7,true)
		for i in 10:
			var x:float=side*r(1.65,3.69)
			gem(Vector3(x,.39,r(-10.8,-8.35)),Vector3(r(.86,1.83),r(2.6,6.2),1.68),Color("566e66").darkened(r(0,.37)),8,true)
	box(Vector3(0,2.49,-9.71),Vector3(4.7,6.88,2.89),Color("344944"))
	flush("Ravine")

func crossing_deck() -> void:
	finish=Finish.PLANK
	for i in 22:
		box(Vector3((i-10.5)*.213,-.084,0),Vector3(.205,.18,r(2.78,2.95)),Color("b2804b").darkened(r(.02,.27)))
	for side in [-1,1]:
		var z:float=1.33*side
		finish=Finish.WOOD
		box(Vector3(0,-.26,z),Vector3(5.1,.26,.22),DARK)
		for x in [-2.23,0,2.23]:
			var h:=1.32 if x!=0 else .83
			box(Vector3(x,.16,z),Vector3(.16,h*1.57,.16),WOOD)
			for y in [.1,.56,.62,h*.82]:
				box(Vector3(x,y,z),Vector3(.191,.041,.191),GOLD)
			if x!=0:
				lamp(Vector3(x,1.37,z))
				light(Vector3(x,1.41,z),2.5,.94)
		finish=Finish.BAMBOO
		for h in [.34,.68]:
			beam(Vector3(-2.27,h,z),Vector3(2.27,h,z),.078,.074,Color("999657"))
		for i in 11:
			var x:float=-2.08+i*.415
			beam(Vector3(x,.32,z),Vector3(x+.28,.69,z),.043,.052,GOLD)
	flush("BambooBridge")

func stone_mouth() -> void:
	const CENTER=13.26
	finish=Finish.ROCK
	for i in 26:
		var x:=r(7.78,20.)
		var h:=r(1.98,5.46)
		gem(Vector3(x,h*.26,r(-7.84,-6.55)),Vector3(1.74,h,1.43),Color("536962").darkened(r(.12,.56)),8,true)
	gem(Vector3(CENTER,1.26,-4.74),Vector3(1.98,2.23,.52),Color("06141c"),10)
	for i in 13:
		var angle:=PI*i/12.
		var p:=Vector3(CENTER+2.03*cos(angle),.41+2.42*sin(angle),-4.46)
		var radius:=Vector3(r(.65,1.09),r(.73,1.32),r(.63,1.09))
		gem(p,radius,Color("687972").darkened(r(.12,.44)),7,true)
		if i%2==0: gem(p+U*radius.y*.79,radius*Vector3(.82,.22,.81),Color("688045"),7,true)
	for side in [-1,1]:
		for j in 4:
			gem(Vector3(CENTER+side*r(1.53,2.37),.23,-3.87+j*.14),Vector3(.63,.55,.67),Color("536052"),6,true)
	for j in 6:
		box(Vector3(CENTER,-.07,-4.04+j*.245),Vector3(2.5-j*.1,.17,.236),Color("647368"),Basis(U,r(-.045,.045)))
	# Trailing vines break up the arch silhouette.
	finish=Finish.BAMBOO
	for i in 33:
		var x:=r(-2.36,2.36)
		var top:=3.47-.24*x*x
		var p:=Vector3(CENTER+x,top,-3.57)
		for j in seedgen.randi_range(4,10):
			var q:=p+Vector3(r(-.1,.1),-.165,r(-.05,.05))
			beam(p,q,.022,.021,Color("344c34"))
			var dir:=Vector3(.16 if j%2 else -.16,-.13,.04)
			var mid:=p+dir*.5
			quad(p,mid+U*.077,p+dir,mid-U*.077,Color("839843").darkened(r(.04,.55)))
			p=q
	flush("HiddenOpening")
	# A narrow opening. The back of the cave is deliberately out of view.
	var recess=shader("campaign/regions/fissure")
	recess.set_shader_parameter("origin",Vector3(CENTER,0,-3.96))
	gem(Vector3(CENTER,.45,-3.96),Vector3(.87,1.34,.13),Color.WHITE,10)
	flush("Fissure",recess,false)
	finish=Finish.ROCK
	for side in [-1,1]:
		for j in 6:
			var x:float=side*(.85-.017*j*j)
			var p:=Vector3(CENTER+x,.08+j*.326,-3.77)
			gem(p,Vector3(r(.18,.33),.42,.27),Color("324c45").darkened(r(.14,.56)),7,true)
	for j in 3:
		box(Vector3(CENTER,.11-.035*j,-3.73+.17*j),Vector3(1.24+j*.23,.112,.21),Color("415953"))
	flush("Threshold")
	var glow:=OmniLight3D.new()
	glow.position=Vector3(CENTER,1.16,-3.46)
	glow.light_color=Color("5afdda")
	glow.light_energy=1.6
	glow.omni_range=2.34
	add_child(glow)

func grove() -> void:
	for i in 45:
		tree(-23.+i*1.08,r(-16,-9.5),r(6.1,10.6),3 if i%3 else 2,r(.48,.89))
	for i in 41:
		var x:=r(-18.,21.)
		if absf(x)<1.41 or absf(x+5.2)<1.46 or absf(x-13.26)<2.9: continue
		tree(x,r(-7.,-4.52),r(4.9,8.7),3,r(.59,1.03))
	for side in [-1,1]:
		for i in 7:
			tree((-15.78 if side<0 else 17.82)+side*r(.02,2.1),r(-3.43,3.52),r(5.5,8.5),3,r(.68,.95))
	var stands:=[[],[],[],[]]
	for i in 660:
		var x:=r(-18.,20.)
		var z:=r(3.69,6.42) if i%2 else r(-5.17,-3.28)
		if absf(x)<2.14 or (z<0 and (absf(x+5.16)<1.75 or absf(x-13.26)<1.56)): continue
		stands[i%4].append(Vector4(x,-.033,z,r(.38,1.22)))
	for i in 220:
		var x:=r(-17.,19.)
		var z:=r(-3.64,3.73)
		if absf(x)<2.45 or (x> -13.94 and x<16.15 and (absf(z)<2.83 or absf(x+5.16)<1.78)): continue
		stands[i%4].append(Vector4(x,-.02,z,r(.32,.86)))
	plant_clusters(stands)
	finish=Finish.ROCK
	for i in 110:
		var x:=r(-17,19.)
		if absf(x)<2.24 or absf(x+5.2)<1.79 or absf(x-13.26)<1.36: continue
		var z:=r(-4.92,-3.85) if i%2 else r(3.98,4.81)
		var w:=r(.24,.92)
		gem(Vector3(x,-.06,z),Vector3(w,w*r(.35,1.2),w*.73),Color("718068").darkened(r(.14,.53)),6,true)
		shade_at(Vector3(x,0,z),w*1.37,w)
	flush("MossRocks")
	finish=Finish.BAMBOO
	for i in 128:
		var x:=r(-17.,19.)
		var z:=r(-6.26,-3.84)
		if absf(x)<2.23 or absf(x-13.26)<2.63: continue
		if absf(x+5.16)<1.87: z-=3.48
		var p:=Vector3(x,-.08,z)
		var v:=Vector3(r(-.14,.14),.73,r(-.05,.06))
		var w:=r(.06,.146)
		var green:=Color("254c47").lerp(Color("94aa50"),r(.04,.88))
		shade_at(p,.72,.45)
		for j in seedgen.randi_range(7,12):
			beam(p,p+v,w,w,green)
			box(p,Vector3(w*1.15,.048,w*1.15),green.lightened(.25))
			p+=v
			if j<2 or j%2: continue
			var tip:=p+Vector3(r(-1.12,1.12),r(.1,.48),r(-.19,.26))
			beam(p,tip,.028,.023,green)
			for k in 7:
				var a:=p.lerp(tip,.2+k*.13)
				var dir:=Vector3(r(-.42,.42),r(-.46,.04),r(-.23,.26))
				var mid:=a+dir*.47+U*.063
				quad(a,mid+U*.043,a+dir,mid-U*.043,green.lightened(r(.01,.31)))
	flush("TallBamboo")

func traces() -> void:
	finish=Finish.WOOD
	for v in [Vector3(-13.48,0,-1.42),Vector3(-13.48,0,1.42),Vector3(3.6,0,-2.88)]:
		box(v+U*1.3,Vector3(.19,2.6,.19),WOOD)
		box(v+U*2.48,Vector3(1.36,.14,.19),DARK)
		lamp(v+Vector3(.48,2.04,0))
		shade_at(v,.54,.42)
		light(v+U*2,3.72,1.48)
	for i in 3:
		var p:=Vector3(3.51,.8+.11*i,-2.769)
		beam(p,p+Vector3(.175,.23,0),.026,.025,Color("f8bf77"))
	flush("TrailPosts")
	carrier=basket_prop(signs.basket.at+Vector3.FORWARD*.51,false)
	woven_loop(signs.strap.at,true)
	strap_mesh=flush("LooseStrap",null,false)
	finish=Finish.PETAL
	for i in 820:
		var x:=r(-14.5,16.74)
		var z:=r(-3.52,3.68)
		if absf(x)<2.36 or (absf(z)<1.72 and i%3): continue
		var p:=Vector3(x,.012,z)
		var dx:=Vector3.RIGHT.rotated(U,r(0.,PI))*r(.052,.162)
		var dz:=dx.cross(U)*.22
		quad(p+dx,p+dz,p-dx,p-dz,Color("afae53").darkened(r(.02,.47)))
	for i in 12:
		var p:=Vector3(-8.72+.46*i,.014,-1.15+.09*i+.12*(1 if i%2 else -1))
		gem(p,Vector3(.108,.006,.112),Color("53422a"),6)
		for j in 3:
			gem(p+Vector3(.117,.001,(j-1)*.078),Vector3(.066,.005,.035),Color("4b3629"),5)
	flush("Trail",null,false)
