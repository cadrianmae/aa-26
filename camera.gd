extends Camera3D

@export var target:Node3D
@export var offset:Vector3 = Vector3(0, 5, 8)
@export var smoothing:float = 5.0
@export var rotation_speed:float = 2.0
@export var zoom_speed:float = 10.0
@export var min_distance:float = 3.0
@export var max_distance:float = 30.0
@export var auto_align_speed:float = 3.0

var yaw_offset:float = 0.0
var camera_pitch:float = 30.0
var distance:float

func _ready():
	distance = offset.length()

func _physics_process(delta: float) -> void:
	if target == null:
		return

	# Right joystick input (axis 2 = horizontal, axis 3 = vertical)
	var joy_h = Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var joy_v = Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)

	# Bumper input for zoom (L = zoom out, R = zoom in)
	var bumper_l = Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_SHOULDER)
	var bumper_r = Input.is_joy_button_pressed(0, JOY_BUTTON_RIGHT_SHOULDER)

	# Get target's rotation (yaw around Y axis)
	var target_yaw = rad_to_deg(target.rotation.y)

	# Update yaw offset with deadzone
	if abs(joy_h) > 0.1:
		yaw_offset += joy_h * -rotation_speed
	else:
		# Auto-align behind target when no input
		yaw_offset = lerp(yaw_offset, 0.0, delta * auto_align_speed)

	# Update pitch with deadzone
	if abs(joy_v) > 0.1:
		camera_pitch += joy_v * rotation_speed
		camera_pitch = clamp(camera_pitch, 0, 89)  # Limit vertical rotation

	# Update distance with bumpers
	if bumper_l:
		distance += zoom_speed * delta
	if bumper_r:
		distance -= zoom_speed * delta
	distance = clamp(distance, min_distance, max_distance)

	# Calculate camera position using spherical coordinates
	# Combine target's yaw with offset from controller
	# Add 180 to position camera behind target
	var camera_yaw = target_yaw + 180.0 + yaw_offset
	var yaw_rad = deg_to_rad(camera_yaw)
	var pitch_rad = deg_to_rad(camera_pitch)

	var calculated_offset = Vector3(
		distance * cos(pitch_rad) * sin(yaw_rad),
		distance * sin(pitch_rad),
		distance * cos(pitch_rad) * cos(yaw_rad)
	)

	var target_pos = target.global_position + calculated_offset
	global_position = global_position.lerp(target_pos, delta * smoothing)
	look_at(target.global_position, Vector3.UP)
