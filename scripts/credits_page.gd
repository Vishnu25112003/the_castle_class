class_name CreditsPage
extends Control
## "The end.", then the credits. Black, slow and quiet. Any press goes on.

signal closed

## [text, size, seconds, brightness]
const PAGES := [
	[["END_THE_END", 64]],
	[["CREDITS_TITLE", 72]],
	[["CREDITS_ENGINE", 46], ["CREDITS_ENGINE_BY", Style.SMALL]],
	[["CREDITS_VOICES", 46], ["CREDITS_VOICES_BY", Style.SMALL]],
	[["CREDITS_FONT", 46], ["CREDITS_FONT_BY", Style.SMALL]],
	[["CREDITS_THANKS", 46]],
]
const SHOWN := 3.4
const FADE := 0.9

var page := -1
## From the main menu, back leaves at once. After the story it does not.
var can_leave := false

var _list := VBoxContainer.new()
var _tween: Tween


func _ready() -> void:
	theme = Style.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var black := ColorRect.new()
	black.color = Color.BLACK
	add_child(black)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if can_leave:  # After the story it stays black.
		var back := Style.backdrop()
		add_child(back)
		back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_list)
	_list.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_list.alignment = BoxContainer.ALIGNMENT_CENTER
	_list.add_theme_constant_override("separation", 18)
	next()


func next() -> void:
	page += 1
	if _tween:
		_tween.kill()
	if page >= PAGES.size():
		closed.emit()
		return
	for child in _list.get_children():
		child.queue_free()
	for line: Array in PAGES[page]:
		var words := Label.new()
		words.text = line[0]
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.add_theme_font_size_override("font_size", line[1])
		if line[1] < 40:
			words.modulate.a = 0.6
		_list.add_child(words)
	_list.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_interval(0.6)
	_tween.tween_property(_list, "modulate:a", 1.0, FADE)
	_tween.tween_interval(SHOWN)
	_tween.tween_property(_list, "modulate:a", 0.0, FADE)
	_tween.tween_callback(next)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_press()


func _unhandled_input(event: InputEvent) -> void:
	if can_leave and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		_leave()
		return
	for action: StringName in [&"jump", &"grab", &"ui_accept", &"skip"]:
		if event.is_action_pressed(action):
			_press()
			return


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and can_leave:
		_leave()


func _leave() -> void:
	if page < PAGES.size():
		page = PAGES.size()
		_tween.kill()
		closed.emit()


## A press that began in the last scene must not jump over "The end."
func _press() -> void:
	if page < PAGES.size() and _list.modulate.a > 0.5:
		next()
