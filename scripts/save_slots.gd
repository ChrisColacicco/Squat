extends Control

func _ready() -> void:
	%Slot1Button.pressed.connect(_on_slot_pressed.bind(1))
	%Slot2Button.pressed.connect(_on_slot_pressed.bind(2))
	%Slot3Button.pressed.connect(_on_slot_pressed.bind(3))
	%BackButton.pressed.connect(_on_back_pressed)
	%Slot1Button.grab_focus()

func _on_slot_pressed(slot: int) -> void:
	print("Slot ", slot, " pressed")  # placeholder, real behavior comes next

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
