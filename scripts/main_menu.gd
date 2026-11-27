extends Control

func _ready() -> void:
	%NewGameButton.pressed.connect(_on_new_game_pressed)
	%SettingsButton.pressed.connect(_on_settings_pressed)
	%QuitButton.pressed.connect(_on_quit_pressed)

func _on_new_game_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/save_slots.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings_menu.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
