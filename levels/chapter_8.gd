extends Chapter
## Chapter 8: The principal's tower, in grey.
## Order: P32, A21, P33, A22, P34, A23, P35, S12, P36, A24, S13.
## Four floors at 0, 8, 16 and 24. The long hall is at 32, and the top at 42.

const FLOOR_UP := 8.0
const HALL := 32.0
const TOP := 42.0
const LIFT_X := 102.0
const BACK := -2.5
const WALL := Color(0.19, 0.2, 0.24)
const RED := Color(1.0, 0.45, 0.2)

var lightning := Lightning.new()
var lamp: HandLamp
var _back_lamp: Node3D


func _start_place() -> Vector3:
	return Vector3(1.0, 0.05, 0.6)


func _build() -> void:
	add_child(lightning)
	_stairs()
	_beast_jumps()
	_light_and_eye()
	_spider_and_lamp()
	_melting_lift()
	_giant()
	_fight()
	_hundred_lines()
	_big_tv()


## Low rooms, one above the other, like an open toy tower.
func _room(from: float, to: float, y: float, height := 7.0, wall := true) -> void:
	var pieces := maxi(1, ceili((to - from) / 14.0))
	var length := (to - from) / pieces
	for i in pieces:
		var x := from + (i + 0.5) * length
		GreyBox.solid(self, Vector3(length, 1, 5), Vector3(x, y, 0))
		if wall:
			GreyBox.solid(self, Vector3(length, height, 0.5), Vector3(x, y + height, BACK - 0.25), WALL)
	GreyBox.barrier(self, Vector3(to - from, height, 0.5), Vector3((from + to) * 0.5, y + height, 2.75))
	if not wall:
		GreyBox.barrier(self, Vector3(to - from, height, 0.5), Vector3((from + to) * 0.5, y + height, BACK - 0.25))


func _end_wall(x: float, y: float, height := 7.0) -> StaticBody3D:
	return GreyBox.solid(self, Vector3(0.6, height, 5), Vector3(x, y + height, 0), WALL)


func _zone(from: float, to: float, y: float, distance: float, height: float) -> void:
	var zone := CameraZone.new()
	zone.size = Vector3(to - from, 6.0, 8.0)
	zone.position = Vector3((from + to) * 0.5, y + 3.2, 0)
	zone.distance = distance
	zone.height = height
	add_child(zone)


func _attack(number_of: int, x: float, y: float, needs: String, from: HorrorAttack.From, ending: HorrorAttack.Ending,
		look: Node3D, seconds := 2.0) -> HorrorAttack:
	var attack := HorrorAttack.new()
	attack.name = "Attack%d" % number_of
	attack.id = "c8_a%d" % number_of
	attack.chapter_number = 8
	attack.size = Vector3(1, 6, 8)
	attack.position = Vector3(x, y, 0)
	attack.needs = needs
	attack.from = from
	attack.ending = ending
	attack.warning_seconds = seconds
	attack.visual = look
	add_child(attack)
	return attack


func _words(text: String, place: Vector3, size: float, color := Color(0.6, 0.2, 0.16)) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = 96
	label.pixel_size = size
	label.outline_size = 0
	label.modulate = color
	label.position = place
	add_child(label)
	return label


func _thing(title: String, place: Vector3, size: Vector3, color: Color, heavy := false, glow := 0.2) -> Carryable:
	var thing := Carryable.new()
	thing.name = title
	thing.heavy = heavy
	thing.reach = maxf(size.x * 0.5, 0.25)
	for axis: String in ["x", "y", "z"]:
		thing.set("axis_lock_angular_" + axis, true)
	GreyBox.fill(thing, size, color)
	(thing.get_child(1) as MeshInstance3D).material_override = GreyBox.material(color, glow)
	SmallThings.dress(thing, title, size, color, glow)
	thing.position = place
	add_child(thing)
	return thing


# --- Puzzle 32 --------------------------------------------------------------------------------

class StairsPuzzle:
	extends Puzzle
	const EVERY := 30.0
	const NOISE := 8.0  ## Every noise brings the bell this much nearer.
	var doors: Array[BellDoors] = []
	var boards: Array[NoisyFloor] = []
	var mats: Array = []
	var homes := {}
	var bells: Array = []

	func floor_now() -> int:
		return clampi(int((Game.chapter.player.global_position.y + 1.0) / 8.0), 0, 3)

	func _physics_process(delta: float) -> void:
		super(delta)
		if Game.chapter == null:
			return
		var here := floor_now() if state == State.ACTIVE else -1
		for i in 4:
			doors[i].active = i == here
			boards[i].active = i == here
			for k in 6:
				bells[i][k].visible = i == here and doors[i].left > k * EVERY / 6.0
		if here >= 0 and not Game.busy:
			var left := doors[here].left
			if left < 4.0 and floori(left * 2.0) != floori((left + delta) * 2.0):
				Sounds.play(&"click", -14.0)

	func on_noise(_count: int, number: int) -> void:
		doors[number].left = maxf(0.2, doors[number].left - NOISE)

	func put_mats_back(number: int) -> void:
		var player := Game.chapter.player
		if player.carried is Mat:
			player.carried = null
		for mat: Mat in mats[number]:
			mat.let_go(homes[mat], Vector3.ZERO)

	## Too much noise: the bell rings, and the stairs bring him back to the start.
	func on_too_loud(number: int) -> void:
		doors[number].ring()
		boards[number].quiet()
		await Game.chapter.blink_to(Vector3(1.0, number * 8.0 + 0.05, 0.6))
		if is_inside_tree() and not Game.busy:
			boards[number].quiet()
			put_mats_back(number)

	func on_chosen(right: bool, number: int) -> void:
		if not right:
			Sounds.play(&"thump", -4.0)
			doors[number].ring()
			return
		progress()
		if number == 3:
			solve()
			return
		put_mats_back(number)
		Sounds.play(&"creak", -6.0)
		await Game.chapter.blink_to(Vector3(1.0, (number + 1) * 8.0 + 0.05, 0.6))
		if is_inside_tree() and not Game.busy:
			Game.silent_checkpoint()

	func _prepare_next() -> void:
		put_mats_back(3)

	func _show_solved() -> void:
		for i in 4:
			doors[i].active = false
			boards[i].active = false
			boards[i].quiet()


