extends Control
## Settings screen. Shows the values from GameSettings and sends changes back to it.
## GameSettings (scripts/game_settings.gd) does the actual applying and saving.


func _ready() -> void:
	# Start each control at the saved setting.
	%MasterSlider.value = GameSettings.master_volume
	%MusicSlider.value = GameSettings.music_volume
	%SfxSlider.value = GameSettings.sfx_volume
	%VsyncCheck.button_pressed = GameSettings.vsync
	_update_vsync_text()
	# The dropdown items are in the same order as GameSettings.WindowMode.
	%WindowModeOption.selected = GameSettings.window_mode

	# Connect after setting the values, so loading the screen doesn't trigger them.
	%MasterSlider.value_changed.connect(_on_master_changed)
	%MusicSlider.value_changed.connect(_on_music_changed)
	%SfxSlider.value_changed.connect(_on_sfx_changed)
	%VsyncCheck.toggled.connect(_on_vsync_toggled)
	%WindowModeOption.item_selected.connect(_on_window_mode_selected)
	%ControlsButton.pressed.connect(_on_controls_pressed)
	%BackButton.pressed.connect(_on_back_pressed)

	%MasterSlider.grab_focus()


func _process(_delta: float) -> void:
	# Temporary: shows frames per second so you can see VSync working.
	%FpsLabel.text = "FPS: %d" % Engine.get_frames_per_second()


# --- Volume ---

func _on_master_changed(value: float) -> void:
	GameSettings.set_master_volume(value)
	%TestBlip.play()


func _on_music_changed(value: float) -> void:
	# There's no music yet, so there's nothing to hear for this one.
	GameSettings.set_music_volume(value)


func _on_sfx_changed(value: float) -> void:
	GameSettings.set_sfx_volume(value)
	%TestBlip.play()


# --- Display ---

func _on_vsync_toggled(on: bool) -> void:
	GameSettings.set_vsync(on)
	_update_vsync_text()


func _update_vsync_text() -> void:
	%VsyncCheck.text = "On" if %VsyncCheck.button_pressed else "Off"


func _on_window_mode_selected(index: int) -> void:
	GameSettings.set_window_mode(index)


# --- Navigation ---

func _on_controls_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/controls_menu.tscn")


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
