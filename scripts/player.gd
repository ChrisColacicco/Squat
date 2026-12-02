extends CharacterBody2D

const SPEED := 200.0

# Which way the player is looking, snapped to 4 directions.
# The item-use detection will use this next step.
var facing := Vector2.DOWN

func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * SPEED
	if dir != Vector2.ZERO:
		if absf(dir.x) > absf(dir.y):
			facing = Vector2(signf(dir.x), 0)
		else:
			facing = Vector2(0, signf(dir.y))
	move_and_slide()
