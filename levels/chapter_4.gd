extends Chapter
## Chapter 4: The exam hall, in grey.
## Order: P13, A8, P14, A9, P15, S7, P16, A10. The small scare is in Puzzle 14's room.

const BACK := -2.5
const HALL := Color(0.24, 0.27, 0.32)
const WOOD := Color(0.38, 0.3, 0.22)
const STAGE_X := 60.0
const ROWS_X := 94.0
const DESK_STEP := 1.7
const HOLE_X := ROWS_X + 7 * DESK_STEP  # Row 4, desk 2.
const ROOM_X := 126.0
const FLOOD_X := 150.0
const PATH_X := 186.0
const TOP := 8.0

var eye := Watcher.new()


func _start_place() -> Vector3:
	return Vector3(0.0, 0.05, 1.5)


func _build() -> void:
	add_corridor(-3.0, 114.0, 0.0, 5.0, HALL)
	add_corridor(122.0, 143.0, 0.0, 5.0, HALL)
	add_corridor(146.0, 178.0, 0.0, 5.0, HALL)
	add_corridor(182.0, 220.0, TOP, 3.2, Color(0.2, 0.22, 0.28))
	for x: float in [-3.5, 114.5, 121.5, 143.5, 145.5, 178.5]:
		GreyBox.solid(self, Vector3(1, 15, 5), Vector3(x, 15, 0), HALL)
	for x: float in [181.5, 220.5]:
		GreyBox.barrier(self, Vector3(1, 10, 5), Vector3(x, TOP + 9, 0))
	_eye_puzzle()
	_still_student()
	_exam_puzzle()
	_ring_and_zombies()
	_chairs_puzzle()
	_ink_puzzle()
	_windows()


# --- Puzzle 13 ---------------------------------------------------------------------------

class EyePuzzle:
	extends Puzzle

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.SOLVED and Game.chapter and Game.chapter.player.global_position.x > 46.0:
			solve()


## A desk. With a front, it hides him. The way past is nearer to us.
func _exam_desk(x: float, front: bool, near := 0.7) -> void:
	var depth := near - BACK
	if front:
		GreyBox.solid(self, Vector3(0.25, 2.5, depth), Vector3(x, 2.5, BACK + depth * 0.5), WOOD)
	else:
		for z: float in [BACK + 0.2, near - 0.1]:
			GreyBox.mesh(self, Vector3(0.14, 2.4, 0.14), Vector3(x, 1.2, z), WOOD)
	GreyBox.mesh(self, Vector3(1.8, 0.12, depth), Vector3(x + 0.8, 2.5, BACK + depth * 0.5), WOOD)


func _eye_puzzle() -> void:
	for x: float in [5.0, 10.5, 16.0, 35.0, 39.5, 44.0]:
		_exam_desk(x, true)
	for x: float in [20.0, 24.5, 29.0]:
		_exam_desk(x, false)
	var bag := PushBlock.new()
	bag.name = "SchoolBag"
	bag.weight = 0.7
	GreyBox.fill(bag, Vector3(1.1, 2.3, 1.5), Color(0.2, 0.28, 0.42))
	bag.position = Vector3(17.6, 1.17, 1.6)
	SmallThings.dress(bag, "Bag", Vector3(1.1, 2.3, 1.5), Color(0.2, 0.28, 0.42))
	add_child(bag)

	# The stage, and the Watcher on it.
	GreyBox.solid(self, Vector3(9.0, 0.5, 5), Vector3(STAGE_X + 4.5, 3.2, 0), WOOD)
	add_light("c4_stage", Vector3(STAGE_X + 4.0, 0.9, BACK + 0.7))
	eye.name = "Watcher"
	eye.position = Vector3(STAGE_X + 2.0, 8.6, -0.4)
	eye.early_from = 33.0
	eye.edges[0] = 3.0  # The door is dark. A new player may stand there and look.
	eye.active = not Game.is_finished("c4_p14")
	add_child(eye)

	var puzzle := EyePuzzle.new()
	puzzle.name = "Eye"
	puzzle.id = "c4_p13"
	puzzle.clue = "C4_P13_CLUE"
	puzzle.next_place = Vector3(46.4, 0.05, -0.4)  # Behind a desk, so it is a safe place.
	eye.turned.connect(func():
		if player.global_position.x > 17.0:
			puzzle.progress())
	add_child(puzzle)
	puzzle.start()
	add_zone(-3.0, 58.0, 13.0, 3.4)


# --- Attack 8 ------------------------------------------------------------------------------

