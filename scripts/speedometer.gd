extends Node2D

var barra
var wait = 0

func _ready() -> void:
	barra = get_node("barra")
	set_process(true)
	
func _process(delta: float) -> void:
	wait = wait + delta
	if wait > 0.1:
		$barra.rotation_degrees = (Global.speed / Global.max_speed) * 210
