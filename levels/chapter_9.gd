extends Chapter
## Chapter 9: The hidden castle, in grey.
## Order: P37, S14, A25, P38, A26, S15, P39, A27, P40, A28.
## Arjun's room 0-24, the turning classroom 31-53, the classroom 58-78,
## the false home 80-106, the dark road 110-176.

const BACK := -2.5
const NIGHT := Color(0.17, 0.18, 0.25)
const WOOD := Color(0.34, 0.25, 0.18)


func _start_place() -> Vector3:
	return Vector3(1.2, 0.05, 0.6)


func _build() -> void:
	_arjuns_room()
	_doll_under_bed()
	_turning_class()
	_old_cupboard()
	_false_home()
	_road()
	_giants_foot()


func _room(from: float, to: float, height := 7.0, wall := NIGHT, wall_here := true) -> void:
	var pieces := maxi(1, ceili((to - from) / 14.0))
	var length := (to - from) / pieces
	for i in pieces:
		var x := from + (i + 0.5) * length
		GreyBox.solid(self, Vector3(length, 1, 5), Vector3(x, 0, 0))
		if wall_here:
			GreyBox.solid(self, Vector3(length, height, 0.5), Vector3(x, height, BACK - 0.25), wall)
	GreyBox.barrier(self, Vector3(to - from, 12, 0.5), Vector3((from + to) * 0.5, 12, 2.75))
	if not wall_here:
		GreyBox.barrier(self, Vector3(to - from, 12, 0.5), Vector3((from + to) * 0.5, 12, BACK - 0.25))


func _end_wall(x: float, height := 7.0, color := NIGHT) -> StaticBody3D:
	return GreyBox.solid(self, Vector3(0.6, height, 5), Vector3(x, height, 0), color)


func _attack(number_of: int, x: float, needs: String, from: HorrorAttack.From, ending: HorrorAttack.Ending,
		look: Node3D, seconds := 2.0) -> HorrorAttack:
	var attack := HorrorAttack.new()
	attack.name = "Attack%d" % number_of
	attack.id = "c9_a%d" % number_of
	attack.chapter_number = 9
	attack.size = Vector3(1, 6, 8)
	attack.position = Vector3(x, 0, 0)
	attack.needs = needs
	attack.from = from
	attack.ending = ending
	attack.warning_seconds = seconds
	attack.visual = look
	add_child(attack)
	return attack


# --- Puzzle 37 and Scene 14 -----------------------------------------------------------------------

const TOYS := ["Boat", "Blocks", "Bear", "Ball", "Train", "Kite"]


## The shape of one toy. It looks the same in the photo and in the room.
static func toy_shape(parent: Node3D, toy: String, size := 1.0, glow := 0.3) -> void:
	var parts := {
		"Boat": [[0.6, 0.18, 0.24, 0, -0.08, 0.2, 0.42, 0.8], [0.05, 0.36, 0.05, 0, 0.16, 0.5, 0.35, 0.2], [0.24, 0.22, 0.03, 0.12, 0.2, 0.95, 0.95, 0.95]],
		"Blocks": [[0.24, 0.24, 0.24, -0.14, -0.08, 0.85, 0.2, 0.2], [0.24, 0.24, 0.24, 0.14, -0.08, 0.2, 0.45, 0.85], [0.24, 0.24, 0.24, 0, 0.17, 0.9, 0.8, 0.2]],
		"Bear": [[0.36, 0.36, 0.28, 0, -0.04, 0.5, 0.32, 0.18], [0.26, 0.24, 0.24, 0, 0.26, 0.58, 0.38, 0.22], [0.08, 0.08, 0.06, -0.12, 0.41, 0.58, 0.38, 0.22], [0.08, 0.08, 0.06, 0.12, 0.41, 0.58, 0.38, 0.22]],
		"Ball": [[0.36, 0.36, 0.36, 0, 0, 0.9, 0.18, 0.15], [0.38, 0.1, 0.38, 0, 0, 0.95, 0.95, 0.9]],
		"Train": [[0.7, 0.2, 0.26, 0, -0.06, 0.15, 0.55, 0.25], [0.22, 0.3, 0.26, -0.22, 0.16, 0.15, 0.55, 0.25], [0.09, 0.2, 0.09, 0.22, 0.14, 0.1, 0.1, 0.1]],
		"Kite": [[0.42, 0.42, 0.04, 0, 0.08, 0.95, 0.6, 0.1], [0.05, 0.4, 0.03, 0, -0.32, 0.85, 0.3, 0.5]],
	}
	for part: Array in parts[toy]:
		var piece := GreyBox.mesh(parent, Vector3(part[0], part[1], part[2]) * size, Vector3(part[3], part[4], 0) * size, Color(part[5], part[6], part[7]), glow)
		if toy == "Kite" and part[0] > 0.3:
			piece.rotation.z = PI * 0.25


