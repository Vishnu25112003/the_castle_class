extends Chapter
## Chapter 1: The locked classroom, in grey. Everything is made for giants.
## Order: S1, P1, P2, A1, P3, A2, S2.

const DEPTH := 5.0
const WINDOW_X := 27.0
const MOON_X := 31.0
const DOOR_X := 72.5

var lid := ShinyLid.new()


func _start_place() -> Vector3:
	return Vector3(0.0, 0.05, 0.4)


func _build() -> void:
	GreyBox.solid(self, Vector3(94, 1, DEPTH), Vector3(43, 0, 0))
	GreyBox.solid(self, Vector3(76.5, 15, 0.5), Vector3(34.25, 15, -DEPTH * 0.5 - 0.25), GreyBox.WALL)
	GreyBox.barrier(self, Vector3(94, 24, 0.5), Vector3(43, 20, DEPTH * 0.5 + 0.25))
	GreyBox.barrier(self, Vector3(20, 24, 0.5), Vector3(80, 20, -DEPTH * 0.5 - 0.25))
	for x: float in [-4.5, 90.5]:
		GreyBox.solid(self, Vector3(1, 15, DEPTH), Vector3(x, 15, 0), GreyBox.WALL)
	SchoolThings.near_shapes(self, -2.0, 70.0)
	_first_corner()
	_window_puzzle()
	_moon_puzzle()
	_door_puzzle()
	_outside()
	if Game.now["place"].is_empty():
		starts_dark = true
	if not Game.is_marked("seen", "c1_scene_1b"):
		player.set_ability(&"torch", false)


## A desk as tall as a house. Aran walks under it.
func _desk(from: float, to: float, top: float, z := -0.7, depth := 3.0) -> void:
	SchoolThings.desk(self, from, to, top, z, depth)


# --- Scene 1 -----------------------------------------------------------------------

var _found_torch: MeshInstance3D


func _first_corner() -> void:
	_desk(1.5, 8.0, 5.6)
	# An open school bag. The first Little Light is inside.
	var bag := Color(0.2, 0.24, 0.36)
	GreyBox.solid(self, Vector3(1.8, 1.7, 0.15), Vector3(4.8, 1.7, -2.3), bag)
	GreyBox.solid(self, Vector3(0.15, 1.7, 1.3), Vector3(3.95, 1.7, -1.7), bag)
	GreyBox.solid(self, Vector3(0.15, 1.5, 1.3), Vector3(5.65, 1.5, -1.7), bag)
	GreyBox.solid(self, Vector3(1.8, 0.15, 1.0), Vector3(4.8, 1.85, -1.8), bag)
	SchoolThings.bag(self, Vector3(4.8, 0, -1.8), bag)
	add_light("c1_bag", Vector3(4.8, 0.9, -1.7))

	_found_torch = GreyBox.mesh(self, Vector3(0.34, 0.1, 0.1), Vector3(9.6, 0.06, 0.5), Color(0.7, 0.62, 0.4), 0.15)
	_found_torch.visible = not Game.is_marked("seen", "c1_scene_1b")
	add_trigger("c1_scene_1b_start", 9.0, _scene_1b)


## Black, TV noise, then he opens his eyes.
func _begin() -> void:
	var model := player.model
	await story.play("c1_scene_1a", [
		{"do": func():
			Hud.set_dark(true)
			Sounds.start_noise(-10.0)
			model.act = &"sleep"
			camera.close = 1.0
			camera.eye = 1.0
			camera.jump_to_target()},
		{"wait": 2.2},
		{"do": func():
			Sounds.stop_noise()
			Hud.fade_from_dark(1.6)},
		{"wait": 1.2},
		{"feel": &"surprise"},
		{"wait": 1.2},
		{"feel": &"confused"},
		{"say": "C1_S1_HELLO", "by": &"aran"},
		{"wait": 1.2},
		{"eye": 0.0},
		{"do": func(): model.act = &"look"},
		{"wait": 1.8},
		{"do": func(): model.act = &"face"},
		{"wait": 1.8},
		{"do": func(): model.act = &"look"},
		{"say": "C1_S1_WHO", "by": &"aran"},
		{"wait": 0.8},
		{"feel": &"fear"},
		{"wait": 1.4},
		{"do": func(): model.act = &""},
	])


