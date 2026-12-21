extends Control
## Controls screen (opened from Settings). Lists every action with two keyboard keys and two
## controller buttons, read straight from Project Settings > Input Map.
## Rebinding: press a key/button slot ("Press a key..." / "Press a button..."), then press the
## new key or controller button. Pressing the other kind (a key while waiting for a button,
## or the other way round) cancels.
## If another action already has it, the two swap (Creech's rule), so nothing is left unbound.
## Only controller BUTTONS are listed; the left stick also moves you but is never shown.
## Changes are not saved yet (that's the next step).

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

## How many keys and how many controller buttons each action can have.
const SLOTS := 2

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

## The two kinds of slot: keyboard keys and controller buttons.
enum Kind { KEY, PAD }

## The slot buttons, by "action/kind/slot" (e.g. "move_up/0/1").
var _slot_buttons := {}
## The slot waiting for a new key or button ("" = not waiting).
var _waiting := ""


func _ready() -> void:
	for action in ACTIONS:
		_add_row(action[0], action[1])
	_refresh()
	%BackButton.pressed.connect(_on_back_pressed)
	%BackButton.grab_focus()


## One row of the grid: action name | key 1 | key 2 | button 1 | button 2.
func _add_row(action: String, shown_name: String) -> void:
	var name_label := Label.new()
	name_label.text = shown_name
	%Grid.add_child(name_label)
	for kind in [Kind.KEY, Kind.PAD]:
		for slot in SLOTS:
			var button := Button.new()
			button.custom_minimum_size = Vector2(88 if kind == Kind.KEY else 120, 0)
			button.pressed.connect(_on_slot_pressed.bind(action, kind, slot))
			%Grid.add_child(button)
			_slot_buttons[_id(action, kind, slot)] = button


func _id(action: String, kind: Kind, slot: int) -> String:
	return "%s/%d/%d" % [action, kind, slot]


## Writes the current keys and buttons on all the slot buttons.
func _refresh() -> void:
	for action in ACTIONS:
		for kind in [Kind.KEY, Kind.PAD]:
			var codes := _codes_of(action[0], kind)
			for slot in SLOTS:
				var button: Button = _slot_buttons[_id(action[0], kind, slot)]
				button.text = _code_name(kind, codes[slot]) if slot < codes.size() else "-"


func _on_slot_pressed(action: String, kind: Kind, slot: int) -> void:
	_waiting = _id(action, kind, slot)
	_slot_buttons[_waiting].text = "Press a key..." if kind == Kind.KEY else "Press a button..."


func _input(event: InputEvent) -> void:
	if _waiting == "":
		return
	var pressed_kind := -1
	var code := 0
	if event is InputEventKey and event.pressed and not event.echo:
		pressed_kind = Kind.KEY
		code = _physical(event as InputEventKey)
	elif event is InputEventJoypadButton and event.pressed:
		pressed_kind = Kind.PAD
		code = (event as InputEventJoypadButton).button_index
	if pressed_kind == -1:
		return
	# Any key counts, even Esc, so this press must not also do anything else.
	get_viewport().set_input_as_handled()
	var parts := _waiting.split("/")
	var focus_back: Button = _slot_buttons[_waiting]
	_waiting = ""
	if pressed_kind == int(parts[1]):
		_rebind(parts[0], pressed_kind as Kind, int(parts[2]), code)
	_refresh()  # also puts the old text back when cancelled
	focus_back.grab_focus()


## Gives the action's key/button number `slot` the new code. If another action (or the other
## slot) already has it, that one gets this slot's old code instead (they swap).
func _rebind(action: String, kind: Kind, slot: int, new_code: int) -> void:
	var codes := _codes_of(action, kind)
	var old_code := codes[slot] if slot < codes.size() else -1
	if old_code == new_code:
		return
	# Swap: whoever had the new code gets the old one.
	for other in ACTIONS:
		var other_codes := _codes_of(other[0], kind)
		var i := other_codes.find(new_code)
		if i != -1:
			if old_code == -1:
				other_codes.remove_at(i)
			else:
				other_codes[i] = old_code
			_set_codes(other[0], kind, other_codes)
	codes = _codes_of(action, kind)
	if slot < codes.size():
		codes[slot] = new_code
	else:
		codes.append(new_code)
	_set_codes(action, kind, codes)


## The action's keys (as physical key codes) or controller buttons (button numbers), in order.
func _codes_of(action: String, kind: Kind) -> Array[int]:
	var codes: Array[int] = []
	for event in InputMap.action_get_events(action):
		if kind == Kind.KEY and event is InputEventKey:
			codes.append(_physical(event as InputEventKey))
		elif kind == Kind.PAD and event is InputEventJoypadButton:
			codes.append((event as InputEventJoypadButton).button_index)
	return codes


## Replaces the action's keys or buttons. Everything else (the other kind, the stick) is kept.
func _set_codes(action: String, kind: Kind, codes: Array[int]) -> void:
	for event in InputMap.action_get_events(action):
		if (kind == Kind.KEY and event is InputEventKey) or (kind == Kind.PAD and event is InputEventJoypadButton):
			InputMap.action_erase_event(action, event)
	for code in codes:
		if kind == Kind.KEY:
			var key_event := InputEventKey.new()
			key_event.physical_keycode = code as Key
			InputMap.action_add_event(action, key_event)
		else:
			var pad_event := InputEventJoypadButton.new()
			pad_event.device = -1  # any controller
			pad_event.button_index = code as JoyButton
			InputMap.action_add_event(action, pad_event)


## Which key it is by its position on the keyboard (works with any keyboard layout).
func _physical(event: InputEventKey) -> int:
	return event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode


## What to write on a slot button, e.g. "W", "Space", "A / Cross".
func _code_name(kind: Kind, code: int) -> String:
	if kind == Kind.PAD:
		return BUTTON_NAMES.get(code, "Button %d" % code)
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(code as Key))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings_menu.tscn")
