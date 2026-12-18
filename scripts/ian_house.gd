extends Node2D
## Uncle Ian's house at 13 Gutter Lane: the first room of the game world.
## The room is the Floor TileMapLayer (16x16 tiles from assets/tiles/house_tileset.tres).
## Paint it in the editor: select Floor, then use the TileMap tab at the bottom.
## Wall tiles have collision, so the player can't walk through them.
## The Camera2D sits in the middle of the room (it fits on one screen).

func _unhandled_input(event: InputEvent) -> void:
	# While a text box is open, it gets the keys instead.
	if Dialogue.is_open():
		return
	# TEMPORARY: Esc goes back to the main menu until there's a pause menu.
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	# TEMPORARY: test keys for the clock until there are real actions (cooking, bed).
	# T = an action that costs 1 part of the day. N = sleep until the next morning.
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_T:
			if not GameClock.spend_time(1):
				print("Too late in the day for that. Time to sleep (press N).")
		elif event.physical_keycode == KEY_N:
			GameClock.next_day()
