extends Node

const SLOT_COUNT := 3

var current_slot := 0
var current_data := {}
var continue_mode := false

func _path(slot: int) -> String:
	return "user://save_slot_%d.json" % slot

func slot_exists(slot: int) -> bool:
	return FileAccess.file_exists(_path(slot))

func has_any_save() -> bool:
	for i in range(1, SLOT_COUNT + 1):
		if slot_exists(i):
			return true
	return false

func read_slot(slot: int) -> Dictionary:
	if not slot_exists(slot):
		return {}
	var file := FileAccess.open(_path(slot), FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed

func write_slot(slot: int, data: Dictionary) -> void:
	var file := FileAccess.open(_path(slot), FileAccess.WRITE)
	if file == null:
		push_error("Could not write save slot %d" % slot)
		return
	file.store_string(JSON.stringify(data))

func delete_slot(slot: int) -> void:
	if slot_exists(slot):
		DirAccess.remove_absolute(_path(slot))
