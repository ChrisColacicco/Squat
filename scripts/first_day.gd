extends Node
## What the Fridge, Stove, Couch and Guide in Ian's house do, by time of day.
## Day 1 is the tutorial:
##   Morning:   clean the fridge (you find Questionable ingredients) -> Afternoon
##   Afternoon: cook at the stove (you get a Questionable meal) -> Night
##   Night:     show the meal to the Guide (key items pop-up, Q / X / Square, while
##              facing him); he takes it
##              only then can you sleep
##              sleep on the couch -> day 2, Morning
## Every day after that:
##   Fridge: "the fridge is clean", then "Store something?" (storing comes later)
##   Stove:  in the morning/afternoon, pick an item you carry ("Cook what?"); if it's
##           in STOVE_RECIPES you're asked to confirm, then it turns into something else
##           (costs 1 part of the day),
##           too tired at night
##   Couch:  look at it in the morning/afternoon, sleep at night
## On day 1 morning, the Guide talks to you as soon as you arrive (once per save,
## remembered as "seen_guide_welcome" in the save).
## Which step you're on comes from GameClock (day + time of day), so it's saved for free.
## This node takes over those objects (their `used` signals).
## All the words are in first_day_text.gd.

## The items for cooking (see item_data.gd): cleaning the fridge on day 1 gives
## you INGREDIENTS; the stove turns INGREDIENTS into a MEAL.
const INGREDIENTS := "questionable_ingredients"
const MEAL := "questionable_meal"

## What the stove turns things into: item id -> the item you get.
## To add a recipe, add a line here (both ids must be in item_data.gd).
const STOVE_RECIPES := {
	INGREDIENTS: MEAL,
}

## Saved yes/no flags (stored in the save slot under these names).
const SEEN_WELCOME := "seen_guide_welcome"
const GAVE_MEAL := "gave_guide_meal"

func _ready() -> void:
	%Fridge.used.connect(_on_fridge_used)
	%Stove.used.connect(_on_stove_used)
	%Couch.used.connect(_on_couch_used)
	%Guide.used.connect(_on_guide_used)
	%Guide.shown.connect(_on_guide_shown)
	%Guide.given.connect(_on_guide_shown)
	_play_welcome()


## The Guide's welcome, the first time you're in the house on day 1 morning.
func _play_welcome() -> void:
	if not (_is_first_day() and _is(GameClock.TimeOfDay.MORNING)):
		return
	if _get_flag(SEEN_WELCOME):
		return
	# A short pause so the room is on screen first.
	await get_tree().create_timer(0.5).timeout
	await _guide_say_and_wait(FirstDayText.GUIDE_WELCOME)
	await _say_and_wait(FirstDayText.WELCOME_EXPLAIN)
	await _guide_say_and_wait(FirstDayText.GUIDE_WELCOME_2)
	_set_flag(SEEN_WELCOME)  # so it doesn't play again when you Continue


## Saved flags: true/false values kept in the save slot (false if never set).
func _get_flag(flag: String) -> bool:
	return SaveManager.load_slot(SaveManager.current_slot).get(flag, false)


func _set_flag(flag: String) -> void:
	var slot := SaveManager.current_slot
	if slot == 0:
		return  # no save being played (running the room on its own with F6)
	var data := SaveManager.load_slot(slot)
	data[flag] = true
	SaveManager.save_slot(slot, data)


func _is_first_day() -> bool:
	return GameClock.day == 1


## True if it's that time of day right now.
func _is(time: int) -> bool:
	return GameClock.time_of_day == time


func _on_guide_used(_player: Player) -> void:
	if not _is_first_day():
		%Guide.say(%Guide.lines)
		return
	if _is(GameClock.TimeOfDay.MORNING):
		%Guide.say(FirstDayText.GUIDE_MORNING)
	elif _is(GameClock.TimeOfDay.AFTERNOON):
		%Guide.say(FirstDayText.GUIDE_AFTERNOON)
	elif not _get_flag(GAVE_MEAL):
		%Guide.say(FirstDayText.GUIDE_NIGHT_GIVE_IT)
	else:
		%Guide.say(FirstDayText.GUIDE_NIGHT)