class ToysPuzzle:
	extends Puzzle
	const WHEELS := ["WheelSmall", "WheelMiddle", "WheelLarge"]
	var toys := {}
	var homes := {}
	var wheels := {}
	var given := 0
	var stack: Array[String] = []
	var lid: Node3D
	var box: Node3D
	var wall: Node3D
	var quiet := true

	func right() -> int:
		var count := 0
		for toy: String in homes:
			count += int(homes[toy].thing == toys[toy])
		return count

	func on_changed() -> void:
		if quiet or state == State.SOLVED:
			return
		progress()
		var now := right()
		lid.rotation.x = -1.1 if now == 6 else 0.0
		while given < 3 and now >= (given + 1) * 2:
			var wheel: Carryable = wheels[WHEELS[given]]
			wheel.visible = true
			wheel.let_go(Vector3(4.9 + given * 0.6, 1.4, 0.9), Vector3.ZERO)
			given += 1
			Sounds.play(&"solved", -10.0)

	## The music box takes wheels only when the room is right again.
	func take(thing: Carryable, _where: Node3D) -> bool:
		if not String(thing.name) in WHEELS or state != State.ACTIVE:
			return false
		if right() < 6:
			Sounds.play(&"click")
			Game.chapter.player.set_deferred("carried", thing)
			return true
		stack.append(String(thing.name))
		thing.pick_up()
		thing.global_position = box.global_position + Vector3(0, 0.95 + 0.24 * stack.size(), 0)
		thing.reset_physics_interpolation()
		Sounds.play(&"click")
		progress()
		if stack.size() == 3:
			_play.call_deferred()
		return true

	func _play() -> void:
		if "".join(stack) == "WheelLargeWheelMiddleWheelSmall":
			Sounds.play(&"song_box", -2.0)
			solve()
			return
		Sounds.play(&"song_back", 0.0)  # The song plays backwards, and the toys move again.
		Sounds.play(&"laugh", -6.0)
		for i in 3:
			wheels[stack[i]].let_go(box.global_position + Vector3(1.0 + i * 0.6, 1.0, 2.5), Vector3.ZERO)
		stack.clear()
		mix()

	## Every toy goes to a wrong place.
	func mix() -> void:
		quiet = true
		var names := homes.keys()
		for toy: String in names:
			homes[toy].thing = null
		var step := 1 + randi() % 5
		for i in names.size():
			homes[names[(i + step) % names.size()]].put(toys[names[i]])
		quiet = false
		on_changed()

	func _show_solved() -> void:
		quiet = true
		for toy: String in homes:
			homes[toy].thing = null
		for toy: String in homes:
			homes[toy].put(toys[toy])
			homes[toy].grabs_nothing = true
		for i in 3:
			var wheel: Carryable = wheels[["WheelLarge", "WheelMiddle", "WheelSmall"][i]]
			wheel.visible = true
			wheel.pick_up()
			wheel.global_position = box.global_position + Vector3(0, 1.19 + 0.24 * i, 0)
		wall.position.y = 21.0


