extends Control

func _ready() -> void:
	%NameEdit.text_changed.connect(_on_name_changed)
	%NameEdit.text_submitted.connect(_on_name_submitted)
	%BackButton.pressed.connect(_on_back_pressed)
	%CreateButton.pressed.connect(_on_create_pressed)
	%CreateButton.disabled = true
	%NameEdit.grab_focus()

func _on_name_changed(new_text: String) -> void:
	%CreateButton.disabled = new_text.strip_edges().is_empty()

func _on_name_submitted(_text: String) -> void:
	if not %CreateButton.disabled:
		_on_create_pressed()

func _on_create_pressed() -> void:
	var data := {
		"name": %NameEdit.text.strip_edges(),
		"date": Time.get_date_string_from_system()
	}
	SaveManager.write_slot(SaveManager.current_slot, data)
	SaveManager.current_data = data
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/save_slots.tscn")
