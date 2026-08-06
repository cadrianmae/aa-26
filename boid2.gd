extends CharacterBody3D

# Positional and orientational attributes
# position - defined by CharacterBody3D
# position - defined by CharacterBody3D
# orientation - defined by CharacterBody3D

# Boid attributes
@export var mass: float = 1.0
@export var max_force: float = 10.0
@export var max_speed: float = 5.0
@export var target: Node3D
@export var slowing_distance: float = 5.0

# Boid state variables
var steering_force: Vector3 = Vector3.ZERO
var acceleration: Vector3 = Vector3.ZERO


func seek() -> void:
	var target_offset = target.global_position - global_position
	var desired_velocity = target_offset.normalized() * max_speed
	steering_force = desired_velocity - velocity


func arrive() -> void:
	var target_offset = target.global_position - global_position
	var distance = target_offset.length()
	var ramped_speed = (distance / slowing_distance) * max_speed
	var clamped_speed = min(ramped_speed, max_speed)
	var desired_velocity = (target_offset / distance) * clamped_speed
	steering_force = desired_velocity - velocity


func process_steering(delta: float) -> void:
	# Limit the steering force to max_force
	if steering_force.length() > max_force:
		steering_force = steering_force.normalized() * max_force

	# Calculate acceleration
	acceleration = steering_force / mass

	# Update velocity
	velocity += acceleration * delta

	# Limit the velocity to max_speed
	if velocity.length() > max_speed:
		velocity = velocity.normalized() * max_speed

	# Update position
	global_position += velocity * delta

	# Update orientation to face the direction of movement
	if velocity.length() > 0:
		look_at(global_position + velocity)


func draw_debug_arrows() -> void:
	DebugDraw3D.draw_arrow(global_position, global_position + velocity, Color.CORNFLOWER_BLUE, 0.1)
	DebugDraw3D.draw_arrow(global_position, global_position + steering_force, Color.RED, 0.1)


func _physics_process(delta: float) -> void:
	var to_target = target.global_position - global_position
	if to_target.length() < slowing_distance:
		arrive()
	else:
		seek()

	process_steering(delta)
	draw_debug_arrows()
