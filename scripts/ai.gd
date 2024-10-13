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

var laps_done = -1
var progress = 0.0

var last = 1
@onready var py = position.y

var dead_zone = 0.28

var can_move = false

func _ready() -> void:
	follow.h_offset = randf_range(-0.5, 0.5)
	max_torque = randf_range(30.0, 50.0)
	max_speed = randf_range(Global.max_speed, 4 * Global.max_speed / 3)
var frame = 0
func _physics_process(delta: float) -> void:
	if can_move and frame == 0:
		var x = position.x if !is_nan(position.x) else 0.0
		var y = position.z if !is_nan(position.z) else 0.0
		var p = path.curve.get_closest_point(position)
		var x1 = p.x
		var y1 = p.z
		
		var prog = path.curve.get_closest_offset(position)
		progress = prog + laps_done * path.curve.get_baked_length()
		
		var p1 = path.curve.sample_baked(prog, true)
		var p2 = path.curve.sample_baked(prog + delta, true)
		
		var tangent = (p2 - p1).normalized()
		
		var l = calculate_steering_angle(Vector2(x, y), Vector2(x1, y1), Vector2(tangent.x, tangent.z) * linear_velocity.length(), Vector2(linear_velocity.x, linear_velocity.z))
		
		var msped = 1 - abs(l * 0.175) / max_steering_angle
		msped *= max_speed
		var speed = linear_velocity.length() if abs(linear_velocity.length()) > 0 else 1.0
		var steering_factor = lerp(max_steering_angle, min_steering_angle, speed / max_speed)
		steering = atan(2.448 * tan(l / 2) / (speed / max_speed)) * 0.175
		if abs(steering) < 0.26:
			steering = 0
		var acceleration = (1 - (speed / msped)) * 70
		if $RayCast3D2.is_colliding() and $RayCast3D2.get_collider().name != "grass":
			go_to_last_checkpoint()
		var rpm = $back_left.get_rpm()
		$back_left.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)
		rpm = $back_right.get_rpm()
		$back_right.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)
	frame += 1
	frame %= 20

func _on_body_entered(body: Node) -> void:
	print($".".name, " did ", laps_done, " laps con un progress di ", progress)
	if body.name.begins_with("in_checkpoint"):
		var num_str = body.name.replace("in_checkpoint", "")
		var last_num = int(num_str)
		last = last_num
	if body.name == "en_checkpoint":
		laps_done += 1
		last = -1

func go_to_last_checkpoint() -> void:
	if last != -1:
		position = get_node("../../Node3D/in_checkpoint" + str(last)).position
		rotation.y = get_node("../../Node3D/in_checkpoint" + str(last)).rotation.y
	else:
		position = get_node("../../Node3D/st_checkpoint").position
		rotation.y = get_node("../../Node3D/st_checkpoint").rotation.y
	linear_velocity = Vector3.ZERO
	$back_left.engine_force = 0
	$back_right.engine_force = 0
	position.y = py 
	progress = path.curve.get_closest_offset(position) + laps_done * path.curve.get_baked_length()

func _on_st_checkpoint_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/st_checkpoint")

func _on_en_checkpoint_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/en_checkpoint")

func _on_in_checkpoint_0_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint0")

func _on_in_checkpoint_1_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint1")

func _on_in_checkpoint_2_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint2")

func _on_in_checkpoint_3_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint3")

func _on_in_checkpoint_4_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint4")

func _on_in_checkpoint_5_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint5")

func _on_in_checkpoint_6_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint6")

func _on_in_checkpoint_7_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint7")

func _on_in_checkpoint_8_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint8")

func _on_in_checkpoint_9_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint9")

func _on_in_checkpoint_10_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint10")

func _on_in_checkpoint_11_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint11")

func _on_in_checkpoint_12_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint12")

func _on_in_checkpoint_13_body_entered(_body: Node3D) -> void:
	if _body == $".":
		_on_body_entered($"../../Node3D/in_checkpoint13")
