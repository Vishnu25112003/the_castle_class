extends Control
## The title screen. Continue Story comes first when there is a save.

const TEST_ROOM := "res://levels/test_room.tscn"

@onready var _logo: Control = $Logo

var _buttons := VBoxContainer.new()
var _question := VBoxContainer.new()
var _message := Label.new()


func _ready() -> void:
	theme = Style.theme()
	Sounds.start_place(0)
	var picture := CastlePicture.new()
	add_child(picture)
	move_child(picture, _logo.get_index())
	_logo.anchor_bottom = 0.62
	_logo.offset_bottom = 0.0
	for list: VBoxContainer in [_buttons, _question]:
		add_child(list)
		list.anchor_left = 0.3
		list.anchor_right = 0.7
		list.anchor_top = 0.47
		list.anchor_bottom = 0.97
		list.alignment = BoxContainer.ALIGNMENT_CENTER
		list.add_theme_constant_override("separation", 4)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.add_theme_font_size_override("font_size", 32)
	add_child(_message)
	_message.anchor_right = 1.0
	_message.anchor_top = 0.05

	var found := SaveStore.read(Game.path)
	if found["from_backup"]:
		_message.text = "BACKUP_OPENED"
	if found["data"].is_empty():
		_button(_buttons, "START_STORY", Game.new_story)
	else:
		_button(_buttons, "CONTINUE_STORY", Game.continue_story)
		_button(_buttons, "NEW_STORY", _ask.bind(true))
	_button(_buttons, "SETTINGS", _open_settings)
	_button(_buttons, "QUIT", get_tree().quit)
	if OS.is_debug_build():  # Never in the released game.
		_button(_buttons, "Test room", func(): Loader.go(TEST_ROOM))

	var words := Label.new()
	words.text = "NEW_STORY_QUESTION"
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_question.add_child(words)
	_button(_question, "KEEP_STORY", _ask.bind(false))
	_button(_question, "START_AGAIN", Game.new_story)
	_ask(false)


func _button(list: Control, words: String, action: Callable) -> void:
	var button := Button.new()
	button.name = words.to_pascal_case()
	button.text = words
	button.custom_minimum_size.y = 84
	button.pressed.connect(func(): action.call())
	list.add_child(button)


## New Story replaces the save, so it always asks first.
func _ask(asking: bool) -> void:
	_question.visible = asking
	_buttons.visible = not asking
	var list := _question if asking else _buttons
	for child in list.get_children():
		if child is Button:
			child.grab_focus()
			break


func _open_settings() -> void:
	var page := SettingsPage.new()
	page.full = true
	page.closed.connect(_ask.bind(false))
	add_child(page)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