func _stairs() -> void:
	var puzzle := StairsPuzzle.new()
	puzzle.name = "Stairs"
	puzzle.id = "c8_p32"
	puzzle.clue = "C8_P32_CLUE"
	puzzle.next_place = Vector3(23.5, HALL + 0.05, 0.6)
	for i in 4:
		var y := i * FLOOR_UP
		var last := i == 3
		_room(0.0, 20.0, y)
		_end_wall(-0.3, y)
		_end_wall(20.3, y)
		_zone(0.0, 20.0, y, 11.0, 3.2)
		add_lamp(Vector3(1.4 if i % 2 == 0 else 18.0, y + 3.6, -0.8), 1.3, 6.0)
		var boards := NoisyFloor.new()
		boards.name = "Boards%d" % (i + 1)
		boards.length = 4.9 if last else 12.0
		boards.limit = 1 if last else 3
		boards.position = Vector3(3.0, y, 0)
		add_child(boards)
		boards.noise.connect(puzzle.on_noise.bind(i))
		boards.too_loud.connect(puzzle.on_too_loud.bind(i))
		puzzle.boards.append(boards)
		var doors := BellDoors.new()
		doors.name = "Doors%d" % (i + 1)
		doors.every = StairsPuzzle.EVERY
		doors.deep = 1.3
		doors.active = false
		for k in 4:
			doors.places.append(Vector3((10.4 if last else 5.2) + k * 2.75, y, BACK + 0.06))
		add_child(doors)
		doors.chosen.connect(puzzle.on_chosen.bind(i))
		puzzle.doors.append(doors)
		var mats: Array[Mat] = []
		for k in (1 if last else 2):
			var mat := Mat.new()
			mat.name = "Mat%d%d" % [i + 1, k + 1]
			mat.heavy = last  # An old, thick one. It does not fly far.
			mat.position = Vector3(2.3 - k * 1.4, y + 0.1, 0.9)
			mat.add_to_group("mats")
			add_child(mat)
			mats.append(mat)
			puzzle.homes[mat] = mat.position
		puzzle.mats.append(mats)
		var bells: Array[MeshInstance3D] = []
		for k in 6:  # They go out one by one until the bell rings.
			bells.append(GreyBox.mesh(self, Vector3(0.22, 0.22, 0.1), Vector3(8.6 + k * 0.45, y + 5.0, BACK + 0.1), Style.WARM, 1.8))
		puzzle.bells.append(bells)
		_words(tr("C8_RULE_%d" % (i + 1)), Vector3(3.0 if last else 17.6, y + 5.0, BACK + 0.03), 0.0055)
	add_child(puzzle)
	puzzle.start()
	# The small scare: lightning shows the beast on the window. The next one shows nothing.
	GreyBox.mesh(self, Vector3(2.6, 2.4, 0.06), Vector3(17.6, 2 * FLOOR_UP + 2.6, BACK + 0.03), Color(0.2, 0.27, 0.42), 0.35)
	var scare := add_trigger("c8_scare", 9.0, func():
		var beast := Creatures.scratcher()
		beast.position = Vector3(18.0, 2 * FLOOR_UP + 2.7, BACK + 0.35)
		beast.rotation.y = PI
		add_child(beast)
		lightning.flash()
		await get_tree().create_timer(Lightning.LENGTH, false).timeout
		beast.queue_free()
		await get_tree().create_timer(2.2, false).timeout
		lightning.flash())
	scare.size.y = 6.0
	scare.position.y = 2 * FLOOR_UP


# --- Attack 21 ----------------------------------------------------------------------------------

func _beast_jumps() -> void:
	_room(22.0, 36.0, HALL, 9.0)
	_end_wall(21.7, HALL)
	for i in 7:  # The next stairs, high above his head.
		GreyBox.mesh(self, Vector3(1.0, 0.3, 2.0), Vector3(27.0 + i, HALL + 4.6 + i * 0.45, -1.4), Color(0.28, 0.29, 0.33))
	add_lamp(Vector3(25.0, HALL + 3.8, -0.8), 1.4, 7.0)
	_zone(22.0, 36.0, HALL, 10.0, 2.8)
	var attack := _attack(21, 28.5, HALL, "c8_p32", HorrorAttack.From.ABOVE, HorrorAttack.Ending.RUNS_AWAY, Creatures.scratcher())
	attack.jumps = [HorrorAttack.Jump.BACK, HorrorAttack.Jump.BACK] as Array[HorrorAttack.Jump]


# --- Puzzle 33 -------------------------------------------------------------------------------------

class EyePuzzle:
	extends Puzzle
	var eye: TowerEye
	var shadows: Shadows
	var lamp: HandLamp

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED or Game.chapter == null or Game.busy or Loader.busy:
			return
		var ready_now := Game.is_finished("c8_a21")
		if ready_now and state == State.WAITING:
			start()
		eye.active = ready_now
		shadows.active = ready_now
		var player := Game.chapter.player
		if ready_now and player.global_position.x > 67.6 and player.carried == lamp and player.is_on_floor():
			solve()

	func _show_solved() -> void:
		eye.active = false
		shadows.active = false


