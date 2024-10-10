extends CanvasLayer

var time = 0.0
var st = false
var en = false
@onready var cars = [
	$"../Path3D/car",
	$"../Path3D/npc"
]
var classifica = []
@onready var path: Path3D = $"../Path3D"
@onready var path_follow_3d: PathFollow3D = $"../Path3D/PathFollow3D"

func sort_pos(a, b) -> bool:
	return a.laps_done + path.curve.get_closest_offset(a.position) > b.laps_done + path.curve.get_closest_offset(b.position)

func _ready() -> void:
	classifica.resize(len(cars))
	classifica.fill(0)

func ordinal_position(n: int) -> String:
	if n % 10 == 1 and n % 100 != 11:
		return str(n) + "st"
	elif n % 10 == 2 and n % 100 != 12:
		return str(n) + "nd"
	elif n % 10 == 3 and n % 100 != 13:
		return str(n) + "rd"
	return str(n) + "th"

func _process(delta: float) -> void:
	cars.sort_custom(sort_pos)
	$posizione.text = ordinal_position(cars.find($"../Path3D/car") + 1)
	if st && !en:
		time += delta
	if en:
		Global.classifica = classifica
		Global.tempo = $timer.text
		Global.posizione = $posizione.text
		Global.p1 = cars.find($"../Path3D/car")
		get_tree().change_scene_to_file("res://scenes/end_menu.tscn")
	var mi = int(time / 60)
	var sec = int(time) % 60
	var milli = int((time - int(time)) * 1000)
	var speed = $"../Path3D/car".rpm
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
		