func _arjuns_room() -> void:
	_room(0.0, 31.0, 6.0)
	_end_wall(-0.3)
	add_lamp(Vector3(11.0, 2.6, -1.0), 1.7, 8.0)
	add_lamp(Vector3(2.7, 4.2, -0.4), 0.9, 4.5)
	add_lamp(Vector3(20.6, 3.6, -0.8), 0.7, 5.5, Color(0.6, 0.7, 1.0))  # The moon.
	add_zone(0.0, 26.0, 11.0, 3.0)
	GreyBox.mesh(self, Vector3(0.3, 0.5, 0.3), Vector3(11.0, 1.9, -2.2), Color(1.0, 0.8, 0.45), 1.6)
	# The furniture: window, table, bed, shelf and wall.
	GreyBox.mesh(self, Vector3(1.8, 1.5, 0.06), Vector3(8.0, 2.9, BACK + 0.04), Color(0.2, 0.28, 0.5), 0.5)
	GreyBox.mesh(self, Vector3(2.0, 0.12, 0.5), Vector3(8.0, 1.95, BACK + 0.25), WOOD)
	GreyBox.mesh(self, Vector3(1.7, 0.12, 0.9), Vector3(10.9, 1.1, -1.9), WOOD)
	for side: float in [-0.75, 0.75]:
		GreyBox.mesh(self, Vector3(0.1, 1.1, 0.8), Vector3(10.9 + side, 0.55, -1.9), WOOD)
	GreyBox.mesh(self, Vector3(4.6, 0.35, 1.4), Vector3(15.0, 1.25, -1.75), Color(0.4, 0.45, 0.62), 0.05)
	GreyBox.mesh(self, Vector3(0.9, 0.22, 1.0), Vector3(13.4, 1.53, -1.75), Color(0.85, 0.85, 0.88), 0.15)
	for x: float in [12.8, 17.2]:
		GreyBox.mesh(self, Vector3(0.14, 2.2 if x < 14.0 else 1.5, 1.4), Vector3(x, 1.1 if x < 14.0 else 0.75, -1.75), WOOD)
	GreyBox.mesh(self, Vector3(1.9, 0.12, 0.6), Vector3(19.4, 1.95, BACK + 0.3), WOOD)
	GreyBox.mesh(self, Vector3(0.12, 0.12, 0.2), Vector3(22.0, 3.0, BACK + 0.1), Color(0.7, 0.6, 0.4), 0.3)

	var puzzle := ToysPuzzle.new()
	puzzle.name = "Toys"
	puzzle.id = "c9_p37"
	puzzle.clue = "C9_P37_CLUE"
	puzzle.next_place = Vector3(5.6, 0.05, 0.6)
	var spots := {"Boat": Vector3(8.0, 2.2, -2.2), "Blocks": Vector3(10.9, 1.36, -1.9), "Bear": Vector3(13.5, 1.85, -1.7),
			"Ball": Vector3(16.0, 0.22, -1.7), "Train": Vector3(19.4, 2.18, -2.2), "Kite": Vector3(22.0, 2.9, -2.3)}
	for toy: String in TOYS:
		var thing := Carryable.new()
		thing.name = toy
		for axis: String in ["x", "y", "z"]:
			thing.set("axis_lock_angular_" + axis, true)
		var shape := CollisionShape3D.new()
		var cube := BoxShape3D.new()
		cube.size = Vector3(0.4, 0.36, 0.3)
		shape.shape = cube
		thing.add_child(shape)
		toy_shape(thing, toy)
		add_child(thing)
		puzzle.toys[toy] = thing
		var home := Holder.new()
		home.name = "Home" + toy
		home.size = Vector3(1.3, 2.2, 2.2)
		var spot: Vector3 = spots[toy]
		home.position = Vector3(spot.x, 0, -1.4)
		home.hold_at = Vector3(0, spot.y, spot.z + 1.4)
		home.accepts = func(given: Carryable): return String(given.name) in TOYS
		add_child(home)
		home.changed.connect(puzzle.on_changed)
		puzzle.homes[toy] = home
	# The ball is under the bed, but not in its place. It rolls out by itself.
	var wrong := {"Boat": "Train", "Train": "Bear", "Bear": "Kite", "Kite": "Blocks", "Blocks": "Boat"}
	for toy: String in wrong:
		puzzle.homes[wrong[toy]].put(puzzle.toys[toy])
	var ball: Carryable = puzzle.toys["Ball"]
	ball.position = Vector3(15.4, 0.25, -0.2)
	ball.visible = false
	add_trigger("c9_scare", 12.2, func():
		ball.visible = true
		ball.pick_up()
		Sounds.play(&"step", -16.0)
		var roll := ball.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		roll.tween_property(ball, "global_position", Vector3(16.3, 0.22, 1.0), 1.6).from(Vector3(15.6, 0.22, -1.7))
		roll.tween_callback(func(): ball.let_go(ball.global_position, Vector3.ZERO)))
	# The wheels of the music box. They lie in a drawer until it opens.
	for i in 3:
		var wheel := Carryable.new()
		wheel.name = ToysPuzzle.WHEELS[i]
		var wide := 0.32 + 0.2 * i
		for axis: String in ["x", "y", "z"]:
			wheel.set("axis_lock_angular_" + axis, true)
		GreyBox.fill(wheel, Vector3(wide, 0.2, wide), Color(0.85, 0.68, 0.3))
		(wheel.get_child(1) as MeshInstance3D).material_override = GreyBox.material(Color(0.85, 0.68, 0.3), 0.5)
		add_child(wheel)
		wheel.position = Vector3(6.0, 0.5, -2.3)
		wheel.visible = false
		wheel.pick_up()
		puzzle.wheels[ToysPuzzle.WHEELS[i]] = wheel
	puzzle.box = Node3D.new()
	puzzle.box.name = "MusicBox"
	puzzle.box.position = Vector3(3.9, 0, -1.6)
	add_child(puzzle.box)
	GreyBox.mesh(puzzle.box, Vector3(1.3, 1.05, 1.0), Vector3(0, 0.53, 0), Color(0.42, 0.18, 0.24), 0.12)
	puzzle.lid = Node3D.new()
	puzzle.lid.position = Vector3(0, 1.08, -0.5)
	GreyBox.mesh(puzzle.lid, Vector3(1.3, 0.08, 1.0), Vector3(0, 0, 0.5), Color(0.5, 0.22, 0.28), 0.15)
	puzzle.box.add_child(puzzle.lid)
	var area := Area3D.new()
	area.collision_layer = Layers.TRIGGER
	area.collision_mask = 0
	area.set_meta("takes", puzzle)
	var reach := CollisionShape3D.new()
	var big := BoxShape3D.new()
	big.size = Vector3(1.2, 2.0, 2.4)
	reach.shape = big
	reach.position = Vector3(0, 1.0, 0.8)
	area.add_child(reach)
	puzzle.box.add_child(area)
	# The photo: the same room, small, with every toy in its place.
	var photo := Node3D.new()
	photo.position = Vector3(2.7, 3.35, BACK + 0.05)
	photo.scale = Vector3(1.55, 1.55, 1.0)
	add_child(photo)
	GreyBox.mesh(photo, Vector3(2.7, 1.7, 0.06), Vector3.ZERO, Color(0.7, 0.6, 0.4), 0.15)
	GreyBox.mesh(photo, Vector3(2.5, 1.5, 0.06), Vector3(0, 0, 0.02), Color(0.86, 0.8, 0.66), 0.35)
	var small := func(x: float, y: float) -> Vector3: return Vector3((x - 15.0) * 0.155, (y - 1.75) * 0.34, 0.1)
	for piece: Array in [[8.0, 1.85, 2.0, 0.12], [10.9, 1.05, 1.7, 0.12], [15.0, 1.25, 4.6, 0.35], [19.4, 1.95, 1.9, 0.12]]:
		GreyBox.mesh(photo, Vector3(piece[2] * 0.155, piece[3] * 0.4, 0.02), small.call(piece[0], piece[1]), WOOD, 0.1)
	for toy: String in TOYS:
		var mini := Node3D.new()
		mini.position = small.call(spots[toy].x, spots[toy].y + 0.12) + Vector3(0, 0, 0.03)
		toy_shape(mini, toy, 0.55, 0.7)
		photo.add_child(mini)
	puzzle.wall = GreyBox.solid(self, Vector3(0.6, 7, 5), Vector3(25.0, 7, 0), NIGHT)
	add_child(puzzle)
	puzzle.quiet = false
	puzzle.start()
	# The train opens when it is home. Something small is inside.
	var train_home: Holder = puzzle.homes["Train"]
	var light_here := [false]
	train_home.changed.connect(func():
		if train_home.thing == puzzle.toys["Train"] and not light_here[0] and not Game.is_marked("lights", "c9_train"):
			light_here[0] = true
			add_light("c9_train", Vector3(19.7, 1.3, 0.1)))
	add_trigger("c9_scene_14_start", 5.0, _scene_14, Vector3(8, 9, 8)).needs = "c9_p37"