func _light_and_eye() -> void:
	_room(36.0, 66.0, HALL, 7.0, false)
	_room(66.0, 78.0, HALL)
	# Outside: a pale night, so the eye is a clear shape.
	GreyBox.mesh(self, Vector3(60, 26, 0.2), Vector3(51, HALL + 3, -16.0), Color(0.03, 0.05, 0.1), 0.6)
	for i in 7:
		GreyBox.mesh(self, Vector3(0.25, 7, 0.3), Vector3(36.0 + i * 5.0, HALL + 3.5, BACK), Color(0.08, 0.09, 0.12))
	var puzzle := EyePuzzle.new()
	puzzle.name = "LightAndEye"
	puzzle.id = "c8_p33"
	puzzle.clue = "C8_P33_CLUE"
	puzzle.next_place = Vector3(68.5, HALL + 0.05, 0.6)
	puzzle.eye = TowerEye.new()
	puzzle.eye.name = "Eye"
	puzzle.eye.from_x = 35.5
	puzzle.eye.to_x = 74.0
	puzzle.eye.middle = Vector2(47.0, 60.0)
	puzzle.eye.position = Vector3(40, HALL, -8.0)
	add_child(puzzle.eye)
	for i in 6:
		var x := 38.5 + i * 5.0
		puzzle.eye.pillars.append(x)
		GreyBox.solid(self, Vector3(1.9, 1.15, 0.8), Vector3(x, HALL + 1.15, -1.3), Color(0.34, 0.35, 0.4))
		GreyBox.mesh(self, Vector3(0.9, 0.3, 0.6), Vector3(x + 0.2, HALL + 1.3, -1.3), Color(0.34, 0.35, 0.4))
	puzzle.shadows = Shadows.new()
	puzzle.shadows.name = "Shadows"
	puzzle.shadows.from_x = 35.0
	puzzle.shadows.to_x = 66.0
	puzzle.shadows.count = 6
	puzzle.shadows.speed = 0.5  # Slower than one look of the eye, faster than the long one.
	puzzle.shadows.position.y = HALL
	add_child(puzzle.shadows)
	lamp = HandLamp.new()
	lamp.name = "Lamp"
	lamp.position = Vector3(32.8, HALL + 0.25, 0.2)
	add_child(lamp)
	puzzle.lamp = lamp
	puzzle.eye.lamp = lamp
	add_child(puzzle)
	_zone(36.0, 66.0, HALL, 11.0, 3.2)
	if Game.is_finished("c8_a22"):
		_wear_lamp()


# --- Attack 22 ---------------------------------------------------------------------------------------

func _spider_and_lamp() -> void:
	_zone(66.0, 78.0, HALL, 8.5, 2.4)
	var gate := _end_wall(78.0, HALL)
	var open_gate := func(): gate.position.y = HALL + 14.0
	if Game.is_finished("c8_a22"):
		open_gate.call()
	var attack := _attack(22, 71.5, HALL, "c8_p33", HorrorAttack.From.ABOVE, HorrorAttack.Ending.RISES, Creatures.spider(), 2.6)
	attack.thread = true
	var eye: TowerEye = get_node("Eye")
	var dark := {"for": 0.0, "open": 0.0}
	attack.warned.connect(func():
		eye.active = true
		eye.look(3.4))
	# It is there when the lamp opens. After a long wait it comes in the dark.
	# If the player leaves the lamp open, Aran closes it himself. Without this it would never come.
	attack.waits_for = func() -> bool:
		if not is_instance_valid(lamp):
			return false
		var closed := not lamp.is_open()
		var step := get_physics_process_delta_time()
		if closed:
			dark["for"] += step
			dark["open"] = 0.0
			return dark["for"] < 11.0
		dark["open"] += step
		if dark["open"] > 6.0 and dark["for"] < 0.6:
			lamp.set_open(false)
		return dark["for"] < 0.6
	attack.screamed.connect(func():
		eye.active = false
		if is_instance_valid(lamp):
			lamp.set_open(true))
	attack.escaped.connect(func():
		_wear_lamp()
		open_gate.call()
		Sounds.play(&"creak"))


## From here the lamp hangs on his back, and his hands are free.
func _wear_lamp() -> void:
	if is_instance_valid(lamp):
		if player.carried == lamp:
			player.carried = null
		lamp.queue_free()
	lamp = null
	player.set_ability(&"torch", true)
	if Game.is_finished("c8_p34") or _back_lamp:
		return
	_back_lamp = Node3D.new()
	GreyBox.mesh(_back_lamp, Vector3(0.2, 0.28, 0.2), Vector3(0, 0, 0), Color(1.0, 0.78, 0.35), 1.4)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.75, 0.4)
	glow.light_energy = 1.0
	glow.omni_range = 4.0
	_back_lamp.add_child(glow)
	add_child(_back_lamp)


func _physics_process(_delta: float) -> void:
	if _back_lamp:
		_back_lamp.global_position = player.global_position + Vector3(-0.32 * player.facing, 0.85, 0.12)


# --- Puzzle 34 ------------------------------------------------------------------------------------------

