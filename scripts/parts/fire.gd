class_name Fire
extends Node3D
## A small fire in an iron basket. The flames move all the time.

var _flames: Array[MeshInstance3D] = []
var _time := randf() * 9.0


func _ready() -> void:
	var iron := Color(0.14, 0.15, 0.17)
	for i in 8:
		var angle := TAU * i / 8.0
		var side := Vector3(cos(angle), 0, sin(angle))
		SchoolThings.round_bar(self, side * 0.22 + Vector3(0, 0.12, 0), side * 0.4 + Vector3(0, 0.68, 0), 0.025, iron)
	SchoolThings.round_bar(self, Vector3.ZERO, Vector3(0, 0.16, 0), 0.3, iron, 0.24)
	SmallThings._ring(self, Vector3(0, 0.66, 0), 0.4, 0.03, iron)
	for i in 3:
		SchoolThings.round_bar(self, Vector3(-0.28, 0.42, 0.1 * (i - 1)), Vector3(0.28, 0.5, -0.12 * (i - 1)), 0.06, Color(0.13, 0.07, 0.04), -1.0, 0.1)
	for i in 5:
		var flame := SchoolThings.round_bar(self, Vector3(0, 0.0, 0), Vector3(0, 0.75 - 0.08 * i, 0), 0.17 - 0.015 * i,
				[Color(1.0, 0.36, 0.08), Color(1.0, 0.55, 0.12), Color(1.0, 0.8, 0.35)][i % 3], 0.0, 2.0)
		flame.position += Vector3(0.13 * cos(i * 2.5), 0.45, 0.13 * sin(i * 2.5))
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_flames.append(flame)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	for i in _flames.size():
		_flames[i].scale.y = 0.85 + 0.25 * sin(_time * (5.0 + i) + i * 1.9)
		_flames[i].rotation = Vector3(0.13 * sin(_time * 3.1 + i), 0, 0.16 * sin(_time * (3.7 + 0.4 * i) + i * 2.0))
