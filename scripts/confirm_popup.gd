class_name ConfirmPopup
extends Control
## A reusable "are you sure?" box. Covers the screen with a dark overlay
## so nothing behind it can be clicked until you answer.
##
## Use it like this:
##     %ConfirmPopup.ask("Delete this?", _on_delete_confirmed, "Delete", "Cancel")
## The function you pass is only called if the player picks Yes.

## Emitted after the popup closes, whatever the answer.
signal closed

var _on_yes := Callable()


func _ready() -> void:
	hide()
	%YesButton.pressed.connect(_answer.bind(true))
	%NoButton.pressed.connect(_answer.bind(false))
	# Keep keyboard/controller focus inside the popup while it's open.
	for button: Button in [%YesButton, %NoButton]:
		var other: Button = %NoButton if button == %YesButton else %YesButton
		for side in ["left", "right"]:
			button.set("focus_neighbor_" + side, button.get_path_to(other))
		for side in ["top", "bottom"]:
			button.set("focus_neighbor_" + side, button.get_path_to(button))
		button.focus_next = button.get_path_to(other)
		button.focus_previous = button.get_path_to(other)


func ask(message: String, on_yes: Callable, yes_text := "Yes", no_text := "No") -> void:
	%MessageLabel.text = message
	%YesButton.text = yes_text
	%NoButton.text = no_text
	_on_yes = on_yes
	show()
	# Start on No, so pressing Enter by accident doesn't delete anything.
	%NoButton.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	# Esc / back button = No.
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_answer(false)


func _answer(yes: bool) -> void:
	hide()
	if yes and _on_yes.is_valid():
		_on_yes.call()
	_on_yes = Callable()
	closed.emit()
