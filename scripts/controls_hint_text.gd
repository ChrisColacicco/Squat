class_name ControlsHintText
## The text of the controls hint box (controls_hint.tscn), one line per control.
## KEYBOARD is shown normally; CONTROLLER is shown while a controller is plugged in.
## Change the words here. Keep the lines short: the box sits in the top-left corner.

const KEYBOARD: Array[String] = [
	"WASD: move",
	"E: interact",
	"Q: show items",
	"Esc: menu",
]

const CONTROLLER: Array[String] = [
	"Stick / D-pad: move",
	"A / Cross: interact",
	"X / Square: show items",
	"Start: menu",
]
