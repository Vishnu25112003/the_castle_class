class_name Style
## One plain look for every menu, large enough for a thumb.

const TEXT := Color(0.8, 0.84, 0.9)
const WARM := Color(1.0, 0.76, 0.36)

static var _theme: Theme


static func theme() -> Theme:
	if _theme:
		return _theme
	_theme = Theme.new()
	_theme.default_font_size = 40
	for kind: String in ["Label", "Button"]:
		_theme.set_color("font_color", kind, TEXT)
	for kind: String in ["Button"]:
		_theme.set_color("font_hover_color", kind, Color.WHITE)
		_theme.set_color("font_focus_color", kind, WARM)
		_theme.set_color("font_pressed_color", kind, WARM)
		_theme.set_color("font_hover_pressed_color", kind, WARM)
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			_theme.set_stylebox(state, kind, _box(0.0))
		_theme.set_stylebox("focus", kind, _box(1.0))
	var plain := _dot(TEXT)
	_theme.set_icon("grabber", "HSlider", plain)
	_theme.set_icon("grabber_disabled", "HSlider", plain)
	_theme.set_icon("grabber_highlight", "HSlider", _dot(WARM))
	return _theme


## A round slider handle, large enough for a thumb.
static func _dot(color: Color) -> ImageTexture:
	var image := Image.create_empty(52, 52, false, Image.FORMAT_RGBA8)
	for y in 52:
		for x in 52:
			var away := Vector2(x - 25.5, y - 25.5).length()
			image.set_pixel(x, y, Color(color, clampf(25.0 - away, 0.0, 1.0)))
	return ImageTexture.create_from_image(image)


## The chosen button has a thin warm line under it, like the light under the door.
static func _box(line: float) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0)
	box.border_color = Color(WARM, line)
	box.border_width_bottom = 3
	box.content_margin_left = 24
	box.content_margin_right = 24
	return box
