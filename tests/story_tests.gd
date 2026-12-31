extends Node
## Tests saving, checkpoints, attacks, scenes, loading and the title buttons.
##   godot --headless --fixed-fps 60 --path . -s tests/test_story.gd
## Add "-- attacks" (or saves, checkpoints, scenes, menus, buttons, layout) to run one group.
## The attack group must also pass with --fixed-fps 30.

var _failed := 0
var _passed := 0
var game: Node
var hud: Node
var loader: Node
var settings: Node
var root: Window:
	get: return get_tree().root
var current_scene: Node:
	get: return get_tree().current_scene
var physics_frame: Signal:
	get: return get_tree().physics_frame


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	game = root.get_node("Game")
	hud = root.get_node("Hud")
	loader = root.get_node("Loader")
	settings = root.get_node("Settings")
	game.chapters = {1: {"scene": "res://levels/test_chapter.tscn", "title": "TEST_CHAPTER", "help": "HELP_CROUCH"}}
	var groups := {"saves": _saves, "checkpoints": _checkpoints, "attacks": _attacks,
			"scenes": _scenes, "menus": _menus, "updates": _updates, "buttons": _buttons_only, "layout": _layout}
	var chosen := OS.get_cmdline_user_args()
	for group: String in groups:
		if chosen.is_empty() or group in chosen:
			# Never touch the player's own save. Groups can run at the same time.
			game.path = "user://test_%s_%d.save" % [group, OS.get_process_id()]
			settings.path = "user://test_%s_%d.cfg" % [group, OS.get_process_id()]
			settings.load_file()
			await groups[group].call()
			SaveStore.erase(game.path)
			DirAccess.remove_absolute(settings.path)
	print("%d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func check(ok: bool, what: String, value: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		printerr("FAILED: ", what, "  got: ", value)


func wait(ticks: int) -> void:
	for i in ticks:
		await physics_frame


func until(condition: Callable, limit := 900) -> bool:
	# Without a screen, frames pass much faster than real time, but loading does
	# not. So loading has its own limit, in real seconds.
	var frames := 0
	var loading_ms := 0
	while frames < limit and loading_ms < 20000:
		if condition.call():
			return true
		var before := Time.get_ticks_msec()
		await physics_frame
		if loader.busy:
			loading_ms += Time.get_ticks_msec() - before
		else:
			frames += 1
	return condition.call()


func tap(action: StringName) -> void:
	Input.action_press(action)
	await wait(3)
	Input.action_release(action)


func _ready_to_play() -> bool:
	return not loader.busy and not game.busy and game.chapter != null and game.chapter.player.control


func _new_story() -> void:
	await until(func(): return not loader.busy and not game.busy)
	check(game.new_story(), "a new story starts")
	check(await until(_ready_to_play), "the chapter opens")
	await wait(10)


func _put(x: float, z := 0.0) -> void:
	game.chapter.player.return_to(Vector3(x, 0.05, z))


# --- Saves -------------------------------------------------------------------------

func _damage(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ_WRITE)
	file.seek(70)
	file.store_string("#")
	file.close()


func _saves() -> void:
	var path: String = game.path
	check(not game.has_save(), "no save at first")
	check(SaveStore.write(path, {"a": 1}) == OK, "writes")
	check(SaveStore.write(path, {"a": 2}) == OK, "writes again")
	check(SaveStore.read(path)["data"]["a"] == 2.0, "reads the newest")
	_damage(path)
	var found := SaveStore.read(path)
	check(found["from_backup"] and found["data"]["a"] == 1.0, "a damaged save opens the backup", found)
	check(SaveStore.write(path, {"a": 3}) == OK, "writes over a damaged save")
	_damage(path)
	check(SaveStore.read(path)["data"].get("a") == 1.0, "a damaged save never replaces the backup")
	_damage(path + ".backup")
	check(SaveStore.read(path)["data"].is_empty(), "two damaged saves give no story, and no crash")
	for bad: String in ["", "x", "\n", "a".repeat(64) + "\n{}"]:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(bad)
		file.close()
		check(SaveStore.read(path)["data"].is_empty(), "strange file is refused")
	DirAccess.remove_absolute(path)
	SaveStore.write(path, {"a": 4})
	var junk := FileAccess.open(path, FileAccess.READ_WRITE)
	junk.seek_end(6)
	junk.store_string("junk")
	junk.close()
	check(SaveStore.read(path)["data"].is_empty(), "extra bytes at the end are noticed")
	SaveStore.write(path, {"a": 4})
	SaveStore.write(path, {"a": 5})
	DirAccess.remove_absolute(path)
	check(SaveStore.read(path)["data"].get("a") == 4.0, "a crash between two files keeps the backup")
	var old: Dictionary = game._complete({"chapter": 1.0, "memory": 2.0})
	check(old["memory"] == 2.0 and old["lights"] == [], "an old save gets the missing parts")
	check(game._complete({"chapter": 99.0})["chapter"] == 1, "an unknown chapter does not crash")


# --- Checkpoints ---------------------------------------------------------------------

func _checkpoints() -> void:
	await _new_story()
	var chapter: Chapter = game.chapter
	var player := chapter.player
	# A Little Light stays found.
	_put(1.0, 0.6)
	check(await until(func(): return game.now["lights"].size() == 1, 60), "finds the light")
	check(SaveStore.read(game.path)["data"]["lights"].size() == 1, "the light is saved at once")
	# Clue after 5 minutes.
	var puzzle: Puzzle = chapter.get_node("PlatePuzzle")
	puzzle._stuck = Puzzle.CLUE_SECONDS - 0.5
	await wait(10)
	check(hud.words() == "", "no clue before 5 minutes")
	check(await until(func(): return "test clue" in hud.words(), 60), "clue after 5 minutes", hud.words())
	# Reset.
	var block: PushBlock = chapter.get_node("Block")
	block.global_position.x = 5.5
	puzzle.reset()
	await wait(5)
	check(absf(block.global_position.x - 4.0) < 0.05 and puzzle.state == Puzzle.State.WAITING, "puzzle resets")
	puzzle.start()
	# Solving gives the big checkpoint.
	block.global_position = Vector3(7.0, 0.52, 0.0)
	check(await until(func(): return puzzle.state == Puzzle.State.SOLVED, 60), "puzzle is solved")
	check(not player.control, "no control in the dark")
	check(await until(hud.is_dark, 200), "slowly becomes dark")
	var dark := 0
	while hud.is_dark() and dark < 600:
		await physics_frame
		dark += 1
	check(dark >= 118 and dark <= 182, "dark for 2 to 3 seconds", dark / 60.0)
	check(await until(_ready_to_play), "control returns")
	check(absf(player.global_position.x - 11.5) < 0.1, "next place", player.global_position)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check("test_puzzle" in data["solved"], "solved puzzle is saved")
	# Caught: back to that checkpoint, with everything as it was.
	_put(13.0)
	await wait(5)
	game.now["memory"] = 50.0
	game.caught()
	game.caught()
	var ticks := 0
	while not _ready_to_play() and ticks < 600:
		await physics_frame
		ticks += 1
	check(ticks < 120, "returns in under 2 seconds", ticks / 60.0)
	chapter = game.chapter
	check(absf(chapter.player.global_position.x - 11.5) < 0.1, "returns to the checkpoint", chapter.player.global_position)
	check(game.now["memory"] == 0.0, "what happened after the checkpoint is undone")
	puzzle = chapter.get_node("PlatePuzzle")
	check(puzzle.state == Puzzle.State.SOLVED and puzzle.door.position.y < -10.0, "the puzzle stays solved")
	check(absf(chapter.get_node("Block").global_position.x - 7.0) < 0.1, "the block is where it was")
	check(game.now["lights"].size() == 1, "the light is kept")
	# Close the game, and open it again.
	game.now = game.EMPTY.duplicate(true)
	game.saved = game.EMPTY.duplicate(true)
	await until(func(): return not game.busy)
	check(game.to_title(), "back to the title")
	await until(func(): return not loader.busy)
	check(game.continue_story(), "continues")
	check(await until(_ready_to_play), "opens again")
	check(absf(game.chapter.player.global_position.x - 11.5) < 0.1, "at the same checkpoint")
	# Small scare: no save, no harm.
	var before := FileAccess.get_file_as_string(game.path)
	_put(14.5)
	check(await until(func(): return game.is_marked("seen", "test_scare"), 60), "small scare happens")
	await wait(30)
	check(FileAccess.get_file_as_string(game.path) == before and game.chapter.player.control, "it never hurts or saves")
	# Falling is the same as being caught.
	game.chapter.player.global_position = Vector3(14.0, -9.0, 0.0)
	check(await until(func(): return game.busy, 30), "falling counts as caught")
	await until(_ready_to_play)
	# Playing a finished chapter again.
	await until(func(): return not game.busy)
	game.to_title()
	await until(func(): return not loader.busy)
	check(game.replay_chapter(1), "replays a chapter")
	await until(_ready_to_play)
	check(game.chapter.player.global_position.x < 0.0, "a replay begins at the start")
	game.silent_checkpoint()
	game.find_light("another")
	data = SaveStore.read(game.path)["data"]
	check("test_puzzle" in data["solved"] and absf(data["place"][0] - 11.5) < 0.1, "a replay keeps the main save", data["place"])
	check("another" in data["lights"], "new lights from a replay are kept")


# --- Attacks -----------------------------------------------------------------------------

func _attack(id: String) -> HorrorAttack:
	return game.chapter.get_node("Attack_" + id)


## Walks into an attack and waits for its scream.
func _meet(id: String) -> HorrorAttack:
	await until(func(): return _ready_to_play() and not game.busy)
	var attack := _attack(id)
	_put(attack.position.x)
	check(await until(func(): return attack.state == HorrorAttack.State.ATTACKING, 400), "attack comes: " + id, attack.state)
	return attack


func _jump() -> void:
	Input.action_press("jump_back")
	await physics_frame
	await physics_frame
	Input.action_release("jump_back")


func _attacks() -> void:
	for pair: Array in [[1, 1.5], [5, 1.5], [6, 1.2], [7, 1.2], [8, 1.0], [10, 1.0]]:
		check(is_equal_approx(HorrorAttack.reaction_seconds(pair[0]), pair[1]), "time in chapter %d" % pair[0])
	settings.write("more_time", true)
	check(HorrorAttack.reaction_seconds(8) > 1.0, "more time")
	settings.write("more_time", false)

	await _new_story()
	# The teaching attack: silent checkpoint, slow time, words.
	var sounds := root.get_node("Sounds")
	sounds.play_music(sounds.stream(&"noise"))
	var silent := [false]
	var on_save := func(is_silent):
		silent[0] = is_silent and not hud.is_dark() and hud.words() == "" and hud.prompt() == ""
	game.checkpoint_saved.connect(on_save)
	var attack: HorrorAttack = await _meet("teach")
	game.checkpoint_saved.disconnect(on_save)
	check(silent[0], "silent checkpoint shows nothing")
	check(not sounds.music_is_playing(), "music stops before the attack")
	check(Engine.time_scale < 0.5 and hud.prompt() == "JUMP BACK!", "first attack is slow and says what to do", hud.prompt())
	var from: float = game.chapter.player.global_position.x
	await _jump()
	check(attack.state == HorrorAttack.State.LEAVING, "jumping back escapes", attack.state)
	check(Engine.time_scale == 1.0 and hud.prompt() == "", "time is normal again")
	check(game.chapter.player.shaking > 9.0, "Aran shakes afterwards")
	await wait(40)
	check(game.chapter.player.global_position.x < from - 1.5, "two steps back")
	check(await until(func(): return attack.state == HorrorAttack.State.DONE, 200) and not attack.visual.visible, "it leaves")
	_put(attack.position.x)
	await wait(30)
	check(attack.state == HorrorAttack.State.DONE, "it never comes twice")

	# From behind: he turns to it, and jumps away from it.
	attack = await _meet("behind")
	check(Engine.time_scale == 1.0 and hud.prompt() == "", "later attacks give no help")
	from = game.chapter.player.global_position.x
	await _jump()
	await wait(30)
	check(game.chapter.player.global_position.x > from + 1.5, "jumps away from an attack from behind",
			game.chapter.player.global_position.x - from)

	# Two jumps in a row. One is not enough.
	attack = await _meet("double")
	await _jump()
	check(attack.state == HorrorAttack.State.ATTACKING, "it comes a second time")
	check(await until(func(): return game.busy, 200), "one jump is not enough")
	attack = await _meet("double")
	check(game.is_marked("attacks", "test_behind"), "older attacks stay finished")
	await _jump()
	await wait(20)
	await _jump()
	check(attack.state == HorrorAttack.State.LEAVING, "two jumps escape")

	# Back, then to the side.
	attack = await _meet("side")
	await _jump()
	await wait(20)
	await _jump()
	check(attack.state == HorrorAttack.State.ATTACKING, "jumping back is wrong when it must be sideways")
	await wait(20)
	Input.action_press("move_away")
	await _jump()
	Input.action_release("move_away")
	check(attack.state == HorrorAttack.State.LEAVING, "a side jump escapes")

	# Exact time: the player sees exactly 1.5 seconds, at any frame rate.
	await _new_story()
	attack = await _meet("behind")
	var ticks := 0
	while not game.busy and ticks < 300:
		await physics_frame
		ticks += 1
	check(absi(ticks - 91) <= 1, "caught after 1.5 seconds", ticks / 60.0)
	attack = await _meet("behind")
	check(absf(game.chapter.player.global_position.x - attack.position.x) < 1.0, "comes back just before the attack")
	await wait(86)
	await _jump()
	check(attack.state == HorrorAttack.State.LEAVING, "a late jump still counts", attack.state)

	# Pressing before the scream does not help.
	attack = _attack("double")
	await until(func(): return _ready_to_play())
	_put(attack.position.x)
	await until(func(): return attack.state == HorrorAttack.State.WARNING)
	await wait(40)
	await _jump()
	check(await until(func(): return attack.state == HorrorAttack.State.ATTACKING, 200), "an early jump does not stop it")


# --- Scenes ----------------------------------------------------------------------------------

func _scenes() -> void:
	var sounds := root.get_node("Sounds")
	var before := sounds.get_child_count()
	for sound: StringName in sounds.EFFECTS:
		sounds.play(sound, -80.0)
	for player in sounds.get_children().slice(before):
		check(not player.stream.loop, "a sound played once must end")
	for number in HorrorAttack.WHO:
		var attack := HorrorAttack.new()
		attack.id = "x_a%d" % number
		attack._choose_sounds()
		check(sounds.stream(attack.warning_sound).loop and not sounds.stream(attack.scream_sound).loop, "attack sounds", number)
		attack.free()
	for number in range(1, 12):
		check(sounds.stream("place_%d" % number).loop, "every chapter has its surroundings", number)
	sounds.start_silence()
	sounds.remember()
	check(not sounds.music_is_playing(), "no music in the silence before an attack")
	sounds.end_silence()
	sounds.remember()
	check(sounds.music_is_playing(), "a memory brings a few notes")
	sounds.stop_music()
	settings.write("volume_music", 0.5)
	check(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")) + 6.0) < 0.1, "music has its own volume")
	settings.write("volume_music", 1.0)
	await _new_story()
	var chapter: Chapter = game.chapter
	var player := chapter.player
	_put(52.0)
	check(await until(func(): return chapter.story.playing, 60), "scene starts")
	check(await until(func(): return "Boy: This is a test line" in hud.words(), 200), "he is called Boy", hud.words())
	Input.action_press("move_right")
	await wait(30)
	Input.action_release("move_right")
	check(player.global_position.x > 52.5, "the player can walk in this part")
	check(await until(func(): return hud.tv_amount() > 0.8, 900), "old TV effect")
	check(not player.control, "the player stands still in this part")
	check(chapter.camera._near > 0.6, "camera comes near slowly", chapter.camera._near)
	check(await until(func(): return hud.words().begins_with("Aran: "), 900), "the name changes to Aran", hud.words())
	check(await until(func(): return hud.memory_text() == "Memory 0.5%", 120), "memory number", hud.memory_text())
	check(await until(func(): return not chapter.story.playing, 900), "scene ends")
	check(player.control and hud.words() == "", "the player walks again")

	# A skipped scene must end the same way.
	await _new_story()
	chapter = game.chapter
	_put(52.0)
	await until(func(): return chapter.story.playing, 60)
	await wait(20)
	var press := InputEventKey.new()
	press.physical_keycode = KEY_TAB
	press.pressed = true
	Input.parse_input_event(press)
	check(await until(func(): return not chapter.story.playing, 60), "skip ends the scene")
	check(game.now["memory"] == 0.5 and "aran" in game.now["known"], "a skipped scene still changes the story")
	check(chapter.player.control and hud.words() == "", "control returns after a skip")
	press.pressed = false
	Input.parse_input_event(press)

	# Subtitles off, memory going down, and the soft TV effect.
	settings.write("subtitles", false)
	chapter.story.whisper("TEST_LINE_1")
	await wait(3)
	check(hud.words() == "", "subtitles can be turned off")
	settings.write("subtitles", true)
	game.remember(100.0, true)
	await wait(130)
	check(hud.memory_text() == "Memory 100%", "memory rises", hud.memory_text())
	game.remember(10.0, true)
	await wait(130)
	check(hud.memory_text() == "Memory 10%", "memory falls", hud.memory_text())
	settings.write("less_flashing", true)
	hud.show_tv(1.0)
	await wait(5)
	check(hud._tv.material.get_shader_parameter("gentle") == true, "less flashing changes the TV effect")
	hud.hide_tv(0.0)
	check(Speakers.label(&"kael", []) == "NAME_VOICE" and Speakers.label(&"kael", ["kael"]) == "NAME_KAEL", "Voice becomes Mr. Kael")
	# Leaving in the middle of a scene.
	await _new_story()
	_put(52.0)
	await until(func(): return hud.words() != "", 200)
	game.to_title()
	await until(func(): return not loader.busy)
	check(hud.words() == "" and current_scene.name == "TitleScreen", "leaving a scene leaves nothing on the screen")


# --- Menus and loading ---------------------------------------------------------------------------

func _shown(name: String) -> Button:
	var found := current_scene.find_child(name, true, false) as Button
	return found if found and found.is_visible_in_tree() else null


func _title() -> void:
	loader.go(loader.TITLE)
	await until(func(): return not loader.busy)
	await wait(3)


## A small server on this computer plays GitHub.
func _updates() -> void:
	check(Updates.mine() == 0, "only the Android app looks for updates")
	for bad: String in ["", "<html>", "[]", "{}", "{\"versionCode\": \"9\"}"]:
		check(Updates.number(bad) == 0, "a wrong answer is no update", bad)
	check(Updates.apk(9) == Updates.PLACE + "download/v9/the_castle_school.apk", "opens exactly the offered version", Updates.apk(9))
	var server := TCPServer.new()
	check(server.listen(0, "127.0.0.1") == OK, "the small server starts")
	Updates.place = "http://127.0.0.1:%d/" % server.get_local_port()
	for each: Array in [[7, 200, false, false], [8, 404, false, false], [8, 200, true, true], [8, 200, true, false], [9, 200, true, true]]:
		await _title()
		current_scene.look_for_update(7)
		check(await until(server.is_connection_available, 300), "the game asks")
		var line := server.take_connection()
		var body := "{ \"versionCode\": %d }" % each[0]
		await wait(5)
		line.poll()
		line.put_data(("HTTP/1.1 %d X\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s" % [each[1], body.length(), body]).to_utf8_buffer())
		await until(func(): return current_scene._buttons.has_node("Update"), 60)
		check(current_scene._buttons.has_node("Update") == each[2], "a button for the new version", each)
		check((_shown("UpdateNow") != null) == each[3], "asks once for each version", each)
		if each[3]:
			check(_shown("StartStory") == null, "the question stands alone")
			_shown("UpdateLater").pressed.emit()
			await wait(2)
			check(_shown("StartStory") != null and _shown("UpdateNow") == null, "Later goes back to the menu")
	Updates.place = Updates.PLACE


func _menus() -> void:
	await _title()
	check(_shown("StartStory") != null and _shown("ContinueStory") == null, "new player sees Start Story")
	var arrivals := [0]
	loader.arrived.connect(func(): arrivals[0] += 1)
	var button := _shown("StartStory")
	for i in 6:
		button.pressed.emit()
	await until(_ready_to_play)
	await wait(60)
	check(arrivals[0] == 1, "fast taps start one load", arrivals[0])
	game.now["memory"] = 2.0
	game.silent_checkpoint()
	await _title()
	check(_shown("ContinueStory") != null and _shown("StartStory") == null, "Continue Story after a save")
	var before := FileAccess.get_file_as_string(game.path)
	_shown("NewStory").pressed.emit()
	await wait(2)
	check(_shown("StartAgain") != null and _shown("ContinueStory") == null, "New Story asks first")
	_shown("KeepStory").pressed.emit()
	await wait(2)
	check(_shown("ContinueStory") != null and FileAccess.get_file_as_string(game.path) == before, "cancel keeps the save")
	_shown("ContinueStory").pressed.emit()
	await until(_ready_to_play)
	check(game.now["memory"] == 2.0, "continues with the saved memory")
	_damage(game.path)
	await _title()
	check(current_scene._message.text == "BACKUP_OPENED", "says that an earlier save is used")
	settings.write("volume", 0.4)
	_shown("NewStory").pressed.emit()
	_shown("StartAgain").pressed.emit()
	await until(_ready_to_play)
	check(game.now["memory"] == 0.0 and settings.read("volume") == 0.4, "New Story keeps the settings")

	await _pause_menu()
	await _chapters()
	_keys()
	# Loading that fails.
	check(loader.go("res://levels/missing.tscn", "TEST_CHAPTER"), "starts loading")
	check(await until(loader.has_failed, 120), "shows the failure page")
	check(not loader.go(loader.TITLE), "nothing else loads behind it")
	loader._retry.pressed.emit()
	await wait(2)
	check(await until(loader.has_failed, 120), "Try again tries again")
	loader._again([loader.TITLE, "", ""] as Array[String])
	check(await until(func(): return not loader.busy, 200) and current_scene.name == "TitleScreen", "Main menu works")

	# A call or another app while the game loads.
	before = FileAccess.get_file_as_string(game.path)
	check(game.continue_story() and loader.busy, "starts loading before the call")
	for what: int in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED,
			NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		root.propagate_notification(what)
		await wait(2)
	check(await until(_ready_to_play), "loading finishes after returning")
	check(not get_tree().paused and not loader.has_failed(), "and the game goes on")
	check(FileAccess.get_file_as_string(game.path) == before, "leaving during loading keeps the save")

	# Ten loads must not keep more and more memory.
	var start := 0.0
	for i in 10:
		game.continue_story()
		await until(_ready_to_play)
		await _title()
		if i == 2:
			start = Performance.get_monitor(Performance.OBJECT_COUNT)
	var more := Performance.get_monitor(Performance.OBJECT_COUNT) - start
	check(more < 40, "ten loads do not collect objects", more)
	check(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) < 5, "no lost nodes",
			Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


func _pause_menu() -> void:
	var sounds := root.get_node("Sounds")
	game.silent_checkpoint()
	var safe: Array = game.saved["place"].duplicate()
	var here: Chapter = game.chapter
	await _press(&"pause")
	check(root.get_tree().paused and here.find_children("*", "PauseMenu", true, false).size() == 1, "pause stops the game")
	check(sounds._around.stream_paused, "pause stops the sound")
	var before: Vector3 = here.player.global_position
	Input.action_press("move_right")
	await wait(20)
	Input.action_release("move_right")
	check(here.player.global_position == before, "nobody moves in the pause menu")
	check(not here.pause(), "only one pause menu")
	_shown("Settings").pressed.emit()
	await wait(3)
	var page: SettingsPage = here.find_children("*", "SettingsPage", true, false)[0]
	for group: String in SettingsPage.GROUPS:
		page._open(group)
		await wait(2)
		check(page._list.get_child_count() > 2, "settings page has content", group)
	page._done()
	await wait(3)
	check(root.get_tree().paused, "still paused after the settings")
	await _press(&"pause")
	check(not root.get_tree().paused and not sounds._around.stream_paused, "pause again goes on")
	here.player.global_position.x += 2.0
	await wait(5)
	await _press(&"pause")
	_shown("LastSafePlace").pressed.emit()
	var old := here.get_instance_id()
	await until(func(): return game.chapter and game.chapter.get_instance_id() != old and _ready_to_play())
	await wait(10)
	check(absf(game.chapter.player.global_position.x - safe[0]) < 0.3, "back at the last safe place", game.chapter.player.global_position)
	await _press(&"pause")
	_shown("MainMenu").pressed.emit()
	await until(func(): return not loader.busy and current_scene.name == "TitleScreen")
	check(not root.get_tree().paused, "the title is not paused")


func _chapters() -> void:
	check(_shown("Chapters") == null, "no chapter list before a chapter is finished")
	var small: Dictionary = game.chapters
	game.chapters = game.CHAPTERS
	var data: Dictionary = game.EMPTY.duplicate(true)
	data["chapter"] = 3
	data["finished"] = [1, 2]
	data["memory"] = 7.0
	data["lights"] = ["c1_bag", "c2_clock", "c2_locker"]
	SaveStore.write(game.path, data)
	await _title()
	_shown("Chapters").pressed.emit()
	await wait(3)
	check(_shown("Chapter3") != null and _shown("Chapter4") == null, "only reached chapters are in the list")
	check(not _shown("Chapter2").disabled and _shown("Chapter3").disabled, "only finished chapters can be played again")
	var found := []
	for dots in current_scene.find_children("*", "", true, false).filter(func(each): return each is ChapterList.Dots):
		found.append(dots.found)
	check(found == [1, 2, 0], "Little Lights of each chapter", found)
	_shown("BackButton").pressed.emit()
	await wait(3)
	check(_shown("Chapters") != null and _shown("Chapter2") == null, "back to the title")
	_shown("Credits").pressed.emit()
	await wait(3)
	var credits: CreditsPage = current_scene.find_children("*", "CreditsPage", true, false)[0]
	check(credits.page == 1, "credits in the menu do not begin with the end of the story", credits.page)
	credits.closed.emit()
	await wait(3)
	check(current_scene.find_children("*", "CreditsPage", true, false).is_empty(), "credits close")
	game.chapters = small


func _keys() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_P
	check(settings.bind(&"jump", key) and settings.bound(&"jump", "key") == KEY_P, "a key can be changed")
	var old: int = settings.bound(&"grab", "key")
	check(settings.bind(&"grab", key) and settings.bound(&"jump", "key") == old and settings.bound(&"grab", "key") == KEY_P, "two actions change places")
	key.physical_keycode = settings.bound(&"pause", "key")
	check(not settings.bind(&"jump", key), "the pause key cannot be taken")
	settings.load_file()
	check(settings.bound(&"grab", "key") == KEY_P, "changed keys are saved")
	settings.write("keys", {})
	check(settings.bound(&"grab", "key") == old, "the first keys come back")
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_RIGHT_STICK
	check(settings.bind(&"torch", pad) and settings.bound(&"torch", "pad") == JOY_BUTTON_RIGHT_STICK, "a controller button can be changed")
	settings.write("keys", {})


## A real press, for menus.
func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		await wait(3)


# --- Every menu with only a keyboard, only a controller, only a mouse or only touch ------------------------

const WAYS := {
	"keyboard": {"up": KEY_UP, "down": KEY_DOWN, "left": KEY_LEFT, "right": KEY_RIGHT, "yes": KEY_ENTER, "back": KEY_ESCAPE},
	"controller": {"up": JOY_BUTTON_DPAD_UP, "down": JOY_BUTTON_DPAD_DOWN, "left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT,
			"yes": JOY_BUTTON_A, "back": JOY_BUTTON_B},
}


## Presses a real key or controller button, not an action.
func _send(way: String, what: String) -> void:
	for down: bool in [true, false]:
		var event: InputEvent
		if way == "keyboard":
			event = InputEventKey.new()
			event.keycode = WAYS[way][what]
			event.physical_keycode = WAYS[way][what]
		else:
			event = InputEventJoypadButton.new()
			event.button_index = WAYS[way][what]
		event.pressed = down
		Input.parse_input_event(event)
		await wait(1)


func _parts(page: Node) -> Array[Control]:
	var result: Array[Control] = []
	for part: Control in page.find_children("*", "Control", true, false):
		if part.is_visible_in_tree() and ((part is BaseButton and not part.disabled) or part is Slider) and part.focus_mode == Control.FOCUS_ALL:
			result.append(part)
	return result


## Every button of the page can be chosen with the four directions, and nothing behind the page.
func _reach(page: Node, what: String, way: String) -> void:
	var first := root.gui_get_focus_owner()
	check(first != null and page.is_ancestor_of(first), "%s, %s: a button is chosen at the start" % [what, way], first)
	if first == null:
		return
	var found: Array[Control] = [first]
	var next := 0
	while next < found.size():
		var from := found[next]
		next += 1
		for direction: String in ["up", "down", "left", "right"]:
			from.grab_focus()
			await _send(way, direction)
			var now := root.gui_get_focus_owner()
			if now and now not in found:
				check(page.is_ancestor_of(now), "%s, %s: stays on the page" % [what, way], now)
				if page.is_ancestor_of(now):
					found.append(now)
	var lost := _parts(page).filter(func(each): return each not in found).map(func(each): return each.name)
	check(lost.is_empty(), "%s, %s: every button can be chosen" % [what, way], lost)
	first.grab_focus()


func _middle(part: Control) -> Vector2:
	return root.get_final_transform() * part.get_global_transform_with_canvas() * (part.size * 0.5)


## Nothing lies over a button, so a mouse or a finger can press it.
func _point(page: Node, what: String) -> void:
	for part in _parts(page):
		part.grab_focus()  # A long list moves to it.
		await wait(2)
		var move := InputEventMouseMotion.new()
		move.position = _middle(part)
		move.global_position = move.position
		Input.parse_input_event(move)
		await wait(2)
		check(root.gui_get_hovered_control() == part, "%s, mouse: %s is free" % [what, part.name], root.gui_get_hovered_control())


func _tap(part: Control, touch: bool) -> void:
	for down: bool in [true, false]:
		var event: InputEvent
		if touch:
			event = InputEventScreenTouch.new()
		else:
			event = InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.global_position = _middle(part)
		event.position = _middle(part)
		event.pressed = down
		Input.parse_input_event(event)
		await wait(2)


func _open_story() -> void:
	game.chapters = {1: {"scene": "res://levels/test_chapter.tscn", "title": "TEST_CHAPTER", "help": "HELP_CROUCH"}}
	var data: Dictionary = game.EMPTY.duplicate(true)
	data["finished"] = [1]
	SaveStore.write(game.path, data)


## Calls `look` on every page of the menus: look.call(page, name).
func _every_page(look: Callable) -> void:
	SaveStore.erase(game.path)
	loader.go("res://scenes/first_time.tscn")
	await until(func(): return not loader.busy)
	await wait(5)
	await look.call(current_scene, "first page")
	_open_story()
	var all: Dictionary = game.CHAPTERS
	game.chapters = all
	var data: Dictionary = SaveStore.read(game.path)["data"]
	data["chapter"] = 10
	data["finished"] = [1, 2, 3, 4, 5, 6, 7, 8, 9]
	SaveStore.write(game.path, data)
	await _title()
	await look.call(current_scene, "title")
	_shown("NewStory").pressed.emit()
	await wait(3)
	await look.call(current_scene, "new story question")
	_shown("KeepStory").pressed.emit()
	await wait(3)
	_shown("Chapters").pressed.emit()
	await wait(5)
	await look.call(current_scene._page, "chapters")
	current_scene._page.close()
	await wait(3)
	_shown("Settings").pressed.emit()
	await wait(3)
	var page: SettingsPage = current_scene._page
	for group: String in SettingsPage.GROUPS:
		page._open(group)
		(page._groups.get_child(0) as Button).grab_focus()
		await wait(3)
		await look.call(page, "settings " + group)
	page._done()
	await wait(3)
	_open_story()
	game.continue_story()
	await until(_ready_to_play)
	await wait(10)
	await _press(&"pause")
	await look.call(game.chapter.find_children("*", "PauseMenu", true, false)[0], "pause")
	game.chapter.find_children("*", "PauseMenu", true, false)[0].close()
	await wait(3)
	loader.go("res://levels/missing.tscn", "TEST_CHAPTER")
	await until(loader.has_failed, 200)
	await wait(5)
	await look.call(loader, "loading failed")
	loader._again([loader.TITLE, "", ""] as Array[String])
	await until(func(): return not loader.busy, 200)


func _buttons_only() -> void:
	await _every_page(func(page: Node, what: String):
		for way: String in WAYS:
			await _reach(page, what, way)
		await _point(page, what))
	_open_story()
	await _title()
	for way: String in WAYS:
		_shown("Settings").grab_focus()
		await _send(way, "yes")
		await wait(3)
		check(is_instance_valid(current_scene._page), way + ": yes opens the settings")
		current_scene._page._open("SET_SOUND")
		var slider: Slider = current_scene._page._list.find_children("*", "HSlider", true, false)[0]
		slider.grab_focus()
		var before := slider.value
		await _send(way, "left")
		check(slider.value < before, way + ": a slider moves", slider.value)
		await _send(way, "back")
		await wait(3)
		check(not is_instance_valid(current_scene._page) and root.gui_get_focus_owner() == _shown("Settings"), way + ": back closes the settings")
	for touch: bool in [false, true]:
		var name_of_way := "touch" if touch else "mouse"
		await _tap(_shown("Settings"), touch)
		await wait(3)
		check(is_instance_valid(current_scene._page), name_of_way + ": opens the settings")
		if is_instance_valid(current_scene._page):
			await _tap(current_scene._page.find_child("BackButton", true, false), touch)
			await wait(3)
			check(not is_instance_valid(current_scene._page), name_of_way + ": Back closes the settings")
	for way: String in WAYS:  # The credits go on with yes, and end.
		_shown("Credits").grab_focus()
		await _send(way, "yes")
		for i in 6:
			await wait(110)
			if is_instance_valid(current_scene._page):
				await _send(way, "yes")
		await wait(5)
		check(not is_instance_valid(current_scene._page), way + ": the credits can be ended")
		_shown("Credits").grab_focus()
		await _send(way, "yes")
		await wait(10)
		await _send(way, "back")
		await wait(5)
		check(not is_instance_valid(current_scene._page), way + ": back closes the credits")


## No button or text leaves the screen or lies on another one, on every shape of screen.
func _layout() -> void:
	settings.write("subtitle_size", 1.6)
	for size: Vector2i in [Vector2i(1024, 768), Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(2400, 1080), Vector2i(2560, 1080)]:
		root.size = size
		await wait(3)
		await _every_page(func(page: Node, what: String):
			var view := root.get_visible_rect()
			var places := {}
			for part: Control in page.find_children("*", "Control", true, false):
				if not part.is_visible_in_tree() or not (part is BaseButton or part is Label or part is Slider) or part.size.x < 1.0:
					continue
				var inside: ScrollContainer = null
				var above := part.get_parent()
				while above is Control:
					if above is ScrollContainer:
						inside = above
					above = above.get_parent()
				var rect := part.get_global_rect()
				if inside and not inside.get_global_rect().intersects(rect):
					continue  # The list must move first.
				var seen := rect if inside == null else rect.intersection(inside.get_global_rect())
				var title := "%s %s: %s" % [size, what, part.name if part is BaseButton else part.get("text")]
				var limit := view if inside == null else Rect2(inside.get_global_rect().position.x, -99999, inside.size.x, 999999)
				check(limit.grow(1.0).encloses(rect), title + " is on the screen", rect)
				if part is Button:
					var needed := part.get_theme_font("font").get_string_size(tr(part.text), HORIZONTAL_ALIGNMENT_LEFT, -1, part.get_theme_font_size("font_size")).x
					check(needed <= rect.size.x + 1.0, title + " has room for its words", [needed, rect.size.x])
				for other: Control in places:
					if not part.is_ancestor_of(other) and not other.is_ancestor_of(part):
						check(not places[other].grow(-1.0).intersects(seen.grow(-1.0)), title + " lies on nothing", other.name)
				places[part] = seen)
