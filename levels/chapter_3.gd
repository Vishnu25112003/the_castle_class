extends Chapter
## Chapter 3: The giant library, in grey. Three floors, one above the other.
## Order: P8, A5, S5, P9, P10, A6, P11, A7, P12, S6.

const BACK := -2.5
const F := 7.6  # The library floor, on top of the first shelf.
const U := F + 7.0  # The top of the shelves.
const WOOD := Color(0.3, 0.22, 0.16)
const GREEN_LAMP := Color(0.45, 0.95, 0.5)
const LIFT_X := 103.0
const PILE_X := 157.0
const DOOR_X := 168.0

var first := Librarian.new()
var second := Librarian.new()
var _far_sound := 8.0
var _snow: Node3D


func _start_place() -> Vector3:
	return Vector3(0.0, 0.05, 0.6)


func _build() -> void:
	add_corridor(-3.0, 9.0, 0.0, 5.0, WOOD)
	add_corridor(6.9, 12.0, F, 5.0, WOOD)
	add_corridor(13.2, 104.2, F, 5.0, WOOD)
	GreyBox.solid(self, Vector3(1, 15, 5), Vector3(-3.5, 15, 0), WOOD)
	GreyBox.solid(self, Vector3(1, F - 1.0, 5), Vector3(9.5, F - 1.0, 0), WOOD)
	_paper_snow()
	_shelf_puzzle()
	_high_shelf()
	_first_librarian()
	_drop_and_run()
	_tree_puzzle()
	_spider_path()
	_lift_puzzle()
	_top_of_the_shelves()


## Pages turning, and somebody says "Shhh" far away.
func _process(delta: float) -> void:
	_snow.global_position = player.global_position + Vector3(0, 7.5, -0.4)
	if story.playing or Game.busy:
		return
	_far_sound -= delta
	if _far_sound <= 0.0:
		_far_sound = randf_range(8.0, 18.0)
		Sounds.play([&"page", &"page", &"hush"].pick_random(), -20.0)


func _green_lamp(place: Vector3, energy := 1.7, reach := 6.0) -> void:
	add_lamp(place, energy, reach, GREEN_LAMP)
	GreyBox.mesh(self, Vector3(0.5, 0.16, 0.3), place + Vector3(0, 0.2, -0.3), GREEN_LAMP, 0.8)


## Paper falls slowly from above like snow.
func _paper_snow() -> void:
	var snow := CPUParticles3D.new()
	snow.amount = 46
	snow.lifetime = 9.0
	snow.preprocess = 9.0
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(12, 0.5, 2.2)
	snow.direction = Vector3.DOWN
	snow.gravity = Vector3.ZERO
	snow.initial_velocity_min = 0.7
	snow.initial_velocity_max = 1.1
	snow.spread = 25.0
	snow.angular_velocity_min = -60.0
	snow.angular_velocity_max = 60.0
	var sheet := QuadMesh.new()
	sheet.size = Vector2(0.13, 0.17)
	var paper := GreyBox.material(Color(0.8, 0.8, 0.74), 0.04)
	paper.cull_mode = BaseMaterial3D.CULL_DISABLED
	paper.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	paper.billboard_keep_scale = true
	sheet.material = paper
	snow.mesh = sheet
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	snow.position.y = 7.5
	add_child(snow)
	_snow = snow


# --- Puzzle 8 ------------------------------------------------------------------------

class ShelfPuzzle:
	extends Puzzle
	var low: ShelfBook
	var middle: ShelfBook
	var high: ShelfBook
	var above: ShelfBook  # Blue. Moves with the lowest one.
	var under: ShelfBook  # Blue. The step he needs for the highest one.

	func on_pulled(book: ShelfBook) -> void:
		if state == State.SOLVED:
			return
		Sounds.play(&"thump", -8.0)
		book.set_out(true)
		progress()
		if book == low:
			above.set_out(false)
		else:
			under.set_out(false)  # In both cases the blue one under him goes in.
		if book == high and middle.out:
			middle.set_out(false)

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED or Game.chapter == null:
			return
		var player := Game.chapter.player
		for pair: Array in [[low, above], [middle, under], [high, middle if middle.out else under]]:
			if not pair[0].out and player.global_position.distance_to(pair[0].global_position) < 2.2:
				pair[1].tremble()
		if player.global_position.y > F - 0.2 and player.is_on_floor() and player.global_position.x > 7.2:
			solve()

	func _show_solved() -> void:
		for book: ShelfBook in [low, middle, high]:
			book.set_out(true, 0.0)
		above.set_out(false, 0.0)
		under.set_out(false, 0.0)


