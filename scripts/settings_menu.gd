extends Control

func _ready() -> void:
	%MasterSlider.value = GameSettings.master_volume
	%MasterSlider.value_changed.connect(_on_master_changed)
	%BackButton.pressed.connect(_on_back_pressed)

func _on_master_changed(value: float) -> void:
	GameSettings.master_volume = value
	GameSettings.apply_all()

func _on_back_pressed() -> void:
	GameSettings.save_settings()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