func _scene_1b() -> void:
	var model := player.model
	await story.play("c1_scene_1b", [
		{"close": 1.0},
		{"feel": &"confused"},
		{"wait": 1.2},
		{"do": func(): model.act = &"kneel"},
		{"feel": &"pain", "tears": true},
		{"tv": 0.95, "clarity": 0.0, "time": 3.0},
		{"say": "C1_S1_STOP", "by": &"aran"},
		{"wait": 1.0},
		{"do": func():
			model.act = &"look"
			_found_torch.visible = false
			player.set_ability(&"torch", true)
			player.torch.is_on = true},
		{"feel": &"confused"},
		{"wait": 0.8},
		{"feel": &"hopeful"},
		{"say": "C1_S1_TORCH", "by": &"aran"},
		{"do": func(): model.act = &""},
	])
	if is_inside_tree():
		get_node("Window").start()


# --- Puzzle 1 -------------------------------------------------------------------------

class WindowPuzzle:
	extends Puzzle
	var blind: Node3D
	var beam: Node3D
	var rope: SwingRope
	var _pulled := 0.0

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED:
			return
		# His weight pulls the blind open.
		_pulled = clampf(_pulled + (delta / 1.6 if rope.occupied else -delta), 0.0, 1.0)
		blind.position.y = 7.5 + 4.4 * _pulled
		if _pulled >= 1.0:
			solve()

	func _show_solved() -> void:
		blind.position.y = 11.9
		beam.visible = true


func _window_puzzle() -> void:
	var book := PushBlock.new()
	book.name = "Book"
	GreyBox.fill(book, Vector3(1.6, 1.0, 1.8), Color(0.42, 0.2, 0.18))
	SchoolThings.hide_look(book)
	SchoolThings.book(book, Vector3(1.6, 1.0, 1.8), Color(0.45, 0.14, 0.13))
	book.position = Vector3(12.4, 0.52, -0.5)
	add_child(book)
	GreyBox.solid(self, Vector3(2.6, 0.3, 2.4), Vector3(17.0, 3.3, -0.6), GreyBox.FURNITURE)
	SchoolThings.chair_back(self, 18.1, 3.3, -0.6, 2.4, 3.6)
	_desk(18.5, 25.0, 5.6)
	# Solid sides at the back lead him up. The way past is nearer to us.
	GreyBox.solid(self, Vector3(0.2, 3.0, 2.4), Vector3(15.8, 3.0, -0.6), GreyBox.FURNITURE)
	GreyBox.solid(self, Vector3(0.2, 5.3, 2.6), Vector3(18.6, 5.3, -0.7), GreyBox.FURNITURE)
	add_zone(11.0, 28.5, 13.0, 3.8)

	GreyBox.mesh(self, Vector3(4.4, 5.0, 0.05), Vector3(WINDOW_X + 0.6, 7.5, -DEPTH * 0.5 + 0.03), Color(0.35, 0.45, 0.65), 0.55)
	SchoolThings.window(self, Vector3(WINDOW_X + 0.6, 7.5, -DEPTH * 0.5 + 0.1), Vector2(4.4, 5.0))
	# A thin line of moonlight comes through the closed blind.
	GreyBox.mesh(self, Vector3(0.06, 4.6, 0.02), Vector3(WINDOW_X - 0.6, 7.5, -DEPTH * 0.5 + 0.2), Color(0.7, 0.8, 1.0), 1.2)
	add_lamp(Vector3(WINDOW_X - 0.6, 7.0, -1.4), 0.9, 6.0, Color(0.55, 0.68, 1.0))

	var puzzle := WindowPuzzle.new()
	puzzle.name = "Window"
	puzzle.id = "c1_p1"
	puzzle.clue = "C1_P1_CLUE"
	puzzle.next_place = Vector3(28.6, 0.05, 0.6)
	puzzle.blind = GreyBox.mesh(self, Vector3(4.6, 5.2, 0.08), Vector3(WINDOW_X + 0.6, 7.5, -DEPTH * 0.5 + 0.12), Color(0.1, 0.11, 0.14))
	puzzle.beam = _moon_beam()
	puzzle.rope = SwingRope.new()
	puzzle.rope.name = "BlindString"
	puzzle.rope.length = 5.0
	puzzle.rope.position = Vector3(26.3, 11.6, -0.4)
	add_child(puzzle.rope)
	add_child(puzzle)


