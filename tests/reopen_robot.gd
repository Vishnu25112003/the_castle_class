extends "res://tests/chapter_robot.gd"
## Plays a chapter and remembers every checkpoint. Then it closes the game at each
## of them, opens it again from the title, and compares the rooms with before.
## At every attack he is caught first, comes back, and escapes.
##   godot --headless --fixed-fps 60 --path . -s tests/test_reopen.gd -- 1
## Add "show" to print every difference between the rooms, also the harmless ones.
## Other ways to play, instead of closing the game:
##   "-- 1 skip"  every scene is watched, then every scene is skipped. The story must be the same
##   "-- 1 calm"  with less flashing, less motion, more time and warning sounds as words

## Clocks and short movements that may be different after a new start.
const MOVING := ["_time", "_clock", "_stuck", "_left", "_wait", "_pause", "_phase", "_blink", "_step", "_whispers", "_creaked"]

var _points: Array[Dictionary] = []
var _playing := true
var _where := ""
var _skipping := false
var _scene_frames := 0
var _was_skipped := false
var _missed: PackedStringArray = []


func _run() -> void:
	game = root.get_node("Game")
	hud = root.get_node("Hud")
	loader = root.get_node("Loader")
	settings = root.get_node("Settings")
	game.path = "user://reopen_%d.save" % OS.get_process_id()
	settings.path = "user://reopen_%d.cfg" % OS.get_process_id()
	settings.load_file()
	var number := OS.get_cmdline_user_args()[0].to_int()
	if _way("calm"):
		for what: String in ["less_flashing", "less_motion", "more_time", "sound_words"]:
			settings.write(what, true)
		await call("_chapter_%d" % number)
	elif _way("skip"):
		await _watch_and_skip(number)
	else:
		await _close_everywhere(number)
	release()
	SaveStore.erase(game.path)
	DirAccess.remove_absolute(settings.path)
	print("%d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _way(name: String) -> bool:
	return name in OS.get_cmdline_user_args()


func _close_everywhere(number: int) -> void:
	game.checkpoint_saved.connect(_remember)
	await call("_chapter_%d" % number)
	game.checkpoint_saved.disconnect(_remember)
	release()
	_playing = false
	print("chapter %d: %d checkpoints" % [number, _points.size()])
	for i in _points.size():
		await _open_again(i, _points[i])


func _watch_and_skip(number: int) -> void:
	await call("_chapter_%d" % number)
	var watched := _story_now()
	await until(func(): return not loader.busy and not game.busy)
	game.to_title()
	await until(func(): return not loader.busy and game.chapter == null)
	_skipping = true
	await call("_chapter_%d" % number)
	_skipping = false
	_playing = false
	_where = "skipped"
	for line in _missed:
		print("  not seen when skipped: ", line)
	var skipped := _story_now()
	for key: String in watched:
		check(watched[key] == skipped[key], "the same story: " + key, [watched[key], skipped[key]])


## What the next chapter gets. The order in a list is not important.
func _story_now() -> Dictionary:
	var data: Dictionary = SaveStore.read(game.path)["data"]
	var result := {}
	for key: String in ["chapter", "memory", "known", "lights", "finished"]:
		result[key] = data[key].duplicate() if data[key] is Array else data[key]
		if result[key] is Array:
			result[key].sort()
	return result


## Stops waiting for words when their scene was skipped. Else he walks on for ever.
func until(condition: Callable, limit := 900) -> bool:
	_was_skipped = false
	return await super(func(): return _was_skipped or condition.call(), limit) and condition.call()


func _physics_process(_delta: float) -> void:
	if not _skipping or game.chapter == null or not game.chapter.story.playing:
		_was_skipped = _was_skipped or _scene_frames >= 45
		_scene_frames = 0
		return
	_scene_frames += 1
	if _scene_frames == 45:
		game.chapter.story.skip()


## "-- 1 show" is not a part of the chapter.
func part() -> String:
	return "a"


func check(ok: bool, what: String, value: Variant = "") -> void:
	if _skipping and not ok:  # Words that nobody could hear. The end of the story decides.
		_missed.append("%s  %s" % [what, value])
	elif _playing:
		await super(ok, what, value)
	elif ok:
		_passed += 1
	else:
		_failed += 1
		printerr("FAILED: ", _where, ": ", what, "  got: ", value)


func _remember(silent: bool) -> void:
	var point := {"data": game.saved.duplicate(true), "silent": silent, "attack": "", "rooms": {}}
	_points.append(point)
	var here: Chapter = game.chapter
	await physics_frame  # An attack begins just after its checkpoint.
	if not is_instance_valid(here) or not here.is_inside_tree():
		return
	for attack: HorrorAttack in here.find_children("*", "HorrorAttack", true, false):
		if attack.state == HorrorAttack.State.WARNING:
			point["attack"] = String(attack.name)
	while game.busy:
		await physics_frame
	if is_instance_valid(here) and here == game.chapter:
		point["rooms"] = _rooms(here)


## Every simple value of every scripted part, and the place of everything solid.
func _rooms(chapter: Chapter) -> Dictionary:
	var result := {}
	var counts := {}
	for node: Node in chapter.find_children("*", "", true, false):
		if chapter.player == node or chapter.player.is_ancestor_of(node) or node is HorrorAttack or node is LittleLight:
			continue
		var script: Script = node.get_script()
		if script == null and not node is CollisionObject3D:
			continue
		var kind: String = script.resource_path.get_file().get_basename() if script else node.get_class()
		var name := String(node.name)
		if "@" in name:
			counts[kind] = counts.get(kind, 0) + 1
			name = "%s %d" % [kind, counts[kind]]
		if node is CollisionObject3D and node.is_inside_tree():
			result[name + " place"] = node.global_position.snappedf(0.1)
			result[name + " layer"] = node.collision_layer
		if script == null:
			continue
		for property: Dictionary in node.get_property_list():
			if not property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
				continue
			if property["type"] in [TYPE_BOOL, TYPE_INT, TYPE_STRING, TYPE_STRING_NAME] and not property["name"] in MOVING:
				result[name + " " + property["name"]] = node.get(property["name"])
	return result


func _differences(before: Dictionary, after: Dictionary) -> PackedStringArray:
	var result: PackedStringArray = []
	for key: String in before:
		if not after.has(key):
			result.append("%s: %s -> nothing" % [key, before[key]])
		elif before[key] is Vector3:
			if before[key].distance_to(after[key]) > 0.4:
				result.append("%s: %s -> %s" % [key, before[key], after[key]])
		elif before[key] != after[key]:
			result.append("%s: %s -> %s" % [key, before[key], after[key]])
	return result


## Closes the game, and opens it again at this checkpoint.
func _open_again(i: int, point: Dictionary) -> void:
	var data: Dictionary = point["data"]
	_where = "checkpoint %d (%s%s)" % [i + 1, "silent" if point["silent"] else "big", ", " + point["attack"] if point["attack"] else ""]
	await until(func(): return not loader.busy and not game.busy)
	if game.chapter != null:
		game.to_title()
		await until(func(): return not loader.busy and game.chapter == null)
	SaveStore.write(game.path, data)
	game.now = game.EMPTY.duplicate(true)
	game.saved = game.EMPTY.duplicate(true)
	check(game.continue_story(), "continues", [game.busy, loader.busy, loader.has_failed(), SaveStore.read(game.path)["data"].size(), get_tree().current_scene])
	check(await until(func(): return not loader.busy and game.chapter != null and not game.busy, 900), "opens")
	await wait(4)
	var place := Vector3(data["place"][0], data["place"][1], data["place"][2])
	check(p.global_position.distance_to(place) < 0.7, "he stands at the same place", [place, p.global_position])
	# The cloth is only made at the bucket. After its puzzle he does not need it.
	check((String(p.carried.name) if p.carried else "") == data["carried"].replace("Cloth", ""), "he carries the same thing", data["carried"])
	var different := _differences(point["rooms"], _rooms(game.chapter))
	if not different.is_empty() and "show" in OS.get_cmdline_user_args():
		print("--- ", _where, " at ", place.snappedf(0.1), " solved ", data["solved"])
		for line in different:
			print("    ", line)
	if point["attack"]:
		await _caught_first(point["attack"], place)
	else:
		var caught := [false]
		var on_caught := func(): caught[0] = true
		game.was_caught.connect(on_caught)
		await wait(110)
		game.was_caught.disconnect(on_caught)
		check(not caught[0], "nothing catches him in the first moment")
		if game.chapter and not game.chapter.story.playing and not game.busy:
			check(p.global_position.y > place.y - 1.0, "he does not fall away", [place, p.global_position])


func _caught_first(name: String, place: Vector3) -> void:
	var attack: HorrorAttack = game.chapter.get_node(name)
	check(await until(func(): return attack.state == HorrorAttack.State.ATTACKING, 1400), "the attack comes again after opening", [attack.state, p.global_position])
	attack = null
	check(await until(func(): return game.busy, 700), "standing still means he is caught")
	await until(func(): return not game.busy and not loader.busy and game.chapter != null)
	await wait(4)
	check(p.global_position.distance_to(place) < 0.7, "back at the silent checkpoint", [place, p.global_position])
	attack = game.chapter.get_node(name)
	check(await until(func(): return attack.state == HorrorAttack.State.ATTACKING, 1400), "it comes again after he was caught", [attack.state, p.global_position])
	for jump in attack.jumps:
		await until(func(): return attack.state == HorrorAttack.State.ATTACKING, 600)
		await wait(15)
		if jump == HorrorAttack.Jump.SIDE:
			press(&"move_away" if not attack is LastJump or attack.free_side() < 0.0 else &"move_near", true)
			await wait(2)
		await _jump()
		release()
		await wait(4)
	check(attack.state in [HorrorAttack.State.LEAVING, HorrorAttack.State.DONE], "he escapes", attack.state)
	check(await until(func(): return attack.state == HorrorAttack.State.DONE, 400), "it leaves")
	check(game.is_marked("attacks", attack.id), "it is finished")
	await wait(30)
	check(not game.busy and p.global_position.y > place.y - 1.5, "he is safe after the jump", [place, p.global_position])
