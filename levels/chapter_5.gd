extends Chapter
## Chapter 5: The night playground, in grey.
## Order: P17, A11, P18, A12, P19, P20, A13, P21, S8. The small scare is after A11.

const BACK := -2.5
const GROUND := Color(0.2, 0.23, 0.24)
const STONE := Color(0.17, 0.19, 0.25)
const SAND := Color(0.46, 0.4, 0.29)
const IRON := Color(0.28, 0.31, 0.36)
const SWING_X := 91.5
const SQUARES_X := 113.0
const RADIO_X := 152.0
const FIRES := [131.0, 141.0, 152.0, 162.0, 172.0]
const LANTERN_SECONDS := 60.0

var _moon: MeshInstance3D
var _far_sound := 6.0
## The small shadow. After its game it is his friend.
var friend: Node3D


func _start_place() -> Vector3:
	return Vector3(0.0, 0.05, 0.6)


func _build() -> void:
	for part: Array in [[-4.0, 24.0], [24.0, 36.0], [36.0, 76.0], [82.0, 92.3], [98.3, 136.0], [138.0, 146.5], [148.5, 157.5], [159.5, 167.5], [169.5, 182.0]]:
		_yard(part[0], part[1])
	for x: float in [76.0, 82.0, 92.3, 98.3, 136.0, 138.0, 146.5, 148.5, 157.5, 159.5, 167.5, 169.5]:
		GreyBox.hole_edge(self, x, 0.0, 5.0)
	for x: float in [-4.5, 182.5]:
		GreyBox.solid(self, Vector3(1, 12, 5), Vector3(x, 12, 0), STONE)
	_sky()
	_first_lamp()
	_sand_box()
	_lonely_swing()
	_mirror_road()
	_giant_swing()
	_copy_game()
	_radio_puzzle()


func _yard(from: float, to: float) -> void:
	var pieces := maxi(1, ceili((to - from) / 14.0))
	var length := (to - from) / pieces
	for i in pieces:
		var x := from + (i + 0.5) * length
		GreyBox.solid(self, Vector3(length, 1, 5), Vector3(x, 0, 0), GROUND)
	# The castle wall. The sky is above it.
	GreyBox.solid(self, Vector3(to - from, 5, 0.5), Vector3((from + to) * 0.5, 4, BACK - 0.25), STONE)
	GreyBox.barrier(self, Vector3(to - from, 24, 0.5), Vector3((from + to) * 0.5, 20, 2.75))
	GreyBox.barrier(self, Vector3(to - from, 14, 0.5), Vector3((from + to) * 0.5, 20, BACK - 0.25))


