class_name Puzzle
extends Node3D
## Base of every puzzle: start, solved, reset and saved states, and the clue
## that comes after 5 minutes without progress.

signal solved
signal was_reset

enum State { WAITING, ACTIVE, SOLVED }

const CLUE_SECONDS := 300.0

@export var id := ""
@export var clue := ""
## Where Aran stands after the big checkpoint.
@export var next_place := Vector3.ZERO

var state := State.WAITING

var _stuck := 0.0


func start() -> void:
	if state == State.WAITING:
		state = State.ACTIVE
		_stuck = 0.0


## Call this whenever the player does something useful.
func progress() -> void:
	_stuck = 0.0


func _physics_process(delta: float) -> void:
	if state != State.ACTIVE or Game.busy or Game.chapter == null or Game.chapter.story.playing:
		return
	_stuck += delta
	if _stuck >= CLUE_SECONDS:
		_stuck = 0.0
		if clue:
			Game.chapter.story.whisper(clue)


## Puts the puzzle back to its beginning. Each puzzle also moves its own things.
func reset() -> void:
	if state == State.SOLVED:
		return
	state = State.WAITING
	_stuck = 0.0
	_on_reset()
	was_reset.emit()


func solve() -> void:
	if state == State.SOLVED:
		return
	state = State.SOLVED
	Game.mark("solved", id)
	_show_solved()
	Sounds.play(&"solved", -8.0)
	solved.emit()
	await Game.big_checkpoint(next_place, _prepare_next)


## The puzzle was solved before this checkpoint. Show it finished, with no sound.
func restore() -> void:
	state = State.SOLVED
	_show_solved()


## Each puzzle opens its door here. It must give the same result every time.
func _show_solved() -> void:
	pass


## Runs in the dark before the checkpoint is saved, such as putting the key in his hands.
func _prepare_next() -> void:
	pass


func _on_reset() -> void:
	pass