func _moon_beam() -> Node3D:
	var beam := Node3D.new()
	add_child(beam)
	var from := Vector3(WINDOW_X + 1.2, 8.4, -DEPTH * 0.5 + 0.2)
	var to := Vector3(MOON_X, 0.0, 0.0)
	var spot := SpotLight3D.new()
	spot.light_color = Color(0.62, 0.75, 1.0)
	spot.light_energy = 9.0
	spot.spot_range = 13.0
	spot.spot_angle = 8.0
	beam.add_child(spot)
	spot.look_at_from_position(from, to)
	beam.add_child(light_shaft(from, to, 0.35, 1.0, Color(0.62, 0.75, 1.0, 0.09)))
	beam.visible = false
	return beam


## A line of light with dust, that the player can see in the air.
static func light_shaft(from: Vector3, to: Vector3, start: float, end: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = start
	mesh.bottom_radius = end
	mesh.height = from.distance_to(to)
	mesh.radial_segments = 20
	mesh.cap_top = false
	mesh.cap_bottom = false
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	visual.material_override = material
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.position = (from + to) * 0.5
	var up := (from - to).normalized()
	visual.basis = Basis(Quaternion(Vector3.UP, up))
	return visual


# --- Puzzle 2 ----------------------------------------------------------------------------

class MoonPuzzle:
	extends Puzzle
	const LEFT := 34.0
	const RIGHT := 41.0
	const BOARD_Y := 4.6
	var lid: ShinyLid
	var lock: WheelLock
	var key: Carryable
	var box_lid: Node3D
	var drawings: Array[Node3D] = []
	var spot := SpotLight3D.new()
	var shaft: MeshInstance3D

	func _ready() -> void:
		spot.light_color = Color(0.7, 0.82, 1.0)
		spot.light_energy = 10.0
		spot.spot_range = 16.0
		spot.spot_angle = 7.5
		spot.visible = false
		add_child(spot)
		spot.top_level = true

	func light_x() -> float:
		return lerpf(LEFT, RIGHT, (lid.aim + 1.0) * 0.5)

	func lit() -> bool:
		return Game.is_marked("solved", "c1_p1") and absf(lid.global_position.x - 31.0) < 0.85 \
				and lid.global_position.y < 0.8

	func _physics_process(delta: float) -> void:
		super(delta)
		var on := lit() and state != State.SOLVED
		spot.visible = on
		if on:
			spot.look_at_from_position(lid.global_position + Vector3(0.3, 0.3, 0.0), Vector3(light_x(), BOARD_Y, -2.45))
		for i in drawings.size():
			var near := 1.0 - clampf((absf(drawings[i].global_position.x - light_x()) - 0.5) / 0.7, 0.0, 1.0)
			drawings[i].visible = on and near > 0.02
			for line in drawings[i].get_children():
				(line.material_override as StandardMaterial3D).albedo_color.a = near

	func _show_solved() -> void:
		lock.show_open()
		box_lid.rotation.z = 1.1
		key.visible = true
		key.let_go(Vector3(47.2, 5.0, -1.2), Vector3.ZERO)

	func _prepare_next() -> void:
		Game.chapter.player.carried = key
		key.pick_up()


func _moon_puzzle() -> void:
	GreyBox.solid(self, Vector3(3.8, 1.0, DEPTH), Vector3(34.9, 1.0, 0), GreyBox.FURNITURE)
	lid.name = "Lid"
	lid.position = Vector3(35.0, 1.6, 0.0)
	add_child(lid)
	SchoolThings.blackboard(self, Vector3(37.5, 4.6, -DEPTH * 0.5 + 0.05), Vector2(9.4, 4.6))

	# Two piles of giant books lead up to the teacher's desk.
	for pile: Array in [[43.0, 1.6, 1.7, 2], [44.5, 1.4, 3.3, 4]]:
		SchoolThings.hide_look(GreyBox.solid(self, Vector3(pile[1], pile[2], 2.2), Vector3(pile[0], pile[2], -1.3)))
		for i in int(pile[3]):
			var one := Node3D.new()
			var high: float = pile[2] / pile[3]
			one.position = Vector3(pile[0], (i + 0.5) * high, -1.3)
			one.rotation.y = 0.05 * sin(i * 2.7 + pile[0]) if i < pile[3] - 1 else 0.0
			SchoolThings.book(one, Vector3(pile[1], high, 2.2), [Color(0.33, 0.13, 0.15), Color(0.13, 0.22, 0.33), Color(0.15, 0.27, 0.2), Color(0.36, 0.25, 0.12)][(i + int(pile[3])) % 4])
			add_child(one)
	_desk(45.2, 51.0, 4.7, -1.2, 2.6)
	add_lamp(Vector3(49.6, 6.6, -1.6), 1.5, 5.0)
	SchoolThings.hanging_lamp(self, Vector3(50.4, 7.3, -1.6), 9.0)
	add_zone(28.5, 52.0, 12.5, 3.4)

	var puzzle := MoonPuzzle.new()
	puzzle.name = "Moonlight"
	puzzle.id = "c1_p2"
	puzzle.clue = "C1_P2_CLUE"
	puzzle.next_place = Vector3(53.0, 0.05, 0.6)
	puzzle.lid = lid
	for points: int in [3, 4, 5]:
		var drawing := _drawing(points)
		drawing.position = Vector3(35.0 + (points - 3) * 2.5, 4.6, -DEPTH * 0.5 + 0.11)
		add_child(drawing)
		puzzle.drawings.append(drawing)
	puzzle.lock = WheelLock.new()
	puzzle.lock.name = "Lock"
	puzzle.lock.position = Vector3(48.6, 6.85, -1.7)
	GreyBox.mesh(self, Vector3(1.6, 1.6, 0.6), Vector3(48.6, 5.5, -1.9), Color(0.28, 0.21, 0.17))
	for side: float in [-1.0, 1.0]:  # Iron bands around the box.
		GreyBox.mesh(self, Vector3(0.14, 1.64, 0.66), Vector3(48.6 + side * 0.6, 5.5, -1.9), Color(0.14, 0.14, 0.16))
	add_child(puzzle.lock)
	puzzle.box_lid = GreyBox.mesh(self, Vector3(2.0, 0.12, 0.7), Vector3(48.6, 7.46, -1.7), Color(0.36, 0.4, 0.46))
	puzzle.key = _make_key()
	puzzle.lock.opened.connect(puzzle.solve)
	puzzle.lock.turned.connect(puzzle.progress)
	lid.light_moved.connect(puzzle.progress)
	add_child(puzzle)
	puzzle.start()

	add_light("c1_bin", Vector3(55.4, 0.8, -2.1))
	SchoolThings.hide_look(GreyBox.solid(self, Vector3(1.3, 1.9, 1.0), Vector3(55.4, 1.9, -1.2)))
	SchoolThings.dustbin(self, Vector3(55.4, 0, -1.2), 1.85, 0.68)

	# Small scare: chalk writes by itself.
	var chalk := Label3D.new()
	chalk.text = ""
	chalk.font_size = 180
	chalk.pixel_size = 0.0045
	chalk.modulate = Color(0.8, 0.84, 0.84)
	chalk.position = Vector3(39.8, 3.0, -DEPTH * 0.5 + 0.12)
	add_child(chalk)
	var scare := add_trigger("c1_scare", 40.5, func():
		Sounds.play(&"chalk", -6.0)
		var words := tr("C1_CHALK")
		create_tween().tween_method(func(n: float): chalk.text = words.left(int(n)), 0.0, float(words.length()), 2.4))
	scare.needs = "c1_p1"


## A triangle, a square or a star with this number of points, drawn in chalk.
func _drawing(points: int) -> Node3D:
	var drawing := Node3D.new()
	var corners: Array[Vector2] = []
	var star := points == 5
	for i in points:
		var step := i * 2 if star else i  # A star joins every second point.
		var angle := PI * 0.5 + TAU * step / points + (PI * 0.25 if points == 4 else 0.0)
		corners.append(Vector2(cos(angle), sin(angle)) * 0.85)
	for i in points:
		var a := corners[i]
		var b := corners[(i + 1) % points]
		var line := GreyBox.mesh(drawing, Vector3(a.distance_to(b) + 0.05, 0.08, 0.02),
				Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0.0), Color(0.9, 0.93, 0.95, 0.0))
		line.rotation.z = (b - a).angle()
		var material: StandardMaterial3D = line.material_override
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return drawing


