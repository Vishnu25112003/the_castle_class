class_name FollowingBooks
extends Node3D
## Books that move out a little, one after another, following his steps.
## When he stops, they stop.

@export var length := 9.0

var active := true

var _books: Array[MeshInstance3D] = []
var _out: Array[float] = []


func _ready() -> void:
	for i in int(length / 0.36):
		var height := 1.7 + 0.35 * sin(i * 2.7)
		_books.append(GreyBox.mesh(self, Vector3(0.33, height, 0.8), Vector3(i * 0.36, height * 0.5, 0),
				Color.from_hsv(fposmod(i * 0.21, 1.0), 0.35, 0.3)))
		_out.append(0.0)


func _physics_process(delta: float) -> void:
	if not active or Game.chapter == null:
		return
	var player := Game.chapter.player
	if absf(player.velocity.x) < 0.3:
		return
	for i in _books.size():
		var behind := (player.global_position.x - _books[i].global_position.x) * player.facing
		var goal := 0.4 if behind > -0.2 and behind < 1.5 else 0.0
		_out[i] = move_toward(_out[i], goal, 1.6 * delta)
		_books[i].position.z = _out[i]


## The hands break through.
func burst() -> void:
	active = false
	for i in _books.size():
		var tween := _books[i].create_tween()
		tween.tween_property(_books[i], "position", _books[i].position + Vector3(randf_range(-0.5, 0.5), -3.0, 1.6), 0.6)
		tween.tween_callback(_books[i].hide)