func _shelf_puzzle() -> void:
	# Two halves of an open book on the floor. A Little Light is inside.
	for side: float in [-1.0, 1.0]:
		var cover := GreyBox.mesh(self, Vector3(1.5, 0.12, 2.0), Vector3(2.4 + side * 0.62, 0.45, -1.3), Color(0.5, 0.45, 0.35))
		cover.rotation.z = side * 0.6
	add_light("c3_book", Vector3(2.4, 0.95, -1.3))

	var puzzle := ShelfPuzzle.new()
	puzzle.name = "Shelf"
	puzzle.id = "c3_p8"
	puzzle.clue = "C3_P8_CLUE"
	puzzle.next_place = Vector3(8.6, F + 0.05, 0.6)
	puzzle.low = _shelf_book("Low", Vector3(6.0, 2.0, 0), true)
	puzzle.middle = _shelf_book("Middle", Vector3(4.4, 4.2, 0), true)
	puzzle.high = _shelf_book("High", Vector3(6.0, 5.8, 0), true)
	puzzle.under = _shelf_book("BlueUnder", Vector3(7.6, 3.6, 0), false)
	puzzle.above = _shelf_book("BlueAbove", Vector3(2.8, 5.0, 0), false)
	for book: ShelfBook in [puzzle.low, puzzle.middle, puzzle.high]:
		book.pulled.connect(puzzle.on_pulled)
	add_child(puzzle)
	puzzle.start()
	add_zone(-3.0, 9.0, 14.0, 3.6)
	_green_lamp(Vector3(6.6, 7.0, -1.0), 1.9, 7.5)


func _shelf_book(title: String, top: Vector3, red: bool) -> ShelfBook:
	var book := ShelfBook.new()
	book.name = title
	book.red = red
	book.out = not red
	if not red:
		book.size.y = 0.3
	book.position = top + Vector3(0, -book.size.y * 0.5, BACK + ShelfBook.DEPTH * 0.5)
	add_child(book)
	return book


# --- Attack 5 --------------------------------------------------------------------------

func _high_shelf() -> void:
	GreyBox.hole_edge(self, 12.0, F, 5.0)
	GreyBox.hole_edge(self, 13.2, F, 5.0)
	var row := FollowingBooks.new()
	row.position = Vector3(13.6, F, BACK + 0.4)
	row.length = 10.0
	add_child(row)
	var attack := HorrorAttack.new()
	attack.name = "Attack5"
	attack.id = "c3_a5"
	attack.chapter_number = 3
	attack.size = Vector3(1, 6, 8)
	attack.position = Vector3(15.6, F, 0)
	attack.needs = "c3_p8"
	attack.from = HorrorAttack.From.AWAY
	attack.ending = HorrorAttack.Ending.DISAPPEARS
	attack.visual = Creatures.hands(10)
	attack.screamed.connect(row.burst)
	add_child(attack)
	if Game.is_marked("attacks", "c3_a5"):
		row.visible = false
		row.active = false
	_green_lamp(Vector3(18.0, F + 4.2, -1.4))


# --- Scene 5 -----------------------------------------------------------------------------

func _first_librarian() -> void:
	first.name = "Librarian1"
	first.floor_y = F
	first.from_x = 27.0
	first.to_x = 47.0
	first.position = Vector3(45.0, F, 0.2)
	add_child(first)
	first.active = not Game.is_finished("c3_p9") if Game.is_marked("seen", "c3_scene_5") else false
	var trigger := add_trigger("c3_scene_5_start", 24.5, _scene_5)
	trigger.position.y = F
	trigger.needs = "c3_a5"
	_green_lamp(Vector3(27.6, F + 4.6, -1.4), 1.8, 6.5)


