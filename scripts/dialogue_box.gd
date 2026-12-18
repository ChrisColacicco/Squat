extends CanvasLayer
## The text box for talking to people and looking at things in the game world.
## It's an autoload called Dialogue (Project Settings > Globals), so it works in every room.
##
## Show some lines:
##     Dialogue.say(["It's empty.", "Classic Ian."])
## A line is a String (no portrait, like looking at an object), or a Dictionary for
## someone talking:
##     {"speaker": "lawyer", "name": "Mr. Grim", "text": "Sign here."}
##   speaker = portrait file in assets/portraits/ (optional)
##   name    = shown above the text in red (optional)
## {name} inside a line = the player's name (same as cutscenes).
##
## Interact (E / Space / bottom button) or Enter: finish typing the line, then next line.
## The player can't move while the box is open (Player checks Dialogue.is_open()).
## Wait for it to close with:  await Dialogue.finished

signal finished

const LETTERS_PER_SECOND := 40.0

var _lines: Array = []
var _line := 0
var _typed := 0.0  # how many letters of the current line are showing


func is_open() -> bool:
	return %TextBox.visible


func say(lines: Array) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_line = 0
	%TextBox.show()
	_show_line()


func _process(delta: float) -> void:
	if not is_open():
		return
	# Type the line out a few letters at a time.
	if %Text.visible_ratio < 1.0:
		_typed += LETTERS_PER_SECOND * delta
		%Text.visible_characters = int(_typed)
	%NextArrow.visible = %Text.visible_ratio >= 1.0
	if %NextArrow.visible:
		# Blink the arrow.
		%NextArrow.modulate.a = 1.0 if int(Time.get_ticks_msec() / 400) % 2 == 0 else 0.0


func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_advance()


func _advance() -> void:
	# Still typing: show the whole line at once.
	if %Text.visible_ratio < 1.0:
		_typed = %Text.get_total_character_count()
		%Text.visible_ratio = 1.0
		return
	_line += 1
	if _line < _lines.size():
		_show_line()
	else:
		%TextBox.hide()
		finished.emit()


func _show_line() -> void:
	var line = _lines[_line]
	var text := ""
	var speaker := ""
	var speaker_name := ""
	if line is Dictionary:
		text = line.get("text", "")
		speaker = line.get("speaker", "")
		speaker_name = line.get("name", "")
	else:
		text = str(line)
	var player_name: String = SaveManager.load_slot(SaveManager.current_slot).get("player_name", "you")
	%Text.text = text.format({"name": player_name})
	%Text.visible_characters = 0
	_typed = 0.0
	%NameLabel.text = speaker_name
	%NameLabel.visible = speaker_name != ""
	_show_portrait(speaker)


func _show_portrait(speaker: String) -> void:
	var path := "res://assets/portraits/%s.png" % speaker
	if speaker != "" and ResourceLoader.exists(path):
		%Portrait.texture = load(path)
		%Portrait.show()
	else:
		if speaker != "":
			push_warning("No portrait for speaker '%s' (expected %s)" % [speaker, path])
		%Portrait.hide()
