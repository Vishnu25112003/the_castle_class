extends Chapter
## Chapter 10: The control room, in grey. One round room, as big as a stadium.
## Order: S16, A29, P41, P42, A30, P43, S17.
## The meeting 0-24, Fear 24-109, Forgetting 111-153, the last jump 153-167,
## Remembering 167-242.

const BACK := -2.5
const STONE := Color(0.2, 0.21, 0.28)
const METAL := Color(0.4, 0.43, 0.5)
const COLD := Color(0.6, 0.75, 1.0)
const HOT := Color(1.0, 0.4, 0.15)

var jars := JarLights.new()
var kael := Creatures.kael()

var _heart := 0.0


func _start_place() -> Vector3:
	return Vector3(1.5, 0.05, 0.6)


func _build() -> void:
	add_child(jars)
	GreyBox.mesh(self, Vector3(300, 0.2, 10), Vector3(120, -0.6, -7.6), Color(0.05, 0.06, 0.09))
	GreyBox.mesh(self, Vector3(300, 40, 0.2), Vector3(120, 10, -13.0), Color(0.015, 0.02, 0.04), 0.4)
	_floor(-1.0, 196.0)
	_floor(204.0, 246.0)
	_end(-1.3)
	_end(246.3)
	add_child(kael)
	_meeting()
	_ten_skeletons()
	_fear()
	_forgetting()
	_last_jump()
	_remembering()
	_last_light()


func _floor(from: float, to: float) -> void:
	var pieces := maxi(1, ceili((to - from) / 14.0))
	var length := (to - from) / pieces
	for i in pieces:
		GreyBox.solid(self, Vector3(length, 1, 5), Vector3(from + (i + 0.5) * length, 0, 0))
	for z: float in [2.75, BACK - 0.25]:
		GreyBox.barrier(self, Vector3(to - from, 14, 0.5), Vector3((from + to) * 0.5, 14, z))


func _end(x: float) -> void:
	GreyBox.solid(self, Vector3(0.6, 9, 5), Vector3(x, 9, 0), STONE)


func _noise(x: float, closed := true) -> NoiseWall:
	var wall := NoiseWall.new()
	wall.closed = closed
	wall.position.x = x
	add_child(wall)
	return wall


## The deep sound of the machine, like a heart.
func _process(delta: float) -> void:
	# The full tune plays through the final fight, and stops before the last attack.
	if Game.is_finished("c10_a29") and not Game.is_finished("c10_p43"):
		if not Sounds.silent and not Sounds.music_is_playing() and not Game.busy and not Loader.busy:
			Sounds.play_music(Sounds.stream(&"song_fight"), -13.0)
	_heart += delta
	if _heart > 2.2 and not Game.busy and not Loader.busy and not Game.is_finished("c10_p43"):
		_heart = 0.0
		Sounds.play(&"thump", -13.0)


# --- Scene 16 and Attack 29 -----------------------------------------------------------------------

const MEET := 7.0
var skeletons: Array[Node3D] = []
var _tenth := 0.0


func _tv_eyes() -> void:
	kael.get_node("Glasses").visible = false
	if kael.has_node("Eyes"):
		return
	var eyes := Node3D.new()
	eyes.name = "Eyes"
	eyes.position = Vector3(0, 2.18, 0.17)
	kael.add_child(eyes)
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(eyes, Vector3(0.12, 0.09, 0.02), Vector3(side * 0.08, 0, 0), Color.WHITE).material_override = NoiseWall.noise_look()


func _look_at(who: float) -> void:
	create_tween().tween_property(camera, "h_offset", (kael.position.x - player.global_position.x) * who, 0.9).set_trans(Tween.TRANS_SINE)


func _meeting() -> void:
	add_zone(-1.0, 24.0, 10.0, 2.6)
	add_lamp(Vector3(4.0, 4.2, 0.6), 1.2, 7.0)
	add_lamp(Vector3(14.0, 4.6, 0.4), 1.4, 8.0, COLD)
	add_lamp(Vector3(MEET + 5.0, 2.6, 2.4), 1.0, 4.0, Color(1.0, 0.85, 0.7))  # On his face.
	var met := Game.is_marked("seen", "c10_scene_16")
	kael.position = Vector3(MEET + 5.5, 0, 0.2)
	if met:
		_tv_eyes()
		_kael_leaves()
	add_trigger("c10_scene_16_start", MEET, _scene_16)


func _kael_leaves() -> void:
	kael.position = Vector3(238.0, 0, -1.2)


func _scene_16() -> void:
	player.facing = 1.0
	await story.play("c10_scene_16", [
		{"close": 0.55},
		{"feel": &"sad"},
		{"do": _look_at.bind(1.0)},
		{"say": "C10_S16_DIES", "by": &"kael", "pause": 1.6},
		{"do": func(): get_tree().call_group(&"face_kael", &"tremble", 1.8)},  # His lips shake.
		{"wait": 1.0},
		{"do": _look_at.bind(0.0)},
		{"say": "C10_S16_ALIVE", "by": &"aran", "pause": 1.4},
		{"do": _look_at.bind(1.0)},
		{"say": "C10_S16_SON", "by": &"kael", "pause": 1.4},
		{"do": _look_at.bind(0.0)},
		{"say": "C10_S16_DELETE", "by": &"aran", "pause": 1.4},
		{"do": _look_at.bind(1.0)},
		{"wait": 1.0},
		{"feel": &"sad", "of": &"kael"},  # An old, tired man, for two seconds.
		{"wait": 2.2},
		{"feel": &"calm", "of": &"kael"},
		{"wait": 0.6},
		{"do": func():
			_tv_eyes()
			Sounds.play(&"buzz")},
		{"wait": 2.0},
	])
	if not is_inside_tree():
		return
	camera.create_tween().tween_property(camera, "h_offset", 0.0, 0.6)
	Sounds.play(&"hush")
	_kael_leaves()
	_show_skeletons()


