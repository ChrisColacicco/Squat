extends Control

func _ready() -> void:
	%NewGameButton.pressed.connect(_on_new_game_pressed)
	%ContinueButton.pressed.connect(_on_continue_pressed)
	%SettingsButton.pressed.connect(_on_settings_pressed)
	%QuitButton.pressed.connect(_on_quit_pressed)

	%ContinueButton.disabled = not SaveManager.has_any_save()
	if %ContinueButton.disabled:
		%NewGameButton.grab_focus()
	else:
		%ContinueButton.grab_focus()

func _on_new_game_pressed() -> void:
	SaveManager.continue_mode = false
	get_tree().change_scene_to_file("res://scenes/save_slots.tscn")

func _on_continue_pressed() -> void:
	SaveManager.continue_mode = true
	get_tree().change_scene_to_file("res://scenes/save_slots.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings_menu.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
