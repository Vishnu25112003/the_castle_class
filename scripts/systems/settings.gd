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
	"more_time": false,
}

var path := "user://settings.cfg"
var _values := DEFAULTS.duplicate()


func _ready() -> void:
	load_file()


func load_file() -> void:
	_values = DEFAULTS.duplicate()
	var file := ConfigFile.new()
	if file.load(path) == OK:
		for key: String in DEFAULTS:
			var value: Variant = file.get_value("settings", key, DEFAULTS[key])
			if typeof(value) == typeof(DEFAULTS[key]):
				_values[key] = value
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
	_apply()


func _apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(_values["volume"], 0.0001)))
	changed.emit()
