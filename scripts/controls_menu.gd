extends Control
## Controls screen (opened from Settings). Lists every action with its two keyboard keys and
## its controller buttons, read straight from Project Settings > Input Map.
## Rebinding a key: press its button ("Press a key..."), then press the new key.
## If another action already uses that key, the two swap (Creech's rule), so no action is
## ever left without a key. Changes are not saved yet (that's the next step).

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

## How many keys each action can have (Key 1 and Key 2 columns).
const KEY_SLOTS := 2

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

## The key buttons, by "action/slot" (e.g. "move_up/0").
var _key_buttons := {}
## The key button waiting for a new key ("" = not waiting), e.g. "interact/1".
var _waiting := ""


func _ready() -> void:
	for action in ACTIONS:
		_add_row(action[0], action[1])
	_refresh_keys()
	%BackButton.pressed.connect(_on_back_pressed)
	%BackButton.grab_focus()


## One row of the grid: action name | key 1 | key 2 | controller buttons.
func _add_row(action: String, shown_name: String) -> void:
	var name_label := Label.new()
	name_label.text = shown_name
	%Grid.add_child(name_label)
	for slot in KEY_SLOTS:
		var button := Button.new()
		button.custom_minimum_size = Vector2(96, 0)
		button.pressed.connect(_on_key_button_pressed.bind(action, slot))
		%Grid.add_child(button)
		_key_buttons["%s/%d" % [action, slot]] = button
	var buttons: Array[String] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			var index := (event as InputEventJoypadButton).button_index
			buttons.append(BUTTON_NAMES.get(index, "Button %d" % index))
	var pad_label := Label.new()
	pad_label.text = ", ".join(buttons) if not buttons.is_empty() else "-"
	%Grid.add_child(pad_label)


## Writes the current keys on all the key buttons.
func _refresh_keys() -> void:
	for action in ACTIONS:
		var keys := _keys_of(action[0])
		for slot in KEY_SLOTS:
			var button: Button = _key_buttons["%s/%d" % [action[0], slot]]
			button.text = _key_name(keys[slot]) if slot < keys.size() else "-"


func _on_key_button_pressed(action: String, slot: int) -> void:
	_waiting = "%s/%d" % [action, slot]
	_key_buttons[_waiting].text = "Press a key..."


func _input(event: InputEvent) -> void:
	if _waiting == "":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		# Any key counts, even Esc, so this key press must not also do anything else.
		get_viewport().set_input_as_handled()
		var parts := _waiting.split("/")
		var focus_back: Button = _key_buttons[_waiting]
		_waiting = ""
		_rebind(parts[0], int(parts[1]), _physical(event as InputEventKey))
		_refresh_keys()
		focus_back.grab_focus()


## Gives action's key number `slot` the new key. If another action (or the other slot)
## already has that key, it gets this slot's old key instead (they swap).
func _rebind(action: String, slot: int, new_key: Key) -> void:
	var old_key := KEY_NONE
	var keys := _keys_of(action)
	if slot < keys.size():
		old_key = keys[slot]
	if old_key == new_key:
		return
	# Swap: whoever had the new key gets the old one.
	for other in ACTIONS:
		var other_keys := _keys_of(other[0])
		var i := other_keys.find(new_key)
		if i != -1:
			if old_key == KEY_NONE:
				other_keys.remove_at(i)
			else:
				other_keys[i] = old_key
			_set_keys(other[0], other_keys)
	keys = _keys_of(action)
	if slot < keys.size():
		keys[slot] = new_key
	else:
		keys.append(new_key)
	_set_keys(action, keys)


## The action's keyboard keys, in order (as physical key codes).
func _keys_of(action: String) -> Array[Key]:
	var keys: Array[Key] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			keys.append(_physical(event as InputEventKey))
	return keys


## Replaces the action's keyboard keys (controller buttons are kept).
func _set_keys(action: String, keys: Array[Key]) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			InputMap.action_erase_event(action, event)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)


## Which key it is by its position on the keyboard (works with any keyboard layout).
func _physical(event: InputEventKey) -> Key:
	return event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode


## The name of a key as printed on the player's keyboard (e.g. "W", "Space", "Escape").
func _key_name(physical_key: Key) -> String:
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(physical_key))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings_menu.tscn")
