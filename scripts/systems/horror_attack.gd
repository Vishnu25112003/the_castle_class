class_name HorrorAttack
extends Area3D
## One shared part for all 30 attacks.
## Calm, warning, scream, half the screen filled, jump back or be caught, then it leaves.

signal warned
signal screamed
signal escaped

enum From { FRONT, BEHIND, ABOVE, AWAY, SIDE, BELOW }
enum Ending { RUNS_AWAY, DISAPPEARS, BREAKS, RISES, FALLS }
enum Jump { BACK, SIDE }
enum State { WAITING, WARNING, READY, ATTACKING, LEAVING, DONE }

## Who comes in each of the 30 attacks. Each one always has the same warning and scream.
const WHO := {1: "beast", 2: "hands", 3: "zombie", 4: "spider", 5: "hands", 6: "spider", 7: "beast", 8: "doll", 9: "zombie",
	10: "ghost", 11: "giant", 12: "ghost", 13: "beast", 14: "zombie", 15: "bone", 16: "ghost", 17: "doll", 18: "zombie", 19: "ghost",
	20: "beast", 21: "beast", 22: "spider", 23: "giant", 24: "hands", 25: "doll", 26: "beast", 27: "doll", 28: "giant", 29: "bone", 30: "beast"}

const MORE_TIME := 1.6
const START_DISTANCE := 7.0
const SLOW := 0.3
## Makes the attacker fill about half of the screen.
const SCREEN_SCALE := 1.4

@export var id := ""
@export var chapter_number := 1
@export var size := Vector3(1.0, 4.0, 4.0)
@export var warning_seconds := 1.6
@export var from := From.FRONT
@export var ending := Ending.RUNS_AWAY
## 1 or -1 when it always comes from one side, such as out of a hole. 0 follows his face.
@export var fixed_side := 0.0
## The Spider's warning: a thin white thread falls beside him.
@export var thread := false
## The jumps the player must make, in order. Attack 21 has two, and Attack 30 three.
@export var jumps: Array[Jump] = [Jump.BACK]
## A puzzle or attack that must be finished first.
@export var needs := ""
## Only for Attack 1: slow time, and "JUMP BACK!" on the screen.
@export var teaches := false
## While this returns true the attack waits, such as for a lamp to be opened.
var waits_for := Callable()

var state := State.WAITING
var warning_sound: StringName = &"scratch"
var scream_sound: StringName = &"scream"
## The horror character. Hidden until it attacks. Tests use a plain block.
var visual: Node3D

var _time := 0.0
var _window := 0.0
var _jump := 0
var _natural_size := Vector3.ONE
var _start := Vector3.ZERO
var _side := 1.0
var _player: Player
var _unsaved := false
var _warning := AudioStreamPlayer3D.new()


static func reaction_seconds(in_chapter: int) -> float:
	var seconds := 1.0
	if in_chapter <= 5:
		seconds = 1.5
	elif in_chapter <= 7:
		seconds = 1.2
	return seconds * (MORE_TIME if Settings.read("more_time") else 1.0)


func _ready() -> void:
	# After the player, so a jump on the last moment still counts.
	process_physics_priority = 10
	collision_layer = 0
	collision_mask = Layers.PLAYER
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = size.y * 0.5
	add_child(collider)
	if visual == null:
		visual = make_test_monster()
	visual.visible = false
	_natural_size = visual.scale
	add_child(visual)
	visual.top_level = true
	_choose_sounds()
	_warning.stream = Sounds.stream(warning_sound)
	_warning.bus = &"Effects"
	add_child(_warning)
	if Game.is_marked("attacks", id):
		state = State.DONE


func _choose_sounds() -> void:
	var who: String = WHO.get(id.get_slice("_a", 1).to_int(), "beast")
	if who != "beast":
		warning_sound = &"toy" if who == "doll" else StringName(who + "_warning")
		scream_sound = StringName(who + "_scream")


