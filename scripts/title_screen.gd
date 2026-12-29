extends Control
## The title screen. Continue Story comes first when there is a save.

const TEST_ROOM := "res://levels/test_room.tscn"

@onready var _logo: Control = $Logo

var _buttons := VBoxContainer.new()
var _question := VBoxContainer.new()
var _message := Label.new()
var _page: Control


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
		list.anchor_top = 0.42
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
		if int(Game.saved_story()["chapter"]) > 1 or not Game.saved_story()["finished"].is_empty():
			_button(_buttons, "CHAPTERS", _open_page.bind(func(): return ChapterList.new(), "Chapters"))
	_button(_buttons, "SETTINGS", _open_page.bind(_settings_page, "Settings"))
	_button(_buttons, "CREDITS", _open_page.bind(_credits_page, "Credits"))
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
	button.custom_minimum_size.y = 76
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


func _settings_page() -> Control:
	var page := SettingsPage.new()
	page.full = true
	return page


func _credits_page() -> Control:
	var page := CreditsPage.new()
	page.page = 0  # The first page belongs to the story.
	page.can_leave = true
	return page


## Opens a page over the title. Afterwards the same button is chosen again.
func _open_page(make: Callable, from: String) -> void:
	if is_instance_valid(_page):
		return
	_page = make.call()
	add_child(_page)
	_buttons.visible = false  # So nobody can choose a button behind the page.
	_page.closed.connect(func():
		_page.queue_free()
		_page = null
		_buttons.visible = true
		(_buttons.get_node(from) as Button).grab_focus())


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and not is_instance_valid(_page):
		get_tree().quit()
