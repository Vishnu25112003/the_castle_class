class_name Living
extends Node3D
## A body whose parts move a little all the time: breath, fingers, legs and jaws.

var _parts: Array[Array] = []
var _time := randf() * 9.0


func _ready() -> void:
	Joiner.join(self)


## `turn` is how far it turns on each axis, and `speed` is how fast.
func moves(part: Node3D, turn: Vector3, speed: float, shift := 0.0) -> void:
	_parts.append([part, part.rotation, turn, speed, shift])


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	for part in _parts:
		part[0].rotation = part[1] + part[2] * sin(_time * part[3] + part[4])