## A key as long as his arm.
func _make_key() -> Carryable:
	var key := Carryable.new()
	key.name = "Key"
	key.heavy = true
	key.reach = 0.25
	key.position = Vector3(48.6, 6.2, -1.6)
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.5, 0.2, 0.3)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	key.add_child(collider)
	add_key_shape(key)
	add_child(key)
	key.pick_up()  # Not loose until the box opens.
	key.visible = false
	return key


static func add_key_shape(parent: Node3D) -> void:
	var metal := Color(0.75, 0.62, 0.32)
	GreyBox.mesh(parent, Vector3(0.7, 0.08, 0.08), Vector3.ZERO, metal, 0.1)
	GreyBox.mesh(parent, Vector3(0.1, 0.3, 0.08), Vector3(-0.35, 0.0, 0.0), metal, 0.1)
	GreyBox.mesh(parent, Vector3(0.1, 0.2, 0.08), Vector3(0.28, -0.1, 0.0), metal, 0.1)


# --- Attack 1 and Puzzle 3 --------------------------------------------------------------------

class DoorPuzzle:
	extends Puzzle
	## How far each drawer may come out before the cupboard leans.
	const LIMITS := [3.4, 2.65, 1.9, 1.15]
	var drawers: Array[Drawer] = []
	var cupboard: Node3D
	var key: Carryable
	var handle: SwingRope
	var door: Node3D
	var open_door: Node3D
	var _leaning := false
	var _creaked := false

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED:
			return
		var player := Game.chapter.player
		if player.carried == key and key.global_position.distance_to(global_position) < 1.5:
			player.carried = null
			_put_key_in()
			progress()
		if handle.occupied and absf(handle.angle) > 0.45:
			solve()

	func _put_key_in() -> void:
		key.pick_up()
		key.visible = false
		key.global_position = global_position
		handle.visible = true
		handle.process_mode = Node.PROCESS_MODE_INHERIT
		handle.position.y = 6.45

	func check_drawer(drawer: Drawer) -> void:
		progress()
		var number := drawers.find(drawer)
		if _leaning or number == 0:
			return
		var left: float = LIMITS[number] - drawer.out()
		if left < 0.0:
			_lean()
			return
		# It creaks and leans a little before it is too late.
		cupboard.rotation.z = 0.035 * clampf(1.0 - left / 0.35, 0.0, 1.0)
		if left < 0.3 and not _creaked:
			_creaked = true
			Sounds.play(&"creak", -4.0)
		elif left > 0.4:
			_creaked = false

	## Too much weight in front: it leans, and every drawer closes.
	func _lean() -> void:
		_leaning = true
		var player := Game.chapter.player
		if player.state == Player.State.PUSH:
			player.let_go_of_block()
		Sounds.play(&"thump")
		var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_property(cupboard, "rotation:z", 0.09, 0.3)
		for drawer in drawers:
			tween.parallel().tween_property(drawer, "position:x", drawer.closed_x, 0.45)
		tween.tween_property(cupboard, "rotation:z", 0.0, 0.25)
		tween.tween_callback(func():
			_leaning = false
			_creaked = false)

	func _show_solved() -> void:
		key.pick_up()
		key.visible = false
		handle.visible = true
		handle.position.y = 6.45
		door.position.y = -30.0
		open_door.visible = true


