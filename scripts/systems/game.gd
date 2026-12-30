extends Node
## Autoload "Game". Holds the story's progress, both kinds of checkpoint, and
## what happens when Aran is caught.
##
## `now` is what is happening. `saved` is the last checkpoint. When Aran is
## caught, `now` becomes a copy of `saved`, and the chapter starts again from it.

signal checkpoint_saved(silent: bool)
signal was_caught

const VERSION := 1
const TITLE := "res://scenes/title_screen.tscn"
## A new chapter is added here when it is built.
const CHAPTERS := {
	1: {"scene": "res://levels/chapter_1.tscn", "title": "CHAPTER_1", "help": ""},
	2: {"scene": "res://levels/chapter_2.tscn", "title": "CHAPTER_2", "help": "HELP_PUSH"},
	3: {"scene": "res://levels/chapter_3.tscn", "title": "CHAPTER_3", "help": "HELP_QUIET"},
	4: {"scene": "res://levels/chapter_4.tscn", "title": "CHAPTER_4", "help": "HELP_TORCH"},
	5: {"scene": "res://levels/chapter_5.tscn", "title": "CHAPTER_5", "help": "HELP_CIRCLE"},
	6: {"scene": "res://levels/chapter_6.tscn", "title": "CHAPTER_6", "help": "HELP_LABS"},
	7: {"scene": "res://levels/chapter_7.tscn", "title": "CHAPTER_7", "help": "HELP_BEDS"},
	8: {"scene": "res://levels/chapter_8.tscn", "title": "CHAPTER_8", "help": "HELP_LAMP"},
	9: {"scene": "res://levels/chapter_9.tscn", "title": "CHAPTER_9", "help": "HELP_PHOTO"},
	10: {"scene": "res://levels/chapter_10.tscn", "title": "CHAPTER_10", "help": "HELP_JARS"},
	11: {"scene": "res://levels/chapter_11.tscn", "title": "", "help": ""},  # No name, so nothing is told.
}
const EMPTY := {
	"version": VERSION, "chapter": 1, "place": [], "facing": 1.0, "memory": 0.0,
	"solved": [], "attacks": [], "seen": [], "known": [], "carried": "", "things": {},
	"lights": [], "finished": [],
}
const DARK_SECONDS := 2.4

var path := "user://story.save"
var now := EMPTY.duplicate(true)
var saved := EMPTY.duplicate(true)
var chapter: Chapter
## True while a finished chapter is played again. The main save must not change.
var replaying := false
var opened_backup := false
var busy := false
## Tests put their own small chapter here.
var chapters := CHAPTERS

var _main_save := {}
var _clock := 0.0


func _process(delta: float) -> void:
	_clock += delta / maxf(Engine.time_scale, 0.01)


## Shakes a phone or a controller, if the player wants that.
func vibrate(milliseconds: int, strength: float) -> void:
	if not Settings.read("vibration"):
		return
	Input.vibrate_handheld(milliseconds, strength)
	for pad in Input.get_connected_joypads():
		Input.start_joy_vibration(pad, strength * 0.5, strength, milliseconds / 1000.0)


## The saved story, for the list of chapters.
func saved_story() -> Dictionary:
	return _complete(SaveStore.read(path)["data"])


func has_save() -> bool:
	return not SaveStore.read(path)["data"].is_empty()


func new_story() -> bool:
	replaying = false
	return _begin(EMPTY.duplicate(true), true)


func continue_story() -> bool:
	var found := SaveStore.read(path)
	if found["data"].is_empty():
		return false
	replaying = false
	return _begin(_complete(found["data"]), false)


func replay_chapter(number: int) -> bool:
	var found: Dictionary = SaveStore.read(path)["data"]
	if found.is_empty() or not chapters.has(number):
		return false
	_main_save = _complete(found)
	var data := EMPTY.duplicate(true)
	data["chapter"] = number
	data["lights"] = _main_save["lights"].duplicate()
	replaying = true
	if _begin(data, false):
		return true
	replaying = false
	return false


func _begin(data: Dictionary, write: bool) -> bool:
	if Loader.busy or busy:
		return false
	saved = data
	now = saved.duplicate(true)
	if write:
		_write()
	Hud.set_memory_silently(now["memory"])
	var info: Dictionary = chapters[int(now["chapter"])]
	return Loader.go(info["scene"], info["title"], info["help"])


## A save from an older version of the game may miss new parts.
func _complete(data: Dictionary) -> Dictionary:
	var result := EMPTY.duplicate(true)
	for key: String in data:
		result[key] = data[key]
	result["version"] = VERSION
	if not chapters.has(int(result["chapter"])):
		result["chapter"] = 1
		result["place"] = []
	return result


func to_title() -> bool:
	if busy:
		return false
	Hud.clear()
	return Loader.go(TITLE)


