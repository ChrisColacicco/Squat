extends Node
## GameClock (autoload): what day it is and what time of day.
## A day has 3 parts: Morning, Afternoon, Night.
## Actions cost time: spend_time(1) moves Morning -> Afternoon or Afternoon -> Night.
## Night is the last part of the day; only sleeping (next_day()) moves past it.
## Every time the clock moves, the day and time are saved into the current save slot.

enum TimeOfDay { MORNING, AFTERNOON, NIGHT }
const TIME_NAMES := ["Morning", "Afternoon", "Night"]

## Sent whenever the day or the time of day changes (the clock on screen listens for this).
signal time_changed

## Day 1 = the first day in Suffering (see SaveManager.START_DATE).
var day := 1
var time_of_day := TimeOfDay.MORNING


## Sets the clock from a save's data (call it when a save is started or continued).
func load_from_save(data: Dictionary) -> void:
	day = int(data.get("day", 1))
	time_of_day = int(data.get("time_of_day", TimeOfDay.MORNING)) as TimeOfDay
	time_changed.emit()


## True if there's enough of the day left for an action that costs `cost` parts.
func can_spend(cost: int) -> bool:
	return time_of_day + cost <= TimeOfDay.NIGHT


## Moves the clock forward by `cost` parts of the day.
## Returns false (and changes nothing) if it's too late in the day for that.
func spend_time(cost: int = 1) -> bool:
	if not can_spend(cost):
		return false
	time_of_day = (time_of_day + cost) as TimeOfDay
	_save()
	time_changed.emit()
	return true


## Sleeping: the next day starts in the morning.
func next_day() -> void:
	day += 1
	time_of_day = TimeOfDay.MORNING
	_save()
	time_changed.emit()


func time_name() -> String:
	return TIME_NAMES[time_of_day]


## e.g. "Thu 4/1"
func date_text() -> String:
	return SaveManager.format_date(day)


## Writes the day and time into the save slot being played (keeps everything else in it).
func _save() -> void:
	var slot := SaveManager.current_slot
	if slot == 0:
		return  # no save being played (e.g. running ian_house.tscn on its own with F6)
	var data := SaveManager.load_slot(slot)
	data["day"] = day
	data["time_of_day"] = time_of_day
	SaveManager.save_slot(slot, data)
