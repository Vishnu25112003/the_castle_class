extends Chapter
## Chapter 2: The endless corridor, in grey.
## Order: P4, A3, P5, P6, A4, S3, P7, S4. The small scare is between P5 and P6.

const GREEN := Color(0.19, 0.29, 0.25)
const LOCKER := Color(0.24, 0.32, 0.33)
const BACK := -2.5
const LOW := -4.0
const GATE_X := 84.0
const CLOCK := Vector3(80.0, 9.0, -1.0)
const LIBRARY_X := 180.0

var _far_sound := 9.0


func _start_place() -> Vector3:
	return Vector3(0.0, 0.05, 0.6)


func _build() -> void:
	add_corridor(-3.0, 30.0, 0.0, 5.0, GREEN)
	add_corridor(30.0, 140.0, 0.0, 5.0, GREEN)
	add_corridor(158.0, 175.0, LOW, 5.0, GREEN)
	add_corridor(176.0, 196.0, LOW)
	_wall(-3.5, 0.0)
	_wall(30.0, 0.0)
	_wall(175.5, LOW)
	_wall(196.5, LOW)
	_door_puzzle()
	_lockers()
	_floor_puzzle()
	_photos()
	_clock_puzzle()
	_spider_path()
	_run_puzzle()
	var arrival := add_trigger("c2_scene_4_start", LIBRARY_X, _scene_4, Vector3(6, 9, 8))
	arrival.position.y = LOW
	arrival.needs = "c2_p7"


func _wall(x: float, y: float) -> void:
	GreyBox.solid(self, Vector3(1, 16, 5), Vector3(x, y + 15, 0), GREEN)


## A far bell, creaking wood and heavy shoes walking somewhere.
func _process(delta: float) -> void:
	if story.playing or Game.busy:
		return
	_far_sound -= delta
	if _far_sound <= 0.0:
		_far_sound = randf_range(9.0, 20.0)
		Sounds.play([&"bell", &"creak", &"step"].pick_random(), -24.0)


# --- Puzzle 4 ---------------------------------------------------------------------------

class DoorPuzzle:
	extends Puzzle
	const ROUNDS := [40.0, 28.0, 18.0]
	var doors: BellDoors
	var signs: Array[MeshInstance3D] = []
	var turn := 0

	func on_chosen(right: bool) -> void:
		if state == State.SOLVED or not Game.chapter.player.control:
			return
		if right:
			turn += 1
			progress()
			_show_turn()
			if turn >= ROUNDS.size():
				solve()
				return
			doors.every = ROUNDS[turn]
		doors.active = false
		await Game.chapter.blink_to(Vector3(0.0, 0.05, 0.6))
		if is_inside_tree() and state != State.SOLVED:
			doors.active = true
			doors.ring()

	func _show_turn() -> void:
		for i in signs.size():
			signs[i].material_override = GreyBox.material(Style.WARM if i < turn else Color(0.1, 0.1, 0.1), 1.6 if i < turn else 0.0)

	func _show_solved() -> void:
		turn = ROUNDS.size()
		_show_turn()
		doors.active = false


func _door_puzzle() -> void:
	var puzzle := DoorPuzzle.new()
	puzzle.name = "Doors"
	puzzle.id = "c2_p4"
	puzzle.clue = "C2_P4_CLUE"
	puzzle.next_place = Vector3(32.0, 0.05, 0.6)
	puzzle.doors = BellDoors.new()
	puzzle.doors.name = "SixDoors"
	puzzle.doors.every = DoorPuzzle.ROUNDS[0]
	for i in 6:
		puzzle.doors.places.append(Vector3(4.0 + i * 4.4, 0.0, BACK + 0.06))
	puzzle.doors.chosen.connect(puzzle.on_chosen)
	add_child(puzzle.doors)
	for i in 3:  # One small light for every right door.
		puzzle.signs.append(GreyBox.mesh(self, Vector3(0.22, 0.22, 0.1), Vector3(-0.5 + i * 0.5, 3.1, BACK + 0.06), Color(0.1, 0.1, 0.1)))
	add_child(puzzle)
	puzzle.start()
	add_lamp(Vector3(6.2, 5.6, -0.8), 1.8, 6.5)
	_flicker(add_lamp(Vector3(19.4, 5.6, -0.8), 1.8, 6.5))