func _show_skeletons() -> void:
	if not skeletons.is_empty() or Game.is_finished("c10_a29"):
		return
	for i in 10:
		var angle := TAU * (i + 0.5) / 10.0
		var bones := Creatures.bone_man()
		bones.set_meta("offset", Vector3(cos(angle) * 5.2, 1.5, sin(angle) * 2.6 - 0.4))
		add_child(bones)
		skeletons.append(bones)
	Sounds.play(&"creak")


## Each one copies Aran. When he stops, nine of them stop.
func _copy(delta: float) -> void:
	if skeletons.is_empty():
		return
	var moving := absf(player.velocity.x) > 0.4
	_tenth = 0.0 if moving else _tenth + delta
	for i in skeletons.size():
		var bones := skeletons[i]
		var goal: Vector3 = bones.get_meta("offset") + Vector3(player.global_position.x, maxf(0.0, player.global_position.y) * 0.8, 0)
		if i == 4 and not moving:  # The tenth, behind him, comes nearer.
			goal.x += minf(_tenth * 1.1, 3.0)
		bones.global_position = goal if bones.global_position.length() < 0.1 else bones.global_position.lerp(goal, 1.0 - exp(-14.0 * delta))
		bones.rotation.y = 0.0 if player.facing > 0.0 else PI
		var step := sin(Time.get_ticks_msec() * 0.012 + i) * 0.5 if moving or i == 4 else 0.0
		bones.get_node("ArmL").rotation.z = -0.9 + step
		bones.get_node("ArmR").rotation.z = -0.9 - step
	if (moving or _tenth < 3.0) and Engine.get_physics_frames() % 21 == 0:
		Sounds.play(&"click", -12.0 if moving else -6.0)


func _physics_process(delta: float) -> void:
	_copy(delta)


func _attack(attack: HorrorAttack, number_of: int, x: float, needs: String) -> void:
	attack.name = "Attack%d" % number_of
	attack.id = "c10_a%d" % number_of
	attack.chapter_number = 10
	attack.size = Vector3(1, 6, 8)
	attack.position = Vector3(x, 0, 0)
	attack.needs = needs
	add_child(attack)


func _ten_skeletons() -> void:
	if Game.is_marked("seen", "c10_scene_16"):
		_show_skeletons()
	var attack := HorrorAttack.new()
	attack.from = HorrorAttack.From.BEHIND
	attack.ending = HorrorAttack.Ending.BREAKS
	attack.warning_seconds = 2.6
	attack.visual = Creatures.bone_man()
	_attack(attack, 29, 14.0, "")
	attack.screamed.connect(func(): skeletons[4].visible = false)
	attack.escaped.connect(func():
		Sounds.play(&"click", 4.0)
		for bones in skeletons:
			SmallThings.break_apart(self, bones.global_position, 0.0, "bone", 10)
			bones.queue_free()
		skeletons.clear())


# --- Puzzle 41: Fear ------------------------------------------------------------------------------------

## The Watcher's open eye. It sees every movement outside the chalk cloud.
class OpenEye:
	extends Node3D
	const FROM := 48.0
	const TO := 62.0
	const WIDE := 2.3
	const SPEED := 1.9
	var active := false:
		set(value):
			active = value
			visible = value
	var cloud_x := 0.0
	var cloud := -1.0
	var duster: Usable
	var _seen := 0.0
	var _puff := CPUParticles3D.new()

	func _ready() -> void:
		var eye := Creatures.watcher()
		eye.position = Vector3(65.0, 6.0, -3.6)
		add_child(eye)
		for i in 3:
			var light := SpotLight3D.new()
			light.position = Vector3(50.3 + i * 4.7, 9.0, 0.5)
			light.rotation.x = -PI * 0.5
			light.spot_range = 13.0
			light.spot_angle = 17.0
			light.spot_attenuation = 0.4
			light.light_energy = 4.0
			light.light_color = Color(0.9, 0.95, 1.0)
			add_child(light)
		_puff.amount = 60
		_puff.lifetime = 2.2
		_puff.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		_puff.emission_box_extents = Vector3(1.7, 1.1, 1.6)
		_puff.gravity = Vector3.ZERO
		_puff.initial_velocity_max = 0.3
		var quad := QuadMesh.new()
		quad.size = Vector2(1.7, 1.7)
		var chalk := StandardMaterial3D.new()
		chalk.albedo_color = Color(0.85, 0.87, 0.9, 0.1)
		chalk.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		chalk.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		chalk.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		var soft := GradientTexture2D.new()
		soft.fill = GradientTexture2D.FILL_RADIAL
		soft.fill_from = Vector2(0.5, 0.5)
		soft.fill_to = Vector2(1.0, 0.5)
		soft.gradient = Gradient.new()
		soft.gradient.set_color(0, Color.WHITE)
		soft.gradient.set_color(1, Color(1, 1, 1, 0))
		chalk.albedo_texture = soft
		quad.material = chalk
		_puff.mesh = quad
		_puff.emitting = false
		add_child(_puff)
		active = active

	func hit() -> void:
		if cloud >= 0.0 or not active:
			return
		cloud = 0.0
		cloud_x = 47.0
		duster.set_enabled(false)
		Sounds.play(&"thump", -4.0)

	func _physics_process(delta: float) -> void:
		if not active or Game.chapter == null or Game.busy or Loader.busy:
			return
		if cloud >= 0.0:  # It waits a moment, then the wind takes it slowly along.
			cloud += delta
			if cloud > 1.6:
				cloud_x += SPEED * delta
			if cloud_x > TO + 1.5:
				cloud = -1.0
				duster.set_enabled(true)  # He can always try again.
		_puff.emitting = cloud >= 0.0
		_puff.global_position = Vector3(cloud_x, 1.2, 0.3)
		var player := Game.chapter.player
		var x := player.global_position.x
		var inside := cloud >= 0.0 and absf(x - cloud_x) < WIDE
		var moves := Vector2(player.velocity.x, player.velocity.z).length() > 0.5 or absf(player.velocity.y) > 1.5
		_seen = _seen + delta if x > FROM and x < TO and moves and not inside and player.control else 0.0
		if _seen > 0.35:
			_seen = 0.0
			Sounds.play(&"thump", 4.0)
			Game.caught()


