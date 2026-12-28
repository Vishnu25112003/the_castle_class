class_name LoadingPicture
extends Control
## A dark corridor. The door at the end opens as loading moves forward, and
## warm light grows. Plain shapes until the final art in Phase 16.

var progress := 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()

var _title := ""
var _help := ""
var _time := 0.0


func begin(title: String, help: String) -> void:
	_title = title
	_help = help
	progress = 0.0


func _process(delta: float) -> void:
	if visible and not Settings.read("less_motion"):
		_time += delta
		queue_redraw()


func _draw() -> void:
	var warm := DoorLightLogo.LIGHT_COLOR
	var middle := Vector2(size.x * 0.5, size.y * 0.46)
	var door := Rect2(middle - Vector2(95, 150), Vector2(190, 300))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.008, 0.012, 0.024))
	var corners := [door.position, Vector2(door.end.x, door.position.y), door.end, Vector2(door.position.x, door.end.y)]
	var outside := [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]
	var shades := [0.6, 0.9, 1.3, 0.9]
	for i in 4:
		var j := (i + 1) % 4
		var near := Color(0.012, 0.018, 0.035)
		var far: Color = Color(0.03, 0.045, 0.085) * shades[i]
		far = far.lerp(warm, 0.10 * progress)
		far.a = 1.0
		draw_polygon(PackedVector2Array([outside[i], outside[j], corners[j], corners[i]]),
				PackedColorArray([near, near, far, far]))
	# Light behind the door, and the door closing less and less of it.
	draw_rect(door, warm.darkened(0.55 - 0.45 * progress))
	var width := door.size.x * (1.0 - 0.85 * progress)
	draw_rect(Rect2(door.position, Vector2(width, door.size.y - 5)), Color(0.05, 0.065, 0.1))
	var spread := 120.0 + 520.0 * progress
	draw_polygon(PackedVector2Array([Vector2(door.position.x, door.end.y), door.end,
			Vector2(door.end.x + spread, size.y), Vector2(door.position.x - spread, size.y)]),
			PackedColorArray([Color(warm, 0.2 + 0.25 * progress), Color(warm, 0.2 + 0.25 * progress), Color(warm, 0), Color(warm, 0)]))
	for i in 26:  # Slow dust in the light.
		var seed_x := fposmod(sin(i * 127.1) * 4375.85, 1.0)
		var up := fposmod(sin(i * 311.7) * 2718.28 - _time * (0.012 + 0.01 * seed_x), 1.0)
		var place := middle + Vector2((seed_x - 0.5) * 760.0 + sin(_time * 0.3 + i) * 14.0, 240.0 - up * 460.0)
		draw_circle(place, 2.0, Color(warm, 0.28 * sin(up * PI)))

	var bottom := size.y - 150.0
	draw_rect(Rect2(middle.x - 260, bottom, 520, 4), Color(1, 1, 1, 0.12))
	draw_rect(Rect2(middle.x - 260, bottom, 520 * progress, 4), warm)
	_line("%d%%" % int(progress * 100.0), bottom + 48, 32, 0.6)
	_line(tr(_title) if _title else "", bottom - 96, 50, 0.95)
	_line(tr(_help) if _help else "", bottom - 32, 34, 0.65)


func _line(words: String, y: float, font_size: int, alpha: float) -> void:
	if words:
		draw_string(get_theme_default_font(), Vector2(0, y), words, HORIZONTAL_ALIGNMENT_CENTER,
				size.x, font_size, Color(0.82, 0.86, 0.93, alpha))
