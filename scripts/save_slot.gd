class_name SaveSlot
extends VBoxContainer
## One save slot card: shows the character, name and date,
## with Copy and Delete buttons underneath.
## Used 3 times in save_slots_menu.tscn.

signal selected(slot: int)
signal copy_pressed(slot: int)
signal delete_pressed(slot: int)

## Which slot this card shows (1 to 3). Set in the Inspector.
@export var slot := 1

const EMPTY_COLOR := Color("6e6476")  # grey from the palette


func _ready() -> void:
	%SlotButton.pressed.connect(func(): selected.emit(slot))
	%CopyButton.pressed.connect(func(): copy_pressed.emit(slot))
	%DeleteButton.pressed.connect(func(): delete_pressed.emit(slot))
	%SlotLabel.text = "Slot %d" % slot


## Fill the card from save data. An empty Dictionary means the slot is empty.
func show_save(data: Dictionary) -> void:
	if data.is_empty():
		%Portrait.modulate.a = 0.0  # hide the character but keep its space
		%NameLabel.text = "Empty"
		%NameLabel.add_theme_color_override("font_color", EMPTY_COLOR)
		%DateLabel.text = ""
	else:
		%Portrait.modulate.a = 1.0
		%Portrait.set_appearance(data.get("appearance", {}))
		%NameLabel.text = str(data.get("player_name", "???"))
		%NameLabel.remove_theme_color_override("font_color")
		%DateLabel.text = SaveManager.format_date(int(data.get("day", 1)))


## Turns the Copy and Delete buttons on or off together.
func set_actions_enabled(enabled: bool) -> void:
	%CopyButton.disabled = not enabled
	%DeleteButton.disabled = not enabled


func get_slot_button() -> Button:
	return %SlotButton


func get_copy_button() -> Button:
	return %CopyButton


func get_delete_button() -> Button:
	return %DeleteButton
