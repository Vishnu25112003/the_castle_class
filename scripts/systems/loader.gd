extends CanvasLayer
## Autoload "Loader". Changes scenes in the background, so the picture never
## freezes. Shows the corridor picture only when loading takes a moment.

signal arrived
signal failed

const TITLE := "res://scenes/title_screen.tscn"
const SHOW_AFTER := 0.35

var busy := false
var progress := 0.0

var _picture := LoadingPicture.new()
var _failure := VBoxContainer.new()
var _retry := Button.new()
var _request: Array[String] = []


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_picture.visible = false
	add_child(_picture)
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_failure.theme = Style.theme()
	_failure.alignment = BoxContainer.ALIGNMENT_CENTER
	_failure.add_theme_constant_override("separation", 30)
	_failure.visible = false
	add_child(_failure)
	_failure.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var words := Label.new()
	words.text = "LOAD_FAILED"
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_failure.add_child(words)
	var menu := Button.new()
	for pair: Array in [[_retry, "TRY_AGAIN"], [menu, "MAIN_MENU"]]:
		var button: Button = pair[0]
		button.text = pair[1]
		button.custom_minimum_size = Vector2(520, 110)
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_failure.add_child(button)
	_retry.pressed.connect(func(): _again(_request))
	menu.pressed.connect(func(): _again([TITLE, "", ""] as Array[String]))


## Returns false when something is already loading, so fast taps load only once.
func go(scene: String, title := "", help := "") -> bool:
	if busy:
		return false
	busy = true
	_request = [scene, title, help]
	_load()
	return true


func has_failed() -> bool:
	return _failure.visible


func _again(request: Array[String]) -> void:
	if not _failure.visible:
		return
	_failure.visible = false
	_request = request
	_load()


func _load() -> void:
	var scene := _request[0]
	progress = 0.0
	_picture.begin(_request[1], _request[2])
	Sounds.start_place(0)
	await Hud.fade_to_dark(0.25)
	# Phones need the old chapter's memory back before the next one loads.
	if get_tree().current_scene:
		get_tree().unload_current_scene()
		await get_tree().process_frame
	if not ResourceLoader.exists(scene) or ResourceLoader.load_threaded_request(scene) != OK:
		_fail()
		return
	var waited := 0.0
	var parts := []
	while true:
		var status := ResourceLoader.load_threaded_get_status(scene, parts)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			break
		if status != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_fail()
			return
		progress = maxf(progress, parts[0])
		_picture.progress = progress
		waited += get_process_delta_time()
		if waited > SHOW_AFTER:
			_picture.visible = true
		await get_tree().process_frame
	progress = 1.0
	_picture.progress = 1.0
	var error := get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(scene))
	if error != OK:
		_fail()
		return
	await get_tree().scene_changed
	await get_tree().process_frame
	_picture.visible = false
	busy = false
	arrived.emit()
	if Game.chapter == null or not Game.chapter.starts_dark:
		Hud.fade_from_dark(0.6)


func _fail() -> void:
	push_warning("Could not load: " + _request[0])
	_picture.visible = false
	_failure.visible = true
	_retry.grab_focus()
	failed.emit()
