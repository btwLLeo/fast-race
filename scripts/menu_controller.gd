extends Control

var settings_file = ConfigFile.new()

var vsync: int = 0

# - x : General , y : Music , z : SFX
var audio := Vector3(70.0, 70.0, 70.0)
var resolution_index := 0
var mesh_lod := 1.1
var max_display_resolution := Vector2i(1920, 1080)


@onready var resolution_option_button = get_node("%Resolution_Optionbutton")
@onready var option_container = get_node("%OptionContainer")
@onready var main_container = get_node("%MainContainer")
@onready var title = get_node("Title")
var max_volume_music = -4.077
var max_volume_click = -0.205

func _get_resolution(index) -> Vector2i:
	var resolution_arr = resolution_option_button.get_item_text(index).split("x")
	return Vector2i(int(resolution_arr[0]), int(resolution_arr[1]))


func _check_resolution(resolution: Vector2i):
	var boh = 100
	var j = 0
	for i in resolution_option_button.get_item_count():
		if _get_resolution(i) == resolution:
			return i
		if abs(_get_resolution(i).x + _get_resolution(i).y - (resolution.x + resolution.y)) < boh:
			j = i
	return j


func _first_time() -> void:
	print("first")
	DisplayServer.window_set_size(DisplayServer.screen_get_size())
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	DisplayServer.window_set_vsync_mode(vsync)
	resolution_option_button.select(_check_resolution(DisplayServer.screen_get_size()))
	get_tree().root.mesh_lod_threshold = mesh_lod
	resolution_index = _check_resolution(get_window().size)
	print(_get_resolution(resolution_index))
	# -- Video
	settings_file.set_value("VIDEO", "Resolution", resolution_index)
	settings_file.set_value("VIDEO", "vsync", vsync)
	settings_file.set_value("VIDEO", "Graphics", mesh_lod)
	# -- audio
	settings_file.set_value("audio", "General", audio.x)
	settings_file.set_value("audio", "Music", audio.y)
	settings_file.set_value("audio", "SFX", audio.z)
	
	settings_file.set_value("game", "enemies", 0)
	settings_file.set_value("game", "difficulty", 30)
	
	Global.lod = mesh_lod
	Global.audio = audio
	Global.vsync = vsync
	Global.n_enemies = 0
	Global.max_speed = 30

	settings_file.save(OS.get_user_data_dir() + "/settings.cfg")


func _load_settings():
	if settings_file.load(OS.get_user_data_dir() + "/settings.cfg") != OK:
		_first_time()
	else:
		resolution_index = settings_file.get_value("VIDEO", "Resolution")
		print(_get_resolution(resolution_index))
		_on_resolution_optionbutton_item_selected(resolution_index)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		vsync = settings_file.get_value("VIDEO", "vsync")
		DisplayServer.window_set_vsync_mode(vsync)
		mesh_lod = settings_file.get_value("VIDEO", "Graphics")
		get_tree().root.mesh_lod_threshold = mesh_lod
		audio.x = settings_file.get_value("audio", "General")
		audio.y = settings_file.get_value("audio", "Music")
		audio.z = settings_file.get_value("audio", "SFX")
		Global.n_enemies = settings_file.get_value("game", "enemies")
		Global.max_speed = settings_file.get_value("game", "difficulty")
		Global.laps = settings_file.get_value("game", "laps")
		%level_Optionbutton.select((Global.max_speed - 30) / 15)
		%enemies_OptionButton.select(Global.n_enemies)
		%General_HScrollBar.value = audio.x
		%Music_HScrollBar.value = audio.y
		%SFX_HScrollBar.value = audio.z
		%Vsync_OptionButton.select(vsync)
		%Preset_HSlider.value = mesh_lod * 10 - 1
		%laps_OptionButton.select(Global.laps - 1)
		Global.lod = mesh_lod
		Global.audio = audio
		Global.vsync = vsync



func _save_settings() -> void:
	# -- Video
	settings_file.set_value("VIDEO", "Resolution", resolution_index)
	print(_get_resolution(resolution_index))
	settings_file.set_value("VIDEO", "vsync", vsync)
	settings_file.set_value("VIDEO", "Graphics", mesh_lod)
	# -- audio
	settings_file.set_value("audio", "General", audio.x)
	settings_file.set_value("audio", "Music", audio.y)
	settings_file.set_value("audio", "SFX", audio.z)
	# -- game
	settings_file.set_value("game", "enemies", Global.n_enemies)
	settings_file.set_value("game", "difficulty", Global.max_speed)
	settings_file.set_value("game", "laps", Global.laps)

	var file_path = OS.get_user_data_dir() + "/settings.cfg"
	settings_file.save(file_path)


func _ready():
	_load_settings()
	resolution_option_button.select(resolution_index)
	$AudioStreamPlayer.play()
	


func _on_start_button_pressed():
	_save_settings()
	$click.play()
	get_tree().change_scene_to_file("res://scenes/node_3d.tscn")


func _on_option_button_pressed():
	option_container.visible = true
	main_container.visible = false
	title.visible = false
	$click.play()


func _on_exit_button_pressed():
	_save_settings()
	$click.play()
	get_tree().quit()


# -- VIDEO TAB --


func _on_resolution_optionbutton_item_selected(index):
	Global.scaling = _get_resolution(index).y / 1080
	get_viewport().scaling_3d_scale = Global.scaling
	resolution_index = index
	$click.play()

func _on_window_mode_optionbutton_item_selected(index):
	pass


func _on_preset_h_slider_value_changed(value):
	mesh_lod = (value + 1) / 10
	get_tree().root.mesh_lod_threshold = mesh_lod
	Global.lod = mesh_lod
	$click.play()

# -- audio TAB --


func _on_general_h_scroll_bar_value_changed(value):
	audio.x = value
	Global.audio = audio
	$click.volume_db = lerp(-80.0, max_volume_click, audio.x * audio.z / 10000.0)
	$AudioStreamPlayer.volume_db = lerp(-80.0, max_volume_music, audio.x * audio.y / 10000.0)


func _on_music_h_scroll_bar_value_changed(value):
	audio.y = value
	Global.audio = audio
	$AudioStreamPlayer.volume_db = lerp(-80.0, max_volume_music, audio.x * audio.y / 10000.0)

func _on_sfx_h_scroll_bar_value_changed(value):
	audio.z = value
	Global.audio = audio
	$click.volume_db = lerp(-80.0, max_volume_click, audio.x * audio.z / 10000.0)

# -- Save and Exit buttons


func _on_return_button_pressed():
	main_container.visible = true
	option_container.visible = false
	title.visible = true
	$click.play()


func _on_apply_button_pressed():
	main_container.visible = true
	option_container.visible = false
	title.visible = true
	_save_settings()
	$click.play()


func _on_vsync_option_button_item_selected(index):
	vsync = index
	DisplayServer.window_set_vsync_mode(vsync)
	$click.play()


func _on_level_optionbutton_item_selected(index: int) -> void:
	Global.max_speed = 15 * index + 30


func _on_enemies_option_button_item_selected(index: int) -> void:
	Global.n_enemies = index


func _on_laps_option_button_item_selected(index: int) -> void:
	Global.laps = index + 1