class IceLift:
	extends Puzzle
	enum Lift { BOTTOM, RISING, HALF, LAST, TOP, FALLING }
	const HALFWAY := 5.0
	const MELTS := 40.0
	const HOT_FROM := 88.0
	const TAP := 87.0
	const COLD := 82.6
	var lift := Lift.BOTTOM
	var car := StaticBody3D.new()
	var rails := StaticBody3D.new()
	var gate: Node3D
	var gate_open := false
	var box: PushBlock
	var water: MeshInstance3D
	var out: Usable
	var filled := 0.0
	var frozen := 0.0
	var tap_on := 0.0
	var ice: Carryable
	var ice_left := MELTS
	var on_plate: Array[Carryable] = []
	var plate: Node3D
	var height := 0.0
	var _wait := 0.0
	var throw_lamp: Callable
	var has_lamp: Callable
	var make_ice: Callable

	func on_car() -> bool:
		var place := Game.chapter.player.global_position
		return absf(place.x - car.global_position.x) < 1.15 and place.y > car.global_position.y - 0.15 \
				and place.y < car.global_position.y + 2.5

	func take(thing: Carryable, _where: Node3D) -> bool:
		if on_plate.has(thing) or not (String(thing.name).begins_with("Big") or thing == ice):
			return false
		thing.pick_up()
		on_plate.append(thing)
		thing.global_position = plate.global_position + Vector3(0, 0.25 + 0.42 * (on_plate.size() - 1), 0)
		thing.reset_physics_interpolation()
		Sounds.play(&"thump", -8.0)
		plate.create_tween().tween_property(plate, "position:y", -0.05 * on_plate.size(), 0.3)
		progress()
		return true

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.ACTIVE or Game.chapter == null or Game.busy or Loader.busy:
			return
		_make(delta)
		_melt(delta)
		_lift(delta)

	func _make(delta: float) -> void:
		tap_on = maxf(0.0, tap_on - delta)
		var x := box.global_position.x
		if tap_on > 0.0 and absf(x - TAP) < 0.9 and filled < 1.0:
			filled = minf(1.0, filled + delta / 2.0)
			if filled >= 1.0:
				progress()
		if filled >= 1.0 and ice == null and x < COLD + 0.7:
			frozen = minf(1.0, frozen + delta / 3.0)
		water.visible = filled > 0.0
		water.position.y = -0.35 + 0.66 * filled
		water.material_override.albedo_color = Color(0.2, 0.4, 0.65).lerp(Color(0.8, 0.92, 1.0), frozen)
		water.material_override.emission = water.material_override.albedo_color

		if out.enabled != (frozen >= 1.0):
			out.set_enabled(frozen >= 1.0)

	func use_box(player: Player) -> void:
		if frozen < 1.0 or ice != null:
			return
		filled = 0.0
		frozen = 0.0
		ice = make_ice.call()
		ice_left = MELTS
		player.carried = ice
		ice.pick_up()
		Sounds.play(&"glass", -10.0)
		progress()

	func _melt(delta: float) -> void:
		if ice == null or lift in [Lift.LAST, Lift.TOP]:
			return
		if ice.global_position.x < HOT_FROM:
			return
		var before := ice_left
		ice_left = maxf(0.0, ice_left - delta)
		if floori(ice_left / 2.5) != floori(before / 2.5):
			Sounds.play(&"tick", lerpf(-4.0, -18.0, ice_left / MELTS))
		var size := lerpf(0.35, 1.0, ice_left / MELTS)
		for child in ice.get_children():
			if child is MeshInstance3D:
				child.scale = Vector3.ONE * size
		if ice_left > 0.0 or lift == Lift.HALF and on_car():
			return
		on_plate.erase(ice)
		if Game.chapter.player.carried == ice:
			Game.chapter.player.carried = null
		ice.queue_free()
		ice = null
		if height > 0.0:
			lift = Lift.FALLING

	func _lift(delta: float) -> void:
		var player := Game.chapter.player
		var riding := on_car()
		match lift:
			Lift.BOTTOM:
				if on_plate.size() == 3:
					_wait += delta
					if _wait > 1.6:
						lift = Lift.RISING
						Sounds.play(&"creak")
				else:
					_wait = 0.0
			Lift.RISING:
				_move(0.75 * delta, riding)
				if height >= HALFWAY:
					lift = Lift.HALF
					_wait = 0.0
					Sounds.play(&"creak", -4.0)
			Lift.HALF:
				_wait += delta
				car.position.y += cos(_wait * 2.0) * 0.02 * delta  # It hangs and shakes a little.
				if riding and _wait > 0.6 and has_lamp.call() and player.control \
						and (Input.is_action_just_pressed("throw") or Input.is_action_just_pressed("grab")):
					throw_lamp.call()
					lift = Lift.LAST
					Sounds.play(&"creak")
			Lift.LAST:
				_move(1.5 * delta, riding)
				if height >= TOP - HALL:
					lift = Lift.TOP
					solve()
			Lift.FALLING:
				_move(-1.4 * delta, riding)
				if height <= 0.0:
					lift = Lift.BOTTOM
		rails.collision_layer = Layers.WORLD if height > 1.25 else 0
		if height > 0.6 and not riding and absf(player.global_position.x - car.global_position.x) < 1.35 \
				and player.global_position.y < car.global_position.y - 0.3 and player.is_on_floor():
			player.global_position.x = car.global_position.x - 1.9  # Never under it.
		gate.position.y = lerpf(gate.position.y, HALL + (7.0 if gate_open else 1.6), 1.0 - exp(-2.0 * delta))

	func _move(by: float, riding: bool) -> void:
		var before := height
		height = clampf(height + by, 0.0, TOP - HALL)
		car.global_position.y = HALL + height
		if riding:
			Game.chapter.player.global_position.y += height - before

	func _show_solved() -> void:
		lift = Lift.TOP
		height = TOP - HALL
		car.global_position.y = TOP
		gate.position.y = HALL + 7.0
		rails.collision_layer = 0
		if ice:
			ice.queue_free()
			ice = null


