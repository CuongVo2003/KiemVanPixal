extends Camera3D

enum View { LOW, CLASSIC, HIGH, JOURNEY }
const TITLES := ["Góc thấp", "Góc gốc", "Góc cao", "HD-2D"]
const DURATION := 0.55
# Pitch, orbit radius, vertical aim above the road, depth follow.
# The middle profile reproduces the original position at y=5.18, z=13.2.
const PROFILES := [
	Vector4(9.0, 11.75, 1.02, 0.92),
	Vector4(17.7, 13.2/cos(deg_to_rad(17.7)), 5.18-13.2*tan(deg_to_rad(17.7)), 0.83),
	Vector4(45.0, 16.4, 1.05, 1.0),
	Vector4(32.0, 28.0, 1.61, .96)
]

var selected := View.JOURNEY
var profile: Vector4 = PROFILES[View.JOURNEY]
var source := profile
var progress := 1.0
var hint_time := 0.0
var atmosphere: Environment

func select_view(index: int, immediate := false) -> void:
	var next := clampi(index, View.LOW, View.JOURNEY)
	if next == selected and not immediate:
		return
	selected = next
	source = profile
	progress = 1.0 if immediate else 0.0
	hint_time = 0.0 if immediate else 1.6

func follow(dt: float, center: Vector3, opening: float, shake: float, sky: TextureRect) -> void:
	progress = minf(1.0, progress + dt / DURATION)
	hint_time = maxf(0.0, hint_time - dt)
	profile = source.lerp(PROFILES[selected],smoothstep(0.0,1.0,progress))
	var pitch := deg_to_rad(profile.x)
	var low := clampf((17.7-profile.x)/8.7,0.0,1.0)
	var travel := clampf((profile.y-16.4)/(PROFILES[View.JOURNEY].y-16.4),0.,1.)
	var high := clampf((profile.x-17.7)/27.3,0.0,1.0)
	rotation = Vector3(-pitch,deg_to_rad(-8.)*travel,0.)
	# Keep the focal plane clear when the camera pulls back.
	if atmosphere:
		atmosphere.fog_depth_begin = lerpf(14.0 + high * 3.2,profile.y-.7,travel)
		atmosphere.fog_depth_end = atmosphere.fog_depth_begin + 14.5
	# The dolly keeps the sword at a readable scale as perspective flattens.
	var half_height := lerpf(16.4*tan(deg_to_rad(17.)),5.06,travel)
	var lens := 34.0 if profile.y<=16.4 else rad_to_deg(2.*atan(half_height/profile.y))
	fov = lens * (1. + opening * opening * .36)
	var anchor := Vector3(center.x, profile.z + center.y * lerpf(.57,.93,high), center.z*profile.w)
	position = anchor + basis.z * profile.y
	position += Vector3(randf_range(-shake,shake),randf_range(-shake,shake),0)
	sky.size.y = 490.0 + 220.0*low
	sky.position = Vector2(-165.0-center.x*7.0,-26.0+center.z*2.0)

func cycle(direction: int) -> void:
	# Wheel order follows the physical elevation. Keep the original key bindings.
	var order := [View.LOW, View.CLASSIC, View.JOURNEY, View.HIGH]
	select_view(order[clampi(order.find(selected)+direction,0,order.size()-1)])