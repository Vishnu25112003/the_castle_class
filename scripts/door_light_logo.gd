class_name DoorLightLogo
extends Control
## Temporary logo: the game's name above a thin line of warm light, like the
## light under the far door in Scene 1. Final art comes in Phase 16.

const NAME_COLOR := Color(0.78, 0.82, 0.88)
const LIGHT_COLOR := Color(1.0, 0.76, 0.36)

## How much of the line is lit, from 0 to 1.
@export_range(0.0, 1.0) var light: float = 1.0:
	set(value):
		light = clampf(value, 0.0, 1.0)
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var font := get_theme_default_font()
	var font_size := 84
	var text := "THE CASTLE SCHOOL"
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var center := size * 0.5
	draw_string(font, Vector2(center.x - text_width * 0.5, center.y), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, NAME_COLOR)

	var half := text_width * 0.5 * light
	var y := center.y + 60.0
	# A soft glow made of fading lines. Every line also fades out at both ends.
	for i in range(12, 0, -1):
		_draw_soft_line(center.x, y, half, 0.05 * light, i * 5.0)
	_draw_soft_line(center.x, y, half, light, 4.0)


func _draw_soft_line(x: float, y: float, half: float, alpha: float, width: float) -> void:
	if half <= 0.0:
		return
	var clear := Color(LIGHT_COLOR, 0.0)
	var lit := Color(LIGHT_COLOR, alpha)
	draw_polyline_colors(
			PackedVector2Array([Vector2(x - half, y), Vector2(x - half * 0.4, y),
					Vector2(x + half * 0.4, y), Vector2(x + half, y)]),
			PackedColorArray([clear, lit, lit, clear]), width)
