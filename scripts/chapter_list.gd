class_name ChapterList
extends Control
## Only chapters he has reached, with the Little Lights found in each. A finished
## one can be played again, and the main save does not change.

signal closed

const LIGHTS_IN_EACH := 2
const LAST_WITH_LIGHTS := 9
const LAST := 10  ## What comes after has no name, so it is not in the list.


func _ready() -> void:
	theme = Style.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back := ColorRect.new()
	back.color = Color(0.006, 0.009, 0.018)
	add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	add_child(column)
	column.anchor_left = 0.16
	column.anchor_right = 0.84
	column.anchor_top = 0.06
	column.anchor_bottom = 0.96
	column.add_theme_constant_override("separation", 14)
	var help := Label.new()
	help.text = "CHAPTERS_HELP"
	help.add_theme_font_size_override("font_size", 30)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.modulate.a = 0.7
	column.add_child(help)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	column.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var data := Game.saved_story()
	var first: Button
	for number in range(1, mini(int(data["chapter"]), LAST) + 1):
		var finished: bool = data["finished"].any(func(each): return int(each) == number)
		var row := HBoxContainer.new()
		list.add_child(row)
		var button := Button.new()
		button.name = "Chapter%d" % number
		button.text = Game.chapters[number]["title"] if Game.chapters.has(number) else ""
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 84
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = not finished
		button.pressed.connect(func(): Game.replay_chapter(number))
		row.add_child(button)
		if finished and first == null:
			first = button
		if number <= LAST_WITH_LIGHTS:
			var dots := Dots.new()
			dots.found = data["lights"].filter(func(id): return String(id).begins_with("c%d_" % number)).size()
			row.add_child(dots)
	var done := Button.new()
	done.name = "BackButton"
	done.text = "BACK_BUTTON"
	done.custom_minimum_size.y = 84
	done.pressed.connect(close)
	column.add_child(done)
	(first if first else done).grab_focus()


func close() -> void:
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		close()


## Two small lights: a warm one is found, a dark ring is not.
class Dots extends Control:
	var found := 0

	func _init() -> void:
		custom_minimum_size = Vector2(130, 84)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in LIGHTS_IN_EACH:
			var place := Vector2(36 + i * 52, size.y * 0.5)
			if i < found:
				for ring in range(4, 0, -1):
					draw_circle(place, 8.0 + ring * 4.0, Color(Style.WARM, 0.08))
				draw_circle(place, 9.0, Style.WARM)
			else:
				draw_arc(place, 9.0, 0.0, TAU, 24, Color(Style.TEXT, 0.35), 2.0, true)