func _scene_5() -> void:
	var model := player.model
	var book := GreyBox.mesh(self, Vector3(0.7, 0.18, 0.5), Vector3(26.4, F + 2.4, BACK + 0.6), Color(0.35, 0.2, 0.18))
	GreyBox.solid(self, Vector3(1.6, 0.12, 0.8), Vector3(26.4, F + 2.3, BACK + 0.4), WOOD)
	var tall := first.visual
	await story.play("c3_scene_5", [
		{"do": func():
			first.enter(Monster.State.SCRIPTED)
			first.global_position.x = 35.0
			tall.rotation.y = PI
			book.create_tween().tween_property(book, "position", Vector3(26.6, F + 0.1, 0.1), 0.45).set_ease(Tween.EASE_IN)},
		{"wait": 0.45},
		{"do": func(): Sounds.play(&"thump", 2.0)},
		{"wait": 1.2},
		{"do": func():
			first.active = true
			model.act = &"hush"
			first.create_tween().tween_property(first, "position:x", 27.5, 5.0)},
		{"close": 0.35},
		{"wait": 5.4},
		{"do": func(): book.position = first.position + Vector3(-0.5, 2.9, 0.4)},  # She smells it.
		{"wait": 2.2},
		{"do": func(): book.position = Vector3(26.4, F + 2.4, BACK + 0.6)},
		{"wait": 1.0},
		{"do": func():  # She turns her head toward the boy.
			create_tween().tween_property(tall.get_node("Head"), "rotation:y", 0.5, 0.8)},
		{"say": "C3_S5_SHHH", "by": &"librarian"},
		{"wait": 2.4},
		{"do": func():
			tall.get_node("Head").rotation.y = 0.0
			tall.rotation.y = 0.0
			first.create_tween().tween_property(first, "position:x", 45.0, 5.5)},
		{"wait": 3.0},
		{"do": func(): model.act = &"sit"},  # He slides down, and breathes out at last.
		{"feel": &"asleep"},
		{"do": Sounds.play.bind(&"breath", -12.0)},
		{"wait": 2.2},
		{"do": func(): model.act = &""},
	])
	if not is_inside_tree():
		return
	first.position.x = 45.0
	first.home_x = 45.0
	first.active = true
	first.enter(Monster.State.WAITING)
	Game.silent_checkpoint()


# --- Puzzle 9 --------------------------------------------------------------------------------

class PassPuzzle:
	extends Puzzle
	var first: Librarian
	var second: Librarian

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.SOLVED and Game.chapter and Game.chapter.player.global_position.x > 53.0 \
				and Game.is_marked("seen", "c3_scene_5"):
			solve()

	func _show_solved() -> void:
		first.active = false
		second.active = not Game.is_finished("c3_p10")


func _drop_and_run() -> void:
	# The high shelf at the left stands at the back. The path in front is open.
	GreyBox.solid(self, Vector3(7.0, 3.6, 2.6), Vector3(34.5, F + 3.6, BACK + 1.3), WOOD)
	var ladder := Climbable.new()
	ladder.name = "Ladder"
	ladder.height = 4.5
	ladder.depth = 0.09
	ladder.first_bar = 0.4
	ladder.bar_space = 0.45
	ladder.top_exit = Vector3(0, 3.6, -0.9)
	ladder.position = Vector3(36.3, F, 0.25)
	add_child(ladder)
	for side: float in [-0.22, 0.22]:
		GreyBox.mesh(self, Vector3(0.07, 3.9, 0.07), Vector3(36.3 + side, F + 1.95, 0.16), Color(0.5, 0.4, 0.28), 0.06)
	for i in 8:
		GreyBox.mesh(self, Vector3(0.44, 0.05, 0.05), Vector3(36.3, F + 0.4 + i * 0.45, 0.16), Color(0.5, 0.4, 0.28), 0.06)
	var book := PushBlock.new()
	book.name = "PushedBook"
	GreyBox.fill(book, Vector3(1.3, 0.9, 1.2), Color(0.28, 0.35, 0.3))
	book.position = Vector3(33.0, F + 4.06, BACK + 1.3)
	Librarian.add_book(book)
	add_child(book)

	# Her chair. A Little Light is under it.
	GreyBox.solid(self, Vector3(1.7, 0.25, 1.6), Vector3(49.0, F + 2.1, BACK + 0.9), WOOD)
	GreyBox.mesh(self, Vector3(1.7, 2.4, 0.2), Vector3(49.0, F + 3.2, BACK + 0.15), WOOD)
	for x: float in [48.25, 49.75]:
		GreyBox.mesh(self, Vector3(0.15, 1.9, 0.15), Vector3(x, F + 0.95, BACK + 1.6), WOOD)
	add_light("c3_chair", Vector3(49.0, F + 0.9, BACK + 0.8))
	_green_lamp(Vector3(45.5, F + 4.4, -1.4), 1.8, 6.5)

	var puzzle := PassPuzzle.new()
	puzzle.name = "Pass"
	puzzle.id = "c3_p9"
	puzzle.clue = "C3_P9_CLUE"
	puzzle.next_place = Vector3(54.5, F + 0.05, 0.6)
	puzzle.first = first
	puzzle.second = second
	add_child(puzzle)
	puzzle.start()
	add_zone(28.0, 48.0, 13.0, 3.6)


