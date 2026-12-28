extends RefCounted
const U=Vector3.UP
const Path=preload("res://game/crossing.gd")
const WOOD=Color("85513b")
const ROCK=Color("95a29a")

func gate(w,p: Vector3,size: Vector3):
	var guard:=StaticBody3D.new()
	guard.collision_layer=w.Motor.GATE_LAYER
	guard.collision_mask=0
	var col:=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=size
	guard.add_child(col)
	guard.position=p
	w.add_child(guard)

func build(w):
	var saved=w.seedgen.state
	w.seedgen.seed=5301
	var r=w.route
	var lip=Path.LIP
	var x=Path.FOOT.x
	# Narrow passage into the eastern combat clearing.
	for side in [-1,1]:
		w.barrier(Vector3(x+side*1.3,1.,-5.63),Vector3(.16,3.,4.62))
	w.barrier(Vector3(7.66,2.1,-13.06),Vector3(4.32,3.5,.2))
	w.barrier(Vector3(9.79,2.,-10.35),Vector3(.18,3.8,5.4))
	w.barrier(Vector3(5.49,2.,-9.22),Vector3(.18,3.8,3.))
	w.barrier(Vector3(5.49,2.,-12.82),Vector3(.18,3.8,.55))
	for px in [6.38,9.27]:
		w.barrier(Vector3(px,1.6,lip),Vector3(1.52 if px<8. else .82,4.,.14))
	gate(w,Vector3(5.49,2.,-11.63),Vector3(.18,3.8,1.96))
	gate(w,Vector3(x,1.6,lip),Vector3(2.,4.,.14))
	r.terrace(w,"JadeShelf",Rect2(5.58,r.NORTH,4.12,lip-r.NORTH),r.HIGH,r.HIGH)
	r.railing(w,Vector3(5.63,1.8,-10.75),Vector3(5.63,1.8,lip),3)
	r.railing(w,Vector3(5.63,1.8,r.NORTH),Vector3(9.7,1.8,r.NORTH),4)
	r.railing(w,Vector3(9.68,1.8,r.NORTH),Vector3(9.68,1.8,lip),5)
	r.railing(w,Vector3(5.63,1.8,lip),Vector3(7.47,1.8,lip),2)
	r.railing(w,Vector3(8.72,1.8,lip),Vector3(9.68,1.8,lip),1)
	for side in [-1,1]:
		var rail:=Vector3(x+side*.48,0.,lip+.12)
		w.terrace_contact(rail,.51,.62,.86)
		w.terrace_contact(rail+U*1.8,.56,.58,.72)
		w.finish=w.Finish.WOOD
		w.box(rail+U*1.13,Vector3(.12,2.34,.13),WOOD)
		w.finish=w.Finish.BRONZE
		for h in [.12,.88,1.72,2.24]:
			w.box(rail+U*h,Vector3(.15,.085,.16),w.GOLD)
		w.gem(rail+U*2.34,Vector3(.09,.13,.09),w.GOLD,8)
	w.finish=w.Finish.WOOD
	for i in 7:
		w.box(Vector3(x,.13+i*.267,lip+.17),Vector3(1.1,.098,.11),Color("c18b59"))
	# Paired gold inlays mark the safe takeoff and landing.
	for site in [Path.EAST,Path.WEST]:
		var dir:=signf(4.-site.x)
		for i in 2:
			for side in [-1,1]:
				var mid: Vector3=site+U*.016+Vector3.RIGHT*dir*(.27+.17*i)
				w.finish=w.Finish.BRONZE
				w.beam(mid,mid+Vector3(-dir*.21,0,side*.35),.052,.028,w.GOLD)
	for p in [Vector3(3.12,1.8,-12.62),Vector3(5.62,1.8,-12.62),Vector3(5.62,1.8,-10.56),Vector3(9.32,1.8,-8.1),Vector3(6.96,0,-6.97)]:
		r.beacon(w,p)
	w.flush("BambooPass")
	# Jointed rock outcrops. Offset the strata and soften the silhouette with scree.
	w.finish=w.Finish.ROCK
	for i in 12:
		var px: float=1.52+i*.55
		var crest: float=3.55+absf(px-4.33)*.67+w.r(-.31,.27)
		for j in 5:
			var size: float=w.r(.83,1.16)
			var p:=Vector3(px,-1.86+j*crest*.33,-15.84+w.r(-.48,.14))
			w.gem(p,Vector3(size,1.35,size),ROCK.lightened(w.r(.01,.31)),8,true)
	for side in [-1,1]:
		for i in 17:
			var p:=Vector3(4.34+side*w.r(1.24,1.78),w.r(-2.17,3.9),w.r(-14.98,-14.33))
			w.gem(p,Vector3(.62,.81,.61),ROCK,7,true)
		for i in 22:
			var p:=Vector3(x+side*w.r(1.68,2.16),w.r(.08,.9),w.r(-7.89,-6.34))
			w.gem(p,Vector3(.61,.79,.66),ROCK,7,true)
	for i in 27:
		var s: float=w.r(.15,.57)
		var at:=Vector3(4.34+(-1. if i%2 else 1.)*w.r(.79,1.17),-2.48,w.r(-14.28,-12.24))
		w.gem(at,Vector3(s,s*.82,s),ROCK,7,true)
	w.flush("MistCliffs")
	for group in [[1.57,4.4,-16.5,4.65,2],[6.52,4.37,-16.25,5.62,2],[8.14,4.12,-16.45,4.14,4],[4.1,3.6,-18.94,4.3,3],[2.62,3.64,-16.,2.5,3]]:
		w.tree(group[0],group[2],group[3],group[4],.86,group[1])
	var left:=Vector3(3.36,r.WATER,-13.45)
	var right:=left+Vector3.RIGHT*1.96
	var crest:=Vector3(0,6.64,-.88)
	w.quad(left,right,right+crest,left+crest,Color.WHITE)
	w.flush("SilverFalls",w.shader("falls"),false)
	var spray=MeshInstance3D.new()
	spray.mesh=QuadMesh.new()
	spray.mesh.size=Vector2(2.62,2.22)
	spray.position=Vector3(4.34,-1.84,-12.96)
	spray.material_override=w.shader("spray")
	spray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(spray)
	w.seedgen.state=saved