## A plain dark block with a white face and no eyes.
static func make_test_monster() -> Node3D:
	var monster := Node3D.new()
	GreyBox.mesh(monster, Vector3(1.5, 2.4, 1.3), Vector3.ZERO, Color(0.02, 0.02, 0.03))
	GreyBox.mesh(monster, Vector3(0.12, 1.3, 1.0), Vector3(0.78, 0.35, 0.0), Color(0.9, 0.9, 0.88), 0.35)
	GreyBox.mesh(monster, Vector3(0.14, 0.22, 0.8), Vector3(0.8, -0.05, 0.0), Color(0.03, 0.0, 0.0))
	return monster


func _physics_process(delta: float) -> void:
	_time += delta
	match state:
		State.WAITING:
			if not Game.busy and not Loader.busy and Game.is_finished(needs):
				for body in get_overlapping_bodies():
					if body is Player and body.control:
						_begin(body)
						break
		State.WARNING:
			# The warning is that the sound stops.
			if _time >= warning_seconds * 0.6 and _warning.playing:
				_warning.stop()
				if Settings.read("sound_words"):
					Hud.show_sound("SOUND_" + String(WHO.get(id.get_slice("_a", 1).to_int(), "beast")).to_upper())
			if _time >= warning_seconds:
				_enter(State.READY)
		State.READY:
			# Only fair when he can jump: standing, not climbing or falling.
			if _player.can_jump_back() and not (waits_for.is_valid() and waits_for.call()):
				_attack()
		State.ATTACKING:
			_attacking()
		State.DONE:
			_save_after()


## The same attack must not frighten him twice, so it is saved when he stands
## safely again. If he is already busy with something else, nothing is saved.
func _save_after() -> void:
	if not _unsaved:
		return
	if _time > 2.0 or Game.busy or Loader.busy:
		_unsaved = false
	elif _player.can_jump_back() and _player.control and _player.carried == null:
		_unsaved = false
		Game.silent_checkpoint()


func _enter(next: State) -> void:
	state = next
	_time = 0.0


func _begin(player: Player) -> void:
	_player = player
	Game.silent_checkpoint()
	Sounds.start_silence()
	_warning.play()
	if thread:
		_drop_thread()
	_enter(State.WARNING)
	warned.emit()


func _drop_thread() -> void:
	var line := GreyBox.mesh(self, Vector3(0.015, 7.0, 0.015), Vector3.ZERO, Color(0.9, 0.92, 1.0), 0.7)
	line.top_level = true
	var place := _player.global_position + Vector3(_player.facing * 0.35, 9.0, 0.1)
	line.global_position = place
	var tween := line.create_tween()
	tween.tween_property(line, "global_position:y", place.y - 4.2, warning_seconds * 0.7)
	tween.tween_interval(2.5)
	tween.tween_callback(line.queue_free)


func _attack() -> void:
	if _jump == 0:
		_side = _player.facing
		if from == From.BEHIND:
			_side = -_side
		if fixed_side != 0.0:
			_side = fixed_side
		_player.jumped_back.connect(_on_jumped)
	_player.danger = _side
	var feet := _player.global_position
	match from:
		From.FRONT, From.BEHIND:
			_start = feet + Vector3(_side * START_DISTANCE, 1.4, 0.0)
		From.ABOVE:
			_start = feet + Vector3(_side * 1.5, START_DISTANCE, 0.0)
		From.SIDE:  # Down the shelf.
			_start = feet + Vector3(_side * 3.0, 6.0, -4.0)
		From.BELOW:
			_start = feet + Vector3(_side * 2.2, -START_DISTANCE, 0.0)
		From.AWAY:
			_start = feet + Vector3(_side * 2.0, 1.4, -START_DISTANCE)
	visual.global_position = _start
	# Its face looks at Aran, and a little at us.
	visual.rotation.y = PI + 0.7 if _side > 0.0 else -0.7
	visual.scale = _natural_size * SCREEN_SCALE
	visual.reset_physics_interpolation()
	visual.visible = true
	_window = reaction_seconds(chapter_number)
	if teaches:
		Engine.time_scale = SLOW
		Hud.show_prompt("JUMP_BACK")
	Sounds.play(scream_sound, -3.0)
	Game.vibrate(220, 0.8)
	Game.chapter.camera.rush = 1.0
	_enter(State.ATTACKING)
	screamed.emit()


