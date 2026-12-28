extends CanvasLayer
## Autoload "Hud". Everything shown over the game: old TV effect, dark,
## subtitles and the memory number. In normal play the screen stays empty.

signal skip_pressed
signal skip_shown

const TEXT := Color(0.88, 0.9, 0.94)

var _tv := ColorRect.new()
var _dark := ColorRect.new()
var _words := Label.new()
var _panel := Panel.new()
var _sound := Label.new()  ## Such as "The scratching stops."
var _memory := Label.new()
var _prompt := Label.new()
var _skip := Button.new()
var _shown_memory := 0.0
var _back := StyleBoxFlat.new()
var _tv_tween: Tween
var _dark_tween: Tween
var _memory_tween: Tween


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/old_tv.gdshader")
	_tv.material = material
	_tv.visible = false
	_dark.color = Color.BLACK
	_dark.modulate.a = 0.0
	for rect: ColorRect in [_tv, _dark]:
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(rect)
		rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_style(_words, 42)
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_words.anchor_left = 0.2
	_words.anchor_right = 0.8
	_words.anchor_top = 0.6
	_words.anchor_bottom = 0.95
	add_child(_panel)
	move_child(_panel, _words.get_index())
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.visible = false
	_style(_sound, 32)
	_sound.modulate.a = 0.0
	_sound.anchor_right = 1.0
	_sound.anchor_top = 0.62
	_sound.anchor_bottom = 0.68
	_use_words()
	Settings.changed.connect(_use_words)
	_style(_memory, 46)
	_memory.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_memory.position = Vector2(90, 60)
	_memory.modulate.a = 0.0
	_style(_prompt, 110)
	_prompt.anchor_right = 1.0
	_prompt.anchor_top = 0.12
	_prompt.anchor_bottom = 0.3

	_skip.text = "SKIP"
	_skip.flat = true
	_skip.focus_mode = Control.FOCUS_NONE
	_skip.add_theme_font_size_override("font_size", 34)
	_skip.modulate.a = 0.55
	_skip.custom_minimum_size = Vector2(200, 90)
	_skip.visible = false
	add_child(_skip)
	_skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 50)
	_skip.pressed.connect(skip_pressed.emit)


func _style(label: Label, font_size: int) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", TEXT)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("outline_size", 12)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)


func _process(_delta: float) -> void:
	if _tv.visible:
		_tv.material.set_shader_parameter("seconds", fmod(Time.get_ticks_msec() / 1000.0, 60.0))
		_tv.material.set_shader_parameter("gentle", Settings.read("less_flashing"))


func _unhandled_input(event: InputEvent) -> void:
	if _skip.visible and event.is_action_pressed("skip"):
		skip_pressed.emit()


# --- Old TV ---------------------------------------------------------------------

## `clarity` grows from 0 to 1 during the story, so each memory is easier to see.
func show_tv(amount: float, clarity := 0.0, seconds := 0.3, picture: Texture2D = null) -> void:
	_tv.visible = true
	_tv.material.set_shader_parameter("clarity", clarity)
	_tv.material.set_shader_parameter("picture", picture)
	_tv.material.set_shader_parameter("has_picture", picture != null)
	if _tv_tween:
		_tv_tween.kill()
	_tv_tween = create_tween().set_ignore_time_scale()
	_tv_tween.tween_method(_set_tv, tv_amount(), amount, seconds)
	Sounds.start_noise(-14.0)


func hide_tv(seconds := 0.4) -> void:
	Sounds.stop_noise()
	if _tv_tween:
		_tv_tween.kill()
	if not _tv.visible:
		return
	_tv_tween = create_tween().set_ignore_time_scale()
	_tv_tween.tween_method(_set_tv, tv_amount(), 0.0, seconds)
	_tv_tween.tween_callback(func(): _tv.visible = false)


func _set_tv(value: float) -> void:
	_tv.material.set_shader_parameter("amount", value)


func tv_amount() -> float:
	var value: Variant = _tv.material.get_shader_parameter("amount")
	return value if value != null else 0.0


# --- Dark -------------------------------------------------------------------------

