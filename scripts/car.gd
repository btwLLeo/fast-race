extends VehicleBody3D

var max_rpm = 4000.0
var max_torque = 45
@onready var in_yaw = Input.get_gravity().y * (PI / 4) / 9.81
var yaw = 0
var roll = 0
var pitch = 0
var downforce_coefficient = 10.0
var max_downforce = 1000.0

var max_speed = 60.0
var max_steering_angle = PI / 4
var min_steering_angle = PI / 16

var can_move = false

var check = [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false]

var last = -1
var tot_laps = 1
var laps_done = 0
var progress = 0.0

var can_crash = true

@onready var raycast = $RayCast3D
@onready var giu = $RayCast3D2
@onready var py = position.y
var rpm = 0

var upward_force = 5.0
var flip_impulse = 5.0
var traction = 1

var dead_zone = 0.3

func _ready() -> void:
	$Off.play()
	$On.play()
	$Off.stream_paused = true
	$On.stream_paused = true

func _physics_process(delta: float) -> void:
	var t = $".".get_colliding_bodies()
	for x in t:
		_on_body_entered(x)
	progress = $"..".curve.get_closest_offset(position) + laps_done * $"..".curve.get_baked_length()
	if Input.get_action_strength("freno"):
		go_to_last_checkpoint()
	if raycast.is_colliding():
		if raycast.get_collider().name == "track" or raycast.get_collider().name == "grass":
			apply_force_and_flip()
	if giu.is_colliding():
		var collider = giu.get_collider()
		if collider.name == "track":
			traction = 1
		else:
			traction = 0.5
	if(can_move):
		var velocity = linear_velocity
		var speed = velocity.length()
		$On.pitch_scale = lerp(1, 4, speed / max_speed) 
		$Off.pitch_scale = lerp(0.5, 3.5, speed / max_speed)
		Global.speed = speed
		var downforce = clamp(downforce_coefficient * speed * speed, 0, max_downforce)
		apply_central_force(Vector3(0, -downforce, 0))
		var gyro_data = Input.get_gravity()
		yaw = gyro_data.y * (PI / 4) / 9.81 - in_yaw
		roll = gyro_data.x * (-PI/4) / 9.81
		pitch = gyro_data.z * -1.0 / 9.81
		var steering_factor = lerp(max_steering_angle, min_steering_angle, speed / max_speed)
		steering = lerp(steering, max(-PI/4, min(PI/4, Input.get_axis("right", "left"))) * steering_factor * 0.35, 5 * delta)
		if(roll):
			steering = lerp(steering, max(-PI/4, min(PI/4, roll)) * 0.35, 5 * delta)
		
		var acceleration = Input.get_axis("back", "forward") * 100
		if pitch:
			if abs(pitch) < dead_zone:
				pitch = 0
			acceleration = max(-2, min(2, pitch)) * 100
		rpm = $back_left.get_rpm()
		
		if Global.can_yaw and yaw:
			$Camera3D.rotation.y = yaw
		
		if acceleration * sign(rpm) > 0:
			rpm = $back_left.get_rpm()
			$back_left.engine_force = acceleration * max_torque * (1 - rpm / max_rpm) * traction
			rpm = $back_right.get_rpm()
			$back_right.engine_force = acceleration * max_torque * (1 - rpm / max_rpm) * traction
			$On.stream_paused = false
			$Off.stream_paused = true
		else:
			$back_left.engine_force = 0
			$back_right.engine_force = 0
			$back_left.brake = abs(acceleration) * traction
			$back_right.brake = abs(acceleration) * traction
			$front_left.brake = abs(acceleration) * traction
			$front_left2.brake = abs(acceleration) * traction
			$On.stream_paused = true
			$Off.stream_paused = false
	

func apply_force_and_flip():
	linear_velocity.y = upward_force

	apply_torque_impulse(Vector3(0, 0, flip_impulse))


func _on_body_entered(body: Node) -> void:
	if body.name == "st_checkpoint":
		check[0] = true
	elif body.name == "in_checkpoint" + str(last + 1):
		check[last] = true
		last += 1
	elif body.name == "en_checkpoint":
		if check[-1]:
			laps_done += 1
			check.fill(false)
			check[0] = true
			last = -1
		if laps_done >= tot_laps:
			linear_velocity = Vector3.ZERO
			$back_left.engine_force = 0
			$back_right.engine_force = 0
			can_move = false
			$"../../HUD".en = true
	elif body.name == "StaticBody3D" or body.name == "npc":
		if can_crash:
			can_crash = false
			$Crash.play()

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
	progress = $"..".curve.get_closest_offset(position) + laps_done * $"..".curve.get_baked_length()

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


func _on_flag_button_pressed() -> void:
	go_to_last_checkpoint()


func _on_crash_finished() -> void:
	can_crash = true
