extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AudioStreamPlayer2D.play()
	$"3".show()
	await get_tree().create_timer(1.0).timeout
	$"3".hide()
	$"2".show()
	await get_tree().create_timer(1.0).timeout
	$"2".hide()
	$"1".show()
	await get_tree().create_timer(1.0).timeout
	$"1".hide()
	$"go".show()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
