extends Control
## Settings screen. Volume sliders go from 0 (silent) to 1 (full volume).


func _ready() -> void:
	# Start each slider where its audio bus currently is.
	%MasterSlider.value = _get_bus_volume("Master")
	%MusicSlider.value = _get_bus_volume("Music")
	%SfxSlider.value = _get_bus_volume("SFX")

	# Connect after setting the values, so loading the screen doesn't trigger them.
	%MasterSlider.value_changed.connect(_on_volume_changed.bind("Master"))
	%MusicSlider.value_changed.connect(_on_volume_changed.bind("Music"))
	%SfxSlider.value_changed.connect(_on_volume_changed.bind("SFX"))
	%BackButton.pressed.connect(_on_back_pressed)

	%MasterSlider.grab_focus()


func _on_volume_changed(value: float, bus_name: String) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	AudioServer.set_bus_mute(bus, value <= 0.0)
	print(bus_name, " volume: ", value)

	# Play a test sound so you can hear Main Volume and Sound Effects change.
	# (There's no music yet, so the Music slider has nothing to hear.)
	if bus_name != "Music":
		%TestBlip.play()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _get_bus_volume(bus_name: String) -> float:
	var bus := AudioServer.get_bus_index(bus_name)
	if AudioServer.is_bus_mute(bus):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(bus))
