class_name CopyGame
extends Node3D
## Six squares on the ground. The small shadow jumps, and Aran jumps the same way.

signal won(no_mistake: bool)
signal round_done

enum State { WAITING, SHOWING, COPYING, DONE }

const ROUNDS := [3, 4, 5]
const STEP := 1.5

var state := State.WAITING
var turn := 0
var order: Array[int] = []
var done := 0
var mistakes := 0
var friend := GreyMonsters.child_shadow(1.15)

var _squares: Array[MeshInstance3D] = []
var _glow: Array[float] = []
var _was_on_floor := true


func _ready() -> void:
	for i in 6:
		_squares.append(GreyBox.mesh(self, Vector3(1.3, 0.025, 1.5), Vector3(i * STEP, 0.013, 0.3), Color(0.55, 0.58, 0.62), 0.02))
		_glow.append(0.0)
	friend.position = Vector3(2.5 * STEP, 0, -1.4)
	add_child(friend)


func start() -> void:
	if state == State.WAITING:
		_new_round()


func _new_round() -> void:
	order.clear()
	while order.size() < ROUNDS[turn]:
		var next := randi() % 6
		if order.is_empty() or order.back() != next:
			order.append(next)
	_demonstrate()


func _demonstrate() -> void:
	state = State.SHOWING
	done = 0
	await _pause(0.9)
	for number in order:
		if not is_inside_tree():
			return
		var there := Vector3(number * STEP, 0, -1.0)
		var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_property(friend, "position", (friend.position + there) * 0.5 + Vector3(0, 1.1, 0), 0.24)
		tween.tween_property(friend, "position", there, 0.24)
		await tween.finished
		_light(number)
		await _pause(0.35)
	if not is_inside_tree():
		return
	friend.scale.x = -friend.scale.x  # It looks at the boy.
	await _pause(0.3)
	_was_on_floor = true
	state = State.COPYING


func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, true).timeout


func _light(number: int) -> void:
	_glow[number] = 1.0
	Sounds.play(&"clap", -4.0)


func _physics_process(delta: float) -> void:
	for i in 6:
		_glow[i] = maxf(0.0, _glow[i] - 2.2 * delta)
		_squares[i].material_override.emission_energy_multiplier = 0.02 + 0.9 * _glow[i]
	if Game.chapter == null or Game.busy:
		return
	var player := Game.chapter.player
	var landed := player.is_on_floor() and not _was_on_floor
	_was_on_floor = player.is_on_floor()
	if state != State.COPYING or not landed:
		return
	var place := player.global_position - global_position
	var number := roundi(place.x / STEP)
	if number < 0 or number > 5 or absf(place.z - 0.3) > 1.3:
		return
	_light(number)
	if number != order[done]:
		mistakes += 1
		_shake_head()
		return
	done += 1
	if done < order.size():
		return
	turn += 1
	round_done.emit()
	if turn < ROUNDS.size():
		_new_round()
	else:
		state = State.DONE
		clap()
		won.emit(mistakes == 0)


func _shake_head() -> void:
	state = State.SHOWING
	var head: Node3D = friend.get_node("Head")
	var tween := create_tween()
	for i in 6:
		tween.tween_property(head, "position:x", 0.09 if i % 2 == 0 else -0.09, 0.09)
	tween.tween_property(head, "position:x", 0.0, 0.09)
	await tween.finished
	if is_inside_tree():
		_demonstrate()


func clap(times := 8) -> void:
	for i in times:
		for arm: String in ["ArmL", "ArmR"]:
			friend.get_node(arm).rotation.z = 0.0 if arm == "ArmL" else 0.0
		Sounds.play(&"clap", -8.0)
		await _pause(0.13)
		if not is_inside_tree() or not _clapping:
			return
		friend.get_node("ArmL").rotation.z = -0.8
		friend.get_node("ArmR").rotation.z = 0.8
		await _pause(0.13)
		if not is_inside_tree() or not _clapping:
			return


var _clapping := true


## It points behind the boy.
func point(side: float) -> void:
	_clapping = false
	friend.get_node("ArmL").rotation.z = -1.57 if side < 0.0 else -0.2
	friend.get_node("ArmR").rotation.z = 1.57 if side > 0.0 else 0.2
