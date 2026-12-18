class_name Furniture
extends StaticBody2D
## A piece of furniture you can bump into and interact with (fridge, stove, couch...).
## The player calls interact() when you press the interact key (E / Space / bottom
## controller button) while facing it.
## Set the Lines in the Inspector of each furniture scene: one text box per line.
## A room script can take over what it does by connecting to the `used` signal
## (first_day.gd does this on day 1). With nothing connected, it shows its Lines.

## Sent when the player uses it, if a room script is listening.
signal used(player: Player)

## What the player "reads" when they interact with it, one box per line.
@export var lines: Array[String] = []


func interact(player: Player) -> void:
	if used.get_connections().is_empty():
		Dialogue.say(lines)
	else:
		used.emit(player)
