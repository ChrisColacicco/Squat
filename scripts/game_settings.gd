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

## The actions the player can rebind on the Controls screen.
const REBINDABLE := ["move_up", "move_down", "move_left", "move_right", "interact", "key_items", "menu"]
## True once the player has changed a key/button. Only then are the controls saved,
## so changes to the defaults in Project Settings > Input Map still reach everyone else.
var custom_controls := false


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


# --- Controls (keys and controller buttons) ---
# Keys are stored as physical key codes (the key's position on the keyboard),
# controller buttons as Godot's button numbers. The left stick is never touched.

## The action's keys (pad = false) or controller buttons (pad = true), in order.
func get_bindings(action: String, pad: bool) -> Array[int]:
	var codes: Array[int] = []
	for event in InputMap.action_get_events(action):
		if not pad and event is InputEventKey:
			var key := event as InputEventKey
			codes.append(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode)
		elif pad and event is InputEventJoypadButton:
			codes.append((event as InputEventJoypadButton).button_index)
	return codes


## Replaces the action's keys or controller buttons (doesn't save; call save_controls()).
func set_bindings(action: String, pad: bool, codes: Array[int]) -> void:
	for event in InputMap.action_get_events(action):
		if (not pad and event is InputEventKey) or (pad and event is InputEventJoypadButton):
			InputMap.action_erase_event(action, event)
	for code in codes:
		if pad:
			var pad_event := InputEventJoypadButton.new()
			pad_event.device = -1  # any controller
			pad_event.button_index = code as JoyButton
			InputMap.action_add_event(action, pad_event)
		else:
			var key_event := InputEventKey.new()
			key_event.physical_keycode = code as Key
			InputMap.action_add_event(action, key_event)


## Called by the Controls screen after a rebind.
func save_controls() -> void:
	custom_controls = true
	save_settings()


## Puts every action back to the defaults from Project Settings > Input Map,
## and removes the saved controls from settings.cfg.
func reset_controls() -> void:
	InputMap.load_from_project_settings()
	custom_controls = false
	save_settings()


# --- Saving and loading ---

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("display", "vsync", vsync)
	config.set_value("display", "window_mode", window_mode)
	if custom_controls:
		for action in REBINDABLE:
			config.set_value("controls", action, {
				"keys": get_bindings(action, false),
				"pad": get_bindings(action, true),
			})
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
	if config.has_section("controls"):
		custom_controls = true
		for action in REBINDABLE:
			var saved: Dictionary = config.get_value("controls", action, {})
			if saved.has("keys"):
				var keys: Array[int] = []
				keys.assign(saved["keys"])
				set_bindings(action, false, keys)
			if saved.has("pad"):
				var buttons: Array[int] = []
				buttons.assign(saved["pad"])
				set_bindings(action, true, buttons)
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
