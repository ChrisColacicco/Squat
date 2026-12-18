class_name Furniture
extends StaticBody2D
## A piece of furniture you can bump into and interact with (fridge, stove, couch...).
## The player calls interact() when you press the interact key (E / Space / bottom
## controller button) while facing it.
## Set the Description in the Inspector of each furniture scene.

## What the player "reads" when they interact with it.
@export_multiline var description := ""


func interact(_player: Player) -> void:
	# For now this only prints to the Output panel. Next step: show it in a text box.
	print(description)