func _write() -> void:
	var data := saved
	if replaying:  # Only new Little Lights reach the main save.
		data = _main_save
		data["lights"] = saved["lights"].duplicate()
	var error := SaveStore.write(path, data)
	if error != OK:
		push_error("The story could not be saved: " + error_string(error))


# --- Checkpoints ------------------------------------------------------------------

func _save_here() -> void:
	if chapter:
		chapter.write_state(now)
	saved = now.duplicate(true)
	_write()


## Just before a horror attack. Nothing on the screen may change.
func silent_checkpoint() -> void:
	_save_here()
	checkpoint_saved.emit(true)


## After every puzzle: slow fade, 2 to 3 seconds of dark, one heartbeat, next place.
## `prepare` runs in the dark, to load or change the next place.
func big_checkpoint(place: Vector3, prepare := Callable()) -> void:
	if busy or Loader.busy or chapter == null:
		return
	busy = true
	var here := chapter
	here.player.control = false
	await Hud.fade_to_dark(1.1)
	if chapter != here:
		busy = false
		return
	var end := _clock + DARK_SECONDS
	here.player.return_to(place)
	if prepare.is_valid():
		await prepare.call()
	here.camera.jump_to_target()
	_save_here()
	checkpoint_saved.emit(false)
	await _real_seconds(0.7)
	Sounds.play(&"heartbeat")
	vibrate(60, 0.3)
	await _real_seconds(maxf(0.0, end - _clock))
	here.player.control = true
	busy = false
	await Hud.fade_from_dark(1.1)


func _real_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


# --- Being caught -------------------------------------------------------------------

## Scream, TV noise, dark, then the last checkpoint. No blood.
func caught() -> void:
	if busy or Loader.busy or chapter == null:
		return
	busy = true
	was_caught.emit()
	Engine.time_scale = 1.0
	chapter.player.control = false
	Hud.clear()
	Sounds.play(&"scream", -4.0)
	vibrate(350, 1.0)
	Hud.show_tv(1.0, 0.0, 0.08)
	await _real_seconds(0.55)
	await _start_again()


## From the pause menu, when something went wrong. No scream.
func back_to_checkpoint() -> void:
	if busy or Loader.busy or chapter == null:
		return
	busy = true
	chapter.player.control = false
	Hud.clear()
	await Hud.fade_to_dark(0.4)
	await _start_again()


func _start_again() -> void:
	Hud.set_dark(true)
	Hud.hide_tv(0.0)
	now = saved.duplicate(true)
	Hud.set_memory_silently(now["memory"])
	get_tree().reload_current_scene()
	await get_tree().scene_changed
	await _real_seconds(0.3)
	busy = false
	await Hud.fade_from_dark(0.5)


## The end of a chapter. The next one starts by itself.
func finish_chapter() -> void:
	if busy or Loader.busy or chapter == null:
		return
	var number := int(now["chapter"])
	if not float(number) in now["finished"] and not number in now["finished"]:
		now["finished"].append(number)
	if replaying:
		if not float(number) in _main_save["finished"] and not number in _main_save["finished"]:
			_main_save["finished"].append(number)
		saved = now.duplicate(true)
		_write()
		replaying = false
		to_title()
		return
	if not chapters.has(number + 1):  # Not built yet. The save stays at the last checkpoint.
		saved["finished"] = now["finished"].duplicate()
		_write()
		to_title()
		return
	var data := now.duplicate(true)
	data["chapter"] = number + 1
	for key: String in ["place", "solved", "attacks", "seen", "things", "carried"]:
		data[key] = EMPTY[key].duplicate() if not EMPTY[key] is String else ""
	Hud.clear()
	_begin(data, true)


# --- Progress -------------------------------------------------------------------------

func remember(value: float, stay := false) -> void:
	if value > now["memory"]:
		Sounds.remember()
	now["memory"] = value
	Hud.show_memory(value, stay)


func learn_name(speaker: StringName) -> void:
	if not String(speaker) in now["known"]:
		now["known"].append(String(speaker))


## Puzzle 42 calls Aran "Boy" again.
func forget_name(speaker: StringName) -> void:
	now["known"].erase(String(speaker))


func mark(list: String, id: String) -> void:
	if not id in now[list]:
		now[list].append(id)


func is_marked(list: String, id: String) -> bool:
	return id in now[list]


## True when this puzzle or attack is behind him. Empty means nothing is needed.
func is_finished(id: String) -> bool:
	return id == "" or id in now["solved"] or id in now["attacks"]


## A found light is kept even if Aran is caught a moment later.
func find_light(id: String) -> void:
	if id in now["lights"]:
		return
	now["lights"].append(id)
	saved["lights"] = now["lights"].duplicate()
	_write()
