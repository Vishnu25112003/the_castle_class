class_name LastJump
extends HorrorAttack
## Attack 30. It jumps twice, and Aran jumps back twice. Then the wall is behind
## him: the watch ticks, light falls on the empty place beside him, and he must
## jump to the side. The beast flies into the wall of noise.

const HINT_SECONDS := 3.4

var wall_x := 0.0

var _hint := -1.0
var _lamp := SpotLight3D.new()
var _line := 0.0


func _ready() -> void:
	jumps = [Jump.BACK, Jump.BACK, Jump.SIDE]
	fixed_side = 1.0
	super()
	_lamp.light_color = Color(1.0, 0.9, 0.65)
	_lamp.light_energy = 9.0
	_lamp.spot_range = 9.0
	_lamp.spot_angle = 9.0
	_lamp.rotation.x = -PI * 0.5
	_lamp.top_level = true
	_lamp.visible = false
	add_child(_lamp)


## The side with more room.
func free_side() -> float:
	return -1.0 if _player.global_position.z > 0.0 else 1.0


func _attack() -> void:
	if _jump == 2 and _hint < 0.0:
		_hint = 0.0
		_player.danger = 0.0
		Game.chapter.camera.rush = 0.0
		visual.create_tween().tween_property(visual, "global_position", _player.global_position + Vector3(5.0, 1.4, 0), 0.6)
		waits_for = func(): return _hint < HINT_SECONDS
		Game.chapter.story.whisper("C10_A30_ARAN")
		_enter(State.READY)
		return
	_line = _player.global_position.z
	super()


func _physics_process(delta: float) -> void:
	if _hint >= 0.0 and state in [State.READY, State.ATTACKING]:
		_hint += delta
		_player.watch.strength = 1.0
		_lamp.visible = true
		if state == State.READY:
			_lamp.global_position = _player.global_position + Vector3(0, 7.0, 1.6 * free_side())
	else:
		_lamp.visible = false
	super(delta)


func _leave() -> void:
	var goal := Vector3(wall_x + 0.4, _player.global_position.y + 1.3, _line)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(visual, "global_position", goal, 0.3)
	tween.tween_callback(func(): Sounds.play(&"thump", 4.0))
	tween.tween_callback(_break_apart)
	tween.tween_callback(func(): _enter(State.DONE))
