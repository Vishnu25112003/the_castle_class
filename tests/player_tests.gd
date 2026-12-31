extends Node
## Presses buttons and measures what Aran does. Run from the command line:
##   godot --headless --fixed-fps 60 --path . -s tests/test_player.gd
## Add "-- 1/3" to run only the first of three parts, so parts can run together.

var _failed := 0
var _passed := 0
var _room: Node3D
var _player: Player
var root: Window:
	get: return get_tree().root
var physics_frame: Signal:
	get: return get_tree().physics_frame


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var tests: Array[Callable] = [_moves, _jumps, _jump_back, _jump_back_edge, _crouch, _feet, _steps, _ledge,
			_push, _pull_edge, _carry, _heavy, _climb, _swing, _abilities, _torch, _fall, _walls,
			_touch, _room_book_to_desk, _room_gaps, _room_swing]
	var part := 0
	var parts := 1
	for argument in OS.get_cmdline_user_args():
		if "/" in argument:
			part = int(argument.get_slice("/", 0)) - 1
			parts = int(argument.get_slice("/", 1))
	for i in tests.size():
		if i % parts != part:
			continue
		await tests[i].call()
		_clear()
		await physics_frame
	print("%d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func check(ok: bool, what: String, value: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		printerr("FAILED: ", what, "  got: ", value)


func _clear() -> void:
	for action in InputMap.get_actions():
		Input.action_release(action)
	if _room:
		_room.queue_free()
	_room = null


func _world(from := -20.0, to := 20.0) -> void:
	_room = Node3D.new()
	root.add_child(_room)
	GreyBox.solid(_room, Vector3(to - from, 1, 4), Vector3((from + to) * 0.5, 0, 0))
	_player = Player.new()
	_player.position = Vector3(0, 0.05, 0)
	_room.add_child(_player)
	await wait(10)


func _test_room(place: Vector3) -> void:
	_room = load("res://levels/test_room.tscn").instantiate()
	root.add_child(_room)
	_player = _room.player
	_player.global_position = place
	await wait(20)


func wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await wait(frames)
	Input.action_release(action)


func until(condition: Callable, limit := 300) -> bool:
	for i in limit:
		if condition.call():
			return true
		await physics_frame
	return false


func _moves() -> void:
	await _world()
	await hold("move_right", 60)
	check(absf(_player.velocity.x - Player.WALK_SPEED) < 0.05, "walking speed", _player.velocity.x)
	Input.action_press("run")
	await hold("move_left", 60)
	check(absf(_player.velocity.x + Player.RUN_SPEED) < 0.05, "running speed", _player.velocity.x)
	check(_player.facing == -1.0, "faces the way he runs")
	await wait(20)
	check(absf(_player.velocity.x) < 0.01, "stops quickly")
	await hold("move_away", 20)
	check(_player.position.z < -0.3, "moves in depth", _player.position.z)


func _peak(frames: int) -> float:
	var top := _player.position.y
	for i in frames:
		await physics_frame
		top = maxf(top, _player.position.y)
	return top


func _jumps() -> void:
	await _world(-20, 1.0)
	Input.action_press("jump")
	var high: float = await _peak(50)
	Input.action_release("jump")
	check(high > 1.15 and high < 1.4, "full jump height", high)
	await wait(10)
	Input.action_press("jump")
	await wait(2)
	Input.action_release("jump")
	var low: float = await _peak(50)
	check(low < high * 0.75, "a short press jumps lower", low)
	Input.action_press("move_right")
	await until(func(): return not _player.is_on_floor())
	await wait(3)
	Input.action_press("jump")
	await wait(3)
	check(_player.velocity.y > 3.0, "can still jump just after an edge", _player.velocity.y)


func _jump_back() -> void:
	await _world()
	for setup: String in ["stand", "walk", "crouch", "carry"]:
		_player.return_to(Vector3(0, 0.05, 0))
		await wait(5)
		if setup == "carry":
			_player.carried = _thing(false, Vector3(0, 3, 0))
			_player.carried.pick_up()
		if setup == "crouch":
			Input.action_press("crouch")
		if setup != "stand":
			await hold("move_right", 20)
		_player.facing = 1.0
		await wait(1)
		var from := _player.position.x
		Input.action_press("jump_back")
		await wait(2)
		check(_player.state == Player.State.JUMP_BACK and _player.position.x < from - 0.05,
				"jump back starts at once: " + setup, _player.position.x - from)
		Input.action_release("jump_back")
		await wait(25)
		var moved := from - _player.position.x
		check(moved > 1.6 and moved < 2.0, "two steps back: " + setup, moved)
		check(_player.state == Player.State.NORMAL, "control returns: " + setup)
		if setup == "carry":
			check(_player.carried != null, "keeps the thing he carries")
		_clear_buttons()
	# Two jumps in a row, needed for Attack 21.
	_player.return_to(Vector3(0, 0.05, 0))
	await wait(5)
	await hold("jump_back", 18)
	await hold("jump_back", 25)
	check(_player.position.x < -3.2, "two jumps in a row", _player.position.x)
	# Side jump, needed for Attack 30.
	_player.return_to(Vector3(0, 0.05, 1.5))
	await wait(5)
	Input.action_press("move_away")
	await hold("jump_back", 17)
	check(_player.position.z < -0.1 and absf(_player.position.x) < 0.1, "side jump", _player.position)


func _clear_buttons() -> void:
	for action in InputMap.get_actions():
		Input.action_release(action)


func _jump_back_edge() -> void:
	await _world(-1.0, 20.0)
	for start: float in [0.0, -0.4, -0.7]:
		_player.return_to(Vector3(start, 0.05, 0))
		_player.facing = 1.0
		await wait(5)
		await hold("jump_back", 40)
		check(_player.is_on_floor() and _player.position.y > -0.05,
				"never jumps over an edge from %s" % start, _player.position)


## A shoe on the floor stays in its place, and no shoe goes into the floor.
func _feet() -> void:
	for keys: Array in [["move_right"], ["move_right", "run"], ["move_right", "crouch"], ["jump"]]:
		await _world()
		for key: String in keys:
			Input.action_press(key)
		if keys != ["jump"]:
			await wait(36)
		var low := INF
		var slide := 0.0
		var way := 0.0
		var touches := 0
		var before: Array[Vector3] = []
		for i in 60:
			await physics_frame
			await get_tree().process_frame
			var now: Array[Vector3] = []
			for foot in _player.model._feet:
				for x: float in [-0.08, 0.21]:  # Heel and toe.
					now.append(foot.to_global(Vector3(x, -PlayerModel.ANKLE, 0)))
			if _player.is_on_floor():
				for k in 4:
					low = minf(low, now[k].y - _player.global_position.y)
					if before and maxf(now[k].y, before[k].y) - _player.global_position.y < 0.002:
						touches += 1
						slide += absf(now[k].x - before[k].x)
						way += absf(_player.velocity.x) / 60.0
			before = now
		for key: String in keys:
			Input.action_release(key)
		print("  feet %s: lowest %.3f m, slides %.3f m while he goes %.3f m, %d touches" % [keys, low, slide, way, touches])
		check(low > -0.015, "no shoe goes into the floor: %s" % [keys])
		if keys == ["jump"]:  # He pulls his feet together when he lands.
			continue
		check(touches > 5 and slide < way * 0.1, "a shoe on the floor does not slide: %s" % [keys])


## His hands really touch what they hold, for some time.
func _hands(what: String, frames := 40) -> void:
	await wait(12)
	var worst := 0.0
	for i in frames:
		await physics_frame
		worst = maxf(worst, _player.model.hand_gap())
	print("  hands on the %s: %.3f m away at most" % [what, worst])
	check(worst < 0.08, "his hands hold the %s" % what, worst)


func _crouch() -> void:
	await _world()
	GreyBox.solid(_room, Vector3(2, 1, 4), Vector3(2, 2.15, 0))
	Input.action_press("move_right")
	await wait(60)
	check(_player.position.x < 1.0, "too tall for the tunnel", _player.position.x)
	Input.action_press("crouch")
	await until(func(): return _player.position.x > 2.0)
	Input.action_release("crouch")
	await wait(5)
	check(_player.crouching, "stays low under a low roof")
	await until(func(): return _player.position.x > 3.5)
	check(not _player.crouching, "stands up after the tunnel")


func _steps() -> void:
	await _world()
	for i in 3:
		GreyBox.solid(_room, Vector3(0.6, 0.3 * (i + 1), 4), Vector3(1.5 + i * 0.6, 0.3 * (i + 1), 0))
	Input.action_press("move_right")
	check(await until(func(): return _player.position.y > 0.85, 200), "walks up steps", _player.position)


func _ledge() -> void:
	await _world()
	GreyBox.solid(_room, Vector3(2, 2.3, 4), Vector3(2, 2.3, 0))
	GreyBox.solid(_room, Vector3(2, 3.2, 4), Vector3(-2, 3.2, 0))
	Input.action_press("move_right")
	await wait(25)
	await hold("jump", 60)
	check(_player.position.y > 2.2, "climbs a ledge of 2.3 metres", _player.position)
	_clear_buttons()
	_player.return_to(Vector3(0, 0.05, 0))
	Input.action_press("move_left")
	await wait(25)
	await hold("jump", 60)
	check(_player.position.y < 1.0, "cannot climb a ledge of 3.2 metres", _player.position)


func _block(place: Vector3) -> PushBlock:
	var block := PushBlock.new()
	GreyBox.fill(block, Vector3.ONE, GreyBox.FURNITURE)
	block.position = place
	_room.add_child(block)
	return block


func _push() -> void:
	await _world()
	var block := _block(Vector3(0.95, 0.52, 0))
	await wait(10)
	Input.action_press("grab")
	await wait(3)
	check(_player.state == Player.State.PUSH, "holds the block")
	await _hands("block", 5)
	await hold("move_right", 60)
	check(block.position.x > 1.9, "pushes", block.position.x)
	var x := block.position.x
	await hold("move_left", 60)
	check(block.position.x < x - 0.9, "pulls", block.position.x - x)
	Input.action_release("grab")
	await wait(3)
	check(_player.state == Player.State.NORMAL, "lets go")
	GreyBox.solid(_room, Vector3(1, 3, 4), Vector3(block.position.x + 1.4, 3, 0))
	await wait(2)
	Input.action_press("grab")
	await hold("move_right", 90)
	check(block.position.x < x, "a wall stops the block", block.position.x)
	Input.action_press("jump_back")
	await wait(3)
	check(_player.state == Player.State.JUMP_BACK, "jumps back while pushing")


func _pull_edge() -> void:
	await _world(-1.0, 20.0)
	_block(Vector3(0.95, 0.52, 0))
	await wait(10)
	Input.action_press("grab")
	await hold("move_left", 120)
	check(_player.is_on_floor() and _player.position.y > -0.05, "does not pull himself over an edge",
			_player.position)


func _thing(heavy: bool, place: Vector3) -> Carryable:
	var thing := Carryable.new()
	thing.heavy = heavy
	thing.reach = 0.2
	GreyBox.fill(thing, Vector3.ONE * 0.4, GreyBox.FURNITURE)
	thing.position = place
	_room.add_child(thing)
	return thing


func _carry() -> void:
	await _world()
	var thing := _thing(false, Vector3(0.55, 0.25, 0))
	await wait(10)
	await hold("grab", 3)
	check(_player.carried == thing, "picks up")
	await _hands("carried thing", 5)
	await hold("move_right", 40)
	check(thing.global_position.distance_to(_player.global_position) < 1.2, "carries")
	await wait(20)
	await hold("grab", 3)
	await wait(30)
	check(_player.carried == null and thing.position.y < 0.4, "puts down", thing.position)
	await hold("grab", 3)
	var from := thing.global_position.x
	await hold("throw", 3)
	await wait(60)
	check(_player.carried == null and thing.global_position.x > from + 2.0, "throws",
			thing.global_position.x - from)


func _heavy() -> void:
	await _world()
	_thing(true, Vector3(0.55, 0.25, 0))
	await wait(10)
	await hold("grab", 3)
	Input.action_press("run")
	await hold("move_right", 50)
	check(absf(_player.velocity.x - Player.HEAVY_SPEED) < 0.05, "heavy things are slow", _player.velocity.x)
	Input.action_press("jump")
	var top: float = await _peak(40)
	check(top < 0.5, "no high jump with a heavy thing", top)
	GreyBox.solid(_room, Vector3(1, 3, 4), Vector3(_player.position.x + 0.85, 3, 0))
	await wait(3)
	await hold("grab", 3)
	check(_player.carried != null, "does not put a thing inside a wall")


func _climb() -> void:
	await _world()
	GreyBox.solid(_room, Vector3(3, 0.4, 1.6), Vector3(0, 4, -1.2))
	var ladder := Climbable.new()
	ladder.position = Vector3(0, 0, -0.2)
	ladder.height = 4.0
	ladder.top_exit = Vector3(0, 4, -0.7)
	_room.add_child(ladder)
	await wait(5)
	Input.action_press("move_away")
	check(await until(func(): return _player.state == Player.State.CLIMB, 60), "takes the ladder")
	await _hands("ladder")
	var up: bool = await until(func(): return _player.position.y > 3.95 and _player.is_on_floor(), 300)
	check(up, "steps off at the top", _player.position)
	_clear_buttons()
	_player.return_to(Vector3(0, 0.05, 0))
	await wait(40)
	check(_player.state == Player.State.NORMAL and _player.position.y < 0.1,
			"being moved stops a climb", _player.position)
	Input.action_press("move_away")
	await wait(60)
	Input.action_release("move_away")
	var y := _player.position.y
	await wait(30)
	check(_player.state == Player.State.CLIMB and absf(_player.position.y - y) < 0.01, "waits on the ladder",
			[_player.state, y, _player.position])
	await hold("jump", 5)
	check(_player.state == Player.State.NORMAL, "jumps off the ladder")


func _swing() -> void:
	await _world()
	var rope := SwingRope.new()
	rope.length = 4.0
	rope.position = Vector3(0, 6.6, 0)
	_room.add_child(rope)
	var told := [false]
	rope.weight_changed.connect(func(on): told[0] = on)
	await wait(5)
	await hold("jump", 30)
	check(_player.state == Player.State.SWING and told[0], "catches the rope and his weight counts")
	var highest := 0.0
	for i in 360:
		Input.action_release("move_left")
		Input.action_release("move_right")
		Input.action_press("move_right" if rope.angular_speed >= 0.0 else "move_left")
		await physics_frame
		highest = maxf(highest, rope.angle)
	check(highest > 0.6, "swings higher with his weight", highest)
	await _hands("rope")
	await until(func(): return rope.angle > 0.2 and rope.angular_speed > 0.8)
	await hold("jump", 2)
	check(_player.state == Player.State.NORMAL and _player.velocity.x > 2.0 and not told[0],
			"flies off the rope", _player.velocity)


func _abilities() -> void:
	await _world()
	for ability: StringName in _player.abilities:
		_player.set_ability(ability, false)
	Input.action_press("run")
	await hold("move_right", 40)
	check(absf(_player.velocity.x - Player.WALK_SPEED) < 0.05, "run can be taken away", _player.velocity.x)
	_clear_buttons()
	await wait(20)
	Input.action_press("jump")
	var top: float = await _peak(30)
	check(top < 0.1, "jump can be taken away", top)
	await hold("jump_back", 3)
	check(_player.state == Player.State.NORMAL, "jump back can be taken away")
	_block(Vector3(_player.position.x + 0.95, 0.52, 0))
	await wait(5)
	await hold("grab", 5)
	check(_player.state == Player.State.NORMAL, "push can be taken away")
	_player.set_ability(&"push", true)
	Input.action_press("grab")
	await wait(3)
	check(_player.state == Player.State.PUSH, "push can be given back")


func _torch() -> void:
	await _world()
	check(_player.torch.is_on, "torch starts on")
	await hold("torch", 3)
	check(not _player.torch.is_on and not _player.torch.light.visible, "torch turns off")
	await hold("torch", 3)
	_player.carried = _thing(false, Vector3(0, 3, 0))
	_player.carried.pick_up()
	await wait(3)
	check(_player.torch.is_on and _player.torch.position.y < 0.9, "clips to the belt and still shines")


func _fall() -> void:
	await _world(-20.0, 2.0)
	await wait(5)
	var fell := [false]
	_player.fell.connect(func(): fell[0] = true)
	Input.action_press("move_right")
	check(await until(func(): return fell[0], 300), "notices a fall")
	_clear_buttons()
	await wait(20)
	check(_player.is_on_floor() and _player.position.x < 2.0, "returns to a safe place", _player.position)


func _walls() -> void:
	await _world()
	var wall := GreyBox.solid(_room, Vector3(2, 4, 0.2), Vector3(0, 4, 1.8))
	var camera := SideCamera.new()
	camera.target = _player
	_room.add_child(camera)
	await wait(5)
	var visual: MeshInstance3D = wall.get_child(1)
	check(visual.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
			"a wall in front of Aran opens")
	await hold("move_right", 150)
	await wait(60)
	check(visual.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "the wall comes back")


func _finger(index: int, place: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = place
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _drag(index: int, place: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = place
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _touch() -> void:
	await _world()
	var layer := CanvasLayer.new()
	var controls := TouchControls.new()
	layer.add_child(controls)
	_room.add_child(layer)
	await wait(3)
	var to_screen := root.get_screen_transform() * controls.get_global_transform_with_canvas()
	var stick := Vector2(300, controls.size.y - 300)
	_finger(0, to_screen * stick, true)
	_drag(0, to_screen * (stick + Vector2(TouchControls.STICK_RADIUS, 20)))
	await wait(40)
	check(absf(_player.velocity.x - Player.WALK_SPEED) < 0.1 and absf(_player.velocity.z) < 0.01,
			"left thumb walks straight", _player.velocity)
	_drag(0, to_screen * (stick + Vector2(TouchControls.STICK_RADIUS * 1.5, 0)))
	await wait(40)
	check(_player.velocity.x > 4.5, "pushing further runs", _player.velocity.x)
	_finger(1, to_screen * controls.button_center(0), true)
	await wait(2)
	check(_player.state == Player.State.JUMP_BACK, "right thumb jumps back while the left one runs")
	_finger(1, Vector2.ZERO, false)
	_finger(0, Vector2.ZERO, false)
	await wait(40)
	check(absf(_player.velocity.x) < 0.01, "lifting the thumb stops him", _player.velocity.x)
	for i in TouchControls.BUTTONS.size():
		for j in i:
			var gap: float = controls.button_center(i).distance_to(controls.button_center(j)) \
					- TouchControls.BUTTONS[i][3] - TouchControls.BUTTONS[j][3]
			check(gap > 5.0, "buttons %d and %d do not touch" % [i, j], gap)


# --- The real test room ------------------------------------------------------------

func _room_book_to_desk() -> void:
	await _test_room(Vector3(-0.3, 0.1, -0.6))
	Input.action_press("grab")
	await wait(3)
	Input.action_press("move_right")
	await until(func(): return _room.get_node("Book").position.x > 2.75, 400)
	_clear_buttons()
	await wait(5)
	Input.action_press("move_right")
	await hold("jump", 40)
	check(_player.position.y > 0.95, "gets onto the book", _player.position)
	for goal: float in [3.3, 5.6]:
		for attempt in 4:
			await until(func(): return _player.is_on_floor() or _player.state != Player.State.NORMAL, 60)
			await wait(12)
			await hold("jump", 55)
			if _player.position.y > goal - 0.05:
				break
		check(_player.position.y > goal - 0.05, "climbs to %s metres" % goal, _player.position)


func _room_gaps() -> void:
	await _test_room(Vector3(15.6, 1.3, 0))
	Input.action_press("move_right")
	await until(func(): return _player.position.x > 16.85)
	await hold("jump", 45)
	check(_player.position.x > 18.0 and _player.position.y > 1.1, "walks and jumps the small gap", _player.position)
	Input.action_press("run")
	await until(func(): return _player.position.x > 21.35)
	await hold("jump", 45)
	check(_player.position.x > 24.0 and _player.position.y > 1.1, "runs and jumps the big gap", _player.position)


func _room_swing() -> void:
	await _test_room(Vector3(33.0, 1.3, 1.0))
	var rope: SwingRope
	for child in _room.get_children():
		if child is SwingRope:
			rope = child
	Input.action_press("run")
	Input.action_press("move_right")
	await until(func(): return _player.position.x > 35.8)
	Input.action_press("jump")
	check(await until(func(): return _player.state == Player.State.SWING, 60), "catches the swing", _player.position)
	Input.action_release("jump")
	for i in 900:
		Input.action_release("move_left")
		Input.action_release("move_right")
		Input.action_press("move_right" if rope.angular_speed >= 0.0 else "move_left")
		await physics_frame
		if rope.angle > 0.45 and rope.angular_speed > 0.5:
			break
	Input.action_press("move_right")
	await hold("jump", 5)
	await wait(90)
	check(_player.position.x > 41.9 and _player.position.y > 1.1, "lands on the far side", _player.position)
