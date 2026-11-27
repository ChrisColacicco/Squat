extends Control

func _ready() -> void:
	%Slot1Button.pressed.connect(_on_slot_pressed.bind(1))
	%Slot2Button.pressed.connect(_on_slot_pressed.bind(2))
	%Slot3Button.pressed.connect(_on_slot_pressed.bind(3))
	%BackButton.pressed.connect(_on_back_pressed)
	_refresh_slots()
	%Slot1Button.grab_focus()

func _refresh_slots() -> void:
	_set_slot_text(%Slot1Button, 1)
	_set_slot_text(%Slot2Button, 2)
	_set_slot_text(%Slot3Button, 3)

func _set_slot_text(button: Button, slot: int) -> void:
	var data := SaveManager.read_slot(slot)
	if data.is_empty():
		button.text = "Slot %d\nEmpty" % slot
	else:
		button.text = "Slot %d\n%s\n%s" % [slot, data.get("name", "???"), data.get("date", "")]

func _on_slot_pressed(slot: int) -> void:
	SaveManager.current_slot = slot
	if SaveManager.slot_exists(slot):
		print("Slot ", slot, " has a save, loading comes later")
	else:
		# TEMPORARY: writes a fake save so you can see the slot display.
		# The character creator will replace this next.
		SaveManager.write_slot(slot, {
			"name": "Test",
			"date": Time.get_date_string_from_system()
		})
		_refresh_slots()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
