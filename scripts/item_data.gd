class_name ItemData
## Every kind of item in the game: what it's called and what it says about itself.
## This is a data file (like first_day_text.gd): edit the words here.
##
## Each entry: "id": {"name": ..., "description": ..., "key": true/false}
##   id          = what the code uses (never shown). Don't change an id once it's in use,
##                 saves remember items by id.
##   name        = shown in the Items page and in text.
##   description = one line shown under the list when the item is picked ("" = nothing yet).
##   key         = true for key items (things you SHOW people, kept in the key items pop-up),
##                 false for regular items (things you use or GIVE, in the Items page).
##
## To add an item: copy an entry, give it a new id, then Inventory.add("new_id") gives it.

const ITEMS := {
	"questionable_ingredients": {
		"name": "Questionable ingredients",
		"description": "",
		"key": false,
	},
	"questionable_meal": {
		"name": "Questionable meal",
		"description": "",
		"key": false,
	},
}
