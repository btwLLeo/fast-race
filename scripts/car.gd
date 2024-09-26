extends VehicleBody3D

var max_rpm = 4000.0
var max_torque = 30
var roll = 0
var pitch = 0
var downforce_coefficient = 10.0
var max_downforce = 1000.0

var max_speed = 60.0
var max_steering_angle = PI / 4
var min_steering_angle = PI / 16

var can_move = true

var check = [false, false, false, false, false]

func _physics_process(delta: float) -> void:
	if(can_move):
		var velocity = linear_velocity
		var speed = velocity.length()
		var downforce = clamp(downforce_coefficient * speed * speed, 0, max_downforce)
		apply_central_force(Vector3(0, -downforce, 0))
		var gyro_data = Input.get_gravity()
		roll = gyro_data.x * -1
		pitch = gyro_data.z * -1
		var steering_factor = lerp(max_steering_angle, min_steering_angle, speed / max_speed)
		steering = lerp(steering, max(-PI/4, min(PI/4, Input.get_axis("right", "left"))) * steering_factor * 0.4, 5 * delta)
		if(roll):
			steering = lerp(steering, max(-PI/4, min(PI/4, roll)) * steering_factor * 0.4, 5 * delta)
		
		var acceleration = Input.get_axis("back", "forward") * 100
		if(pitch):
			acceleration = max(-1, min(1, pitch)) * 100
		var rpm = $back_left.get_rpm()
		$back_left.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)
		rpm = $back_right.get_rpm()
		$back_right.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)


func _on_checkpoint_body_entered(_body: Node3D) -> void:
	check[0] = true
	get_node("../HUD").st = true

func _on_in_checkpoint_0_body_entered(_body: Node3D) -> void:
	if(check[0]):
		check[1] = true

func _on_in_checkpoint_1_body_entered(_body: Node3D) -> void:
	if(check[1]):
		check[2] = true

func _on_in_checkpoint_2_body_entered(_body: Node3D) -> void:
	if(check[2]):
		check[3] = true

func _on_in_checkpoint_3_body_entered(_body: Node3D) -> void:
	if(check[3]):
		check[4] = true

func _on_en_checkpoint_body_entered(_body: Node3D) -> void:
	if(check[4]):
		linear_velocity = Vector3.ZERO
		$back_left.engine_force = 0
		$back_right.engine_force = 0
		can_move = false
		get_node("../HUD").en = true
