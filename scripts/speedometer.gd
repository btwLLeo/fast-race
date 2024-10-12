extends Node2D

var barra
var wait = 0
var speed = 70

func _ready() -> void:
	barra = get_node("barra")
	set_process(true)
	
func _process(delta: float) -> void:
	wait = wait + delta
	if wait > 0.1:
		if(speed>0): #se stai accelerando
			speed = speed + delta
			barra.set_rot(-speed)
			wait = 0
		else:
			speed = speed - delta
			barra.set_rot(-speed)
			wait = 0
	if speed>140: #qua mi sa che serve per non far ruorare troppo la barra, non sapevo che valori limite mettere
		speed = 140
	if speed < 10:
		speed = 10
	
		
	
