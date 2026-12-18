class_name Furniture
extends StaticBody2D
## A piece of furniture you can bump into and interact with (fridge, stove, couch...).
## The player calls interact() when you press the interact key (E / Space / bottom
## controller button) while facing it.
## Set the Lines in the Inspector of each furniture scene: one text box per line.

## What the player "reads" when they interact with it, one box per line.
@export var lines: Array[String] = []


func interact(_player: Player) -> void:
	Dialogue.say(lines)
