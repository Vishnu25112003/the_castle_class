class_name NoisyFloor
extends Node3D
## Boards that make loud noise. After three noises something comes running.
## Lights along the edge show the count, for players who cannot hear it.

signal too_loud
signal noise(count: int)

const STEP := 1.15
const LIMIT := 3

@export var length := 20.0
@export var depth := 5.0
## Old boards can be louder: fewer noises, and something happens.
@export var limit := LIMIT

var count := 0
var active := true

var _walked := 0.0
var _last := Vector3.INF
var _was_on_floor := true
var _signs: Array[MeshInstance3D] = []


func _ready() -> void:
	for i in int(length / 1.0):
		GreyBox.mesh(self, Vector3(0.9, 0.03, depth), Vector3(0.5 + i, 0.012, 0),
				Color(0.32, 0.27, 0.23) if i % 2 else Color(0.28, 0.24, 0.2))
	for i in LIMIT:
		_signs.append(GreyBox.mesh(self, Vector3(0.3, 0.3, 0.05), Vector3.ZERO, Color(0.9, 0.3, 0.12), 0.0))
		_signs[i].visible = false


func is_on(place: Vector3) -> bool:
	return place.x > global_position.x and place.x < global_position.x + length \
			and absf(place.y - global_position.y) < 0.5


func _physics_process(_delta: float) -> void:
	if not active or Game.chapter == null or Game.busy:
		return
	var player := Game.chapter.player
	var place := player.global_position
	var landed := player.is_on_floor() and not _was_on_floor
	_was_on_floor = player.is_on_floor()
	for i in LIMIT:
		_signs[i].global_position = place + Vector3((i - 1) * 0.4, 2.2, 0.0)
		_signs[i].visible = i < count and is_on(place)
	if not player.is_on_floor() or not is_on(place) or player.state == Player.State.HELD or on_mat(place):
		_last = place
		return
	if _last != Vector3.INF and _last.distance_to(place) < 0.5:  # Not a step out of a locker.
		_walked += Vector2(place.x - _last.x, place.z - _last.z).length()
	_last = place
	if _walked >= STEP or landed:
		_walked = 0.0
		count += 1
		Sounds.play(&"board", -4.0)
		noise.emit(count)
		if count >= limit:
			too_loud.emit()


func on_mat(place: Vector3) -> bool:
	for mat in get_tree().get_nodes_in_group("mats"):
		if mat.is_under(place):
			return true
	return false


func quiet() -> void:
	count = 0
	_walked = 0.0