func _melting_lift() -> void:
	_room(78.0, 100.9, HALL)
	_room(100.9, 103.2, HALL, 7.0, false)
	_end_wall(103.5, HALL, 9.0)
	GreyBox.solid(self, Vector3(2.4, 18, 0.5), Vector3(LIFT_X, HALL + 18, BACK - 0.25), WALL)
	_zone(78.0, 103.0, HALL, 11.0, 3.0)
	add_lamp(Vector3(83.0, HALL + 3.6, -1.6), 1.2, 6.0, Color(0.55, 0.75, 1.0))
	add_lamp(Vector3(96.5, HALL + 3.8, -1.2), 1.6, 8.0, RED)
	var puzzle := IceLift.new()
	puzzle.name = "MeltingLift"
	puzzle.id = "c8_p34"
	puzzle.clue = "C8_P34_CLUE"
	puzzle.next_place = Vector3(LIFT_X, TOP + 0.05, 0.3)
	# The cold window, the tap and the box on wheels.
	GreyBox.mesh(self, Vector3(2.4, 2.6, 0.06), Vector3(IceLift.COLD, HALL + 2.5, BACK + 0.04), Color(0.5, 0.72, 0.95), 0.7)
	for i in 5:
		GreyBox.mesh(self, Vector3(0.08, 0.5 + 0.1 * (i % 3), 0.08), Vector3(IceLift.COLD - 0.9 + i * 0.45, HALL + 3.6, BACK + 0.2), Color(0.8, 0.92, 1.0), 0.5)
	GreyBox.mesh(self, Vector3(0.2, 0.2, 1.3), Vector3(IceLift.TAP, HALL + 2.1, BACK + 0.7), Color(0.5, 0.52, 0.55), 0.2)
	GreyBox.mesh(self, Vector3(0.16, 0.35, 0.16), Vector3(IceLift.TAP, HALL + 1.95, BACK + 1.3), Color(0.5, 0.52, 0.55), 0.2)
	var stream := GreyBox.mesh(self, Vector3(0.12, 1.5, 0.12), Vector3(IceLift.TAP, HALL + 1.1, BACK + 1.3), Color(0.35, 0.6, 0.9), 0.6)
	stream.visible = false
	var tap := Usable.new()
	tap.name = "Tap"
	tap.size = Vector3(0.5, 1.8, 0.7)
	tap.position = Vector3(IceLift.TAP, HALL, -2.0)
	GreyBox.mesh(tap, Vector3(0.4, 0.1, 0.1), Vector3(0, 2.4, 0.1), Color(0.8, 0.3, 0.2), 0.5)
	tap.used.connect(func():
		puzzle.tap_on = 5.0
		stream.visible = true
		Sounds.play(&"hush", -4.0)
		get_tree().create_timer(5.0, false).timeout.connect(func(): stream.visible = false))
	add_child(tap)
	puzzle.box = PushBlock.new()
	puzzle.box.name = "IceBox"
	puzzle.box.weight = 1.0
	var shape := CollisionShape3D.new()
	var cube := BoxShape3D.new()
	cube.size = Vector3(1.0, 0.9, 1.0)
	shape.shape = cube
	puzzle.box.add_child(shape)
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(puzzle.box, Vector3(0.08, 0.9, 1.0), Vector3(side * 0.46, 0, 0), Color(0.4, 0.42, 0.46), 0.1)
		GreyBox.mesh(puzzle.box, Vector3(1.0, 0.9 if side < 0.0 else 0.35, 0.08), Vector3(0, 0.0 if side < 0.0 else -0.27, side * 0.46), Color(0.4, 0.42, 0.46), 0.1)
	puzzle.water = GreyBox.mesh(puzzle.box, Vector3(0.82, 0.1, 0.84), Vector3(0, -0.3, 0), Color(0.2, 0.4, 0.65), 0.35)
	puzzle.box.position = Vector3(89.5, HALL + 0.46, -0.9)
	add_child(puzzle.box)
	var out := Usable.new()
	out.name = "TakeIce"
	out.size = Vector3(1.2, 1.6, 1.6)
	out.position = Vector3(0, -0.45, 0.6)
	out.enabled = false
	puzzle.box.add_child(out)
	out.used.connect(func(): puzzle.use_box(player))
	puzzle.make_ice = func() -> Carryable:
		return _thing("Ice", puzzle.box.global_position, Vector3(0.6, 0.5, 0.6), Color(0.8, 0.92, 1.0), true, 0.5)
	puzzle.out = out
	for i in 2:
		_thing("Big%d" % (i + 1), Vector3(91.8 + i * 1.5, HALL + 0.25, -1.3), Vector3(0.7, 0.4, 0.6), [Color(0.5, 0.18, 0.16), Color(0.2, 0.35, 0.25)][i], true)
	# The plate for three heavy things, and a sign with three squares over it.
	puzzle.plate = Node3D.new()
	var plate_root := Node3D.new()
	plate_root.position = Vector3(97.2, HALL, -1.0)
	add_child(plate_root)
	plate_root.add_child(puzzle.plate)
	GreyBox.mesh(puzzle.plate, Vector3(1.5, 0.14, 1.3), Vector3(0, 0.09, 0), Color(0.6, 0.5, 0.25), 0.25)
	for i in 3:
		GreyBox.mesh(self, Vector3(0.4, 0.3, 0.06), Vector3(96.7 + i * 0.5, HALL + 3.0, BACK + 0.04), Color(0.7, 0.6, 0.35), 0.4)
	var area := Area3D.new()
	area.name = "Plate"
	area.collision_layer = Layers.TRIGGER
	area.collision_mask = 0
	area.set_meta("takes", puzzle)
	var reach := CollisionShape3D.new()
	var big := BoxShape3D.new()
	big.size = Vector3(1.5, 2.0, 2.4)
	reach.shape = big
	reach.position = Vector3(0, 1.0, 0.6)
	area.add_child(reach)
	plate_root.add_child(area)
	# The lever and the gate.
	var lever := Usable.new()
	lever.name = "Lever"
	lever.size = Vector3(0.6, 1.8, 1.2)
	lever.position = Vector3(99.5, HALL, -1.7)
	var stick := GreyBox.mesh(lever, Vector3(0.1, 0.8, 0.1), Vector3(0, 1.2, -0.4), Color(0.8, 0.3, 0.2), 0.5)
	stick.rotation.z = 0.6
	lever.used.connect(func():
		if puzzle.gate_open:
			return
		puzzle.gate_open = true
		stick.rotation.z = -0.6
		Sounds.play(&"creak")
		puzzle.progress())
	add_child(lever)
	puzzle.gate = GreyBox.solid(self, Vector3(0.12, 3.2, 5), Vector3(100.8, HALL + 3.2, 0), Color(0.36, 0.38, 0.42))
	# The lift.
	puzzle.car.name = "Car"
	puzzle.car.collision_layer = Layers.WORLD
	puzzle.car.collision_mask = 0
	puzzle.car.position = Vector3(LIFT_X, HALL, 0)
	add_child(puzzle.car)
	var slab := CollisionShape3D.new()
	var plank := BoxShape3D.new()
	plank.size = Vector3(2.2, 0.2, 5.0)
	slab.shape = plank
	slab.position.y = -0.08
	puzzle.car.add_child(slab)
	GreyBox.mesh(puzzle.car, Vector3(2.2, 0.2, 3.6), Vector3(0, -0.08, 0), Color(0.45, 0.4, 0.3), 0.15)
	for x: float in [-1.0, 1.0]:
		GreyBox.mesh(puzzle.car, Vector3(0.08, 3.0, 0.08), Vector3(x, 1.5, -1.6), Color(0.45, 0.4, 0.3), 0.15)
		GreyBox.mesh(puzzle.car, Vector3(0.08, 3.0, 0.08), Vector3(x, 1.5, 1.7), Color(0.45, 0.4, 0.3), 0.15)
	puzzle.rails.collision_layer = 0
	puzzle.rails.collision_mask = 0
	for x: float in [-1.15, 1.15]:
		var rail := CollisionShape3D.new()
		var side := BoxShape3D.new()
		side.size = Vector3(0.1, 4.0, 5.0)
		rail.shape = side
		rail.position = Vector3(x, 2.0, 0)
		puzzle.rails.add_child(rail)
	puzzle.car.add_child(puzzle.rails)
	puzzle.has_lamp = func(): return _back_lamp != null
	puzzle.throw_lamp = _throw_lamp
	add_child(puzzle)
	puzzle.start()


