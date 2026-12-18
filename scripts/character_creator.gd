class_name CharacterCreator
extends Control
## Character creator: pick a name, skin tone, hair, shirt and pants.
## Opened from the save slot screen when you pick an empty slot in New Game.
## Start saves the new character into that slot.

## The save slot screen sets this right before opening the creator.
static var target_slot := 1

## The character being made. Same keys as CharacterParts.DEFAULT.
var appearance := CharacterParts.DEFAULT.duplicate()


func _ready() -> void:
	%Title.text = "Your name, please. (Slot %d)" % target_slot

	# Each row has a < and > button that flips through that part's options.
	for part: String in ["skin", "hair", "shirt", "pants"]:
		var row_name := part.capitalize()
		get_node("%" + row_name + "Left").pressed.connect(_change.bind(part, -1))
		get_node("%" + row_name + "Right").pressed.connect(_change.bind(part, 1))

	%NameEdit.text_changed.connect(_on_name_changed)
	# Pressing Enter in the name box jumps down to the options.
	%NameEdit.text_submitted.connect(func(_text): %SkinRight.grab_focus())
	%BackButton.pressed.connect(_on_back_pressed)
	%RandomButton.pressed.connect(_on_random_pressed)
	%StartButton.pressed.connect(_on_start_pressed)

	_on_name_changed(%NameEdit.text)
	_refresh()
	%NameEdit.grab_focus()


## Move one option left (-1) or right (+1). Wraps around at the ends.
func _change(part: String, step: int) -> void:
	if part == "skin":
		appearance.skin = wrapi(int(appearance.skin) + step, 0, CharacterParts.SKIN_TONES.size())
	else:
		var options := _options_for(part)
		var index := options.find(appearance[part])
		appearance[part] = options[wrapi(index + step, 0, options.size())]
	_refresh()


func _options_for(part: String) -> Array:
	match part:
		"hair":
			return CharacterParts.HAIR
		"shirt":
			return CharacterParts.SHIRTS
		_:
			return CharacterParts.PANTS


## Update the preview and the text in each row.
func _refresh() -> void:
	%Preview.set_appearance(appearance)
	%SkinValue.text = "Tone %d" % (int(appearance.skin) + 1)
	%HairValue.text = CharacterParts.display_name(appearance.hair)
	%ShirtValue.text = CharacterParts.display_name(appearance.shirt)
	%PantsValue.text = CharacterParts.display_name(appearance.pants)


func _on_name_changed(new_text: String) -> void:
	# You need a name before you can start.
	%StartButton.disabled = new_text.strip_edges().is_empty()


func _on_random_pressed() -> void:
	appearance = CharacterParts.random_appearance()
	_refresh()


func _on_start_pressed() -> void:
	SaveManager.save_slot(target_slot, {
		"player_name": %NameEdit.text.strip_edges(),
		"day": 1,
		"appearance": appearance,
	})
	SaveManager.current_slot = target_slot
	GameClock.load_from_save(SaveManager.load_slot(target_slot))
	Inventory.load_from_save(SaveManager.load_slot(target_slot))
	print("New game started in slot %d" % target_slot)
	# Play the intro, then arrive at Uncle Ian's house.
	CutscenePlayer.play(get_tree(), IntroCutscene.SHOTS, "res://scenes/ian_house.tscn")


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/save_slots_menu.tscn")
