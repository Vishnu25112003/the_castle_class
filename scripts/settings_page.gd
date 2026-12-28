class_name SettingsPage
extends Control
## The first-time page: a warning, less flashing, brightness and volume.
## With `full`, it is also the simple settings page until Phase 20.

signal closed

var full := false

var _shape := ColorRect.new()


func _ready() -> void:
	theme = Style.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back := ColorRect.new()
	back.color = Color(0.006, 0.009, 0.018)
	add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var list := VBoxContainer.new()
	list.alignment = BoxContainer.ALIGNMENT_CENTER
	list.add_theme_constant_override("separation", 14 if full else 26)
	add_child(list)
	list.anchor_left = 0.22
	list.anchor_right = 0.78
	list.anchor_bottom = 1.0

	if not full:
		_label(list, "WARNING_TEXT")
	var first: Button = _switch(list, "LESS_FLASHING", "less_flashing")
	if full:
		_switch(list, "LESS_MOTION", "less_motion")
		_switch(list, "SUBTITLES", "subtitles")
		_switch(list, "MORE_TIME", "more_time")
	_slider(list, "BRIGHTNESS", "brightness", 0.6, 2.0)
	_label(list, "BRIGHTNESS_HELP", 30)
	var dark := ColorRect.new()
	dark.color = Color.BLACK
	dark.custom_minimum_size = Vector2(300, 110)
	dark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list.add_child(dark)
	dark.add_child(_shape)
	_shape.position = Vector2(125, 20)
	_shape.size = Vector2(50, 90)
	_slider(list, "VOLUME", "volume", 0.0, 1.0)
	var done := Button.new()
	done.text = "BACK_BUTTON" if full else "CONTINUE"
	done.custom_minimum_size = Vector2(420, 100)
	done.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	done.pressed.connect(_done)
	list.add_child(done)
	_show_shape()
	first.grab_focus()


func _label(parent: Control, words: String, font_size := 40) -> void:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)


func _switch(parent: Control, words: String, key: String) -> Button:
	var button := Button.new()
	button.toggle_mode = true
	button.text = _state_text(words, Settings.read(key))
	button.custom_minimum_size.y = 84
	button.button_pressed = Settings.read(key)
	button.toggled.connect(func(on):
		Settings.write(key, on)
		button.text = _state_text(words, on))
	parent.add_child(button)
	return button


func _state_text(words: String, on: bool) -> String:
	return "%s: %s" % [tr(words), tr("ON" if on else "OFF")]


func _slider(parent: Control, words: String, key: String, low: float, high: float) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 84
	var label := Label.new()
	label.text = words
	label.custom_minimum_size.x = 340
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = 0.05
	slider.value = Settings.read(key)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_FILL
	slider.value_changed.connect(func(value):
		Settings.write(key, value)
		_show_shape())
	row.add_child(slider)
	parent.add_child(row)


## A dark shape that can only just be seen at the right brightness.
func _show_shape() -> void:
	var light: float = 0.045 * Settings.read("brightness")
	_shape.color = Color(light, light, light * 1.2)


func _done() -> void:
	Settings.write("first_time_done", true)
	if full:
		closed.emit()
		queue_free()
	else:
		Loader.go(Loader.TITLE)