func _attacking() -> void:
	# It comes very near in the first moment, then reaches for him.
	var near := _player.global_position + Vector3(_side * 1.75, 1.5, 0.55)
	var part := clampf(_time / _window, 0.0, 1.0)
	visual.global_position = _start.lerp(near, 1.0 - pow(1.0 - part, 5.0))
	if _time > _window + 0.001:
		_stop()
		visual.global_position = near
		Game.caught()


func _on_jumped(direction: Vector3) -> void:
	if state != State.ATTACKING:
		return
	var sideways := absf(direction.z) > 0.5
	if jumps[_jump] == Jump.SIDE and not sideways:
		return  # Jumping back is not enough this time. The time still runs.
	_jump += 1
	if _jump < jumps.size():
		_attack()  # It turns and comes again at once.
		return
	_stop()
	Game.mark("attacks", id)
	_unsaved = true
	_player.shake()
	escaped.emit()
	_leave()


func _stop() -> void:
	Engine.time_scale = 1.0
	Hud.hide_prompt()
	if Game.chapter:
		Game.chapter.camera.rush = 0.0
	if _player.jumped_back.is_connected(_on_jumped):
		_player.jumped_back.disconnect(_on_jumped)
	_player.danger = 0.0
	_enter(State.LEAVING)


func _leave() -> void:
	var hit := _player.global_position + Vector3(0.0, 0.9, 0.0)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(visual, "global_position", hit, 0.14)
	match ending:
		Ending.RUNS_AWAY:
			tween.tween_interval(0.5)
			tween.tween_property(visual, "global_position", hit + Vector3(_side * 14.0, 0.5, -1.5), 0.8)
		Ending.RISES:  # Back up on its thread.
			tween.tween_interval(0.4)
			tween.tween_property(visual, "global_position", hit + Vector3(_side * 1.5, 13.0, 0.0), 0.7)
		Ending.FALLS:
			tween.tween_interval(0.25)
			tween.tween_property(visual, "global_position", hit + Vector3(_side * 2.4, -14.0, 0.0), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		Ending.DISAPPEARS:
			tween.tween_property(visual, "scale", Vector3(0.02, 1.4, 0.02), 0.25)
		Ending.BREAKS:
			tween.tween_callback(_break_apart)
	tween.tween_callback(func():
		visual.visible = false
		Sounds.end_silence()
		_enter(State.DONE))


func _break_apart() -> void:
	visual.visible = false
	for i in 14:
		var piece := GreyBox.mesh(self, Vector3.ONE * randf_range(0.1, 0.3), Vector3.ZERO, Color(0.5, 0.5, 0.48))
		piece.top_level = true
		piece.global_position = visual.global_position + Vector3(randf_range(-0.6, 0.6), randf_range(-0.6, 0.9), randf_range(-0.5, 0.5))
		var fall := piece.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		var floor_y := _player.global_position.y + 0.08
		fall.tween_property(piece, "global_position",
				Vector3(piece.global_position.x * 1.0 + randf_range(-0.8, 0.8), floor_y, piece.global_position.z), 0.45)
		fall.tween_interval(1.2)
		fall.tween_property(piece, "scale", Vector3.ONE * 0.01, 0.5)
		fall.tween_callback(piece.queue_free)


func _exit_tree() -> void:
	if state not in [State.WAITING, State.DONE]:
		Sounds.end_silence()
	if state == State.ATTACKING:
		Engine.time_scale = 1.0
		Hud.hide_prompt()