func _scene_14() -> void:
	await story.play("c9_scene_14", [
		{"close": 0.7},
		{"feel": &"angry"},
		{"do": func():
			player.facing = -1.0
			player.model.act = &"look"
			Sounds.play(&"song_box", -8.0)},
		{"wait": 2.0},
		{"tv": 0.6, "clarity": 1.0, "time": 5.0, "picture": Memories.happy_father()},
		{"feel": &"surprise"},
		{"wait": 1.6},
		{"tv": 0.55, "clarity": 1.0, "time": 5.0, "picture": Memories.empty_bed()},
		{"feel": &"sad"},
		{"wait": 2.4},
		{"say": "C9_S14", "by": &"aran"},
		{"wait": 1.4},
		{"do": func():
			player.model.act = &""
			player.facing = 1.0
			Sounds.play(&"click", -14.0)},
	])
	if is_inside_tree():
		Game.silent_checkpoint()


# --- Attack 25 ----------------------------------------------------------------------------------------

func _doll_under_bed() -> void:
	var attack := _attack(25, 14.4, "c9_p37", HorrorAttack.From.AWAY, HorrorAttack.Ending.RUNS_AWAY, Creatures.doll(), 3.2)
	var ball: Node3D = get_node("Ball")
	attack.warned.connect(func():
		var hand := GreyBox.mesh(self, Vector3(0.3, 0.12, 0.14), Vector3(16.0, 0.14, -2.4), Color(0.8, 0.78, 0.74), 0.4)
		var tween := ball.create_tween()
		tween.tween_property(ball, "global_position", Vector3(16.0, 0.2, 0.4), 0.7)
		tween.tween_property(ball, "global_position", Vector3(16.0, 0.2, -2.2), 0.9)
		tween.tween_property(ball, "global_position", Vector3(15.4, 0.2, 0.2), 0.8)
		var push := hand.create_tween()
		push.tween_interval(1.6)
		push.tween_property(hand, "position:z", -0.7, 0.4)
		push.tween_interval(1.0)
		push.tween_callback(hand.queue_free))
	# Through the open wall, into the classroom that turns.
	var into := add_trigger("c9_to_class", 27.5, func():
		await blink_to(Vector3(33.0, 0.05, 0.6))
		if is_inside_tree() and not Game.busy:
			Game.silent_checkpoint())
	into.needs = "c9_a25"


# --- Puzzle 38 --------------------------------------------------------------------------------------------

func _turning_class() -> void:
	var puzzle := TurningRoom.new()
	puzzle.name = "Turning"
	puzzle.id = "c9_p38"
	puzzle.clue = "C9_P38_CLUE"
	puzzle.next_place = Vector3(59.6, 0.05, 0.6)
	puzzle.position = Vector3(42.0, 0, 0)
	puzzle.book = PushBlock.new()
	puzzle.book.name = "HeavyBook"
	puzzle.book.weight = 1.1
	GreyBox.fill(puzzle.book, Vector3(1.1, 0.8, 1.1), Color(0.42, 0.14, 0.13))
	GreyBox.mesh(puzzle.book, Vector3(1.14, 0.5, 1.0), Vector3(0.02, 0, 0.06), Color(0.85, 0.82, 0.7), 0.1)
	puzzle.book.position = Vector3(49.0, 0.42, 0.3)
	add_child(puzzle)
	add_child(puzzle.book)
	puzzle.start()
	add_zone(30.0, 54.0, 14.5, 4.6)
	add_lamp(Vector3(42.0, 3.5, 1.4), 1.5, 11.0)


# --- Attack 26 ----------------------------------------------------------------------------------------------

func _old_cupboard() -> void:
	_room(58.0, 79.4)
	_end_wall(57.7)
	add_zone(58.0, 79.0, 9.5, 2.6)
	add_lamp(Vector3(67.0, 3.8, -0.6), 1.4, 7.0)
	GreyBox.mesh(self, Vector3(4.6, 2.0, 0.08), Vector3(62.4, 3.0, BACK + 0.05), Color(0.1, 0.2, 0.16), 0.08)
	GreyBox.mesh(self, Vector3(2.6, 0.16, 1.1), Vector3(62.2, 1.35, -1.7), WOOD)  # The teacher's desk.
	GreyBox.mesh(self, Vector3(2.4, 1.3, 0.1), Vector3(62.2, 0.65, -1.2), WOOD)
	GreyBox.mesh(self, Vector3(1.9, 4.2, 0.1), Vector3(68.2, 2.1, BACK + 0.1), Color(0.02, 0.02, 0.02))
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(self, Vector3(0.12, 4.3, 1.0), Vector3(68.2 + side, 2.15, -2.0), WOOD)
	var door := GreyBox.mesh(self, Vector3(1.0, 4.1, 0.1), Vector3(67.75, 2.1, -1.4), WOOD)
	door.rotation.y = 0.35
	var attack := _attack(26, 68.4, "c9_p38", HorrorAttack.From.BEHIND, HorrorAttack.Ending.RUNS_AWAY, Creatures.scratcher(), 2.4)
	attack.warned.connect(func():  # The door opens. Nothing is inside.
		door.create_tween().tween_property(door, "rotation:y", 1.4, 1.2)
		Sounds.play(&"creak"))


# --- Scene 15 and Puzzle 39 --------------------------------------------------------------------------------------

