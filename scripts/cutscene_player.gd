class_name CutscenePlayer
extends Control
## Plays a cutscene: a series of full-screen pictures ("shots"), each with
## lines of text that type out in a box at the bottom. Lines where someone
## talks show their 64x64 portrait on the left of the box.
##   Enter / Space / click: finish the line, or go to the next one.
##   Esc: asks if you want to skip the rest.
##
## To play one:
##     CutscenePlayer.play(get_tree(), IntroCutscene.SHOTS, "res://scenes/next_scene.tscn")

const LETTERS_PER_SECOND := 40.0
const FADE_TIME := 0.4

## Set by play() right before this scene opens.
static var shots: Array = []
static var next_scene := "res://scenes/main_menu.tscn"

var _shot := 0
var _line := 0
var _busy := false  # true while fading between pictures
var _player_name := ""
var _typed := 0.0  # how many letters of the current line are showing


static func play(tree: SceneTree, cutscene_shots: Array, scene_after: String) -> void:
	shots = cutscene_shots
	next_scene = scene_after
	tree.change_scene_to_file("res://scenes/cutscene_player.tscn")


func _ready() -> void:
	_player_name = SaveManager.load_slot(SaveManager.current_slot).get("player_name", "you")
	%ConfirmPopup.closed.connect(func(): get_viewport().gui_release_focus())
	if shots.is_empty():
		_finish()
		return
	%Fade.modulate.a = 1.0
	_show_shot()


func _process(delta: float) -> void:
	# Type the line out a few letters at a time.
	if %Text.visible_ratio < 1.0:
		_typed += LETTERS_PER_SECOND * delta
		%Text.visible_characters = int(_typed)
	%NextArrow.visible = %Text.visible_ratio >= 1.0 and not _busy
	if %NextArrow.visible:
		# Blink the arrow.
		%NextArrow.modulate.a = 1.0 if int(Time.get_ticks_msec() / 400) % 2 == 0 else 0.0


func _unhandled_input(event: InputEvent) -> void:
	if %ConfirmPopup.visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		%ConfirmPopup.ask("Skip the intro?", _finish, "Skip", "Keep watching")
	elif event.is_action_pressed("ui_accept") or _is_click(event):
		get_viewport().set_input_as_handled()
		_advance()


func _is_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.pressed \
		and event.button_index == MOUSE_BUTTON_LEFT


func _advance() -> void:
	# Still typing: show the whole line at once (works even mid-fade).
	if %Text.visible_ratio < 1.0:
		_typed = %Text.get_total_character_count()
		%Text.visible_ratio = 1.0
		return
	if _busy:
		return
	_line += 1
	if _line < shots[_shot].lines.size():
		_show_line()
		return
	# That was the last line of this picture.
	_line = 0
	_shot += 1
	if _shot < shots.size():
		_busy = true
		await _fade_to(1.0)
		_show_shot()
	else:
		_finish()


func _show_shot() -> void:
	%Picture.texture = load(shots[_shot].image)
	_show_line()
	_busy = true
	await _fade_to(0.0)
	_busy = false


## A line is either plain text (narration, no portrait), or
## {"speaker": "lawyer", "text": "..."} for someone talking, which shows
## assets/portraits/lawyer.png next to the text.
func _show_line() -> void:
	var line = shots[_shot].lines[_line]
	var text := ""
	var speaker := ""
	if line is Dictionary:
		text = line.get("text", "")
		speaker = line.get("speaker", "")
	else:
		text = str(line)
	%Text.text = text.format({"name": _player_name})
	%Text.visible_characters = 0
	_typed = 0.0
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


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(%Fade, "modulate:a", alpha, FADE_TIME)
	await tween.finished


func _finish() -> void:
	set_process_unhandled_input(false)
	_busy = true
	await _fade_to(1.0)
	get_tree().change_scene_to_file(next_scene)
