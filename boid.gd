extends CharacterBody3D

@export var target:Node3D
@export var speed = 1.0

@export var accel:Vector3 = Vector3.ZERO
@export var force:Vector3 = Vector3.ZERO

@export var mass:float = 1.0
@export var max_speed:float = 20.0
@export var slowing_distance:float = 5

@export var banking:float = 0.1

@export var seek_enabled:bool = true
@export var arrive_enabled:bool = true
@export var path_follow_enabled:bool = false
@export var player_steering_enabled:bool = true

@export var player_steering_force:float = 5.0

@export var path:Path3D
@export var path_look_ahead:float = 2.0

var current_waypoint:int = 0

@export var pos_label:Label

func arrive():
	var to_target = target.global_position - global_position
	var dist = to_target.length()
	# var distt1 = target.global_position.distance_to(global_position)
	var ramped = (dist / slowing_distance) * max_speed
	var clamped = min(ramped, max_speed)
	var desired = (to_target / dist) * clamped
	
	DebugDraw3D.draw_sphere(target.global_position, slowing_distance, Color.CYAN)
	
	return desired - velocity


func seek():
	var to_target = target.global_position - global_position
	var desired:Vector3 = to_target.normalized() * max_speed
	DebugDraw3D.draw_arrow(global_position, global_position + desired, Color.DARK_ORANGE, 0.1)

	return desired - velocity

func seek_target(target_pos:Vector3):
	var to_target = target_pos - global_position
	var desired:Vector3 = to_target.normalized() * max_speed
	DebugDraw3D.draw_arrow(global_position, target_pos, Color.YELLOW, 0.1)
	return desired - velocity

func player_steering():
	var input_vector = Vector3.ZERO
	input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_vector.z = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")

	if input_vector.length() > 0:
		# Transform input to boid's local space (relative to its rotation)
		var local_direction = global_basis * input_vector.normalized()
		var desired = local_direction * player_steering_force
		DebugDraw3D.draw_arrow(global_position, global_position + desired, Color.MAGENTA, 0.1)
		return desired - velocity
	else:
		return Vector3.ZERO

# func follow_path():
# 	if path == null or path.curve == null:
# 		return Vector3.ZERO
#
# 	var curve = path.curve
#
# 	# Find the closest point on the path to our current position
# 	var closest_offset = curve.get_closest_offset(global_position)
#
# 	# Look ahead on the path
# 	var future_offset = closest_offset + path_look_ahead
#
# 	# Handle path looping
# 	if future_offset > curve.get_baked_length():
# 		future_offset = fmod(future_offset, curve.get_baked_length())
#
# 	# Get the future target point on the path
# 	var future_point = path.to_global(curve.sample_baked(future_offset))
#
# 	# Debug visualization
# 	DebugDraw3D.draw_sphere(future_point, 0.2, Color.GREEN)
#
# 	# Seek to the future point
# 	var desired = (future_point - global_position).normalized() * max_speed
# 	return desired - velocity

func follow_path():
	if path == null or path.curve == null:
		return Vector3.ZERO

	# Get the current waypoint position in global space
	var waypoint_pos = path.to_global(path.curve.get_point_position(current_waypoint))
	var dist = global_position.distance_to(waypoint_pos)

	# Debug visualization - show current waypoint
	DebugDraw3D.draw_sphere(waypoint_pos, 0.3, Color.GREEN)

	# Move to next waypoint when close enough
	if dist < slowing_distance:
		current_waypoint = (current_waypoint + 1) % path.curve.point_count

	# Seek to the current waypoint
	return seek_target(waypoint_pos)
	





func calculate_force():
	var f:Vector3
	if seek_enabled:
		f += seek()
	if arrive_enabled:
		f += arrive()
	if path_follow_enabled:
		f += follow_path()
	if player_steering_enabled:
		f += player_steering()
	return f

func _physics_process(delta: float) -> void:
	var force = calculate_force()
	DebugDraw3D.draw_arrow(global_position, global_position + force * 10, Color.RED, 0.1)
	accel = force / mass
	velocity = velocity + accel * delta
	speed = velocity.length()
	if speed > 0:
		var temp_up = global_basis.y.lerp(Vector3.UP + accel * banking, delta * 5)
		look_at(global_position - velocity, temp_up)
	global_position += velocity * delta
	
	# DebugDraw3D.draw_arrow(global_position, global_position + global_basis.z, Color.BURLYWOOD, 0.1)
	DebugDraw3D.draw_arrow(global_position, global_position + velocity, Color.CORNFLOWER_BLUE, 0.1)
	DebugDraw3D.draw_arrow(global_position, global_position + global_basis.y * 5, Color.RED)

	# Position label update
	if pos_label != null:
		pos_label.text = "Pos: (%.1f, %.1f, %.1f)\nSpeed: %.1f" % [global_position.x, global_position.y, global_position.z, speed]