class HomePuzzle:
	extends Puzzle
	const MISTAKES := ["clock", "photo", "window", "soup", "voice"]
	const FALLS := 5.0  ## The memory number, every second.
	var walls: Array[Node3D] = []
	var warm: Array[Light3D] = []
	var tara: Node3D
	var long_hand: Node3D
	var spoon: Node3D
	var talks := 0
	var eating := false
	var eaten := 0.0
	var memory := 100.0
	var _shown := 100

	func found() -> int:
		return MISTAKES.filter(func(one): return Game.is_marked("seen", "c9_wrong_" + one)).size()

	func find(what: String) -> void:
		if state != State.ACTIVE or Game.is_marked("seen", "c9_wrong_" + what) or not Game.is_marked("seen", "c9_scene_15"):
			return
		Game.mark("seen", "c9_wrong_" + what)
		progress()
		Sounds.play(&"noise", -10.0)
		_dots(walls[found() - 1])
		if found() == 5:
			_break()
		else:
			_save.call_deferred()

	func _save() -> void:
		await get_tree().create_timer(0.6, false).timeout
		if is_inside_tree() and not Game.busy and Game.chapter.player.state == Player.State.NORMAL and not eating:
			Game.silent_checkpoint()

	func _dots(wall: Node3D) -> void:
		var middle := wall.position
		wall.visible = false
		for i in 40:
			var dot := GreyBox.mesh(self, Vector3.ONE * 0.12, middle + Vector3(randf_range(-2.4, 2.4), randf_range(-2.2, 2.2), 0.3), Color(0.7, 0.72, 0.75), 0.7)
			var tween := dot.create_tween()
			tween.tween_property(dot, "position:y", dot.position.y + randf_range(-0.6, 1.4), randf_range(0.8, 1.8))
			tween.parallel().tween_property(dot, "scale", Vector3.ONE * 0.05, 1.8)
			tween.tween_callback(dot.queue_free)

	func _break() -> void:
		var player := Game.chapter.player
		player.control = false
		await get_tree().create_timer(3.4 if talks >= 3 else 0.8, false).timeout
		if not is_inside_tree():
			return
		await Game.chapter.story.whisper("C9_KNOWS")
		if not is_inside_tree():
			return
		Sounds.play(&"glass", 2.0)
		Sounds.play(&"thump", 2.0)
		solve()

	func talk() -> void:
		if state != State.ACTIVE or Game.chapter.story.playing or eating or not Game.is_marked("seen", "c9_scene_15"):
			return
		talks += 1
		Game.chapter.story.whisper("C9_TARA_%d" % mini(talks, 3), &"false_tara")
		if talks >= 3:
			find("voice")

	func eat(player: Player) -> void:
		if state != State.ACTIVE or eating or player.carried or not Game.is_marked("seen", "c9_scene_15"):
			return
		eating = true
		eaten = 0.0
		player.hold_still()
		player.model.act = &"sit"

	func _physics_process(delta: float) -> void:
		super(delta)
		if long_hand:
			long_hand.rotation.z += 0.5 * delta  # Backwards.
		if state != State.ACTIVE or not eating or Game.busy or Game.chapter == null:
			return
		var player := Game.chapter.player
		var before := eaten
		eaten += delta
		spoon.position.y = 1.35 + 0.35 * absf(sin(eaten * 2.0))
		if floori(eaten / 1.5) != floori(before / 1.5):
			Sounds.play(&"tick", -10.0)
		memory = maxf(0.0, 100.0 - FALLS * eaten)
		if int(memory) != _shown:
			_shown = int(memory)
			Hud.show_memory(_shown)
		if memory <= 0.0:
			eating = false
			player.model.act = &""
			Game.caught()
			return
		if eaten > 0.5 and player.control and (Input.is_action_just_pressed("grab") or Input.is_action_just_pressed("jump")):
			eating = false
			player.model.act = &""
			player.let_go()
			_shown = 100
			Hud.show_memory(100.0)
			if eaten > 2.5:  # He ate, but the plate is as full as before.
				find("soup")

	func _show_solved() -> void:
		for wall in walls:
			wall.visible = false
		for light in warm:
			light.visible = false
		eating = false


