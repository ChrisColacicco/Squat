extends CanvasLayer
## The in-game menu: Items, Settings, Save, Quit.
## Opens and closes with the "menu" action: Esc / Tab, or Y / Triangle / Start on a controller.
## While it's open the game is paused (get_tree().paused), so nothing moves.
## This node keeps running while paused (Process > Mode = Always).
## Add game_menu.tscn to every game room, as the LAST child (so it gets the keys first).
##
## Quit swaps the buttons for "Quit to...": Title screen / Desktop / Back.
## Items shows %ItemsPage: one button per regular item you carry ("Name x2"), and the
## description of the one that's selected (from item_data.gd). Key items aren't listed here.
## Pressing an item while facing an NPC closes the menu and gives it to them (Npc.receive).
##
## The "key_items" action (Q, or X / Square) opens the same page as a pop-up with only the
## key items. Pressing one while facing an NPC shows it to them (Npc.show_item); the item
## is kept. Back / Esc / key_items again closes the pop-up straight away.

## true while the page is the key items pop-up, false for the normal Items page.
var _key_items := false
## Settings and Save are greyed out until they're built.


func _ready() -> void:
	%QuitButton.pressed.connect(_show_quit_choices)
	%TitleScreenButton.pressed.connect(_quit_to_title)
	%DesktopButton.pressed.connect(func(): get_tree().quit())
	%QuitBackButton.pressed.connect(_show_main_buttons)
	%ItemsButton.pressed.connect(_show_items.bind(false))
	%ItemsBackButton.pressed.connect(_items_back)


func is_open() -> bool:
	return %Screen.visible


func open() -> void:
	%Screen.show()
	get_tree().paused = true
	_show_main_buttons()


func close() -> void:
	%Screen.hide()
	get_tree().paused = false


# _input (not _unhandled_input), so Tab reaches us before the buttons use it to move focus.
func _input(event: InputEvent) -> void:
	if is_open():
		if event.is_action_pressed("key_items") and _key_items:
			get_viewport().set_input_as_handled()
			close()
		elif event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			if %QuitButtons.visible or %ItemsPage.visible:
				_items_back()  # Esc on "Quit to..." or Items = Back
			else:
				close()
	elif Dialogue.is_open():
		return
	elif event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		open()
	elif event.is_action_pressed("key_items"):
		get_viewport().set_input_as_handled()
		%Screen.show()
		get_tree().paused = true
		%MainButtons.hide()
		%QuitButtons.hide()
		_show_items(true)


func _show_main_buttons() -> void:
	_key_items = false
	%Title.text = "Menu"
	%QuitButtons.hide()
	%ItemsPage.hide()
	%MainButtons.show()
	# Focus the first button that works, so keyboard/controller can move around.
	for button: Button in %MainButtons.get_children():
		if not button.disabled:
			button.grab_focus()
			break


func _show_quit_choices() -> void:
	%Title.text = "Quit to..."
	%MainButtons.hide()
	%QuitButtons.show()
	%TitleScreenButton.grab_focus()


func _quit_to_title() -> void:
	close()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


## Back from Items / Quit to...: the main buttons, or close if it's the key items pop-up.
func _items_back() -> void:
	if _key_items:
		close()
	else:
		_show_main_buttons()


## key_items: true = the key items pop-up, false = the Items page (regular items).
func _show_items(key_items: bool) -> void:
	_key_items = key_items
	%Title.text = "Key items" if key_items else "Items"
	%MainButtons.hide()
	%ItemsPage.show()
	# Throw away the old list (remove first, so it's gone right away), then build it again.
	for old in %ItemList.get_children():
		%ItemList.remove_child(old)
		old.queue_free()
	for id in Inventory.kinds(key_items):
		var button := Button.new()
		button.text = Inventory.item_name(id)
		var count := Inventory.count(id)
		if count > 1:
			button.text += " x%d" % count
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Show the description when the button is selected (keyboard/controller or mouse).
		button.focus_entered.connect(_show_description.bind(id))
		button.mouse_entered.connect(_show_description.bind(id))
		button.pressed.connect(_use_item.bind(id))
		%ItemList.add_child(button)
	var has_items := %ItemList.get_child_count() > 0
	%ItemList.visible = has_items
	%NoItemsLabel.visible = not has_items
	%NoItemsLabel.text = ItemData.NO_KEY_ITEMS if key_items else "You're not carrying anything."
	%ItemDescription.text = ""
	if has_items:
		%ItemList.get_child(0).grab_focus()
	else:
		%ItemsBackButton.grab_focus()


func _show_description(id: String) -> void:
	%ItemDescription.text = Inventory.item_description(id)


## Gives (regular item) or shows (key item) the item to the NPC the player is facing,
## or says there's nobody there.
func _use_item(id: String) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	var person: Object = player.facing_thing() if player != null else null
	if not person is Npc:
		%ItemDescription.text = ItemData.NOBODY_TO_SHOW if _key_items else ItemData.NOBODY_TO_GIVE
		return
	var showing := _key_items
	close()
	if showing:
		person.show_item(id, player)
	else:
		person.receive(id, player)
