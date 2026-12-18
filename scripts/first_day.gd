extends Node
## The first day in Ian's house is the tutorial:
##   Morning:   clean the fridge  -> Afternoon
##   Afternoon: cook at the stove -> Night
##   Night:     sleep on the couch -> day 2, Morning
## The Guide says different things depending on the time of day.
## Which step you're on comes from GameClock (day 1 + time of day), so it's saved for free.
##
## This node takes over the Fridge, Stove, Couch and Guide (their `used` signals).
## From day 2 on they go back to their normal Lines from the Inspector.
## All the words are in first_day_text.gd.


func _ready() -> void:
	%Fridge.used.connect(_on_fridge_used)
	%Stove.used.connect(_on_stove_used)
	%Couch.used.connect(_on_couch_used)
	%Guide.used.connect(_on_guide_used)


func _is_first_day() -> bool:
	return GameClock.day == 1


func _on_guide_used(_player: Player) -> void:
	if not _is_first_day():
		%Guide.say(%Guide.lines)
		return
	match GameClock.time_of_day:
		GameClock.TimeOfDay.MORNING:
			%Guide.say(FirstDayText.GUIDE_MORNING)
		GameClock.TimeOfDay.AFTERNOON:
			%Guide.say(FirstDayText.GUIDE_AFTERNOON)
		GameClock.TimeOfDay.NIGHT:
			%Guide.say(FirstDayText.GUIDE_NIGHT)


func _on_fridge_used(_player: Player) -> void:
	if not _is_first_day():
		Dialogue.say(%Fridge.lines)
	elif GameClock.time_of_day == GameClock.TimeOfDay.MORNING:
		await _say_and_wait(FirstDayText.FRIDGE_LOOK)
		if await _ask_yes_no(FirstDayText.FRIDGE_ASK):
			await _say_and_wait(FirstDayText.FRIDGE_CLEAN)
			GameClock.spend_time(1)  # Morning -> Afternoon
		else:
			Dialogue.say(FirstDayText.FRIDGE_NO)
	else:
		Dialogue.say(FirstDayText.FRIDGE_DONE)


func _on_stove_used(_player: Player) -> void:
	if not _is_first_day():
		Dialogue.say(%Stove.lines)
		return
	match GameClock.time_of_day:
		GameClock.TimeOfDay.MORNING:
			Dialogue.say(FirstDayText.STOVE_NOT_YET)
		GameClock.TimeOfDay.AFTERNOON:
			await _say_and_wait(FirstDayText.STOVE_LOOK)
			if await _ask_yes_no(FirstDayText.STOVE_ASK):
				await _say_and_wait(FirstDayText.STOVE_COOK)
				GameClock.spend_time(1)  # Afternoon -> Night
			else:
				Dialogue.say(FirstDayText.STOVE_NO)
		GameClock.TimeOfDay.NIGHT:
			Dialogue.say(FirstDayText.STOVE_DONE)


func _on_couch_used(_player: Player) -> void:
	if not _is_first_day():
		Dialogue.say(%Couch.lines)
	elif GameClock.time_of_day == GameClock.TimeOfDay.NIGHT:
		await _say_and_wait(FirstDayText.COUCH_SLEEP)
		GameClock.next_day()  # sleep: day 2, Morning
	else:
		Dialogue.say(FirstDayText.COUCH_NOT_YET)


## Shows the lines and waits until the player closes the box.


func _say_and_wait(lines: Array) -> void:
	Dialogue.say(lines)
	if Dialogue.is_open():
		await Dialogue.finished


## Asks a Yes/No question and waits. Returns true for Yes.
func _ask_yes_no(question: String) -> bool:
	var answer: int = await Dialogue.ask(question, [FirstDayText.YES, FirstDayText.NO])
	return answer == 0