func _sky() -> void:
	var ball := SphereMesh.new()
	ball.radius = 3.6
	ball.height = 7.2
	_moon = MeshInstance3D.new()
	_moon.mesh = ball
	_moon.material_override = GreyBox.material(Color(0.72, 0.8, 0.95))
	(_moon.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	(_moon.material_override as StandardMaterial3D).disable_fog = true
	_moon.top_level = true
	add_child(_moon)
	var light := DirectionalLight3D.new()
	light.light_color = Color(0.5, 0.64, 1.0)
	light.light_energy = 0.16
	light.rotation = Vector3(-0.75, 0.5, 0)
	add_child(light)


## Children laughing far away, and chains moving.
func _process(delta: float) -> void:
	_moon.global_position = Vector3(player.global_position.x + 11.0, 14.6, -48.0)
	if story.playing or Game.busy:
		return
	_far_sound -= delta
	if _far_sound <= 0.0:
		_far_sound = randf_range(6.0, 14.0)
		Sounds.play([&"laugh", &"laugh", &"chain"].pick_random(), -20.0)


func _pool(x: float, radius: float, on := true, color := Color(1.0, 0.8, 0.45)) -> SafeLight:
	var light := SafeLight.new()
	light.radius = radius
	light.on = on
	light.color = color
	light.position = Vector3(x, 0, 0)
	add_child(light)
	return light


# --- Puzzle 17 -----------------------------------------------------------------------------

class LampPuzzle:
	extends Puzzle
	var lamps: Array[TurnLamp] = []
	var shadows: Shadows

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.SOLVED and Game.chapter and Game.chapter.player.global_position.x > 21.0:
			solve()

	func _show_solved() -> void:
		shadows.active = false
		for lamp in lamps:
			lamp.turn_to(1, false)


func _first_lamp() -> void:
	var puzzle := LampPuzzle.new()
	puzzle.name = "Lamps"
	puzzle.id = "c5_p17"
	puzzle.clue = "C5_P17_CLUE"
	puzzle.next_place = Vector3(22.6, 0.05, 0.6)
	for info: Array in [["Lamp1", 6.2, [2.0, 9.6]], ["Lamp2", 13.1, [24.4, 17.6]]]:
		var lamp := TurnLamp.new()
		lamp.name = info[0]
		lamp.places.assign(info[2])
		lamp.position.x = info[1]
		lamp.turned.connect(func(_n): puzzle.progress())
		add_child(lamp)
		puzzle.lamps.append(lamp)
	puzzle.shadows = Shadows.new()
	puzzle.shadows.name = "Shadows17"
	puzzle.shadows.from_x = -3.0
	puzzle.shadows.to_x = 21.0
	add_child(puzzle.shadows)
	add_child(puzzle)
	puzzle.start()
	add_zone(-4.0, 22.0, 12.5, 3.4)


# --- Attack 11 and the small scare ------------------------------------------------------------

func _sand_box() -> void:
	sand = [Vector2(24.5, 35.5), Vector2(141.3, 145.9)]
	GreyBox.mesh(self, Vector3(11.0, 0.04, 4.8), Vector3(30.0, 0.015, 0), SAND)
	for x: float in [24.4, 35.6]:
		GreyBox.mesh(self, Vector3(0.25, 0.25, 4.8), Vector3(x, 0.1, 0), Color(0.36, 0.26, 0.17))
	var eye := Node3D.new()
	eye.position = Vector3(31.5, 5.2, -5.0)
	GreyBox.mesh(eye, Vector3(5.5, 4.5, 2.0), Vector3(0, 0, -1.2), Color(0.1, 0.1, 0.12))
	var ball := GreyBox.mesh(eye, Vector3(1.9, 1.1, 0.2), Vector3.ZERO, Color(1.0, 0.78, 0.15), 2.2)
	GreyBox.mesh(ball, Vector3(0.35, 1.0, 0.1), Vector3(0, 0, 0.1), Color(0.02, 0.02, 0.02))
	ball.scale.y = 0.02
	eye.visible = false
	add_child(eye)
	var attack := HorrorAttack.new()
	attack.name = "Attack11"
	attack.id = "c5_a11"
	attack.chapter_number = 5
	attack.size = Vector3(1, 6, 8)
	attack.position.x = 28.0
	attack.needs = "c5_p17"
	attack.from = HorrorAttack.From.SIDE
	attack.ending = HorrorAttack.Ending.RISES
	attack.warning_seconds = 2.4
	attack.visual = Creatures.stone_hand()
	attack.warned.connect(func():
		_shake_ground(0.09)
		await get_tree().create_timer(1.1, false).timeout
		if not is_inside_tree():
			return
		_shake_ground(0.16)
		Sounds.play(&"step", 3.0)
		eye.visible = true
		ball.create_tween().tween_property(ball, "scale:y", 1.0, 0.7))
	attack.escaped.connect(func():
		await get_tree().create_timer(2.0, false).timeout
		if is_inside_tree():
			eye.visible = false)
	add_child(attack)


func _shake_ground(amount: float) -> void:
	var tween := create_tween()
	for i in 8:
		tween.tween_property(camera, "v_offset", amount if i % 2 else -amount, 0.05)
	tween.tween_property(camera, "v_offset", 0.0, 0.05)


func _lonely_swing() -> void:
	var swing := Node3D.new()
	swing.position = Vector3(39.5, 8.0, -1.7)
	for x: float in [-0.5, 0.5]:
		GreyBox.mesh(swing, Vector3(0.05, 6.8, 0.05), Vector3(x, -3.4, 0), IRON, 0.12)
	GreyBox.mesh(swing, Vector3(1.2, 0.12, 0.5), Vector3(0, -6.8, 0), Color(0.45, 0.3, 0.18), 0.12)
	add_child(swing)
	var tween := swing.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	tween.tween_property(swing, "rotation:x", 0.22, 1.3)
	tween.tween_property(swing, "rotation:x", -0.22, 1.3)
	add_trigger("c5_scare", 37.6, func():
		tween.kill()
		Sounds.play(&"chain")
		swing.rotation.x = 0.1  # It stops suddenly.
		await get_tree().create_timer(0.8, false).timeout
		if is_inside_tree():
			swing.create_tween().tween_property(swing, "rotation:y", 0.9, 0.5)).needs = "c5_a11"


# --- Puzzle 18 and Attack 12 --------------------------------------------------------------------

class MirrorPuzzle:
	extends Puzzle
	var mirrors: Array[WheelMirror] = []
	var lights: Array[SafeLight] = []
	var shadows: Shadows

	## Each mirror sends the light on, and the path behind him becomes dark.
	func on_placed(number: int) -> void:
		progress()
		lights[number].on = false
		lights[number + 1].on = true
		Sounds.play(&"creak", -8.0)
		if number == mirrors.size() - 1:
			solve()

	func _show_solved() -> void:
		for i in lights.size():
			lights[i].on = i == lights.size() - 1
		for mirror in mirrors:
			mirror.show_placed()


func _mirror_road() -> void:
	var cold := Color(0.85, 0.92, 1.0)
	# The strong lamp.
	GreyBox.mesh(self, Vector3(0.3, 7.0, 0.3), Vector3(43.0, 3.5, -2.2), IRON)
	GreyBox.mesh(self, Vector3(1.0, 0.8, 0.8), Vector3(43.3, 7.0, -2.0), cold, 2.0)
	var puzzle := MirrorPuzzle.new()
	puzzle.name = "Mirrors"
	puzzle.id = "c5_p18"
	puzzle.clue = "C5_P18_CLUE"
	puzzle.next_place = Vector3(61.6, 0.05, 1.4)
	puzzle.lights = [_pool(45.5, 5.0, true, cold), _pool(52.0, 4.6, false, cold), _pool(60.0, 4.8, false, cold), _pool(69.5, 9.2, false, cold)]
	var places := [[47.4, 49.4], [54.0, 57.0], [63.6, 63.6]]
	for i in 3:
		var mirror := WheelMirror.new()
		mirror.name = "Mirror%d" % (i + 1)
		mirror.position = Vector3(places[i][0], 1.33, -0.9)
		mirror.goal_x = places[i][1]
		mirror.turns = i == 2
		mirror.placed.connect(puzzle.on_placed.bind(i))
		add_child(mirror)
		puzzle.mirrors.append(mirror)
		if i < 2:  # Marks on the ground show where the line of light is.
			GreyBox.mesh(self, Vector3(1.2, 0.02, 1.5), Vector3(places[i][1], 0.012, -0.9), cold, 0.35)
	puzzle.shadows = Shadows.new()
	puzzle.shadows.name = "Shadows18"
	puzzle.shadows.from_x = 42.0
	puzzle.shadows.to_x = 78.0
	puzzle.shadows.count = 6
	add_child(puzzle.shadows)
	puzzle.shadows.active = not Game.is_finished("c5_p19")
	add_child(puzzle)
	puzzle.start()
	add_zone(40.0, 82.0, 12.5, 3.2)

	# The bridge.
	GreyBox.solid(self, Vector3(6.4, 0.25, 2.6), Vector3(79.0, 0.0, 0), Color(0.4, 0.3, 0.2))
	GreyBox.barrier(self, Vector3(6, 24, 0.5), Vector3(79, 20, 1.55))
	GreyBox.barrier(self, Vector3(6, 24, 0.5), Vector3(79, 20, -1.55))

	# A small lamp. The Ghost Girl breaks it. The strong lamp still lights the bridge.
	var small := add_lamp(Vector3(67.6, 3.2, -1.4), 1.3, 4.0)
	var glass := GreyBox.mesh(self, Vector3(0.4, 0.4, 0.4), Vector3(67.6, 3.3, -1.9), Style.WARM, 1.5)
	GreyBox.mesh(self, Vector3(0.12, 3.2, 0.12), Vector3(67.6, 1.6, -1.9), IRON)
	if Game.is_marked("attacks", "c5_a12"):
		small.visible = false
		glass.visible = false
	var reflection := Node3D.new()
	reflection.position = Vector3(63.6, 0.0, -0.21)
	GreyBox.mesh(reflection, Vector3(0.24, 0.6, 0.02), Vector3(0, 0.3, 0), Color(0.07, 0.08, 0.12), 0.5)
	GreyBox.mesh(reflection, Vector3(0.26, 0.45, 0.02), Vector3(0, 0.85, 0), Color(0.4, 0.42, 0.48), 0.5)
	GreyBox.mesh(reflection, Vector3(0.28, 0.1, 0.025), Vector3(0, 1.08, 0), Color(0.4, 0.06, 0.07), 0.6)
	var face := GreyBox.mesh(reflection, Vector3(0.2, 0.24, 0.02), Vector3(0, 1.25, 0), Color(0.34, 0.26, 0.22), 0.5)
	var hair := GreyBox.mesh(reflection, Vector3(0.36, 1.0, 0.03), Vector3(0, 0.95, -0.01), Color(0.02, 0.03, 0.04))
	hair.visible = false
	reflection.visible = false
	add_child(reflection)
	get_tree().physics_frame.connect(_follow_reflection.bind(reflection, hair))

	var attack := HorrorAttack.new()
	attack.name = "Attack12"
	attack.id = "c5_a12"
	attack.chapter_number = 5
	attack.size = Vector3(1, 6, 8)
	attack.position.x = 63.7
	attack.needs = "c5_p18"
	attack.from = HorrorAttack.From.AWAY
	attack.ending = HorrorAttack.Ending.DISAPPEARS
	attack.visual = Creatures.ghost_girl()
	attack.warned.connect(func():
		await get_tree().create_timer(0.7, false).timeout
		if is_inside_tree():  # One extra step, and long wet hair.
			hair.visible = true
			face.material_override = GreyBox.material(Color(0.78, 0.86, 0.92), 0.7)
			reflection.create_tween().tween_property(reflection, "position:x", 63.95, 0.6))
	attack.screamed.connect(func(): reflection.visible = false)
	attack.escaped.connect(func():
		await get_tree().create_timer(0.4, false).timeout
		if is_inside_tree():
			Sounds.play(&"click", 3.0)
			small.visible = false
			glass.visible = false)
	add_child(attack)


func _follow_reflection(reflection: Node3D, hair: Node3D) -> void:
	if not is_instance_valid(reflection) or not is_inside_tree() or hair.visible:
		return
	var gap := player.global_position.x - 63.6
	reflection.visible = absf(gap) < 0.6 and not Game.is_marked("attacks", "c5_a12") and Game.is_finished("c5_p18")
	reflection.position.x = 63.6 + gap * 0.5


# --- Puzzle 19 --------------------------------------------------------------------------------------

class SwingPuzzle:
	extends Puzzle
	var swing: GiantSwing
	var lantern: Carryable
	var shadows: Shadows

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED or Game.chapter == null or Game.busy:
			return
		var player := Game.chapter.player
		if player.global_position.x > 98.2 and player.global_position.x < 112.0 and player.is_on_floor() and swing.has_lantern():
			solve()

	func _show_solved() -> void:
		shadows.active = false
		if not swing.has_lantern():
			swing.hang(lantern)


func _giant_swing() -> void:
	var puzzle := SwingPuzzle.new()
	puzzle.name = "Swing"
	puzzle.id = "c5_p19"
	puzzle.clue = "C5_P19_CLUE"
	puzzle.next_place = Vector3(107.5, 0.05, 1.2)
	puzzle.swing = GiantSwing.new()
	puzzle.swing.name = "GiantSwing"
	puzzle.swing.length = 7.5
	puzzle.swing.position = Vector3(SWING_X, 9.7, 0.2)
	puzzle.swing.pushed.connect(func(_good): puzzle.progress())
	add_child(puzzle.swing)
	GreyBox.mesh(self, Vector3(0.4, 0.4, 6.0), Vector3(SWING_X, 9.8, -0.4), IRON, 0.05)

	# The lantern waits on a hook in the wall.
	puzzle.lantern = _lantern("Lantern", Vector3(85.4, 1.15, -1.7))
	GreyBox.solid(self, Vector3(0.8, 0.9, 0.7), Vector3(85.4, 0.9, -1.8), STONE)
	puzzle.shadows = Shadows.new()
	puzzle.shadows.name = "Shadows19"
	puzzle.shadows.from_x = 98.4
	puzzle.shadows.to_x = 111.0
	add_child(puzzle.shadows)
	add_child(puzzle)
	puzzle.start()
	add_zone(82.0, 106.0, 14.5, 3.8)
	add_lamp(Vector3(87.5, 5.0, -1.0), 1.3, 6.0)


func _lantern(title: String, place: Vector3) -> Carryable:
	var lantern := Carryable.new()
	lantern.name = title
	lantern.reach = 0.25
	for axis: String in ["x", "y", "z"]:
		lantern.set("axis_lock_angular_" + axis, true)
	GreyBox.fill(lantern, Vector3(0.28, 0.4, 0.28), Color(1.0, 0.75, 0.35))
	SmallThings.dress(lantern, "Lantern", Vector3(0.28, 0.4, 0.28), Color(1.0, 0.75, 0.35))
	lantern.position = place
	lantern.add_to_group(&"lanterns")
	var light := SafeLight.new()
	light.name = "Light"
	light.radius = 4.2
	light.lantern = true
	lantern.add_child(light)
	add_child(lantern)
	return lantern


# --- Puzzle 20 and Attack 13 ----------------------------------------------------------------------------

class PlayPuzzle:
	extends Puzzle
	var play: CopyGame
	var crowd: Array[Node3D] = []

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.ACTIVE and Game.chapter and play.state == CopyGame.State.WAITING and not Game.busy \
				and Game.is_finished("c5_p19") and Game.chapter.player.control \
				and Game.chapter.player.global_position.x > SQUARES_X - 2.2:
			play.start()

	func _show_solved() -> void:
		play.state = CopyGame.State.DONE
		for i in crowd.size():  # They open the way.
			crowd[i].position.z = -1.9
			crowd[i].position.x = SQUARES_X + 8.6 + i * 0.75


func _copy_game() -> void:
	var puzzle := PlayPuzzle.new()
	puzzle.name = "Play"
	puzzle.id = "c5_p20"
	puzzle.clue = "C5_P20_CLUE"
	puzzle.next_place = Vector3(SQUARES_X + 7.4, 0.05, 0.6)
	puzzle.play = CopyGame.new()
	puzzle.play.name = "CopyGame"
	puzzle.play.position = Vector3(SQUARES_X, 0, 0)
	add_child(puzzle.play)
	friend = puzzle.play.friend
	for i in 6:
		var child := Creatures.child_shadow(0.85 + 0.1 * (i % 3))
		child.position = Vector3(SQUARES_X + 9.6 + 0.35 * (i % 2), 0, -2.0 + i * 0.75)
		add_child(child)
		puzzle.crowd.append(child)
	# They stand in the way until they are calm.
	var wall := StaticBody3D.new()
	wall.name = "Crowd"
	wall.collision_layer = Layers.WORLD
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.6, 12, 5)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	wall.add_child(collider)
	wall.position = Vector3(SQUARES_X + 9.8, 6, 0)
	add_child(wall)
	var open := func():
		if is_instance_valid(wall):
			wall.collision_layer = 0
	puzzle.solved.connect(open)
	if Game.is_finished("c5_p20"):
		open.call()
	puzzle.play.round_done.connect(puzzle.progress)
	puzzle.play.won.connect(func(no_mistake: bool):
		if no_mistake and not Game.is_marked("lights", "c5_gift"):  # A gift from the small shadow.
			add_light("c5_gift", friend.global_position + Vector3(0, 0.9, 0.4))
			var gift: LittleLight = get_child(get_child_count() - 1)
			gift.create_tween().tween_property(gift, "global_position", player.global_position + Vector3(0, 0.9, 0), 0.9)
			await get_tree().create_timer(1.1, false).timeout
		else:
			await get_tree().create_timer(1.1, false).timeout
		if is_inside_tree():
			puzzle.solve())
	add_child(puzzle)
	puzzle.start()
	add_lamp(Vector3(SQUARES_X + 3.7, 6.0, 0.6), 1.0, 8.0, Color(0.55, 0.68, 1.0))
	add_zone(110.5, 124.0, 10.5, 2.9)

	var attack := HorrorAttack.new()
	attack.name = "Attack13"
	attack.id = "c5_a13"
	attack.chapter_number = 5
	attack.size = Vector3(4, 6, 8)
	attack.position.x = SQUARES_X + 7.4
	attack.needs = "c5_p20"
	attack.from = HorrorAttack.From.BEHIND
	attack.warning_seconds = 2.2
	attack.visual = Creatures.scratcher()
	attack.warned.connect(func():
		friend.global_position = Vector3(player.global_position.x + 2.0 * player.facing, 0, -0.6)
		puzzle.play.clap()
		await get_tree().create_timer(1.3, false).timeout
		if is_inside_tree():
			puzzle.play.point(-player.facing))
	add_child(attack)


