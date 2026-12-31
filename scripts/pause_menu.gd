class_name PauseMenu
extends CanvasLayer
## Everything stops. A dark column on the left, with a thin warm line like the
## light beside a door.

var _list := VBoxContainer.new()
var _page: SettingsPage


func _ready() -> void:
	layer = 55
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	Sounds.pause(true)
	var root := Control.new()
	root.theme = Style.theme()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for part: Array in [[0.0, 1.0, Color(0.0, 0.0, 0.01, 0.62)], [0.0, 0.36, Color(0.004, 0.006, 0.014, 0.9)]]:
		var shade := ColorRect.new()
		shade.color = part[2]
		root.add_child(shade)
		shade.anchor_left = part[0]
		shade.anchor_right = part[1]
		shade.anchor_bottom = 1.0
	var line := ColorRect.new()
	line.color = Color(Style.WARM, 0.55)
	root.add_child(line)
	line.anchor_left = 0.36
	line.anchor_right = 0.36
	line.offset_right = 3.0
	line.anchor_bottom = 1.0
	root.add_child(_list)
	_list.anchor_left = 0.06
	_list.anchor_right = 0.34
	_list.anchor_bottom = 1.0
	_list.alignment = BoxContainer.ALIGNMENT_CENTER
	_list.add_theme_constant_override("separation", 10)
	var title := Label.new()
	title.text = "PAUSED"
	title.add_theme_font_size_override("font_size", 60)
	_list.add_child(title)
	var place := Label.new()
	place.text = Game.chapters[int(Game.now["chapter"])]["title"]
	place.add_theme_font_size_override("font_size", Style.SMALL)
	place.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	place.modulate.a = 0.6
	_list.add_child(place)
	_button("CONTINUE", close)
	_button("LAST_SAFE_PLACE", func():
		close()
		Game.back_to_checkpoint())
	_button("SETTINGS", _settings)
	_button("MAIN_MENU", func():
		close()
		Game.to_title())
	(_list.get_node("Continue") as Button).grab_focus()


func _button(words: String, action: Callable) -> void:
	var button := Button.new()
	button.name = words.to_pascal_case()
	button.text = words
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 84
	button.pressed.connect(func(): action.call())
	_list.add_child(button)


func _settings() -> void:
	_page = SettingsPage.new()
	_page.full = true
	_page.closed.connect(func():
		_list.visible = true
		(_list.get_node("Settings") as Button).grab_focus())
	add_child(_page)
	_list.visible = false  # So nobody can choose a button behind the page.


func close() -> void:
	get_tree().paused = false
	Sounds.pause(false)
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(_page) and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		close()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and not is_instance_valid(_page):
		close()


func _exit_tree() -> void:
	get_tree().paused = false
	Sounds.pause(false)
