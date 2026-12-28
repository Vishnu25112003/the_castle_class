class_name GiantShoes
extends Node3D
## Heavy shoes that come running after too much noise. We never see who wears them.

signal left

enum State { AWAY, COMING, SEARCHING, LEAVING }

const COMING_SECONDS := 4.2
const SEARCH_SECONDS := 3.5

var state := State.AWAY

var _time := 0.0
var _next_step := 0.0
var _from := 0.0
var _visual := GreyMonsters.shoes()


func _ready() -> void:
	_visual.visible = false
	add_child(_visual)


func come(from_x: float) -> void:
	if state != State.AWAY:
		return
	_from = from_x
	_enter(State.COMING)


func _enter(next: State) -> void:
	state = next
	_time = 0.0
	_next_step = 0.0


func _physics_process(delta: float) -> void:
	if state == State.AWAY or Game.busy or Game.chapter == null:
		return
	var player := Game.chapter.player
	_time += delta
	_next_step -= delta
	if _next_step <= 0.0:
		_next_step = 0.42 if state != State.SEARCHING else 1.1
		var near := _time / COMING_SECONDS if state == State.COMING else 1.0
		Sounds.play(&"step", lerpf(-18.0, 2.0, minf(near, 1.0)))
	var goal := player.global_position.x - 1.2 * signf(player.global_position.x - _from)
	match state:
		State.COMING:
			var part := clampf((_time - COMING_SECONDS * 0.45) / (COMING_SECONDS * 0.55), 0.0, 1.0)
			_visual.visible = part > 0.0
			_visual.global_position = Vector3(lerpf(_from, goal, part), global_position.y, -0.3)
			_visual.rotation.y = 0.0 if goal > _from else PI
			_stamp()
			if part >= 1.0:
				_enter(State.SEARCHING)
		State.SEARCHING:
			_stamp()
			if not player.hidden:
				Game.caught()
			elif _time > SEARCH_SECONDS:
				_enter(State.LEAVING)
		State.LEAVING:
			_stamp()
			_visual.global_position.x = move_toward(_visual.global_position.x, _from, 9.0 * delta)
			# Coming out too early is still dangerous.
			if not player.hidden and absf(player.global_position.x - _visual.global_position.x) < 3.0:
				Game.caught()
			if absf(_visual.global_position.x - _from) < 0.5:
				_visual.visible = false
				_enter(State.AWAY)
				left.emit()


func _stamp() -> void:
	var beat := _time * 7.5 if state != State.SEARCHING else _time * 2.8
	_visual.get_node("Foot0").position.y = maxf(0.0, sin(beat)) * 0.8
	_visual.get_node("Foot1").position.y = maxf(0.0, -sin(beat)) * 0.8
