extends Camera3D


@onready var player = $"../../../../Node3D"

func _process(delta: float) -> void:
	#position = Vector3(player.position.x, position.y, player.position.z)
	rotation.y = player.rotation.y
