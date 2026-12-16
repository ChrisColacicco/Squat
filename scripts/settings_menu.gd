extends Control
## Settings screen.
## Volume sliders go from 0 (silent) to 1 (full volume).
## Display: VSync on/off, and window mode.

# The order of the items in %WindowModeOption.
const WINDOWED := 0
const FULLSCREEN := 1
const WINDOWED_FULLSCREEN := 2


func _ready() -> void:
	# Start each control at the current setting.
	%MasterSlider.value = _get_bus_volume("Master")
	%MusicSlider.value = _get_bus_volume("Music")
	%SfxSlider.value = _get_bus_volume("SFX")
	%VsyncCheck.button_pressed = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED
	_update_vsync_text()
	%WindowModeOption.selected = _get_window_mode()

	# Connect after setting the values, so loading the screen doesn't trigger them.
	%MasterSlider.value_changed.connect(_on_volume_changed.bind("Master"))
	%MusicSlider.value_changed.connect(_on_volume_changed.bind("Music"))
	%SfxSlider.value_changed.connect(_on_volume_changed.bind("SFX"))
	%VsyncCheck.toggled.connect(_on_vsync_toggled)
	%WindowModeOption.item_selected.connect(_on_window_mode_selected)
	%BackButton.pressed.connect(_on_back_pressed)

	%MasterSlider.grab_focus()


func _process(_delta: float) -> void:
	# Temporary: shows frames per second so you can see VSync working.
	%FpsLabel.text = "FPS: %d" % Engine.get_frames_per_second()


# --- Volume ---

func _on_volume_changed(value: float, bus_name: String) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	AudioServer.set_bus_mute(bus, value <= 0.0)
	print(bus_name, " volume: ", value)

	# Play a test sound so you can hear Main Volume and Sound Effects change.
	# (There's no music yet, so the Music slider has nothing to hear.)
	if bus_name != "Music":
		%TestBlip.play()


func _get_bus_volume(bus_name: String) -> float:
	var bus := AudioServer.get_bus_index(bus_name)
	if AudioServer.is_bus_mute(bus):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(bus))


# --- Display ---

func _on_vsync_toggled(on: bool) -> void:
	if on:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_update_vsync_text()
	print("VSync: ", on)


func _update_vsync_text() -> void:
	%VsyncCheck.text = "On" if %VsyncCheck.button_pressed else "Off"


func _on_window_mode_selected(index: int) -> void:
	match index:
		WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		FULLSCREEN:
			# Takes over the screen completely.
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		WINDOWED_FULLSCREEN:
			# A borderless window the size of the screen. Alt-tabbing is smoother.
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	print("Display: ", %WindowModeOption.get_item_text(index))


func _get_window_mode() -> int:
	match DisplayServer.window_get_mode():
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			return FULLSCREEN
		DisplayServer.WINDOW_MODE_FULLSCREEN:
			return WINDOWED_FULLSCREEN
		_:
			return WINDOWED


# --- Navigation ---

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
