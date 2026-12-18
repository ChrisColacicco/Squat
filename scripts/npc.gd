class_name Npc
extends StaticBody2D
## A person in the game world you can talk to with the interact key.
## Looks like a player character: the same stacked parts (skin, hair, shirt, pants),
## picked in the Inspector. Origin at the feet, like the Player.
##
## Set in the Inspector:
##   Display Name - shown in red above what they say (leave empty for no name)
##   Portrait     - file name in assets/portraits/ without .png (leave empty for none)
##   Lines        - what they say, one text box per line
##   Appearance   - skin (0-5), hair, shirt, pants (ids from CharacterParts)
##
## A room script can replace Lines while you play (the first day does this).

@export var display_name := ""
@export var portrait := ""
@export var lines: Array[String] = []
@export var appearance := {}


func _ready() -> void:
	var look := CharacterParts.complete(appearance)
	%Skin.self_modulate = CharacterParts.skin_color(int(look.skin))
	%Hair.texture = CharacterParts.texture("hair", look.hair)
	%Shirt.texture = CharacterParts.texture("shirts", look.shirt)
	%Pants.texture = CharacterParts.texture("pants", look.pants)


func interact(_player: Player) -> void:
	say(lines)


## Says some lines with this NPC's name and portrait.
func say(what: Array) -> void:
	var with_name: Array = []
	for text in what:
		with_name.append({"speaker": portrait, "name": display_name, "text": text})
	Dialogue.say(with_name)
