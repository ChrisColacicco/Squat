extends Node
## GameSettings (autoload): holds the player's settings, saves them to a file,
## and loads + applies them when the game starts.
## The file lives at user://settings.cfg
## (on Windows: %APPDATA%\Godot\app_userdata\SQUAT\settings.cfg)

const SETTINGS_PATH := "user://settings.cfg"

enum WindowMode { WINDOWED, FULLSCREEN, WINDOWED_FULLSCREEN }

# Current values. These are the defaults used if there's no settings file yet.
var master_volume := 1.0
var music_volume := 1.0
var sfx_volume := 1.0
var vsync := true
var window_mode := WindowMode.WINDOWED


func _ready() -> void:
	load_settings()
	_apply_volume("Master", master_volume)
	_apply_volume("Music", music_volume)
	_apply_volume("SFX", sfx_volume)
	_apply_vsync()
	_apply_window_mode()


# --- Called by the settings screen. Each one applies the change and saves. ---

func set_master_volume(value: float) -> void:
	master_volume = value
	_apply_volume("Master", value)
	save_settings()


func set_music_volume(value: float) -> void:
	music_volume = value
	_apply_volume("Music", value)
	save_settings()


func set_sfx_volume(value: float) -> void:
	sfx_volume = value
	_apply_volume("SFX", value)
	save_settings()


func set_vsync(on: bool) -> void:
	vsync = on
	_apply_vsync()
	save_settings()


func set_window_mode(mode: WindowMode) -> void:
	window_mode = mode
	_apply_window_mode()
	save_settings()


# --- Saving and loading ---

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("display", "vsync", vsync)
	config.set_value("display", "window_mode", window_mode)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_error("Couldn't save settings (error %d)" % error)


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		print("No settings file yet, using defaults.")
		return
	# The last value in each line is the default if that setting is missing.
	master_volume = config.get_value("audio", "master_volume", 1.0)
	music_volume = config.get_value("audio", "music_volume", 1.0)
	sfx_volume = config.get_value("audio", "sfx_volume", 1.0)
	vsync = config.get_value("display", "vsync", true)
	window_mode = config.get_value("display", "window_mode", WindowMode.WINDOWED)
	print("Settings loaded from ", ProjectSettings.globalize_path(SETTINGS_PATH))


# --- Applying settings to the game ---

func _apply_volume(bus_name: String, value: float) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	AudioServer.set_bus_mute(bus, value <= 0.0)


func _apply_vsync() -> void:
	if vsync:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _apply_window_mode() -> void:
	match window_mode:
		WindowMode.WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		WindowMode.FULLSCREEN:
			# Takes over the screen completely.
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		WindowMode.WINDOWED_FULLSCREEN:
			# A borderless window the size of the screen. Alt-tabbing is smoother.
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
