extends Node3D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AudioStreamPlayer2D.volume_db = lerp(-80.0, $AudioStreamPlayer2D.volume_db, Global.audio.x * Global.audio.z / 10000.0)
	$AudioStreamPlayer2D.play()
	await get_tree().create_timer(0.44).timeout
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
	Global.go = true
	await get_tree().create_timer(1.0).timeout
	$"go".hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
