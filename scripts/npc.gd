extends VehicleBody3D

var steps = 100
var strength = 0.09
const mod = 1e6 + 3

func sum_func(f: Array, f1: Array) -> Array:
	var result = f.duplicate()
	for x in range(len(f1)):
		result[x] += f1[x]
	return result

func mult_func(f: Array, x: float) -> Array:
	var v = f.duplicate()
	for i in range(len(f)):
		v[i] *= x
	return v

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
	
func newton_raphson(x: float, f: Array, tolerance: float = 0.001) -> float:
	var f1 = der(f)
	for i in range(steps):
		var fx = calc(x, f)
		var f1x = calc(x, f1)

		if abs(f1x) < tolerance:
			return x

		var x_new = x - (fx / f1x)

		if abs(x_new - x) < tolerance:
			return x_new

		x = x_new
	return x  # Or handle this case differently

func dist(x: float, y: float, x1: float, y1: float) -> float:
	var dx = pow(x - x1, 2)
	var dy = pow(y - y1, 2)
	var s = sqrt(dx + dy)
	if is_nan(s):
		return 0
	return s

var L: float = 2.448
var max_speed = 5.0

func dxorsx(x: float, y: float, x1: float, y1: float, f: Array, v: Vector3, _delta: float, segno: float) -> float:
	var f1 = f.duplicate()
	while len(f1) > 2:
		f1 = der(f1)
	v.y = 0
	var velocity: float = v.length() if abs(v.length()) > 0 else 1.0
	
	var slope = f1[1]
	var v1 = Vector3(1, 0, slope * x).normalized() * velocity
	v1 *= segno
	print("m: ", slope)
	print("v: ", v)
	print("v1: ", v1)
	
	var p1: Vector3 = Vector3(x1 - x, 0, y1 - y)
	print("p1: ", p1, ", from (", x, ", ", y, ") to (", x1, ", ", y1, ")")
	
	var v_sum = Vector3(v1.x + p1.x, 0, v1.z + p1.z)
	print("v_sum: ", v_sum)
	
	var a = v.angle_to(v_sum)
	print("a: ", a)
	var angle = (L * tan(a / 2)) / (velocity / max_speed)
	
	if(angle > PI / 2):
		angle -= PI
	print("theta: ", atan(angle))
	
	return atan(angle)

var downforce_coefficient = 10.0
var max_downforce = 1000.0

var max_rpm = 4000.0
var max_torque = 30.0
var max_steering_angle = PI / 4
var min_steering_angle = PI / 16

var y_offset = 0.0

func _ready() -> void:
	max_speed = randf_range(50.0, 70.0)
	max_torque = randf_range(20.0, 40.0)
	y_offset = randf_range(-5.0, 5.0)

func _physics_process(delta: float) -> void:
	var velocity = linear_velocity
	var speed = velocity.length()
	var downforce = clamp(downforce_coefficient * speed * speed, 0, max_downforce)
	apply_central_force(Vector3(0, -downforce, 0))
	var steering_factor = lerp(max_steering_angle, min_steering_angle, speed / max_speed)
	var f = [y_offset, 0, 1.0 / 40.0]
	var f_2 = [y_offset * y_offset, 0, y_offset / 20.0, 0, 1.0 / 1600.0]
	var x = position.x
	if(is_nan(x)):
		x = 0
	var y = position.z
	if(is_nan(y)):
		y = 0
	
	var f2 = sum_func(f_2, mult_func(f.duplicate(), - 2 * y))
	f2[0] += x * x + y * y
	f2[1] += 2 * x
	f2[2] += 1
	
	print("der: ", der(f2))
	
	var x1 = - newton_raphson(- x, der(f2))
	var y1 = calc(x1, f.duplicate())
	
	var l = - dxorsx(x, y, x1, y1, f, velocity, delta, 1)
	
	steering = l * 0.2
	
	var acceleration = (1 - (speed / max_speed)) * 100
	
	var rpm = $back_left.get_rpm()
	$back_left.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)
	rpm = $back_right.get_rpm()
	$back_right.engine_force = acceleration * max_torque * (1 - rpm / max_rpm)