## The children's shadows. They come nearer while he moves or uses light.
class OldFriends:
	extends Node3D
	const STILL := 2.0
	const SPEED := 1.5
	var active := false
	var still := 0.0
	var jumps := 0
	var children: Array[Node3D] = []
	var done: Callable
	var _spot := 0.0
	var _floor := true

	func _ready() -> void:
		for i in 6:
			var child := Creatures.child_shadow(1.0 + 0.1 * (i % 3))
			child.position = Vector3(97.0 + i * 2.1, 0, -1.3 + 0.8 * (i % 3))
			add_child(child)
			children.append(child)

	func remembers() -> bool:
		return still >= STILL

	func _physics_process(delta: float) -> void:
		if not active or Game.chapter == null or Game.busy or Loader.busy or Game.chapter.story.playing:
			return
		var player := Game.chapter.player
		var here := player.global_position
		if here.x < 89.5:
			return
		var landed := player.is_on_floor() and not _floor
		_floor = player.is_on_floor()
		var walks := Vector2(player.velocity.x, player.velocity.z).length() > 0.5
		if player.torch.is_on or walks and (not remembers() or absf(here.x - _spot) > 1.2):
			still = 0.0
			jumps = 0
		elif not remembers():
			still += delta
			_spot = here.x
			if remembers():
				Sounds.play(&"laugh", -8.0)
		if remembers() and landed:
			jumps += 1
			Sounds.play(&"clap")
			for child in children:
				var tween := child.create_tween()
				tween.tween_property(child, "position:y", 0.8, 0.18)
				tween.tween_property(child, "position:y", 0.0, 0.18)
			if jumps == 3:
				active = false
				done.call()
				return
		for child in children:
			child.get_node("Head").rotation.z = 0.35 if remembers() else 0.0
			if still > 0.25:
				continue
			child.global_position = child.global_position.move_toward(Vector3(here.x, 0, here.z), SPEED * delta)
			if absf(child.global_position.x - here.x) < 0.5 and player.control:
				Game.caught()
				return

	func run_away() -> void:
		Sounds.play(&"whispers", 0.0)
		for child in children:
			child.create_tween().tween_property(child, "position:x", child.position.x + 26.0, 1.8).set_ease(Tween.EASE_IN)


class FearPuzzle:
	extends Puzzle
	const ENDS := [46.0, 64.0]
	var step := 0
	var keeper: JarKeeper
	var eye: OpenEye
	var warden: RunningWarden
	var friends: OldFriends
	var door: NoiseWall
	var behind: NoiseWall
	var _wait := 0.0

	func setup() -> void:
		for i in 3:
			step += int(Game.is_marked("seen", "c10_fear_%d" % (i + 1)))
		_show_step()

	func _show_step() -> void:
		var open := state != State.SOLVED
		keeper.active = step == 0 and open
		eye.active = step == 1 and open
		friends.active = step == 3 and open
		friends.visible = step == 3 and open
		door.closed = step < 3 and open
		behind.closed = false
		_wait = 0.0

	func next() -> void:
		step += 1
		Game.mark("seen", "c10_fear_%d" % step)
		Sounds.play(&"solved", -10.0)
		progress()
		_show_step()
		Game.silent_checkpoint()

	func _physics_process(delta: float) -> void:
		super(delta)
		if Game.chapter == null or Game.busy or Loader.busy or state == State.SOLVED or not Game.is_finished("c10_a29"):
			return
		start()
		var player := Game.chapter.player
		if step < 2:
			if player.global_position.x > ENDS[step] and player.is_on_floor():
				next()
		elif step == 2 and not warden.running and player.global_position.x > 69.5 and door.closed and _wait >= 0.0:
			behind.closed = true
			if _wait == 0.0:
				for i in 3:
					get_tree().create_timer(i * 0.4, false).timeout.connect(func(): Sounds.play(&"step", -4.0 + 3.0 * i))
			_wait += delta
			if _wait > 1.2:
				_wait = -1.0
				warden.run(Vector3(62.0, 0, 0.8))

	func remembered() -> void:
		progress()
		friends.run_away()
		await get_tree().create_timer(1.8, false).timeout
		if is_inside_tree() and not Game.busy:
			solve()

	func _show_solved() -> void:
		step = 3
		_show_step()