func _door_puzzle() -> void:
	# The cupboard of Attack 1. Its door is a little open.
	GreyBox.solid(self, Vector3(2.6, 5.0, 1.4), Vector3(60.6, 5.0, -1.9), Color(0.27, 0.2, 0.17))
	SchoolThings.cupboard(self, Vector3(2.6, 5.0, 1.4), Vector3(60.6, 0, -1.9))
	var leaf := Node3D.new()
	leaf.position = Vector3(59.4, 2.4, -1.18)
	leaf.rotation.y = -0.25
	GreyBox.mesh(leaf, Vector3(2.4, 4.6, 0.1), Vector3(1.2, 0, 0), Color(0.34, 0.25, 0.2))
	add_child(leaf)
	var attack := HorrorAttack.new()
	attack.name = "Attack1"
	attack.id = "c1_a1"
	attack.teaches = true
	attack.visual = Creatures.scratcher()
	attack.size = Vector3(1, 6, 8)
	attack.position.x = 58.4
	attack.needs = "c1_p2"
	attack.screamed.connect(func(): create_tween().tween_property(leaf, "rotation:y", -2.0, 0.12))
	attack.escaped.connect(func():
		await get_tree().create_timer(1.6, false).timeout
		if is_inside_tree():
			story.whisper("C1_A1_AFTER"))
	add_child(attack)

	var puzzle := DoorPuzzle.new()
	puzzle.name = "Door"
	puzzle.id = "c1_p3"
	puzzle.clue = "C1_P3_CLUE"
	puzzle.next_place = Vector3(69.4, 0.05, 1.3)
	puzzle.position = Vector3(71.7, 5.2, -1.0)
	puzzle.key = find_child("Key", true, false)

	var wood := Color(0.32, 0.26, 0.21)
	puzzle.cupboard = GreyBox.solid(self, Vector3(3.5, 3.4, 2.4), Vector3(70.25, 3.4, -1.0), wood)
	SchoolThings.cupboard(puzzle.cupboard, Vector3(3.5, 3.4, 2.4), Vector3(0, -1.7, 0))
	for i in 4:
		var drawer := Drawer.new()
		drawer.name = "Drawer%d" % (i + 1)
		drawer.size.y = 0.8
		drawer.position = Vector3(68.45 + 1.7, 0.4 + i * 0.8, -1.0)
		drawer.closed_x = drawer.position.x
		drawer.moved.connect(puzzle.check_drawer)
		add_child(drawer)
		puzzle.drawers.append(drawer)
	puzzle.handle = SwingRope.new()
	puzzle.handle.name = "KeyHandle"
	puzzle.handle.length = 1.3
	puzzle.handle.tail = 0.0
	puzzle.handle.position = Vector3(71.7, 40.0, -1.0)  # Out of reach until the key is in.
	puzzle.handle.visible = false
	add_child(puzzle.handle)

	var dark := Color(0.16, 0.15, 0.17)
	puzzle.door = GreyBox.solid(self, Vector3(0.5, 15, DEPTH), Vector3(DOOR_X, 15, 0), dark)
	SchoolThings.door(puzzle.door, 15.0, DEPTH, 0.5)
	GreyBox.mesh(puzzle.door, Vector3(0.12, 0.6, 0.4), Vector3(-0.28, 6.4 - 7.5, -1.0), Color(0.7, 0.58, 0.3), 0.3)
	puzzle.open_door = GreyBox.mesh(self, Vector3(3.0, 9.0, 0.3), Vector3(DOOR_X + 1.4, 4.5, -2.3), dark)
	puzzle.open_door.visible = false
	add_child(puzzle)
	puzzle.start()
	add_zone(62.0, 72.0, 11.0, 3.2)
	# Yellow light under the far door: the only path.
	GreyBox.mesh(self, Vector3(0.05, 0.06, DEPTH), Vector3(DOOR_X - 0.3, 0.03, 0), Style.WARM, 2.0)
	add_lamp(Vector3(DOOR_X - 0.7, 0.35, 1.0), 1.8, 5.5)


