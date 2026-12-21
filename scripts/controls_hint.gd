extends CanvasLayer
## A small box in the top-left corner that tells a new player the controls.
## Shows keyboard keys, or controller buttons while a controller is plugged in.
## It fades out once the player has moved AND pressed interact, and then never
## shows again for this save ("seen_controls_hint" in the save file).
## The words are in scripts/controls_hint_text.gd; the key names come from the real
## (possibly rebound) controls, via ControlNames.

const SEEN_FLAG := "seen_controls_hint"
const FADE_SECONDS := 1.0

var _moved := false
var _interacted := false
var _fading := false


func _ready() -> void:
	if SaveManager.load_slot(SaveManager.current_slot).get(SEEN_FLAG, false):
		queue_free()  # already learned the controls in this save
		return
	# Swap the text when a controller is plugged in or pulled out.
	Input.joy_connection_changed.connect(func(_device: int, _connected: bool) -> void: _refresh_text())
	_refresh_text()


func _refresh_text() -> void:
	var pad := not Input.get_connected_joypads().is_empty()
	var names := {
		"move": ControlNames.move(pad),
		"interact": ControlNames.first("interact", pad),
		"key_items": ControlNames.first("key_items", pad),
		"menu": ControlNames.first("menu", pad),
	}
	var lines: Array[String] = []
	for line in ControlsHintText.LINES:
		lines.append(line.format(names))
	%HintLabel.text = "\n".join(lines)


func _process(_delta: float) -> void:
	# Hide while a text box is open, so the two don't fight for attention.
	%Panel.visible = not Dialogue.is_open()


func _input(event: InputEvent) -> void:
	# Only count key presses made while walking around (not ones that move a text box on).
	if _fading or Dialogue.is_open():
		return
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		if event.is_action_pressed(action):
			_moved = true
	if event.is_action_pressed("interact"):
		_interacted = true
	if _moved and _interacted:
		_fade_out()


func _fade_out() -> void:
	_fading = true
	_save_seen()
	var tween := create_tween()
	tween.tween_property(%Panel, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(queue_free)


func _save_seen() -> void:
	var slot := SaveManager.current_slot
	if slot == 0:
		return  # no save being played (running the room on its own with F6)
	var data := SaveManager.load_slot(slot)
	data[SEEN_FLAG] = true
	SaveManager.save_slot(slot, data)
