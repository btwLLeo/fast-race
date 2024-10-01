extends VehicleBody3D

func calculate_steering_angle(vehicle_position: Vector2, target_position: Vector2, tangent: Vector2, velocity: Vector2) -> float:
	var direction_to_target = (target_position - vehicle_position)

	var s = sign((target_position - vehicle_position).cross(tangent))

	var angle_to_velocity = acos(velocity.dot(direction_to_target))

	var steering_angle = atan2(s * velocity.length() * sin(angle_to_velocity), velocity.length() * cos(angle_to_velocity) + s * (target_position - vehicle_position).length())

	return steering_angle

@onready var follow = $"../PathFollow3D"
@onready var path = $".."
var max_steering_angle = PI / 4
var min_steering_angle = PI / 16
var max_speed = 60.0
var max_rpm = 4000
var max_torque = 30

var dead_zone = 0.28

func _ready() -> void:
	max_torque = randf_range(30.0, 50.0)
	max_speed = randf_range(60.0, 80.0)

func _physics_process(delta: float) -> void:
	var x = position.x if !is_nan(position.x) else 0.0
	var y = position.z if !is_nan(position.z) else 0.0
	var p = path.curve.get_closest_point(position)
	var x1 = p.x
	var y1 = p.z
	
	var prog = path.curve.get_closest_offset(position)
	
	var p1 = path.curve.sample_baked(prog, true)
	var p2 = path.curve.sample_baked(prog + delta, true)
	
	var tangent = (p2 - p1).normalized()
	
	var l = calculate_steering_angle(Vector2(x, y), Vector2(x1, y1), Vector2(tangent.x, tangent.z) * linear_velocity.length(), Vector2(linear_velocity.x, linear_velocity.z))
	steering = l * 0.175
	
	var msped = 1 - abs(steering) / max_steering_angle
	msped *= max_speed
	var speed = linear_velocity.length()
	var steering_factor = lerp(max_steering_angle, min_steering_angle, speed / max_speed)
	if abs(steering) < dead_zone:
		steering = 0
	var acceleration = (1 - (speed / msped)) * 70
	follow.progress += speed * delta
	
	var rpm = $back_left.get_rpm()
	$back_left.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)
	rpm = $back_right.get_rpm()
	$back_right.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)