# --- Puzzle 10 ----------------------------------------------------------------------------------

class TreePuzzle:
	extends Puzzle
	var books: Array[Carryable] = []
	var stands: Array[Vector3] = []
	var gate: Node3D
	var second: Librarian

	func _on(stand: Vector3) -> Carryable:
		for book in books:
			if book.has_meta("safe") and book != Game.chapter.player.carried and book.global_position.distance_to(stand) < 0.3:
				return book
		return null

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED or Game.chapter == null or Game.busy:
			return
		var player := Game.chapter.player
		for book in books:
			if book == player.carried:
				if book.has_meta("safe"):
					book.remove_meta("safe")
				continue
			if book.has_meta("safe") or book.freeze:
				continue
			var best := Vector3.INF
			for stand in stands:
				var gap := absf(stand.x - book.global_position.x)
				if gap < 1.0 and absf(stand.y - book.global_position.y) < 1.4 and _on(stand) == null \
						and gap < absf(best.x - book.global_position.x):
					best = stand
			if best != Vector3.INF:
				_place(book, best)
				progress()
		for i in stands.size():
			if _on(stands[i]) != books[i]:
				return
		solve()

	func _place(book: Carryable, stand: Vector3) -> void:
		book.pick_up()
		book.collision_layer = Layers.MOVABLE  # He can take it off again.
		book.global_position = stand
		book.global_rotation = Vector3.ZERO
		book.reset_physics_interpolation()
		book.set_meta("safe", true)
		Sounds.play(&"tick", -4.0)

	func _show_solved() -> void:
		for i in books.size():
			_place(books[i], stands[i])
		gate.position.y = F + 14.0
		second.active = false


## A picture book. Its picture is made of small plain pieces.
func _picture_book(title: String, place: Vector3, pieces: Array) -> Carryable:
	var book := _small_book(title, place, Color(0.78, 0.74, 0.62), Vector3(0.62, 0.72, 0.14))
	for piece: Array in pieces:
		GreyBox.mesh(book, Vector3(piece[0].x, piece[0].y, 0.02), Vector3(piece[1].x, piece[1].y, 0.08), piece[2], 0.15)
	return book


func _small_book(title: String, place: Vector3, color: Color, size := Vector3(0.5, 0.34, 0.4)) -> Carryable:
	var book := Carryable.new()
	book.name = title
	book.reach = 0.36
	book.position = place
	book.axis_lock_angular_x = true
	book.axis_lock_angular_y = true
	book.axis_lock_angular_z = true
	GreyBox.fill(book, size, color)
	(book.get_child(1) as MeshInstance3D).material_override = GreyBox.material(color, 0.08)
	SmallThings.dress(book, title, size, color)
	add_child(book)
	return book


