class_name FallingStones
extends Node3D
## Stones fall on the road near Aran. A light ring on the ground shows where,
## more than a second before.

const WARNING := 1.35
const NEAR := 0.75

@export var every := 4.2

var active := false
## Where a stone comes down now.
var places: Array[float] = []
var _left := 3.0
var _side := 1.0


func _physics_process(delta: float) -> void:
	if not active or Game.chapter == null or Game.busy or Loader.busy or not Game.chapter.player.control:
		return
	_left -= delta
	if _left <= 0.0:
		_left = every
		_side = -_side
		var player := Game.chapter.player
		_fall(player.global_position.x + player.velocity.x * 0.7 + 0.3 * _side)


func _fall(x: float) -> void:
	var ring := GreyBox.mesh(self, Vector3(1.5, 0.02, 1.5), Vector3.ZERO, Color(0.75, 0.6, 0.35), 0.7)
	ring.global_position = Vector3(x, global_position.y + 0.02, 0.3)
	ring.rotation.y = PI * 0.25
	var stone := GreyBox.mesh(self, Vector3(1.1, 1.0, 1.1), Vector3.ZERO, Color(0.42, 0.41, 0.39), 0.08)
	stone.global_position = Vector3(x, global_position.y + 12.0, 0.3)
	Sounds.play(&"scratch", -12.0)
	places.append(x)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_interval(WARNING - 0.45)
	tween.tween_property(stone, "global_position:y", global_position.y + 0.5, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func():
		Sounds.play(&"thump", 0.0)
		places.erase(x)
		var player := Game.chapter.player if Game.chapter else null
		if active and player and player.control and player.danger == 0.0 and absf(player.global_position.x - x) < NEAR:
			Game.caught())
	tween.tween_property(stone, "scale", Vector3.ONE * 0.05, 0.5)
	tween.tween_callback(stone.queue_free)
	tween.tween_callback(ring.queue_free)
