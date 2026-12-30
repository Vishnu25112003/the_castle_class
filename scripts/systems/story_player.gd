class_name StoryPlayer
extends Node
## Plays a story scene from a list of steps. Skipping still does every step that
## changes the story, so a skipped scene and a watched scene end the same.
##
## Steps:
##   {"say": "LINE_KEY", "by": &"aran", "pause": 1.0}   the pause comes before the words
##   {"wait": 2.0}
##   {"walk": true}                                     the player can or cannot walk
##   {"close": 1.0}                                     camera: 0 far, 1 near the face
##   {"eye": 1.0}                                       camera: very close to his eyes
##   {"tv": 0.8, "clarity": 0.1, "time": 2.0, "picture": texture}
##   {"memory": 0.5}
##   {"learn": &"aran"}
##   {"feel": &"sad", "tears": true}                    his face, until the next one or the end of the scene
##   {"feel": &"sad", "of": &"kael"}                    the face of somebody else
##   {"do": Callable}                                   always runs, also when skipped

signal finished(skipped: bool)

var playing := false
var skipped := false

var _step_done := false
var _whispers := 0
var _felt := {}


func _ready() -> void:
	Hud.skip_pressed.connect(skip)


func _exit_tree() -> void:
	if playing:
		Hud.clear()


func skip() -> void:
	if playing:
		skipped = true


func play(id: String, steps: Array) -> void:
	if playing or Game.is_marked("seen", id):
		return
	playing = true
	skipped = false
	var chapter := Game.chapter
	chapter.player.control = false
	Hud.allow_skip(true)
	for step: Dictionary in steps:
		await _do(step, chapter)
		if not is_inside_tree():
			return
	Hud.hide_words()
	Hud.hide_tv()
	Hud.allow_skip(false)
	Sounds.stop_speaking()
	for who: StringName in _felt.keys():
		_feel(chapter, who, &"" if who == &"aran" else &"calm", false)
	_felt.clear()
	chapter.camera.close = 0.0
	chapter.camera.eye = 0.0
	chapter.player.control = true
	Game.mark("seen", id)
	playing = false
	finished.emit(skipped)


## A short line during play, such as a clue. It never stops the player.
func whisper(line: String, by: StringName = &"aran") -> void:
	if playing:
		return
	Hud.show_words(Speakers.label(by, Game.now["known"]), line)
	_whispers += 1
	var mine := _whispers
	var seconds := _length(line)
	await get_tree().create_timer(seconds, false).timeout
	if is_inside_tree() and not playing and mine == _whispers:  # A newer line stays.
		Hud.hide_words()


func _do(step: Dictionary, chapter: Chapter) -> void:
	if step.has("walk"):
		chapter.player.control = step["walk"]
	elif step.has("close"):
		chapter.camera.close = step["close"]
	elif step.has("eye"):
		chapter.camera.eye = step["eye"]
	elif step.has("memory"):
		Game.remember(step["memory"], step.get("stay", false))
	elif step.has("learn"):
		Game.learn_name(step["learn"])
	elif step.has("feel"):
		_feel(chapter, step.get("of", &"aran"), step["feel"], step.get("tears", false))
	elif step.has("do"):
		await step["do"].call()
	elif skipped:
		return
	elif step.has("say"):
		await _wait(step.get("pause", 1.0))
		if skipped:
			return
		Hud.show_words(Speakers.label(step["by"], Game.now["known"]), step["say"])
		var seconds := _length(step["say"])
		get_tree().call_group("face_" + step["by"], &"talk", seconds)
		if "Arjun" in tr(step["say"]):
			get_tree().call_group(&"face_kael", &"tremble", 1.8)
		await _wait(seconds)
		Hud.hide_words()
	elif step.has("tv"):
		Hud.show_tv(step["tv"], step.get("clarity", 0.0), 0.3, step.get("picture"))
		await _wait(step.get("time", 2.0))
		Hud.hide_tv()
	elif step.has("wait"):
		await _wait(step["wait"])


func _feel(chapter: Chapter, who: StringName, what: StringName, tears: bool) -> void:
	_felt[who] = true
	if who == &"aran":
		chapter.player.model.feeling = what
		chapter.player.model.face.tears = tears
		return
	for face: Face in get_tree().get_nodes_in_group("face_" + who):
		face.feeling = what
		face.tears = tears


## The recorded voice decides the time. Without one, there is time to read slowly.
func _length(line: String) -> float:
	var voice := Sounds.speak(line)
	return voice + 0.3 if voice > 0.0 else 1.4 + tr(line).length() * 0.055


func _wait(seconds: float) -> void:
	var left := seconds
	while left > 0.0 and not skipped and is_inside_tree():
		await get_tree().physics_frame
		if is_inside_tree():
			left -= get_physics_process_delta_time()
