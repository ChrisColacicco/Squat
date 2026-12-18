extends Node
## Inventory (autoload): the items the player is carrying.
## An item is just an id String, e.g. "questionable_meal". Carrying two of something =
## the id is in the list twice.
## Like GameClock, every change is saved into the current save slot right away
## (key "items" in the save).
##
## To add a new kind of item: add its id and the name players see to ITEM_NAMES.

## Sent whenever an item is added or removed.
signal changed

## id -> the name shown in the game.
const ITEM_NAMES := {
	"questionable_ingredients": "Questionable ingredients",
	"questionable_meal": "Questionable meal",
}

var items: Array[String] = []


## Sets the inventory from a save's data (call it when a save is started or continued).
func load_from_save(data: Dictionary) -> void:
	items.assign(data.get("items", []))
	changed.emit()


func add(id: String) -> void:
	items.append(id)
	_save()
	changed.emit()


## Takes one of the item away. Returns false if the player doesn't have one.
func remove(id: String) -> bool:
	if not has(id):
		return false
	items.erase(id)  # erases only the first one
	_save()
	changed.emit()
	return true


func has(id: String) -> bool:
	return id in items


func count(id: String) -> int:
	return items.count(id)


## "questionable_meal" -> "Questionable meal"
func item_name(id: String) -> String:
	return ITEM_NAMES.get(id, id.capitalize())


## Writes the items into the save slot being played (keeps everything else in it).
func _save() -> void:
	var slot := SaveManager.current_slot
	if slot == 0:
		return  # no save being played (e.g. running a room on its own with F6)
	var data := SaveManager.load_slot(slot)
	data["items"] = items
	SaveManager.save_slot(slot, data)
