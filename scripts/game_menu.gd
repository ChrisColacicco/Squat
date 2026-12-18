extends CanvasLayer
## The in-game menu: Items, Settings, Save, Quit.
## Opens and closes with the "menu" action: Esc / Tab, or Y / Triangle / Start on a controller.
## While it's open the game is paused (get_tree().paused), so nothing moves.
## This node keeps running while paused (Process > Mode = Always).
## Add game_menu.tscn to every game room, as the LAST child (so it gets the keys first).
##
## Quit swaps the buttons for "Quit to...": Title screen / Desktop / Back.
## Items, Settings and Save are greyed out until they're built.


func _ready() -> void:
	%QuitButton.pressed.connect(_show_quit_choices)
	%TitleScreenButton.pressed.connect(_quit_to_title)
	%DesktopButton.pressed.connect(func(): get_tree().quit())
	%QuitBackButton.pressed.connect(_show_main_buttons)


func is_open() -> bool:
	return %Screen.visible


func open() -> void:
	%Screen.show()
	get_tree().paused = true
	_show_main_buttons()


func close() -> void:
	%Screen.hide()
	get_tree().paused = false


# _input (not _unhandled_input), so Tab reaches us before the buttons use it to move focus.
func _input(event: InputEvent) -> void:
	if is_open():
		if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			if %QuitButtons.visible:
				_show_main_buttons()  # Esc on "Quit to..." = Back
			else:
				close()
	elif event.is_action_pressed("menu") and not Dialogue.is_open():
		get_viewport().set_input_as_handled()
		open()


func _show_main_buttons() -> void:
	%Title.text = "Menu"
	%QuitButtons.hide()
	%MainButtons.show()
	# Focus the first button that works, so keyboard/controller can move around.
	for button: Button in %MainButtons.get_children():
		if not button.disabled:
			button.grab_focus()
			break


func _show_quit_choices() -> void:
	%Title.text = "Quit to..."
	%MainButtons.hide()
	%QuitButtons.show()
	%TitleScreenButton.grab_focus()


func _quit_to_title() -> void:
	close()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
