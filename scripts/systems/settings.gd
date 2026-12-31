extends Node
## Autoload "Settings". Kept apart from the story save, so New Story keeps them.

signal changed

const DEFAULTS := {
	"first_time_done": false,
	"less_flashing": false,
	"less_motion": false,
	"brightness": 1.0,
	"volume": 0.8,
	"volume_music": 1.0,
	"volume_effects": 1.0,
	"volume_surroundings": 1.0,
	"volume_voices": 1.0,
	"subtitles": true,
	"subtitle_size": 1.0,
	"subtitle_back": false,
	"sound_words": false,
	"more_time": false,
	"vibration": true,
	"quality": -1,  # -1: chosen for this device. 0 low, 1 medium, 2 high.
	"language": "en",
	"touch_size": 1.0,
	"touch_side": 0.0,
	"touch_high": 0.0,
	"update_answered": 0,  # The new version that the player was already asked about.
	"keys": {},  # Only what the player changed: {"jump": {"key": 32, "pad": 0}}
}
## The actions a player may change. Pause always keeps its own key.
const ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_away", &"move_near", &"run", &"crouch", &"jump",
	&"jump_back", &"grab", &"throw", &"torch"]
## Controller triggers are saved as numbers above this one.
const TRIGGER := 100

var path := "user://settings.cfg"
var _values := DEFAULTS.duplicate(true)
var _first_events := {}


func _ready() -> void:
	for action in InputMap.get_actions():
		if not action.begins_with("ui_"):
			_first_events[action] = InputMap.action_get_events(action)
	# The engine gives menus no controller buttons for yes and back.
	for each: Array in [[&"ui_accept", JOY_BUTTON_A], [&"ui_cancel", JOY_BUTTON_B]]:
		var press := InputEventJoypadButton.new()
		press.button_index = each[1]
		press.device = -1
		InputMap.action_add_event(each[0], press)
	load_file()


func load_file() -> void:
	_values = DEFAULTS.duplicate(true)
	var file := ConfigFile.new()
	if file.load(path) == OK:
		for key: String in DEFAULTS:
			var value: Variant = file.get_value("settings", key, DEFAULTS[key])
			if typeof(value) == typeof(DEFAULTS[key]):
				_values[key] = value
	_apply_keys()
	_apply()


func read(key: String) -> Variant:
	return _values[key]


func write(key: String, value: Variant) -> void:
	assert(DEFAULTS.has(key), "Unknown setting: " + key)
	if _values[key] == value:
		return
	_values[key] = value
	var file := ConfigFile.new()
	for each: String in _values:
		file.set_value("settings", each, _values[each])
	var error := file.save(path)
	if error != OK:
		push_error("Settings could not be saved: " + error_string(error))
	if key == "keys":
		_apply_keys()
	_apply()


func quality() -> int:
	var chosen: int = _values["quality"]
	return clampi(chosen, 0, 2) if chosen >= 0 else (1 if OS.has_feature("mobile") else 2)


func _apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(_values["volume"], 0.0001)))
	if TranslationServer.get_locale() != _values["language"]:
		TranslationServer.set_locale(_values["language"])
	var view := get_viewport()
	var level := quality()
	view.scaling_3d_scale = [0.67, 0.85, 1.0][level]
	view.positional_shadow_atlas_size = [1024, 2048, 4096][level]
	changed.emit()


# --- Keys and controller buttons ---------------------------------------------------------------------

func _apply_keys() -> void:
	for action: StringName in _first_events:
		InputMap.action_erase_events(action)
		var mine: Dictionary = _values["keys"].get(String(action), {})
		var done := {}
		for event: InputEvent in _first_events[action]:
			var kind := _kind(event)
			if mine.has(kind) and not done.has(kind):
				event = _event(mine[kind], kind)
			done[kind] = true
			InputMap.action_add_event(action, event)


static func _kind(event: InputEvent) -> String:
	if event is InputEventKey:
		return "key"
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and event.axis >= JOY_AXIS_TRIGGER_LEFT):
		return "pad"
	return "stick"


static func _code(event: InputEvent) -> int:
	if event is InputEventKey:
		return event.physical_keycode if event.physical_keycode else event.keycode
	return event.button_index if event is InputEventJoypadButton else TRIGGER + event.axis


static func _event(code: int, kind: String) -> InputEvent:
	if kind == "key":
		var key := InputEventKey.new()
		key.physical_keycode = code as Key
		return key
	if code >= TRIGGER:
		var trigger := InputEventJoypadMotion.new()
		trigger.axis = (code - TRIGGER) as JoyAxis
		trigger.axis_value = 1.0
		trigger.device = -1
		return trigger
	var button := InputEventJoypadButton.new()
	button.button_index = code as JoyButton
	button.device = -1
	return button


## The first key or controller button of an action. -1 when there is none.
func bound(action: StringName, kind: String) -> int:
	for event in InputMap.action_get_events(action):
		if _kind(event) == kind:
			return _code(event)
	return -1


## Gives an action a new key. If another action had it, the two change places.
## Returns false for a key that cannot be used, such as the one for pause.
func bind(action: StringName, event: InputEvent) -> bool:
	var kind := _kind(event)
	if kind == "stick":
		return false
	var code := _code(event)
	var keys: Dictionary = _values["keys"].duplicate(true)
	for other: StringName in _first_events:
		if other == action or other == &"skip":
			continue
		var place := 0
		for each in InputMap.action_get_events(other):
			if _kind(each) != kind:
				continue
			if _code(each) == code:
				if place > 0 or other not in ACTIONS:
					return false
				keys.get_or_add(String(other), {})[kind] = bound(action, kind)
			place += 1
	keys.get_or_add(String(action), {})[kind] = code
	write("keys", keys)
	return true


func name_of(action: StringName, kind: String) -> String:
	var code := bound(action, kind)
	if code < 0:
		return "-"
	if kind == "key":
		var here := KEY_NONE if DisplayServer.get_name() == "headless" else DisplayServer.keyboard_get_keycode_from_physical(code as Key)
		return OS.get_keycode_string(here if here else code)
	if code >= TRIGGER:
		return "LT" if code == TRIGGER + JOY_AXIS_TRIGGER_LEFT else "RT"
	return {0: "A", 1: "B", 2: "X", 3: "Y", 4: "Back", 6: "Start", 7: "L3", 8: "R3", 9: "LB", 10: "RB",
			11: "↑", 12: "↓", 13: "←", 14: "→"}.get(code, str(code))
