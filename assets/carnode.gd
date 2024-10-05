extends Node3D

@onready var rpm = $car/back_right.get_rpm()

func _physics_process(delta: float) -> void:
	rpm = $car/back_right.get_rpm()
