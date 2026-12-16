class_name CharacterParts
extends RefCounted
## The list of everything the player can pick for their character.
## Art for each part is a 16x32 PNG in assets/characters/<folder>/<id>.png,
## all drawn on the same grid so they stack.
## To add a new option: draw the PNG, then add its id to the list below.

const SKIN_TONES: Array[Color] = [
	Color("f3d9c4"),
	Color("e6b898"),
	Color("c98e66"),
	Color("a06a45"),
	Color("714a30"),
	Color("4a2f20"),
]
const HAIR := ["mohawk", "liberty_spikes", "bob"]
const SHIRTS := ["leather_jacket", "band_tee", "hoodie"]
const PANTS := ["jeans", "tartan", "shorts"]

## Used for anything missing from a save.
const DEFAULT := {
	"skin": 1,
	"hair": "mohawk",
	"shirt": "leather_jacket",
	"pants": "jeans",
}


static func texture(folder: String, id: String) -> Texture2D:
	var path := "res://assets/characters/%s/%s.png" % [folder, id]
	if ResourceLoader.exists(path):
		return load(path)
	push_warning("Missing character part: " + path)
	return null


static func skin_color(index: int) -> Color:
	return SKIN_TONES[clampi(index, 0, SKIN_TONES.size() - 1)]


## Fills in anything missing with the defaults.
static func complete(appearance: Dictionary) -> Dictionary:
	var result := DEFAULT.duplicate()
	result.merge(appearance, true)
	return result


static func random_appearance() -> Dictionary:
	return {
		"skin": randi() % SKIN_TONES.size(),
		"hair": HAIR.pick_random(),
		"shirt": SHIRTS.pick_random(),
		"pants": PANTS.pick_random(),
	}


## "liberty_spikes" -> "Liberty Spikes"
static func display_name(id: String) -> String:
	return id.capitalize()
