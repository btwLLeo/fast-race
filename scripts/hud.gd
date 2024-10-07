extends CanvasLayer

var time = 0.0
var st = false
var en = false
@onready var cars = [
	$"../VehicleBody3D"
]
var classifica = []
@onready var path: Path3D = $"../Path3D"

func sort_pos(a, b) -> bool:
	if a.progress + path.curve.get_closest_offset(a.position) < b.progress + path.curve.get_closest_offset(b.position):
		return true
	return false

func _ready() -> void:
	classifica.resize(len(cars))
	classifica.fill(0)

func _process(delta: float) -> void:
	if(Input.get_action_strength("freno")):
		st = !st
		en = !en
	if(st && !en):
		time += delta
	var mi = int(time / 60)
	var sec = int(time) % 60
	var milli = int((time - int(time)) * 1000)
	var speed = $"../VehicleBody3D".rpm
	$speed.text = str(round(speed * 1.319468915) / 10) + "km/h"
	var secs = ""
	if(sec < 10):
		secs = "0" + str(sec)
	else:
		secs = str(sec)
	var mins = ""
	if(mi < 10):
		mins = "0" + str(mi)
	else:
		mins = str(mi)
	var millis = ""
	if(milli < 10):
		millis = "0" + str(milli)
	else:
		millis = str(milli)
	$timer.text = mins + ":" + secs + "." + millis