func _throw_lamp() -> void:
	var falling := _back_lamp
	_back_lamp = null
	var tween := falling.create_tween()
	tween.tween_property(falling, "global_position", falling.global_position + Vector3(-1.6, 0.6, 0.6), 0.3)
	tween.tween_property(falling, "global_position:y", HALL, 0.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func(): Sounds.play(&"glass"))
	tween.tween_callback(falling.queue_free)


# --- Attack 23 ---------------------------------------------------------------------------------------------

func _giant() -> void:
	_room(103.2, 107.0, TOP)
	var wall := GreyBox.solid(self, Vector3(0.5, 7, 5), Vector3(100.6, TOP + 6, 0), WALL)
	var crack := GreyBox.mesh(self, Vector3(0.1, 2.0, 0.5), Vector3(100.9, TOP + 1.8, -0.8), Color(0.02, 0.02, 0.02))
	crack.rotation.x = 0.4
	var eye := GreyBox.mesh(self, Vector3(0.12, 1.3, 0.9), Vector3(100.95, TOP + 1.9, -0.8), Color(1.0, 0.8, 0.15), 2.6)
	var black := GreyBox.mesh(eye, Vector3(0.14, 0.8, 0.22), Vector3(0.02, 0, 0), Color(0.02, 0.02, 0.02))
	black.name = "Black"
	eye.visible = false
	add_lamp(Vector3(105.5, TOP + 3.6, -0.8), 1.3, 7.0)
	_zone(100.0, 107.0, TOP, 9.0, 2.4)
	var guard := GreyBox.solid(self, Vector3(0.2, 3, 5), Vector3(103.15, TOP - 20.0, 0), Color(0.3, 0.3, 0.34))
	var puzzle: IceLift = get_node("MeltingLift")
	var crush := func():
		puzzle.car.scale = Vector3(0.35, 0.3, 0.6)
		puzzle.car.collision_layer = 0
		puzzle.car.global_position.x = LIFT_X - 0.7
		guard.position.y = TOP + 1.5
		wall.visible = false
		crack.visible = false
	var attack := _attack(23, LIFT_X, TOP, "c8_p34", HorrorAttack.From.FRONT, HorrorAttack.Ending.FALLS, Creatures.stone_hand(), 2.6)
	attack.size.x = 2.4
	attack.fixed_side = -1.0
	attack.warned.connect(func():
		for i in 5:
			get_tree().create_timer(i * 0.5, false).timeout.connect(func(): Sounds.play(&"step", -4.0))
		eye.visible = true
		eye.scale.z = 0.05
		eye.create_tween().tween_property(eye, "scale:z", 1.0, 0.5).set_delay(0.7))
	attack.screamed.connect(func():
		eye.visible = false
		crack.visible = false
		wall.visible = false
		Sounds.play(&"thump", 2.0))
	attack.escaped.connect(func():
		await get_tree().create_timer(0.45, false).timeout
		if not is_inside_tree():
			return
		player.global_position.x = maxf(player.global_position.x, 103.65)
		crush.call()
		Sounds.play(&"glass")
		Sounds.play(&"thump", 2.0))
	if Game.is_finished("c8_a23"):
		crush.call()


# --- Puzzle 35 and Scene 12 -----------------------------------------------------------------------------------

class TowerMirror:
	extends PushBlock

	func _ready() -> void:
		super()
		weight = 1.1
		GreyBox.fill(self, Vector3(1.0, 2.5, 1.2), Color(0.24, 0.2, 0.16))
		GreyBox.mesh(self, Vector3(0.84, 2.2, 0.04), Vector3(0, 0, 0.62), Color(0.5, 0.6, 0.72), 0.3)
		GreyBox.mesh(self, Vector3(0.84, 2.2, 0.04), Vector3(0, 0, -0.62), Color(0.5, 0.6, 0.72), 0.3)

	func can_move(motion: Vector3) -> bool:
		var x := global_position.x + motion.x
		return x > 108.6 and x < 133.0 and super(motion)


func _fight() -> void:
	_room(107.0, 134.0, TOP, 8.0)
	_zone(107.0, 134.0, TOP, 13.0, 3.4)
	for i in 3:  # High places where he stands.
		GreyBox.mesh(self, Vector3(2.6, 0.2, 0.7), Vector3(KaelFight.SLOTS[i], TOP + 2.3, BACK + 0.35), Color(0.3, 0.27, 0.3), 0.08)
		GreyBox.mesh(self, Vector3(1.9, 0.02, 0.5), Vector3(KaelFight.SLOTS[i], TOP + 0.015, 1.3), Color(0.5, 0.42, 0.25), 0.35)
	for x: float in KaelFight.PILLARS:
		GreyBox.solid(self, Vector3(1.1, 7.8, 0.7), Vector3(x, TOP + 7.8, -1.2), Color(0.34, 0.35, 0.4))
	var lamps := [add_lamp(Vector3(113.0, TOP + 5.0, 0.5), 1.5, 9.0), add_lamp(Vector3(128.0, TOP + 5.0, 0.5), 1.5, 9.0)]
	var puzzle := KaelFight.new()
	puzzle.name = "Fight"
	puzzle.id = "c8_p35"  # The story gives no clue for the fight.
	puzzle.next_place = Vector3(121.0, TOP + 0.05, 0.6)
	puzzle.position.y = TOP
	for i in 3:
		var title := "Mirror%d" % (i + 1)
		if Game.is_finished("c8_p35") or Game.is_marked("seen", "c8_broken_" + title):
			continue
		var mirror := TowerMirror.new()
		mirror.name = title
		mirror.position = Vector3([111.6, 109.2, 132.4][i], TOP + 1.26, 1.3)
		add_child(mirror)
		puzzle.mirrors.append(mirror)
	add_child(puzzle)
	add_light("c8_mirror", Vector3(133.2, TOP + 0.9, 0.9))
	puzzle.lamps.assign(lamps)
	var talk := add_trigger("c8_fight_start", 109.0, func():
		await story.play("c8_fight_talk", [
			{"do": func():
				puzzle._figures[1].visible = true
				player.facing = 1.0},
			{"wait": 1.0},
			{"say": "C8_P35_KAEL", "by": &"kael"},
			{"say": "C8_P35_ARAN", "by": &"aran"},
			{"wait": 0.6},
		])
		if is_inside_tree():
			puzzle.begin()
			Game.silent_checkpoint())
	talk.needs = "c8_a23"
	talk.position.y = TOP
	if Game.is_marked("seen", "c8_fight_talk") and not Game.is_finished("c8_p35"):
		puzzle.begin()
	puzzle.solved.connect(func(): Hud.clear())
	var gate := _end_wall(134.3, TOP)
	if Game.is_marked("seen", "c8_scene_12"):
		gate.position.y = TOP + 14.0
	var scene := add_trigger("c8_scene_12_start", 121.0, _scene_12.bind(gate), Vector3(30, 9, 8))
	scene.needs = "c8_p35"
	scene.position.y = TOP