## You showed the Guide a key item (key items pop-up) or gave him a regular item
## (Menu > Items) and said Yes. On day 1 he takes the meal; anything else he doesn't.
func _on_guide_shown(item: String, _player: Player) -> void:
	if item == MEAL and _is_first_day() and not _get_flag(GAVE_MEAL):
		Inventory.remove(MEAL)
		_set_flag(GAVE_MEAL)
		%Guide.say(FirstDayText.GUIDE_GOT_MEAL)
	else:
		%Guide.say(FirstDayText.GUIDE_NOT_THAT)


func _on_fridge_used(_player: Player) -> void:
	if _is_first_day() and _is(GameClock.TimeOfDay.MORNING):
		# The tutorial: the dirty fridge.
		await _say_and_wait(FirstDayText.FRIDGE_LOOK)
		if await _ask_yes_no(FirstDayText.FRIDGE_ASK):
			Inventory.add(INGREDIENTS)
			await _say_and_wait(FirstDayText.FRIDGE_CLEAN)
			GameClock.spend_time(1)  # Morning -> Afternoon
		else:
			Dialogue.say(FirstDayText.FRIDGE_NO)
		return
	# Every other time: the clean fridge.
	await _say_and_wait(FirstDayText.FRIDGE_IS_CLEAN)
	if await _ask_yes_no(FirstDayText.FRIDGE_STORE_ASK):
		Dialogue.say(FirstDayText.FRIDGE_STORE)
	else:
		Dialogue.say(FirstDayText.FRIDGE_STORE_NO)


func _on_stove_used(_player: Player) -> void:
	if _is(GameClock.TimeOfDay.NIGHT):
		Dialogue.say(FirstDayText.STOVE_NIGHT)
		return
	if _is_first_day() and _is(GameClock.TimeOfDay.MORNING):
		Dialogue.say(FirstDayText.STOVE_FRIDGE_FIRST)
		return
	# Everything you carry (key items and regular items), each kind once.
	var choices: Array[String] = Inventory.kinds(true)
	choices.append_array(Inventory.kinds(false))
	if choices.is_empty():
		Dialogue.say(FirstDayText.STOVE_NO_INGREDIENTS)
		return
	var names: Array = choices.map(Inventory.item_name)
	names.append(FirstDayText.STOVE_NOTHING)
	var picked: int = await Dialogue.ask(FirstDayText.STOVE_PICK_ASK, names)
	if picked >= choices.size():
		return  # Nothing
	var item := choices[picked]
	if not STOVE_RECIPES.has(item):
		Dialogue.say(FirstDayText.STOVE_CANT_COOK)
		return
	var question := FirstDayText.STOVE_CONFIRM_ASK.format({"item": Inventory.item_name(item)})
	if await _ask_yes_no(question):
		Inventory.remove(item)
		Inventory.add(STOVE_RECIPES[item])
		await _say_and_wait(FirstDayText.STOVE_COOK)
		GameClock.spend_time(1)  # cooking costs 1 part of the day
	else:
		Dialogue.say(FirstDayText.STOVE_NO)


func _on_couch_used(_player: Player) -> void:
	if not _is(GameClock.TimeOfDay.NIGHT):
		Dialogue.say(FirstDayText.COUCH_LOOK)
	elif _is_first_day() and not _get_flag(GAVE_MEAL):
		Dialogue.say(FirstDayText.COUCH_GIVE_MEAL_FIRST)
	elif await _ask_yes_no(FirstDayText.COUCH_ASK):
		await _say_and_wait(FirstDayText.COUCH_SLEEP)
		GameClock.next_day()  # sleep: next day, Morning
	else:
		Dialogue.say(FirstDayText.COUCH_NO)


## Shows the lines and waits until the player closes the box.
func _say_and_wait(lines: Array) -> void:
	Dialogue.say(lines)
	if Dialogue.is_open():
		await Dialogue.finished


## The Guide says the lines, then waits until the player closes the box.
func _guide_say_and_wait(lines: Array) -> void:
	%Guide.say(lines)
	if Dialogue.is_open():
		await Dialogue.finished


## Asks a Yes/No question and waits. Returns true for Yes.
func _ask_yes_no(question: String) -> bool:
	var answer: int = await Dialogue.ask(question, [FirstDayText.YES, FirstDayText.NO])
	return answer == 0