func _still_student() -> void:
	_exam_desk(47.3, true)
	_exam_desk(52.2, true, 1.2)
	var student := Creatures.doll()
	student.position = Vector3(51.4, 1.9, -0.6)
	student.rotation.y = PI * 0.5
	student.rotation.z = -0.4
	student.visible = not Game.is_marked("attacks", "c4_a8")
	add_child(student)
	var attack := HorrorAttack.new()
	attack.name = "Attack8"
	attack.id = "c4_a8"
	attack.chapter_number = 4
	attack.size = Vector3(1, 6, 8)
	attack.position.x = 49.2
	attack.needs = "c4_p13"
	attack.warning_seconds = 2.2
	attack.ending = HorrorAttack.Ending.DISAPPEARS
	attack.visual = Creatures.doll()
	attack.visual.scale = Vector3.ONE * 1.35
	attack.screamed.connect(func(): student.visible = false)
	add_child(attack)


# --- Puzzle 14 --------------------------------------------------------------------------------

class ExamPuzzle:
	extends Puzzle
	const SPOT_X := 91.0
	var papers: Array[Carryable] = []
	var on_floor := 0
	var map: Label3D
	var ring: Usable
	var hole: Node3D

	func _ready() -> void:
		set_meta("takes", self)

	## The three back sides fit together on the floor.
	func take(paper: Carryable, _where: Node3D) -> bool:
		if not paper in papers:
			return false
		paper.pick_up()
		paper.global_position = Vector3(SPOT_X - 0.7 + papers.find(paper) * 0.7, 0.05, 0.4)
		paper.reset_physics_interpolation()
		paper.set_meta("placed", true)
		_count()
		progress()
		return true

	func _count() -> void:
		on_floor = 0
		for paper in papers:
			on_floor += int(paper.has_meta("placed"))
		map.visible = on_floor == papers.size()

	func pull_ring(right: bool) -> void:
		if right and on_floor == papers.size():
			solve()
		else:
			Sounds.play(&"thump", -8.0)

	func _show_solved() -> void:
		hole.visible = true
		for paper in papers:
			paper.pick_up()
			paper.visible = false
		on_floor = papers.size()
		map.visible = true