func fade_to_dark(seconds: float) -> void:
	await _fade(1.0, seconds)


func fade_from_dark(seconds: float) -> void:
	await _fade(0.0, seconds)


func set_dark(dark: bool) -> void:
	if _dark_tween:
		_dark_tween.kill()
	_dark.modulate.a = 1.0 if dark else 0.0


func is_dark() -> bool:
	return _dark.modulate.a > 0.99


func _fade(goal: float, seconds: float) -> void:
	if _dark_tween:
		_dark_tween.kill()
	_dark_tween = create_tween().set_ignore_time_scale()
	_dark_tween.tween_property(_dark, "modulate:a", goal, seconds)
	await get_tree().create_timer(seconds, true, false, true).timeout
	if is_equal_approx(goal, 1.0):
		_dark.modulate.a = 1.0


# --- Words ------------------------------------------------------------------------

func show_words(speaker: String, line: String) -> void:
	var words := tr(line)
	_words.text = "%s: %s" % [tr(speaker), words] if speaker else words
	_words.visible = Settings.read("subtitles")
	_panel.visible = _words.visible
	var place := _words.get_rect()
	var need := _words.get_theme_font("font").get_multiline_string_size(_words.text, HORIZONTAL_ALIGNMENT_CENTER,
			place.size.x, _words.get_theme_font_size("font_size")) + Vector2(56, 28)
	_panel.size = need
	_panel.position = Vector2(place.get_center().x - need.x * 0.5, place.end.y - need.y + 14.0)


func _use_words() -> void:
	_words.add_theme_font_size_override("font_size", int(42 * Settings.read("subtitle_size")))
	_back.bg_color = Color(0, 0, 0, 0.72 if Settings.read("subtitle_back") else 0.0)
	_back.set_corner_radius_all(6)
	_panel.add_theme_stylebox_override("panel", _back)
	if not Settings.read("subtitles"):
		_words.visible = false
		_panel.visible = false


## A warning sound in words, for players who cannot hear it.
func show_sound(line: String) -> void:
	_sound.text = tr(line)
	var tween := create_tween()
	tween.tween_property(_sound, "modulate:a", 0.9, 0.1)
	tween.tween_interval(1.6)
	tween.tween_property(_sound, "modulate:a", 0.0, 0.5)


func hide_words() -> void:
	_words.text = ""
	_words.visible = false
	_panel.visible = false


func words() -> String:
	return _words.text if _words.visible else ""


func show_prompt(line: String) -> void:
	_prompt.text = tr(line)


func hide_prompt() -> void:
	_prompt.text = ""


func prompt() -> String:
	return _prompt.text


func allow_skip(allowed: bool) -> void:
	_skip.visible = allowed
	skip_shown.emit()


func can_skip() -> bool:
	return _skip.visible


# --- Memory number ------------------------------------------------------------------

## Counts from the old number to the new one, up or down.
## With `stay`, the number does not fade away. Puzzle 42 needs that.
func show_memory(value: float, stay := false) -> void:
	if _memory_tween:
		_memory_tween.kill()
	_memory_tween = create_tween()
	_memory_tween.tween_property(_memory, "modulate:a", 1.0, 0.5)
	_memory_tween.tween_method(_set_memory, _shown_memory, value, 1.2)
	if not stay:
		_memory_tween.tween_interval(3.5)
		_memory_tween.tween_property(_memory, "modulate:a", 0.0, 1.5)


func set_memory_silently(value: float) -> void:
	if _memory_tween:
		_memory_tween.kill()
	_memory.modulate.a = 0.0
	_set_memory(value)


func _set_memory(value: float) -> void:
	_shown_memory = value
	var number := "%.1f" % value if value < 1.0 and value > 0.0 else str(roundi(value))
	_memory.text = tr("MEMORY") % number


func memory_text() -> String:
	return _memory.text


## Removes everything at once. Used when a chapter is left or started again.
func clear() -> void:
	hide_words()
	hide_prompt()
	allow_skip(false)
	hide_tv(0.0)
	Sounds.stop_speaking()
