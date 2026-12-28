class_name SettingsPage
extends Control
## The first-time page: a warning, less flashing, brightness and volume.
## With `full`, all settings: groups on the left, and the chosen group on the right.

signal closed

const GROUPS := ["SET_PICTURE", "SET_SOUND", "SET_WORDS", "SET_COMFORT", "SET_KEYS", "SET_TOUCH"]
const QUALITIES := ["QUALITY_LOW", "QUALITY_MEDIUM", "QUALITY_HIGH"]

var full := false

var _shape: ColorRect
var _groups := VBoxContainer.new()
var _list := VBoxContainer.new()
var _scroll := ScrollContainer.new()
var _group := ""
var _touch: TouchControls
## The action that waits for a new key, and its button.
var _waiting := &""
var _asked: Button


func _ready() -> void:
	theme = Style.theme()
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back := ColorRect.new()
	back.color = Color(0.006, 0.009, 0.018)
	add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if full:
		_build_full()
	else:
		_build_first()


func _build_first() -> void:
	_list.alignment = BoxContainer.ALIGNMENT_CENTER
	_list.add_theme_constant_override("separation", 26)
	add_child(_list)
	_list.anchor_left = 0.22
	_list.anchor_right = 0.78
	_list.anchor_bottom = 1.0
	_label(_list, "WARNING_TEXT")
	var first := _switch("LESS_FLASHING", "less_flashing")
	_brightness()
	_slider("VOLUME", "volume", 0.0, 1.0)
	var done := _button(_list, "CONTINUE", _done)
	done.custom_minimum_size = Vector2(420, 100)
	done.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	first.grab_focus()


func _build_full() -> void:
	var column := ColorRect.new()
	column.color = Color(0.0, 0.0, 0.0, 0.55)
	add_child(column)
	column.anchor_right = 0.29
	column.anchor_bottom = 1.0
	add_child(_groups)
	_groups.anchor_left = 0.05
	_groups.anchor_right = 0.28
	_groups.anchor_bottom = 1.0
	_groups.alignment = BoxContainer.ALIGNMENT_CENTER
	_groups.add_theme_constant_override("separation", 8)
	for group: String in GROUPS:
		if group == "SET_TOUCH" and not (OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()):
			continue
		_button(_groups, group, _open.bind(group)).alignment = HORIZONTAL_ALIGNMENT_LEFT
	_button(_groups, "BACK_BUTTON", _done).alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(_scroll)
	_scroll.anchor_left = 0.34
	_scroll.anchor_right = 0.93
	_scroll.anchor_top = 0.08
	_scroll.anchor_bottom = 0.94
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 14)
	_scroll.add_child(_list)
	_open("SET_PICTURE")
	(_groups.get_child(0) as Button).grab_focus()


func _open(group: String) -> void:
	_group = group
	_waiting = &""
	for button: Button in _groups.get_children():
		button.add_theme_color_override("font_color", Style.WARM if button.name == group.to_pascal_case() else Style.TEXT)
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	if _touch:
		_touch.queue_free()
		_touch = null
	_scroll.scroll_vertical = 0
	match group:
		"SET_PICTURE":
			_brightness()
			_choice("QUALITY", "quality", QUALITIES, Settings.quality())
			var known := TranslationServer.get_loaded_locales()
			if known.size() > 1:  # Shown when there is more than one language.
				_languages(known)
		"SET_SOUND":
			for key: String in ["volume", "volume_music", "volume_effects", "volume_surroundings", "volume_voices"]:
				_slider(key.to_upper(), key, 0.0, 1.0)
			_switch("VIBRATION", "vibration")
		"SET_WORDS":
			_switch("SUBTITLES", "subtitles")
			_slider("SUBTITLE_SIZE", "subtitle_size", 0.8, 1.6)
			_switch("SUBTITLE_BACK", "subtitle_back")
			_switch("SOUND_WORDS", "sound_words")
			_label(_list, "SOUND_WORDS_HELP", 30)
		"SET_COMFORT":
			_switch("LESS_FLASHING", "less_flashing")
			_switch("LESS_MOTION", "less_motion")
			_switch("MORE_TIME", "more_time")
			_label(_list, "MORE_TIME_HELP", 30)
		"SET_KEYS":
			for action in Settings.ACTIONS:
				_key_row(action)
			_button(_list, "KEYS_RESET", func():
				Settings.write("keys", {})
				_open("SET_KEYS"))
		"SET_TOUCH":
			_slider("TOUCH_SIZE", "touch_size", 0.7, 1.3)
			_slider("TOUCH_SIDE", "touch_side", 0.0, 260.0, 10.0)
			_slider("TOUCH_HIGH", "touch_high", 0.0, 220.0, 10.0)
			_touch = TouchControls.new()
			_touch.preview = true
			add_child(_touch)


func _label(parent: Control, words: String, font_size := 40) -> void:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)


