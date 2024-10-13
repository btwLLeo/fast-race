extends CanvasLayer

var time = 0.0
var st = false
var en = false
@onready var all_cars = [
	$"../Path3D/car",
	$"../Path3D/npc",
	$"../Path3D/npc2",
	$"../Path3D/npc3"
]
@onready var cars = [
]
var classifica = []
@onready var path: Path3D = $"../Path3D"
@onready var path_follow_3d: PathFollow3D = $"../Path3D/PathFollow3D"

func sort_pos(a, b) -> bool:
	return a.progress > b.progress

func _ready() -> void:
	print(
		Global.classifica,
		Global.tempo,
		Global.posizione,
		Global.p1,
		Global.lod,
		Global.n_enemies,
		Global.tipo_livello,
		Global.scaling,
		Global.max_speed,
		Global.speed,
		Global.audio,
		Global.vsync,
		Global.go,
		Global.laps,
	)
	get_viewport().scaling_3d_scale = Global.scaling
	$Speedometer.position.x = (get_window().size.x / 1920.0) * 400
	$Speedometer.position.y = (get_window().size.y / 1080.0) * 550
	$Speedometer.scale.x = (get_window().size.x / 1920.0) * 0.25
	$Speedometer.scale.y = (get_window().size.y / 1080.0) * 0.25
	for i in range(Global.n_enemies + 1, len(all_cars)):
		all_cars[i].position.y = -100
		all_cars[i].set_process(false)
	for i in range(Global.n_enemies + 1):
		cars.append(all_cars[i])
	classifica.resize(len(cars))
	classifica.fill(0)
	$"../Path3D/car".can_move = false
	$"../Path3D/npc".can_move = false
	$"../Path3D/npc2".can_move = false
	$"../Path3D/npc3".can_move = false
	Global.go = false
	$pausemenu/click.volume_db = lerp(-80.0, $pausemenu/click.volume_db, Global.audio.x * Global.audio.z / 10000.0)
	$"../Path3D/car/Off".volume_db = lerp(-80.0, $"../Path3D/car/Off".volume_db, Global.audio.x * Global.audio.z / 10000.0)
	$"../Path3D/car/On".volume_db = lerp(-80.0, $"../Path3D/car/On".volume_db, Global.audio.x * Global.audio.z / 10000.0)
	$"../Path3D/car/Crash".volume_db = lerp(-80.0, $"../Path3D/car/Crash".volume_db, Global.audio.x * Global.audio.z / 10000.0)
	

func ordinal_position(n: int) -> String:
	if n % 10 == 1 and n % 100 != 11:
		return str(n) + "st"
	elif n % 10 == 2 and n % 100 != 12:
		return str(n) + "nd"
	elif n % 10 == 3 and n % 100 != 13:
		return str(n) + "rd"
	return str(n) + "th"

func _process(delta: float) -> void:
	st = Global.go
	cars.sort_custom(sort_pos)
	$posizione.text = ordinal_position(min(Global.n_enemies, cars.find($"../Path3D/car")) + 1)
	if st && !en:
		if not $"../Path3D/car".can_move:
			$"../Path3D/car".can_move = true
			$"../Path3D/npc".can_move = true
			$"../Path3D/npc2".can_move = true
			$"../Path3D/npc3".can_move = true
		time += delta
	if en:
		Global.classifica = classifica
		Global.tempo = $timer.text
		Global.posizione = $posizione.text
		Global.p1 = cars.find($"../Path3D/car")
		print(Global.p1, " ", Global.posizione)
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
		