func _false_home() -> void:
	_room(79.4, 108.0, 7.0, Color(0.1, 0.1, 0.13))
	_end_wall(108.3)
	add_zone(80.5, 107.0, 11.0, 3.0)
	var puzzle := HomePuzzle.new()
	puzzle.name = "Home"
	puzzle.id = "c9_p39"
	puzzle.clue = "C9_P39_CLUE"
	puzzle.next_place = Vector3(83.5, 0.05, 0.6)
	add_child(puzzle)
	for i in 5:
		var wall := Node3D.new()
		wall.position = Vector3(83.0 + i * 5.2, 2.6, BACK + 0.06)
		GreyBox.mesh(wall, Vector3(5.2, 5.2, 0.05), Vector3.ZERO, Color(0.78, 0.6, 0.38), 0.16)
		puzzle.add_child(wall)
		puzzle.walls.append(wall)
	for x: float in [84.5, 93.0, 101.5]:
		puzzle.warm.append(add_lamp(Vector3(x, 4.0, 0.4), 2.6, 9.5, Color(1.0, 0.82, 0.55)))
	# 1. The clock goes backwards.
	var clock := _look_at("Clock", 85.4, func(): puzzle.find("clock"))
	var face := CylinderMesh.new()
	face.top_radius = 0.6
	face.bottom_radius = 0.6
	face.height = 0.08
	var round_face := MeshInstance3D.new()
	round_face.mesh = face
	round_face.rotation.x = PI * 0.5
	round_face.position = Vector3(0, 3.0, -0.95)
	round_face.material_override = GreyBox.material(Color(0.95, 0.93, 0.85), 0.3)
	clock.add_child(round_face)
	for i in 12:
		GreyBox.mesh(clock, Vector3(0.05, 0.1, 0.02), Vector3(sin(TAU * i / 12.0) * 0.5, 3.0 + cos(TAU * i / 12.0) * 0.5, -0.9), Color(0.1, 0.1, 0.1))
	puzzle.long_hand = Node3D.new()
	puzzle.long_hand.position = Vector3(0, 3.0, -0.88)
	GreyBox.mesh(puzzle.long_hand, Vector3(0.05, 0.46, 0.02), Vector3(0, 0.22, 0), Color(0.6, 0.1, 0.1), 0.3)
	clock.add_child(puzzle.long_hand)
	# 2. In the photo nobody has eyes.
	var photo := _look_at("FamilyPhoto", 88.8, func(): puzzle.find("photo"))
	GreyBox.mesh(photo, Vector3(1.9, 1.4, 0.05), Vector3(0, 2.9, -0.98), Color(0.4, 0.26, 0.14), 0.15)
	GreyBox.mesh(photo, Vector3(1.7, 1.2, 0.05), Vector3(0, 2.9, -0.95), Color(0.75, 0.8, 0.82), 0.3)
	for i in 3:
		var x := -0.5 + i * 0.5
		GreyBox.mesh(photo, Vector3(0.3, 0.34, 0.03), Vector3(x, 3.0 - 0.08 * (i % 2), -0.91), Color(0.68, 0.52, 0.42), 0.3)
		GreyBox.mesh(photo, Vector3(0.34, 0.4, 0.03), Vector3(x, 2.62 - 0.08 * (i % 2), -0.91), [Color(0.3, 0.4, 0.55), Color(0.75, 0.5, 0.2), Color(0.95, 0.95, 0.95)][i], 0.2)
		GreyBox.mesh(photo, Vector3(0.12, 0.02, 0.02), Vector3(x, 2.92 - 0.08 * (i % 2), -0.885), Color(0.3, 0.1, 0.1))
	# 3. The sunshine is only a painting. Its frame is the wrong way: the paint runs over the edge.
	var window := _look_at("PaintedWindow", 92.4, func(): puzzle.find("window"))
	GreyBox.mesh(window, Vector3(2.0, 1.8, 0.05), Vector3(0, 3.0, -0.98), Color(0.95, 0.95, 0.9), 0.25)
	GreyBox.mesh(window, Vector3(1.8, 1.0, 0.05), Vector3(0, 3.3, -0.95), Color(0.5, 0.78, 0.95), 0.6)
	GreyBox.mesh(window, Vector3(1.8, 0.6, 0.05), Vector3(0, 2.5, -0.95), Color(0.45, 0.7, 0.3), 0.5)
	GreyBox.mesh(window, Vector3(0.36, 0.36, 0.05), Vector3(0.5, 3.5, -0.92), Color(1.0, 0.9, 0.3), 1.2)
	for i in 4:  # Dry paint that ran down the wall.
		GreyBox.mesh(window, Vector3(0.06, 0.2 + 0.13 * (i % 3), 0.03), Vector3(-0.6 + i * 0.4, 2.08 - 0.06 * (i % 3), -0.93), Color(0.45, 0.7, 0.3), 0.4)
	# Things that are only things.
	var plant := _look_at("Plant", 95.4, func(): Sounds.play(&"hush", -16.0))
	GreyBox.mesh(plant, Vector3(0.5, 0.5, 0.5), Vector3(0, 0.25, -0.6), Color(0.6, 0.35, 0.22), 0.1)
	GreyBox.mesh(plant, Vector3(0.7, 0.9, 0.5), Vector3(0, 0.95, -0.6), Color(0.2, 0.5, 0.2), 0.15)
	# 4. The table with the soup.
	var table := _look_at("Table", 98.6, func(): puzzle.eat(player))
	GreyBox.mesh(table, Vector3(2.4, 0.12, 1.0), Vector3(0, 1.05, -0.6), WOOD, 0.05)
	for side: float in [-1.05, 1.05]:
		GreyBox.mesh(table, Vector3(0.12, 1.05, 0.9), Vector3(side, 0.52, -0.6), WOOD)
	GreyBox.mesh(table, Vector3(0.6, 0.16, 0.5), Vector3(0, 1.19, -0.4), Color(0.92, 0.92, 0.9), 0.2)
	GreyBox.mesh(table, Vector3(0.5, 0.04, 0.4), Vector3(0, 1.28, -0.4), Color(0.85, 0.45, 0.15), 0.7)
	for i in 2:
		GreyBox.mesh(table, Vector3(0.4, 0.2, 0.3), Vector3(-0.8 + i * 1.6, 1.2, -0.6), Color(0.75, 0.55, 0.3), 0.2)
	puzzle.spoon = GreyBox.mesh(table, Vector3(0.05, 0.05, 0.35), Vector3(0.38, 1.35, -0.3), Color(0.8, 0.8, 0.85), 0.4)
	# 5. False Tara.
	var girl := _look_at("FalseTara", 102.0, puzzle.talk)
	puzzle.tara = Creatures.false_tara()
	puzzle.tara.position = Vector3(0, 0, -0.3)
	girl.add_child(puzzle.tara)
	# The kitchen cupboard.
	var cupboard := _look_at("Cupboard", 105.2, Callable())
	GreyBox.mesh(cupboard, Vector3(1.5, 1.9, 0.7), Vector3(0, 0.95, -0.7), Color(0.6, 0.45, 0.3), 0.08)
	var leaf := GreyBox.mesh(cupboard, Vector3(0.7, 1.7, 0.06), Vector3(-0.35, 0.95, -0.32), Color(0.68, 0.52, 0.34), 0.12)
	cupboard.used.connect(func():
		cupboard.set_enabled(false)
		Sounds.play(&"creak", -8.0)
		leaf.create_tween().tween_property(leaf, "position:x", -0.95, 0.3)
		if not Game.is_marked("lights", "c9_cupboard"):
			add_light("c9_cupboard", cupboard.position + Vector3(0, 1.0, 0.6)))
	puzzle.start()
	for i in puzzle.found():  # After a checkpoint these walls are already gone.
		puzzle.walls[i].visible = false
	add_trigger("c9_scene_15_start", 82.0, _scene_15).needs = "c9_a26"

	# Attack 27: that is not Tara.
	var attack := _attack(27, 97.4, "c9_p39", HorrorAttack.From.FRONT, HorrorAttack.Ending.BREAKS, Creatures.doll(), 2.8)
	attack.fixed_side = 1.0
	attack.warned.connect(func():
		var crack: Node3D = puzzle.tara.get_node("Crack")
		crack.visible = true
		crack.create_tween().tween_property(crack, "scale", Vector3(2.4, 1, 1), 2.4).from(Vector3(0.2, 0.1, 1)))
	attack.screamed.connect(func():
		puzzle.tara.visible = false
		Hud.show_words(tr("NAME_FALSE_TARA"), "C9_SCREAM")
		Sounds.speak("C9_SCREAM")
		get_tree().create_timer(1.6, false).timeout.connect(Hud.hide_words))
	add_lamp(Vector3(101.6, 3.2, 1.0), 0.8, 4.0, Color(0.6, 0.7, 1.0))
	if Game.is_finished("c9_a27"):
		puzzle.tara.visible = false
		girl.set_enabled(false)
	attack.escaped.connect(func(): girl.set_enabled(false))
	# The broken house ends in the dark, and the road begins.
	var out := add_trigger("c9_to_road", 106.6, func():
		await blink_to(Vector3(117.0, 0.05, 0.6))
		if is_inside_tree() and not Game.busy:
			Game.silent_checkpoint())
	out.needs = "c9_a27"


