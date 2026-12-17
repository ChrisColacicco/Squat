extends CanvasLayer
## The date and time of day in the top-right corner, e.g. "Thu 4/1" / "Morning".
## Add clock_hud.tscn to any game room. It updates itself when GameClock changes.

func _ready() -> void:
	GameClock.time_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	%DateLabel.text = GameClock.date_text()
	%TimeLabel.text = GameClock.time_name()