func _fear() -> void:
	# 1: The Librarian and the shelf of empty jars.
	add_zone(24.0, 66.0, 11.0, 2.9)
	add_lamp(Vector3(30.0, 4.6, 0.4), 1.5, 8.0)
	add_lamp(Vector3(42.0, 4.6, 0.4), 1.1, 7.0, COLD)
	var keeper := JarKeeper.new()
	keeper.name = "Keeper"
	keeper.position = Vector3(38.0, 0, -0.2)
	keeper.from_x = 26.0
	keeper.to_x = 43.0
	var shelf := Node3D.new()
	shelf.position = Vector3(28.4, 0, -1.7)
	add_child(shelf)
	for y: float in [0.1, 1.1, 2.1, 3.1]:
		GreyBox.mesh(shelf, Vector3(1.8, 0.08, 0.8), Vector3(0, y, 0), METAL, 0.08)
	for side: float in [-0.9, 0.9]:
		GreyBox.mesh(shelf, Vector3(0.08, 3.4, 0.8), Vector3(side, 1.7, 0), METAL, 0.08)
	var standing: Array[Node3D] = []
	for i in 6:
		standing.append(GreyBox.mesh(shelf, Vector3(0.36, 0.55, 0.36), Vector3(-0.5 + 0.5 * (i % 3), 1.45 + floorf(i / 3.0), 0), COLD, 0.12))
	for i in 5:
		var jar := Node3D.new()
		GreyBox.mesh(jar, Vector3(0.55, 0.36, 0.36), Vector3.ZERO, COLD, 0.25)
		jar.visible = false
		add_child(jar)
		keeper.jars.append(jar)
	keeper.shelf_x = 28.4
	add_child(keeper)
	var push := Usable.new()
	push.name = "JarShelf"
	push.position = Vector3(28.0, 0, -0.6)
	push.size = Vector3(1.8, 1.8, 2.4)
	add_child(push)
	push.used.connect(func():
		push.set_enabled(false)
		shelf.create_tween().tween_property(shelf, "rotation:z", -1.35, 0.45).set_ease(Tween.EASE_IN)
		Sounds.play(&"glass", 4.0)
		for jar in standing:
			jar.visible = false
		for i in keeper.jars.size():
			keeper.jars[i].visible = true
			keeper.jars[i].position = Vector3(30.2 + i * 0.9, 0.2, -1.2 + 0.5 * (i % 4))
		keeper.jars_fell())
	keeper.tidy.connect(func():
		shelf.create_tween().tween_property(shelf, "rotation:z", 0.0, 0.5)
		for jar in standing:
			jar.visible = true
		push.set_enabled(true))

	# 2: The Watcher and the chalk duster.
	var eye := OpenEye.new()
	eye.name = "OpenEye"
	eye.duster = Usable.new()
	eye.duster.name = "Duster"
	eye.duster.position = Vector3(46.6, 0, -0.4)
	add_child(eye.duster)
	GreyBox.mesh(self, Vector3(0.9, 1.0, 0.7), Vector3(46.6, 0.5, -1.7), METAL)
	GreyBox.mesh(self, Vector3(0.6, 0.28, 0.36), Vector3(46.6, 1.15, -1.6), Color(0.9, 0.9, 0.85), 0.35)
	eye.duster.used.connect(eye.hit)
	add_child(eye)

	# 3: The Warden and the two pillars.
	add_zone(66.0, 89.0, 12.5, 3.8)
	add_lamp(Vector3(78.0, 5.0, 0.6), 1.6, 10.0)
	var warden := RunningWarden.new()
	warden.name = "RunningWarden"
	for x: float in [75.0, 82.0]:
		warden.pillars.append(Vector3(x, 0, 0))
		GreyBox.solid(self, Vector3(0.9, 7, 0.9), Vector3(x, 7, 0), STONE)
	add_child(warden)

	# 4: The Shadows.
	add_zone(89.0, 111.0, 11.0, 2.7)
	add_lamp(Vector3(99.0, 6.0, -2.0), 0.6, 9.0, COLD)
	var friends := OldFriends.new()
	friends.name = "OldFriends"
	add_child(friends)
	_noise(109.5)

	var puzzle := FearPuzzle.new()
	puzzle.name = "Fear"
	puzzle.id = "c10_p41"
	puzzle.clue = "C10_P41_CLUE"
	puzzle.next_place = Vector3(113.0, 0.05, 0.6)
	puzzle.keeper = keeper
	puzzle.eye = eye
	puzzle.warden = warden
	puzzle.friends = friends
	puzzle.door = _noise(89.0)
	puzzle.behind = _noise(66.0, false)
	friends.done = puzzle.remembered
	warden.fell_down.connect(puzzle.next)
	add_child(puzzle)
	puzzle.setup()


# --- Puzzle 42: Forgetting ----------------------------------------------------------------------------------

## A heavy box of jars across the whole way. At its place the floor takes it down.
class JarBox:
	extends PushBlock
	var goal_x := 0.0
	var is_down := false

	func _ready() -> void:
		super()
		GreyBox.fill(self, Vector3(1.4, 2.2, 4.6), Color(0.3, 0.32, 0.38))
		for i in 3:
			SmallThings.jar(self, Vector3(0, 1.38, -1.4 + i * 1.4), Vector3(0.36, 0.55, 0.36), Color(1.0, 0.86, 0.6), 1.6)

	func can_move(motion: Vector3) -> bool:
		if is_down or motion.x < 0.0:
			return false
		if global_position.x >= goal_x:
			go_down()
			return false
		return super(motion)

	func go_down() -> void:
		if is_down:
			return
		is_down = true
		collision_layer = 0
		collision_mask = 0
		set_physics_process(false)
		create_tween().tween_property(self, "position:y", -2.4, 0.9)
		Sounds.play(&"creak")


