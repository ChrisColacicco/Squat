class_name ItemData
## Every kind of item in the game: what it's called and what it says about itself.
## This is a data file (like first_day_text.gd): edit the words here.
##
## Each entry: "id": {"name": ..., "description": ..., "key": true/false, ...}
##   id          = what the code uses (never shown). Don't change an id once it's in use,
##                 saves remember items by id.
##   name        = shown in the Items page and in text.
##   description = one line shown under the list when the item is picked ("" = nothing yet).
##   key         = true for key items (things you SHOW people, in the key items pop-up),
##                 false for regular items (things you use or GIVE, in the Items page).
##   cookable    = true: the stove offers it ("Cook what?"). Leave it out = false.
##   cooks_into  = the id of what it becomes when cooked (needed if cookable is true).
##   storable    = true: it can be put in the fridge. Leave it out = false.
##
## To add an item: copy an entry, give it a new id, then Inventory.add("new_id") gives it.

# --- Giving (Menu > Items, pick an item) ---
## Asked before giving. {item} = the item's name, {person} = who you're facing.
const GIVE_ASK := "Give {item} to {person}?"
## Shown under the item list when you're not facing anyone. (placeholder, rewrite it)
const NOBODY_TO_GIVE := "There's nobody here to give it to."
## What someone says when they don't want what you give them (if nothing special
## happens with that person). (placeholder, rewrite it)
const NOT_WANTED := ["I don't want that."]

# --- Showing (key items pop-up: Q, or X / Square, pick an item) ---
## Asked before showing. {item} = the item's name, {person} = who you're facing.
const SHOW_ASK := "Show {item} to {person}?"
## Shown under the key items when you're not facing anyone. (placeholder, rewrite it)
const NOBODY_TO_SHOW := "There's nobody here to show it to."
## What someone says when what you show them means nothing to them. (placeholder, rewrite it)
const NOT_INTERESTED := ["Never seen it before."]
## Shown in the key items pop-up when you have none. (placeholder, rewrite it)
const NO_KEY_ITEMS := "You don't have any key items."

const ITEMS := {
	"questionable_ingredients": {
		"name": "Questionable ingredients",
		"description": "Some mystery ingredients. They've seen better days.",
		"key": true,
		"cookable": true,
		"cooks_into": "questionable_meal",
		"storable": true,
	},
	"questionable_meal": {
		"name": "Questionable meal",
		"description": "A meal made using questionable ingredients. It smells funny...",
		"key": true,
		"storable": true,
	},
}
