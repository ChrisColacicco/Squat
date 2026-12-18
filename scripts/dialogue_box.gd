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
##
## Ask a question with choices (Yes/No or anything else) and wait for the answer:
##     var answer := await Dialogue.ask("Clean the fridge?", ["Yes", "No"])
##     if answer == 0:   # 0 = the first choice, 1 = the second...
## The question types out like a normal line, then the choices pop up above the box
## (Up/Down to pick, interact/Enter to choose, Esc = the last choice). The question can
## be a Dictionary too, so an NPC can ask with their name and portrait.

signal finished
## Sent by ask() with the number of the picked choice (0 = first).
signal chosen(index: int)

const LETTERS_PER_SECOND := 40.0

var _lines: Array = []
var _line := 0
var _typed := 0.0  # how many letters of the current line are showing
var _choices: Array = []  # the choices of the question being asked (empty = not asking)


func is_open() -> bool:
	return %TextBox.visible


func say(lines: Array) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_line = 0
	%TextBox.show()
	_show_line()


## Shows the question, then the choices. Use it with await; returns the picked choice's number.
func ask(question, choices: Array = ["Yes", "No"]) -> int:
	_lines = [question]
	_line = 0
	_choices = choices
	%TextBox.show()
	_show_line()
	return await chosen


func _process(delta: float) -> void:
	if not is_open():
		return
	# Type the line out a few letters at a time.
	if not _done_typing():
		_typed += LETTERS_PER_SECOND * delta
		%Text.visible_characters = int(_typed)
		if _typed >= %Text.text.length():
			%Text.visible_characters = -1  # -1 = show everything
	var done_typing := _done_typing()
	%NextArrow.visible = done_typing and _choices.is_empty()
	if done_typing and not _choices.is_empty() and not %Choices.visible:
		_show_choices()
	if %NextArrow.visible:
		# Blink the arrow.
		%NextArrow.modulate.a = 1.0 if int(Time.get_ticks_msec() / 400) % 2 == 0 else 0.0


func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return
	if %Choices.visible:
		# Choosing: the buttons handle Up/Down/Enter/Space themselves; E needs a hand.
		if event.is_action_pressed("interact"):
			get_viewport().set_input_as_handled()
			var button := get_viewport().gui_get_focus_owner()
			if button is Button and button.get_parent() == %ChoiceList:
				button.pressed.emit()
		elif event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_pick(_choices.size() - 1)
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_advance()


func _advance() -> void:
	# Still typing: show the whole line at once.
	if not _done_typing():
		%Text.visible_characters = -1  # -1 = show everything
		return
	if not _choices.is_empty():
		return  # asking: wait for a choice
	_line += 1
	if _line < _lines.size():
		_show_line()
	else:
		%TextBox.hide()
		finished.emit()


## True when the whole line is showing.
## (Counts the letters in the text itself. Label.visible_ratio isn't safe here: right after
## the text changes it can say 1.0 before the Label has measured the new text, which made
## every line stay invisible on Creech's PC.)
func _done_typing() -> bool:
	return %Text.visible_characters == -1 or %Text.visible_characters >= %Text.text.length()


func _show_choices() -> void:
	for old in %ChoiceList.get_children():
		%ChoiceList.remove_child(old)
		old.queue_free()
	for i in _choices.size():
		var button := Button.new()
		button.text = str(_choices[i])
		button.pressed.connect(_pick.bind(i))
		%ChoiceList.add_child(button)
	%Choices.show()
	%ChoiceList.get_child(0).grab_focus()


func _pick(index: int) -> void:
	%Choices.hide()
	%TextBox.hide()
	_choices = []
	chosen.emit(index)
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
