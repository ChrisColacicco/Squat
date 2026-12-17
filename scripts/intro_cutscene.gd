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
			"The year is 202X.",
			"You've been working a soul crushing job at MetalliCorp for a few years now.",
			"It pays the bills but you feel like your soul is being squeezed in a juicer.",
			"You try to remember the last time you were happy... You reminisce about the summers you used to spend in Suffering working at your uncle Ian's record label.",
			"One day while you're daydreaming of stage dives and cigarettes an unexpected email arrives.",
		],
	},
	{
		"image": "res://assets/cutscenes/intro/letter.png",
		"lines": [
			{"speaker": "Uncle Ian", "text": "Hey {name}, if you're reading this it means I've bit the dust... Gone to the great gig in the sky."},
			{"speaker": "Uncle Ian", "text": "I've decided to leave the old house to you, {name}. I haven't been able to take care of it since I got sick so it's not quite what it used to be, but I'm sure you'll make it something to be proud of."},
			{"speaker": "Uncle Ian", "text": "Good luck, {name}! P.S HxC forever. Your Uncle Ian."},
		],
	},
	{
		"image": "res://assets/cutscenes/intro/quit.png",
		"lines": [
			"Upon finishing reading the email you immediately tell your boss you're quitting.",
			{"speaker": "manager", "text": "Quitting? Ha! You're in a contract, buddy! You'll be hearing from our lawyers! We at MetalliCorp can be very litigious! "},
			"Your ex manager is still speaking as you leave.",
		],
	},
	{
		"image": "res://assets/cutscenes/intro/drive.png",
		"lines": [
			"You pack everything you own into your shitbox car and head to Suffering.",
			"You drive through the night listening to your favourite records and thinking about all the good times you had with your uncle.",
		],
	},
	{
		"image": "res://assets/cutscenes/intro/arrive.png",
		"lines": [
			"You arrive in Suffering as the sun rises over the horizon.",
			"You don't know what to expect but for the first time in years you're excited for what the future may hold.",
			"Will it be just as you remembered? Have the people and places that made this place special remained the same?",
			"Only one way to find out!",
		],
	},
]
