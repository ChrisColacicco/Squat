extends Control

func _ready() -> void:
	%Slot1Button.pressed.connect(_on_slot_pressed.bind(1))
	%Slot2Button.pressed.connect(_on_slot_pressed.bind(2))
	%Slot3Button.pressed.connect(_on_slot_pressed.bind(3))
	%BackButton.pressed.connect(_on_back_pressed)
	_refresh_slots()

func _refresh_slots() -> void:
	var buttons := [%Slot1Button, %Slot2Button, %Slot3Button]
	var focused := false
	for i in range(3):
		var slot := i + 1
		var button: Button = buttons[i]
		var data := SaveManager.read_slot(slot)
		var filled := not data.is_empty()

		if filled:
			button.text = "Slot %d\n%s\n%s" % [slot, data.get("name", "???"), data.get("date", "")]
		else:
			button.text = "Slot %d\nEmpty" % slot

		# Continue: only filled slots work. New Game: only empty slots work.
		button.disabled = (not filled) if SaveManager.continue_mode else filled

		if not button.disabled and not focused:
			button.grab_focus()
			focused = true
	if not focused:
		%BackButton.grab_focus()

func _on_slot_pressed(slot: int) -> void:
	SaveManager.current_slot = slot
	if SaveManager.continue_mode:
		SaveManager.current_data = SaveManager.read_slot(slot)
		get_tree().change_scene_to_file("res://scenes/level_1.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/character_creator.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
