extends Node
## SaveManager (autoload): reads and writes the 3 save slots.
## Each slot is a JSON file: user://save_slot_1.json, _2, _3
## (on Windows: %APPDATA%\Godot\app_userdata\SQUAT\)

const SLOT_COUNT := 3
const SAVE_VERSION := 1

# The in-game calendar starts on this date (the day you move into the squat).
# "day" in a save counts from here: day 1 = this date.
const START_DATE := { "year": 2027, "month": 4, "day": 1 }
const WEEKDAYS := ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

# The slot being played right now (1 to 3), or 0 if none.
var current_slot := 0


func slot_path(slot: int) -> String:
	return "user://save_slot_%d.json" % slot


func slot_exists(slot: int) -> bool:
	return FileAccess.file_exists(slot_path(slot))


func has_any_save() -> bool:
	for slot in range(1, SLOT_COUNT + 1):
		if slot_exists(slot):
			return true
	return false


## Returns the save data for a slot, or an empty Dictionary if there's no save.
func load_slot(slot: int) -> Dictionary:
	if not slot_exists(slot):
		return {}
	var text := FileAccess.get_file_as_string(slot_path(slot))
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Save slot %d is damaged and couldn't be read." % slot)
		return {}
	return data


func save_slot(slot: int, data: Dictionary) -> void:
	data["version"] = SAVE_VERSION
	var file := FileAccess.open(slot_path(slot), FileAccess.WRITE)
	if file == null:
		push_error("Couldn't save slot %d (error %d)" % [slot, FileAccess.get_open_error()])
		return
	file.store_string(JSON.stringify(data, "\t"))
	print("Saved slot ", slot, " to ", ProjectSettings.globalize_path(slot_path(slot)))


func delete_slot(slot: int) -> void:
	if not slot_exists(slot):
		return
	var error := DirAccess.remove_absolute(ProjectSettings.globalize_path(slot_path(slot)))
	if error != OK:
		push_error("Couldn't delete slot %d (error %d)" % [slot, error])
		return
	if current_slot == slot:
		current_slot = 0
	print("Deleted slot ", slot)


## TEMPORARY: makes a pretend save so the slot screen has something to show,
## until there's a character creator.
func create_test_save(slot: int) -> void:
	save_slot(slot, {
		"player_name": "Test Punk %d" % slot,
		"day": 1 + (slot - 1) * 10,
		"sprite": "placeholder_player",
	})


## Turns a day number into a Persona-style date, e.g. day 12 -> "Mon 4/12".
func format_date(day: int) -> String:
	var start := Time.get_unix_time_from_datetime_dict(START_DATE)
	var date := Time.get_datetime_dict_from_unix_time(start + (day - 1) * 86400)
	return "%s %d/%d" % [WEEKDAYS[date.weekday], date.month, date.day]


## Character sprites live in assets/characters/<name>.png
func get_sprite(sprite_name: String) -> Texture2D:
	var path := "res://assets/characters/%s.png" % sprite_name
	if ResourceLoader.exists(path):
		return load(path)
	return null
