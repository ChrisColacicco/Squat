extends Control
## Controls screen (opened from Settings). Lists every action with its keyboard keys and
## controller buttons, read straight from Project Settings > Input Map.
## For now it only shows them; rebinding comes in the next steps.

## The actions to list, in order, with the name shown on screen.
const ACTIONS := [
	["move_up", "Move up"],
	["move_down", "Move down"],
	["move_left", "Move left"],
	["move_right", "Move right"],
	["interact", "Interact"],
	["key_items", "Show items"],
	["menu", "Menu"],
]

## Names for controller buttons (Godot's button numbers). Xbox name / PlayStation name.
const BUTTON_NAMES := {
	JOY_BUTTON_A: "A / Cross",
	JOY_BUTTON_B: "B / Circle",
	JOY_BUTTON_X: "X / Square",
	JOY_BUTTON_Y: "Y / Triangle",
	JOY_BUTTON_BACK: "Back / Share",
	JOY_BUTTON_START: "Start / Options",
	JOY_BUTTON_LEFT_SHOULDER: "LB / L1",
	JOY_BUTTON_RIGHT_SHOULDER: "RB / R1",
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_DPAD_UP: "D-pad up",
	JOY_BUTTON_DPAD_DOWN: "D-pad down",
	JOY_BUTTON_DPAD_LEFT: "D-pad left",
	JOY_BUTTON_DPAD_RIGHT: "D-pad right",
}


func _ready() -> void:
	for action in ACTIONS:
		_add_row(action[0], action[1])
	%BackButton.pressed.connect(_on_back_pressed)
	%BackButton.grab_focus()


## One row of the grid: action name | keyboard keys | controller buttons.
func _add_row(action: String, shown_name: String) -> void:
	var keys: Array[String] = []
	var buttons: Array[String] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			keys.append(_key_name(event as InputEventKey))
		elif event is InputEventJoypadButton:
			var button := (event as InputEventJoypadButton).button_index
			buttons.append(BUTTON_NAMES.get(button, "Button %d" % button))
	for text in [shown_name, ", ".join(keys), ", ".join(buttons)]:
		var label := Label.new()
		label.text = text if text != "" else "-"
		%Grid.add_child(label)


## The name of a key as printed on the player's keyboard (e.g. "W", "Space", "Escape").
func _key_name(event: InputEventKey) -> String:
	var code := event.keycode
	if code == KEY_NONE:
		# The Input Map stores "physical" keys (the key's position on the keyboard).
		code = DisplayServer.keyboard_get_keycode_from_physical(event.physical_keycode)
	return OS.get_keycode_string(code)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings_menu.tscn")
