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
##   Stove:  in the morning/afternoon, pick a cookable item you carry ("Cook what?");
##           you're asked to confirm, then it turns into its cooks_into item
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
	# Every other time: the clean fridge. Put things in / take them out (costs no time).
	await _say_and_wait(FirstDayText.FRIDGE_IS_CLEAN)
	var what: int = await Dialogue.ask(FirstDayText.FRIDGE_WHAT_ASK,
			[FirstDayText.FRIDGE_PUT_IN, FirstDayText.FRIDGE_TAKE_OUT, FirstDayText.FRIDGE_NOTHING])
	if what == 0:
		var storable: Array[String] = Inventory.kinds(true)
		storable.append_array(Inventory.kinds(false))
		storable = storable.filter(Inventory.is_storable)
		if storable.is_empty():
			Dialogue.say(FirstDayText.FRIDGE_NOTHING_TO_STORE)
			return
		var item := await _pick_item(FirstDayText.FRIDGE_PUT_IN_ASK, storable, FirstDayText.FRIDGE_NOTHING)
		if item != "":
			Inventory.store(item)
			Dialogue.say(_with_item(FirstDayText.FRIDGE_STORED, item))
	elif what == 1:
		var inside := Inventory.fridge_kinds()
		if inside.is_empty():
			Dialogue.say(FirstDayText.FRIDGE_EMPTY)
			return
		var item := await _pick_item(FirstDayText.FRIDGE_TAKE_OUT_ASK, inside, FirstDayText.FRIDGE_NOTHING, true)
		if item != "":
			Inventory.take_out(item)
			Dialogue.say(_with_item(FirstDayText.FRIDGE_TOOK_OUT, item))


func _on_stove_used(_player: Player) -> void:
	if _is(GameClock.TimeOfDay.NIGHT):
		Dialogue.say(FirstDayText.STOVE_NIGHT)
		return
	if _is_first_day() and _is(GameClock.TimeOfDay.MORNING):
		Dialogue.say(FirstDayText.STOVE_FRIDGE_FIRST)
		return
	# Everything cookable you carry, then everything cookable in the fridge, each kind once.
	# (cookable / cooks_into are set per item in item_data.gd)
	var pocket_items: Array[String] = Inventory.kinds(true)
	pocket_items.append_array(Inventory.kinds(false))
	pocket_items = pocket_items.filter(Inventory.is_cookable)
	var fridge_items: Array[String] = Inventory.fridge_kinds().filter(Inventory.is_cookable)
	if pocket_items.is_empty() and fridge_items.is_empty():
		Dialogue.say(FirstDayText.STOVE_NO_INGREDIENTS)
		return
	var names: Array = []
	for id in pocket_items:
		names.append(Inventory.item_name(id))
	for id in fridge_items:
		names.append(Inventory.item_name(id) + FirstDayText.STOVE_IN_FRIDGE)
	names.append(FirstDayText.STOVE_NOTHING)
	var picked: int = await Dialogue.ask(FirstDayText.STOVE_PICK_ASK, names)
	if picked >= pocket_items.size() + fridge_items.size():
		return  # Nothing
	var from_fridge := picked >= pocket_items.size()
	var item := fridge_items[picked - pocket_items.size()] if from_fridge else pocket_items[picked]
	var question := FirstDayText.STOVE_CONFIRM_ASK.format({"item": Inventory.item_name(item)})
	if await _ask_yes_no(question):
		# Used up from where it was; what you cook goes in your pockets.
		if from_fridge:
			Inventory.remove_from_fridge(item)
		else:
			Inventory.remove(item)
		Inventory.add(Inventory.cooks_into(item))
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


## Asks the question with one choice per item (by name, "x2" if there are more) and
## `nothing` at the end. Returns the picked id, or "" for nothing (Esc also picks nothing).
func _pick_item(question: String, ids: Array[String], nothing: String, in_fridge := false) -> String:
	var names: Array = []
	for id in ids:
		var count := Inventory.fridge.count(id) if in_fridge else Inventory.count(id)
		names.append(Inventory.item_name(id) + (" x%d" % count if count > 1 else ""))
	names.append(nothing)
	var picked: int = await Dialogue.ask(question, names)
	return ids[picked] if picked < ids.size() else ""


## The lines with {item} replaced by the item's name.
func _with_item(lines: Array, item: String) -> Array:
	var result: Array = []
	for line in lines:
		result.append(line.format({"item": Inventory.item_name(item)}))
	return result
