extends Node2D

var barra
var wait = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_fixed_process(true)
	

func fixed_process(delta):
	wait = wait + delta
	if wait>0.1:
		
	
