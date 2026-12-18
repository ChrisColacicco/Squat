extends Node
## What the Fridge, Stove, Couch and Guide in Ian's house do, by time of day.
## Day 1 is the tutorial:
##   Morning:   clean the fridge   -> Afternoon
##   Afternoon: cook at the stove (you get a Questionable meal), give it to the Guide -> Night
##   Night:     sleep on the couch -> day 2, Morning
## Every day after that:
##   Fridge: "the fridge is clean", then "Store something?" (storing comes later)
##   Stove:  cook in the morning/afternoon (a Questionable meal, costs 1 part of the day),
##           too tired at night
##   Couch:  look at it in the morning/afternoon, sleep at night
## Which step you're on comes from GameClock (day + time of day), so it's saved for free.
## This node takes over those objects (their `used` signals).
## All the words are in first_day_text.gd.

## The item you get from cooking (see Inventory.ITEM_NAMES).
const MEAL := "questionable_meal"

func _ready() -> void:
	%Fridge.used.connect(_on_fridge_used)
	%Stove.used.connect(_on_stove_used)
	%Couch.used.connect(_on_couch_used)
	%Guide.used.connect(_on_guide_used)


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
		if Inventory.remove(MEAL):
			await _guide_say_and_wait(FirstDayText.GUIDE_GOT_MEAL)
			GameClock.spend_time(1)  # Afternoon -> Night
		else:
			%Guide.say(FirstDayText.GUIDE_AFTERNOON)
	else:
		%Guide.say(FirstDayText.GUIDE_NIGHT)


func _on_fridge_used(_player: Player) -> void:
	if _is_first_day() and _is(GameClock.TimeOfDay.MORNING):
		# The tutorial: the dirty fridge.
		await _say_and_wait(FirstDayText.FRIDGE_LOOK)
		if await _ask_yes_no(FirstDayText.FRIDGE_ASK):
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
	elif _is_first_day() and _is(GameClock.TimeOfDay.MORNING):
		Dialogue.say(FirstDayText.STOVE_FRIDGE_FIRST)
	elif await _ask_yes_no(FirstDayText.STOVE_ASK):
		Inventory.add(MEAL)
		await _say_and_wait(FirstDayText.STOVE_COOK)
		# Cooking costs 1 part of the day, except on day 1: then time moves on when you
		# give the meal to the Guide (that teaches the inventory and giving items).
		if not _is_first_day():
			GameClock.spend_time(1)
	else:
		Dialogue.say(FirstDayText.STOVE_NO)


func _on_couch_used(_player: Player) -> void:
	if not _is(GameClock.TimeOfDay.NIGHT):
		Dialogue.say(FirstDayText.COUCH_LOOK)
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
