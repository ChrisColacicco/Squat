extends Control
## Main menu: the first screen the player sees.


func _ready() -> void:
	%NewGameButton.pressed.connect(_on_new_game_pressed)
	%ContinueButton.pressed.connect(_on_continue_pressed)
	%SettingsButton.pressed.connect(_on_settings_pressed)
	%QuitButton.pressed.connect(_on_quit_pressed)

	# Nothing to continue if there are no saves.
	%ContinueButton.disabled = not SaveManager.has_any_save()

	# Highlight New Game so the menu works with keyboard or controller right away.
	%NewGameButton.grab_focus()


func _on_new_game_pressed() -> void:
	SaveSlotsMenu.mode = SaveSlotsMenu.Mode.NEW_GAME
	get_tree().change_scene_to_file("res://scenes/save_slots_menu.tscn")


func _on_continue_pressed() -> void:
	SaveSlotsMenu.mode = SaveSlotsMenu.Mode.CONTINUE
	get_tree().change_scene_to_file("res://scenes/save_slots_menu.tscn")


func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings_menu.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
