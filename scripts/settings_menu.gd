extends Control

func _ready() -> void:
	%MasterSlider.value = GameSettings.master_volume
	%MusicSlider.value = GameSettings.music_volume
	%SfxSlider.value = GameSettings.sfx_volume
	%FullscreenCheck.button_pressed = GameSettings.fullscreen
	%VsyncCheck.button_pressed = GameSettings.vsync

	%MasterSlider.value_changed.connect(_on_master_changed)
	%MusicSlider.value_changed.connect(_on_music_changed)
	%SfxSlider.value_changed.connect(_on_sfx_changed)
	%FullscreenCheck.toggled.connect(_on_fullscreen_toggled)
	%VsyncCheck.toggled.connect(_on_vsync_toggled)
	%BackButton.pressed.connect(_on_back_pressed)

func _on_master_changed(value: float) -> void:
	GameSettings.master_volume = value
	GameSettings.apply_all()

func _on_music_changed(value: float) -> void:
	GameSettings.music_volume = value
	GameSettings.apply_all()

func _on_sfx_changed(value: float) -> void:
	GameSettings.sfx_volume = value
	GameSettings.apply_all()

func _on_fullscreen_toggled(on: bool) -> void:
	GameSettings.fullscreen = on
	GameSettings.apply_all()

func _on_vsync_toggled(on: bool) -> void:
	GameSettings.vsync = on
	GameSettings.apply_all()

func _on_back_pressed() -> void:
	GameSettings.save_settings()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
