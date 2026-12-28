extends RefCounted
## A continuous circuit around the west abutment. Coordinates are in village space.
const HIGH := 1.8
const LOW := -2.16
const WATER := -2.49
const QUAY := .8
const EDGE := 3.14
const RAMP_TOP := -10.25
const RAMP_FOOT := -2.5
const NORTH := -12.95
const SOUTH := 5.65
const LOWER_STAIR := Rect2(-3.6,3.25,4.4,2.4)
const UPPER_STAIR := Rect2(-2.35,-6.55,2.7,4.)
const SLATE := Color("9b9c8e")
const PINE := Color("4c3731")
const CINNABAR := Color("8e4132")
const U := Vector3.UP

func banks() -> Array[Rect2]:
	return [
		Rect2(-29,-24,26.65,21.45),
		Rect2(-29,-2.55,29.42,5.8),
		Rect2(-29,3.25,25.4,12.75),
		Rect2(5.58,-24,28,40)
	]

func cleared(x: float,z: float) -> bool:
	if x>5.58: return z< -3.12 and x>6.76 and x<9.45
	if z>2.45: return x> -6.28
	if z< -2.32: return x> -2.66
	return x>.38

func ramp_y(z: float) -> float:
	return lerpf(LOW,HIGH,clampf((RAMP_FOOT-z)/(RAMP_FOOT-RAMP_TOP),0.,1.))

func boundaries(w) -> void:
	# XZ footprints of parapets and abutments. Keep the span clear at quay level.
	w.barrier(Vector3(-6.16,.5,5.),Vector3(.18,2.8,1.9))
	w.barrier(Vector3(-1.5,-.45,SOUTH+.07),Vector3(9.6,5,.14))
	w.barrier(Vector3(-1.5,-.55,3.21),Vector3(4.2,4.6,.12))
	# The central banks end below the planks so the same XZ is traversable twice.
	w.barrier(Vector3(.54,-1.83,.375),Vector3(.35,2.76,5.75))
	w.barrier(Vector3(.54,0,-6.375),Vector3(.35,6.2,7.75))
	w.barrier(Vector3(EDGE+.08,-1.83,1.575),Vector3(.16,2.76,8.15))
	w.barrier(Vector3(EDGE+.08,0,(-10.68+RAMP_FOOT)*.5),Vector3(.16,6.9,RAMP_FOOT+10.68))
	w.barrier(Vector3(EDGE+.08,0,-12.79),Vector3(.16,6.9,.54))
	w.ridge.gate(w,Vector3(EDGE+.08,0,-11.6),Vector3(.16,6.9,1.88))
	w.barrier(Vector3(-2.43,1.34,-7.8),Vector3(.16,4.7,10.6))
	w.barrier(Vector3(.4,1.9,NORTH-.1),Vector3(5.9,3,.2))