func _tree_puzzle() -> void:
	second.name = "Librarian2"
	second.floor_y = F
	second.from_x = 42.0  # Also books thrown far to the left.
	second.to_x = 83.0
	second.position = Vector3(70.0, F, 0.2)
	add_child(second)
	second.active = Game.is_finished("c3_p9") and not Game.is_finished("c3_p10")

	var brown := Color(0.35, 0.2, 0.1)
	var leaf := Color(0.15, 0.5, 0.15)
	var puzzle := TreePuzzle.new()
	puzzle.name = "Tree"
	puzzle.id = "c3_p10"
	puzzle.clue = "C3_P10_CLUE"
	puzzle.next_place = Vector3(86.5, F + 0.05, 0.6)
	puzzle.second = second
	# The room shows them in the wrong order.
	var places := [Vector3(63.8, F + 1.4, -1.6), Vector3(58.6, F + 1.4, -1.6), Vector3(61.2, F + 1.4, -1.6), Vector3(66.2, F + 1.4, -1.6)]
	for place: Vector3 in places:
		GreyBox.solid(self, Vector3(0.9, 1.0, 0.7), Vector3(place.x, F + 1.0, place.z), WOOD)
	puzzle.books = [
		_picture_book("Seed", places[0], [[Vector2(0.14, 0.2), Vector2(0, -0.05), brown]]),
		_picture_book("Plant", places[1], [[Vector2(0.03, 0.3), Vector2(0, -0.1), leaf],
			[Vector2(0.16, 0.07), Vector2(-0.08, 0.06), leaf], [Vector2(0.16, 0.07), Vector2(0.08, 0.02), leaf]]),
		_picture_book("BigTree", places[2], [[Vector2(0.1, 0.32), Vector2(0, -0.16), brown],
			[Vector2(0.46, 0.24), Vector2(0, 0.08), leaf], [Vector2(0.28, 0.12), Vector2(0, 0.24), leaf]]),
		_picture_book("Fruit", places[3], [[Vector2(0.28, 0.26), Vector2(0, -0.04), Color(0.75, 0.1, 0.08)],
			[Vector2(0.03, 0.12), Vector2(0, 0.14), brown], [Vector2(0.12, 0.05), Vector2(0.07, 0.18), leaf]]),
	]
	for book in puzzle.books:
		Librarian.add_book(book)
	for i in 4:
		var x := 76.0 + i * 1.7
		GreyBox.mesh(self, Vector3(0.9, 0.08, 0.6), Vector3(x, F + 1.0, -1.7), Color(0.6, 0.5, 0.3), 0.15)
		GreyBox.mesh(self, Vector3(0.12, 1.0, 0.12), Vector3(x, F + 0.5, -1.7), WOOD)
		puzzle.stands.append(Vector3(x, F + 1.41, -1.7))
	# Other books, to throw far away. She always brings them back.
	for i in 4:
		var x: float = [55.2, 56.2, 73.0, 74.0][i]
		GreyBox.solid(self, Vector3(0.8, 1.0, 0.7), Vector3(x, F + 1.0, -1.7), WOOD)
		Librarian.add_book(_small_book("Spare%d" % (i + 1), Vector3(x, F + 1.2, -1.7), Color(0.32, 0.3, 0.36)))
	puzzle.gate = GreyBox.solid(self, Vector3(0.5, 14, 5), Vector3(84.0, F + 14.0, 0), Color(0.2, 0.18, 0.16))
	add_child(puzzle)
	puzzle.start()
	_green_lamp(Vector3(62.0, F + 4.0, -1.2), 1.9, 7.0)
	_green_lamp(Vector3(78.5, F + 4.0, -1.2), 1.9, 7.0)
	add_zone(54.0, 84.0, 11.5, 3.0)


# --- Attack 6 and the small scare ------------------------------------------------------------------

func _spider_path() -> void:
	var attack := HorrorAttack.new()
	attack.name = "Attack6"
	attack.id = "c3_a6"
	attack.chapter_number = 3
	attack.size = Vector3(1, 6, 8)
	attack.position = Vector3(89.0, F, 0)
	attack.needs = "c3_p10"
	attack.from = HorrorAttack.From.SIDE
	attack.ending = HorrorAttack.Ending.BREAKS
	attack.thread = true
	attack.visual = Creatures.spider()
	add_child(attack)

	for i in 14:  # Books with one gap.
		if i != 8:
			GreyBox.mesh(self, Vector3(0.34, 2.2, 0.4), Vector3(90.8 + i * 0.4, F + 1.1, BACK + 0.2), Color.from_hsv(fposmod(i * 0.17, 1.0), 0.3, 0.26))
	var face := Node3D.new()
	face.position = Vector3(94.0, F + 1.5, BACK + 0.12)
	GreyBox.mesh(face, Vector3(0.3, 0.42, 0.05), Vector3.ZERO, Color(0.92, 0.92, 0.88), 0.5)
	face.visible = false
	add_child(face)
	var scare := add_trigger("c3_scare", 93.2, func():
		face.visible = true
		Sounds.play(&"page", -4.0)
		await get_tree().create_timer(0.7, false).timeout
		if is_instance_valid(face):
			face.visible = false)
	scare.position.y = F
	scare.needs = "c3_a6"
	_green_lamp(Vector3(91.0, F + 4.6, -1.0), 1.5, 6.0)