# --- Puzzle 21 ---------------------------------------------------------------------------------------------

class RadioPuzzle:
	extends Puzzle
	var radio: OldRadio
	var lantern: SafeLight
	var oil := LANTERN_SECONDS
	var last_fire := Vector3(131.0, 0.05, 1.0)
	var _blinking := false

	func _physics_process(delta: float) -> void:
		super(delta)
		var chapter := Game.chapter
		if chapter == null or Game.busy or Loader.busy:
			return
		var here := Game.is_finished("c5_a13") and chapter.player.global_position.x > 124.0
		lantern.on = here and oil > 0.0
		if not here or state == State.SOLVED or not chapter.player.control or _blinking:
			return
		lantern.global_position = chapter.player.global_position + Vector3(-0.3 * chapter.player.facing, 0.5, 0.2)
		oil -= delta
		for x: float in FIRES:
			if absf(chapter.player.global_position.x - x) < 1.6:
				if oil < LANTERN_SECONDS - 4.0:
					Sounds.play(&"page", -8.0)
				oil = LANTERN_SECONDS
				last_fire = Vector3(x, 0.05, 1.0)
		var strength := clampf(oil / 25.0, 0.0, 1.0)
		lantern._light.light_energy = 0.5 + 1.9 * strength
		if oil <= 0.0 and chapter.player.is_on_floor():
			_back_to_fire(chapter)

	## Nothing can be seen now. He finds his way back to the last fire.
	func _back_to_fire(chapter: Chapter) -> void:
		_blinking = true
		await chapter.blink_to(last_fire)
		oil = LANTERN_SECONDS
		_blinking = false

	func _show_solved() -> void:
		radio.is_tuned = true