# --- Attack 2 and Scene 2 ------------------------------------------------------------------------

func _outside() -> void:
	var attack := HorrorAttack.new()
	attack.name = "Attack2"
	attack.id = "c1_a2"
	attack.size = Vector3(1, 6, 8)
	attack.position.x = 76.0
	attack.needs = "c1_p3"
	attack.ending = HorrorAttack.Ending.DISAPPEARS
	attack.visual = Creatures.hands(5)
	add_child(attack)

	# Outside: the first lockers of the long corridor stand in the dark.
	GreyBox.mesh(self, Vector3(18.0, 14.0, 0.3), Vector3(82.0, 7.0, -DEPTH * 0.5 - 0.6), Color(0.12, 0.17, 0.15))
	SchoolThings.lockers(self, 77.2, 5, 5.2, -DEPTH * 0.5 - 0.42)
	SchoolThings.hanging_lamp(self, Vector3(81.0, 3.6, -1.0), 9.0)
	var watch := Node3D.new()
	watch.position = Vector3(81.0, 0.08, 0.3)
	GreyBox.mesh(watch, Vector3(0.24, 0.06, 0.24), Vector3.ZERO, Color(0.8, 0.7, 0.4), 0.5)
	GreyBox.mesh(watch, Vector3(0.6, 0.03, 0.1), Vector3.ZERO, Color(0.3, 0.18, 0.1), 0.1)
	add_child(watch)
	add_lamp(Vector3(81.0, 2.6, -1.0), 1.0, 4.5)
	var trigger := add_trigger("c1_scene_2_start", 80.6, _scene_2.bind(watch))
	trigger.needs = "c1_a2"


func _scene_2(watch: Node3D) -> void:
	var model := player.model
	await story.play("c1_scene_2", [
		{"close": 1.0},
		{"do": func(): model.act = &"care"},  # He cleans the glass with his thumb.
		{"feel": &"calm"},
		{"wait": 2.6},
		{"feel": &"pain"},
		{"tv": 0.9, "clarity": 0.12, "time": 1.0, "picture": Memories.watch_gift()},
		{"feel": &"surprise"},
		{"memory": 0.5},
		{"wait": 0.7},
		{"feel": &"hopeful"},
		{"do": func(): model.act = &"look"},
		{"say": "C1_S2_MINE", "by": &"aran"},
		{"do": func(): watch.visible = false},
		{"wait": 1.5},
		{"do": func(): model.act = &""},
	])
	if is_inside_tree():
		await Hud.fade_to_dark(1.2)
		Game.finish_chapter()