# --- Puzzle 11 and Attack 7 ----------------------------------------------------------------------------

class LiftPuzzle:
	extends Puzzle
	var lift: BookLift

	func _show_solved() -> void:
		lift.show_done()


func _lift_puzzle() -> void:
	var puzzle := LiftPuzzle.new()
	puzzle.name = "LiftPuzzle"
	puzzle.id = "c3_p11"
	puzzle.clue = "C3_P11_CLUE"
	puzzle.next_place = Vector3(106.4, U + 0.05, 0.4)
	puzzle.lift = BookLift.new()
	puzzle.lift.name = "Lift"
	puzzle.lift.position = Vector3(LIFT_X, F, -0.6)
	add_child(puzzle.lift)
	puzzle.lift.reached_top.connect(func():
		player.global_position = Vector3(LIFT_X + 2.0, U + 0.05, 0.0)
		puzzle.solve())
	puzzle.lift.too_fast.connect(func():  # The bell brings the Librarian.
		var angry := Creatures.librarian()
		add_child(angry)
		angry.position = Vector3(LIFT_X + 9.0, U, 0)
		angry.rotation.y = PI
		angry.create_tween().tween_property(angry, "position:x", LIFT_X + 1.3, 0.9)
		await get_tree().create_timer(0.95, false).timeout
		if is_inside_tree():
			Game.caught())
	for i in 3:
		_lift_book(_small_book("Small%d" % (i + 1), Vector3(95.2 + i * 0.9, F + 0.2, -1.4), Color(0.55, 0.42, 0.25)), 1)
	var big := _small_book("BigBook", Vector3(98.2, F + 0.5, -1.3), Color(0.5, 0.15, 0.15), Vector3(0.7, 0.9, 0.7))
	big.heavy = true
	big.reach = 0.46
	_lift_book(big, 6)
	add_child(puzzle)
	puzzle.start()
	_green_lamp(Vector3(101.6, F + 3.9, -1.4), 1.8, 6.5)
	add_zone(94.5, 104.0, 11.5, 3.2)

	var attack := HorrorAttack.new()
	attack.name = "Attack7"
	attack.id = "c3_a7"
	attack.chapter_number = 3
	attack.size = Vector3(3, 6, 8)
	attack.position = Vector3(106.6, U, 0)
	attack.needs = "c3_p11"
	attack.from = HorrorAttack.From.BELOW
	attack.fixed_side = -1.0  # Out of the hole behind him.
	attack.ending = HorrorAttack.Ending.FALLS
	attack.visual = Creatures.scratcher()
	add_child(attack)


func _lift_book(book: Carryable, weight: int) -> void:
	book.set_meta("weight", weight)
	book.add_to_group(&"lift_books")


# --- Puzzle 12 and Scene 6 --------------------------------------------------------------------------------