func _radio_puzzle() -> void:
	var puzzle := RadioPuzzle.new()
	puzzle.name = "Repair"
	puzzle.id = "c5_p21"
	puzzle.clue = "C5_P21_CLUE"
	puzzle.next_place = Vector3(RADIO_X - 0.9, 0.05, 0.3)
	puzzle.lantern = SafeLight.new()
	puzzle.lantern.lantern = true
	puzzle.lantern.radius = 4.0
	puzzle.lantern.on = false
	add_child(puzzle.lantern)
	for x: float in FIRES:
		var fire := Fire.new()
		fire.position = Vector3(x + (1.9 if x == RADIO_X else 0.0), 0, -1.9)
		add_child(fire)
		add_lamp(Vector3(x + (1.9 if x == RADIO_X else 0.0), 1.5, -1.3), 1.5, 4.6, Color(1.0, 0.6, 0.25))

	# The slide. The battery is under it, and a Little Light is at its top.
	GreyBox.solid(self, Vector3(2.0, 0.2, 1.4), Vector3(127.4, 4.2, BACK + 0.75), IRON)
	var slope := GreyBox.mesh(self, Vector3(5.4, 0.12, 1.2), Vector3(130.3, 2.2, BACK + 0.75), Color(0.5, 0.2, 0.18), 0.05)
	slope.rotation.z = -0.82
	var steps := Climbable.new()
	steps.name = "SlideLadder"
	steps.height = 5.1
	steps.depth = 0.2
	steps.top_exit = Vector3(0.9, 4.2, -0.1)
	steps.position = Vector3(125.9, 0, BACK + 0.9)
	add_child(steps)
	for i in 13:  # Also above the floor at the top, for his hands.
		GreyBox.mesh(self, Vector3(0.44, 0.05, 0.05), Vector3(125.9, 0.35 + i * 0.4, BACK + 0.7), IRON, 0.12)
	add_light("c5_slide", Vector3(127.7, 5.1, BACK + 0.8))
	_part("Battery", Vector3(128.2, 0.2, -1.4), Vector3(0.3, 0.36, 0.3), Color(0.75, 0.55, 0.15))
	_part("Speaker", Vector3(143.6, 0.2, -1.2), Vector3(0.42, 0.3, 0.42), Color(0.3, 0.3, 0.34))
	GreyBox.mesh(self, Vector3(4.6, 0.04, 4.6), Vector3(143.6, 0.015, 0), SAND)

	# The climbing frame, with the antenna at its top.
	GreyBox.solid(self, Vector3(2.2, 0.2, 1.4), Vector3(165.4, 4.6, BACK + 0.75), IRON)
	var frame := Climbable.new()
	frame.name = "Frame"
	frame.height = 5.5
	frame.depth = 0.2
	frame.top_exit = Vector3(0.9, 4.6, -0.1)
	frame.position = Vector3(163.8, 0, BACK + 0.9)
	add_child(frame)
	for i in 14:
		GreyBox.mesh(self, Vector3(0.5, 0.05, 0.05), Vector3(163.8, 0.35 + i * 0.4, BACK + 0.7), Color(0.6, 0.3, 0.15), 0.12)
	for x: float in [164.5, 166.4]:
		GreyBox.mesh(self, Vector3(0.1, 4.6, 0.1), Vector3(x, 2.3, BACK + 1.3), IRON)
	_part("Antenna", Vector3(165.9, 4.85, BACK + 0.9), Vector3(0.12, 0.44, 0.12), Color(0.75, 0.78, 0.82))
	# The fence, with the wire on it.
	for i in 9:
		GreyBox.mesh(self, Vector3(0.07, 2.4, 0.07), Vector3(175.0 + i * 0.7, 1.2, -2.1), IRON, 0.05)
	GreyBox.solid(self, Vector3(0.7, 0.8, 0.4), Vector3(178.0, 0.8, -1.8), STONE)
	_part("Wire", Vector3(178.0, 1.0, -1.8), Vector3(0.36, 0.2, 0.36), Color(0.75, 0.35, 0.15))

	GreyBox.solid(self, Vector3(4.4, 0.24, 2.0), Vector3(RADIO_X, 0.24, BACK + 1.0), Color(0.36, 0.27, 0.19))
	puzzle.radio = OldRadio.new()
	puzzle.radio.name = "Radio"
	puzzle.radio.position = Vector3(RADIO_X, 0.24, BACK + 0.6)
	add_child(puzzle.radio)
	for part: String in OldRadio.PARTS:
		if Game.is_marked("seen", "c5_" + part) or Game.is_finished("c5_p21"):
			puzzle.radio.add_part(get_node(part))
	puzzle.radio.part_added.connect(func(part: String):
		puzzle.progress()
		Game.mark("seen", "c5_" + part)
		_keep_part.call_deferred())
	puzzle.radio.tuned.connect(puzzle.solve)
	add_child(puzzle)
	puzzle.start()
	add_zone(124.5, 182.0, 10.5, 2.9)
	add_trigger("c5_scene_8_start", RADIO_X, _scene_8, Vector3(5, 9, 8)).needs = "c5_p21"


