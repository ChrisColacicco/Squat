class_name SaveSlotsMenu
extends Control
## The save slot screen. Opened from the main menu in one of two modes:
##   NEW_GAME: pick a slot to start a new game in.
##   CONTINUE: pick a saved game to load.
## In both modes you can Copy or Delete a save.
## Copying: press Copy under a save, then pick the slot to copy it into.

enum Mode { NEW_GAME, CONTINUE }

## The main menu sets this right before opening the screen.
static var mode := Mode.NEW_GAME

## The slot being copied while picking where to copy it, or 0 when not copying.
var copy_source := 0

@onready var slots: Array[SaveSlot] = [%Slot1, %Slot2, %Slot3]


func _ready() -> void:
	for slot_card in slots:
		slot_card.selected.connect(_on_slot_selected)
		slot_card.copy_pressed.connect(_on_copy_pressed)
		slot_card.delete_pressed.connect(_on_delete_pressed)
	%BackButton.pressed.connect(_on_back_pressed)
	refresh()
	_focus_first_usable_slot()


## Re-reads every slot from disk and updates the cards, title and buttons.
func refresh() -> void:
	if copy_source != 0:
		%Title.text = "Copy Slot %d to..." % copy_source
		%BackButton.text = "Cancel"
	else:
		%Title.text = "New Game" if mode == Mode.NEW_GAME else "Continue"
		%BackButton.text = "Back"

	for slot_card in slots:
		var data := SaveManager.load_slot(slot_card.slot)
		slot_card.show_save(data)
		var button := slot_card.get_slot_button()
		if copy_source != 0:
			# Picking a copy target: any slot except the one being copied.
			button.disabled = slot_card.slot == copy_source
		else:
			# In Continue mode you can't pick an empty slot.
			button.disabled = mode == Mode.CONTINUE and data.is_empty()
		# Copy and Delete only work on a filled slot, and not while copying.
		slot_card.set_actions_enabled(copy_source == 0 and not data.is_empty())


func _on_slot_selected(slot: int) -> void:
	if copy_source != 0:
		_copy_to(slot)
	elif mode == Mode.NEW_GAME:
		if SaveManager.slot_exists(slot):
			_confirm_new_game_over(slot)
		else:
			_open_creator(slot)
	else:
		SaveManager.current_slot = slot
		GameClock.load_from_save(SaveManager.load_slot(slot))
		Inventory.load_from_save(SaveManager.load_slot(slot))
		# For now every save starts in Ian's house (there's only one room).
		get_tree().change_scene_to_file("res://scenes/ian_house.tscn")


# --- New Game ---

## New Game on a filled slot: check before replacing that save.
## (The old save is only replaced when Start is pressed in the creator,
## so backing out of the creator keeps it.)
func _confirm_new_game_over(slot: int) -> void:
	var who: String = SaveManager.load_slot(slot).get("player_name", "This save")
	%ConfirmPopup.ask(
		"Overwrite Slot %d?\n\n%s gets kicked out when your new character moves in." % [slot, who],
		_open_creator.bind(slot), "Overwrite", "Cancel")
	await %ConfirmPopup.closed
	# If they said Cancel we're still here, so put the highlight back on that slot.
	if is_inside_tree():
		slots[slot - 1].get_slot_button().grab_focus()


func _open_creator(slot: int) -> void:
	CharacterCreator.target_slot = slot
	get_tree().change_scene_to_file("res://scenes/character_creator.tscn")


# --- Copy ---

func _on_copy_pressed(slot: int) -> void:
	copy_source = slot
	refresh()
	_focus_first_usable_slot()


func _copy_to(target: int) -> void:
	if not SaveManager.slot_exists(target):
		_finish_copy(target)
		return
	# The target already has a save: check first.
	var source_name: String = SaveManager.load_slot(copy_source).get("player_name", "this save")
	var target_name: String = SaveManager.load_slot(target).get("player_name", "This save")
	%ConfirmPopup.ask(
		"Overwrite Slot %d?\n\n%s gets replaced by a copy of %s." % [target, target_name, source_name],
		_finish_copy.bind(target), "Overwrite", "Cancel")
	await %ConfirmPopup.closed
	# If they said Cancel we're still picking, so go back to the slot they were on.
	if copy_source != 0:
		slots[target - 1].get_slot_button().grab_focus()


func _finish_copy(target: int) -> void:
	SaveManager.copy_slot(copy_source, target)
	_cancel_copy()
	slots[target - 1].get_slot_button().grab_focus()


func _cancel_copy() -> void:
	var source := copy_source
	copy_source = 0
	refresh()
	# Put the highlight back on the Copy button that started it.
	if source != 0 and not slots[source - 1].get_copy_button().disabled:
		slots[source - 1].get_copy_button().grab_focus()


# --- Delete ---

func _on_delete_pressed(slot: int) -> void:
	var data := SaveManager.load_slot(slot)
	var who: String = data.get("player_name", "This save")
	%ConfirmPopup.ask(
		"Delete Slot %d?\n\n%s gets evicted for good." % [slot, who],
		_delete_slot.bind(slot), "Delete", "Cancel")
	# When the popup closes, put the highlight back where it was.
	await %ConfirmPopup.closed
	_restore_focus(slot)


func _delete_slot(slot: int) -> void:
	SaveManager.delete_slot(slot)
	refresh()


func _restore_focus(slot: int) -> void:
	var delete_button := slots[slot - 1].get_delete_button()
	if not delete_button.disabled:
		delete_button.grab_focus()
	else:
		_focus_first_usable_slot()


# --- Navigation ---

func _focus_first_usable_slot() -> void:
	for slot_card in slots:
		if not slot_card.get_slot_button().disabled:
			slot_card.get_slot_button().grab_focus()
			return
	%BackButton.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	# Esc while picking a copy target cancels the copy.
	# (When the popup is open, it handles Esc itself first.)
	if copy_source != 0 and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel_copy()


func _on_back_pressed() -> void:
	if copy_source != 0:
		_cancel_copy()
	else:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
