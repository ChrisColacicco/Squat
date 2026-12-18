class_name FirstDayText
extends RefCounted
## ALL the words for the objects in Ian's house and the first day (the tutorial).
## Only text lives here, no logic; first_day.gd decides when each one is shown.
##
## Lists in [ ] are text boxes: one String = one box. Add as many as you like:
##     const FRIDGE_CLEAN := [
##         "You scrub the fridge.",
##         "Something in the back looks at you.",
##     ]
## An empty "" shows an empty box. An empty list [] shows nothing at all.
## Names ending in _ASK are one Yes/No question (just a String, not a list).
## {name} inside a line = the player's name.
## Lists starting with GUIDE_ are said by the Guide (with their name and portrait,
## set on the Guide node in ian_house.tscn).
## To use a ' inside a line, write the line in "double quotes" (like the ones below).
## To use a " inside a line, write it as \"


# --- The answers for every Yes/No question ---

const YES := "Yes"
const NO := "No"


# --- The Guide welcomes you (day 1, as soon as you arrive in the house, only once) ---

## The Guide talks first.
const GUIDE_WELCOME := [
	"Hey, what the hell are you doing in here? You can't just bust in here like you own the place! I have rights you know! You got a warrant?!",
]

## Narration in between (no name or portrait).
const WELCOME_EXPLAIN := [
	"You explain the situation and who you are to the strange man.",
]

## The Guide again.
const GUIDE_WELCOME_2 := [
	"Oh you're Ian's nephew {name}? The old man told me you would be coming by.",
	"I was looking after the place for him while he was in the hospital.",
	"*Gurgle* Damn I'm starving... you mind cooking something up for us to eat? I'm way too hungover to do anything useful.",
]


# --- The Guide on day 1, depending on the time of day ---

## Morning: tell the player to clean the fridge.
const GUIDE_MORNING := ["There should be something to cook in the back of the fridge over there, you might have to move some shit out of the way..."]

## Afternoon, without a meal: tell them to cook something at the stove.
const GUIDE_AFTERNOON := ["Hell yeah. Cool that stuff up on the stove over there and lets chow down."]

## Night, talking to them before you've given them the meal: tell them to give it
## (key items pop-up: Q / X / Square, pick the meal while facing them).
const GUIDE_NIGHT_GIVE_IT := ["Oh man I can't wait to eat..."]

## When you show them the Questionable meal (key items pop-up). They take it.
## The meal is taken away. After this you can sleep on the couch.
const GUIDE_GOT_MEAL := ["I'm starving let's eat!"]

## When you show or give them anything else on day 1 (they don't take it).
const GUIDE_NOT_THAT := ["What is this?"]

## Night, after you gave them the meal: tell them to sleep on the couch.
const GUIDE_NIGHT := ["Go ahead and sleep on that couch over there. It's alright i'm good on the floor."]


# --- Fridge ---

## Day 1 morning: the dirty fridge, before the question.
const FRIDGE_LOOK := [
	"The fridge is disgusting. The smell of stale beer and the ghosts of rotten food permeate your nostrils.",
]
const FRIDGE_ASK := "Clean the fridge?"
## Picked Yes. When this closes, it becomes Afternoon.
const FRIDGE_CLEAN := [
	"You spend the morning cleaning the biohazard that is Ian's old fridge.",
	"You feel like throwing up but you power through it.",
	"You feel a sense of accomplishment.",
	"You receive \"questionable ingredients\"",
]
## Picked No (still Morning).
const FRIDGE_NO := []

## Every other time (after it's been cleaned): the clean fridge, then a choice.
const FRIDGE_IS_CLEAN := ["The fridge is clean."]
## The choice: put something in, take something out, or nothing (Esc = nothing).
## (These replace the old "Store something in the fridge?" Yes/No question.)
const FRIDGE_WHAT_ASK := "What do you want to do?"
const FRIDGE_PUT_IN := "Put something in"
const FRIDGE_TAKE_OUT := "Take something out"
const FRIDGE_NOTHING := "Nothing"

## Put something in: pick one of your storable items (storable: true in item_data.gd).
const FRIDGE_PUT_IN_ASK := "Put what in?"
## You don't carry anything storable.
const FRIDGE_NOTHING_TO_STORE := ["You don't have anything to put in the fridge."]
## After putting it in. {item} = the item's name.
const FRIDGE_STORED := ["You put the {item} in the fridge."]

## Take something out: pick something in the fridge.
const FRIDGE_TAKE_OUT_ASK := "Take what out?"
## The fridge is empty.
const FRIDGE_EMPTY := ["There's nothing in the fridge."]
## After taking it out. {item} = the item's name.
const FRIDGE_TOOK_OUT := ["You take the {item} out of the fridge."]


# --- Stove ---

## Day 1 morning: the fridge comes first.
const STOVE_FRIDGE_FIRST := ["You should clean the fridge first."]

## Any other morning or afternoon, when you have nothing cookable.
const STOVE_NO_INGREDIENTS := ["You don't have anything to cook."]

## Any other morning or afternoon: pick one of your cookable items (cookable: true in
## item_data.gd). The choices are those items, plus STOVE_NOTHING at the end (Esc picks it too).
const STOVE_PICK_ASK := "Cook what?"
const STOVE_NOTHING := "Nothing"
## Added after the name of a choice that's in the fridge (cookable things in the fridge
## are listed after the ones you carry).
const STOVE_IN_FRIDGE := " (fridge)"

## You picked something. Always asked, so you never spend time by accident.
## {item} = the item's name. Yes uses it up, gives you what it turns into and costs
## 1 part of the day (day 1: Afternoon -> Night).
const STOVE_CONFIRM_ASK := "Cook the {item}? It'll take a while."
## Picked Yes.
const STOVE_COOK := [
	"You cook up a questionable meal on the stove. It smells funky...",
	"You receive \"Questionable meal\"!",
]
## Picked No (to STOVE_CONFIRM_ASK), or Nothing.
const STOVE_NO := []

## Every night.
const STOVE_NIGHT := ["You're too tired to cook anything."]


# --- Couch ---

## Every morning and afternoon.
const COUCH_LOOK := [
	"The couch is covered in cigarette holes and mystery stains. If it could talk you would not want to hear the stories it has to tell...",
]

## Day 1 night, before you've given the Guide the meal.
const COUCH_GIVE_MEAL_FIRST := ["You should give him the food first."]

## Every night (day 1: after giving the Guide the meal).
const COUCH_ASK := "Go to sleep?"
## Picked Yes. When this closes, it's the next morning.
const COUCH_SLEEP := ["You flip the cushions and go to sleep."]
## Picked No (still Night).
const COUCH_NO := []
