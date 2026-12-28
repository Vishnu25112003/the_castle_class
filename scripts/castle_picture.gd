class_name CastlePicture
extends Control
## The picture behind the title: the castle school at night. One small window is lit.

const FAR := Color(0.035, 0.05, 0.095)
const NEAR := Color(0.012, 0.017, 0.034)

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	if not Settings.read("less_motion"):
		_time += delta
		queue_redraw()


func _draw() -> void:
	var sky := [Color(0.008, 0.012, 0.028), Color(0.05, 0.075, 0.14)]
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
			PackedColorArray([sky[0], sky[0], sky[1], sky[1]]))
	var moon := Vector2(size.x * 0.79, size.y * 0.2)
	for i in range(14, 0, -1):
		draw_circle(moon, 34.0 + i * 15.0, Color(0.55, 0.68, 1.0, 0.009))
	draw_circle(moon, 34.0, Color(0.72, 0.8, 0.95, 0.85))
	_castle(0.86, 0.8, FAR, 3)
	_mist(0.8, 0.05)
	_castle(1.0, 1.0, NEAR, 0)
	# The one warm window. It breathes slowly, like a candle.
	var window := Vector2(size.x * 0.196, size.y * 0.7)
	var candle := 0.82 + 0.1 * sin(_time * 1.7) + 0.05 * sin(_time * 5.3)
	for i in range(9, 0, -1):
		draw_circle(window + Vector2(6, 10), 7.0 * i, Color(Style.WARM, 0.014 * candle))
	draw_rect(Rect2(window, Vector2(12, 20)), Color(Style.WARM, candle))
	draw_rect(Rect2(window + Vector2(5, 0), Vector2(2, 20)), NEAR)
	_mist(0.93, 0.07)


## Towers with pointed roofs on both sides. The middle stays empty for the words.
func _castle(ground: float, scale_by: float, color: Color, shift: int) -> void:
	var base := size.y * ground
	draw_rect(Rect2(0, base - size.y * 0.1 * scale_by, size.x, size.y), color)
	for i in 11:
		var part := i / 10.0
		var away := absf(part - 0.5) * 2.0
		var wide := size.x * (0.05 + 0.025 * ((i * 7 + shift) % 3)) * scale_by
		var high := size.y * scale_by * (0.08 + 0.5 * away * away + 0.09 * ((i * 5 + shift) % 4) * away)
		var x := size.x * part - wide * 0.5
		draw_rect(Rect2(x, base - high, wide, high + 4), color)
		if (i + shift) % 3 == 1:
			for k in 4:  # Stone teeth.
				draw_rect(Rect2(x + k * wide / 3.5, base - high - 14 * scale_by, wide / 7.0, 16 * scale_by), color)
		else:
			draw_colored_polygon(PackedVector2Array([Vector2(x - wide * 0.12, base - high + 1), Vector2(x + wide * 1.12, base - high + 1),
					Vector2(x + wide * 0.5, base - high - wide * 1.25)]), color)


func _mist(height: float, alpha: float) -> void:
	for i in 5:
		var x := fposmod(i * 0.27 + _time * 0.006 * (1 + i % 2), 1.4) - 0.2
		var middle := Vector2(size.x * x, size.y * height + 18.0 * sin(i * 2.1))
		var wide := size.x * 0.3
		var clear := Color(0.4, 0.5, 0.75, 0.0)
		for side: float in [-1.0, 1.0]:
			draw_polygon(PackedVector2Array([middle, middle + Vector2(-wide, 0), middle + Vector2(0, side * 46.0), middle + Vector2(wide, 0)]),
					PackedColorArray([Color(clear, alpha), clear, clear, clear]))