func _scene_12(gate: Node3D) -> void:
	await story.play("c8_scene_12", [
		{"close": 0.85},
		{"feel": &"happy"},
		{"wait": 2.2},
		{"say": "C8_S12_HANDS", "by": &"kael"},
		{"feel": &"surprise"},
		{"do": func(): player.model.act = &"sit"},
		{"wait": 2.4},
		{"memory": 70.0},
		{"tv": 0.5, "clarity": 0.92, "time": 2.4, "picture": Memories.machine(false)},
		{"do": func():  # He looks at his hands, and tries to clean them.
			player.model.act = &"look"
			player.shake()
			lightning.flash()},
		{"feel": &"sad", "tears": true},
		{"wait": 8.6},
		{"feel": &"asleep"},
		{"wait": 1.4},  # He closes his eyes, breathes once and lifts his head.
		{"feel": &"brave"},
		{"do": func(): player.model.act = &"sit"},
		{"say": "C8_S12_TRUE", "by": &"aran"},
		{"wait": 1.2},
		{"do": func():
			player.model.act = &""
			player.shaking = 0.0},
	])
	if is_inside_tree():
		Sounds.play(&"creak")
		gate.create_tween().tween_property(gate, "position:y", TOP + 14.0, 1.2)
		Game.silent_checkpoint()


# --- Puzzle 36 --------------------------------------------------------------------------------------------------

