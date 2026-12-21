class_name ControlNames
## Names of keys and controller buttons for the screen, e.g. "W", "Space", "A / Cross".
## Used by the Controls screen and the controls hint box, so both always show the real
## (possibly rebound) controls. Bindings come from GameSettings.get_bindings().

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

## Moving, in the order the hint names them ("WASD").
const MOVE_ACTIONS := ["move_up", "move_left", "move_down", "move_right"]
const DPAD := [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT]


## The name of a key (physical key code), as printed on the player's keyboard.
static func key_name(code: int) -> String:
	return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(code as Key))


## The name of a controller button (button number).
static func button_name(code: int) -> String:
	return BUTTON_NAMES.get(code, "Button %d" % code)


## The first key (pad = false) or controller button (pad = true) of an action, or "?" if none.
static func first(action: String, pad: bool) -> String:
	var codes := GameSettings.get_bindings(action, pad)
	if codes.is_empty():
		return "?"
	return button_name(codes[0]) if pad else key_name(codes[0])


## The move controls in one word: "WASD", "D-pad", or e.g. "I/J/K/L" after rebinding.
static func move(pad: bool) -> String:
	var names: Array[String] = []
	var all_dpad := true
	var all_letters := true
	for i in MOVE_ACTIONS.size():
		var codes := GameSettings.get_bindings(MOVE_ACTIONS[i], pad)
		if not pad or codes.is_empty() or codes[0] != DPAD[i]:
			all_dpad = false
		var label := first(MOVE_ACTIONS[i], pad)
		if label.length() != 1:
			all_letters = false
		names.append(label)
	if pad and all_dpad:
		return "D-pad"
	if not pad and all_letters:
		return "".join(names)  # e.g. "WASD"
	return "/".join(names)