class ForgetPuzzle:
	extends Puzzle
	const RACKS := [115.0, 119.0, 123.0, 127.0, 131.6, 135.5, 139.0, 143.5, 149.0]
	const FROM := 109.0
	const TO := 153.0
	const SWEEP := 7.5
	const PAUSE := 5.5
	const FALL := [2.0, 5.0, 8.0, 11.0]
	var places: Array[float] = []  ## The radio, the bird and the paper.
	var light := SpotLight3D.new()
	var box: JarBox
	var beam_x := TO
	var sweeping := false
	var _time := 0.0
	var _way := -1.0
	var _lost := 0

	func _ready() -> void:
		light.light_energy = 12.0
		light.light_color = Color(0.75, 0.85, 1.0)
		light.spot_range = 13.0
		light.spot_angle = 11.0
		light.spot_attenuation = 0.4
		light.rotation.x = -PI * 0.5
		light.visible = false
		add_child(light)

	func found() -> int:
		for i in 3:
			if not Game.is_marked("seen", "c10_thing_%d" % (i + 1)):
				return i
		return 3

	func is_hidden(player: Player) -> bool:
		return player.crouching and RACKS.any(func(x: float): return absf(x - player.global_position.x) < 1.2)

	func _physics_process(delta: float) -> void:
		super(delta)
		if Game.chapter == null or state == State.SOLVED or not Game.is_finished("c10_p41"):
			return
		start()
		var player := Game.chapter.player
		var now := found()
		if Game.is_marked("seen", "c10_forgot"):
			_lost = 3
		player.set_ability(&"run", _lost < 1 or now >= 3)
		player.set_ability(&"jump", _lost < 2 or now >= 2)
		player.set_ability(&"climb", _lost < 2 or now >= 2)
		player.set_ability(&"push", _lost < 3 or now >= 1)
		if Game.busy or Loader.busy or Game.chapter.story.playing:
			return
		_time += delta
		if not Game.is_marked("seen", "c10_forgot"):
			_forget()
			return
		if now < 3:  # The watch did not forget.
			var gap := absf(player.global_position.x - places[now])
			player.watch.strength = maxf(player.watch.strength, clampf(1.0 - gap / 26.0, 0.08, 1.0))
		_sweep(player, delta)

	## 100, 80, 50, 10: Mr. Kael turns the machine to full power.
	func _forget() -> void:
		if _lost < 3 and _time > FALL[_lost]:
			_lost += 1
			Game.remember([80.0, 50.0, 10.0][_lost - 1], true)
			Sounds.play(&"buzz", 2.0)
			Game.chapter.player.shake()
		elif _lost == 3 and _time > FALL[3]:
			Game.forget_name(&"aran")
			Game.mark("seen", "c10_forgot")
			Hud.show_memory(10.0)
			_time = 0.0
			Game.silent_checkpoint()

	func _sweep(player: Player, delta: float) -> void:
		light.visible = sweeping
		if not sweeping:
			if _time > PAUSE - 1.6 and fmod(_time, 0.5) < delta:
				Sounds.play(&"buzz", -4.0)
			if _time > PAUSE:
				_time = 0.0
				sweeping = true
				_way = -_way
				beam_x = FROM if _way > 0.0 else TO
			return
		beam_x += _way * SWEEP * delta
		light.global_position = Vector3(beam_x, 9.0, 0.3)
		if beam_x < FROM or beam_x > TO:
			sweeping = false
			_time = 0.0
		elif absf(beam_x - player.global_position.x) < 1.5 and player.control and not is_hidden(player):
			Sounds.play(&"thump", 4.0)
			Game.caught()

	func remember(number: int) -> void:
		if state != State.ACTIVE or found() != number or not Game.is_marked("seen", "c10_forgot"):
			return
		Game.mark("seen", "c10_thing_%d" % (number + 1))
		progress()
		Sounds.play(&"solved", -6.0)
		if number < 2:
			Game.remember([10.0, 50.0][number])
			Game.silent_checkpoint()

	func _show_solved() -> void:
		light.visible = false
		if Game.chapter and Game.chapter.player:
			for ability: StringName in [&"run", &"jump", &"climb", &"push"]:
				Game.chapter.player.set_ability(ability, true)
		if box:
			box.go_down()


func _forgetting() -> void:
	add_zone(111.0, 153.0, 10.5, 2.6)
	var puzzle := ForgetPuzzle.new()
	puzzle.name = "Forget"
	puzzle.id = "c10_p42"
	puzzle.clue = "C10_P42_CLUE"
	puzzle.next_place = Vector3(155.6, 0.05, 0.6)
	puzzle.places = [125.0, 134.0, 146.0]
	for x: float in ForgetPuzzle.RACKS:  # Low racks of jars, just high enough to hide behind.
		for side: float in [-0.75, 0.75]:
			GreyBox.mesh(self, Vector3(0.1, 1.1, 0.6), Vector3(x + side, 0.55, BACK + 0.4), METAL)
		GreyBox.mesh(self, Vector3(1.7, 0.08, 1.6), Vector3(x, 1.15, BACK + 0.8), METAL, 0.05)
		var jars := Node3D.new()
		add_child(jars)
		for i in 3:
			SmallThings.jar(jars, Vector3(x - 0.5 + 0.5 * i, 1.47, BACK + 0.8), Vector3(0.36, 0.55, 0.36), Color(1.0, 0.86, 0.6), 1.3)
		Joiner.join(jars)
		GreyBox.mesh(self, Vector3(1.9, 0.015, 3.6), Vector3(x, 0.01, 0.4), Color(0.1, 0.13, 0.22), 0.25)
	var radio := OldRadio.new()  # Only its shape. It already burned out.
	radio.position = Vector3(125.0, 0.6, BACK + 0.6)
	radio.scale = Vector3.ONE * 0.6
	add_child(radio)
	for area in radio.find_children("*", "Area3D", true, false):
		area.collision_layer = 0
	GreyBox.mesh(self, Vector3(1.4, 0.6, 0.8), Vector3(125.0, 0.3, BACK + 0.6), STONE)
	_thing("Radio", 125.0, puzzle.remember.bind(0))
	var box := JarBox.new()
	box.name = "JarBox"
	box.goal_x = 131.4
	box.position = Vector3(129.2, 1.12, 0)
	add_child(box)
	puzzle.box = box
	for side: float in [-0.2, 0.2]:  # The paper bird.
		GreyBox.mesh(self, Vector3(0.42, 0.03, 0.3), Vector3(134.0 + side, 1.0, BACK + 0.6), Color(0.95, 0.95, 0.9), 0.5).rotation.z = side * 3.0
	GreyBox.mesh(self, Vector3(1.0, 0.8, 0.8), Vector3(134.0, 0.4, BACK + 0.6), STONE)
	_thing("PaperBird", 134.0, puzzle.remember.bind(1))
	GreyBox.solid(self, Vector3(1.6, 1.15, 5), Vector3(141.2, 1.15, 0), STONE)
	SmallThings.table(self, Vector3(146.0, 0.9, BACK + 0.55), 1.5, 0.9)
	GreyBox.mesh(self, Vector3(2.8, 1.9, 0.04), Vector3(146.0, 2.1, BACK + 0.1), Color(0.8, 0.78, 0.7), 0.2)
	var question := Label3D.new()
	question.text = "C10_EXAM"
	question.font_size = 50
	question.pixel_size = 0.005
	question.modulate = Color(0.1, 0.1, 0.14)
	question.outline_size = 0
	question.position = Vector3(146.0, 2.7, BACK + 0.14)
	add_child(question)
	var lock := WheelLock.new()
	lock.name = "NameLock"
	lock.answer = "ARAN"
	lock.signs = "ELRANDIMOST"
	lock.position = Vector3(146.0, 1.75, BACK + 0.35)
	add_child(lock)
	lock.opened.connect(func():
		puzzle.remember(2)
		Game.learn_name(&"aran")
		Game.remember(100.0)
		await story.play("c10_every_time", [
				{"close": 0.5},
				{"do": func():
					player.model.act = &"write"
					Sounds.play(&"scratch", -8.0)},
				{"wait": 1.3},
				{"do": func(): player.model.act = &""},
				{"say": "C10_EVERY_TIME", "by": &"aran", "pause": 0.8}, {"wait": 0.6}])
		if is_inside_tree():
			puzzle.solve())
	if Game.is_finished("c10_p42"):
		lock.show_open()
	for x: float in [125.0, 134.0, 146.0]:
		add_lamp(Vector3(x, 2.8, -0.8), 0.7, 3.8)
	add_lamp(Vector3(128.4, 3.6, 1.6), 0.8, 4.2, COLD)
	add_child(puzzle)


