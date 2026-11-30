extends Control

var pending_delete := 0

func _ready() -> void:
	%Slot1Button.pressed.connect(_on_slot_pressed.bind(1))
	%Slot2Button.pressed.connect(_on_slot_pressed.bind(2))
	%Slot3Button.pressed.connect(_on_slot_pressed.bind(3))
	%Delete1Button.pressed.connect(_on_delete_pressed.bind(1))
	%Delete2Button.pressed.connect(_on_delete_pressed.bind(2))
	%Delete3Button.pressed.connect(_on_delete_pressed.bind(3))
	%ConfirmDialog.confirmed.connect(_on_delete_confirmed)
	%BackButton.pressed.connect(_on_back_pressed)
	_refresh_slots()

func _refresh_slots() -> void:
	var slot_buttons := [%Slot1Button, %Slot2Button, %Slot3Button]
	var delete_buttons := [%Delete1Button, %Delete2Button, %Delete3Button]
	var focused := false
	for i in range(3):
		var slot := i + 1
		var button: Button = slot_buttons[i]
		var data := SaveManager.read_slot(slot)
		var filled := not data.is_empty()

		if filled:
			button.text = "Slot %d\n%s\n%s" % [slot, data.get("name", "???"), data.get("date", "")]
		else:
			button.text = "Slot %d\nEmpty" % slot

		# Continue: only filled slots work. New Game: only empty slots work.
		button.disabled = (not filled) if SaveManager.continue_mode else filled

		# Delete works on any filled slot, in either mode
		delete_buttons[i].disabled = not filled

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

func _on_delete_pressed(slot: int) -> void:
	pending_delete = slot
	var data := SaveManager.read_slot(slot)
	%ConfirmDialog.dialog_text = "Delete %s in Slot %d?\nThis can't be undone." % [data.get("name", "this save"), slot]
	%ConfirmDialog.popup_centered()

func _on_delete_confirmed() -> void:
	if pending_delete > 0:
		SaveManager.delete_slot(pending_delete)
		pending_delete = 0
		_refresh_slots()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
