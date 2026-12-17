class_name Player
extends CharacterBody2D
## The player in the game world. Walks with WASD or the arrow keys.
## Looks like the character from the character creator (read from the current save).
## The node's position is at the character's feet, so they line up with the floor tiles.

const SPEED := 80.0  # pixels per second (5 tiles a second)

## Which way the player is looking, snapped to 4 directions.
## Not used yet; later it decides what the player talks to or picks up.
var facing := Vector2.DOWN


func _ready() -> void:
	var save := SaveManager.load_slot(SaveManager.current_slot)
	set_appearance(save.get("appearance", {}))


## Same layers as CharacterPreview: skin (tinted), face, pants, shirt, hair.
func set_appearance(appearance: Dictionary) -> void:
	var look := CharacterParts.complete(appearance)
	%Skin.self_modulate = CharacterParts.skin_color(int(look.skin))
	%Hair.texture = CharacterParts.texture("hair", look.hair)
	%Shirt.texture = CharacterParts.texture("shirts", look.shirt)
	%Pants.texture = CharacterParts.texture("pants", look.pants)


func _physics_process(_delta: float) -> void:
	# get_vector gives a direction of length 1 (or 0), so diagonals aren't faster.
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * SPEED
	if dir != Vector2.ZERO:
		if absf(dir.x) > absf(dir.y):
			facing = Vector2(signf(dir.x), 0)
		else:
			facing = Vector2(0, signf(dir.y))
	move_and_slide()
