extends CanvasLayer
## The in-game menu: Items, Settings, Save, Quit.
## Opens and closes with the "menu" action: Esc / Tab, or Y / Triangle / Start on a controller.
## While it's open the game is paused (get_tree().paused), so nothing moves.
## This node keeps running while paused (Process > Mode = Always).
## Add game_menu.tscn to every game room, as the LAST child (so it gets the keys first).
##
## For now only Quit works; Items, Settings and Save are greyed out until they're built.


func _ready() -> void:
	%QuitButton.pressed.connect(_on_quit_pressed)
	# After "Quit?" is answered No, go back to the Quit button.
	%ConfirmPopup.closed.connect(func(): if is_open(): %QuitButton.grab_focus())


func is_open() -> bool:
	return %Screen.visible


func open() -> void:
	%Screen.show()
	get_tree().paused = true
	# Focus the first button that works, so keyboard/controller can move around.
	for button: Button in [%ItemsButton, %SettingsButton, %SaveButton, %QuitButton]:
		if not button.disabled:
			button.grab_focus()
			break


func close() -> void:
	%Screen.hide()
	get_tree().paused = false


# _input (not _unhandled_input), so Tab reaches us before the buttons use it to move focus.
func _input(event: InputEvent) -> void:
	if %ConfirmPopup.visible:
		return  # the popup handles its own keys
	if is_open():
		if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			close()
	elif event.is_action_pressed("menu") and not Dialogue.is_open():
		get_viewport().set_input_as_handled()
		open()


func _on_quit_pressed() -> void:
	%ConfirmPopup.ask("Quit to the title screen?", _quit, "Quit", "Keep playing")


func _quit() -> void:
	close()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
