extends VehicleBody3D

var steps = 100000
var strength = 0.09

func pow2(f: Array):
	var f1 := []
	f1.resize(2 * len(f) - 1)
	f1.fill(0.0)
	for i in range(len(f)):
		for j in range(len(f)):
			f1[i + j] += f[i] * f[j]
	return f1

func sum_func(f: Array, f1: Array) -> Array:
	var result = f.duplicate()
	for x in range(len(f1)):
		result[x] += f1[x]
	return result

func calc(x: float, f: Array) -> float:
	var v = 0
	var x_i = 1.0
	for i in range(len(f)):
		v += f[i] * x_i
		x_i *= x
	return v

func der(f: Array) -> Array:
	var v = []
	for x in range(1, len(f)):
		v.append(f[x] * x)
	return v
	
func newton_raphson(x: float, f: Array, tolerance: float = 1e-10) -> float:
	var f1 = der(f)
	for i in range(steps):
		var fx = calc(x, f)
		var f1x = calc(x, f1)

		if abs(f1x) < tolerance or abs(fx) < tolerance:
			return x

		var x_new = x - (fx / f1x)

		if abs(x_new - x) < tolerance:
			return x_new

		x = x_new
	return x 

func dist(x: float, y: float, x1: float, y1: float) -> float:
	var dx = pow(x - x1, 2)
	var dy = pow(y - y1, 2)
	var s = sqrt(dx + dy)
	if is_nan(s):
		return 0
	return s

var max_speed = 60.0
var L: float = 2.448

func are_vectors_roughly_aligned(vec1: Vector2, vec2: Vector2, threshold: float = 0.95) -> bool:
	var norm_vec1 = vec1.normalized()
	var norm_vec2 = vec2.normalized()

	var dot_product = norm_vec1.dot(norm_vec2)

	return dot_product > threshold

func dxorsx(auto: Vector2, punto: Vector2, v: Vector2) -> float:
	var p = punto - auto
	
	if(are_vectors_roughly_aligned(p, v)):
		return 0.0
	
	var s = 0.0

	var c = auto.x * punto.y - auto.y * punto.x

	if c > 0:
		s = -abs(p.length())
	elif c < 0:
		s = abs(p.length())

	s = atan(s)

	return s


var downforce_coefficient = 10.0
var max_downforce = 1000.0

var max_rpm = 4000.0
var max_torque = 30.0
var max_steering_angle = PI / 4
var min_steering_angle = PI / 16

var y_offset = 0.0

var f = []
var q = 0

func _ready() -> void:
	L *= max_speed
	max_speed = randf_range(50.0, 70.0)
	max_torque = randf_range(20.0, 40.0)
	y_offset = randf_range(-5.0, 5.0)
	
	f = [[y_offset, 0, - 1.0 / 40.0], [y_offset, 0, 0, -1.0/100.0]]

var segno = 1

@onready var raycast = $RayCast3D
# Strength of the upward force
var upward_force = 10.0
# Strength of the flipping impulse
var flip_impulse = 10.0

func _physics_process(delta: float) -> void:
	if raycast.is_colliding():
		apply_force_and_flip()
	var velocity = linear_velocity
	var speed = velocity.length()
	var downforce = clamp(downforce_coefficient * speed * speed, 0, max_downforce)
	apply_central_force(Vector3(0, -downforce, 0))
	var x = position.x
	if(is_nan(x)):
		x = 0
	var y = position.z
	if(is_nan(y)):
		y = 0
	
	f[q][0] -= y
	var fx = [-x, 1]
	
	var f2 = sum_func(pow2(f[q]), pow2(fx))
	
	var x1 = newton_raphson(x, der(f2))
	f[q][0] += y
	var y1 = calc(x1, f[q])

	var l = dxorsx(Vector2(x, y), Vector2(x1, y1), Vector2(velocity.x, velocity.z))
	
	steering = l * 0.2
	
	var msped = 1 - abs(steering) / max_steering_angle
	msped *= max_speed
	
	var acceleration = (1 - (speed / msped)) * 100
	
	var rpm = $back_left.get_rpm()
	$back_left.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)
	rpm = $back_right.get_rpm()
	$back_right.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)

func apply_force_and_flip():
	# Apply an upward force to the parent body (this body)
	linear_velocity.y = upward_force

	# Apply a rotational impulse to flip the body
	apply_torque_impulse(Vector3(0, 0, flip_impulse))