## Some lamps go on and off.
func _flicker(lamp: Light3D) -> void:
	var tween := lamp.create_tween().set_loops()
	for part: Array in [[0.0, 2.6], [1.0, 0.12], [0.0, 0.1], [1.0, 1.7], [0.0, 0.08], [1.0, 3.4]]:
		tween.tween_property(lamp, "visible", part[0] > 0.5, 0.0)
		tween.tween_interval(part[1])


# --- Attack 3 ----------------------------------------------------------------------------

const FIRST_LOCKER := 36.0
const LOCKER_STEP := 1.4

func _lockers() -> void:
	var leaves: Array[Node3D] = []
	for i in 10:
		var x := FIRST_LOCKER + i * LOCKER_STEP
		var leaf := Node3D.new()
		leaf.position = Vector3(x - 0.6, 1.7, BACK + 0.95)
		GreyBox.mesh(leaf, Vector3(1.2, 3.2, 0.07), Vector3(0.6, 0, 0), LOCKER)
		GreyBox.mesh(leaf, Vector3(0.5, 0.05, 0.02), Vector3(0.6, 1.1, 0.05), Color(0.05, 0.06, 0.06))
		add_child(leaf)
		leaves.append(leaf)
		if i < 9:
			GreyBox.solid(self, Vector3(1.36, 3.5, 0.9), Vector3(x, 3.5, BACK + 0.45), LOCKER.darkened(0.45))
	# The last locker stands open. A Little Light is inside.
	leaves[9].rotation.y = -1.9
	add_light("c2_locker", Vector3(FIRST_LOCKER + 9 * LOCKER_STEP, 0.9, BACK + 0.5))
	add_lamp(Vector3(38.5, 5.4, -0.6), 1.7, 6.5)

	var mop := Node3D.new()
	mop.position = Vector3(FIRST_LOCKER + 3 * LOCKER_STEP, 0.05, BACK + 1.15)
	GreyBox.mesh(mop, Vector3(0.07, 2.3, 0.07), Vector3(0, 1.2, 0), Color(0.5, 0.4, 0.28))
	GreyBox.mesh(mop, Vector3(0.45, 0.3, 0.3), Vector3(0, 2.4, 0), Color(0.55, 0.55, 0.5))
	mop.visible = Game.is_marked("seen", "c2_mop")
	if mop.visible:
		mop.rotation.x = PI * 0.5
	add_child(mop)
	var fall := add_trigger("c2_mop", FIRST_LOCKER + 2.6 * LOCKER_STEP, func():
		var leaf := leaves[3]
		var tween := create_tween()
		for k in 6:
			tween.tween_property(leaf, "rotation:y", -0.07 if k % 2 == 0 else 0.0, 0.06)
		tween.tween_callback(func(): mop.visible = true)
		tween.tween_property(leaf, "rotation:y", -1.8, 0.2)
		tween.parallel().tween_property(mop, "rotation:x", PI * 0.5, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_callback(Sounds.play.bind(&"board", -5.0)))
	fall.needs = "c2_p4"

	var attack := HorrorAttack.new()
	attack.name = "Attack3"
	attack.id = "c2_a3"
	attack.chapter_number = 2
	attack.size = Vector3(1, 6, 8)
	attack.position.x = FIRST_LOCKER + 3.7 * LOCKER_STEP
	attack.needs = "c2_p4"
	attack.from = HorrorAttack.From.AWAY
	attack.ending = HorrorAttack.Ending.BREAKS
	attack.visual = Creatures.zombie()
	attack.screamed.connect(func():
		var number := clampi(roundi((player.global_position.x + player.facing * 1.8 - FIRST_LOCKER) / LOCKER_STEP), 4, 8)
		create_tween().tween_property(leaves[number], "rotation:y", -2.0, 0.1))
	add_child(attack)


# --- Puzzle 5 ------------------------------------------------------------------------------

class FloorPuzzle:
	extends Puzzle
	var boards: NoisyFloor
	var shoes: GiantShoes
	var mats: Array[Mat] = []

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED or Game.busy or Game.chapter == null:
			return
		var player := Game.chapter.player
		var end := boards.global_position.x + boards.length
		if player.global_position.x > end + 0.5 and player.is_on_floor() \
				and shoes.state == GiantShoes.State.AWAY and boards.count < NoisyFloor.LIMIT:
			solve()

	func _show_solved() -> void:
		boards.active = false
		boards.quiet()

	func _prepare_next() -> void:
		var player := Game.chapter.player
		if player.carried is Mat:
			player.carried.let_go(Vector3(65.6, 0.2, 0.0), Vector3.ZERO)
			player.carried = null


func _floor_puzzle() -> void:
	var puzzle := FloorPuzzle.new()
	puzzle.name = "Floor"
	puzzle.id = "c2_p5"
	puzzle.clue = "C2_P5_CLUE"
	puzzle.next_place = Vector3(67.5, 0.05, 0.6)
	puzzle.boards = NoisyFloor.new()
	puzzle.boards.name = "Boards"
	puzzle.boards.length = 12.0
	puzzle.boards.position = Vector3(53.0, 0, 0)
	add_child(puzzle.boards)
	puzzle.shoes = GiantShoes.new()
	puzzle.shoes.name = "Shoes"
	add_child(puzzle.shoes)
	puzzle.boards.too_loud.connect(func(): puzzle.shoes.come(player.global_position.x - 22.0))
	puzzle.shoes.left.connect(puzzle.boards.quiet)
	for i in 2:
		var mat := Mat.new()
		mat.name = "Mat%d" % (i + 1)
		mat.position = Vector3(50.0 + i * 1.7, 0.1, 0.3)
		mat.add_to_group("mats")
		add_child(mat)
		puzzle.mats.append(mat)
	for x: float in [51.4, 56.5]:
		var place := HidingPlace.new()
		place.name = "Hide%d" % int(x)
		place.position = Vector3(x, 0, BACK + 0.6)
		add_child(place)
	add_child(puzzle)
	puzzle.start()
	add_zone(47.0, 66.0, 11.0, 3.4)
	_flicker(add_lamp(Vector3(54.0, 5.4, -0.6), 1.6, 6.5))


# --- The small scare: the photos -------------------------------------------------------------

func _photos() -> void:
	var faces: Array[Node3D] = []
	for i in 6:
		var place := Vector3(66.5 + i * 1.3, 2.5 + 0.35 * (i % 2), BACK + 0.05)
		GreyBox.mesh(self, Vector3(1.0, 1.25, 0.08), place, Color(0.2, 0.15, 0.1))
		GreyBox.mesh(self, Vector3(0.84, 1.08, 0.1), place, Color(0.36, 0.35, 0.3))
		var face := Node3D.new()
		face.position = place + Vector3(0, 0.05, 0.16)
		GreyBox.mesh(face, Vector3(0.4, 0.5, 0.2), Vector3.ZERO, Color(0.62, 0.6, 0.55), 0.03)
		for k in 4:  # Scratched out.
			var line := GreyBox.mesh(face, Vector3(0.42, 0.03, 0.02), Vector3(0, 0.15 - k * 0.09, 0.105), Color(0.05, 0.04, 0.04))
			line.rotation.z = 0.5 * sin(k * 2.1 + i)
		face.rotation.y = -0.75
		add_child(face)
		faces.append(face)
	var turn := func(seconds: float) -> void:
		for face in faces:
			var to := atan2(71.5 - face.position.x, 3.0)
			create_tween().tween_property(face, "rotation:y", clampf(to, -0.9, 0.9), seconds)
	if Game.is_marked("seen", "c2_scare"):
		turn.call(0.0)
	add_trigger("c2_scare", 71.5, func():
		Sounds.play(&"creak", -8.0)
		turn.call(0.5)).needs = "c2_p5"
	add_lamp(Vector3(70.0, 5.0, -0.6), 1.5, 5.5)


# --- Puzzle 6 ---------------------------------------------------------------------------------

class ClockPuzzle:
	extends Puzzle
	var clock: GiantClock
	var gate: Node3D

	func _show_solved() -> void:
		clock.show_goal()
		if Game.busy or not is_inside_tree() or Game.chapter.player.global_position.y < 1.0:
			gate.position.y = 14.0
			return
		Sounds.play(&"bell")
		create_tween().tween_property(gate, "position:y", 14.0, 1.0)


func _clock_puzzle() -> void:
	var ledge := CLOCK.y + 1.3
	GreyBox.solid(self, Vector3(6.4, 0.25, 1.2), Vector3(CLOCK.x - 1.7, ledge, BACK + 0.6), GreyBox.FURNITURE)
	var pipe := Climbable.new()
	pipe.name = "Pipe"
	pipe.height = ledge + 0.9
	pipe.depth = 0.45
	pipe.top_exit = Vector3(0.9, ledge, -0.2)
	pipe.position = Vector3(CLOCK.x - 5.4, 0, BACK + 0.8)
	add_child(pipe)
	for side: float in [-0.14, 0.14]:
		GreyBox.mesh(self, Vector3(0.12, 14.0, 0.12), Vector3(CLOCK.x - 5.4 + side, 7.0, BACK + 0.35), Color(0.42, 0.44, 0.46), 0.03)

	var paper := Label3D.new()
	paper.text = tr("C2_TIMETABLE").replace("|", "\n")
	paper.font_size = 96
	paper.pixel_size = 0.0042
	paper.outline_size = 0
	paper.modulate = Color(0.08, 0.08, 0.1)
	paper.position = Vector3(CLOCK.x - 0.2, 3.3, BACK + 0.12)
	GreyBox.mesh(self, Vector3(5.4, 1.9, 0.1), Vector3(CLOCK.x - 0.2, 3.3, BACK + 0.05), Color(0.75, 0.73, 0.64), 0.3)
	add_child(paper)
	add_lamp(Vector3(CLOCK.x - 0.2, 4.4, BACK + 1.6), 1.3, 3.6)

	var puzzle := ClockPuzzle.new()
	puzzle.name = "LateClock"
	puzzle.id = "c2_p6"
	puzzle.clue = "C2_P6_CLUE"
	puzzle.next_place = Vector3(GATE_X + 2.5, 0.05, 0.6)
	puzzle.clock = GiantClock.new()
	puzzle.clock.name = "Clock"
	puzzle.clock.position = CLOCK
	puzzle.clock.moved.connect(puzzle.progress)
	puzzle.clock.reached.connect(puzzle.solve)
	add_child(puzzle.clock)
	puzzle.gate = GreyBox.solid(self, Vector3(0.5, 15, 5), Vector3(GATE_X, 15, 0), Color(0.16, 0.17, 0.2))
	add_child(puzzle)
	puzzle.start()
	add_light("c2_clock", Vector3(CLOCK.x + 0.7, ledge + 0.9, BACK + 0.6))
	add_zone(73.5, GATE_X, 15.0, 3.6)
	add_lamp(CLOCK + Vector3(-1.0, 1.0, 3.2), 2.2, 7.5)


# --- Attack 4 and Scene 3 -----------------------------------------------------------------------

func _spider_path() -> void:
	for i in 5:  # A line of lamps. One is moving, but there is no wind.
		var lamp := Node3D.new()
		lamp.position = Vector3(89.0 + i * 3.4, 11.0, -0.4)
		GreyBox.mesh(lamp, Vector3(0.04, 5.6, 0.04), Vector3(0, -2.8, 0), Color(0.1, 0.1, 0.1))
		GreyBox.mesh(lamp, Vector3(0.7, 0.35, 0.7), Vector3(0, -5.7, 0), Color(0.9, 0.7, 0.4), 0.7)
		add_child(lamp)
		if i in [0, 3]:
			var light := OmniLight3D.new()
			light.light_color = Color(1.0, 0.72, 0.38)
			light.light_energy = 1.6
			light.omni_range = 7.0
			light.position.y = -6.2
			lamp.add_child(light)
		if i == 2:
			var tween := lamp.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
			tween.tween_property(lamp, "rotation:z", 0.16, 1.3)
			tween.tween_property(lamp, "rotation:z", -0.16, 1.3)
	var attack := HorrorAttack.new()
	attack.name = "Attack4"
	attack.id = "c2_a4"
	attack.chapter_number = 2
	attack.size = Vector3(1, 6, 8)
	attack.position.x = 94.0
	attack.needs = "c2_p6"
	attack.from = HorrorAttack.From.ABOVE
	attack.ending = HorrorAttack.Ending.RISES
	attack.thread = true
	attack.visual = Creatures.spider()
	add_child(attack)
	add_trigger("c2_scene_3_start", 105.0, _scene_3).needs = "c2_a4"


func _scene_3() -> void:
	var model := player.model
	await story.play("c2_scene_3", [
		{"close": 0.75},
		{"do": func():
			player.torch.is_on = false
			Sounds.play(&"tick")},
		{"wait": 1.2},
		{"do": func(): Sounds.play(&"scratch")},
		{"wait": 1.6},
		{"say": "C2_S3_AWAKE", "by": &"kael"},
		{"feel": &"fear"},
		{"do": func():
			player.shake()
			create_tween().tween_property(camera, "around", 34.0, 9.0)
			# He steps back until he hits the wall.
			create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_property(player, "global_position:z", BACK + 0.4, 1.4)},
		{"say": "C2_S3_WHO", "by": &"aran"},
		{"say": "C2_S3_SLEEP", "by": &"kael", "pause": 1.6},
		{"do": func(): model.act = &"kneel"},
		{"feel": &"pain"},
		{"tv": 0.9, "clarity": 0.18, "time": 2.6, "picture": Memories.tall_shape()},
		{"feel": &"fear"},
		{"wait": 1.0},
		{"do": func():
			player.shaking = 0.0
			model.act = &""},
		{"feel": &"angry"},
		{"say": "C2_S3_ENEMY", "by": &"aran", "pause": 1.6},
		{"feel": &"brave"},
		{"wait": 2.4},
		{"say": "C2_S3_FIND", "by": &"aran"},
		{"do": func(): create_tween().tween_property(camera, "around", 0.0, 1.2)},
	])
	if is_inside_tree():
		Game.silent_checkpoint()  # Being caught in the run must not repeat the scene.


# --- Puzzle 7 --------------------------------------------------------------------------------------

class RunPuzzle:
	extends Puzzle
	const LEAD := 9.0
	var dark: ChasingDark
	var doors: BellDoors

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.WAITING or not Game.is_marked("seen", "c2_scene_3") or Game.busy or Loader.busy \
				or Game.chapter == null or Game.chapter.story.playing or not Game.chapter.player.control:
			return
		start()
		Game.chapter.player.set_ability(&"torch", false)
		dark.start(Game.chapter.player.global_position.x - LEAD)

	func on_rang() -> void:
		if doors.locked:
			doors.locked = false
			progress()

	func on_chosen(right: bool) -> void:
		if right:
			solve()
		else:
			Sounds.play(&"thump", -6.0)

	func _show_solved() -> void:
		dark.stop()
		doors.active = false
		Game.chapter.player.set_ability(&"torch", false)


func _run_puzzle() -> void:
	var puzzle := RunPuzzle.new()
	puzzle.name = "Run"
	puzzle.id = "c2_p7"
	puzzle.clue = "C2_P7_CLUE"
	puzzle.next_place = Vector3(LIBRARY_X, LOW + 0.05, 0.6)
	puzzle.dark = ChasingDark.new()
	puzzle.dark.name = "Dark"
	puzzle.dark.stop_x = 159.5
	add_child(puzzle.dark)
	for x: float in [109.0, 118.0, 127.0, 136.0]:
		puzzle.dark.lamps.append(add_lamp(Vector3(x, 5.2, -0.6), 1.7, 6.5))
	puzzle.dark.lamps.append(add_lamp(Vector3(150.0, 3.4, -0.6), 1.7, 7.5))

	for x: float in [115.0, 121.0]:  # Fallen chairs.
		GreyBox.solid(self, Vector3(0.9, 0.75, 5), Vector3(x, 0.75, 0), GreyBox.FURNITURE)
		GreyBox.mesh(self, Vector3(0.12, 0.9, 1.8), Vector3(x + 0.5, 1.1, -1.4), GreyBox.FURNITURE)
		GreyBox.hole_edge(self, x - 0.45, 0.75, 5.0)  # Seen in the dark, so the run is fair.
	# A table with things piled on it. The only way is under it.
	GreyBox.solid(self, Vector3(1.8, 5.0, 5), Vector3(129.0, 6.12, 0), GreyBox.FURNITURE)
	GreyBox.hole_edge(self, 128.08, 1.12, 5.0)
	GreyBox.mesh(self, Vector3(1.9, 0.06, 0.06), Vector3(129.0, 1.15, 2.5), GreyBox.EDGE, 1.0)

	# The slope, and a book trolley to go faster.
	var angle := atan2(-LOW, 18.0)
	var slope := StaticBody3D.new()
	slope.collision_layer = Layers.WORLD
	slope.collision_mask = 0
	GreyBox.fill(slope, Vector3(Vector2(18.0, LOW).length() + 0.1, 1.0, 5.0), GreyBox.FLOOR)
	slope.position = Vector3(149.0, LOW * 0.5, 0) - Vector3(sin(angle), cos(angle), 0) * 0.5
	slope.rotation.z = -angle
	add_child(slope)
	GreyBox.solid(self, Vector3(18, 22, 0.5), Vector3(149, 15, BACK - 0.25), GREEN)
	GreyBox.barrier(self, Vector3(18, 26, 0.5), Vector3(149, 20, 2.75))
	var trolley := Trolley.new()
	trolley.name = "Trolley"
	trolley.position = Vector3(137.5, 0, 0)
	trolley.path = [Vector3(140, 0, 0), Vector3(158, LOW, 0), Vector3(161.5, LOW, 0)]
	add_child(trolley)

	# Four doors. The one with light under it is the library, and it is locked.
	puzzle.doors = BellDoors.new()
	puzzle.doors.name = "LastDoors"
	puzzle.doors.locked = true
	for i in 4:
		puzzle.doors.places.append(Vector3(163.0 + i * 3.4, LOW, BACK + 0.06))
	add_child(puzzle.doors)
	puzzle.doors.right = 3
	puzzle.doors.rang.connect(puzzle.on_rang)
	puzzle.doors.chosen.connect(puzzle.on_chosen)
	GreyBox.mesh(self, Vector3(1.9, 0.05, 0.1), Vector3(173.2, LOW + 0.03, BACK + 0.2), Style.WARM, 2.0)
	add_lamp(Vector3(173.2, LOW + 0.4, BACK + 0.7), 1.6, 5.0)

	var rope := SwingRope.new()
	rope.name = "BellRope"
	rope.length = 5.0
	rope.position = Vector3(171.5, LOW + 7.6, 0.3)
	rope.weight_changed.connect(func(holding: bool):
		if holding and puzzle.state == Puzzle.State.ACTIVE:
			puzzle.doors.ring())
	add_child(rope)
	add_child(puzzle)
	add_zone(108.0, 174.5, 11.0, 2.8)


# --- Scene 4 ------------------------------------------------------------------------------------------

func _scene_4() -> void:
	var model := player.model
	var warm := add_lamp(player.global_position + Vector3(0.8, 2.0, 1.0), 0.0, 5.0, Color(1.0, 0.85, 0.55))
	await story.play("c2_scene_4", [
		{"close": 1.0},
		{"do": func():
			model.act = &"lie"
			player.shake()},
		{"feel": &"fear"},
		{"wait": 2.6},
		{"feel": &"calm"},
		{"do": func():
			player.shaking = 0.0
			warm.create_tween().tween_property(warm, "light_energy", 2.6, 1.2)},
		{"tv": 0.55, "clarity": 0.35, "time": 3.2, "picture": Memories.sunny_day()},
		{"feel": &"happy"},
		{"memory": 2.0},
		{"do": func(): model.act = &""},
		{"wait": 1.0},
		{"do": func():
			warm.create_tween().tween_property(warm, "light_energy", 0.0, 1.6)
			model.act = &"reach"},  # He reaches out to the empty dark.
		{"wait": 1.0},  # The smile stays for one second.
		{"feel": &"sad"},
		{"say": "C2_S4_SUN", "by": &"aran"},
		{"do": func():
			model.act = &""
			player.set_ability(&"torch", true)
			player.torch.is_on = true},
		{"wait": 1.2},
	])
	if is_inside_tree():
		await Hud.fade_to_dark(1.2)
		Game.finish_chapter()