func floor_quad(w,label: String,a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	var surface:=ConcavePolygonShape3D.new()
	surface.set_faces(PackedVector3Array([a,b,c,a,c,d]))
	w.floor_surface(label,surface)

func terrace(w,label: String,rect: Rect2,front: float,back: float) -> void:
	var a:=Vector3(rect.position.x,back,rect.position.y)
	var b:=Vector3(rect.end.x,back,rect.position.y)
	var c:=Vector3(rect.end.x,front,rect.end.y)
	var d:=Vector3(rect.position.x,front,rect.end.y)
	floor_quad(w,label,a,b,c,d)
	w.finish=w.Finish.PAVING
	w.quad(a,b,c,d,Color.WHITE)
	w.finish=w.Finish.BRICK
	for edge in [[a,b],[b,c],[c,d],[d,a]]:
		var p: Vector3=edge[0]
		var q: Vector3=edge[1]
		w.quad(p,q,Vector3(q.x,-2.82,q.z),Vector3(p.x,-2.82,p.z),SLATE)

func stairs(w,rect: Rect2,top: float,bottom: float,count: int,east: bool) -> void:
	var start:=Vector3(rect.position.x,top,rect.position.y)
	var across:=Vector3.BACK*rect.size.y if east else Vector3.RIGHT*rect.size.x
	var run:=Vector3.RIGHT*rect.size.x if east else Vector3.BACK*rect.size.y
	var step: Vector3=(run+U*(bottom-top))/count
	var end:=start+step*count
	if east:
		floor_quad(w,"QuayStairs",start,end,end+across,start+across)
	else:
		floor_quad(w,"PavilionStairs",start,start+across,end+across,end)
	# The capsule follows a continuous incline through the centre of each tread.
	for i in count:
		var at:=start+step*(i+.5)
		var seam:=.43+.12*sin(float(i)*3.3)
		for pair in [[0.,seam],[seam,1.]]:
			var center: Vector3=at+across*((pair[0]+pair[1])*.5)
			var size: Vector3=run/count+across*(pair[1]-pair[0])
			w.finish=w.Finish.TREAD
			w.box(center-U*.119,size+U*.238-Vector3(.007,0,.007),SLATE.lightened(w.r(0.,.2)))
			w.box(center+run.normalized()*(run.length()/count*.46)-U*.02,
				across*(pair[1]-pair[0])+run.normalized()*.045+U*.048,Color("dac798"))
		for side in [0,1]:
			w.finish=w.Finish.BRICK
			w.box(at+across*side-U*.05,run/count+across.normalized()*.18+U*.39,SLATE)
			w.finish=w.Finish.ROCK
			w.box(at+across*side+U*.15,run/count+across.normalized()*.21+U*.055,SLATE)
	for side in [0,1]:
		var p: Vector3=start+across*side
		var q: Vector3=end+across*side
		w.finish=w.Finish.BRICK
		w.quad(p-U*.12,q-U*.12,Vector3(q.x,-2.7,q.z),Vector3(p.x,-2.7,p.z),SLATE)
		railing(w,p,q,4)

func railing(w,start: Vector3,end: Vector3,n: int) -> void:
	w.finish=w.Finish.WOOD
	for j in n+1:
		var p:=start.lerp(end,float(j)/n)
		w.terrace_contact(p,.41,.39,.76)
		w.box(p+U*.335,Vector3(.098,.78,.098),PINE)
		w.box(p+U*.09,Vector3(.158,.19,.158),CINNABAR)
		w.finish=w.Finish.BRONZE
		w.box(p+U*.69,Vector3(.146,.046,.146),w.GOLD)
		w.gem(p+U*.76,Vector3(.062,.076,.062),w.GOLD,7)
		w.finish=w.Finish.WOOD
	for h in [.28,.6]:
		w.beam(start+U*h,end+U*h,.075,.078,CINNABAR)

func beacon(w,p: Vector3) -> void:
	w.terrace_contact(p,.81,.64,.89)
	w.finish=w.Finish.ROCK
	w.box(p+U*.1,Vector3(.36,.2,.36),SLATE)
	w.finish=w.Finish.WOOD
	w.box(p+U*.47,Vector3(.115,.65,.115),PINE)
	w.lamp(p+U*.99)
	w.box(p+U*1.29,Vector3(.5,.083,.5),w.TILE)
	w.box(p+U*1.36,Vector3(.35,.07,.35),w.JADE)
	w.gem(p+U*1.44,Vector3(.084,.097,.084),w.GOLD,6)

func cliffs(w) -> void:
	# The west stair is recessed into the riverbank. Cap the exposed cuts.
	w.finish=w.Finish.BRICK
	w.box(Vector3(.39,-1.42,.35),Vector3(.18,2.83,5.8),SLATE)
	w.box(Vector3(-1.65,-1.43,3.19),Vector3(4.3,2.85,.12),SLATE)
	w.box(Vector3(-3.73,-1.42,10.8),Vector3(.28,2.82,10.35),SLATE)
	w.box(Vector3(-2.45,.8,-11),Vector3(.2,1.92,10.),SLATE)
	w.box(Vector3(5.77,-1.49,-4),Vector3(.42,2.91,40),SLATE)
	for x in [.42,5.56]:
		for z in [-1.08,1.08]:
			w.terrace_contact(Vector3(x,LOW,z),1.32,1.24,.93)
			w.finish=w.Finish.BRICK
			w.box(Vector3(x,-1.37,z),Vector3(.64,2.64,.68),SLATE)
			w.finish=w.Finish.ROCK
			w.box(Vector3(x,-.29,z),Vector3(.8,.22,.84),SLATE)
			w.finish=w.Finish.WOOD
			w.beam(Vector3(x,-.88,z),Vector3(x+signf(3.-x)*.98,.055,z),.18,.16,PINE)
	w.finish=w.Finish.ROCK
	for i in 50:
		var z: float=w.r(-17.,13.)
		var size: float=w.r(.32,.86)
		for j in 3:
			var y: float=-2.38+j*.82+w.r(-.26,.15)
			w.gem(Vector3(5.58+w.r(-.21,.12),y,z),Vector3(size*.85,.62,size*1.52),Color("667b72").lightened(w.r(.02,.24)),7,true)
	for i in 62:
		var z: float=w.r(-16.,-3.)
		var x: float=w.r(-3.35,-2.95)
		w.gem(Vector3(x,.5*w.r(.12,2.95),z),Vector3(.63,.68,.85),Color("63766a"),6,true)
	for i in 38:
		var x: float=w.r(-3.6,3.05)
		w.gem(Vector3(x,LOW-.48,w.r(5.7,6.9)),Vector3(.68,.58,.77),Color("546867"),7,true)

func plant_banks(w,stands: Array) -> void:
	# Reuse the four foliage batches, with roots on the new ledges.
	var saved=w.seedgen.state
	w.seedgen.seed=2502
	for side in [-1,1]:
		for j in 17:
			var ledge_x: float=4.35+side*w.r(.95,2.06)
			stands[j%4].append(Vector4(ledge_x,3.74+.62*absf(ledge_x-4.35),w.r(-15.91,-15.12),w.r(.78,1.63)))
	for i in 40:
		var sign_x: int=1 if i%2 else -1
		stands[i%4].append(Vector4(8.1+sign_x*w.r(1.23,1.74),-.025,w.r(-7.5,-3.54),w.r(.47,1.12)))
	for i in 32:
		var x: float=w.r(5.81,9.68)
		stands[i%4].append(Vector4(x,HIGH-.035,w.r(-12.97,-12.56),w.r(.51,1.17)))
	for i in 24:
		var x: float=w.r(5.14,5.66)
		stands[i%4].append(Vector4(x,-.13,w.r(-7.68,6.7),w.r(.42,1.14)))
	for i in 36:
		var z: float=w.r(-12.85,-2.9)
		var height: float=clampf((-z-2.55)*.45,0.,HIGH)
		stands[i%4].append(Vector4(w.r(-2.61,-2.35),height-.09,z,w.r(.42,.93)))
	for i in 20:
		var x: float=w.r(-3.42,3.06)
		stands[i%4].append(Vector4(x,LOW-.17,w.r(5.75,6.11),w.r(.39,.94)))
	for i in 12:
		var x: float=2.26 if i%2 else -2.33
		stands[i%4].append(Vector4(x+w.r(-.18,.18),HIGH-.06,w.r(-13.45,-12.93),w.r(.57,1.29)))
	w.seedgen.state=saved

func build(w) -> void:
	var saved=w.seedgen.state
	w.seedgen.seed=502
	terrace(w,"Waterside",Rect2(QUAY,RAMP_FOOT,EDGE-QUAY,SOUTH-RAMP_FOOT),LOW,LOW)
	terrace(w,"RiverSlope",Rect2(QUAY,RAMP_TOP,EDGE-QUAY,RAMP_FOOT-RAMP_TOP),LOW,HIGH)
	terrace(w,"PavilionCourt",Rect2(-2.35,NORTH,EDGE+2.35,RAMP_TOP-NORTH),HIGH,HIGH)
	terrace(w,"UpperWalk",Rect2(-2.35,RAMP_TOP,2.92,-6.55-RAMP_TOP),HIGH,HIGH)
	stairs(w,LOWER_STAIR,0.,LOW,13,true)
	stairs(w,UPPER_STAIR,HIGH,0.,11,false)
	# Stone plinth carries the pavilion beyond the playable terrace.
	w.finish=w.Finish.BRICK
	w.box(Vector3(-.22,-.54,-15.8),Vector3(5.78,4.55,5.75),SLATE)
	w.finish=w.Finish.PAVING
	w.box(Vector3(-.22,HIGH-.035,-15.825),Vector3(5.78,.07,5.75),SLATE)
	cliffs(w)
	w.flush("RockCut")
	for x in [QUAY,EDGE]:
		railing(w,Vector3(x,LOW,RAMP_FOOT),Vector3(x,HIGH,RAMP_TOP),7)
	railing(w,Vector3(EDGE,HIGH,RAMP_TOP),Vector3(EDGE,HIGH,-10.76),1)
	railing(w,Vector3(EDGE,LOW,SOUTH),Vector3(EDGE,LOW,RAMP_FOOT),7)
	railing(w,Vector3(QUAY,LOW,SOUTH),Vector3(EDGE,LOW,SOUTH),2)
	railing(w,Vector3(-2.35,HIGH,-6.55),Vector3(-2.35,HIGH,NORTH),6)
	railing(w,Vector3(.52,HIGH,-6.55),Vector3(.52,HIGH,RAMP_TOP),3)
	railing(w,Vector3(-6.05,0,SOUTH),Vector3(-3.6,0,SOUTH),3)
	railing(w,Vector3(2.62,HIGH,NORTH),Vector3(2.62,HIGH,-17.8),4)
	railing(w,Vector3(-3.6,0,3.18),Vector3(.15,0,3.18),4)
	for p in [Vector3(-3.65,0,3.19),Vector3(-3.65,0,5.64),Vector3(-2.4,0,-2.57),
			Vector3(.25,0,-2.57),Vector3(EDGE,LOW,3.22),Vector3(EDGE,LOW,-2.5),
			Vector3(EDGE,HIGH,-10.35),Vector3(-2.4,HIGH,-6.55),Vector3(.44,HIGH,-6.55)]:
		beacon(w,p)
	w.flush("RiversideBalustrades")
	w.seedgen.state=saved