class LinesPuzzle:
	extends Puzzle
	var wall: LineWall
	var door: Label3D

	func write() -> void:  # Aran writes one new line on it, and it falls.
		var player := Game.chapter.player
		player.control = false
		door.visible = true
		player.model.act = &"write"
		door.visible_ratio_text()
		await get_tree().create_timer(2.6, false).timeout
		if not is_inside_tree():
			return
		player.model.act = &""
		Sounds.play(&"thump", 3.0)
		Sounds.play(&"creak")
		var tween := create_tween()
		tween.tween_property(wall, "rotation:x", 1.35, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tween.finished
		if is_inside_tree():
			solve()

	func _show_solved() -> void:
		wall.show_open()
		door.visible = false


class SlowWords:
	extends Label3D
	var full := ""

	func visible_ratio_text() -> void:
		Sounds.play(&"chalk", -6.0)
		for i in full.length() + 1:
			text = full.left(i)
			await get_tree().create_timer(0.11, false).timeout
			if not is_inside_tree():
				return


func _hundred_lines() -> void:
	_room(134.0, 158.0, TOP, 8.0)
	_end_wall(158.3, TOP)
	_zone(134.6, 158.0, TOP, 11.5, 3.4)
	add_lamp(Vector3(147.0, TOP + 5.0, 1.6), 1.6, 10.0)
	var puzzle := LinesPuzzle.new()
	puzzle.name = "Lines"
	puzzle.id = "c8_p36"
	puzzle.clue = "C8_P36_CLUE"
	puzzle.next_place = Vector3(162.0, TOP + 0.05, 0.6)
	puzzle.wall = LineWall.new()
	puzzle.wall.name = "Wall"
	puzzle.wall.position = Vector3(148.0, TOP, BACK + 0.1)
	add_child(puzzle.wall)
	puzzle.wall.cleaned.connect(func(_count): puzzle.progress())
	var words := SlowWords.new()
	words.full = tr("C8_REMEMBER")
	words.font_size = 160
	words.pixel_size = 0.0055
	words.modulate = Color(1.0, 0.95, 0.8)
	words.position = Vector3(148.0, TOP + 2.6, BACK + 0.6)
	words.visible = false
	add_child(words)
	puzzle.door = words
	puzzle.wall.finished.connect(puzzle.write)
	puzzle.wall.finished.connect(Sounds.speak.bind("C8_REMEMBER"))
	add_child(puzzle)
	puzzle.start()
	# The bucket with the wet cloth. Something is under it.
	var bucket := Usable.new()
	bucket.name = "Bucket"
	bucket.size = Vector3(0.8, 1.5, 1.4)
	bucket.position = Vector3(137.5, TOP, -1.0)
	var pail := SmallThings.bucket(bucket, Vector3(0, 0.3, 0))
	var rag := Face.ball(bucket, Vector3(0.56, 0.16, 0.5), Vector3(0, 0.62, 0), Color(0.5, 0.7, 0.8), 0.3)
	var moved := Game.is_marked("lights", "c8_bucket")
	if moved:
		pail.position = Vector3(0.7, 0.3, 0)
	bucket.used.connect(func():
		if rag.visible:
			rag.visible = false
			var cloth := _thing("Cloth", bucket.position, Vector3(0.45, 0.14, 0.4), Color(0.5, 0.7, 0.8), false, 0.4)
			cloth.pick_up()
			player.carried = cloth
			Sounds.play(&"hush", -8.0)
			puzzle.progress()
			return
		bucket.set_enabled(false)
		Sounds.play(&"creak", -8.0)
		var tween := pail.create_tween()
		tween.tween_property(pail, "position", Vector3(0.75, 0.3, 0), 0.35)
		tween.parallel().tween_property(pail, "rotation:z", -1.4, 0.35)
		if not Game.is_marked("lights", "c8_bucket"):
			add_light("c8_bucket", bucket.position + Vector3(0, 0.8, 0.9)))
	add_child(bucket)


# --- Attack 24 and Scene 13 ----------------------------------------------------------------------------------------

func _big_tv() -> void:
	_room(159.0, 180.0, TOP, 9.0)
	_end_wall(158.8, TOP)
	_end_wall(180.3, TOP)
	_zone(159.0, 170.0, TOP, 10.0, 2.8)
	_zone(170.0, 180.0, TOP, 11.0, 3.6)
	for i in 16:  # Broken stones of the wall, with its words.
		var stone := GreyBox.mesh(self, Vector3(1.1, 0.35, 0.8), Vector3(160.5 + (i * 5 % 13) * 0.85, TOP + 0.1, -2.0 + (i % 4) * 0.45), Color(0.17, 0.19, 0.2), 0.1)
		stone.rotation.y = i * 0.8
	var words := _words(tr("C8_LINE"), Vector3(165.0, TOP + 0.32, -1.2), 0.004, Color(0.6, 0.64, 0.66))
	words.rotation.x = -1.1
	GreyBox.mesh(self, Vector3(7.6, 5.2, 0.5), Vector3(175.5, TOP + 3.0, BACK + 0.1), Color(0.12, 0.12, 0.14), 0.1)
	var screen := GreyBox.mesh(self, Vector3(6.8, 4.4, 0.06), Vector3(175.5, TOP + 3.0, BACK + 0.38), Color(0.5, 0.6, 0.72), 0.6)
	add_lamp(Vector3(174.5, TOP + 3.0, 0.6), 1.8, 9.0, Color(0.7, 0.82, 1.0))
	var attack := _attack(24, 166.5, TOP, "c8_p36", HorrorAttack.From.BELOW, HorrorAttack.Ending.DISAPPEARS, Creatures.hands(14), 2.4)
	attack.warned.connect(func():
		words.create_tween().tween_property(words, "position:x", 166.6, 2.2))
	attack.screamed.connect(func():  # A gate of hands, on both sides of him.
		words.visible = false
		var x := attack._player.global_position.x + 1.6 * attack._player.facing
		for i in 12:
			var arm := GreyBox.mesh(self, Vector3(0.14, 2.6, 0.14), Vector3(x + (i % 6) * 0.35 - 0.9, TOP - 1.5, -1.7 if i < 6 else 1.8), Color(0.45, 0.46, 0.48), 0.08)
			arm.rotation.z = 0.15 * sin(i * 2.1)
			var tween := arm.create_tween()
			tween.tween_property(arm, "position:y", TOP + 1.1, 0.3)
			tween.tween_interval(1.3)
			tween.tween_property(arm, "scale", Vector3(0.1, 1.2, 0.1), 0.4)
			tween.tween_callback(arm.queue_free))
	attack.escaped.connect(func():  # The light of the TV burns them away.
		var glow := screen.create_tween()
		glow.tween_property(screen.material_override, "emission_energy_multiplier", 4.0, 0.3)
		glow.tween_property(screen.material_override, "emission_energy_multiplier", 0.6, 1.2))
	var scene := add_trigger("c8_scene_13_start", 174.5, _scene_13)
	scene.needs = "c8_a24"
	scene.position.y = TOP


func _scene_13() -> void:
	var steps: Array = [
		{"close": 0.6},
		{"do": func(): player.model.act = &"look"},  # Both hands on the TV.
		{"wait": 2.0},
	]
	# The good days.
	steps.append({"feel": &"happy"})
	steps.append_array(_see(Memories.radio_lesson(), 9.0))
	steps.append_array(_see(Memories.watch_gift(), 5.0))
	steps.append({"say": "C8_S13_TIME", "by": &"kael", "pause": 0.4})
	# The sad teacher.
	steps.append({"feel": &"sad"})
	steps.append_array(_see(Memories.sad_teacher(), 11.0))
	# The secret room.
	steps.append({"feel": &"hopeful"})
	steps.append_array(_see(Memories.stairs_down(), 6.0))
	steps.append({"say": "C8_S13_SAVE", "by": &"kael", "pause": 0.4})
	steps.append_array(_see(Memories.machine(false), 5.0))
	steps.append_array(_see(Memories.machine(true), 5.0))
	# The truth.
	steps.append({"feel": &"fear"})
	steps.append_array(_see(Memories.nila(), 5.0))
	for i in 4:
		steps.append_array(_see(Memories.empty_chairs(i + 1), 3.6))
	steps.append_array(_see(Memories.sleeping_students(), 8.0))
	steps.append_array(_see(Memories.stolen_lights(), 6.0))
	steps.append_array([
		{"close": 0.95},
		{"feel": &"angry", "tears": true},
		{"say": "C8_S13_STEAL", "by": &"aran"},
		{"say": "C8_S13_SON", "by": &"kael"},
		{"feel": &"sad", "tears": true},
		{"say": "C8_S13_PLEASE", "by": &"aran"},
		{"say": "C8_S13_BEST", "by": &"kael", "pause": 1.8},
	])
	# The locked door.
	steps.append({"do": func(): Sounds.play(&"thump")})
	steps.append_array(_see(Memories.the_chair(false), 9.0))
	steps.append({"do": func(): player.model.act = &"kneel"})
	steps.append({"feel": &"pain", "tears": true})
	steps.append_array(_see(Memories.shouting_girl(), 4.0))
	# The hidden pieces.
	steps.append({"say": "C8_S13_HIDE", "by": &"aran"})
	steps.append_array(_see(Memories.the_chair(true), 9.0))
	# The second chair. His face is empty now.
	steps.append({"feel": &"asleep"})
	steps.append_array(_see(Memories.second_chair(), 9.0))
	steps.append({"say": "C8_S13_COME", "by": &"kael"})
	steps.append_array([
		{"feel": &"calm", "tears": true},  # The same face slowly fills again.
		{"wait": 3.0},
		{"memory": 100.0},
		{"wait": 2.0},
		{"do": func(): player.model.act = &""},
		{"feel": &"brave", "tears": true},
		{"wait": 4.0},
		{"say": "C8_S13_ME", "by": &"aran", "pause": 1.6},
		{"learn": &"tara"},
		{"say": "C8_S13_NAME", "by": &"aran", "pause": 1.6},
		{"wait": 2.4},
	])
	await story.play("c8_scene_13", steps)
	if is_inside_tree():
		await Hud.fade_to_dark(1.6)
		Game.finish_chapter()


## A clear picture, with no grey dots. Then his face for a moment.
func _see(picture: Texture2D, seconds: float) -> Array:
	return [{"tv": 0.75, "clarity": 1.0, "time": seconds, "picture": picture}, {"wait": 1.4}]