func _look_at(title: String, x: float, action: Callable) -> Usable:
	var usable := Usable.new()
	usable.name = title
	usable.size = Vector3(1.2, 2.0, 1.8)
	usable.position = Vector3(x, 0, BACK + 1.1)
	if action.is_valid():
		usable.used.connect(action)
	add_child(usable)
	return usable


func _scene_15() -> void:
	await story.play("c9_scene_15", [
		{"close": 0.55},
		{"feel": &"happy"},
		{"do": func():
			player.facing = 1.0
			player.model.act = &"stand"
			player.shaking = 0.0},
		{"wait": 2.6},
		{"say": "C9_S15", "by": &"false_tara"},
		{"wait": 2.0},
		{"do": func(): player.model.act = &""},
	])
	if is_inside_tree():
		Game.silent_checkpoint()


# --- Puzzle 40 --------------------------------------------------------------------------------------------------

class RoadPuzzle:
	extends Puzzle
	const START := 117.0
	const EVERY := 16.0
	var doors: BellDoors
	var shadows: Shadows
	var stones: FallingStones
	var turn := 0  ## 0, 1 and 2.
	var arjun := 0  ## In round 1, the door that says the wrong name.
	var _near := -1
	var _heard := 0.0
	var _on := false
	var _chased := false  ## They run only after he leaves the street lamp.

	func setup() -> void:
		for i in 2:
			turn += int(Game.is_marked("seen", "c9_round_%d" % (i + 1)))
		_new_round()

	func _new_round() -> void:
		doors.ticks = turn == 0
		_chased = false
		shadows.active = false
		stones.active = _on
		doors.left = EVERY
		_other()
		for i in shadows._children.size():  # They start far behind him.
			shadows._children[i].global_position = Vector3(105.0 + i * 0.9, 0, -1.2 + 0.6 * i)

	func _other() -> void:
		arjun = (doors.right + 1 + randi() % 2) % 3
		_near = -1

	func line(number: int) -> String:
		match turn:
			0: return "C9_VOICE_ARJUN" if number == arjun else "C9_VOICE_BROTHER"
			1: return "C9_VOICE_GO" if number == doors.right else "C9_VOICE_STOP"
		return "C9_VOICE_RADIO" if number == doors.right else "C9_VOICE_GO"

	func _physics_process(delta: float) -> void:
		super(delta)
		if Game.chapter == null:
			return
		var player := Game.chapter.player
		var here := state == State.ACTIVE and player.global_position.x > 110.0 and Game.is_finished("c9_a27")
		if here != _on:
			_on = here
			doors.active = here
			shadows.active = here and _chased
			stones.active = here
			if not here:
				_quiet()
		if not here or Game.busy or Loader.busy or not player.control:
			return
		if not _chased and player.global_position.x > START + 3.2:
			_chased = true
			shadows.active = true
			Sounds.play(&"whispers", -4.0)
		_heard -= delta
		var now := -1
		for i in 3:
			if absf(player.global_position.x - doors.places[i].x) < 1.5:
				now = i
		if now != _near or (now >= 0 and _heard <= 0.0):
			_near = now
			_heard = 3.0
			if now < 0:
				_quiet()
				return
			Hud.show_words(Speakers.label(&"tara", Game.now["known"]), line(now))
			Sounds.speak(line(now))
			if turn == 2 and now == doors.right:
				Sounds.start_noise(-10.0, &"radio")
			else:
				Sounds.stop_noise()

	func _quiet() -> void:
		Hud.hide_words()
		Sounds.stop_noise()

	func on_chosen(right: bool) -> void:
		if state != State.ACTIVE:
			return
		_quiet()
		progress()
		shadows.active = false  # Nothing may wait for him at the start.
		stones.active = false
		if right:
			turn += 1
			if turn == 3:
				solve()
				return
			Game.mark("seen", "c9_round_%d" % turn)
			Sounds.play(&"solved", -8.0)
		else:
			Sounds.play(&"thump")
		await Game.chapter.blink_to(Vector3(START, 0.05, 0.6))
		if is_inside_tree() and not Game.busy:
			_new_round()
			Game.silent_checkpoint()

	func _show_solved() -> void:
		doors.active = false
		shadows.active = false
		stones.active = false

	func _exit_tree() -> void:
		Sounds.stop_noise()