func _exam_puzzle() -> void:
	var puzzle := ExamPuzzle.new()
	puzzle.name = "Exam"
	puzzle.id = "c4_p14"
	puzzle.clue = "C4_P14_CLUE"
	puzzle.next_place = Vector3(HOLE_X - 2.6, 0.05, 0.6)

	for i in 3:
		var x := 75.0 + i * 4.5
		SchoolThings.hide_look(GreyBox.solid(self, Vector3(1.6, 0.9, 1.2), Vector3(x, 0.9, -1.5), WOOD))
		SmallThings.table(self, Vector3(x, 0.9, -1.5), 1.6, 1.2)
		var question := Label3D.new()
		question.text = "C4_QUESTION"
		question.font_size = 90
		question.pixel_size = 0.004
		question.modulate = Color(0.9, 0.9, 0.84)
		question.position = Vector3(x, 2.0, -1.6)
		add_child(question)
		var paper := Carryable.new()
		paper.name = "Paper%d" % (i + 1)
		paper.reach = 0.3
		paper.position = Vector3(x, 1.0, -1.3)
		for axis: String in ["x", "y", "z"]:
			paper.set("axis_lock_angular_" + axis, true)
		GreyBox.fill(paper, Vector3(0.68, 0.05, 0.8), Color(0.8, 0.79, 0.7))
		# One part of a map on the back.
		GreyBox.mesh(paper, Vector3(0.5, 0.055, 0.06), Vector3(0.05, 0.005, -0.1 + 0.12 * i), Color(0.5, 0.15, 0.1), 0.1)
		add_child(paper)
		puzzle.papers.append(paper)
	add_lamp(Vector3(79.5, 4.2, -0.8), 1.7, 6.5, Color(0.75, 0.85, 1.0))

	# A big pen and ink. Writing "Arjun" opens the floor.
	SmallThings.ink(self, Vector3(77.3, 0, -1.6))
	var written := Label3D.new()
	written.text = "C4_ARJUN"
	written.font_size = 130
	written.pixel_size = 0.005
	written.modulate = Color(0.9, 0.9, 0.95)
	written.position = Vector3(77.3, 2.6, -1.6)
	written.visible = false
	add_child(written)
	var pen := Usable.new()
	pen.name = "Pen"
	pen.size = Vector3(0.8, 1.8, 1.4)
	pen.position = Vector3(77.3, 0, -1.4)
	pen.used.connect(func():
		if written.visible or puzzle.state == Puzzle.State.SOLVED:
			return
		written.visible = true
		Sounds.play(&"scratch", -8.0)
		player.control = false
		player.model.act = &"write"
		await get_tree().create_timer(1.2, false).timeout
		if not is_inside_tree():
			return
		player.model.act = &""
		if Game.busy:
			return
		Sounds.play(&"thump")
		await blink_to(Vector3(71.5, 0.05, 1.0))
		if is_inside_tree():
			written.visible = false)
	add_child(pen)

	# The place on the floor where the map is put together.
	GreyBox.mesh(self, Vector3(2.3, 0.02, 1.0), Vector3(ExamPuzzle.SPOT_X, 0.012, 0.4), Color(0.2, 0.24, 0.32), 0.15)
	var spot := Area3D.new()
	spot.collision_layer = Layers.TRIGGER
	spot.collision_mask = 0
	spot.set_meta("takes", puzzle)
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.3, 1.0, 1.6)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	spot.add_child(collider)
	spot.position = Vector3(ExamPuzzle.SPOT_X, 0.5, 0.4)
	add_child(spot)
	puzzle.map = Label3D.new()
	puzzle.map.text = "C4_MAP"
	puzzle.map.font_size = 110
	puzzle.map.pixel_size = 0.005
	puzzle.map.modulate = Color(1.0, 0.55, 0.45)
	puzzle.map.position = Vector3(ExamPuzzle.SPOT_X, 1.9, -0.4)
	puzzle.map.visible = false
	add_child(puzzle.map)
	add_lamp(Vector3(ExamPuzzle.SPOT_X, 3.6, 0.0), 1.2, 5.0, Color(0.75, 0.85, 1.0))

	# Five rows with two desks each. Only one has a ring that opens.
	var chairs: Array[Node3D] = []
	for i in 10:
		var x := ROWS_X + i * DESK_STEP
		GreyBox.solid(self, Vector3(1.1, 0.9, 0.9), Vector3(x, 0.9, BACK + 0.55), WOOD)
		GreyBox.mesh(self, Vector3(0.34, 0.03, 0.34), Vector3(x, 0.02, -0.7), Color(0.6, 0.55, 0.4), 0.15)
		var number := Label3D.new()
		number.text = str(i % 2 + 1)
		number.font_size = 100
		number.pixel_size = 0.005
		number.position = Vector3(x, 1.25, BACK + 0.9)
		add_child(number)
		if i % 2 == 0:
			var row := Label3D.new()
			row.text = "%s %d" % [tr("C4_ROW"), i / 2 + 1]
			row.font_size = 120
			row.pixel_size = 0.005
			row.modulate = Color(0.8, 0.85, 0.95)
			row.position = Vector3(x + DESK_STEP * 0.5, 2.3, BACK + 0.2)
			add_child(row)
		var ring := Usable.new()
		ring.name = "Ring%d" % i
		ring.size = Vector3(0.5, 1.0, 1.0)
		ring.position = Vector3(x, 0, -0.7)
		ring.used.connect(puzzle.pull_ring.bind(i == 7))
		ring.enabled = not Game.is_finished("c4_p14")
		add_child(ring)
		if i == 7:
			puzzle.ring = ring
		var chair := Node3D.new()
		chair.position = Vector3(x, 0, -0.1)
		GreyBox.mesh(chair, Vector3(0.6, 0.06, 0.5), Vector3(0, 0.5, 0), WOOD)
		GreyBox.mesh(chair, Vector3(0.6, 0.7, 0.06), Vector3(0, 0.85, 0.25), WOOD)
		add_child(chair)
		chairs.append(chair)
	add_lamp(Vector3(ROWS_X + 4.0, 4.4, -0.6), 1.5, 7.0, Color(0.75, 0.85, 1.0))
	puzzle.hole = GreyBox.mesh(self, Vector3(1.6, 0.03, 1.8), Vector3(HOLE_X, 0.02, 0.3), Color.BLACK)
	(puzzle.hole.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puzzle.hole.visible = false
	add_child(puzzle)
	puzzle.start()

	# The small scare: all the chairs move back together, as if a class stood up.
	var move := func(seconds: float) -> void:
		for chair in chairs:
			chair.create_tween().tween_property(chair, "position:z", 0.75, seconds)
	if Game.is_marked("seen", "c4_scare"):
		move.call(0.0)
	add_trigger("c4_scare", ROWS_X - 1.0, func():
		Sounds.play(&"board", 0.0)
		Sounds.play(&"creak", 0.0)
		move.call(0.3)).needs = "c4_a8"
	add_zone(71.0, 114.0, 10.5, 2.9)


# --- Attack 9 -------------------------------------------------------------------------------------

func _ring_and_zombies() -> void:
	var attack := HorrorAttack.new()
	attack.name = "Attack9"
	attack.id = "c4_a9"
	attack.chapter_number = 4
	attack.size = Vector3(3.6, 6, 8)
	attack.position.x = HOLE_X - 1.6
	attack.needs = "c4_p14"
	attack.from = HorrorAttack.From.BELOW
	attack.fixed_side = 1.0
	attack.warning_seconds = 3.0  # Very dark below. Nothing happens.
	attack.ending = HorrorAttack.Ending.BREAKS
	attack.visual = Creatures.three_zombies()
	add_child(attack)
	var down := add_trigger("c4_down", HOLE_X, func(): blink_to(Vector3(ROOM_X - 2.6, 0.05, 1.2)), Vector3(1.2, 4, 8))
	down.needs = "c4_a9"


# --- Puzzle 15 ----------------------------------------------------------------------------------------

class ChairPuzzle:
	extends Puzzle
	const CALLS := [[1, 2, 3], [2, 3, 4], [3, 4, 5]]
	const LINES := ["C4_CALL_1", "C4_CALL_2", "C4_CALL_3"]
	const SECONDS := [40.0, 25.0, 32.0]
	var chairs: Array[HeavyChair] = []
	var lamps: Array[MeshInstance3D] = []
	var light: OmniLight3D
	var turn := -1
	var left := 0.0
	var _good := 0.0

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.ACTIVE or Game.busy or Loader.busy or Game.chapter == null:
			return
		if turn < 0:
			if Game.chapter.player.global_position.x > 121.0 and Game.chapter.player.global_position.x < 144.0 \
					and Game.chapter.player.control:
				_next()
			return
		left -= delta
		light.light_color = Color(0.8, 0.88, 1.0).lerp(Color(1.0, 0.1, 0.05), clampf(1.0 - left / 8.0, 0.0, 1.0))
		var full := CALLS[turn].all(func(number: int): return chairs[number - 1].is_heavy()) as bool
		_good = _good + delta if full else 0.0
		if _good > 1.0:
			_good = 0.0
			progress()
			if turn == CALLS.size() - 1:
				_finish()
			else:
				_next()
		elif left <= 0.0:
			_hand()

	func _next() -> void:
		turn += 1
		left = SECONDS[turn]
		for i in lamps.size():
			var called: bool = (i + 1) in CALLS[turn]
			lamps[i].material_override = GreyBox.material(Style.WARM if called else Color(0.1, 0.1, 0.12), 1.8 if called else 0.0)
		Game.chapter.story.whisper(LINES[turn], &"kael")

	func _finish() -> void:
		state = State.WAITING  # Nothing more is asked.
		Game.chapter.story.whisper("C4_PRESENT", &"kael")
		await get_tree().create_timer(2.6, false).timeout
		if is_inside_tree():
			for chair in chairs:
				chair.stand_up()
			solve()

	## The lights are red, and the Watcher's hand comes in.
	func _hand() -> void:
		turn = CALLS.size() - 1
		state = State.WAITING
		var hand := Node3D.new()
		Game.chapter.add_child(hand)
		var skin := Color(0.3, 0.32, 0.36)
		GreyBox.mesh(hand, Vector3(2.6, 1.0, 2.2), Vector3.ZERO, skin, 0.05)
		for i in 4:
			GreyBox.mesh(hand, Vector3(0.45, 1.7, 0.45), Vector3(-0.95 + i * 0.63, -1.1, 0.4), skin, 0.05)
		var over := Game.chapter.player.global_position
		hand.position = over + Vector3(0, 12, 0)
		hand.create_tween().tween_property(hand, "position:y", over.y + 2.2, 0.5).set_ease(Tween.EASE_IN)
		await get_tree().create_timer(0.55, false).timeout
		if is_inside_tree():
			Game.caught()

	func _show_solved() -> void:
		light.light_color = Color(0.8, 0.88, 1.0)


func _chairs_puzzle() -> void:
	var puzzle := ChairPuzzle.new()
	puzzle.name = "Present"
	puzzle.id = "c4_p15"
	puzzle.clue = "C4_P15_CLUE"
	puzzle.next_place = Vector3(FLOOD_X - 2.0, 0.05, 1.2)
	for i in 5:
		var chair := HeavyChair.new()
		chair.name = "Chair%d" % (i + 1)
		chair.number = i + 1
		chair.position = Vector3(ROOM_X + 2.5 + i * 2.5, 0, -1.4)
		add_child(chair)
		puzzle.chairs.append(chair)
		puzzle.lamps.append(Face.ball(self, Vector3(0.34, 0.34, 0.16), Vector3(chair.position.x, 3.1, BACK + 0.06), Color(0.1, 0.1, 0.12)))
	for i in 2:
		var bag := Carryable.new()
		bag.name = "Bag%d" % (i + 1)
		bag.heavy = true
		bag.reach = 0.34
		for axis: String in ["x", "y", "z"]:
			bag.set("axis_lock_angular_" + axis, true)
		var color: Color = [Color(0.2, 0.28, 0.42), Color(0.42, 0.2, 0.18)][i]
		GreyBox.fill(bag, Vector3(0.66, 0.6, 0.45), color)
		SmallThings.dress(bag, "Bag", Vector3(0.66, 0.6, 0.45), color)
		bag.position = Vector3(ROOM_X - 1.4 + i * 1.3, 0.35, -0.6)
		add_child(bag)
	puzzle.light = add_lamp(Vector3(ROOM_X + 7.5, 5.2, 0.4), 2.2, 10.0, Color(0.8, 0.88, 1.0))
	add_child(puzzle)
	puzzle.start()
	add_zone(122.0, 143.0, 12.0, 3.0)


# --- Scene 7 -----------------------------------------------------------------------------------------------

func _scene_7() -> void:
	var model := player.model
	await story.play("c4_scene_7", [
		{"close": 0.9},
		{"do": func(): model.act = &"look"},
		{"feel": &"sad"},
		{"say": "C4_S7_FAILED", "by": &"kael", "pause": 1.4},
		{"do": func(): model.act = &""},
		{"feel": &"angry", "tears": true},
		{"say": "C4_S7_CALL", "by": &"aran", "pause": 0.3},
		{"do": func(): player.facing = -player.facing},
		{"say": "C4_S7_CARES", "by": &"kael"},
		{"do": func(): player.facing = -player.facing},
		{"say": "C4_S7_HIDING", "by": &"aran", "pause": 0.5},
		{"do": func(): player.shake()},
		{"feel": &"surprise"},
		{"wait": 2.6},
		{"say": "C4_S7_SHOULD", "by": &"kael", "pause": 1.0},
		{"feel": &"fear"},
		{"do": func(): Sounds.play(&"thump", 4.0)},
		{"do": func():
			var tween := create_tween()
			for i in 10:
				tween.tween_property(camera, "h_offset", 0.12 if i % 2 else -0.12, 0.06)
			tween.tween_property(camera, "h_offset", 0.0, 0.06)},
		{"wait": 1.0},
	])
	if is_inside_tree():
		player.shaking = 0.0
		Game.silent_checkpoint()


# --- Puzzle 16 -------------------------------------------------------------------------------------------------

class InkPuzzle:
	extends Puzzle
	const STOPS := [2.0, 4.5, 7.0]
	const FULL := 8.4
	const CLOUD_SECONDS := 5.0
	const EYE_SECONDS := 9.0
	var boat: InkBoat
	var rulers: Array[Usable] = []
	var dusters: Array[Usable] = []
	var beam: SpotLight3D
	var sign_light: MeshInstance3D
	var bottles := 0
	var stop := 0
	var _eye := -1.0
	var _cloud := 0.0
	var _drown := 0.0

	func _ready() -> void:
		beam.visible = false

	func break_cork(ruler: Usable) -> void:
		ruler.set_enabled(false)
		bottles += 1
		progress()
		Sounds.play(&"thump")

	func hit_duster(number: int) -> void:
		if _eye < 0.0 or number != stop:
			return
		dusters[number].set_enabled(false)
		_cloud = CLOUD_SECONDS
		_eye = -1.0
		progress()
		Sounds.play(&"thump", -4.0)
		var cloud := CPUParticles3D.new()
		cloud.amount = 40
		cloud.one_shot = true
		cloud.explosiveness = 0.85
		cloud.lifetime = CLOUD_SECONDS
		cloud.gravity = Vector3.ZERO
		cloud.spread = 180.0
		cloud.initial_velocity_min = 0.2
		cloud.initial_velocity_max = 0.9
		cloud.damping_min = 0.1
		cloud.damping_max = 0.3
		var puff := QuadMesh.new()
		puff.size = Vector2(1.8, 1.8)
		var chalk := StandardMaterial3D.new()
		chalk.albedo_color = Color(0.8, 0.82, 0.85, 0.16)
		chalk.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		chalk.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		var soft := GradientTexture2D.new()
		soft.fill = GradientTexture2D.FILL_RADIAL
		soft.fill_from = Vector2(0.5, 0.5)
		soft.fill_to = Vector2(1.0, 0.5)
		soft.gradient = Gradient.new()
		soft.gradient.set_color(0, Color.WHITE)
		soft.gradient.set_color(1, Color(1, 1, 1, 0))
		chalk.albedo_texture = soft
		puff.material = chalk
		cloud.mesh = puff
		add_child(cloud)
		cloud.global_position = boat.global_position + Vector3(0, 1.2, 0.6)
		cloud.emitting = true

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED or Game.busy or Loader.busy or Game.chapter == null:
			return
		var player := Game.chapter.player
		if player.global_position.x < 145.0 or Game.chapter.story.playing:
			return
		if bottles == rulers.size():
			_rise(delta)
		# Ink is over his feet, and he is not in the boat.
		if boat.level > 0.9 and boat.user == null and player.global_position.y < boat.surface_y() - 0.5:
			_drown += delta
			if _drown > 1.0:
				Game.caught()
		else:
			_drown = 0.0
		beam.visible = _eye >= 0.0 or _cloud > 0.0
		sign_light.visible = _eye >= 0.0 and fmod(_eye, 0.5) < 0.3
		if beam.visible:
			beam.look_at(boat.global_position + Vector3(0, 0.8, 0))
			beam.light_energy = 3.0 + 9.0 * clampf(_eye / EYE_SECONDS, 0.0, 1.0)

	func _rise(delta: float) -> void:
		if _cloud > 0.0:
			_cloud -= delta
			if _cloud <= 0.0:
				stop += 1
			return
		if _eye >= 0.0:
			_eye += delta
			if _eye > EYE_SECONDS:
				Sounds.play(&"thump", 4.0)
				Game.caught()
			return
		# The ink waits a little until he is in the boat.
		var goal: float = STOPS[stop] if stop < STOPS.size() else FULL
		if boat.user == null:
			goal = minf(goal, 1.4)
		boat.level = move_toward(boat.level, goal, 0.55 * delta)
		if boat.user and stop < STOPS.size() and boat.level >= STOPS[stop] - 0.001:
			_eye = 0.0
			Sounds.play(&"click", 2.0)
		if boat.user and boat.level >= FULL - 0.01 and boat.global_position.x > boat.to_x - 1.2 \
				and player_jumps():
			solve()

	func player_jumps() -> bool:
		return boat.user.control and Input.is_action_just_pressed("jump")

	func use_near() -> void:
		if boat.user == null or _eye < 0.0:
			return
		if absf(boat.global_position.x - dusters[stop].global_position.x) < 1.6:
			hit_duster(stop)

	func _process(_delta: float) -> void:
		if state != State.SOLVED and boat.user and boat.user.control and Input.is_action_just_pressed("grab"):
			use_near()

	func _prepare_next() -> void:
		boat.leave(next_place)

	func _show_solved() -> void:
		for ruler in rulers:
			ruler.set_enabled(false)


func _ink_puzzle() -> void:
	var puzzle := InkPuzzle.new()
	puzzle.name = "Ink"
	puzzle.id = "c4_p16"
	puzzle.clue = "C4_P16_CLUE"
	puzzle.next_place = Vector3(PATH_X, TOP + 0.05, 0.4)
	var glass := Color(0.1, 0.13, 0.22)

	# An empty bottle lies on its side. A Little Light is inside.
	for y: float in [0.05, 1.5]:
		GreyBox.mesh(self, Vector3(1.7, 0.08, 1.4), Vector3(147.6, y, BACK + 0.75), glass, 0.1)
	add_light("c4_bottle", Vector3(147.6, 0.8, BACK + 0.8))

	for i in 3:
		var x := FLOOD_X + 3.0 + i * 4.0
		GreyBox.solid(self, Vector3(1.4, 2.4, 1.2), Vector3(x, 2.4, BACK + 0.65), glass)
		var cork := GreyBox.mesh(self, Vector3(0.5, 0.4, 0.5), Vector3(x, 2.6, BACK + 0.65), Color(0.55, 0.4, 0.25), 0.08)
		var metal := Node3D.new()  # A metal ruler that leans, ready to fall.
		metal.position = Vector3(x - 1.3, 0, BACK + 0.75)
		GreyBox.mesh(metal, Vector3(0.1, 3.4, 0.5), Vector3(0, 1.7, 0), Color(0.6, 0.63, 0.68), 0.08)
		add_child(metal)
		var ruler := Usable.new()
		ruler.name = "Ruler%d" % (i + 1)
		ruler.size = Vector3(0.9, 1.8, 2.0)
		ruler.position = Vector3(x - 1.3, 0, BACK + 1.2)
		ruler.used.connect(func():
			puzzle.break_cork(ruler)
			var tween := metal.create_tween()
			tween.tween_property(metal, "rotation:z", -0.75, 0.35).set_ease(Tween.EASE_IN)
			tween.tween_callback(cork.hide)
			var ink := GreyBox.mesh(self, Vector3(0.35, 2.4, 0.2), Vector3(x + 0.7, 1.2, BACK + 1.35), Color(0.01, 0.01, 0.03))
			tween.tween_property(ink, "position:x", x + 0.8, 0.1))
		add_child(ruler)
		puzzle.rulers.append(ruler)

	puzzle.boat = InkBoat.new()
	puzzle.boat.name = "Boat"
	puzzle.boat.position = Vector3(166.0, 0, 0.4)
	puzzle.boat.from_x = 152.0
	puzzle.boat.to_x = 175.5
	add_child(puzzle.boat)

	# Chalk dusters hang at three heights. The eye comes at each of them.
	for i in 3:
		var place := Vector3([160.0, 171.0, 157.0][i], InkPuzzle.STOPS[i], BACK + 0.6)
		GreyBox.mesh(self, Vector3(1.1, 0.4, 0.5), place + Vector3(0, 1.2, 0), Color(0.45, 0.33, 0.24), 0.12)
		GreyBox.mesh(self, Vector3(1.1, 0.14, 0.52), place + Vector3(0, 0.95, 0), Color(0.85, 0.85, 0.85), 0.3)
		GreyBox.mesh(self, Vector3(0.03, 8.0, 0.03), place + Vector3(0, 5.4, 0), Color(0.4, 0.4, 0.4))
		var duster := Usable.new()
		duster.name = "Duster%d" % (i + 1)
		duster.enabled = false  # Only from the boat.
		duster.position = place
		add_child(duster)
		puzzle.dusters.append(duster)

	# The angry Watcher, and the window high above.
	var angry := Creatures.watcher()
	angry.position = Vector3(164.0, 10.4, BACK + 0.15)
	angry.rotation.y = -PI * 0.5 + PI
	angry.scale = Vector3.ONE * 0.8
	add_child(angry)
	puzzle.sign_light = GreyBox.mesh(self, Vector3(2.4, 0.3, 0.1), Vector3(164.0, 8.6, BACK + 0.05), Color(1, 0.25, 0.1), 2.5)
	puzzle.sign_light.visible = false
	puzzle.beam = SpotLight3D.new()
	puzzle.beam.position = Vector3(164.0, 11.0, 1.8)
	puzzle.beam.spot_range = 22.0
	puzzle.beam.spot_angle = 11.0
	puzzle.beam.light_color = Color(0.9, 0.95, 1.0)
	add_child(puzzle.beam)
	GreyBox.mesh(self, Vector3(2.6, 3.0, 0.06), Vector3(175.0, TOP + 2.4, BACK + 0.04), Color(0.35, 0.45, 0.7), 0.7)
	add_lamp(Vector3(174.6, TOP + 2.0, -0.8), 1.4, 7.0, Color(0.55, 0.68, 1.0))
	add_lamp(Vector3(157.0, 4.6, -0.4), 1.7, 8.0, Color(0.75, 0.85, 1.0))
	var boat_lamp := OmniLight3D.new()  # A small warm light, so the box is found.
	boat_lamp.light_color = Color(1.0, 0.75, 0.45)
	boat_lamp.light_energy = 1.2
	boat_lamp.omni_range = 4.0
	boat_lamp.position = Vector3(0, 1.9, 0.5)
	puzzle.boat.add_child(boat_lamp)
	add_child(puzzle)
	puzzle.start()
	add_zone(146.0, 178.0, 13.5, 3.4)
	add_trigger("c4_scene_7_start", FLOOD_X - 2.0, _scene_7, Vector3(4, 9, 8)).needs = "c4_p15"


## Only for taking pictures: the flood at its second stop.
func show_flood() -> void:
	var puzzle: InkPuzzle = get_node("Ink")
	puzzle.bottles = 3
	puzzle.stop = 1
	puzzle.boat.level = 4.4
	player.hold_still()
	puzzle.boat.user = player
	player.model.act = &"stand"


# --- Attack 10 -----------------------------------------------------------------------------------------------------

var _reflections: Array[Node3D] = []

func _windows() -> void:
	for i in 4:
		var x := PATH_X + 5.0 + i * 4.2
		GreyBox.mesh(self, Vector3(2.4, 3.2, 0.06), Vector3(x, TOP + 1.8, -1.57), Color(0.04, 0.05, 0.08), 0.4)
		GreyBox.mesh(self, Vector3(2.7, 0.14, 0.12), Vector3(x, TOP + 3.5, -1.55), Color(0.4, 0.42, 0.5))
		if i < 3:  # His own reflection.
			var shape := Node3D.new()
			shape.position = Vector3(x, TOP, -1.5)
			GreyBox.mesh(shape, Vector3(0.3, 0.75, 0.02), Vector3(0, 0.37, 0), Color(0.07, 0.08, 0.12), 0.5)
			GreyBox.mesh(shape, Vector3(0.32, 0.5, 0.02), Vector3(0, 1.0, 0), Color(0.3, 0.32, 0.38), 0.5)
			GreyBox.mesh(shape, Vector3(0.34, 0.12, 0.025), Vector3(0, 1.25, 0), Color(0.35, 0.06, 0.07), 0.6)
			GreyBox.mesh(shape, Vector3(0.23, 0.26, 0.02), Vector3(0, 1.45, 0), Color(0.28, 0.22, 0.2), 0.5)
			shape.set_meta("x", x)
			add_child(shape)
			_reflections.append(shape)
	var last := PATH_X + 5.0 + 3 * 4.2
	var girl := Creatures.ghost_girl()
	girl.position = Vector3(last, TOP + 1.3, -1.75)
	girl.rotation.y = -PI * 0.5
	girl.scale = Vector3(0.3, 1, 1)
	girl.visible = false
	add_child(girl)

	var breath := CPUParticles3D.new()  # The air becomes very cold.
	breath.amount = 14
	breath.lifetime = 1.1
	breath.gravity = Vector3(0, 0.25, 0)
	breath.initial_velocity_min = 0.3
	breath.initial_velocity_max = 0.6
	breath.direction = Vector3.RIGHT
	var puff := QuadMesh.new()
	puff.size = Vector2(0.16, 0.16)
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.9, 0.95, 1.0, 0.16)
	white.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	puff.material = white
	breath.mesh = puff
	breath.emitting = false
	breath.position = Vector3(0.2, 1.42, 0.1)
	player.add_child(breath)

	var attack := HorrorAttack.new()
	attack.name = "Attack10"
	attack.id = "c4_a10"
	attack.chapter_number = 4
	attack.size = Vector3(1, 6, 8)
	attack.position = Vector3(last - 2.4, TOP, 0)
	attack.needs = "c4_p16"
	attack.from = HorrorAttack.From.AWAY
	attack.ending = HorrorAttack.Ending.RUNS_AWAY
	attack.visual = Creatures.ghost_girl()
	attack.warned.connect(func():
		breath.emitting = true
		girl.visible = true)
	attack.screamed.connect(func(): girl.visible = false)
	attack.escaped.connect(func(): breath.emitting = false)
	add_child(attack)
	var end := add_trigger("c4_end", PATH_X + 26.0, func():
		player.control = false
		await Hud.fade_to_dark(1.4)
		Game.finish_chapter())
	end.position.y = TOP
	end.needs = "c4_a10"
	add_lamp(Vector3(PATH_X + 9.0, TOP + 6.0, 3.0), 1.1, 12.0, Color(0.5, 0.62, 1.0))
	add_lamp(Vector3(PATH_X + 22.0, TOP + 6.0, 3.0), 1.1, 12.0, Color(0.5, 0.62, 1.0))
	add_zone(182.0, 220.0, 9.5, 2.4)


func _process(_delta: float) -> void:
	for shape in _reflections:
		var gap := player.global_position.x - float(shape.get_meta("x"))
		shape.visible = absf(gap) < 1.1 and player.global_position.y > TOP - 1.0
		shape.position.x = float(shape.get_meta("x")) + gap + 0.55  # Beside him, so we can see it.
		shape.scale.x = player.facing
