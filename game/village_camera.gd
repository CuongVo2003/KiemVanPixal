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
var duel:=0.
var traverse:=false
var lens_boost:=0.
var climbing:=0.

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
	var blend:=1.-exp(-dt*6.)
	lens_boost=lerpf(lens_boost,clampf((duel-3.)*.058,0.,.34),blend)
	climbing=lerpf(climbing,1. if traverse else 0.,blend)
	fov=lens*(1.+opening*opening*.36+lens_boost+.055*climbing)
	var anchor := Vector3(center.x, profile.z + center.y * lerpf(.57,.93,high), center.z*profile.w)
	var follow_height:=maxf(climbing,smoothstep(3.5,8.,-center.z))
	anchor.z=lerpf(anchor.z,center.z,follow_height)
	anchor.y=lerpf(anchor.y,profile.z+center.y,follow_height)
	position = anchor + basis.z * profile.y
	position += Vector3(randf_range(-shake,shake),randf_range(-shake,shake),0)
	sky.size.y = 490.0 + 220.0*low
	sky.position = Vector2(-165.0-center.x*7.0,-26.0+center.z*2.0)

func cycle(direction: int) -> void:
	# Wheel order follows the physical elevation. Keep the original key bindings.
	var order := [View.LOW, View.CLASSIC, View.JOURNEY, View.HIGH]
	select_view(order[clampi(order.find(selected)+direction,0,order.size()-1)])