class FallPuzzle:
	extends Puzzle
	var hunter: Librarian
	var shelf: PushBlock
	var shelf_visual: Node3D
	var pile: Node3D
	var _over := false

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED or Game.busy or Loader.busy or Game.chapter == null:
			return
		var player := Game.chapter.player
		if state == State.WAITING:
			if Game.is_marked("seen", "c3_break") and player.control:
				start()
				Sounds.play(&"scream", -9.0)
				hunter.global_position = Vector3(player.global_position.x - 8.0, U, 0.2)
				hunter.reset_physics_interpolation()
				hunter.active = true
				hunter.enter(Monster.State.SCRIPTED)
			return
		if not _over and not player.is_waking():
			# Slower after the big hole, so he has time to push the shelf.
			hunter.walk_to(player.global_position.x, 4.1 if hunter.global_position.x < 131.0 else 2.6, delta)
			if hunter.touches(player):
				Game.caught()
			elif shelf.position.x > 151.55:
				_fall()

	func _fall() -> void:
		_over = true
		Game.chapter.player.let_go_of_block()
		Sounds.play(&"thump", 3.0)
		shelf.collision_layer = 0
		shelf.set_physics_process(false)
		var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_property(shelf, "rotation:z", -PI * 0.5, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.parallel().tween_property(shelf, "position", Vector3(154.0, U + 0.7, -1.2), 0.7)
		pile.visible = true
		pile.scale = Vector3(0.2, 0.05, 1)
		tween.tween_property(pile, "scale", Vector3.ONE, 0.5)
		# Books matter more to her than he does.
		tween.tween_property(hunter, "global_position:x", PILE_X, 2.2)
		tween.tween_callback(hunter.cry)
		tween.tween_interval(1.6)
		tween.tween_callback(solve)

	func _show_solved() -> void:
		_over = true
		shelf.collision_layer = 0
		shelf.set_physics_process(false)
		shelf.rotation.z = -PI * 0.5
		shelf.position = Vector3(154.0, U + 0.7, -1.2)
		pile.visible = true
		pile.scale = Vector3.ONE
		hunter.active = true
		hunter.global_position = Vector3(PILE_X, U, -1.0)
		hunter.cry()


func _top_of_the_shelves() -> void:
	# Shelves with holes between them. Nothing is under the holes.
	GreyBox.solid(self, Vector3(0.8, 6.0, 5), Vector3(104.6, U - 1.0, 0), WOOD)
	GreyBox.barrier(self, Vector3(0.4, 8, 5), Vector3(104.2, U + 8.0, 0))
	for part: Array in [[104.2, 118.0], [119.8, 125.0], [127.0, 132.0], [146.0, 172.0]]:
		add_corridor(part[0], part[1], U, 5.0, WOOD)
		GreyBox.hole_edge(self, part[0], U, 5.0)
		GreyBox.hole_edge(self, part[1], U, 5.0)
	GreyBox.solid(self, Vector3(14, 16, 0.5), Vector3(139, U + 15, BACK - 0.25), WOOD)
	GreyBox.solid(self, Vector3(1, 15, 5), Vector3(172.5, U + 15, 0), WOOD)
	for x: float in [110.0, 122.5, 130.0]:
		_green_lamp(Vector3(x, U + 4.4, -1.2), 1.6, 6.0)

	# The old shelf breaks, and everything begins.
	var broken := GreyBox.mesh(self, Vector3(3.4, 0.25, 1.4), Vector3(111.5, U + 4.8, -1.4), WOOD)
	var fall := func(seconds: float) -> void:
		create_tween().tween_property(broken, "rotation:z", -0.7, seconds)
	if Game.is_marked("seen", "c3_break"):
		fall.call(0.0)
	var trigger := add_trigger("c3_break", 112.0, func():
		Sounds.play(&"thump", 2.0)
		fall.call(0.25)
		Game.silent_checkpoint())
	trigger.position.y = U
	trigger.needs = "c3_a7"

	# A ladder with wheels. It rolls to the last shelf.
	var ladder := Trolley.new()
	ladder.name = "RollingLadder"
	ladder.position = Vector3(133.4, U - 0.45, 0)
	ladder.path = [Vector3(145.2, U - 0.45, 0)]
	for side: float in [-0.5, 0.5]:
		GreyBox.mesh(ladder, Vector3(0.1, 7.0, 0.1), Vector3(side, -3.0, -0.7), Color(0.5, 0.4, 0.28), 0.1)
	for i in 9:
		GreyBox.mesh(ladder, Vector3(1.0, 0.07, 0.07), Vector3(0, 0.2 - i * 0.7, -0.7), Color(0.5, 0.4, 0.28), 0.1)
	add_child(ladder)

	var puzzle := FallPuzzle.new()
	puzzle.name = "Falling"
	puzzle.id = "c3_p12"
	puzzle.clue = "C3_P12_CLUE"
	puzzle.next_place = Vector3(150.0, U + 0.05, 1.2)
	puzzle.shelf = PushBlock.new()
	puzzle.shelf.name = "LastShelf"
	puzzle.shelf.weight = 1.6
	GreyBox.fill(puzzle.shelf, Vector3(1.2, 4.2, 4.6), WOOD.lightened(0.1))
	puzzle.shelf.position = Vector3(151.0, U + 2.12, 0)
	for i in 60:  # Tiny books, seen from the side.
		GreyBox.mesh(puzzle.shelf, Vector3(0.09, 0.36, 0.05), Vector3(-0.5 + (i % 10) * 0.11, -1.7 + (i / 10) * 0.65, 2.32),
				Color.from_hsv(fposmod(i * 0.13, 1.0), 0.4, 0.45), 0.08)
	add_child(puzzle.shelf)
	puzzle.pile = _pile()
	puzzle.hunter = Librarian.new()
	puzzle.hunter.name = "Librarian3"
	puzzle.hunter.floor_y = -INF
	puzzle.hunter.position = Vector3(104.0, U, 0.2)
	add_child(puzzle.hunter)
	puzzle.hunter.active = false
	add_child(puzzle)
	add_zone(108.0, 160.0, 11.5, 3.0)
	_green_lamp(Vector3(PILE_X - 1.5, U + 3.8, 0.2), 1.6, 6.5)

	# The door, and a photo beside it.
	GreyBox.mesh(self, Vector3(2.2, 4.6, 0.12), Vector3(DOOR_X, U + 2.3, BACK + 0.08), Color(0.36, 0.25, 0.16))
	GreyBox.mesh(self, Vector3(2.0, 0.05, 0.1), Vector3(DOOR_X, U + 0.03, BACK + 0.2), Style.WARM, 2.0)
	add_lamp(Vector3(DOOR_X - 1.0, U + 2.6, BACK + 1.4), 1.3, 5.0)
	var photo := Node3D.new()
	photo.position = Vector3(DOOR_X - 2.0, U + 1.5, BACK + 0.08)
	GreyBox.mesh(photo, Vector3(0.6, 0.5, 0.03), Vector3.ZERO, Color(0.8, 0.77, 0.68), 0.2)
	GreyBox.mesh(photo, Vector3(0.12, 0.2, 0.03), Vector3(-0.12, -0.05, 0.02), Color(0.2, 0.15, 0.12))  # The scratched boy.
	GreyBox.mesh(photo, Vector3(0.14, 0.3, 0.03), Vector3(0.12, 0.0, 0.02), Color(0.5, 0.36, 0.3))  # The older girl.
	for i in 3:
		GreyBox.mesh(photo, Vector3(0.18, 0.015, 0.02), Vector3(-0.12, 0.02 + i * 0.03, 0.04), Color(0.9, 0.9, 0.85)).rotation.z = 0.6 - i * 0.5
	photo.visible = not Game.is_marked("seen", "c3_scene_6")
	add_child(photo)
	var trigger_6 := add_trigger("c3_scene_6_start", DOOR_X - 2.0, _scene_6.bind(photo))
	trigger_6.position.y = U
	trigger_6.needs = "c3_p12"


## Hundreds of tiny books as one single mesh, so a phone can draw them.
func _pile() -> Node3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = true
	var box := BoxMesh.new()
	box.size = Vector3(0.34, 0.08, 0.26)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	box.material = paint
	many.mesh = box
	many.instance_count = 380
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for i in many.instance_count:
		var x := dice.randfn(0.0, 1.5)
		var z := dice.randf_range(-2.3, 0.4)
		var top := 0.9 * exp(-x * x * 0.3)
		var place := Vector3(x, dice.randf_range(0.04, 0.06 + top), z)
		var turn := Basis.from_euler(Vector3(dice.randf_range(-0.4, 0.4), dice.randf() * TAU, dice.randf_range(-0.4, 0.4)))
		many.set_instance_transform(i, Transform3D(turn, place))
		many.set_instance_color(i, Color.from_hsv(dice.randf(), 0.4, 0.4))
	var pile := MultiMeshInstance3D.new()
	pile.multimesh = many
	pile.position = Vector3(PILE_X, U, 0)
	pile.visible = false
	add_child(pile)
	return pile


func _scene_6(photo: Node3D) -> void:
	var model := player.model
	await story.play("c3_scene_6", [
		{"close": 1.0},
		{"do": func(): model.act = &"look"},
		{"feel": &"confused"},
		{"wait": 2.0},
		{"feel": &"pain"},
		{"do": func(): model.act = &"kneel"},
		{"tv": 0.85, "clarity": 0.45, "time": 4.5, "picture": Memories.shouting_girl()},
		{"memory": 10.0},
		{"do": func(): model.act = &"care"},
		{"feel": &"sad", "tears": true},
		{"say": "C3_S6_HEAR", "by": &"aran", "pause": 1.6},
		{"wait": 1.2},
		{"do": func(): photo.visible = false},  # He folds it slowly, and keeps it.
		{"wait": 1.6},
		{"do": func(): model.act = &""},
	])
	if is_inside_tree():
		await Hud.fade_to_dark(1.2)
		Game.finish_chapter()
