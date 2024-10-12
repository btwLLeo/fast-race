extends Control

var classifica = []
var tempo = "00.00.00"
var posizione = "1st"
var p1 = 0

func _ready() -> void:
	$Panel/HBoxContainer2/position.text = Global.posizione
	$Panel/HBoxContainer4/time.text = Global.tempo
	$Panel/ranking_label.text = Global.make_classifica()
	$AudioStreamPlayer.play()


func _on_btn_1_pressed() -> void:
	$click.play()
	get_tree().change_scene_to_file("res://scenes/node_3d.tscn")
	


func _on_btn_2_pressed() -> void:
	$click.play()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