func _thing(what: String, x: float, action: Callable) -> void:
	var thing := Usable.new()
	thing.name = what
	thing.position = Vector3(x, 0, -0.8)
	thing.used.connect(action)
	add_child(thing)


# --- Attack 30 and the small scare --------------------------------------------------------------------------------

const NOISE_X := 153.3


func _last_jump() -> void:
	add_zone(153.0, 167.0, 10.0, 2.6)
	_noise(NOISE_X)
	add_lamp(Vector3(161.0, 4.6, 0.6), 1.3, 8.0, COLD)
	var attack := LastJump.new()
	attack.visual = Creatures.scratcher()
	attack.warning_seconds = 4.0
	attack.wall_x = NOISE_X
	_attack(attack, 30, 159.6, "c10_p42")
	attack.warned.connect(func():  # It walks around him slowly. It does not hide.
		var beast := Creatures.scratcher()
		add_child(beast)
		var middle := player.global_position
		var tween := beast.create_tween()
		tween.tween_method(func(angle: float):
			beast.global_position = middle + Vector3(cos(angle) * 5.0, 1.3, sin(angle) * 2.2 - 1.0)
			beast.rotation.y = -angle + PI, 0.4, -PI, 3.9)
		tween.tween_callback(beast.queue_free))
	var scare := add_trigger("c10_scare", 169.0, jars.go_out)
	scare.needs = "c10_a30"


# --- Puzzle 43: Remembering --------------------------------------------------------------------------------------------

const HOLE := Vector2(196.0, 204.0)
const WALL_X := 231.0


class RememberPuzzle:
	extends Puzzle
	const NAMES := ["nila", "ravi", "leela", "sam"]
	const HEAT_SECONDS := 11.0
	const HOLD_SECONDS := 10.0
	var waves: NoiseWaves
	var mirror: WheelMirror
	var wall: NoiseWall
	var show: Callable
	var wall_breaks: Callable
	var heat := 1  ## 1: the heat is on the bridge. -1: it is on Ravi's jar.
	var held := -1.0  ## Seconds that the Little Lights still hold Mr. Kael.
	var _heat_left := 0.0

	func joined() -> int:
		var count := 0
		for friend: String in NAMES:
			count += int(Game.is_marked("seen", "c10_jar_" + friend))
		return count

	func join(friend: String) -> void:
		if state != State.ACTIVE or Game.is_marked("seen", "c10_jar_" + friend):
			return
		Game.mark("seen", "c10_jar_" + friend)
		Sounds.play(&"solved", -8.0)
		progress()
		show.call()
		Game.silent_checkpoint()

	func send() -> void:
		if state == State.ACTIVE and heat == 1:
			heat = -1
			_heat_left = HEAT_SECONDS
			Sounds.play(&"creak", -4.0)
			progress()
			show.call()

	func _physics_process(delta: float) -> void:
		super(delta)
		if Game.chapter == null or state == State.SOLVED or not Game.is_finished("c10_a30"):
			return
		start()
		var player := Game.chapter.player
		waves.active = held < 0.0 and player.global_position.x > 168.0
		if Game.busy or Loader.busy or Game.chapter.story.playing:
			return
		if heat == -1:
			var before := _heat_left
			_heat_left -= delta
			if _heat_left < 3.0 and floori(_heat_left * 2.0) != floori(before * 2.0):
				Sounds.play(&"buzz", -3.0)  # Mr. Kael is sending the heat back.
			if _heat_left <= 0.0:
				heat = 1
				Sounds.play(&"bubbles")
				show.call()
		if held >= 0.0:
			held -= delta
			if held < 0.0:
				Sounds.play(&"buzz", 4.0)
				Game.caught()
		elif wall.closed and mirror.is_placed and joined() == 4:
			held = HOLD_SECONDS + 0.6 * Game.now["lights"].size()
			wall.closed = false
			wall_breaks.call()

	func _show_solved() -> void:
		waves.active = false
		wall.closed = false


var _wires := {}


