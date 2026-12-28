class_name PictureOff
extends Control
## The picture becomes a line, then a small white point, and disappears, like an
## old TV turning off.

signal finished

const SECONDS := 1.9

var _time := 0.0
var _done := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _time > SECONDS and not _done:
		_done = true
		finished.emit()


func _draw() -> void:
	var flat := smoothstep(0.0, 0.32, _time)
	var narrow := smoothstep(0.34, 0.72, _time)
	var tall := maxf(size.y * (1.0 - flat), 7.0)
	var wide := maxf(size.x * (1.0 - narrow), 9.0)
	var hole := Rect2((size - Vector2(wide, tall)) * 0.5, Vector2(wide, tall))
	draw_rect(Rect2(0, 0, size.x, hole.position.y), Color.BLACK)
	draw_rect(Rect2(0, hole.end.y, size.x, size.y - hole.end.y), Color.BLACK)
	draw_rect(Rect2(0, 0, hole.position.x, size.y), Color.BLACK)
	draw_rect(Rect2(hole.end.x, 0, size.x - hole.end.x, size.y), Color.BLACK)
	var left := 1.0 - smoothstep(1.0, 1.6, _time)
	draw_rect(hole, Color.BLACK if narrow >= 1.0 else Color(1, 1, 1, flat))
	if narrow >= 1.0:
		draw_circle(size * 0.5, 16.0 * left, Color(1, 1, 1, 0.12 * left))
		draw_circle(size * 0.5, 5.0 * left, Color(1, 1, 1, left))
