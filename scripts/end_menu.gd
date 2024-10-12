extends Control

var classifica = []
var tempo = "00.00.00"
var posizione = "1st"
var p1 = 0
@onready var max_volume_music = $AudioStreamPlayer.volume_db
@onready var max_volume_click = $click.volume_db

func _ready() -> void:
	$Panel/HBoxContainer2/position.text = Global.posizione
	$Panel/HBoxContainer4/time.text = Global.tempo
	$Panel/ranking_label.text = Global.make_classifica()
	$AudioStreamPlayer.play()
	$AudioStreamPlayer.volume_db = lerp(-80.0, max_volume_music, Global.audio.x * Global.audio.y / 10000.0)
	$click.volume_db = lerp(-80.0, max_volume_click, Global.audio.x * Global.audio.z / 10000.0)

func _on_btn_1_pressed() -> void:
	$click.play()
	get_tree().change_scene_to_file("res://scenes/node_3d.tscn")
	


func _on_btn_2_pressed() -> void:
	$click.play()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