func _remembering() -> void:
	add_zone(167.0, 214.0, 11.0, 2.8)
	add_zone(214.0, 223.0, 12.5, 3.4)
	add_zone(223.0, 247.0, 11.5, 2.8)
	for x: float in [172.6, 180.6, 191.0, 209.0, 220.0, 229.0]:
		add_lamp(Vector3(x, 4.6, 0.6), 1.2, 7.5, COLD if x < 200.0 else Color(1.0, 0.8, 0.55))
	var waves := NoiseWaves.new()
	waves.name = "Waves"
	waves.open = [Vector2(168.5, 194.0), Vector2(223.0, 230.5)]
	waves.shelters = [170.0, 174.2, 178.7, 183.2, 187.6, 192.0, 226.5]
	add_child(waves)
	for x: float in waves.shelters.slice(0, 6):
		GreyBox.solid(self, Vector3(1.3, 4.5, 0.8), Vector3(x, 4.5, BACK + 0.4), METAL)
	var puzzle := RememberPuzzle.new()
	puzzle.name = "Remember"
	puzzle.id = "c10_p43"
	puzzle.clue = "C10_P43_CLUE"
	puzzle.next_place = Vector3(238.5, 0.05, 0.6)
	puzzle.waves = waves
	puzzle.wall = _noise(WALL_X)

	# Nila: behind moving doors.
	var doors := BellDoors.new()
	doors.name = "JarDoors"
	doors.every = 16.0
	doors.deep = 3.0
	for x: float in [172.1, 176.45, 180.95]:
		doors.places.append(Vector3(x, 0, BACK + 0.06))
	add_child(doors)
	doors.chosen.connect(func(right: bool):
		if right:
			puzzle.join("nila")
		else:
			Sounds.play(&"thump")
			doors.ring())
	_wire("nila", Vector3(176.45, 5.2, BACK + 0.1))

	# Ravi: in ice. The lever sends the heat there, and the bridge freezes.
	_wire("ravi", Vector3(190.0, 1.2, BACK + 0.6))
	var ice := GreyBox.solid(self, Vector3(1.5, 2.2, 1.5), Vector3(190.0, 2.2, BACK + 0.75), Color(0.55, 0.75, 1.0, 0.5))
	ice.get_child(1).material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_thing("JarRavi", 190.0, func():
		if puzzle.heat == -1:
			puzzle.join("ravi")
		else:
			Sounds.play(&"click"))
	var lamps: Array[MeshInstance3D] = []
	for x: float in [185.4, 206.0]:
		_thing("Lever%d" % (lamps.size() + 1), x, puzzle.send)
		SmallThings.power_box(self, Vector3(x, 0, BACK + 0.6), Vector3(0.9, 1.3, 0.7))
		lamps.append(Face.ball(self, Vector3(0.34, 0.34, 0.34), Vector3(x, 1.42, BACK + 0.6), COLD, 1.0))
	var length := HOLE.y - HOLE.x
	GreyBox.mesh(self, Vector3(length, 0.1, 5), Vector3((HOLE.x + HOLE.y) * 0.5, -1.2, 0), Color(0.05, 0.1, 0.2), 0.3)
	var bridge := GreyBox.solid(self, Vector3(length, 0.35, 5), Vector3((HOLE.x + HOLE.y) * 0.5, 0, 0), Color(0.6, 0.8, 1.0))
	for edge: float in [HOLE.x, HOLE.y]:
		GreyBox.hole_edge(self, edge, 0.0, 5.0)
	for z: float in [2.75, BACK - 0.25]:
		GreyBox.barrier(self, Vector3(length, 14, 0.5), Vector3((HOLE.x + HOLE.y) * 0.5, 14, z))

	# Leela: across the frozen bridge.
	_wire("leela", Vector3(208.2, 1.2, BACK + 0.6))
	_thing("JarLeela", 208.2, puzzle.join.bind("leela"))

	# Sam: high up. Three empty jars are the weight.
	_wire("sam", Vector3(219.0, 6.2, BACK + 0.6))
	var lift := BookLift.new()
	lift.name = "JarLift"
	lift.climber = false
	lift.rise = 5.0
	lift.position = Vector3(216.0, 0, 0.2)
	add_child(lift)
	GreyBox.solid(self, Vector3(3.6, 0.3, 5), Vector3(219.0, 5.0, 0), METAL)
	for i in 3:
		var jar := Carryable.new()
		jar.name = "EmptyJar%d" % (i + 1)
		jar.reach = 0.24
		jar.set_meta("weight", 1)
		jar.add_to_group(&"lift_books")
		jar.position = Vector3([210.4, 218.6, 221.4][i], 0.3, [0.9, 0.2, -0.6][i])
		GreyBox.fill(jar, Vector3(0.36, 0.5, 0.36), Color(0.6, 0.75, 0.95))
		SmallThings.dress(jar, "EmptyJar", Vector3(0.36, 0.5, 0.36), Color(0.6, 0.75, 0.95))
		add_child(jar)
	lift.reached_top.connect(func(): puzzle.join("sam"))
	if Game.is_marked("seen", "c10_jar_sam"):
		lift.show_done()

	# The last mirror, and Mr. Kael behind the wall.
	var mirror := WheelMirror.new()
	mirror.name = "LastMirror"
	mirror.turns = true
	mirror.position = Vector3(226.5, 1.3, -0.5)
	add_child(mirror)
	puzzle.mirror = mirror
	var beam := GreyBox.mesh(self, Vector3(4.4, 0.25, 0.25), Vector3(228.8, 1.6, -0.3), Color(1.0, 0.9, 0.6), 2.5)
	beam.visible = false

	puzzle.show = func():
		for friend: String in _wires:
			var on := Game.is_marked("seen", "c10_jar_" + friend)
			for part: MeshInstance3D in _wires[friend]:
				part.material_override = GreyBox.material(Color(1.0, 0.85, 0.5) if on else Color(0.22, 0.2, 0.2), 1.6 if on else 0.05)
		ice.visible = puzzle.heat == 1
		ice.collision_layer = Layers.WORLD if puzzle.heat == 1 else 0
		bridge.visible = puzzle.heat == -1
		bridge.collision_layer = Layers.WORLD if puzzle.heat == -1 else 0
		for lamp in lamps:
			lamp.material_override = GreyBox.material(HOT if puzzle.heat == -1 else COLD, 1.0)
		doors.locked = Game.is_marked("seen", "c10_jar_nila")
		doors.active = not doors.locked
	puzzle.wall_breaks = func():
		beam.visible = true
		Sounds.play(&"glass", 4.0)
		_hold_kael()
	add_child(puzzle)
	puzzle.show.call()

	# The machine and its main switch.
	GreyBox.mesh(self, Vector3(12.0, 11.0, 2.5), Vector3(239.0, 5.5, -5.2), Color(0.1, 0.11, 0.15), 0.1)
	for i in 5:
		GreyBox.mesh(self, Vector3(0.5, 0.5, 0.1), Vector3(235.0 + i * 2.0, 5.4, -3.9), Color(1.0, 0.25, 0.15), 1.4)
	SmallThings.power_box(self, Vector3(242.0, 0, BACK + 0.5), Vector3(1.0, 1.7, 0.6))
	var red := Color(0.9, 0.15, 0.1)
	for side: float in [-0.2, 0.2]:  # A big switch with two arms and one handle.
		SchoolThings.round_bar(self, Vector3(242.0 + side, 1.35, BACK + 0.86), Vector3(242.0 + side, 2.1, BACK + 1.0), 0.04, Color(0.55, 0.57, 0.6))
	SchoolThings.round_bar(self, Vector3(241.68, 2.12, BACK + 1.0), Vector3(242.32, 2.12, BACK + 1.0), 0.075, red, -1.0, 0.9)
	add_lamp(Vector3(238.5, 3.6, 1.8), 1.5, 8.0)
	_thing("MainSwitch", 242.0, func():
		if puzzle.held >= 0.0:
			Sounds.play(&"creak", 4.0)
			puzzle.solve())


