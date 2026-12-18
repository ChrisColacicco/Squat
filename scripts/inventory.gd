extends Node
## Inventory (autoload): the items the player is carrying.
## An item is just an id String, e.g. "questionable_meal". Carrying two of something =
## the id is in the list twice.
## Like GameClock, every change is saved into the current save slot right away
## (key "items" in the save).
##
## To add a new kind of item: add it to ITEMS in item_data.gd (name, description, key or not).

## Sent whenever an item is added or removed.
signal changed

var items: Array[String] = []

## What's in the fridge in Ian's house (same kind of list as items). Saved as "fridge".
## Move things between your pockets and the fridge with store() and take_out().
var fridge: Array[String] = []


## Sets the inventory from a save's data (call it when a save is started or continued).
func load_from_save(data: Dictionary) -> void:
	items.assign(data.get("items", []))
	fridge.assign(data.get("fridge", []))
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
	return _info(id).get("name", id.capitalize())


## The one-line description from item_data.gd ("" if there isn't one yet).
func item_description(id: String) -> String:
	return _info(id).get("description", "")


## true for key items (shown to people), false for regular items (used or given).
func is_key_item(id: String) -> bool:
	return _info(id).get("key", false)


## true if the stove can cook it (see item_data.gd).
func is_cookable(id: String) -> bool:
	return _info(id).get("cookable", false)


## What the item turns into when cooked ("" if nothing).
func cooks_into(id: String) -> String:
	return _info(id).get("cooks_into", "")


## true if it can be put in the fridge.
func is_storable(id: String) -> bool:
	return _info(id).get("storable", false)


## Moves one of the item from your pockets into the fridge. false if you don't have one.
func store(id: String) -> bool:
	if not has(id):
		return false
	items.erase(id)
	fridge.append(id)
	_save()
	changed.emit()
	return true


## Moves one of the item from the fridge into your pockets. false if it isn't in there.
func take_out(id: String) -> bool:
	if id not in fridge:
		return false
	fridge.erase(id)
	items.append(id)
	_save()
	changed.emit()
	return true


## Takes one of the item out of the fridge and throws it away (e.g. the stove used it).
func remove_from_fridge(id: String) -> bool:
	if id not in fridge:
		return false
	fridge.erase(id)
	_save()
	changed.emit()
	return true


## The different items in the fridge (each id once).
func fridge_kinds() -> Array[String]:
	var result: Array[String] = []
	for id in fridge:
		if id not in result:
			result.append(id)
	return result


## The different items carried (each id once), in the order they were picked up.
## key_items: true = only key items, false = only regular items.
func kinds(key_items: bool) -> Array[String]:
	var result: Array[String] = []
	for id in items:
		if id not in result and is_key_item(id) == key_items:
			result.append(id)
	return result


func _info(id: String) -> Dictionary:
	return ItemData.ITEMS.get(id, {})


## Writes the items into the save slot being played (keeps everything else in it).
func _save() -> void:
	var slot := SaveManager.current_slot
	if slot == 0:
		return  # no save being played (e.g. running a room on its own with F6)
	var data := SaveManager.load_slot(slot)
	data["items"] = items
	data["fridge"] = fridge
	SaveManager.save_slot(slot, data)
