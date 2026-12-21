class_name ControlsHintText
## The text of the controls hint box (controls_hint.tscn), one line per control.
## The {words} in braces are filled in with the player's real controls (rebinding changes them):
##   {move} = "WASD" (keyboard) or "D-pad" (controller), {interact}, {key_items}, {menu}.
## The same lines are used for keyboard and controller. Change the words here.

const LINES: Array[String] = [
	"{move}: move",
	"{interact}: interact",
	"{key_items}: show items",
	"{menu}: menu",
]
