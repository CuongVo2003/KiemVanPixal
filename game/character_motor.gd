extends CharacterBody3D
## The origin is the feet. Only spawns and test fixtures set position directly.

const FLOOR_LAYER := 1
const SOLID_LAYER := 2
const PLAYER_LAYER := 4
const NPC_LAYER := 8
const GATE_LAYER := 16
const RADIUS := 0.30
const HEIGHT := 1.68
const SPEED := 4.32
const GRAVITY := 22.0
const TERMINAL_SPEED := 35.0

enum State { IDLE, RUNNING, FALLING }
var state := State.IDLE
var landed := false
var floor_up := Vector3.UP
var previous := Vector3.ZERO
var _grounded := false

static func capsule(radius: float, height: float) -> CollisionShape3D:
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = height
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = height * 0.5
	return collider

func _init() -> void:
	name = "LamVan"
	collision_layer = PLAYER_LAYER
	collision_mask = FLOOR_LAYER | SOLID_LAYER | NPC_LAYER | GATE_LAYER
	add_child(capsule(RADIUS, HEIGHT))
	floor_max_angle = deg_to_rad(42.0)
	floor_snap_length = 0.18
	floor_constant_speed = true
	floor_stop_on_slope = true
	safe_margin = 0.001

func spawn(at: Vector3) -> void:
	position = at
	previous = at
	velocity = Vector3.ZERO
	floor_up = Vector3.UP
	state = State.IDLE
	_grounded = false
	landed = false

func stop_running() -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if state == State.RUNNING:
		state = State.IDLE

func advance(motion: Vector3, dt: float) -> void:
	# One slide per physics tick, including stationary frames and attack recovery.
	var falling := state == State.FALLING
	var gravity_speed := minf(0.0, velocity.y) if not _grounded else 0.0
	velocity = Vector3(motion.x / dt, maxf(gravity_speed - GRAVITY * dt, -TERMINAL_SPEED), motion.z / dt)
	var start := position
	# A lunge can cross the crest in one tick. Allow the drop implied by
	# that stride and the slope limit only when starting on solid ground.
	var snap := floor_snap_length
	if _grounded and motion.length_squared()>snap*snap:
		floor_snap_length=maxf(snap,motion.length()*tan(floor_max_angle)+safe_margin)
	move_and_slide()
	floor_snap_length=snap
	_grounded = is_on_floor()
	landed = falling and _grounded
	if _grounded:
		floor_up = get_floor_normal()
		velocity.y = 0.0
		var traveled := position - start
		traveled.y = 0.0
		state = State.RUNNING if traveled.length_squared() > 0.000001 and motion.dot(traveled) > 0.0 else State.IDLE
	else:
		state = State.FALLING

func knockback(displacement: Vector3) -> void:
	# A hit can arrive after advance(). Sweep once without a second gravity tick.
	move_and_collide(displacement)
	if _grounded:
		apply_floor_snap()