func _road() -> void:
	_room(110.0, 176.0, 12.0, NIGHT, false)
	_end_wall(109.7, 5.0)
	_end_wall(148.0, 9.0)
	_end_wall(176.3, 9.0)
	add_zone(110.0, 148.0, 11.0, 2.8)
	GreyBox.mesh(self, Vector3(80, 24, 0.2), Vector3(143, 3, -14.0), Color(0.02, 0.03, 0.06), 0.5)
	for i in 14:
		GreyBox.mesh(self, Vector3(1.6, 0.012, 0.25), Vector3(112.0 + i * 4.8, 0.008, 1.4), Color(0.5, 0.5, 0.5), 0.12)
	add_lamp(Vector3(117.0, 4.0, 0.4), 1.2, 6.0)
	var doors := BellDoors.new()
	doors.name = "VoiceDoors"
	doors.every = RoadPuzzle.EVERY
	doors.active = false
	for i in 3:
		doors.places.append(Vector3(131.0 + i * 4.2, 0, BACK + 0.06))
	add_child(doors)
	for i in 3:
		add_lamp(Vector3(131.0 + i * 4.2, 3.6, -0.6), 0.55, 3.6, Color(0.7, 0.8, 1.0))
	var shadows := Shadows.new()
	shadows.name = "RoadShadows"
	shadows.from_x = 104.0
	shadows.to_x = 147.0
	shadows.count = 5
	shadows.speed = 0.9
	add_child(shadows)
	shadows.active = false
	var stones := FallingStones.new()
	stones.name = "Stones"
	add_child(stones)
	var puzzle := RoadPuzzle.new()
	puzzle.name = "Road"
	puzzle.id = "c9_p40"
	puzzle.clue = "C9_P40_CLUE"
	puzzle.next_place = Vector3(150.5, 0.05, 0.6)
	puzzle.doors = doors
	puzzle.shadows = shadows
	puzzle.stones = stones
	add_child(puzzle)
	doors.rang.connect(puzzle._other)
	doors.chosen.connect(puzzle.on_chosen)
	puzzle.setup()
	puzzle.start()


# --- Attack 28 and the last door ------------------------------------------------------------------------------------

const LAST_DOOR := 173.0
const SECOND_FOOT := 7.5

var _second := -1.0


func _giants_foot() -> void:
	add_zone(148.6, 176.0, 12.0, 3.2)
	var moon := add_lamp(Vector3(161.0, 7.0, 1.5), 2.2, 13.0, Color(0.65, 0.75, 1.0))
	GreyBox.mesh(self, Vector3(2.2, 4.4, 0.12), Vector3(LAST_DOOR, 2.2, BACK + 0.06), Color(0.95, 0.9, 0.75), 1.2)
	add_lamp(Vector3(LAST_DOOR, 2.6, -0.8), 1.6, 5.0)
	var pebbles: Array[Node3D] = []
	for i in 9:
		pebbles.append(GreyBox.mesh(self, Vector3.ONE * (0.12 + 0.04 * (i % 3)), Vector3(159.0 + i * 0.8, 0.08, -0.9 + (i % 4) * 0.6), Color(0.5, 0.49, 0.46), 0.1))
	var attack := _attack(28, 162.0, "c9_p40", HorrorAttack.From.ABOVE, HorrorAttack.Ending.RISES, Creatures.stone_foot(), 2.8)
	attack.fixed_side = 1.0
	attack.warned.connect(func():
		moon.create_tween().tween_property(moon, "light_energy", 0.25, 2.4)
		for i in 5:
			get_tree().create_timer(i * 0.55, false).timeout.connect(func(): Sounds.play(&"step", -6.0 + i * 1.5))
		for pebble in pebbles:
			var tween := pebble.create_tween().set_loops(5)
			tween.tween_property(pebble, "position:y", 0.35, 0.12)
			tween.tween_property(pebble, "position:y", 0.08, 0.14)
			tween.tween_interval(0.29))
	attack.escaped.connect(func():  # The road breaks.
		Sounds.play(&"thump", 4.0)
		for i in 8:
			GreyBox.mesh(self, Vector3(0.12, 0.02, 1.4), Vector3(160.0 + i * 1.2, 0.012, -1.4 + (i % 3) * 1.1), Color(0.01, 0.01, 0.01)).rotation.y = i * 0.7
		_second = SECOND_FOOT)
	if Game.is_finished("c9_a28"):
		_second = SECOND_FOOT
	var door := add_trigger("c9_end_start", LAST_DOOR - 0.4, _the_end, Vector3(1.4, 9, 8))
	door.needs = "c9_a28"


## The second foot. He must be through the door before it falls.
func _physics_process(delta: float) -> void:
	if _second < 0.0 or Game.busy or Loader.busy or story.playing or not player.control:
		return
	var before := _second
	_second -= delta
	if floori(_second * 2.0) != floori(before * 2.0):
		Sounds.play(&"step", lerpf(0.0, -12.0, _second / SECOND_FOOT))
	if _second < 0.0:
		var foot := Creatures.stone_foot()
		foot.scale = Vector3.ONE * 1.6
		foot.position = player.global_position + Vector3(1.6, 9.0, 0)
		add_child(foot)
		foot.create_tween().tween_property(foot, "position:y", 1.2, 0.35)
		await get_tree().create_timer(0.35, false).timeout
		if is_inside_tree() and not story.playing:
			Game.caught()


func _the_end() -> void:
	_second = -1.0
	await story.play("c9_end", [
		{"close": 0.6},
		{"do": func():
			player.facing = 1.0
			Sounds.play(&"thump", 4.0)},
		{"wait": 1.4},
		{"say": "C9_END_TARA", "by": &"tara"},
		{"say": "C9_END_ARAN", "by": &"aran", "pause": 0.6},
		{"wait": 1.0},
	])
	if is_inside_tree():
		await Hud.fade_to_dark(1.2)
		Game.finish_chapter()