## A part in the radio is never lost again. It is saved after his hands are empty.
func _keep_part() -> void:
	await get_tree().physics_frame
	if is_inside_tree() and not Game.busy:
		Game.silent_checkpoint()


func _part(title: String, place: Vector3, size: Vector3, color: Color) -> void:
	var part := Carryable.new()
	part.name = title
	part.reach = 0.24
	for axis: String in ["x", "y", "z"]:
		part.set("axis_lock_angular_" + axis, true)
	GreyBox.fill(part, size, color)
	SmallThings.dress(part, title, size, color, 0.35)
	part.position = place
	add_child(part)


## The small shadow walks in front, and stops at every hole.
func _physics_process(delta: float) -> void:
	if friend == null or not Game.is_finished("c5_a13") or Game.busy:
		return
	var scared := player.shaking > 0.0
	var goal := player.global_position.x + (-0.6 if scared else 2.4) * player.facing
	for hole: Array in [[136.0, 138.0], [146.5, 148.5], [157.5, 159.5], [167.5, 169.5]]:
		if goal > hole[0] - 0.5 and goal < hole[1] + 0.5:
			var before: bool = player.global_position.x < (hole[0] + hole[1]) * 0.5
			goal = hole[0] - 0.5 if before else hole[1] + 0.5
			# It jumps up and down there.
			friend.position.y = absf(sin(Time.get_ticks_msec() * 0.008)) * 0.35
	goal = clampf(goal, 122.0, 181.0)
	var x := friend.global_position.x
	friend.global_position.x = move_toward(x, goal, 5.4 * delta)
	friend.global_position.z = move_toward(friend.global_position.z, -0.5, 2.0 * delta)
	if absf(friend.global_position.x - goal) > 0.05:
		friend.position.y = absf(sin(Time.get_ticks_msec() * 0.012)) * 0.12


