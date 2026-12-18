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
## A room script can take over what they say by connecting to the `used` signal
## (first_day.gd does this on day 1). With nothing connected, they say their Lines.
## Giving works the same way with the `given` signal. With nothing connected, they
## don't take it and say ItemData.NOT_WANTED. Showing a key item: the `shown` signal,
## or ItemData.NOT_INTERESTED.

## Sent when the player talks to them, if a room script is listening.
signal used(player: Player)
## Sent when the player gives them an item (Menu > Items), if a room script is listening.
## The room script decides if they take it (it calls Inventory.remove(item) itself).
signal given(item: String, player: Player)
## Sent when the player shows them a key item (key items pop-up), if a room script is listening.
signal shown(item: String, player: Player)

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


func interact(player: Player) -> void:
	if used.get_connections().is_empty():
		say(lines)
	else:
		used.emit(player)


## The player picked an item to give on the Items page while facing this NPC.
## Asks "Give X to Name?" first.
func receive(item: String, player: Player) -> void:
	if not await _ask_about(ItemData.GIVE_ASK, item):
		return
	if given.get_connections().is_empty():
		say(ItemData.NOT_WANTED)
	else:
		given.emit(item, player)


## The player picked a key item to show in the key items pop-up while facing this NPC.
## Asks "Show X to Name?" first. Showing never takes the item away.
func show_item(item: String, player: Player) -> void:
	if not await _ask_about(ItemData.SHOW_ASK, item):
		return
	if shown.get_connections().is_empty():
		say(ItemData.NOT_INTERESTED)
	else:
		shown.emit(item, player)


## Asks a Yes/No question about an item ({item} and {person} filled in). true = Yes.
func _ask_about(question: String, item: String) -> bool:
	var person := display_name if display_name != "" else "them"
	var text := question.format({"item": Inventory.item_name(item), "person": person})
	var answer: int = await Dialogue.ask(text, ["Yes", "No"])
	return answer == 0


## Says some lines with this NPC's name and portrait.
func say(what: Array) -> void:
	var with_name: Array = []
	for text in what:
		with_name.append({"speaker": portrait, "name": display_name, "text": text})
	Dialogue.say(with_name)
