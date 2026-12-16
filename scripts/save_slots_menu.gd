class_name SaveSlotsMenu
extends Control
## The save slot screen. Opened from the main menu in one of two modes:
##   NEW_GAME: pick a slot to start a new game in.
##   CONTINUE: pick a saved game to load.

enum Mode { NEW_GAME, CONTINUE }

## The main menu sets this right before opening the screen.
static var mode := Mode.NEW_GAME

@onready var slots: Array[SaveSlot] = [%Slot1, %Slot2, %Slot3]


func _ready() -> void:
	%Title.text = "New Game" if mode == Mode.NEW_GAME else "Continue"
	for slot_card in slots:
		slot_card.selected.connect(_on_slot_selected)
		slot_card.delete_pressed.connect(_on_delete_pressed)
	%BackButton.pressed.connect(_on_back_pressed)
	refresh()
	_focus_first_usable_slot()


## Re-reads every slot from disk and updates the cards.
func refresh() -> void:
	for slot_card in slots:
		var data := SaveManager.load_slot(slot_card.slot)
		slot_card.show_save(data)
		# In Continue mode you can't pick an empty slot.
		slot_card.get_slot_button().disabled = mode == Mode.CONTINUE and data.is_empty()


func _on_slot_selected(slot: int) -> void:
	if mode == Mode.NEW_GAME:
		if SaveManager.slot_exists(slot):
			print("Slot %d already has a save. (Overwrite warning comes in a later step.)" % slot)
			return
		# TEMPORARY until there's a character creator: make a test save.
		SaveManager.create_test_save(slot)
		refresh()
	else:
		SaveManager.current_slot = slot
		print("Continue: would load slot %d (the game itself isn't built yet)" % slot)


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


func _focus_first_usable_slot() -> void:
	for slot_card in slots:
		if not slot_card.get_slot_button().disabled:
			slot_card.get_slot_button().grab_focus()
			return
	%BackButton.grab_focus()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