# --- Scene 8 --------------------------------------------------------------------------------------------------

func _scene_8() -> void:
	var model := player.model
	var radio: OldRadio = get_node("Radio")
	await story.play("c5_scene_8", [
		{"close": 1.0},
		{"do": func():
			player.facing = 1.0
			Sounds.start_noise(-18.0, &"radio")},
		{"wait": 1.8},
		{"say": "C5_S8_BROTHER", "by": &"tara"},
		{"feel": &"surprise"},
		{"do": func(): model.act = &"look"},  # Both hands on the radio.
		{"feel": &"hopeful", "tears": true},
		{"say": "C5_S8_RADIO", "by": &"tara"},
		{"tv": 0.7, "clarity": 0.65, "time": 4.5, "picture": Memories.running_in_rain()},
		{"feel": &"happy", "tears": true},
		{"say": "C5_S8_SISTER", "by": &"aran"},
		{"feel": &"laugh", "tears": true},
		{"wait": 1.0},  # He laughs once, and the laugh becomes crying.
		{"feel": &"sad", "tears": true},
		{"say": "C5_S8_NEVER", "by": &"tara"},
		{"do": func():
			Sounds.stop_noise()
			Sounds.play(&"click", 2.0)
			radio.burn_out()},
		{"wait": 3.0},
		{"do": func(): model.act = &"kneel"},  # His forehead is on it.
		{"feel": &"sad", "tears": true},
		{"wait": 2.4},
		{"do": func(): model.act = &"face"},  # He wipes his face.
		{"wait": 1.4},
		{"do": func(): model.act = &""},
		{"feel": &"brave"},
		{"say": "C5_S8_ME_TOO", "by": &"aran"},
		{"memory": 25.0},
		{"wait": 2.6},
	])
	if is_inside_tree():
		Sounds.stop_noise()
		await Hud.fade_to_dark(1.4)
		Game.finish_chapter()
