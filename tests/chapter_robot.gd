extends "res://tests/story_tests.gd"
## A robot player. It finishes whole chapters with button presses only, so we
## know that every chapter can really be completed.
##   godot --headless --fixed-fps 60 --path . -s tests/test_chapters.gd -- 1
## Add a part, such as "-- 3 b", to begin at a later checkpoint. It stops at the
## first failure, because everything after that would fail too.

var p: Player:
	get: return game.chapter.player if game.chapter else null


func _run() -> void:
	game = root.get_node("Game")
	hud = root.get_node("Hud")
	loader = root.get_node("Loader")
	settings = root.get_node("Settings")
	game.path = "user://robot_%d.save" % OS.get_process_id()
	settings.path = "user://robot_%d.cfg" % OS.get_process_id()
	settings.load_file()
	var chosen := OS.get_cmdline_user_args()
	for number: int in game.CHAPTERS:
		if chosen.is_empty() or str(number) == chosen[0] or part() == "whole":
			await call("_chapter_%d" % number)
	SaveStore.erase(game.path)
	DirAccess.remove_absolute(settings.path)
	print("%d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func check(ok: bool, what: String, value: Variant = "") -> void:
	super(ok, what, value)
	if not ok and not _stopped:
		_stopped = true
		printerr("  he is at ", p.global_position if is_instance_valid(p) else "nowhere")
		SaveStore.erase(game.path)
		DirAccess.remove_absolute(settings.path)
		print("%d passed, %d failed" % [_passed, _failed])
		get_tree().quit(1)
		await get_tree().create_timer(1000.0).timeout


var _stopped := false


## The part to begin at: "a" is the whole chapter.
func part() -> String:
	var chosen := OS.get_cmdline_user_args()
	return chosen[1] if chosen.size() > 1 else "a"


func _lights(count: int) -> int:
	return count * _opened if part() == "whole" else count


var _opened := 0


## "-- 1 whole" plays every chapter in one saved run, like a player.
func chapter_part() -> String:
	return "a" if part() == "whole" else part()


func open(number: int, changes := {}) -> void:
	_opened += 1
	if part() == "whole" and number > 1:  # The game itself opened it.
		await until(func(): return not loader.busy and game.chapter != null, 900)
		check(game.chapter != null and game.chapter.number == number, "chapter %d follows by itself" % number)
		return
	await until(func(): return not loader.busy and not game.busy)
	var data: Dictionary = game.EMPTY.duplicate(true)
	data["chapter"] = number
	data.merge(changes, true)
	check(game._begin(data, true), "chapter %d opens" % number)
	await until(func(): return not loader.busy and game.chapter != null, 600)
	check(game.chapter != null and game.chapter.number == number, "chapter %d is really there" % number)


func press(action: StringName, down: bool) -> void:
	if down:
		Input.action_press(action)
	else:
		Input.action_release(action)


func release() -> void:
	for action in InputMap.get_actions():
		Input.action_release(action)


func free_to_move(limit := 3000) -> bool:
	var ok: bool = await until(func(): return _ready_to_play() and not game.chapter.story.playing, limit)
	await wait(5)
	return ok


## Walks to this place. Presses jump when he is stuck, if `climb` is true.
func walk(x: float, climb := false, run := false, limit := 900) -> bool:
	press(&"run", run)
	var last := INF
	var still := 0
	for i in limit:
		if game.chapter == null or not is_instance_valid(p):
			break
		var gap := x - p.global_position.x
		if absf(gap) < 0.12:
			release()
			await wait(8)
			return true
		press(&"move_right", gap > 0.0)
		press(&"move_left", gap < 0.0)
		still = still + 1 if absf(p.global_position.x - last) < 0.002 and p.is_on_floor() else 0
		last = p.global_position.x
		if climb and still > 5:
			press(&"jump", true)
		elif p.velocity.y <= 0.0:
			press(&"jump", false)
		await physics_frame
	release()
	return false


## Walks until something stops him.
func approach(action: StringName) -> void:
	press(action, true)
	var last := INF
	var still := 0
	for i in 500:
		var free := p.state == Player.State.NORMAL and p.is_on_floor()
		still = still + 1 if free and absf(p.global_position.x - last) < 0.002 else 0
		last = p.global_position.x
		if still > 12:
			break
		await physics_frame
	release()
	await wait(8)


func depth(z: float) -> void:
	for i in 200:
		var gap := z - p.global_position.z
		if absf(gap) < 0.1:
			break
		press(&"move_near", gap > 0.0)
		press(&"move_away", gap < 0.0)
		await physics_frame
	release()
	await wait(8)


## Holds the thing beside him and moves it until `done`.
func drag(direction: StringName, done: Callable, limit := 900) -> bool:
	press(&"grab", true)
	await wait(3)
	if p.state != Player.State.PUSH:
		release()
		return false
	press(direction, true)
	var ok: bool = await until(func(): return done.call() or p.state != Player.State.PUSH, limit)
	release()
	await wait(8)
	return ok and done.call()


func escape(attack_name: String, limit := 900) -> void:
	var attack: HorrorAttack = game.chapter.get_node(attack_name)
	check(await until(func(): return attack.state == HorrorAttack.State.ATTACKING, limit), attack_name + " comes", p.global_position)
	release()
	await wait(20)
	await _jump()
	check(attack.state == HorrorAttack.State.LEAVING, attack_name + " is escaped")
	await wait(60)


func dial(lock: WheelLock) -> void:
	await tap(&"grab")
	await wait(25)
	for i in lock.answer.length():
		while lock.text()[i] != lock.answer[i] and not lock.is_open:
			await tap(&"move_away")
			await wait(18)
		if i < lock.answer.length() - 1:
			await tap(&"move_right")
			await wait(18)


# --- Chapter 1 ------------------------------------------------------------------------------

func _chapter_1() -> void:
	await open(1)
	check(hud.is_dark(), "begins in the dark")
	check(await until(func(): return "Boy: Hello?" in hud.words(), 900), "Scene 1 begins", hud.words())
	await free_to_move()
	check(not p.torch.is_on, "no torch yet")
	await walk(4.8)
	await depth(-1.6)
	check(game.is_marked("lights", "c1_bag"), "light in the school bag")
	await depth(0.4)
	press(&"move_right", true)
	check(await until(func(): return game.chapter.story.playing, 600), "Scene 1 continues")
	release()
	await free_to_move()
	check(p.torch.is_on, "he has the torch")

	# Puzzle 1.
	var c: Chapter = game.chapter
	await depth(-0.5)
	await walk(11.0)
	await approach(&"move_right")
	check(await drag(&"move_right", func(): return c.get_node("Book").position.x > 14.75), "pushes the book", c.get_node("Book").position)
	await walk(17.0, true)
	check(p.global_position.y > 3.2, "on the chair", p.global_position)
	await walk(20.0, true)
	check(p.global_position.y > 5.5, "on the desk", p.global_position)
	await walk(23.0)
	press(&"move_right", true)
	await until(func(): return p.global_position.x > 24.7)
	press(&"jump", true)
	check(await until(func(): return p.state == Player.State.SWING, 90), "holds the string", p.global_position)
	release()
	check(await until(func(): return game.is_marked("solved", "c1_p1"), 200), "Puzzle 1 solved")
	await free_to_move()

	# Puzzle 2.
	await depth(0.0)
	await walk(36.0, true)
	await approach(&"move_left")
	var lid: ShinyLid = c.lid
	await drag(&"move_left", func(): return lid.global_position.y < 0.8)
	await wait(40)
	check(lid.global_position.y < 0.8, "the lid falls off the table", [lid.global_position, p.global_position])
	await depth(1.6)
	await walk(30.0)
	await walk(lid.global_position.x - 0.9)
	await depth(0.0)
	await approach(&"move_right")
	check(await drag(&"move_left", func(): return lid.global_position.x < 31.2), "the lid is in the moonlight", [lid.global_position, p.global_position])
	var puzzle: Puzzle = c.get_node("Moonlight")
	press(&"grab", true)
	await wait(3)
	press(&"move_away", true)
	var seen := [false, false, false]
	for i in 400:
		await physics_frame
		for n in 3:
			if puzzle.drawings[n].visible and puzzle.drawings[n].get_child(0).material_override.albedo_color.a > 0.9:
				seen[n] = true
	release()
	check(seen == [true, true, true], "the light shows all three drawings", [seen, lid.aim])
	await wait(10)
	await depth(1.6)
	await walk(41.4, true)
	check(game.is_marked("seen", "c1_scare"), "chalk writes by itself")
	await depth(-1.3)
	await walk(48.6, true)
	check(p.global_position.y > 4.6, "on the teacher's desk", p.global_position)
	await tap(&"grab")
	await wait(25)
	await tap(&"grab")
	await wait(5)
	check(p.control and c.get_node("Lock")._user == null, "lets go of the lock with one press")
	await wait(20)
	await dial(c.get_node("Lock"))
	check(await until(func(): return game.is_marked("solved", "c1_p2"), 60), "Puzzle 2 solved", c.get_node("Lock").text())
	await free_to_move()
	check(p.carried != null, "he carries the key")

	# The second light, and a caught player.
	await walk(54.4)
	await depth(-2.1)
	await walk(55.0)
	check(game.is_marked("lights", "c1_bin"), "light behind the dustbin", p.global_position)
	await walk(54.2)
	await depth(0.6)
	press(&"move_right", true)
	var attack: HorrorAttack = c.get_node("Attack1")
	check(await until(func(): return attack.state == HorrorAttack.State.ATTACKING, 900), "Attack 1 comes")
	release()
	check(await until(func(): return game.busy, 600), "he can be caught")
	await free_to_move()
	c = game.chapter
	check(p.carried != null and p.global_position.x > 56.0, "comes back with the key", p.global_position)
	await escape("Attack1")

	# Puzzle 3. First the wrong way, then the right way.
	await depth(1.6)
	await walk(64.0)
	await tap(&"grab")
	await wait(20)
	check(p.carried == null, "puts the key down")
	await walk(65.6)
	await depth(-1.0)
	await walk(68.0)
	var drawers: Array = c.get_node("Door").drawers
	check(drawers[1].can_be_held(p.global_position), "reaches the second drawer")
	p._block = null
	for drawer: Drawer in [drawers[1]]:
		drawer.global_position.x = drawer.closed_x - 2.8
		c.get_node("Door").check_drawer(drawer)
	await wait(80)
	check(drawers[1].out() < 0.05, "a high drawer too far out closes everything", drawers[1].out())
	await approach(&"move_right")
	check(await drag(&"move_left", func(): return drawers[0].out() > 3.3), "first drawer comes out", drawers[0].out())
	for i in 3:
		await walk([65.6, 66.3, 67.05][i], true)
		await approach(&"move_right")
		check(await drag(&"move_left", func(): return drawers[i + 1].out() > [2.5, 1.75, 1.0][i]), "drawer %d comes out" % (i + 2),
				[drawers[i + 1].out(), p.global_position])
	await walk(63.0)
	await depth(1.6)
	await walk(64.1)
	await tap(&"grab")
	await wait(5)
	check(p.carried != null, "takes the key again", p.global_position)
	await walk(63.6)
	await depth(-1.0)
	await walk(70.9, true)
	check(p.global_position.y > 3.3, "carries the key up the drawers", p.global_position)
	check(p.carried == null and c.get_node("KeyHandle").visible, "the key is in the lock")
	await walk(71.3)
	await tap(&"jump")
	check(await until(func(): return p.state == Player.State.SWING, 60), "hangs on the key", p.global_position)
	for i in 900:
		if game.is_marked("solved", "c1_p3"):
			break
		release()
		press(&"move_right" if c.get_node("KeyHandle").angular_speed >= 0.0 else &"move_left", true)
		await physics_frame
	release()
	check(game.is_marked("solved", "c1_p3"), "Puzzle 3 solved")
	await free_to_move()

	# Outside.
	press(&"move_right", true)
	await escape("Attack2")
	await free_to_move()
	press(&"move_right", true)
	check(await until(func(): return game.chapter.story.playing, 900), "Scene 2 begins", p.global_position)
	release()
	check(await until(func(): return hud.memory_text() == "Memory 0.5%", 900), "Memory 0.5%", hud.memory_text())
	check(await until(func(): return loader.busy, 1500), "the chapter ends")
	await until(func(): return not loader.busy, 900)
	check(1 in SaveStore.read(game.path)["data"]["finished"] or 1.0 in SaveStore.read(game.path)["data"]["finished"], "Chapter 1 is finished")
	check(SaveStore.read(game.path)["data"]["lights"].size() == _lights(2), "both lights are kept")


# --- Chapter 2 ------------------------------------------------------------------------------

func ticking_door(doors: BellDoors) -> int:
	# Finds the door the way a player does: walks past each one and watches the watch.
	for i in doors.places.size():
		await walk(doors.places[i].x, false, true)
		for k in 50:
			if p.watch.is_ticking() and p.watch.strength >= 0.0 and absf(p.global_position.x - doors.places[doors.right].x) < 1.2:
				return i
			await physics_frame
	return -1


func open_door(doors: BellDoors, number: int) -> void:
	await walk(doors.places[number].x, false, true)
	await depth(-1.6)
	await tap(&"grab")


func _chapter_2() -> void:
	await open(2)
	await free_to_move()
	var c: Chapter = game.chapter
	var doors: BellDoors = c.get_node("SixDoors")
	var puzzle: Puzzle = c.get_node("Doors")

	# Puzzle 4: one wrong door, then three right ones.
	await open_door(doors, (doors.right + 1) % 6)
	await wait(60)
	check(absf(p.global_position.x) < 1.0 and puzzle.turn == 0, "a wrong door leads back to the start", p.global_position)
	for turn in 3:
		await until(func(): return _ready_to_play() and doors.active, 300)
		for attempt in 4:
			var found := await ticking_door(doors)
			if found < 0:
				continue
			await open_door(doors, found)
			await wait(4)
			if puzzle.turn > turn:
				break
		check(puzzle.turn == turn + 1, "right door %d" % (turn + 1), [puzzle.turn, p.global_position])
	check(await until(func(): return game.is_marked("solved", "c2_p4"), 200), "Puzzle 4 solved")
	await free_to_move()

	# Attack 3: the mop first, then the zombie.
	press(&"move_right", true)
	check(await until(func(): return game.is_marked("seen", "c2_mop"), 600), "the mop falls")
	check(c.get_node("Attack3").state == HorrorAttack.State.WAITING, "the mop comes before the zombie")
	press(&"move_right", true)
	await escape("Attack3")
	await walk(48.6)
	await depth(-1.75)
	check(game.is_marked("lights", "c2_locker"), "light in the last locker", p.global_position)
	await depth(0.3)

	# Puzzle 5: three noises, hide, and then the mats.
	var shoes: GiantShoes = c.get_node("Shoes")
	var boards: NoisyFloor = c.get_node("Boards")
	await walk(54.6)
	await walk(53.3)
	await walk(54.6)
	check(await until(func(): return shoes.state != GiantShoes.State.AWAY, 60), "three noises bring the shoes", boards.count)
	await walk(56.5, false, true)
	await depth(-1.2)
	await tap(&"grab")
	check(p.hidden, "hides in a locker", p.global_position)
	check(await until(func(): return shoes.state == GiantShoes.State.AWAY, 1200) and not game.busy, "the shoes leave")
	check(boards.count == 0, "it is quiet again")
	await tap(&"grab")
	await wait(20)
	check(not p.hidden and p.state == Player.State.NORMAL, "comes out of the locker with one press")
	await depth(0.3)
	await walk(50.7, false, true)
	if shoes.state != GiantShoes.State.AWAY:  # The way back also made noise.
		await walk(51.4)
		await depth(-1.2)
		await tap(&"grab")
		await until(func(): return shoes.state == GiantShoes.State.AWAY, 1200)
		await tap(&"grab")
		await wait(20)
		await depth(0.3)
	var before := boards.count
	await _cross_on_mats(boards)
	check(boards.count == before, "mats make no noise", boards.count)
	check(await until(func(): return game.is_marked("solved", "c2_p5"), 200), "Puzzle 5 solved", p.global_position)
	await free_to_move()

	# The small scare, and Puzzle 6.
	await walk(74.0)
	check(game.is_marked("seen", "c2_scare"), "the photos turn")
	await walk(74.6)
	press(&"move_away", true)
	check(await until(func(): return p.state == Player.State.CLIMB, 120), "takes the pipe", p.global_position)
	check(await until(func(): return p.state == Player.State.NORMAL and p.is_on_floor(), 700), "climbs to the clock", p.global_position)
	release()
	check(p.global_position.y > 10.0, "stands on the ledge", p.global_position)
	await walk(80.4)
	check(game.is_marked("lights", "c2_clock"), "light behind the clock", p.global_position)
	await walk(76.2)
	var clock: GiantClock = c.get_node("Clock")
	await tap(&"grab")
	check(p.state == Player.State.HELD, "holds the long hand", p.global_position)
	await wait(20)
	press(&"move_right", true)
	await until(func(): return clock.hour > 10.0, 600)
	release()
	await wait(80)
	check(not game.is_marked("solved", "c2_p6"), "10 o'clock is wrong")
	press(&"move_right", true)
	await until(func(): return clock.hour >= 10.98, 600)
	release()
	check(await until(func(): return game.is_marked("solved", "c2_p6"), 120), "Puzzle 6 solved", clock.hour)
	await free_to_move()

	# Attack 4 and Scene 3.
	press(&"move_right", true)
	await escape("Attack4")
	await free_to_move()
	press(&"move_right", true)
	check(await until(func(): return game.chapter.story.playing, 900), "Scene 3 begins")
	release()
	await free_to_move(5000)

	# Puzzle 7: first too slow, then the run.
	c = game.chapter
	check(not p.torch.is_on, "the torch dies")
	check(await until(func(): return game.busy, 1500), "the dark can catch him")
	c = null
	await wait(90)
	await free_to_move()
	c = game.chapter
	check(p.global_position.x > 100.0 and not c.story.playing, "starts again after the scene", p.global_position)
	press(&"run", true)
	press(&"move_right", true)
	var trolley: Trolley = c.get_node("Trolley")
	var rode := false
	for i in 1500:
		if p.global_position.x > 162.5 or game.busy:
			break
		var x := p.global_position.x
		press(&"jump", (x > 113.4 and x < 114.6) or (x > 119.4 and x < 120.6))
		press(&"crouch", x > 127.0 and x < 130.6)
		rode = rode or trolley.speed > 0.0
		await physics_frame
	release()
	check(not game.busy and p.global_position.x > 162.0, "runs from the dark", p.global_position)
	check(rode, "rides the trolley")
	await wait(20)
	var last: BellDoors = c.get_node("LastDoors")
	await open_door(last, 3)
	await wait(5)
	check(not game.is_marked("solved", "c2_p7"), "the library door is locked")
	await depth(0.3)
	await walk(170.6)
	press(&"move_right", true)
	press(&"jump", true)
	check(await until(func(): return p.state == Player.State.SWING, 90), "pulls the bell rope", p.global_position)
	release()
	check(not last.locked and last.right != 3, "the doors change")
	await wait(20)
	await tap(&"jump")
	await wait(60)
	var found := await ticking_door(last)
	check(found == last.right, "the watch ticks at the new door", found)
	await open_door(last, found)
	check(await until(func(): return game.is_marked("solved", "c2_p7"), 60), "Puzzle 7 solved")
	check(await until(func(): return hud.memory_text() == "Memory 2%", 2500), "Memory 2%", hud.memory_text())
	check(await until(func(): return loader.busy, 2500), "the chapter ends")
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(2 in data["finished"] or 2.0 in data["finished"], "Chapter 2 is finished")
	check(data["lights"].size() == _lights(2), "both lights are kept", data["lights"])


## Puts one mat in front, steps on it, takes the other from behind, and again.
func _cross_on_mats(boards: NoisyFloor) -> void:
	var mats: Array = game.chapter.get_node("Floor").mats
	var back: Mat = mats[0]
	var front: Mat = mats[1]
	for i in 12:
		if p.global_position.x > boards.global_position.x + boards.length - 0.4:
			break
		await walk(front.global_position.x - 0.5)
		await tap(&"grab")
		await wait(5)
		check(p.carried == back, "takes the mat behind him", [i, p.global_position, back.global_position, front.global_position])
		if p.carried != back:
			return
		await walk(front.global_position.x + 0.55)
		if game.is_marked("solved", "c2_p5"):  # Past the last board. The puzzle took the mat.
			return
		await tap(&"grab")
		await wait(45)
		check(p.carried == null, "puts the mat in front", [i, p.global_position])
		var old := back
		back = front
		front = old
	await walk(boards.global_position.x + boards.length + 1.0)


# --- Chapter 3 ------------------------------------------------------------------------------

## Jumps to a step at this side and height.
func climb_to(x: float, y: float, limit := 400) -> bool:
	for i in limit:
		if p.global_position.y > y - 0.1 and p.is_on_floor():
			release()
			await walk(x)
			await wait(20)
			return p.global_position.y > y - 0.1
		press(&"move_right", x > p.global_position.x)
		press(&"move_left", x < p.global_position.x)
		press(&"jump", i % 40 < 25)
		await physics_frame
	release()
	return false


func take(thing: Node3D) -> bool:
	await walk(thing.global_position.x - 0.1)
	await depth(thing.global_position.z + 0.75)
	await tap(&"grab")
	await wait(3)
	return p.carried == thing


func sneak(x: float) -> void:
	press(&"crouch", true)
	for i in 3000:
		var gap := x - p.global_position.x
		if absf(gap) < 0.12 or game.busy:
			break
		press(&"move_right", gap > 0.0)
		press(&"move_left", gap < 0.0)
		await physics_frame
	release()
	await wait(8)


const F := 7.6
const U := 14.6

func _chapter_3() -> void:
	match chapter_part():
		"a":
			await open(3)
			await free_to_move()
			await _library_1()
			await _library_2()
			await _library_3()
		"b":
			await open(3, {"place": [54.5, F + 0.05, 0.6], "solved": ["c3_p8", "c3_p9"], "attacks": ["c3_a5"],
					"seen": ["c3_scene_5", "c3_scene_5_start"], "lights": ["c3_book", "c3_chair"]})
			await free_to_move()
			await _library_2()
		"c":
			await open(3, {"place": [90.5, F + 0.05, 0.6], "solved": ["c3_p8", "c3_p9", "c3_p10"], "attacks": ["c3_a5", "c3_a6"],
					"seen": ["c3_scene_5", "c3_scene_5_start"], "lights": ["c3_book", "c3_chair"]})
			await free_to_move()
			await _library_3()


func _library_1() -> void:
	var c: Chapter = game.chapter
	await walk(2.4)
	await depth(-1.3)
	check(game.is_marked("lights", "c3_book"), "light in the open book", p.global_position)

	# Puzzle 8. First the wrong order, then the right one.
	var shelf: Puzzle = c.get_node("Shelf")
	await depth(0.4)
	await walk(6.0)
	await depth(-0.75)
	await tap(&"grab")
	check(shelf.low.out and not shelf.above.out, "lowest red book out, and a blue one in")
	await wait(30)
	await walk(4.6)
	await depth(-1.7)
	check(await climb_to(5.6, 2.0), "stands on the lowest book", p.global_position)
	await walk(5.45)
	await tap(&"grab")
	await wait(30)
	check(shelf.middle.out and not shelf.under.out, "the middle one too early takes the step away")
	check(await climb_to(4.7, 4.2), "on the middle book", p.global_position)
	await tap(&"grab")
	await wait(60)
	check(shelf.high.out and not shelf.middle.out, "the highest moves the step under him")
	if p.global_position.y < 1.0:
		await walk(4.6)
		await depth(-1.7)
		await climb_to(5.6, 2.0)
	await walk(5.45)
	await tap(&"grab")
	await wait(30)
	check(shelf.middle.out and shelf.high.out and shelf.low.out, "now all three stay out")
	check(await climb_to(4.7, 4.2), "on the middle book again", p.global_position)
	check(await climb_to(6.2, 5.8), "on the highest book", p.global_position)
	check(await climb_to(7.8, F), "on top of the shelf", p.global_position)
	check(await until(func(): return game.is_marked("solved", "c3_p8"), 60), "Puzzle 8 solved")
	await free_to_move()

	# Attack 5, with the edge behind him.
	press(&"move_right", true)
	for i in 400:
		press(&"jump", p.global_position.x > 11.2 and p.global_position.x < 12.4)
		if p.global_position.x > 13.6:
			break
		await physics_frame
	press(&"move_right", true)
	await escape("Attack5")
	check(p.global_position.y > F - 0.2 and p.global_position.x > 13.2, "he does not fall off the edge", p.global_position)

	# Scene 5 and Puzzle 9.
	press(&"move_right", true)
	check(await until(func(): return c.story.playing, 900), "Scene 5 begins")
	release()
	await free_to_move(5000)
	var first: Librarian = c.get_node("Librarian1")
	await sneak(33.0)
	check(first.state == Monster.State.WAITING, "she does not hear a crouching boy", first.state)
	press(&"run", true)
	press(&"move_right", true)
	check(await until(func(): return first.state == Monster.State.CHASING, 200), "she hears a running boy")
	release()
	check(await until(func(): return game.busy, 900), "she catches him")
	c = null
	first = null
	await wait(90)
	await free_to_move()
	c = game.chapter
	first = c.get_node("Librarian1")
	check(p.global_position.x < 26.0 and first.active, "starts again after the scene", p.global_position)
	await depth(0.7)
	await sneak(36.3)
	press(&"move_away", true)
	check(await until(func(): return p.global_position.y > F + 3.5 and p.is_on_floor() and p.state == Player.State.NORMAL, 500), "climbs the high shelf", p.global_position)
	release()
	await depth(-1.2)
	await approach(&"move_left")
	await drag(&"move_left", func(): return c.get_node("PushedBook").global_position.y < F + 3.0)
	await wait(40)
	check(c.get_node("PushedBook").global_position.y < F + 1.0, "pushes the book down", c.get_node("PushedBook").global_position)
	check(await until(func(): return first.state == Monster.State.BUSY, 200), "she goes to the book")
	await until(func(): return first.global_position.x < 33.0, 400)
	await walk(39.0, false, true)
	await depth(-1.2)
	await walk(49.0, false, true)
	await wait(10)
	check(game.is_marked("lights", "c3_chair"), "light under her chair", p.global_position)
	await walk(52.0, false, true)
	press(&"move_right", true)
	check(await until(func(): return game.is_marked("solved", "c3_p9"), 300), "Puzzle 9 solved", p.global_position)
	release()
	await free_to_move()


func _library_2() -> void:
	# Puzzle 10.
	var c: Chapter = game.chapter
	var tree: Puzzle = c.get_node("Tree")
	var second: Librarian = c.get_node("Librarian2")
	check(second.active and not c.get_node("Librarian1").active, "she waits in the next room")
	await depth(0.6)
	for i in 4:
		var spare: Node3D = c.get_node("Spare1")
		check(await take(spare), "takes a spare book", [i, p.global_position, spare.global_position])
		await depth(0.7)
		await tap(&"throw")
		check(await until(func(): return second.state == Monster.State.BUSY, 200), "she goes to the thrown book", i)
		await until(func(): return second._holding, 500)
		check(await take(tree.books[i]), "takes picture book %d" % (i + 1), [p.global_position, tree.books[i].global_position])
		await depth(0.4)
		await walk(tree.stands[i].x - 0.8, false, true)
		await depth(-1.0)
		p.facing = 1.0
		await tap(&"grab")
		check(await until(func(): return tree._on(tree.stands[i]) == tree.books[i] or tree.state == Puzzle.State.SOLVED, 120), "it stays on the stand", tree.books[i].global_position)
		if i < 3:
			# She comes home between him and the other books. Send her to the right.
			await depth(0.7)
			await until(func(): return second.state == Monster.State.WAITING, 1500)
			await sneak(73.0)
			press(&"crouch", true)
			await depth(-0.9)
			await tap(&"grab")
			await wait(3)
			check(p.carried == c.get_node("Spare3"), "takes the book beside her", p.global_position)
			p.facing = 1.0
			await tap(&"throw")
			check(await until(func(): return second._holding, 500), "she goes to the right", second.state)
			await depth(0.7)
			await walk(57.0, false, true)
			await until(func(): return second.state == Monster.State.WAITING, 1500)
	check(await until(func(): return game.is_marked("solved", "c3_p10"), 60), "Puzzle 10 solved")
	await free_to_move()

	# Attack 6 and the small scare.
	press(&"move_right", true)
	await escape("Attack6")


func _library_3() -> void:
	# Puzzle 11.
	var c: Chapter = game.chapter
	var lift: BookLift = c.get_node("Lift")
	for i in 3:
		await take(c.get_node("Small%d" % (i + 1)))
		check(p.carried != null, "takes small book %d" % (i + 1), p.global_position)
		await depth(0.4)
		await walk(99.3)
		await depth(-0.6)
		await tap(&"grab")
		await wait(40)
		check(lift.weight == i + 1, "%d books in the basket" % (i + 1), [lift.weight, p.global_position])
		if i == 1:
			await depth(0.9)
			await walk(103.0)
			await depth(-0.6)
			await wait(120)
			check(not lift.moving, "two books are equal")
			await depth(0.9)
		await depth(0.9)
		await walk(98.6 if i < 2 else 103.0)
	check(game.is_marked("seen", "c3_scare"), "a face looks through the books")
	await depth(-0.6)
	check(await until(func(): return game.is_marked("solved", "c3_p11"), 900), "Puzzle 11 solved", p.global_position)
	await free_to_move()
	check(p.global_position.y > U - 0.2, "he is at the top", p.global_position)
	await escape("Attack7")

	# Puzzle 12.
	press(&"move_right", true)
	check(await until(func(): return game.is_marked("seen", "c3_break"), 500), "the old shelf breaks")
	press(&"run", true)
	for i in 1500:
		var x := p.global_position.x
		if x > 149.0 or game.busy:
			break
		press(&"jump", (x > 116.9 and x < 118.6) or (x > 124.0 and x < 125.8))
		await physics_frame
	release()
	check(not game.busy and p.global_position.x > 146.0, "runs along the shelves and rides the ladder", p.global_position)
	await until(func(): return p.is_on_floor(), 60)
	await approach(&"move_right")
	await drag(&"move_right", func(): return c.get_node("LastShelf").position.x > 151.8)
	check(await until(func(): return game.is_marked("solved", "c3_p12"), 600), "Puzzle 12 solved", [p.global_position, game.busy])
	await free_to_move()
	press(&"move_right", true)
	check(await until(func(): return hud.memory_text() == "Memory 10%", 3000), "Memory 10%, past the crying Librarian", [hud.memory_text(), p.global_position])
	release()
	check(await until(func(): return loader.busy, 2500), "the chapter ends")
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(3 in data["finished"] or 3.0 in data["finished"], "Chapter 3 is finished")
	check(data["lights"].size() == _lights(2), "both lights are kept", data["lights"])


# --- Chapter 4 ------------------------------------------------------------------------------

func _chapter_4() -> void:
	var before_exam := {"place": [46.4, 0.05, 1.4], "solved": ["c4_p13"]}
	var room := {"place": [123.4, 0.05, 1.2], "solved": ["c4_p13", "c4_p14"], "attacks": ["c4_a8", "c4_a9"], "seen": ["c4_down"], "lights": ["c4_stage"]}
	var flood := {"place": [148.0, 0.05, 1.2], "solved": ["c4_p13", "c4_p14", "c4_p15"], "attacks": ["c4_a8", "c4_a9"], "lights": ["c4_stage"]}
	match chapter_part():
		"a":
			await open(4)
			await free_to_move()
			await _hall_1()
			await _hall_2()
			await _hall_3()
			await _hall_4()
		"b":
			await open(4, before_exam)
			await free_to_move()
			await _hall_2()
		"c":
			await open(4, room)
			await free_to_move()
			await _hall_3()
		"d":
			await open(4, flood)
			await _hall_4()


## Waits until the eye has just left this part of the hall.
func eye_leaves(eye: Watcher, x: float) -> void:
	await until(func(): return eye.looks_at() == eye.part_of(x), 900)
	await until(func(): return eye.looks_at() != eye.part_of(x), 900)
	await wait(6)


func run_to_desk(eye: Watcher, x: float) -> void:
	await eye_leaves(eye, x)
	await walk(x - 2.6, false, true)
	await depth(-0.4)


func _hall_1() -> void:
	var c: Chapter = game.chapter
	var eye: Watcher = c.get_node("Watcher")
	await tap(&"torch")
	check(not p.torch.is_on, "the torch is off")
	press(&"move_right", true)
	check(await until(func(): return game.busy, 900), "he is seen when he only walks")
	release()
	c = null
	eye = null
	await wait(90)
	await free_to_move()
	c = game.chapter
	eye = c.get_node("Watcher")
	if p.torch.is_on:
		await tap(&"torch")
	for x: float in [5.0, 10.5, 16.0]:
		await until(func(): return eye.looks_at() == 0, 900)
		await until(func(): return eye.looks_at() != 0, 900)
		await depth(1.5)
		await walk(x - 1.0, false, true)
		await depth(-0.4)
		await wait(10)
		check(eye.is_covered(p), "hidden behind the desk at %.1f" % x, p.global_position)
	await until(func(): return eye.looks_at() == 0, 900)
	await until(func(): return eye.looks_at() != 0, 900)
	await depth(1.6)
	await approach(&"move_right")
	check(await drag(&"move_right", func(): return c.get_node("SchoolBag").position.x > 31.8, 2400), "pushes the bag past the open desks", [c.get_node("SchoolBag").position, p.global_position, game.busy])
	for x: float in [35.0, 39.5]:
		if x < 36.0:  # Around the bag on the inside, while he looks to the far left.
			await until(func(): return eye.looks_at() != 0, 900)
			await until(func(): return eye.looks_at() == 0, 900)
			await depth(-0.4)
		else:
			await until(func(): return eye.looks_at() == 2, 900)
			await until(func(): return eye.looks_at() != 2, 900)
			await depth(1.7)
		await walk(x - 1.0, false, true)
		await depth(-0.4)
		await wait(10)
		check(eye.is_covered(p), "hidden near the end at %.1f" % x, p.global_position)
	await until(func(): return eye.looks_at() == 2, 900)
	await until(func(): return eye.looks_at() != 2, 900)
	await depth(1.6)
	press(&"run", true)
	press(&"move_right", true)
	check(await until(func(): return game.is_marked("solved", "c4_p13"), 300), "Puzzle 13 solved", p.global_position)
	release()
	await free_to_move()


func _hall_2() -> void:
	var c: Chapter = game.chapter
	var eye: Watcher = c.get_node("Watcher")
	if p.torch.is_on:
		await tap(&"torch")
	await until(func(): return eye.looks_at() == 2, 900)
	await until(func(): return eye.looks_at() != 2, 900)
	await depth(1.4)  # Around the desk that hides him.
	press(&"move_right", true)
	await until(func(): return c.get_node("Attack8").state != HorrorAttack.State.WAITING, 200)
	release()
	await escape("Attack8")
	check(not game.busy, "the Watcher did not see the jump")
	await until(func(): return eye.looks_at() == 2, 900)
	await until(func(): return eye.looks_at() != 2, 900)
	await depth(1.8)
	await walk(63.8, false, true)
	check(not game.busy, "reaches the stage", p.global_position)
	await depth(-1.5)
	check(game.is_marked("lights", "c4_stage"), "light under the stage", p.global_position)

	# Puzzle 14. First he writes the wrong name.
	await depth(0.8)
	await walk(77.3)
	await depth(-0.6)
	await tap(&"grab")
	check(await until(func(): return p.global_position.x < 72.5, 400), "writing Arjun sends him back", p.global_position)
	await free_to_move()
	var puzzle: Puzzle = c.get_node("Exam")
	c.get_node("Ring7").use(p)
	check(not game.is_marked("solved", "c4_p14"), "the ring does not open before the exam is finished")
	for i in 3:
		await depth(0.8)
		check(await take(puzzle.papers[i]), "takes paper %d" % (i + 1), [p.global_position, puzzle.papers[i].global_position])
		await depth(0.8)
		await walk(90.6, false, true)
		await tap(&"grab")
		await wait(5)
		check(puzzle.on_floor == i + 1, "part %d of the map" % (i + 1), puzzle.on_floor)
	check(puzzle.map.visible, "the map shows the desk")
	await walk(105.9)
	check(game.is_marked("seen", "c4_scare"), "the chairs move together")
	await depth(-0.6)
	await tap(&"grab")
	check(await until(func(): return game.is_marked("solved", "c4_p14"), 60), "Puzzle 14 solved", p.global_position)
	await free_to_move()
	await escape("Attack9")
	press(&"move_right", true)
	check(await until(func(): return p.global_position.x > 120.0, 600), "goes down", p.global_position)
	release()
	await free_to_move()


func to_chair(chair: HeavyChair) -> void:
	await depth(0.9)
	await walk(chair.global_position.x, false, true)
	await depth(0.1)
	await tap(&"grab")
	await wait(5)


func take_bag(bag: Carryable) -> void:
	await depth(0.9)
	await walk(bag.global_position.x, false, true)
	await depth(0.0)
	await tap(&"grab")
	await wait(5)
	check(p.carried == bag, "takes " + bag.name, p.global_position)


func _hall_3() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Present")
	var chairs: Array = puzzle.chairs
	check(await until(func(): return puzzle.turn == 0, 200), "the first call")
	await take_bag(c.get_node("Bag2"))
	await to_chair(chairs[2])
	await take_bag(c.get_node("Bag1"))
	await to_chair(chairs[1])
	check(chairs[1].is_heavy() and chairs[2].is_heavy(), "two bags sit", [chairs[1].bag, chairs[2].bag])
	await to_chair(chairs[0])
	check(await until(func(): return puzzle.turn == 1, 200), "the second call", [p.state, puzzle.left])
	await tap(&"grab")
	await wait(20)
	await to_chair(chairs[3])
	check(await until(func(): return puzzle.turn == 2, 200), "the third call", [p.global_position, puzzle.left])
	await tap(&"grab")
	await wait(20)
	await to_chair(chairs[1])
	check(p.carried != null, "takes the bag from chair 2")
	await to_chair(chairs[3])
	await to_chair(chairs[4])
	check(await until(func(): return game.is_marked("solved", "c4_p15"), 400), "Puzzle 15 solved", [p.global_position, puzzle.left])
	await until(func(): return _ready_to_play(), 900)


func _hall_4() -> void:
	check(await until(func(): return game.chapter.story.playing, 600), "Scene 7 begins")
	await free_to_move(5000)
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Ink")
	var boat: InkBoat = c.get_node("Boat")
	await walk(147.6)
	await depth(-1.2)
	check(game.is_marked("lights", "c4_bottle"), "light in the empty bottle", p.global_position)
	await depth(0.6)
	for i in 3:
		await walk(puzzle.rulers[i].global_position.x, false, true)
		await depth(0.2)
		await tap(&"grab")
		check(puzzle.bottles == i + 1, "bottle %d is open" % (i + 1), p.global_position)
	await walk(165.8, false, true)
	check(await until(func(): return boat.user != null, 300), "he is in the boat", [p.global_position, boat.level])
	for i in 3:
		check(await until(func(): return puzzle._eye >= 0.0, 900), "the eye turns, time %d" % (i + 1), [boat.level, game.busy])
		var goal: float = puzzle.dusters[i].global_position.x
		for k in 500:
			var gap := goal - boat.global_position.x
			if absf(gap) < 1.2:
				break
			press(&"move_right", gap > 0.0)
			press(&"move_left", gap < 0.0)
			await physics_frame
		release()
		await tap(&"grab")
		check(puzzle._cloud > 0.0, "chalk cloud %d" % (i + 1), [boat.global_position, puzzle._eye])
	press(&"move_right", true)
	check(await until(func(): return boat.level > 8.38 and boat.global_position.x > 175.0, 1800), "floats to the window", [boat.level, boat.global_position])
	release()
	await tap(&"jump")
	check(await until(func(): return game.is_marked("solved", "c4_p16"), 60), "Puzzle 16 solved")
	await free_to_move()
	check(p.global_position.y > 7.8, "stands on the stone path", p.global_position)
	press(&"move_right", true)
	await escape("Attack10")
	press(&"move_right", true)
	check(await until(func(): return loader.busy, 1500), "the chapter ends", p.global_position)
	release()
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(4 in data["finished"] or 4.0 in data["finished"], "Chapter 4 is finished")
	check(data["lights"].size() == _lights(2), "both lights are kept", data["lights"])


# --- Chapter 5 ------------------------------------------------------------------------------

func _chapter_5() -> void:
	match chapter_part():
		"a":
			await open(5)
			await free_to_move()
			await _yard_1()
			await _yard_2()
			await _yard_3()
			await _yard_4()
		"b":
			await open(5, {"place": [37.0, 0.05, 1.0], "solved": ["c5_p17"], "attacks": ["c5_a11"]})
			await free_to_move()
			await _yard_2()
		"c":
			await open(5, {"place": [83.5, 0.05, 0.6], "solved": ["c5_p17", "c5_p18"], "attacks": ["c5_a11", "c5_a12"]})
			await free_to_move()
			await _yard_3(true)
		"d":
			await open(5, {"place": [124.6, 0.05, 0.6], "solved": ["c5_p17", "c5_p18", "c5_p19", "c5_p20"],
					"attacks": ["c5_a11", "c5_a12", "c5_a13"], "lights": ["c5_gift"]})
			await free_to_move()
			await _yard_4()


func climb_ladder(ladder: Climbable) -> void:
	await walk(ladder.global_position.x)
	press(&"move_away", true)
	await until(func(): return p.state == Player.State.CLIMB, 200)
	var ok := await until(func(): return p.state == Player.State.NORMAL and p.is_on_floor(), 500)
	release()
	check(ok and p.global_position.y > ladder.height - 1.2, "climbs " + ladder.name, p.global_position)


func _yard_1() -> void:
	var c: Chapter = game.chapter
	await walk(5.6)
	press(&"move_right", true)
	check(await until(func(): return game.busy, 400), "a shadow pulls him down in the dark", p.global_position)
	release()
	c = null
	await wait(90)
	await free_to_move()
	c = game.chapter
	var lamp: TurnLamp = c.get_node("Lamp1")
	await climb_ladder(lamp.get_node("Ladder"))
	await walk(6.2)
	await tap(&"grab")
	check(lamp.number == 1, "the first lamp turns", p.global_position)
	await wait(20)
	press(&"move_right", true)
	await until(func(): return p.global_position.x > 8.0, 300)
	release()
	await depth(0.6)
	lamp = c.get_node("Lamp2")
	await climb_ladder(lamp.get_node("Ladder"))
	await walk(13.1)
	await tap(&"grab")
	check(lamp.number == 1, "the second light touches the first", p.global_position)
	await wait(20)
	press(&"move_right", true)
	check(await until(func(): return game.is_marked("solved", "c5_p17"), 500), "Puzzle 17 solved", [p.global_position, game.busy])
	release()
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack11")
	await walk(38.5)
	check(game.is_marked("seen", "c5_scare"), "one swing turns toward him")


func _yard_2() -> void:
	var c: Chapter = game.chapter
	var mirrors: Array = c.get_node("Mirrors").mirrors
	for i in 3:
		await depth(1.5)
		await walk(mirrors[i].global_position.x - 1.3)
		await depth(-0.9)
		await approach(&"move_right")
		if i < 2:
			await drag(&"move_right", func(): return mirrors[i].is_placed)
		else:
			press(&"grab", true)
			await wait(3)
			press(&"move_away", true)
			await until(func(): return mirrors[i].is_placed, 300)
			release()
		check(mirrors[i].is_placed, "mirror %d sends the light on" % (i + 1), [p.global_position, mirrors[i].global_position])
	await free_to_move()
	check(game.is_marked("solved", "c5_p18"), "Puzzle 18 solved")
	press(&"move_right", true)
	await escape("Attack12")
	await depth(0.4)
	await walk(83.5)
	check(p.global_position.x > 83.0 and not game.busy, "crosses the bridge in the light", p.global_position)


## A player may push the swing first and bring the lantern later.
func _yard_3(push_first := false) -> void:
	var c: Chapter = game.chapter
	var swing: GiantSwing = c.get_node("GiantSwing")
	if not push_first:
		await _hang_lantern(swing)
	await depth(0.6)
	await walk(90.2)
	for i in 4:
		await until(func(): return swing.is_time(), 600)
		await tap(&"grab")
		check(swing.level == i + 1, "good push %d" % (i + 1), swing.level)
		await wait(100)
	if push_first:
		await _hang_lantern(swing)
	await wait(200)
	await walk(91.0)
	for i in 900:  # Jump at the seat when it comes by.
		var near := swing.grip_position().x - p.global_position.x
		if near > -1.4 and near < 0.0 and swing.angular_speed > 0.0:
			break
		await physics_frame
	press(&"jump", true)
	check(await until(func(): return p.state == Player.State.SWING, 60), "holds the swing", [p.global_position, swing.angle])
	release()
	await until(func(): return swing.angle > 0.98, 600)
	press(&"move_right", true)
	await tap(&"jump")
	check(await until(func(): return game.is_marked("solved", "c5_p19"), 200), "Puzzle 19 solved", p.global_position)
	release()
	await free_to_move()

	# Puzzle 20. A shadow of a game: watch, then copy.
	var play: CopyGame = c.get_node("CopyGame")
	press(&"move_right", true)
	check(await until(func(): return play.state != CopyGame.State.WAITING, 400), "the small shadow begins")
	release()
	for turn in 3:
		check(await until(func(): return play.state == CopyGame.State.COPYING, 900), "round %d" % (turn + 1), play.state)
		for number: int in play.order.duplicate():
			await walk(play.global_position.x + number * CopyGame.STEP)
			await tap(&"jump")
			await until(func(): return p.is_on_floor(), 90)
			await wait(4)
	check(await until(func(): return game.is_marked("solved", "c5_p20"), 300), "Puzzle 20 solved", [play.turn, play.mistakes])
	check(play.mistakes == 0 and game.is_marked("lights", "c5_gift"), "a gift for no mistakes", play.mistakes)
	await free_to_move()
	await escape("Attack13")
	press(&"move_right", true)
	check(await until(func(): return p.global_position.x > 124.0, 400), "the shadows open the way", p.global_position)
	release()


## Walks far, and jumps over the holes.
func cross(x: float) -> void:
	await depth(0.7)
	press(&"run", true)
	for i in 1500:
		var gap := x - p.global_position.x
		if absf(gap) < 0.2 or game.busy:
			break
		press(&"move_right", gap > 0.0)
		press(&"move_left", gap < 0.0)
		press(&"run", absf(gap) > 1.5)
		var here := p.global_position.x
		var hop := false
		for hole: Array in [[136.0, 138.0], [146.5, 148.5], [157.5, 159.5], [167.5, 169.5]]:
			hop = hop or (gap > 0.0 and here > hole[0] - 0.7 and here < hole[1]) or (gap < 0.0 and here < hole[1] + 0.7 and here > hole[0])
		press(&"jump", hop)
		await physics_frame
	release()
	await until(func(): return p.is_on_floor(), 90)
	await wait(8)


func _yard_4() -> void:
	var c: Chapter = game.chapter
	var radio: OldRadio = c.get_node("Radio")
	var puzzle: Puzzle = c.get_node("Repair")
	await cross(125.9)
	await climb_ladder(c.get_node("SlideLadder"))
	await walk(127.7)
	check(game.is_marked("lights", "c5_slide"), "light at the top of the slide", p.global_position)
	await depth(0.7)
	await until(func(): return p.is_on_floor(), 120)
	for title: String in ["Battery", "Speaker", "Antenna", "Wire"]:
		var thing: Carryable = c.get_node(title)
		if title == "Antenna":
			await cross(163.8)
			await climb_ladder(c.get_node("Frame"))
			await walk(165.6)
			await tap(&"grab")
			await wait(3)
		else:
			await cross(thing.global_position.x - 0.1)
			await take(thing)
		check(p.carried == thing, "takes the " + title, [p.global_position, thing.global_position])
		if title == "Antenna":
			await depth(0.7)
			await until(func(): return p.is_on_floor(), 120)
		await cross(152.0)
		await depth(-0.3)
		await tap(&"grab")
		await wait(5)
		check(title in radio.inside, title + " is in the radio", p.global_position)
	puzzle.oil = 0.5
	await cross(155.5)
	check(await until(func(): return puzzle.oil > 50.0, 200) and not game.busy, "an empty lantern brings him back to a fire", p.global_position)
	await free_to_move()
	await cross(152.0)
	await depth(-0.3)
	await until(func(): return p.is_on_floor(), 60)
	await wait(10)
	await tap(&"grab")
	check(radio.user == p, "his hands know what to do", p.global_position)
	press(&"move_right", true)
	await until(func(): return radio.aim > OldRadio.MOON - 0.03, 400)
	release()
	check(await until(func(): return game.is_marked("solved", "c5_p21"), 120), "Puzzle 21 solved", radio.aim)
	check(await until(func(): return hud.memory_text() == "Memory 25%", 5000), "Memory 25%", hud.memory_text())
	check(await until(func(): return loader.busy, 1500), "the chapter ends")
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(5 in data["finished"] or 5.0 in data["finished"], "Chapter 5 is finished")
	check(data["lights"].size() == _lights(2), "both lights are kept", data["lights"])


func _hang_lantern(swing: GiantSwing) -> void:
	check(await take(game.chapter.get_node("Lantern")), "takes the lantern", p.global_position)
	await depth(0.6)
	await walk(90.2)
	await tap(&"grab")
	check(swing.has_lantern(), "hangs it on the swing", p.global_position)
	await wait(10)


# --- Chapter 6 ------------------------------------------------------------------------------

func _chapter_6() -> void:
	match chapter_part():
		"a":
			await open(6)
			await free_to_move()
			await _lab_1()
			await _lab_2()
			await _lab_3()
			await _lab_4()
			await _lab_5()
		"b":
			await open(6, {"place": [41.0, 0.05, 0.6], "solved": ["c6_p22"], "attacks": ["c6_a14"]})
			await free_to_move()
			await _lab_2()
		"c":
			await open(6, {"place": [77.0, 0.05, 1.2], "solved": ["c6_p22", "c6_p23"], "attacks": ["c6_a14", "c6_a15"]})
			await free_to_move()
			await _lab_3()
		"d":
			await open(6, {"place": [107.0, 0.05, 0.6], "solved": ["c6_p22", "c6_p23", "c6_p24"],
					"attacks": ["c6_a14", "c6_a15"]})
			await free_to_move()
			await _lab_4()
		"lost":
			await _lab_lost_things()
		"e":
			await open(6, {"place": [147.0, 0.05, 0.6], "solved": ["c6_p22", "c6_p23", "c6_p24", "c6_p25"],
					"attacks": ["c6_a14", "c6_a15", "c6_a16"], "lights": ["c6_ice"]})
			await free_to_move()
			await _lab_5()


func use_at(x: float, z := -0.4) -> void:
	await depth(0.8)
	await walk(x)
	await depth(z)
	await tap(&"grab")
	await wait(6)


func _lab_1() -> void:
	var c: Chapter = game.chapter
	var doors: Array = c.get_node("Doors").doors  # Left socket's door, then the right one's.
	check(await take(c.get_node("Battery")), "takes the battery", p.global_position)
	await use_at(12.4)
	check(await until(func(): return doors[1].is_open(), 200), "the right door opens", p.global_position)
	await depth(0.9)
	await walk(14.2)
	await depth(-1.1)
	await approach(&"move_right")
	var chair: PushBlock = c.get_node("MetalChair")
	check(await drag(&"move_right", func(): return chair.global_position.x > 18.5), "the chair is in the door", chair.global_position)
	await use_at(12.4)
	check(p.carried != null, "takes the battery out", p.global_position)
	await wait(100)
	check(doors[1].up > 1.8 and doors[1].up < 2.2, "the chair stops the door", doors[1].up)
	await use_at(5.6)
	check(await until(func(): return doors[0].is_open(), 200), "the left lab opens the second door", p.global_position)
	await depth(0.9)
	press(&"move_right", true)
	check(await until(func(): return game.is_marked("solved", "c6_p22"), 900), "Puzzle 22 solved", p.global_position)
	release()
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack14")


func _pour(bottle: String, x: float) -> void:
	await depth(-0.8)
	check(await take(game.chapter.get_node(bottle)), "takes the " + bottle, p.global_position)
	await use_at(x)


func _lab_2() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Colours")
	await _pour("BlueBottle", 45.6)
	check(puzzle.poured == ["blue", ""], "blue on the left", puzzle.poured)
	await _pour("RedBottle", 54.4)
	check(puzzle.poured == ["blue", "red"], "red on the right", puzzle.poured)
	await use_at(51.6)
	check(puzzle.kind(0) == "green" and puzzle.kind(1) == "red", "all the yellow goes left", [puzzle.kind(0), puzzle.kind(1)])
	check(await until(func(): return puzzle.full, 400), "the tank fills again")
	await _pour("BlueBottle", 45.6)
	await _pour("RedBottle", 54.4)
	await use_at(48.4)
	check(puzzle.pipe == 0, "the pipe is in the middle", puzzle.pipe)
	await use_at(51.6)
	check(await until(func(): return game.is_marked("solved", "c6_p23"), 60), "Puzzle 23 solved", [puzzle.kind(0), puzzle.kind(1)])
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack15")
	press(&"move_right", true)
	await until(func(): return p.global_position.x > 77.0, 400)
	release()


func _lab_3() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Heat")
	await use_at(88.9)
	check(puzzle.filled, "the tank is full", p.global_position)
	await use_at(92.6)
	check(puzzle.heat == 1, "the heat goes right", p.global_position)
	check(game.is_marked("seen", "c6_scare"), "a hand hits the glass")
	await wait(60)
	var key: Carryable = c.get_node("LabKey")
	check(key.global_position.y < 0.6, "the key falls down", key.global_position)
	await depth(0.6)
	await walk(102.6)
	await depth(-1.0)
	check(game.is_marked("lights", "c6_ice"), "the light in the ice", p.global_position)
	await depth(key.global_position.z + 0.2)
	check(await take(key), "takes the key", [p.global_position, key.global_position])
	await depth(0.9)
	await walk(88.4)
	await depth(-1.2)
	await walk(80.0, true)
	check(p.global_position.y > 5.0, "climbs the ice to the shelf", p.global_position)
	await walk(77.6)
	await tap(&"grab")
	await wait(4)
	if p.carried == null:
		await take(key)
	check(not game.is_marked("solved", "c6_p24"), "the icy lid is closed")
	await walk(80.0)
	await tap(&"grab")
	await wait(4)
	check(puzzle.heat == -1 and puzzle.lid_open, "the chain sends the heat back", p.global_position)
	if p.carried == null:
		await take(key)
	check(p.carried == key, "the key is still his", key.global_position)
	await walk(77.6)
	await tap(&"grab")
	check(await until(func(): return game.is_marked("solved", "c6_p24"), 60), "Puzzle 24 solved", p.global_position)
	await free_to_move()


func _lab_4() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Trays")
	# First with the watch on: nothing flies.
	await use_at(109.2)
	check(await until(func(): return puzzle.step == 0, 700), "the tray does not fly with the watch on", puzzle.step)
	check(not puzzle.watch_off, "he still has the watch")
	await depth(0.2)
	await walk(112.4)
	await tap(&"grab")
	check(puzzle.watch_off, "the watch is on the tray", p.global_position)
	await use_at(109.2)
	await depth(0.0)
	await walk(113.0)
	check(await until(func(): return puzzle.step == 3, 1200), "the tray stops in the middle", [puzzle.step, p.global_position])
	check(p.global_position.y > 2.0, "he is on the tray", p.global_position)
	await walk(118.2)
	var second: FlyingTray = c.get_node("Tray2")
	await until(func(): return second.global_position.x > 125.0, 600)
	await until(func(): return second.global_position.x < 121.0, 600)
	press(&"move_right", true)
	press(&"run", true)
	press(&"jump", true)
	await until(func(): return p.global_position.x > 120.0, 60)
	release()
	check(await until(func(): return puzzle.second_step >= 2, 90), "jumps to the second tray", p.global_position)
	check(await until(func(): return puzzle.step == 5, 1500), "the first tray also comes to the exit", puzzle.step)
	await walk(131.4)
	check(p.global_position.y > -0.2, "stands at the exit", p.global_position)
	await depth(-0.6)
	await tap(&"grab")
	check(await until(func(): return game.is_marked("solved", "c6_p25"), 60), "takes his watch: Puzzle 25 solved", p.global_position)
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack16")
	await walk(147.0)


func _lab_5() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("SixTvs")
	check(puzzle.order() == [5, 1, 3, 2, 0, 4], "six TVs in a wrong order", puzzle.order())
	await use_at(175.4)
	check(puzzle.eye_time > 10.0, "a wrong order brings the dark", puzzle.eye_time)
	check(await until(func(): return game.busy, 1000), "the eye sees him when he does not hide")
	await free_to_move()
	c = game.chapter
	puzzle = c.get_node("SixTvs")
	check(puzzle.order() == [5, 1, 3, 2, 0, 4], "the TVs are where he left them", puzzle.order())
	# Swap them one after the other: 5 goes away first, and each place gets its own TV.
	for i in 6:
		var from: int = puzzle.order().find(i)
		if from == i:
			continue
		await use_at(c.STANDS[from])
		await use_at(c.STANDS[i])
		if p.carried:
			await use_at(c.STANDS[from])
		check(puzzle.order()[i] == i, "TV %d is in its place" % (i + 1), puzzle.order())
		if i == 0:
			await use_at(175.4)
			press(&"run", true)
			await depth(0.8)
			await walk(163.2, false, true)
			await depth(-0.8)
			await tap(&"grab")
			check(p.hidden, "hides in time", [p.global_position, puzzle.eye_time])
			check(await until(func(): return puzzle.eye_time <= 0.0, 1200) and not game.busy, "the eye goes away")
			await tap(&"grab")
			await wait(20)
	await depth(-0.9)
	await walk(172.9)
	await depth(-1.6)
	check(game.is_marked("lights", "c6_tv"), "light behind the last TV", p.global_position)
	await use_at(175.4)
	check(await until(func(): return game.is_marked("solved", "c6_p26"), 60), "Puzzle 26 solved", puzzle.order())
	check(await until(func(): return "Voice" in hud.words() or "Boy:" in hud.words() or "Teacher" in hud.words(), 1500), "Scene 9 begins", hud.words())
	check(await until(func(): return hud.memory_text() == "Memory 50%", 3000), "Memory 50%", hud.memory_text())
	check(await until(func(): return "Mr. Kael: You should" in hud.words(), 3000), "his name is Mr. Kael now", hud.words())
	check(await until(func(): return "Aran: My name" in hud.words(), 3000), "and he is Aran", hud.words())
	check(await until(func(): return loader.busy, 3000), "the chapter ends")
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(6 in data["finished"] or 6.0 in data["finished"], "Chapter 6 is finished")
	check(data["lights"].size() == _lights(2), "both lights are kept", data["lights"])


## Nothing a puzzle needs can be lost, and Aran cannot lock himself in.
func _lab_lost_things() -> void:
	await open(6, {"place": [14.2, 0.05, -1.1]})
	await free_to_move()
	var battery: Carryable = game.chapter.get_node("Battery")
	battery.let_go(Vector3(20.4, 0.4, 0.5), Vector3.ZERO)
	await wait(60)
	check(battery.global_position.x < 18.0, "a battery behind closed doors comes back", battery.global_position)
	var chair: PushBlock = game.chapter.get_node("MetalChair")
	var door: PowerDoor = game.chapter.get_node("Door1")
	door.up = 1.95
	door.position.y += 1.95
	var real := door.blocked
	door.blocked = func(): return 1.95
	await wait(3)
	chair.global_position.x = 18.6
	await wait(3)
	door.blocked = real
	p.return_to(Vector3(20.0, 0.05, -1.1))
	await wait(20)
	await approach(&"move_left")
	await drag(&"move_left", func(): return chair.global_position.x < 17.8, 200)
	check(chair.global_position.x > 18.0, "he cannot push the chair out and lock himself in", [chair.global_position, p.global_position])
	await open(6, {"place": [88.0, 0.05, 1.2], "solved": ["c6_p22", "c6_p23"], "attacks": ["c6_a14", "c6_a15"]})
	await free_to_move()
	var puzzle: Puzzle = game.chapter.get_node("Heat")
	puzzle.fill()
	puzzle.send(1)
	await wait(30)
	var key: Carryable = game.chapter.get_node("LabKey")
	key.let_go(Vector3(84.9, 2.5, -1.4), Vector3.ZERO)
	await wait(40)
	puzzle.send(-1)
	await wait(60)
	check(key.global_position.z > 0.0 and key.global_position.y < 1.0, "a key on melting ice falls where he can take it", key.global_position)


# --- Chapter 7 ------------------------------------------------------------------------------

const C7 := ["c7_p27", "c7_p28", "c7_p29", "c7_p30"]
const A7 := ["c7_a17", "c7_a18", "c7_a19", "c7_a20"]


func _chapter_7() -> void:
	match chapter_part():
		"a":
			await open(7)
			await free_to_move()
			await _bed_1()
			await _bed_2()
			await _bed_3()
			await _bed_4()
			await _bed_5()
		"b":
			await open(7, {"place": [50.0, 0.05, 0.9], "solved": C7.slice(0, 1), "attacks": A7.slice(0, 1), "seen": ["c7_scene_10", "c7_scene_10_start"]})
			await free_to_move()
			await _bed_2()
		"c":
			await open(7, {"place": [74.0, -9.95, 0.9], "solved": C7.slice(0, 2), "attacks": A7.slice(0, 2)})
			await free_to_move()
			await _bed_3()
		"d":
			await open(7, {"place": [98.0, -9.95, 0.9], "solved": C7.slice(0, 3), "attacks": A7.slice(0, 3)})
			await free_to_move()
			await _bed_4()
		"e":
			await open(7, {"place": [135.0, -9.95, 0.9], "solved": C7.slice(0, 4), "attacks": A7.slice(0, 4), "lights": ["c7_pillow", "c7_sam"]})
			await free_to_move()
			await _bed_5()


## Waits under this bed until the Warden is gone.
func hide_under(bed: GiantBed, gone: Callable, limit := 2400) -> void:
	await walk(bed.global_position.x, false, true)
	await depth(-1.4)
	check(await until(gone, limit) and not game.busy, "hides under " + bed.name, p.global_position)
	await depth(0.9)


func _bed_1() -> void:
	var c: Chapter = game.chapter
	press(&"move_right", true)
	check(await until(func(): return "Warden: One" in hud.words(), 1500), "Scene 10: he counts", hud.words())
	release()
	await free_to_move()
	var puzzle: Puzzle = c.get_node("Twelve")
	await depth(-0.6)
	await walk(-2.4)
	await tap(&"grab")
	await wait(30)
	await depth(-0.4)
	check(game.is_marked("lights", "c7_pillow"), "light in the torn pillow", p.global_position)
	await depth(0.9)
	for i in 2:
		await take(c.get_node("Pillows%d" % (i + 1)))
		check(p.carried != null, "takes two pillows", p.global_position)
		await depth(0.9)
		await walk(c.beds[[1, 4][i]].global_position.x, false, true)
		await tap(&"grab")
		await wait(10)
		check(c.beds[[1, 4][i]].is_full(), "pillows are in bed %d" % (i + 1), p.global_position)
	await hide_under(c.beds[5], func(): return not c.warden.away, 4500)
	await depth(-1.4)
	check(await until(func(): return puzzle.angry, 1500), "a bed is still empty, and he roars", puzzle.count)
	check(await until(func(): return c.warden.away, 1500) and not game.busy, "he does not look under the bed", p.global_position)
	await depth(0.9)
	await walk(c.beds[7].global_position.x)
	await tap(&"grab")
	await wait(5)
	check(p.hidden, "lies in the last bed", p.global_position)
	check(await until(func(): return "Warden: Twelve" in hud.words(), 2500), "he counts to twelve", puzzle.count)
	check(await until(func(): return game.is_marked("solved", "c7_p27"), 900), "Puzzle 27 solved")
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack17")


func _bed_2() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Sheets")
	var w: Warden = c.warden
	for i in 3:
		var n: int = [8, 6, 5][i]
		var cord: Usable = c.get_node("Cord%d" % [3, 2, 1][i])
		# Begins right after he passed.
		await hide_under(c.beds[[9, 8, 8][i]], func(): return not w.away)
		await depth(-1.4)
		check(await until(func(): return w.away, 2400) and not game.busy, "he goes past", p.global_position)
		await depth(0.6)
		await walk(cord.global_position.x, false, true)
		await tap(&"grab")
		await wait(40)
		var curtain: Carryable = c.get_node("Curtain%d" % [3, 2, 1][i])
		await take(curtain)
		check(p.carried == curtain, "has curtain %d" % (i + 1), [p.global_position, curtain.global_position])
		await depth(0.9)
		await walk(c.beds[n].global_position.x, false, true)
		await tap(&"grab")
		await wait(5)
		check(c.beds[n].cover == "curtain" and p.carried != null and String(p.carried.name).begins_with("Sheet"), "changes it for a sheet", p.global_position)
		await walk(56.0, false, true)
		await tap(&"grab")
		await wait(5)
		check(puzzle.hung == i + 1, "sheet %d is on the pipe" % (i + 1), [puzzle.hung, p.global_position])
	check(game.is_marked("seen", "c7_scare"), "a child sat up")
	await walk(57.9)
	await tap(&"grab")
	check(await until(func(): return game.is_marked("solved", "c7_p28"), 400), "Puzzle 28 solved", p.global_position)
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack18")
	await walk(74.0, true)


func _bed_3() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Steam")
	check(puzzle.lock.text() != "NILA", "the lock is closed")
	press(&"move_right", true)
	check(await until(func(): return game.busy, 1500), "he hears steps with no water", [p.global_position, c.warden.global_position])
	release()
	await free_to_move()
	c = game.chapter
	puzzle = c.get_node("Steam")
	press(&"crouch", true)
	await depth(0.4)
	var read := ""
	for i in 4:
		await sneak(c.TAPS[i])
		await tap(&"grab")
		await wait(150)
		if puzzle.letters[i].modulate.a > 0.9:
			read += puzzle.letters[i].text
		if i < 3:
			await tap(&"grab")
	check(read == "NILA", "the steam shows four letters", read)
	await walk(97.0)
	await depth(-0.6)
	await dial(c.get_node("NameLock"))
	check(await until(func(): return "Nila" in hud.words(), 200), "he knows that name", hud.words())
	check(await until(func(): return game.is_marked("solved", "c7_p29"), 600), "Puzzle 29 solved")
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack19")
	await walk(98.0)


func _bed_4() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Lockers")
	var w: Warden = c.warden
	var hides: Array = c.beds.filter(func(bed): return bed.global_position.y < -5.0 and bed.global_position.x < 130.0)
	var jobs := [["Football", 1], ["Flute", 2], ["DrawingBook", 0], ["Glasses", 3]]
	await _careful(103.0, hides, w)
	var tried_wrong := false
	for job: Array in jobs:
		var thing: Carryable = c.get_node(String(job[0]))
		await _careful(thing.global_position.x - 0.1, hides, w)
		await take(thing)
		check(p.carried == thing, "takes the " + job[0], [p.global_position, thing.global_position])
		if not tried_wrong:
			tried_wrong = true
			await _careful(c.LOCKER_X[0], hides, w)
			await depth(-0.5)
			await tap(&"grab")
			await wait(5)
			check(p.carried == thing and not puzzle.open[0], "a wrong thing stays in his hands", p.global_position)
		await _careful(c.LOCKER_X[job[1]], hides, w)
		await depth(-0.5)
		await tap(&"grab")
		await wait(6)
		check(puzzle.open[job[1]], "it belongs to " + c.NAMES[job[1]], p.global_position)
	check(await until(func(): return game.is_marked("solved", "c7_p30"), 60), "Puzzle 30 solved", puzzle.open)
	check(game.is_marked("lights", "c7_sam"), "light in Sam's locker", p.global_position)
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack20")


## Walks from bed to bed, and hides under the nearest one when the lantern comes.
func _careful(x: float, hides: Array, w: Warden) -> void:
	await depth(0.9)
	for i in 6000:
		if game.busy or p == null:
			break
		var gap := x - p.global_position.x
		if absf(gap) < 0.12:
			break
		var away := absf(w.global_position.x - p.global_position.x)
		if not w.away and away < 13.0 and (away < 6.0 or signf(p.global_position.x - w.global_position.x) == signf(w._route[mini(w._next, w._route.size() - 1)] - w.global_position.x) if not w._route.is_empty() else true):
			release()
			if p.global_position.x < 105.5:  # The washroom door is nearer than a bed.
				await walk(98.8, false, true)
				await until(func(): return game.busy or absf(w.global_position.x - 103.0) > 16.0, 1500)
				continue
			var best: GiantBed = hides[0]
			for bed: GiantBed in hides:
				if absf(bed.global_position.x - p.global_position.x) < absf(best.global_position.x - p.global_position.x):
					best = bed
			await walk(best.global_position.x, false, true)
			await depth(-1.4)
			await until(func(): return absf(w.global_position.x - p.global_position.x) > 13.0 or game.busy, 1500)
			await depth(0.9)
			continue
		press(&"run", absf(gap) > 1.5)
		press(&"move_right", gap > 0.0)
		press(&"move_left", gap < 0.0)
		await physics_frame
	release()
	await wait(4)


func _bed_5() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Shoes")
	for i in 2:
		var bed: GiantBed = puzzle.row[i]
		if i == 0:
			await depth(-1.2)
		await walk(bed.global_position.x, false, true)
		await depth(-1.2)
		check(await until(func(): return puzzle.step == 2 and puzzle.bed == bed, 900), "he stands at bed %d" % (i + 1), [puzzle.step, p.global_position])
		await wait(3)
		await walk(puzzle.laces[i].global_position.x)
		await tap(&"grab")
		check(puzzle.holding == i, "takes lace %d" % (i + 1), [p.global_position, puzzle.laces[i].global_position])
		var leg: Usable = c.get_node("Leg%dR" % (i + 1))
		await walk(leg.global_position.x)
		await tap(&"grab")
		check(puzzle.tied[i], "ties it around a bed leg", [p.global_position, leg.global_position])
	await walk(158.5, false, true)
	check(await until(func(): return puzzle.step == 6, 400) and not game.busy, "the Warden falls", puzzle.step)
	await wait(20)
	press(&"run", true)
	await walk(168.0, true, true)
	press(&"move_right", true)
	check(await until(func(): return game.is_marked("solved", "c7_p31"), 300), "Puzzle 31 solved", p.global_position)
	release()
	check(await until(func(): return "Nila: Thank you" in hud.words(), 2500), "Scene 11", hud.words())
	check(await until(func(): return hud.memory_text() == "Memory 60%", 1500), "Memory 60%", hud.memory_text())
	check(await until(func(): return loader.busy, 2500), "the chapter ends")
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(7 in data["finished"] or 7.0 in data["finished"], "Chapter 7 is finished")
	check(data["lights"].size() == _lights(2), "both lights are kept", data["lights"])


# --- Chapter 8 ------------------------------------------------------------------------------

const C8 := ["c8_p32", "c8_p33", "c8_p34", "c8_p35", "c8_p36"]
const A8 := ["c8_a21", "c8_a22", "c8_a23", "c8_a24"]
const HALL := 32.0
const TOP := 42.0


func _chapter_8() -> void:
	match chapter_part():
		"a":
			await open(8)
			await free_to_move()
			await _tower_1()
			await _tower_2()
			await _tower_3()
			await _tower_4()
			await _tower_5()
		"b":
			await open(8, {"place": [23.5, HALL + 0.05, 0.6], "solved": C8.slice(0, 1)})
			await free_to_move()
			await _tower_2()
		"c":
			await open(8, {"place": [80.0, HALL + 0.05, 0.6], "solved": C8.slice(0, 2), "attacks": A8.slice(0, 2)})
			await free_to_move()
			await _tower_3()
		"d":
			await open(8, {"place": [105.0, TOP + 0.05, 0.6], "solved": C8.slice(0, 3), "attacks": A8.slice(0, 3)})
			await free_to_move()
			await _tower_4()
		"e":
			await open(8, {"place": [136.0, TOP + 0.05, 0.6], "solved": C8.slice(0, 4), "attacks": A8.slice(0, 3),
					"seen": ["c8_scene_12", "c8_scene_12_start", "c8_fight_start", "c8_fight_talk"]})
			await free_to_move()
			await _tower_5()
		"lost":
			await _tower_mistakes()


## Steps from mat to mat, and listens at each one, until the right door ticks.
func _mats_to_door(number: int) -> void:
	var stairs: Puzzle = game.chapter.get_node("Stairs")
	var doors: BellDoors = stairs.doors[number]
	var boards: NoisyFloor = stairs.boards[number]
	var height := p.global_position.y
	await depth(0.9)
	var back: Mat = stairs.mats[number][1]
	var front: Mat = stairs.mats[number][0]
	for i in 80:
		if absf(p.global_position.y - height) > 2.0 or game.busy:
			return
		var goal: float = doors.places[doors.right].x
		if absf(p.global_position.x - goal) < 1.0 and p.watch.is_ticking() and doors.left > 2.0:
			await walk(goal)
			await depth(-1.0)
			await tap(&"grab")
			await until(func(): return absf(p.global_position.y - height) > 2.0 or game.busy, 90)
			if absf(p.global_position.y - height) > 2.0 or game.busy:
				return
			await depth(0.9)
		var side := signf(goal - p.global_position.x)
		if (front.global_position.x - back.global_position.x) * side < 0.0:  # The bell rang. Now back.
			var other := back
			back = front
			front = other
		# He stands on the front mat, takes the one behind, and puts it down ahead.
		await walk(front.global_position.x - 0.5 * side)
		await tap(&"grab")
		await wait(5)
		if p.carried != back:
			check(p.carried == null, "takes the mat behind him", [number, p.global_position, back.global_position, front.global_position])
			await walk(back.global_position.x + 0.8 * side)
			continue
		await walk(front.global_position.x + 0.5 * side)
		await tap(&"grab")
		await wait(40)
		var old := back
		back = front
		front = old
	check(false, "finds the ticking door on floor %d" % (number + 1), [p.global_position, boards.count])


func _tower_1() -> void:
	var stairs: Puzzle = game.chapter.get_node("Stairs")
	for number in 3:
		await _mats_to_door(number)
		check(await until(func(): return p.is_on_floor() and stairs.floor_now() == number + 1, 200), "climbs to floor %d" % (number + 2), p.global_position)
		await free_to_move()
	# The last floor has one mat. He throws it ahead and jumps onto it.
	var mat: Mat = stairs.mats[3][0]
	await depth(0.9)
	await walk(1.2)
	await tap(&"grab")
	await wait(4)
	check(p.carried == mat, "takes the only mat", p.global_position)
	await walk(2.4)
	await wait(10)
	await tap(&"throw")
	await wait(90)
	check(p.global_position.x < 3.0 and mat.global_position.x > 4.5, "throws the mat", mat.global_position)
	await _run_jump(2.7, mat.global_position.x)
	check(mat.is_under(p.global_position), "lands on the mat", [p.global_position, mat.global_position])
	await _run_jump(mat.global_position.x + 0.35, 10.2)
	check(p.global_position.x > 8.6 and p.global_position.y > 23.9, "jumps over the last boards", p.global_position)
	await depth(0.6)
	var last: BellDoors = stairs.doors[3]
	await until(func(): return last.left > 20.0, 2400)
	var found := await ticking_door(last)
	check(found == last.right, "the watch ticks at the right door", found)
	await open_door(last, found)
	check(await until(func(): return game.is_marked("solved", "c8_p32"), 200), "Puzzle 32 solved", p.global_position)
	await free_to_move()


## Runs to this place, jumps, and stops above the goal.
func _run_jump(from: float, to: float) -> void:
	press(&"run", true)
	press(&"move_right", true)
	await until(func(): return p.global_position.x > from, 100)
	press(&"jump", true)
	await until(func(): return p.global_position.x > to - 0.35 or (p.is_on_floor() and p.global_position.x > from + 1.0), 80)
	press(&"move_right", false)
	await until(func(): return p.is_on_floor(), 80)
	release()
	await wait(8)


func _tower_2() -> void:
	var c: Chapter = game.chapter
	press(&"move_right", true)
	var beast: HorrorAttack = c.get_node("Attack21")
	check(await until(func(): return beast.state == HorrorAttack.State.ATTACKING, 900), "Attack 21 comes")
	release()
	await wait(20)
	await _jump()
	check(beast.state == HorrorAttack.State.ATTACKING, "it turns and jumps again")
	await until(func(): return p.can_jump_back(), 60)
	await wait(6)
	await _jump()
	check(beast.state == HorrorAttack.State.LEAVING, "Attack 21 is escaped with a second jump", beast.state)
	await wait(200)
	var lamp: HandLamp = c.lamp
	var eye: TowerEye = c.get_node("Eye")
	await take(lamp)
	check(p.carried == lamp, "takes the lamp", p.global_position)
	await depth(0.7)
	# In the first part he only closes the lamp. In the middle it stands behind a pillar.
	var middle := false
	for i in 40:
		if p.global_position.x > 67.0 or game.busy:
			break
		if eye.state == TowerEye.State.AWAY:
			check(lamp.is_open(), "the lamp is open")
			await _walk_until(68.2, func(): return eye.state != TowerEye.State.AWAY)
			continue
		if eye._look == TowerEye.LONG:
			middle = true
			var near: float = eye.pillars[0]
			for x in eye.pillars:
				if absf(x - p.global_position.x) < absf(near - p.global_position.x):
					near = x
			await walk(near - 0.4 if near > p.global_position.x else near + 0.4, false, true)
			await tap(&"grab")
			await wait(10)
			check(p.carried == null and eye.is_behind(lamp.global_position.x), "the lamp stands behind the pillar", lamp.global_position)
			check(await until(func(): return eye.state == TowerEye.State.AWAY, 900) and not game.busy, "both dangers miss him", p.global_position)
			await take(lamp)
			check(p.carried == lamp, "takes the lamp again")
			await depth(0.7)
		else:
			await tap(&"torch")
			check(not lamp.is_open(), "closes the lamp")
			check(await until(func(): return eye.state == TowerEye.State.AWAY, 500) and not game.busy, "the eye does not see him", p.global_position)
			await tap(&"torch")
	check(middle, "there was a long look in the middle")
	await walk(68.2)
	check(await until(func(): return game.is_marked("solved", "c8_p33"), 200), "Puzzle 33 solved", p.global_position)
	await free_to_move()
	var spider: HorrorAttack = c.get_node("Attack22")
	press(&"move_right", true)
	check(await until(func(): return spider.state == HorrorAttack.State.WARNING, 400), "a thread falls")
	release()
	await tap(&"torch")
	check(not lamp.is_open(), "closes the lamp for the last time")
	check(await until(func(): return eye.state == TowerEye.State.AWAY, 700) and not game.busy, "waits in the dark")
	check(spider.state == HorrorAttack.State.READY, "the spider waits for the lamp", spider.state)
	await tap(&"torch")
	await escape("Attack22", 60)
	await free_to_move()
	await wait(160)
	check(p.carried == null and c._back_lamp != null, "the lamp hangs on his back")
	await walk(80.0)


func _walk_until(x: float, stop: Callable) -> void:
	press(&"move_right", true)
	await until(func(): return stop.call() or p.global_position.x > x or game.busy, 900)
	release()


func _make_ice() -> void:
	var lift: Puzzle = game.chapter.get_node("MeltingLift")
	var box: PushBlock = lift.box
	await depth(0.7)
	await walk(box.global_position.x + 0.95)
	await depth(-0.9)
	var from_left := box.global_position.x < 86.0
	check(await drag(&"move_right" if from_left else &"move_left",
			func(): return absf(box.global_position.x - 87.0) < 0.3), "moves the box under the tap", [p.global_position, box.global_position])
	await depth(0.7)
	await walk(86.0)
	await depth(-1.7)
	await walk(86.2)
	await tap(&"grab")
	check(await until(func(): return lift.filled >= 1.0, 300), "the box is full of water", [p.global_position, lift.tap_on])
	await depth(0.7)
	await walk(box.global_position.x + 0.95)
	await depth(-0.9)
	check(await drag(&"move_left", func(): return box.global_position.x < 82.9), "pushes it to the cold window", [p.global_position, box.global_position])
	check(await until(func(): return lift.frozen >= 1.0, 400), "the water freezes")


func _tower_3() -> void:
	var c: Chapter = game.chapter
	var lift: Puzzle = c.get_node("MeltingLift")
	for i in 2:
		var book: Carryable = c.get_node("Big%d" % (i + 1))
		await take(book)
		check(p.carried == book, "takes big book %d" % (i + 1), p.global_position)
		await depth(0.4)
		await walk(97.0)
		await tap(&"grab")
		check(lift.on_plate.size() == i + 1, "the book is on the plate", p.global_position)
	await depth(-1.0)
	await walk(99.4)
	await tap(&"grab")
	check(lift.gate_open, "opens the gate", p.global_position)
	await depth(0.7)
	await _make_ice()
	await depth(0.3)
	await walk(82.7)
	await depth(-0.1)
	await tap(&"grab")
	await wait(4)
	check(p.carried == lift.ice and lift.ice != null, "takes the ice", p.global_position)
	await depth(0.4)
	await walk(97.0, false, true, 1200)
	await tap(&"grab")
	check(lift.on_plate.size() == 3, "the ice is the third thing", [lift.ice_left, p.global_position])
	await walk(102.0, true, true)
	check(await until(func(): return lift.lift == 2, 900), "the lift stops halfway", lift.height)
	await wait(60)
	check(lift.on_car(), "he is on the lift", p.global_position)
	await tap(&"throw")
	check(await until(func(): return game.is_marked("solved", "c8_p34"), 900), "Puzzle 34 solved", lift.height)
	await until(func(): return not game.busy, 900)
	await escape("Attack23", 900)
	await free_to_move()
	await wait(150)
	check(p.global_position.y > TOP - 0.1 and p.global_position.x > 103.2, "out of the crushed lift", p.global_position)


## Walks through the fight, and hides behind a pillar every time he lifts his hand.
func _safe_walk(fight: KaelFight, x: float) -> void:
	await depth(-0.1)
	for i in 3000:
		if game.busy or absf(p.global_position.x - x) < 0.12:
			break
		if fight.wave != KaelFight.Wave.NONE:
			release()
			if not fight.shelters(p.global_position.x):
				await _behind_pillar()
			await until(func(): return fight.wave == KaelFight.Wave.NONE, 300)
			continue
		press(&"run", absf(p.global_position.x - x) > 1.5)
		press(&"move_right", x > p.global_position.x)
		press(&"move_left", x < p.global_position.x)
		await physics_frame
	release()
	await wait(8)


func _behind_pillar() -> void:
	await depth(-0.1)
	var near: float = KaelFight.PILLARS[0]
	for x: float in KaelFight.PILLARS:
		if absf(x - p.global_position.x) < absf(near - p.global_position.x):
			near = x
	await walk(near, false, true)


## Takes the nearest mirror and holds it before slot `slot()` until a wave comes back.
func _mirror_to(fight: KaelFight, slot: Callable, hits: int) -> void:
	for i in 60:
		if fight.hits >= hits or game.busy:
			return
		var goal: float = KaelFight.SLOTS[slot.call()]
		var mirror: PushBlock = null
		for one in fight.mirrors:
			if mirror == null or absf(one.global_position.x - goal) < absf(mirror.global_position.x - goal):
				mirror = one
		if absf(mirror.global_position.x - goal) < 0.5:
			if absf(p.global_position.x - mirror.global_position.x) > 1.1:
				await _safe_walk(fight, mirror.global_position.x - 0.95)
			await wait(10)
			continue
		var right := goal > mirror.global_position.x
		var side := -0.9 if right else 0.9
		if absf(p.global_position.x - mirror.global_position.x - side) > 0.2:
			await _safe_walk(fight, mirror.global_position.x + side)
			await depth(1.3)
		await drag(&"move_right" if right else &"move_left", func(): return fight.hits >= hits or not is_instance_valid(mirror) or absf(mirror.global_position.x - goal) < 0.3 or KaelFight.SLOTS[slot.call()] != goal, 700)
	check(false, "the mirror sends a wave back", [fight.hits, p.global_position])


func _tower_4() -> void:
	var c: Chapter = game.chapter
	var fight: KaelFight = c.get_node("Fight")
	press(&"move_right", true)
	check(await until(func(): return "Give me your mind" in hud.words(), 900), "Mr. Kael speaks", hud.words())
	release()
	check(await until(func(): return fight.state == Puzzle.State.ACTIVE, 1500), "the fight begins")
	await free_to_move()
	await depth(-0.1)
	await _behind_pillar()
	var from := fight._count
	check(await until(func(): return fight._count != from, 900) and not game.busy, "a pillar stops a wave", p.global_position)
	for i in 3:
		await _mirror_to(fight, func(): return fight.place, i + 1)
		check(fight.hits == i + 1, "mirror %d hits him" % (i + 1), fight.hits)
		await wait(30)
	check(await until(func(): return game.is_marked("solved", "c8_p35"), 900), "Puzzle 35 solved")
	check(await until(func(): return hud.memory_text() == "Memory 70%", 2500), "Memory 70%", hud.memory_text())
	await free_to_move()
	await depth(0.9)
	await walk(133.2)
	await wait(10)
	check(game.is_marked("lights", "c8_mirror"), "light behind the third mirror", p.global_position)
	await wait(60)
	await walk(136.0)


func _tower_5() -> void:
	var c: Chapter = game.chapter
	var wall: LineWall = c.get_node("Wall")
	await depth(0.0)
	await walk(137.5)
	await tap(&"grab")
	await wait(5)
	check(p.carried != null and p.carried.name == "Cloth", "takes the wet cloth", p.global_position)
	await walk(141.5)
	await depth(-0.6)
	await tap(&"grab")
	check(await until(func(): return wall._user != null, 30), "stands at the wall", p.global_position)
	await wait(25)
	await tap(&"grab")
	await wait(30)
	check(wall.count == 0, "a wrong line does not help", wall.count)
	for line: Array in LineWall.SPECIAL:
		await _choose(wall, Vector2i(line[1], line[0]))
		await tap(&"grab")
		await wait(12)
	check(wall.open, "the four lines are gone", wall.count)
	check(await until(func(): return game.is_marked("solved", "c8_p36"), 900), "Puzzle 36 solved")
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack24")
	await free_to_move()
	press(&"move_right", true)
	check(await until(func(): return c.story.playing, 900), "Scene 13 begins", p.global_position)
	release()
	check(await until(func(): return hud.memory_text() == "Memory 100%", 20000), "Memory 100%", hud.memory_text())
	check(await until(func(): return "Tara" in hud.words(), 3000), "he remembers his name", hud.words())
	check(await until(func(): return loader.busy, 3000), "the chapter ends")
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(8 in data["finished"] or 8.0 in data["finished"], "Chapter 8 is finished")


func _choose(wall: LineWall, goal: Vector2i) -> void:
	for i in 60:
		var gap := goal - wall.chosen
		if gap == Vector2i.ZERO:
			return
		if gap.x != 0:
			await tap(&"move_right" if gap.x > 0 else &"move_left")
		else:
			await tap(&"move_near" if gap.y > 0 else &"move_away")
		await wait(4)


## Mistakes must never make a puzzle impossible.
func _tower_mistakes() -> void:
	await open(8, {"place": [1.0, 24.05, 0.6]})
	await free_to_move()
	var stairs: Puzzle = game.chapter.get_node("Stairs")
	var mat: Mat = stairs.mats[3][0]
	await depth(0.9)
	await walk(1.2)
	await tap(&"grab")
	await wait(4)
	await tap(&"throw")
	await wait(80)
	press(&"move_right", true)
	check(await until(func(): return p.global_position.x > 7.0 or not p.control, 300), "walks on the loud boards")
	release()
	check(await until(func(): return p.global_position.x < 1.5 and p.control, 300), "the stairs bring him back", p.global_position)
	await wait(40)
	check(mat.global_position.x < 3.0, "and the mat too", mat.global_position)
	await open(8, {"place": [80.0, HALL + 0.05, 0.6], "solved": C8.slice(0, 2), "attacks": A8.slice(0, 2)})
	await free_to_move()
	var lift: Puzzle = game.chapter.get_node("MeltingLift")
	for i in 2:
		await take(game.chapter.get_node("Big%d" % (i + 1)))
		await depth(0.4)
		await walk(97.0)
		await tap(&"grab")
	check(lift.on_plate.size() == 2, "two books on the plate")
	await _make_ice()
	await depth(0.3)
	await walk(82.7)
	await depth(-0.1)
	await tap(&"grab")
	await depth(0.4)
	await walk(97.0, false, true, 1200)
	await tap(&"grab")
	check(await until(func(): return lift.lift == 2, 900), "the lift goes up without him", lift.height)
	check(await until(func(): return lift.ice == null and lift.lift == 0, 4500), "the ice melts, and it comes back", [lift.ice_left, lift.lift])
	await _make_ice()
	check(lift.frozen >= 1.0, "new ice can be made")


# --- Chapter 9 ------------------------------------------------------------------------------

const C9 := ["c9_p37", "c9_p38", "c9_p39", "c9_p40"]
const A9 := ["c9_a25", "c9_a26", "c9_a27", "c9_a28"]


func _chapter_9() -> void:
	match chapter_part():
		"a":
			await open(9, {"known": ["aran", "kael", "tara"]})
			await free_to_move()
			await _hidden_1()
			await _hidden_2()
			await _hidden_3()
			await _hidden_4()
		"b":
			await open(9, {"place": [33.0, 0.05, 0.6], "solved": C9.slice(0, 1), "attacks": A9.slice(0, 1), "seen": ["c9_scare", "c9_scene_14", "c9_scene_14_start", "c9_to_class"]})
			await free_to_move()
			await _hidden_2()
		"c":
			await open(9, {"place": [76.0, 0.05, 0.6], "solved": C9.slice(0, 2), "attacks": A9.slice(0, 2), "seen": ["c9_scene_14", "c9_scene_14_start"]})
			await free_to_move()
			await _hidden_3()
		"d":
			await open(9, {"place": [117.0, 0.05, 0.6], "solved": C9.slice(0, 3), "attacks": A9.slice(0, 3), "seen": ["c9_scene_14", "c9_scene_14_start", "c9_scene_15", "c9_scene_15_start"], "known": ["tara", "aran", "kael"]})
			await free_to_move()
			await _hidden_4()
		"lost":
			await _hidden_mistakes()


func _put_toys_right(puzzle: Puzzle) -> void:
	for toy: String in puzzle.homes:
		var home: Holder = puzzle.homes[toy]
		var thing: Carryable = puzzle.toys[toy]
		if home.thing == thing:
			continue
		if p.carried != thing:
			var where := thing.global_position.x
			for other: Holder in puzzle.homes.values():
				if other.thing == thing:
					where = other.global_position.x
			await depth(0.3)
			await walk(where - (0.45 if thing.global_position.y < 0.5 and thing.global_position.z > 0.0 else 0.0))
			await tap(&"grab")
			await wait(6)
			check(p.carried == thing, "takes the " + toy, [p.global_position, thing.global_position])
		await walk(home.global_position.x)
		await tap(&"grab")
		await wait(6)
		check(home.thing == thing, "the %s is in its place" % toy, p.global_position)
		if p.carried:  # The wrong toy came out. It waits on the floor, or goes home now.
			var held := String(p.carried.name)
			await walk(puzzle.homes[held].global_position.x)
			await tap(&"grab")
			await wait(6)
			while p.carried:
				held = String(p.carried.name)
				await walk(puzzle.homes[held].global_position.x)
				await tap(&"grab")
				await wait(6)


func _wheels_in(puzzle: Puzzle, order: Array) -> void:
	for wheel: String in order:
		var thing: Carryable = puzzle.wheels[wheel]
		await depth(0.8)
		await walk(thing.global_position.x - 0.1)
		await tap(&"grab")
		await wait(6)
		check(p.carried == thing, "takes " + wheel, [p.global_position, thing.global_position])
		await depth(-0.1)
		await walk(3.9)
		await tap(&"grab")
		await wait(6)
		check(p.carried == null and (wheel in puzzle.stack or puzzle.stack.is_empty()), wheel + " is in the music box", p.global_position)


func _hidden_1() -> void:
	var c: Chapter = game.chapter
	var puzzle: Puzzle = c.get_node("Toys")
	await walk(12.4)
	await wait(150)
	check(puzzle.toys["Ball"].visible, "the ball rolls out by itself")
	await _put_toys_right(puzzle)
	check(puzzle.right() == 6 and puzzle.given == 3, "six toys give three wheels", [puzzle.right(), puzzle.given])
	await depth(0.3)
	await walk(19.7)
	await wait(20)
	check(game.is_marked("lights", "c9_train"), "light in the toy train", p.global_position)
	await wait(60)
	await _wheels_in(puzzle, ["WheelSmall", "WheelMiddle", "WheelLarge"])
	await wait(80)
	check(puzzle.right() < 6 and puzzle.stack.is_empty(), "the wrong song moves the toys again", puzzle.right())
	await _put_toys_right(puzzle)
	await _wheels_in(puzzle, ["WheelLarge", "WheelMiddle", "WheelSmall"])
	check(await until(func(): return game.is_marked("solved", "c9_p37"), 200), "Puzzle 37 solved", puzzle.stack)
	check(await until(func(): return "good father" in hud.words(), 2500), "Scene 14", hud.words())
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack25")
	await free_to_move()
	await wait(100)
	press(&"move_right", true)
	check(await until(func(): return p.global_position.x > 32.0, 1200), "comes into the classroom", p.global_position)
	release()
	await free_to_move()


## Turns the sand clock and holds the curtain until the room has turned.
func _turn_room(room: TurningRoom) -> void:
	var before := room.turns
	await depth(1.6)  # Around the book.
	await walk(room.x_of(TurningRoom.CLOCK))
	await depth(-0.6)
	await tap(&"grab")
	check(room._soon > 0.0, "turns the sand clock", p.global_position)
	await walk(room.x_of(TurningRoom.CURTAIN), false, true)
	await tap(&"grab")
	check(room.holding, "holds the curtain", p.global_position)
	check(await until(func(): return room.turns > before and not room.turning, 900), "the room turns", room.turns)
	await wait(10)
	await depth(1.4)


func _hidden_2() -> void:
	var c: Chapter = game.chapter
	var room: TurningRoom = c.get_node("Turning")
	await _turn_room(room)
	check(room.flipped and not room.broken and p.global_position.y < 0.3, "he stands on the ceiling", p.global_position)
	await _turn_room(room)
	check(not room.flipped, "the room is normal again")
	var goal := room.x_of(TurningRoom.GLASS)
	await depth(0.3)
	await walk(room.book.global_position.x + 0.95)
	check(await drag(&"move_left", func(): return absf(room.book.global_position.x - goal) < 0.3 or room.turning, 1500), "pushes the book under the glass box", [p.global_position, room.book.global_position, room.sand])
	if room.sand < 14.0:  # Not enough sand left: he waits for the next turns at the curtain.
		await depth(0.8)
		await walk(room.x_of(TurningRoom.CURTAIN), false, true)
		await depth(-0.6)
		await tap(&"grab")
		await until(func(): return room.flipped and not room.turning, 1200)
	else:
		await _turn_room(room)
	check(room.broken and room.key != null, "the book breaks the glass box", room.along(room.book.global_position.x))
	await depth(0.8)
	await walk(room.key.global_position.x)
	await tap(&"grab")
	await wait(6)
	check(p.carried == room.key, "takes the key", [p.global_position, room.key.global_position])
	await walk(room.x_of(TurningRoom.DOOR) + 0.6)
	await depth(0.6)
	await tap(&"grab")
	await wait(20)
	check(p.carried == null and absf(room.along(room.key.global_position.x) - TurningRoom.DOOR) < 1.0, "puts the key above the door", room.along(room.key.global_position.x))
	await _turn_room(room)
	await wait(30)
	await depth(0.6)
	await walk(room.key.global_position.x)
	await tap(&"grab")
	await wait(6)
	check(p.carried == room.key, "the key lies beside the door", [p.global_position, room.key.global_position])
	await walk(room.x_of(TurningRoom.DOOR))
	await depth(-0.4)
	await tap(&"grab")
	check(await until(func(): return game.is_marked("solved", "c9_p38"), 100), "Puzzle 38 solved", p.global_position)
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack26")
	await free_to_move()


func _hidden_3() -> void:
	var c: Chapter = game.chapter
	var home: Puzzle = c.get_node("Home")
	press(&"move_right", true)
	check(await until(func(): return "You are home" in hud.words(), 1500), "Scene 15", hud.words())
	release()
	await free_to_move()
	await depth(-0.2)
	var number := 0
	for what: String in ["Clock", "FamilyPhoto", "PaintedWindow"]:
		await walk(c.get_node(what).global_position.x)
		await tap(&"grab")
		number += 1
		check(home.found() == number, "finds what is wrong: " + what, p.global_position)
		await wait(70)
	await walk(c.get_node("Plant").global_position.x)
	await tap(&"grab")
	check(home.found() == 3, "a plant is only a plant")
	await walk(c.get_node("Table").global_position.x)
	await tap(&"grab")
	check(await until(func(): return home.memory < 85.0, 400), "the memory number falls while he eats", home.memory)
	await tap(&"grab")
	check(home.found() == 4 and not home.eating, "the soup never becomes less", home.found())
	await wait(80)
	await walk(c.get_node("Cupboard").global_position.x)
	await tap(&"grab")
	await wait(30)
	check(game.is_marked("lights", "c9_cupboard"), "light in the kitchen cupboard", p.global_position)
	await walk(c.get_node("FalseTara").global_position.x)
	for i in 3:
		await tap(&"grab")
		await wait(120)
	check(game.is_marked("seen", "c9_wrong_voice"), "she says the wrong name", hud.words())
	check(await until(func(): return game.is_marked("solved", "c9_p39"), 1500), "Puzzle 39 solved")
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack27")
	await free_to_move()
	await wait(100)
	press(&"move_right", true)
	check(await until(func(): return p.global_position.x > 112.0, 1500), "comes to the road", p.global_position)
	release()
	await free_to_move()


## Walks and waits on the road, and steps away from every light ring.
func _road_go(x: float, stay := 0, stop := Callable()) -> void:
	var stones: FallingStones = game.chapter.get_node("Stones")
	var stood := 0
	for i in 1500:
		if game.busy or p == null or (stop.is_valid() and stop.call()):
			break
		var here := p.global_position.x
		var side := signf(x - here) if absf(x - here) > 0.12 else 0.0
		for place in stones.places:
			if absf(here - place) < 1.05:
				side = signf(here - place) if here != place else 1.0
			elif side != 0.0 and absf(here + side * 0.3 - place) < 1.05:
				side = 0.0
		press(&"run", absf(x - here) > 1.0)
		press(&"move_right", side > 0.0)
		press(&"move_left", side < 0.0)
		if side == 0.0 and absf(x - here) <= 0.12:
			stood += 1
			if stood > stay:
				break
		await physics_frame
	release()


## Listens at each door like a player: reads the words, and looks at the watch.
func _choose_door(road: Puzzle) -> void:
	var before: int = road.turn
	var doors: BellDoors = road.doors
	for i in 12:
		if game.busy or p == null:
			return
		await until(func(): return doors.left > 9.0, 1200)
		var found := -1
		for number in 3:
			await _road_go(doors.places[number].x, 12)
			var said: String = hud.words()
			var good := false
			if before == 0:
				await _road_go(doors.places[number].x, 60, func(): return p.watch.is_ticking())
			if p == null:
				return
			match before:
				0: good = p.watch.is_ticking()
				1: good = "Keep going" in said
				2: good = "radio noise" in said
			if good:
				found = number
				break
		if found < 0:
			continue
		await _road_go(doors.places[found].x)
		await depth(-1.0)
		await tap(&"grab")
		await wait(4)
		if road.turn > before:
			return
		await depth(0.3)
	check(false, "finds the real voice", [before, p.global_position])


func _hidden_4() -> void:
	var c: Chapter = game.chapter
	var road: Puzzle = c.get_node("Road")
	for i in 3:
		await _choose_door(road)
		check(not game.busy or i == 2, "nothing catches him in round %d" % (i + 1))
		check(road.turn == i + 1, "round %d is right" % (i + 1), road.turn)
		if i < 2:
			await wait(60)
			await free_to_move()
	check(await until(func(): return game.is_marked("solved", "c9_p40"), 200), "Puzzle 40 solved")
	await free_to_move()
	press(&"move_right", true)
	await escape("Attack28")
	press(&"run", true)
	press(&"move_right", true)
	check(await until(func(): return "Tara: Aran!" in hud.words(), 900), "Tara, the real voice", [p.global_position, hud.words()])
	release()
	check(await until(func(): return loader.busy, 3000), "the chapter ends")
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(9 in data["finished"] or 9.0 in data["finished"], "Chapter 9 is finished")
	check(game.chapter != null and game.chapter.number == 10, "Chapter 10 starts by itself")


func _hidden_mistakes() -> void:
	# A turn without the curtain, a key in the cracks, and eating for too long.
	await open(9, {"place": [33.0, 0.05, 0.6], "solved": C9.slice(0, 1), "attacks": A9.slice(0, 1), "seen": ["c9_scare", "c9_scene_14", "c9_scene_14_start", "c9_to_class"]})
	await free_to_move()
	var room: TurningRoom = game.chapter.get_node("Turning")
	room.book.global_position.x = room.x_of(TurningRoom.GLASS)
	await depth(1.6)
	await walk(room.x_of(TurningRoom.CLOCK))
	await depth(-0.6)
	await tap(&"grab")
	check(await until(func(): return room.turns == 1 and not room.turning, 600), "the room turns without the curtain", room.turns)
	check(p.control and p.global_position.y < 0.4 and room.broken, "he falls, and stands up again", p.global_position)
	await depth(0.8)
	await walk(room.key.global_position.x)
	await tap(&"grab")
	await wait(6)
	check(p.carried == room.key, "takes the key")
	await walk(room.x_of(TurningRoom.CLOCK))
	await depth(-0.6)
	await until(func(): return room.turns == 2 and not room.turning, 4500)
	check(room.turns == 2 and p.carried == null, "the sand ends, and the room turns by itself", room.sand)
	check(room.key.global_position.y > 5.0, "the key is lost in the cracks", room.key.global_position)
	await until(func(): return room.turns == 3 and not room.turning, 4500)
	check(room.key.global_position.y < 1.0 and room.flipped, "it lies on the ceiling again", room.key.global_position)
	await depth(0.8)
	await walk(room.key.global_position.x)
	await tap(&"grab")
	await wait(6)
	check(p.carried == room.key, "and can be taken again", [p.global_position, room.key.global_position])
	await open(9, {"place": [98.0, 0.05, 0.6], "solved": C9.slice(0, 2), "attacks": A9.slice(0, 2), "seen": ["c9_scene_14", "c9_scene_14_start", "c9_scene_15", "c9_scene_15_start"]})
	await free_to_move()
	await depth(-0.2)
	await walk(98.6)
	await tap(&"grab")
	check(await until(func(): return game.busy, 1500), "who eats too long stays there")
	await until(func(): return not game.busy, 600)
	await free_to_move()
	check(game.now["memory"] >= 0.0 and p.control, "and begins again", p.global_position)


# --- Chapter 10 -----------------------------------------------------------------------------

const KNOWN := ["aran", "kael", "tara"]
const S16 := ["c10_scene_16", "c10_scene_16_start"]
const FEARS := ["c10_fear_1", "c10_fear_2", "c10_fear_3"]


func _chapter_10() -> void:
	match chapter_part():
		"a":
			await open(10, {"known": KNOWN, "memory": 100.0})
			await free_to_move()
			await _control_1()
			await _control_2()
			await _control_3()
			await _control_4()
		"b":
			await open(10, {"place": [25.0, 0.05, 0.6], "attacks": ["c10_a29"], "seen": S16, "known": KNOWN, "memory": 100.0})
			await free_to_move()
			await _control_2()
		"c":
			await open(10, {"place": [113.0, 0.05, 0.6], "attacks": ["c10_a29"], "solved": ["c10_p41"], "seen": S16 + FEARS, "known": KNOWN, "memory": 100.0})
			await free_to_move()
			await _control_3()
		"d", "d9", "d18":
			var lights := []
			for i in int(chapter_part().substr(1)):
				lights.append("test_light_%d" % i)
			await open(10, {"place": [167.5, 0.05, 0.6], "attacks": ["c10_a29", "c10_a30"], "solved": ["c10_p41", "c10_p42"], "seen": S16 + FEARS, "known": KNOWN, "memory": 100.0, "lights": lights})
			await free_to_move()
			await _control_4()
		"lost":
			await _control_mistakes()


func _control_1() -> void:
	press(&"move_right", true)
	check(await until(func(): return "Mr. Kael: If you switch" in hud.words(), 1500), "Scene 16", hud.words())
	release()
	await free_to_move()
	check(game.chapter.skeletons.size() == 10, "ten skeletons stand around him", game.chapter.skeletons.size())
	press(&"move_right", true)
	await escape("Attack29")
	check(game.chapter.skeletons.is_empty(), "all ten fall into loose bones")
	await free_to_move()


## Goes to a place in x and z at the same time.
func _to(x: float, z: float, run := false, limit := 600) -> void:
	for i in limit:
		if p == null or game.busy:
			break
		var gap := Vector2(x - p.global_position.x, z - p.global_position.z)
		if gap.length() < 0.2:
			break
		press(&"run", run)
		press(&"move_right", gap.x > 0.12)
		press(&"move_left", gap.x < -0.12)
		press(&"move_near", gap.y > 0.12)
		press(&"move_away", gap.y < -0.12)
		await physics_frame
	release()


func _control_2() -> void:
	var fear: Puzzle = game.chapter.get_node("Fear")
	await walk(28.0)
	await tap(&"grab")
	check(await until(func(): return fear.keeper.state == Monster.State.BUSY, 60), "the Librarian picks up the jars")
	await wait(50)
	await walk(46.6, false, true)
	check(fear.step == 1, "he passes the Librarian", [fear.step, p.global_position])
	await wait(20)
	await depth(0.0)
	await tap(&"grab")
	check(fear.eye.cloud >= 0.0, "white cloud", p.global_position)
	for i in 1200:
		if fear.step > 1 or game.busy:
			break
		var gap: float = fear.eye.cloud_x + 0.5 - p.global_position.x
		press(&"move_right", gap > 0.0)
		await physics_frame
	release()
	check(fear.step == 2, "he crosses inside the cloud", [fear.step, p.global_position])
	await walk(70.2)
	check(await until(func(): return fear.warden.running, 200), "the Warden runs in", p.global_position)
	for i in 3:
		for place: Vector2 in [Vector2(83.8, 1.4), Vector2(83.8, -1.4), Vector2(73.2, -1.4), Vector2(73.2, 1.4)]:
			if fear.step == 2:
				await _to(place.x, place.y, true)
	check(fear.step == 3, "his shoelaces tie themselves", [fear.warden.turned, p.global_position if p else null])
	await wait(20)
	await depth(0.6)
	await walk(91.5)
	if p.torch.is_on:
		await tap(&"torch")
	check(await until(func(): return fear.friends.remembers(), 300), "the Shadows remember him", fear.friends.still)
	for i in 3:
		press(&"jump", true)
		await wait(14)
		press(&"jump", false)
		await wait(50)
	check(await until(func(): return game.is_marked("solved", "c10_p41"), 300), "Puzzle 41 solved", fear.friends.jumps)
	await free_to_move()


## Goes from rack to rack, and hides there while the light is out or near.
func _hide_and_go(x: float) -> void:
	var puzzle: Puzzle = game.chapter.get_node("Forget")
	for i in 6000:
		if p == null or game.busy or absf(p.global_position.x - x) < 0.12:
			break
		var here := p.global_position.x
		var side := signf(x - here)
		var next := x
		for rack: float in puzzle.RACKS:
			if (rack - here) * side > 0.15 and absf(rack - here) < absf(next - here):
				next = rack
		var time_left: float = puzzle.PAUSE - puzzle._time if not puzzle.sweeping else 0.0
		var hiding: bool = puzzle.RACKS.any(func(rack: float): return absf(rack - here) < 0.9)
		var go: bool = not hiding or time_left > absf(next - here) / 2.6 + 0.9
		press(&"crouch", hiding and not go)
		press(&"move_right", go and side > 0.0)
		press(&"move_left", go and side < 0.0)
		await physics_frame
	release()
	await wait(4)


## Waits at the nearest rack until the light is gone.
func _wait_for_dark() -> void:
	var puzzle: Puzzle = game.chapter.get_node("Forget")
	if not puzzle.sweeping and puzzle._time < 1.2:
		return
	press(&"crouch", true)
	await until(func(): return not puzzle.sweeping and puzzle._time < 0.3, 2400)
	release()
	await wait(10)


func _control_3() -> void:
	var forget: Puzzle = game.chapter.get_node("Forget")
	check(await until(func(): return not p.abilities[&"run"], 400), "first he cannot run")
	check(await until(func(): return not p.abilities[&"jump"], 400), "then he cannot jump")
	check(await until(func(): return not p.abilities[&"push"], 400), "then he cannot push")
	check(await until(func(): return game.is_marked("seen", "c10_forgot"), 400), "the number is 10", hud.memory_text())
	check(not "aran" in game.now["known"] and "10%" in hud.memory_text(), "he is Boy again", hud.memory_text())
	await _hide_and_go(123.0)
	await _wait_for_dark()
	await walk(125.0)
	await tap(&"grab")
	check(forget.found() == 1 and p.global_position.x < 126.0, "the radio", p.global_position)
	await _hide_and_go(127.0)
	await _wait_for_dark()
	await walk(128.1, false, false, 200)
	check(p.abilities[&"push"] and await drag(&"move_right", func(): return forget.box.is_down, 900), "pushes the box of jars away", [p.global_position, forget.box.global_position])
	await _hide_and_go(131.6)
	await _wait_for_dark()
	await walk(134.0)
	await tap(&"grab")
	check(forget.found() == 2 and p.abilities[&"jump"], "the paper bird", p.global_position)
	await _hide_and_go(139.0)
	await _wait_for_dark()
	await walk(143.5, true)
	await _hide_and_go(143.5)
	await _wait_for_dark()
	await walk(146.0)
	await depth(-0.6)
	await dial(game.chapter.get_node("NameLock"))
	check(await until(func(): return "Aran: You can take my memory" in hud.words(), 300), "his name comes back", hud.words())
	check(await until(func(): return game.is_marked("solved", "c10_p42"), 900), "Puzzle 42 solved")
	check(p.abilities.values().all(func(can: bool): return can) and game.now["memory"] == 100.0, "he can do everything again")
	await free_to_move()
	await _last_jump()


func _last_jump() -> void:
	var attack: HorrorAttack = game.chapter.get_node("Attack30")
	press(&"move_right", true)
	check(await until(func(): return attack.state == HorrorAttack.State.WARNING, 600), "the beast walks around him", p.global_position)
	release()
	for i in 2:
		check(await until(func(): return attack.state == HorrorAttack.State.ATTACKING, 600), "jump %d comes" % (i + 1))
		await wait(20)
		await _jump()
		await wait(4)
	check(await until(func(): return "not afraid of you" in hud.words(), 200), "I am not afraid of you now", hud.words())
	check(attack._lamp.visible and p.watch.strength >= 0.0, "light falls on the empty place")
	check(await until(func(): return attack.state == HorrorAttack.State.ATTACKING, 600), "the biggest jump comes")
	await wait(15)
	var side: StringName = &"move_away" if attack.free_side() < 0.0 else &"move_near"
	press(side, true)
	await wait(2)
	await _jump()
	release()
	check(attack.state != HorrorAttack.State.ATTACKING and not game.busy, "he jumps to the side", p.global_position)
	await wait(150)
	check(game.is_marked("attacks", "c10_a30"), "the beast is chalk dust")


## From pillar to pillar, each time just after a wave.
func _behind_pillars(x: float) -> void:
	var waves: NoiseWaves = game.chapter.get_node("Waves")
	for i in 6000:
		if p == null or game.busy or absf(p.global_position.x - x) < 0.12:
			break
		var here := p.global_position.x
		var side := signf(x - here)
		var next := x
		for place in waves.shelters:
			if (place - here) * side > 0.15 and absf(place - here) < absf(next - here):
				next = place
		var left := waves.EVERY - waves.RISING - waves.TRAVEL - waves.time if waves.wave == NoiseWaves.Wave.NONE else 0.0
		var go := not waves.is_safe(here) or left > absf(next - here) / 2.6 or not waves.active
		press(&"move_right", go and side > 0.0)
		press(&"move_left", go and side < 0.0)
		await physics_frame
	release()
	await wait(4)


func _after_wave() -> void:
	var waves: NoiseWaves = game.chapter.get_node("Waves")
	await until(func(): return waves.wave == NoiseWaves.Wave.MOVING, 900)
	await until(func(): return waves.wave == NoiseWaves.Wave.NONE, 200)


func _nilas_door() -> void:
	var doors: BellDoors = game.chapter.get_node("JarDoors")
	for i in 20:
		for number in 3:
			var x := doors.places[number].x
			await _behind_pillars([170.0, 174.2, 178.7][number])
			await _after_wave()
			await walk(x)
			if await until(func(): return p.watch.is_ticking(), 75) and doors.right == number:
				await tap(&"grab")
				await wait(5)
				if game.is_marked("seen", "c10_jar_nila"):
					return
	check(false, "finds Nila's door")


func _control_4() -> void:
	var c: Chapter = game.chapter
	var end: Puzzle = c.get_node("Remember")
	press(&"move_right", true)
	check(await until(func(): return c.jars.brightness == 0.0, 600), "all lights go out", p.global_position)
	release()
	check(await until(func(): return c.jars.brightness == 1.0, 300), "and come back")
	await _nilas_door()
	check(end.joined() == 1, "Nila's jar")
	await _behind_pillars(183.2)
	await _after_wave()
	await walk(185.4)
	await tap(&"grab")
	check(end.heat == -1, "the heat goes to the ice", p.global_position)
	await walk(190.0, false, true)
	await tap(&"grab")
	check(end.joined() == 2, "Ravi's jar", p.global_position)
	await walk(208.2, false, true)
	check(p.global_position.x > 207.0, "crosses the frozen bridge", p.global_position)
	await tap(&"grab")
	check(end.joined() == 3, "Leela's jar", p.global_position)
	var lift: BookLift = c.get_node("JarLift")
	for i in 3:
		var jar: Node3D = c.get_node("EmptyJar%d" % (i + 1))
		await depth(jar.global_position.z)
		await walk(jar.global_position.x - 0.5)
		await tap(&"grab")
		await wait(6)
		check(p.carried == jar, "takes an empty jar", [p.global_position, jar.global_position])
		await depth(0.2)
		await walk(213.0)
		await tap(&"grab")
		await wait(6)
		check(lift.weight == i + 1, "it is in the basket", [lift.weight, p.global_position])
	await walk(216.0)
	check(await until(func(): return end.joined() == 4, 900), "Sam's jar", [p.global_position, lift.weight])
	await depth(1.0)
	await walk(222.2, false, false, 400)
	await wait(60)
	check(p.global_position.y < 0.3, "comes down again", p.global_position)
	await _after_first_wave(225.6)
	await depth(-0.4)
	check(await drag(&"move_away", func(): return end.held >= 0.0, 400), "the last mirror turns, and the wall breaks", [p.global_position, end.mirror.aim])
	print("  held for %.1f seconds" % end.held)
	await depth(0.8)
	await walk(242.0)  # Even walking is quick enough.
	await tap(&"grab")
	check(await until(func(): return game.is_marked("solved", "c10_p43"), 100), "the main switch", [p.global_position, end.held])
	check(await until(func(): return "Arjun..." in hud.words(), 1500), "Scene 17", hud.words())
	check(await until(func(): return loader.busy, 4000), "the castle falls, and the chapter ends")
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(10 in data["finished"] or 10.0 in data["finished"], "Chapter 10 is finished")


func _after_first_wave(x: float) -> void:
	await walk(x)


func _control_mistakes() -> void:
	# He waits until the Librarian has finished, and pushes the shelf again.
	await open(10, {"place": [25.0, 0.05, 0.6], "attacks": ["c10_a29"], "seen": S16, "known": KNOWN, "memory": 100.0})
	await free_to_move()
	var fear: Puzzle = game.chapter.get_node("Fear")
	await walk(28.0)
	await tap(&"grab")
	check(fear.keeper._left == 5, "five jars fall", fear.keeper._left)
	await walk(24.4)
	check(await until(func(): return fear.keeper._left == 0, 2400), "she puts all of them back", fear.keeper._left)
	await until(func(): return fear.keeper.state == Monster.State.WAITING, 900)
	await walk(28.0)
	await tap(&"grab")
	check(fear.keeper._left == 5, "the shelf falls again", fear.keeper._left)
	# Without the cloud, the eye sees him.
	await open(10, {"place": [46.6, 0.05, 0.6], "attacks": ["c10_a29"], "seen": S16 + FEARS.slice(0, 1), "known": KNOWN, "memory": 100.0})
	await free_to_move()
	press(&"move_right", true)
	check(await until(func(): return game.busy, 300), "the eye sees him outside the cloud")
	release()
	await until(func(): return not game.busy, 600)
	await free_to_move()
	check(p.global_position.x < 48.0 and p.control, "he begins again before the eye", p.global_position)
	# The heat comes back while he waits. He can send it again.
	await open(10, {"place": [185.4, 0.05, 0.6], "attacks": ["c10_a29", "c10_a30"], "solved": ["c10_p41", "c10_p42"], "seen": S16 + FEARS + ["c10_scare"], "known": KNOWN, "memory": 100.0})
	await free_to_move()
	var end: Puzzle = game.chapter.get_node("Remember")
	await tap(&"grab")
	check(end.heat == -1, "the heat goes away")
	await _behind_pillars(187.6)
	check(await until(func(): return end.heat == 1, 900), "Mr. Kael sends it back")
	await _behind_pillars(183.2)
	await _after_wave()
	await walk(185.4)
	await tap(&"grab")
	check(end.heat == -1, "and it can be sent again", p.global_position)


# --- After Chapter 10 -----------------------------------------------------------------------

func _go_far(x: float) -> void:
	for i in 60:
		if p == null or game.chapter.story.playing and not p.control or absf(p.global_position.x - x) < 0.3:
			return
		press(&"move_right", true)
		await physics_frame
		await until(func(): return p == null or p.global_position.x > x or not p.control, 300)
	release()


func _chapter_11() -> void:
	match chapter_part():
		"a":
			await _ending_1()
			await _ending_2()
		"skip":
			await _ending_skip()


func _hears(line: String, limit := 2400) -> void:
	check(await until(func(): return line in hud.words(), limit), line, hud.words())


func _ending_1() -> void:
	await open(11, {"known": KNOWN, "memory": 100.0, "lights": ["c1_bag"]})
	check(loader._picture._title == "" and loader._picture._help == "", "the loading screen has no name and no tip")
	check(hud.is_dark(), "begins in the dark")
	await _hears("Tara: Aran! Say something")
	await _hears("Nila: My name is Nila!")
	await free_to_move(4000)
	var c: Chapter = game.chapter
	check(c.find_children("*", "HorrorAttack", true, false).is_empty() and c.find_children("*", "Puzzle", true, false).is_empty(), "no attack and no puzzle")
	check(c.find_children("*", "LittleLight", true, false).is_empty() and not p.abilities[&"torch"], "no Little Lights and no torch in real life")
	check(SaveStore.read(game.path)["data"]["seen"].has("end_scene_18"), "saved after the first scene")
	var start := Engine.get_physics_frames()
	var talked := [false]
	for i in 400:
		if game.busy:
			break
		if "What do you want" in hud.words():
			talked[0] = true
		press(&"move_right", p.control)
		await wait(30)
	release()
	var seconds := (Engine.get_physics_frames() - start) / 60.0
	print("  the walk home took %.0f seconds" % seconds)
	check(game.busy and p.global_position.x > 390.0, "he walks home", p.global_position)
	check(talked[0], "Tara talks on the way")
	check(seconds > 140.0 and seconds < 210.0, "the walk takes about three minutes", seconds)
	for id in ["end_lockers_scene", "end_handle_scene", "end_sun_scene", "end_talk_scene"]:
		check(game.is_marked("seen", id), id)


func _ending_2() -> void:
	var c: Chapter = game.chapter
	check(await until(func(): return c.story.playing and not game.busy, 900), "he sits at home")
	check(await until(func(): return root.get_node("Sounds").music_is_playing(), 900), "soft music starts")
	check(c.find_children("*", "CreditsPage", true, false).is_empty(), "no credits yet")
	await _hears("not again!")
	check(not root.get_node("Sounds").music_is_playing(), "the music has stopped")
	await _hears("This is my real life!")
	await _hears("Woman: Aran...")
	await _hears("Woman: ARAN!")
	await _hears("Mother: How many times")
	await _hears("Aran: It was...")
	await _hears("Tara: Aran, hurry up!")
	await _end_page()


func _end_page() -> void:
	var c: Chapter = game.chapter
	var pages := func(): return c.find_children("*", "CreditsPage", true, false)
	check(await until(func(): return not pages.call().is_empty(), 3000), "the credits come after the last scene")
	var page: CreditsPage = pages.call()[0]
	check(page.page == 0, "The end.", page.page)
	check(await until(func(): return loader.busy, 3000), "then the title")
	await until(func(): return not loader.busy, 900)
	var data: Dictionary = SaveStore.read(game.path)["data"]
	check(11 in data["finished"] or 11.0 in data["finished"], "the story is finished")
	check(data["lights"].size() >= 1 and int(data["chapter"]) == 11, "the save is whole", data["chapter"])


## Skips every scene, and still arrives at the end.
func _ending_skip() -> void:
	await open(11, {"known": KNOWN, "memory": 100.0})
	hud.skip_pressed.emit()
	await free_to_move(600)
	check(p.control and not hud.is_dark(), "he can walk after a skipped scene", p.global_position)
	await open(11, {"known": KNOWN, "memory": 100.0, "lights": ["c1_bag"], "place": [396.0, 0.05, 0.4], "seen": ["end_scene_18"]})
	await free_to_move()
	press(&"move_right", true)
	await until(func(): return game.busy, 600)
	release()
	var c: Chapter = game.chapter
	for i in 3:
		check(await until(func(): return c.story.playing and not game.busy, 900), "scene %d begins" % (20 + i))
		await wait(20)
		hud.skip_pressed.emit()
		await until(func(): return not c.story.playing, 300)
	await _end_page()
	# A story that is finished can be opened again.
	check(game.continue_story(), "Continue Story works after the end")
	check(await until(func(): return game.chapter != null and game.chapter.story.playing, 900), "he sits at home again")
