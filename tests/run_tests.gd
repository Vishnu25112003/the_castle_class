extends SceneTree
## Runs every test from the command line:
##   godot --headless --path . -s tests/run_tests.gd
## Ends with code 0 when everything passes, and 1 when anything fails.

const ACTIONS := ["move_left", "move_right", "move_away", "move_near", "run", "crouch",
		"jump", "jump_back", "torch", "grab", "throw", "pause", "skip"]
const LAYERS := ["world", "player", "monster", "movable", "hiding_place", "light", "trigger"]

var _failed := 0
var _passed := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_test_input()
	_test_settings()
	_test_story_is_hidden()
	await _test_app_start()
	print("%d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func check(ok: bool, what: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		printerr("FAILED: ", what)


func _test_input() -> void:
	for action: String in ACTIONS:
		check(InputMap.has_action(action), "action exists: " + action)
		if not InputMap.has_action(action):
			continue
		var events := InputMap.action_get_events(action)
		check(events.any(func(e): return e is InputEventKey), "keyboard for " + action)
		check(events.any(func(e): return e is InputEventJoypadButton), "controller for " + action)
	var press := InputEventKey.new()
	press.physical_keycode = KEY_Q
	press.pressed = true
	check(press.is_action_pressed("jump_back"), "Q key triggers jump back")
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_B
	pad.pressed = true
	check(pad.is_action_pressed("jump_back"), "controller B triggers jump back")
	# One button must never do two things.
	var used := {}
	for action: String in ACTIONS:
		for event in InputMap.action_get_events(action):
			var text := event.as_text()
			check(not used.has(text), "%s is used by %s and %s" % [text, used.get(text), action])
			used[text] = action


func _test_settings() -> void:
	check(ProjectSettings.get_setting("rendering/renderer/rendering_method") == "mobile",
			"Mobile renderer")
	for i in LAYERS.size():
		check(ProjectSettings.get_setting("layer_names/3d_physics/layer_%d" % (i + 1)) == LAYERS[i],
				"collision layer " + LAYERS[i])


func _test_story_is_hidden() -> void:
	check(FileAccess.file_exists("res://Plan/.gdignore"), "Plan folder is ignored by Godot")
	var presets := ConfigFile.new()
	check(presets.load("res://export_presets.cfg") == OK, "export presets open")
	var count := 0
	for section in presets.get_sections():
		if section.ends_with(".options"):
			continue
		count += 1
		var excluded: String = presets.get_value(section, "exclude_filter", "")
		check("Plan/*" in excluded, "story excluded from " + str(presets.get_value(section, "name")))
	check(count == 3, "presets for Android, Windows and Linux")


func _test_app_start() -> void:
	var settings: Node = root.get_node("Settings")
	settings.path = "user://test_start_settings.cfg"
	DirAccess.remove_absolute(settings.path)
	settings.load_file()
	check(await _start_opens("FirstTime"), "first start opens the first-time page")
	settings.write("first_time_done", true)
	settings.load_file()
	check(await _start_opens("TitleScreen"), "later starts open the title screen")
	DirAccess.remove_absolute(settings.path)


func _start_opens(scene: String) -> bool:
	change_scene_to_file("res://scenes/app_start.tscn")
	var end := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < end:
		await process_frame
		if current_scene and current_scene.name == scene:
			await create_timer(1.0).timeout
			return true
	return false
