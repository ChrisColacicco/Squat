class_name Player
extends CharacterBody2D
## The player in the game world. Walks with WASD or the arrow keys.
## Looks like the character from the character creator (read from the current save).
## The node's position is at the character's feet, so they line up with the floor tiles.

const SPEED := 80.0  # pixels per second (5 tiles a second)

## How far in front of the player's feet the interact key reaches (pixels).
const INTERACT_REACH := 12.0

## Which way the player is looking, snapped to 4 directions.
## The interact key uses it to know what the player is facing.
var facing := Vector2.DOWN


func _ready() -> void:
	add_to_group("player")  # so the game menu can find the player (to give items)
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
	# Stand still while a text box is open.
	if Dialogue.is_open():
		velocity = Vector2.ZERO
		return
	# get_vector gives a direction of length 1 (or 0), so diagonals aren't faster.
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * SPEED
	if dir != Vector2.ZERO:
		if absf(dir.x) > absf(dir.y):
			facing = Vector2(signf(dir.x), 0)
		else:
			facing = Vector2(0, signf(dir.y))
		# Point the InteractRay the way we're facing.
		%InteractRay.target_position = facing * INTERACT_REACH
	move_and_slide()


## Whatever is right in front of the player (furniture, an NPC), or null.
func facing_thing() -> Object:
	%InteractRay.force_raycast_update()
	return %InteractRay.get_collider()


func _unhandled_input(event: InputEvent) -> void:
	# Interact = E, Space, or the bottom controller button (Project Settings > Input Map).
	if Dialogue.is_open():
		return  # the text box uses the interact key to go to the next line
	if event.is_action_pressed("interact"):
		var thing := facing_thing()
		# Anything with an interact() function can be used (furniture now, NPCs later).
		if thing != null and thing.has_method("interact"):
			# Mark the key press as used, so it doesn't also skip the first line of text.
			get_viewport().set_input_as_handled()
			thing.interact(self)