func _button(parent: Control, words: String, action: Callable) -> Button:
	var button := Button.new()
	button.name = words.to_pascal_case()
	button.text = words
	button.custom_minimum_size.y = 84
	button.pressed.connect(func(): action.call())
	parent.add_child(button)
	return button


func _switch(words: String, key: String) -> Button:
	var button := _button(_list, words, func(): pass)
	button.toggle_mode = true
	button.text = _state_text(words, "ON" if Settings.read(key) else "OFF")
	button.button_pressed = Settings.read(key)
	button.toggled.connect(func(on):
		Settings.write(key, on)
		button.text = _state_text(words, "ON" if on else "OFF"))
	return button


## One button that goes through a few choices.
func _choice(words: String, key: String, names: Array, now: int) -> void:
	var button := _button(_list, words, func(): pass)
	button.text = _state_text(words, names[now])
	button.pressed.connect(func():
		Settings.write(key, (names.find(button.get_meta(&"now")) + 1) % names.size())
		button.set_meta(&"now", names[Settings.read(key)])
		button.text = _state_text(words, names[Settings.read(key)]))
	button.set_meta(&"now", names[now])


func _languages(known: PackedStringArray) -> void:
	var button := _button(_list, "LANGUAGE", func(): pass)
	var show := func(): button.text = _state_text("LANGUAGE", TranslationServer.get_language_name(Settings.read("language")))
	show.call()
	button.pressed.connect(func():
		Settings.write("language", known[(known.find(Settings.read("language")) + 1) % known.size()])
		show.call())


func _state_text(words: String, state: String) -> String:
	return "%s: %s" % [tr(words), tr(state)]


func _slider(words: String, key: String, low: float, high: float, step := 0.05) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 84
	var label := Label.new()
	label.text = words
	label.custom_minimum_size.x = 420
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	var slider := HSlider.new()
	slider.name = words.to_pascal_case()
	slider.min_value = low
	slider.max_value = high
	slider.step = step
	slider.value = Settings.read(key)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_FILL
	slider.focus_entered.connect(func(): label.add_theme_color_override("font_color", Style.WARM))
	slider.focus_exited.connect(func(): label.remove_theme_color_override("font_color"))
	slider.value_changed.connect(func(value):
		Settings.write(key, value)
		_show_shape())
	row.add_child(slider)
	_list.add_child(row)


## A dark shape that can only just be seen at the right brightness.
func _brightness() -> void:
	_slider("BRIGHTNESS", "brightness", 0.6, 2.0)
	_label(_list, "BRIGHTNESS_HELP", 30)
	var dark := ColorRect.new()
	dark.color = Color.BLACK
	dark.custom_minimum_size = Vector2(300, 110)
	dark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_list.add_child(dark)
	_shape = ColorRect.new()
	dark.add_child(_shape)
	_shape.position = Vector2(125, 20)
	_shape.size = Vector2(50, 90)
	_show_shape()


func _show_shape() -> void:
	if is_instance_valid(_shape):
		var light: float = 0.045 * Settings.read("brightness")
		_shape.color = Color(light, light, light * 1.2)


# --- Changing keys -------------------------------------------------------------------------------------

func _key_row(action: StringName) -> void:
	var words := "KEY_" + String(action).to_upper()
	var button := _button(_list, words, func(): pass)
	button.text = _key_text(action)
	button.pressed.connect(func():
		_stop_waiting()
		_waiting = action
		_asked = button
		button.text = _state_text(words, "KEY_PRESS"))


func _key_text(action: StringName) -> String:
	return "%s: %s  /  %s" % [tr("KEY_" + String(action).to_upper()), Settings.name_of(action, "key"), Settings.name_of(action, "pad")]


func _stop_waiting() -> void:
	if _waiting and is_instance_valid(_asked):
		_asked.text = _key_text(_waiting)
	_waiting = &""


func _input(event: InputEvent) -> void:
	if not _waiting:
		return
	if event.is_action_pressed("pause") or event is InputEventMouseButton or event is InputEventScreenTouch:
		_stop_waiting()
		if not (event is InputEventMouseButton or event is InputEventScreenTouch):
			get_viewport().set_input_as_handled()
		return
	var pressed: bool = (event is InputEventKey and event.pressed and not event.echo) \
			or (event is InputEventJoypadButton and event.pressed) \
			or (event is InputEventJoypadMotion and event.axis >= JOY_AXIS_TRIGGER_LEFT and event.axis_value > 0.6)
	if event is InputEventKey or event is InputEventJoypadButton or pressed:
		get_viewport().set_input_as_handled()
	if pressed and Settings.bind(_waiting, event):
		var row := _asked.get_index()
		_open("SET_KEYS")  # Another action may have changed too.
		(_list.get_child(row) as Button).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if full and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		_done()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and full:
		_done()


func _done() -> void:
	Settings.write("first_time_done", true)
	if full:
		closed.emit()
		queue_free()
	else:
		Loader.go(Loader.TITLE)
