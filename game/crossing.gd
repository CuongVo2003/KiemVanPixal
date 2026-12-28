extends RefCounted
## Endpoints are on the walkable side of each guard. Release only the gate
## layer during the authored motion. Terrain and solid walls stay collidable.
const WEST=Vector3(2.53,1.8,-11.6)
const EAST=Vector3(6.22,1.8,-11.6)
const TOP=Vector3(8.1,1.8,-8.48)
const FOOT=Vector3(8.1,0,-7.12)
const LIP=-7.8
const SITES=[WEST,EAST,TOP,FOOT]
const PROMPTS=["Nhảy sang rừng trúc","Nhảy về Thủy Đình","Bám thang  ·  S xuống","Bám thang  ·  W lên"]
var active:=false
var index:=-1
var time:=0.
var duration:=0.
var start:=Vector3.ZERO
var finish:=Vector3.ZERO
var rung:=0
var armed:=-1

func on_ladder() -> bool:
	return active and index>=2

func interact(g) -> bool:
	if armed>=0:
		armed=-1
		return true
	var site:=nearby(g)
	if site<2: return begin(g)
	# E prepares the grip. Keep collision, gravity and enemy AI until movement.
	armed=site
	g.motor.stop_running()
	return true

func try_grip(g,dir: Vector3) -> bool:
	if armed<0: return false
	var toward:=1. if armed==2 else -1.
	if nearby(g)!=armed or dir.z*toward<0. or dir.x!=0.:
		armed=-1
		return false
	if dir.z==0.: return false
	armed=-1
	return begin(g)

func nearby(g) -> int:
	if active or g.mode!="play" or g.move!="" or not g.motor.is_on_floor(): return -1
	for i in SITES.size():
		if g.hero.distance_to(SITES[i])<1.06: return i
	return -1

func begin(g) -> bool:
	var site:=nearby(g)
	if site<0: return false
	if site==3 and g.ai=="leap" and g.hero.distance_to(g.enemy)<1.8:
		g.say("Né cú vồ trước khi leo")
		return true
	index=site
	start=g.hero
	finish=SITES[index^1]
	var ray:=PhysicsRayQueryParameters3D.create(finish+Vector3.UP*.28,finish-Vector3.UP*.28,g.motor.FLOOR_LAYER)
	var floor_hit=g.get_world_3d().direct_space_state.intersect_ray(ray)
	if floor_hit.is_empty() or floor_hit.normal.y<.9: return false
	time=0.
	rung=0
	duration=1.05 if index<2 else 1.65
	active=true
	g.combat.locked=false
	g.pending=""
	g.buffer=0.
	g.counter_window=0.
	g.motor.stop_running()
	g.motor.set_collision_mask_value(5,false)
	g.facing=Vector3.FORWARD if index>=2 else Vector3.RIGHT*signf(finish.x-start.x)
	g.sounds.play("swing" if index<2 else "wood",.82)
	return true

func point(u: float) -> Vector3:
	if index<2:
		var flight:=clampf((u-.14)/.72,0.,1.)
		return start.lerp(finish,flight)+Vector3.UP*(4.*1.14*flight*(1.-flight))
	var a:=start if index==3 else finish
	var b:=finish if index==3 else start
	var v:=u if index==3 else 1.-u
	var handhold:=Vector3(FOOT.x,.03,LIP+.34)
	if v<.19: return a.lerp(handhold,smoothstep(0.,.19,v))
	var top:=handhold+Vector3.UP*1.84
	if v<.76: return handhold.lerp(top,(v-.19)/.57)
	return top.lerp(b,smoothstep(.76,1.,v))

func frame() -> int:
	var u:=time/duration
	if index<2: return 28 if u<.14 else (29 if u<.86 else 30)
	return [25,26,27,26][phase()]

func phase() -> int:
	# Anchor the hand cycle to the rungs so reversing retraces the same poses.
	var h:=time/duration if index==3 else 1.-time/duration
	return int(smoothstep(.07,.93,h)*12.)%4

func reset(body):
	armed=-1
	active=false
	body.set_collision_mask_value(5,true)

func advance(g,dt: float,axis: float):
	var direction:=1.
	if on_ladder():
		direction=signf(axis) if index==2 else -signf(axis)
		if direction==0.: return
	time=clampf(time+dt*direction,0.,duration)
	var u:=time/duration
	if on_ladder() and int(u*6.)!=rung:
		rung=int(u*6.)
		g.sounds.play("wood",.92+float(rung%2)*.12)
	var pos:=point(u)
	var hit=g.motor.move_and_collide(pos-g.hero)
	if hit and g.hero.distance_to(pos)>.045:
		g.motor.spawn(start)
		reset(g.motor)
		g.say("Lối đi bị chặn")
		return
	if time>=duration or time<=0.:
		reset(g.motor)
		g.motor.advance(Vector3.ZERO,dt)
		g.sounds.play("step",.7)
		g.stride=0.