## A jar with a light, and its wire along the ceiling to the wall of noise.
func _wire(friend: String, place: Vector3) -> void:
	var parts: Array[MeshInstance3D] = []
	parts.append(SmallThings.jar(self, place, Vector3(0.6, 0.85, 0.6), Color.WHITE, 0.2))
	var high := 6.6 + 0.2 * _wires.size()
	parts.append(SchoolThings.round_bar(self, place + Vector3(0, 0.42, 0), Vector3(place.x, high, place.z), 0.035, Color.WHITE))
	parts.append(SchoolThings.round_bar(self, Vector3(place.x, high, place.z), Vector3(WALL_X, high, place.z), 0.035, Color.WHITE))
	_wires[friend] = parts


## The Little Lights that he found fly around Mr. Kael and hold him.
func _hold_kael() -> void:
	kael.position = Vector3(236.5, 0, -1.4)
	var ring := Node3D.new()
	ring.name = "Ring"
	kael.add_child(ring)
	var count: int = Game.now["lights"].size()
	for i in count:
		var angle := TAU * i / count
		GreyBox.mesh(ring, Vector3.ONE * 0.13, Vector3(cos(angle) * 0.95, 0.7 + 1.5 * fmod(i * 0.37, 1.0), sin(angle) * 0.95), Color(1.0, 0.88, 0.6), 2.5)
	ring.create_tween().set_loops().tween_property(ring, "rotation:y", TAU, 1.6).from(0.0)


# --- Scene 17 ---------------------------------------------------------------------------------------------------------------

func _last_light() -> void:
	var start := add_trigger("c10_scene_17_start", 238.5, _scene_17, Vector3(6.0, 9, 8))
	start.needs = "c10_p43"


func _scene_17() -> void:
	kael.position = Vector3(240.2, -0.75, 0.3)  # On his knees.
	kael.rotation.y = -0.9
	if kael.has_node("Ring"):
		kael.get_node("Ring").queue_free()
	if kael.has_node("Eyes"):
		kael.get_node("Eyes").visible = false
	player.facing = 1.0
	var light := GreyBox.mesh(self, Vector3.ONE * 0.14, Vector3(241.5, 4.5, 0.6), Color(1.0, 0.9, 0.65), 3.0)
	var glow := OmniLight3D.new()
	glow.omni_range = 4.0
	glow.light_color = Color(1.0, 0.85, 0.55)
	light.add_child(glow)
	var move := func(place: Vector3, seconds: float):
		light.create_tween().tween_property(light, "position", place, seconds).set_trans(Tween.TRANS_SINE)
	var layer := CanvasLayer.new()
	layer.layer = 5
	var white := ColorRect.new()
	white.color = Color(1, 1, 1, 0)
	white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	white.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(white)
	add_child(layer)
	await story.play("c10_scene_17", [
		{"close": 0.6},
		{"feel": &"sad"},
		{"wait": 2.0},
		{"do": move.bind(Vector3(239.75, 0.95, 0.75), 2.6)},
		{"wait": 3.0},
		{"feel": &"pain", "of": &"kael", "tears": true},  # He cries like a child.
		{"say": "C10_S17_ARJUN", "by": &"kael", "pause": 1.2},
		{"do": func(): player.model.act = &"care"},
		{"say": "C10_S17_REST", "by": &"aran", "pause": 1.6},
		{"wait": 1.6},
		{"do": move.bind(Vector3(239.9, 9.0, 0.2), 4.0)},
		{"wait": 2.0},
		{"feel": &"happy", "of": &"kael", "tears": true},  # At last his face becomes peaceful.
		{"wait": 2.0},
		{"close": 0.0},
		{"do": func():
			player.model.act = &""
			create_tween().tween_property(jars, "brightness", 4.0, 1.5)  # All bright together, for the first time.
			environment.ambient_light_color = Color(1.0, 0.9, 0.7)
			create_tween().tween_property(environment, "ambient_light_energy", 1.1, 3.0)},
		{"wait": 2.6},
		{"do": jars.fly},
		{"wait": 3.0},
		{"do": func(): _castle_falls()},
		{"wait": 2.5},
		{"do": func(): white.create_tween().tween_property(white, "color:a", 1.0, 2.5)},
		{"wait": 3.2},
	])
	if is_inside_tree():
		white.color.a = 1.0
		Game.finish_chapter()


## Wall by wall.
func _castle_falls() -> void:
	for i in 9:
		var block := GreyBox.mesh(self, Vector3(3.0, 5.0, 1.0), Vector3(227.0 + i * 3.0, 14.0, -7.0 - (i % 3)), STONE, 0.1)
		var tween := block.create_tween()
		tween.tween_interval(i * 0.4)
		tween.tween_property(block, "position:y", -4.0, 0.9).set_ease(Tween.EASE_IN)
		tween.tween_callback(func(): Sounds.play(&"thump", 1.0))
