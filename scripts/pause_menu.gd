extends Control

func _ready() -> void:
	$AnimationPlayer.play("RESET")

func pause():
	get_tree().paused = true
	$AnimationPlayer.play("blur")
	
func resume():
	get_tree().paused = false
	$AnimationPlayer.play_backwards("blur")

func _on_resume_pressed() -> void:
	resume()
	$click.play()

func _on_quit_pressed() -> void:
	get_tree().paused = false
	$click.play()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_restart_pressed() -> void:
	resume()
	get_tree().reload_current_scene()
	$click.play()

func _on_pause_button_pressed() -> void:
	pause()
	$click.play()
