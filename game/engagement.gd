extends RefCounted
## Evaluate shapes at the exact transforms of the current physics tick.
## Only terrain, obstacles and guards obstruct sight, not either combatant.
const Motor=preload("res://game/character_motor.gd")
const MASK=Motor.FLOOR_LAYER | Motor.SOLID_LAYER | Motor.GATE_LAYER
const REACH=8.0
var locked:=false
# Empty bounds select the Sandbox's bank and narrow northern corridor.
var arena:=Rect2()
var home:=Vector3(11.3,0,-.3)
var hurt:=CapsuleShape3D.new()
var blade:=CylinderShape3D.new()
var sweep:=BoxShape3D.new()
var fangs:=SphereShape3D.new()
const WOLF_LAYER=32
const ECHO_LAYER=64
const ECHO_RADIUS=.37
# Queries are synchronous. Reuse the proxy for both spirits.
var spirit:=Area3D.new()
var query:=PhysicsShapeQueryParameters3D.new()
var wolf:=Area3D.new()
var player:=Area3D.new()

func _init():
	hurt.radius=.49
	hurt.height=1.32
	wolf.name="WolfHurtbox"
	wolf.monitoring=false
	wolf.collision_layer=WOLF_LAYER
	wolf.collision_mask=0
	var shape:=CollisionShape3D.new()
	shape.shape=hurt
	shape.position.y=.66
	wolf.add_child(shape)
	spirit.name="EchoHurtbox"
	spirit.collision_layer=ECHO_LAYER
	spirit.collision_mask=0
	spirit.monitoring=false
	spirit.add_child(Motor.capsule(ECHO_RADIUS,1.02))
	query.collide_with_areas=true
	query.collide_with_bodies=false
	player.name="HeroHurtbox"
	player.collision_layer=Motor.PLAYER_LAYER
	player.collision_mask=0
	player.monitoring=false
	player.add_child(Motor.capsule(Motor.RADIUS,Motor.HEIGHT))
	blade.height=1.05
	fangs.radius=.98

func line(g,a: Vector3,b: Vector3) -> bool:
	if a.is_equal_approx(b): return true
	var ray:=PhysicsRayQueryParameters3D.create(a,b,MASK)
	ray.hit_back_faces=true
	return g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func visible(g,a: Vector3,b: Vector3) -> bool:
	return absf(a.y-b.y)<=.85 and line(g,a+Vector3.UP*.8,b+Vector3.UP*.8)

func can_lock(g,range_limit:=REACH) -> bool:
	return g.wolf_hp>0 and g.hp>0 and not g.crossing.active and g.hero.distance_to(g.enemy)<=range_limit and visible(g,g.hero,g.enemy)

func toggle(g):
	if locked:
		locked=false
	elif can_lock(g):
		locked=true
		if g.move=="": g.facing=g.heading(g.hero,g.enemy)
		g.sounds.play("menu",1.32)
	else:
		g.say("Không có mục tiêu trong tầm nhìn")

func at(p: Vector3,h: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY,p+Vector3.UP*h)

func overlap(g,shape: Shape3D,pose: Transform3D,layer:=WOLF_LAYER,target:=Vector3.ZERO) -> bool:
	query.shape=shape
	query.transform=pose
	query.collision_mask=layer
	if layer==ECHO_LAYER:
		spirit.position=target
		spirit.force_update_transform()
	elif layer==WOLF_LAYER:
		wolf.position=g.enemy
		wolf.force_update_transform()
	else:
		player.position=g.hero
		player.force_update_transform()
	return not g.get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func melee(g,reach: float) -> bool:
	if not visible(g,g.hero,g.enemy): return false
	blade.radius=reach-hurt.radius
	return overlap(g,blade,at(g.hero,.83))

func spirit_melee(g,origin: Vector3,target: Vector3,reach: float) -> bool:
	blade.radius=reach-ECHO_RADIUS
	return overlap(g,blade,at(origin,.83),ECHO_LAYER,target)

func wave_limit(g,origin: Vector3,dir: Vector3,reach: float) -> float:
	var start:=origin+Vector3.UP*.77
	var ray:=PhysicsRayQueryParameters3D.create(start,start+dir*reach,MASK)
	var hit=g.get_world_3d().direct_space_state.intersect_ray(ray)
	return reach if hit.is_empty() else start.distance_to(hit.position)

func wave(g,e,start: float,end: float) -> bool:
	return sweep_target(g,e,start,end,g.enemy,WOLF_LAYER)

func sweep_target(g,e,start: float,end: float,target: Vector3,layer: int) -> bool:
	if not visible(g,e.pos,target): return false
	var a:=maxf(0.,start-.26)
	var reach: float=e.get("reach",g.MOVES.skill[3])
	var along: float=(target-e.pos).dot(e.dir)
	if along<0. or along>reach: return false
	var b:=minf(reach,end+.36)
	var center: Vector3=e.pos+e.dir*((a+b)*.5)+Vector3.UP*.77
	sweep.size=Vector3(.78 if e.get("kind","")=="bolt" else 1.66,.92,maxf(.01,b-a))
	return overlap(g,sweep,Transform3D(Basis.looking_at(e.dir),center),layer,target)

func pounce(g) -> bool:
	return visible(g,g.enemy,g.hero) and overlap(g,fangs,at(g.enemy,.72),Motor.PLAYER_LAYER)

# A connected walkable corridor and a court, both on the east bank.
# Use the same swept boundary for the charge preview, charge and knockback.
const WEST=7.27
const EAST=8.93
const MOUTH=-3.12
func constrain(origin: Vector3,goal: Vector3) -> Vector3:
	if arena.has_area():
		return Vector3(clampf(goal.x,arena.position.x,arena.end.x),0,clampf(goal.z,arena.position.y,arena.end.y))
	var p:=Vector3(clampf(goal.x,6.6,15.32),0,clampf(goal.z,-6.85,3.66))
	if p.z<MOUTH:
		if origin.z<MOUTH or (origin.x>=WEST and origin.x<=EAST):
			p.x=clampf(p.x,WEST,EAST)
		else: p.z=MOUTH
	return p

func pursuit(g) -> Vector3:
	if arena.has_area(): return g.hero
	if g.hero.z<MOUTH and g.enemy.z>=MOUTH and (g.enemy.x<WEST or g.enemy.x>EAST):
		return Vector3(8.1,0,MOUTH+.25)
	if g.enemy.z<MOUTH and g.hero.z>=MOUTH:
		return Vector3(8.1,0,MOUTH+.22)
	return g.hero
