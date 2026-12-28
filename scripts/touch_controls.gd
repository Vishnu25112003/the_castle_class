class_name TouchControls
extends Control
## Faint buttons in the corners of a phone. The left thumb moves: push further to
## run. The right thumb rests on JUMP BACK, the largest button.

const STICK_RADIUS := 130.0
const RUN_AT := 1.3
const DEAD := 0.2
const COLOR := Color(0.75, 0.82, 0.95)
const MOVES: Array[StringName] = [&"move_left", &"move_right", &"move_away", &"move_near"]

## Action, distance from the right side, distance from the bottom, radius, label.
const BUTTONS := [
	[&"jump_back", 190.0, 200.0, 135.0, "TOUCH_BACK"],
	[&"jump", 450.0, 150.0, 95.0, "TOUCH_JUMP"],
	[&"grab", 400.0, 375.0, 85.0, "TOUCH_GRAB"],
	[&"crouch", 165.0, 450.0, 80.0, "TOUCH_CROUCH"],
	[&"throw", 640.0, 130.0, 65.0, "TOUCH_THROW"],
	[&"torch", 340.0, 560.0, 65.0, "TOUCH_TORCH"],
]

const PAUSE_RADIUS := 46.0

## Only a picture, for the settings page.
var preview := false

var _stick_finger := -1
var _stick_base := Vector2.ZERO
var _stick := Vector2.ZERO
var _fingers := {}
var _crouched := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(not preview)
	Settings.changed.connect(queue_redraw)
	Hud.skip_shown.connect(queue_redraw)


func _exit_tree() -> void:
	release_all()


func _notification(what: int) -> void:
	# A phone call must never leave a button held down.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		release_all()


func release_all() -> void:
	for finger in _fingers:
		Input.action_release(_fingers[finger])
	_fingers.clear()
	if _crouched:
		_crouched = false
		Input.action_release(&"crouch")
	if _stick_finger >= 0:
		_stick_finger = -1
		_move_stick(Vector2.ZERO)
	queue_redraw()


## Keeps buttons away from round corners and camera holes.
func _area() -> Rect2:
	var area := Rect2(Vector2.ZERO, size)
	if OS.has_feature("mobile"):
		var to_canvas := get_viewport().get_screen_transform().affine_inverse()
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var clipped := area.intersection(to_canvas * safe)
		if clipped.has_area():
			area = clipped
	return area


func button_center(index: int) -> Vector2:
	return _area().end - Vector2(BUTTONS[index][1], BUTTONS[index][2]) * _scale() - Vector2(Settings.read("touch_side"), Settings.read("touch_high"))


func _scale() -> float:
	return Settings.read("touch_size")


## At the top, in the corner of the skip button. It is away while that one shows.
func pause_center() -> Vector2:
	return Vector2(_area().end.x - 90.0, _area().position.y + 80.0)


func _button_at(place: Vector2) -> int:
	var best := -1
	var nearest := INF
	for i in BUTTONS.size():
		var away: float = place.distance_to(button_center(i)) - BUTTONS[i][3] * _scale()
		if away < 22.0 and away < nearest:
			nearest = away
			best = i
	return best


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var place: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		if event.pressed:
			_touch(event.index, place)
		else:
			_lift(event.index)
	elif event is InputEventScreenDrag and event.index == _stick_finger:
		var place: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		_move_stick((place - _stick_base) / (STICK_RADIUS * _scale()))


func _touch(finger: int, place: Vector2) -> void:
	if place.distance_to(pause_center()) < PAUSE_RADIUS + 20.0 and not Hud.can_skip() and Game.chapter:
		Game.chapter.pause()
		return
	var button := _button_at(place)
	if button >= 0:
		var action: StringName = BUTTONS[button][0]
		if action == &"crouch":  # A thumb cannot hold crouch and also do other things.
			_crouched = not _crouched
			if _crouched:
				Input.action_press(action)
			else:
				Input.action_release(action)
		else:
			_fingers[finger] = action
			Input.action_press(action)
	elif place.x < size.x * 0.45 and _stick_finger < 0:
		_stick_finger = finger
		_stick_base = place
		_move_stick(Vector2.ZERO)
	queue_redraw()


func _lift(finger: int) -> void:
	if finger == _stick_finger:
		_stick_finger = -1
		_move_stick(Vector2.ZERO)
	elif _fingers.has(finger):
		Input.action_release(_fingers[finger])
		_fingers.erase(finger)
	queue_redraw()


func _move_stick(value: Vector2) -> void:
	var running := value.length() > RUN_AT
	_stick = value.limit_length(1.0)
	var move := _stick if _stick.length() > DEAD else Vector2.ZERO
	# Small up or down slips do not change depth while walking sideways.
	if absf(move.y) < absf(move.x) * 0.45:
		move.y = 0.0
	_press(&"move_left", -move.x)
	_press(&"move_right", move.x)
	_press(&"move_away", -move.y)
	_press(&"move_near", move.y)
	if running:
		Input.action_press(&"run")
	else:
		Input.action_release(&"run")
	queue_redraw()


func _press(action: StringName, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _draw() -> void:
	var font := get_theme_default_font()
	for i in BUTTONS.size():
		var action: StringName = BUTTONS[i][0]
		var held: bool = _fingers.values().has(action) or (action == &"crouch" and _crouched)
		var center := button_center(i)
		var radius: float = BUTTONS[i][3] * _scale()
		draw_circle(center, radius, Color(COLOR, 0.24 if held else 0.07))
		draw_arc(center, radius, 0.0, TAU, 48, Color(COLOR, 0.4), 3.0, true)
		var label := tr(BUTTONS[i][4])
		var font_size := int(radius * 0.36)
		var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_string(font, center + Vector2(-width * 0.5, font_size * 0.35), label,
				HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(COLOR, 0.6))
	var base := _stick_base if _stick_finger >= 0 \
			else Vector2(_area().position.x + 240.0 * _scale() + Settings.read("touch_side"),
					_area().end.y - 230.0 * _scale() - Settings.read("touch_high"))
	draw_arc(base, STICK_RADIUS * _scale(), 0.0, TAU, 48, Color(COLOR, 0.28), 3.0, true)
	draw_circle(base + _stick * STICK_RADIUS * _scale(), 52.0 * _scale(), Color(COLOR, 0.2))
	if not preview and not Hud.can_skip():
		var spot := pause_center()
		draw_arc(spot, PAUSE_RADIUS, 0.0, TAU, 32, Color(COLOR, 0.3), 3.0, true)
		for side: float in [-9.0, 9.0]:
			draw_line(spot + Vector2(side, -15), spot + Vector2(side, 15), Color(COLOR, 0.6), 6.0)
