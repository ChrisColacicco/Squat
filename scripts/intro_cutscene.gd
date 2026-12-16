class_name IntroCutscene
extends RefCounted
## The opening cutscene's script: what you see and what it says.
## Edit the lines freely. Each shot is one picture plus the lines shown over it.
##   "image": a 640x360 picture in assets/cutscenes/intro/
##   "lines": shown one at a time; the player presses a button to go on.
## A line is either:
##   "Plain text"                                  narration, no portrait
##   {"speaker": "lawyer", "text": "Hello."}       someone talking, shows their
##                                                 portrait: assets/portraits/lawyer.png
## {name} is replaced with the player's name.

const SHOTS := [
	{
		"image": "res://assets/cutscenes/intro/office.png",
		"lines": [
			"Synergex Solutions. Floor 14. Cubicle 14-B.",
			"You have been looking at the same spreadsheet for six hours.",
			"It is 9:14 AM.",
		],
	},
	{
		"image": "res://assets/cutscenes/intro/letter.png",
		"lines": [
			"A letter lands on your desk. Real paper. Nobody sends real paper.",
			{"speaker": "lawyer", "text": "Dear {name}, we regret to inform you that your uncle, Ian, has passed away."},
			{"speaker": "lawyer", "text": "In his will, Ian left you his house at 13 Gutter Lane, in the town of Suffering."},
			{"speaker": "lawyer", "text": "He also asked us to pass on a note. It reads: DON'T LET THE SUITS HAVE IT."},
		],
	},
	{
		"image": "res://assets/cutscenes/intro/quit.png",
		"lines": [
			"You look at the spreadsheet. You look at the letter.",
			"You quit.",
			{"speaker": "manager", "text": "Quitting? Ha! Okay, but let's circle back on that. Synergy is a team sport!"},
			"Your manager says more things about synergy. You don't hear them.",
		],
	},
	{
		"image": "res://assets/cutscenes/intro/drive.png",
		"lines": [
			"Everything you own fits in your car. Packing takes eleven minutes.",
			"You drive all night.",
		],
	},
	{
		"image": "res://assets/cutscenes/intro/arrive.png",
		"lines": [
			"Suffering. Population: 2,113.",
			"Somewhere in this town is Uncle Ian's house. Your house now.",
			"Time to see what you've gotten yourself into.",
		],
	},
]
