class_name FirstDayText
extends RefCounted
## ALL the words for the first day (the tutorial). Only text lives here, no logic;
## first_day.gd decides when each list is shown.
##
## Each list is a list of text boxes: one String = one box. Add as many as you like:
##     const FRIDGE_CLEAN := [
##         "You scrub the fridge.",
##         "Something in the back looks at you.",
##     ]
## {name} inside a line = the player's name.
## Lists starting with GUIDE_ are said by the Guide (with their name and portrait,
## set on the Guide node in ian_house.tscn).
## An empty "" shows an empty box, so you can see where text goes while testing.
## An empty list [] shows nothing at all (skips straight on).
## Lists ending in _ASK are one question (just a String, not a list), followed by the
## choices YES / NO below.


# --- The answers for every Yes/No question ---

const YES := "Yes"
const NO := "No"


# --- The Guide, depending on the time of day ---

## Morning: tell the player to clean the fridge.
const GUIDE_MORNING := [""]

## Afternoon (after the fridge): tell them to cook something at the stove.
const GUIDE_AFTERNOON := [""]

## Night (after cooking): tell them to sleep on the couch.
const GUIDE_NIGHT := [""]


# --- Fridge ---

## Morning: describing the fridge, before the question.
const FRIDGE_LOOK := [""]

## Morning: the question.
const FRIDGE_ASK := "Clean the fridge?"

## Morning, picked Yes: cleaning the fridge. When this closes, it becomes Afternoon.
const FRIDGE_CLEAN := [""]

## Morning, picked No: nothing happens (still Morning).
const FRIDGE_NO := [""]

## Afternoon or Night: the fridge is already clean.
const FRIDGE_DONE := [""]


# --- Stove ---

## Morning: too early, clean the fridge first.
const STOVE_NOT_YET := [""]

## Afternoon: describing the stove, before the question.
const STOVE_LOOK := [""]

## Afternoon: the question.
const STOVE_ASK := "Cook a meal?"

## Afternoon, picked Yes: cooking a meal. When this closes, it becomes Night.
const STOVE_COOK := [""]

## Afternoon, picked No: nothing happens (still Afternoon).
const STOVE_NO := [""]

## Night: you already ate.
const STOVE_DONE := [""]


# --- Couch ---

## Morning or Afternoon: not tired yet.
const COUCH_NOT_YET := [""]

## Night: going to sleep. When this closes, it's the next morning (day 2).
const COUCH_SLEEP := [""]
