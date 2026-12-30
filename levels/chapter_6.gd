extends Chapter
## Chapter 6: The science lab, in grey. Two labs with a glass wall between them.
## The camera stands far enough back to show both.
## Order: P22, A14, P23, A15, P24, P25, A16, P26, S9.

const BACK := -2.5
const LAB := Color(0.23, 0.27, 0.31)
const METAL := Color(0.42, 0.45, 0.5)
const BLUE := Color(0.25, 0.5, 1.0)
const RED := Color(1.0, 0.25, 0.2)
const YELLOW := Color(1.0, 0.85, 0.25)
const GREEN := Color(0.25, 0.95, 0.4)
const ORANGE := Color(1.0, 0.55, 0.12)
const COLD := Color(0.6, 0.85, 1.0)

var _spark := OmniLight3D.new()
var _next_spark := 5.0
var _next_sound := 4.0


func _start_place() -> Vector3:
	return Vector3(0.0, 0.05, 0.6)


func _build() -> void:
	for part: Array in [[-4.0, 62.0], [76.0, 111.2], [128.2, 178.0]]:
		add_corridor(part[0], part[1], 0.0, 5.0, LAB)
	for x: float in [-4.5, 178.5]:
		GreyBox.solid(self, Vector3(1, 14, 5), Vector3(x, 13, 0), LAB)
	_spark.light_color = Color(0.7, 0.85, 1.0)
	_spark.light_energy = 0.0
	_spark.omni_range = 14.0
	add_child(_spark)
	_battery_doors()
	_tanks()
	_colours()
	_glass_walk()
	_heat()
	_magnets()
	_dark_tv()
	_six_tvs()


## One soft electric spark now and then. Never a fast flicker.
func _process(delta: float) -> void:
	_spark.light_energy = move_toward(_spark.light_energy, 0.0, 5.0 * delta)
	if story.playing or Game.busy:
		return
	_next_spark -= delta
	_next_sound -= delta
	if _next_spark < 0.0:
		_next_spark = randf_range(6.0, 13.0)
		_spark.global_position = player.global_position + Vector3(randf_range(-7, 7), 5.0, -1.5)
		_spark.light_energy = 2.6
		Sounds.play(&"buzz", -14.0)
	if _next_sound < 0.0:
		_next_sound = randf_range(5.0, 11.0)
		Sounds.play([&"bubbles", &"bubbles", &"breath"].pick_random(), -22.0)


## The glass between the two labs. The way through is in front of it.
func _glass_wall(x: float) -> void:
	for z: float in [-2.4, -0.9]:
		GreyBox.mesh(self, Vector3(0.14, 5.0, 0.14), Vector3(x, 2.5, z), METAL, 0.06)
	GreyBox.mesh(self, Vector3(0.14, 0.14, 4.8), Vector3(x, 5.0, 0), METAL, 0.06)
	_glass(Vector3(0.04, 5.0, 1.5), Vector3(x, 2.5, -1.65))


func _glass(size: Vector3, place: Vector3, color := Color(0.6, 0.85, 1.0, 0.13)) -> MeshInstance3D:
	var pane := GreyBox.mesh(self, size, place, color)
	var material: StandardMaterial3D = pane.material_override
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return pane


## Two small round lights, far behind. They go out when he comes near.
func _somebody(place: Vector3, near: float) -> void:
	var glasses := Creatures.glasses_only(0.5)
	glasses.position = place
	add_child(glasses)
	var gone := func():
		if is_instance_valid(glasses) and absf(player.global_position.x - place.x) < near:
			glasses.queue_free()
	get_tree().physics_frame.connect(gone)
	glasses.tree_exiting.connect(func():
		if get_tree().physics_frame.is_connected(gone):
			get_tree().physics_frame.disconnect(gone))


func _thing(title: String, place: Vector3, size: Vector3, color: Color, glow := 0.4) -> Carryable:
	var thing := Carryable.new()
	thing.name = title
	thing.reach = 0.25
	for axis: String in ["x", "y", "z"]:
		thing.set("axis_lock_angular_" + axis, true)
	GreyBox.fill(thing, size, color)
	(thing.get_child(1) as MeshInstance3D).material_override = GreyBox.material(color, glow)
	SmallThings.dress(thing, title, size, color, glow)
	thing.position = place
	add_child(thing)
	return thing


func _button(title: String, place: Vector3, size: Vector3, action: Callable, color := Style.WARM) -> Usable:
	var button := Usable.new()
	button.name = title
	button.size = size
	button.position = place
	button.used.connect(action)
	add_child(button)
	SmallThings.button(button, color, title)
	return button


# --- Puzzle 22 -------------------------------------------------------------------------------

class DoorPuzzle:
	extends Puzzle
	var doors: Array[PowerDoor] = []
	var sockets: Array[Holder] = []
	var battery: Carryable

	func _physics_process(delta: float) -> void:
		super(delta)
		if state == State.SOLVED:
			return
		for i in 2:
			doors[i].powered = sockets[i].thing != null
		if Game.chapter and battery != Game.chapter.player.carried and battery.global_position.x > 18.4 and not doors[1].is_open():
			battery.let_go(battery._home, Vector3.ZERO)  # Never lost behind the closed door.
		if Game.chapter and Game.chapter.player.global_position.x > 24.0:
			solve()

	func _show_solved() -> void:
		for door in doors:
			door.open_now()


func _battery_doors() -> void:
	var puzzle := DoorPuzzle.new()
	puzzle.name = "Doors"
	puzzle.id = "c6_p22"
	puzzle.clue = "C6_P22_CLUE"
	puzzle.next_place = Vector3(25.6, 0.05, 0.6)
	_glass_wall(9.0)
	puzzle.battery = _thing("Battery", Vector3(2.4, 0.3, 0.4), Vector3(0.34, 0.5, 0.34), YELLOW, 0.8)
	# The left socket feeds the second door, and the right one feeds the first.
	for info: Array in [["SocketLeft", 5.6, 22.0, ORANGE], ["SocketRight", 12.4, 18.6, BLUE]]:
		var socket := Holder.new()
		socket.name = info[0]
		socket.accepts = func(thing: Carryable): return thing.name == &"Battery"
		socket.position = Vector3(info[1], 0, BACK + 0.9)
		socket.hold_at = Vector3(0, 1.0, 0.1)
		add_child(socket)
		var x: float = info[1]
		GreyBox.mesh(self, Vector3(0.8, 0.8, 0.6), Vector3(x, 0.4, BACK + 0.7), METAL)
		GreyBox.mesh(self, Vector3(0.8, 0.9, 0.1), Vector3(x, 1.25, BACK + 0.45), info[3], 0.3)
		# A cable on the wall shows which door it opens.
		var up := 4.6 if x < 9.0 else 4.1
		GreyBox.mesh(self, Vector3(0.09, up - 1.5, 0.05), Vector3(x, (up + 1.5) * 0.5, BACK + 0.1), info[3], 0.45)
		GreyBox.mesh(self, Vector3(info[2] - x, 0.09, 0.05), Vector3((x + info[2]) * 0.5, up, BACK + 0.1), info[3], 0.45)
		puzzle.sockets.append(socket)
		socket.changed.connect(puzzle.progress)
	for i in 2:
		var door := PowerDoor.new()
		door.name = "Door%d" % (i + 1)
		door.position.x = [18.6, 22.0][i]
		add_child(door)
		puzzle.doors.append(door)
	puzzle.doors.reverse()  # In the order of the sockets: left, right.
	var chair := MetalChair.new()
	chair.name = "MetalChair"
	chair.position = Vector3(15.6, 0.95, -1.1)
	add_child(chair)
	var under := func() -> float: return 1.95 if absf(chair.global_position.x - 18.6) < 0.7 else 0.0
	puzzle.doors[1].blocked = under
	add_child(puzzle)
	puzzle.start()
	add_zone(-4.0, 24.0, 14.5, 3.6)
	add_lamp(Vector3(5.0, 4.0, 0.0), 1.3, 7.0, GREEN)
	add_lamp(Vector3(14.5, 4.0, 0.0), 1.3, 7.0, BLUE)
	_somebody(Vector3(20.3, 2.2, BACK + 0.12), 5.0)


class MetalChair:
	extends PushBlock

	func _ready() -> void:
		super()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.0, 1.9, 1.2)
		var collider := CollisionShape3D.new()
		collider.shape = shape
		add_child(collider)
		var steel := Color(0.55, 0.58, 0.64)
		GreyBox.mesh(self, Vector3(1.0, 0.12, 1.2), Vector3(0, -0.1, 0), steel, 0.1)
		GreyBox.mesh(self, Vector3(0.12, 1.0, 1.2), Vector3(-0.44, 0.45, 0), steel, 0.1)
		for x: float in [-0.42, 0.42]:
			for z: float in [-0.5, 0.5]:
				GreyBox.mesh(self, Vector3(0.1, 0.85, 0.1), Vector3(x, -0.52, z), steel, 0.1)

	## It never goes so far that it cannot be pulled back.
	func can_move(motion: Vector3) -> bool:
		var next := global_position.x + motion.x
		if motion.x < 0.0 and Game.chapter.player.global_position.x > global_position.x:
			return false  # From behind the door he would lock himself in.
		return next > 13.4 and next < 18.9 and super(motion)


# --- Attack 14 --------------------------------------------------------------------------------

func _tanks() -> void:
	var glass: Array[Node3D] = []
	for i in 4:
		var x := 29.0 + i * 2.7
		GreyBox.mesh(self, Vector3(1.8, 0.4, 1.3), Vector3(x, 0.2, BACK + 0.8), METAL)
		GreyBox.mesh(self, Vector3(1.8, 0.3, 1.3), Vector3(x, 4.4, BACK + 0.8), METAL)
		var body := Creatures.zombie()
		body.position = Vector3(x, 2.0, BACK + 0.7)
		body.rotation.y = -PI * 0.5
		body.rotation.x = 0.0
		add_child(body)
		var water := _glass(Vector3(1.6, 3.9, 1.1), Vector3(x, 2.3, BACK + 0.8), Color(0.2, 0.9, 0.4, 0.3))
		if i == 2:
			glass = [body, water]
	add_lamp(Vector3(33.0, 3.0, -0.4), 1.5, 8.0, GREEN)
	add_zone(26.0, 40.0, 10.0, 2.6)
	if Game.is_marked("attacks", "c6_a14"):
		for part in glass:
			part.visible = false
	var attack := HorrorAttack.new()
	attack.name = "Attack14"
	attack.id = "c6_a14"
	attack.chapter_number = 6
	attack.size = Vector3(1, 6, 8)
	attack.position.x = 33.4
	attack.needs = "c6_p22"
	attack.from = HorrorAttack.From.AWAY
	attack.ending = HorrorAttack.Ending.DISAPPEARS  # It melts.
	attack.warning_seconds = 2.0
	attack.visual = Creatures.zombie()
	attack.warned.connect(func():  # A hand touches the glass from inside.
		var hand := GreyBox.mesh(self, Vector3(0.24, 0.32, 0.06), Vector3(34.1, 2.5, BACK + 1.38), Color(0.5, 0.55, 0.5), 0.5)
		glass[0].create_tween().tween_property(glass[0], "position:z", BACK + 1.0, 1.0)
		attack.screamed.connect(hand.queue_free))
	attack.screamed.connect(func():
		Sounds.play(&"glass", 3.0)
		for part in glass:
			part.visible = false)
	attack.escaped.connect(func():
		var pool := _glass(Vector3(0.6, 0.02, 0.5), Vector3(player.global_position.x + 1.6, 0.02, 0.2), Color(0.2, 0.7, 0.35, 0.5))
		pool.create_tween().tween_property(pool, "scale", Vector3(4.5, 1, 4.0), 1.4))
	add_child(attack)


# --- Puzzle 23 ----------------------------------------------------------------------------------

## Every colour also has a shape, so nobody must see colours: yellow is a square,
## blue is a lying line, red is a standing line. Green and orange show both parts.
func _colour_sign(parent: Node, place: Vector3, kind: String) -> Node3D:
	var node := Node3D.new()
	node.position = place
	parent.add_child(node)
	var color: Color = {"yellow": YELLOW, "blue": BLUE, "red": RED, "green": GREEN, "orange": ORANGE}[kind]
	if kind in ["yellow", "green", "orange"]:
		GreyBox.mesh(node, Vector3(0.24, 0.24, 0.04), Vector3.ZERO, color, 1.3)
	if kind in ["blue", "green"]:
		GreyBox.mesh(node, Vector3(0.8, 0.1, 0.05), Vector3(0, 0, 0.01), color, 1.3)
	if kind in ["red", "orange"]:
		GreyBox.mesh(node, Vector3(0.1, 0.8, 0.05), Vector3(0, 0, 0.01), color, 1.3)
	return node


class ColourPuzzle:
	extends Puzzle
	const WANTED := ["green", "orange"]
	var poured := ["", ""]
	var yellow := [false, false]
	var pipe := 0  ## -1 left, 0 middle, 1 right. It starts at the left.
	var full := true
	var door: PowerDoor
	var level: Callable
	var wait := 0.0

	func kind(bowl: int) -> String:
		if yellow[bowl]:
			return {"": "yellow", "blue": "green", "red": "orange"}[poured[bowl]]
		return poured[bowl]

	func pour(bowl: int, colour: String) -> bool:
		if yellow[bowl] or state == State.SOLVED:
			return false
		poured[bowl] = colour
		Sounds.play(&"bubbles", -8.0)
		progress()
		level.call()
		return true

	func turn_pipe() -> void:
		pipe = pipe + 1 if pipe < 1 else -1
		Sounds.play(&"creak", -8.0)
		level.call()

	func open_tank() -> void:
		if not full or state == State.SOLVED:
			Sounds.play(&"click", -10.0)
			return
		full = false
		yellow = [pipe <= 0, pipe >= 0]
		Sounds.play(&"bubbles", -4.0)
		level.call()
		wait = 3.0 if kind(0) != WANTED[0] or kind(1) != WANTED[1] else 0.0
		if wait == 0.0:
			solve()

	func _physics_process(delta: float) -> void:
		super(delta)
		if wait > 0.0:
			wait -= delta
			if wait <= 0.0:  # Both bowls empty themselves, and the tank fills again.
				poured = ["", ""]
				yellow = [false, false]
				full = true
				Sounds.play(&"bubbles", -10.0)
				level.call()

	func _show_solved() -> void:
		door.powered = true
		poured = ["blue", "red"]
		yellow = [true, true]
		full = false
		pipe = 0
		level.call()


func _colours() -> void:
	var puzzle := ColourPuzzle.new()
	puzzle.name = "Colours"
	puzzle.id = "c6_p23"
	puzzle.clue = "C6_P23_CLUE"
	puzzle.next_place = Vector3(61.8, 0.05, 0.6)
	puzzle.pipe = -1
	_glass_wall(50.0)
	# The yellow tank stands high in the middle.
	GreyBox.mesh(self, Vector3(2.4, 0.2, 1.2), Vector3(50.0, 3.4, BACK + 0.8), METAL)
	var yellow := GreyBox.mesh(self, Vector3(2.1, 1.4, 1.0), Vector3(50.0, 4.2, BACK + 0.8), YELLOW, 0.7)
	_colour_sign(self, Vector3(50.0, 4.3, BACK + 1.4), "yellow")
	var arrow := Node3D.new()  # The pipe under it turns.
	arrow.position = Vector3(50.0, 3.2, BACK + 1.2)
	GreyBox.mesh(arrow, Vector3(0.22, 1.1, 0.22), Vector3(0, -0.5, 0), YELLOW, 0.5)
	add_child(arrow)
	var halves: Array[MeshInstance3D] = []
	for side: float in [-1.0, 1.0]:
		halves.append(GreyBox.mesh(self, Vector3(3.4, 0.16, 0.16), Vector3(50.0 + side * 2.4, 2.0, BACK + 0.5), YELLOW, 0.4))
	var signs: Array[Node3D] = [null, null, null, null]
	for i in 2:
		var x: float = [45.6, 54.4][i]
		GreyBox.mesh(self, Vector3(1.5, 0.7, 1.0), Vector3(x, 0.35, BACK + 0.9), METAL)
		var bowl := Pourer.new()
		bowl.name = "Bowl%d" % (i + 1)
		bowl.position = Vector3(x, 0, BACK + 1.0)
		bowl.poured.connect(func(colour: String): puzzle.pour(i, colour))
		add_child(bowl)
	var fluids: Array[MeshInstance3D] = []
	var eyes: Array[MeshInstance3D] = []
	for i in 2:
		fluids.append(GreyBox.mesh(self, Vector3(1.3, 0.3, 0.8), Vector3([45.6, 54.4][i], 0.85, BACK + 0.9), Color(0.1, 0.1, 0.1)))
		# The two glass eyes, and the poster under them.
		eyes.append(GreyBox.mesh(self, Vector3(1.1, 1.1, 0.12), Vector3(56.9 + i * 1.4, 4.4, BACK + 0.1), Color(0.08, 0.09, 0.1)))
		GreyBox.mesh(self, Vector3(1.2, 1.2, 0.04), Vector3(56.9 + i * 1.4, 2.6, BACK + 0.06), Color(0.55, 0.52, 0.42), 0.1)
		_colour_sign(self, Vector3(56.9 + i * 1.4, 2.6, BACK + 0.14), ColourPuzzle.WANTED[i])
	puzzle.level = func():
		yellow.visible = puzzle.full
		arrow.rotation.z = -0.8 * puzzle.pipe * -1.0
		halves[0].visible = puzzle.pipe <= 0
		halves[1].visible = puzzle.pipe >= 0
		for i in 2:
			for old: Node3D in [signs[i], signs[i + 2]]:
				if old:
					old.queue_free()
			signs[i] = null
			signs[i + 2] = null
			var kind := puzzle.kind(i)
			fluids[i].visible = kind != ""
			if kind != "":
				var color: Color = {"yellow": YELLOW, "blue": BLUE, "red": RED, "green": GREEN, "orange": ORANGE}[kind]
				fluids[i].material_override = GreyBox.material(color, 0.9)
				signs[i] = _colour_sign(self, Vector3([45.6, 54.4][i], 1.7, BACK + 0.6), kind)
				signs[i + 2] = _colour_sign(self, Vector3(56.9 + i * 1.4, 4.4, BACK + 0.2), kind)
	for info: Array in [["BlueBottle", 41.6, BLUE, "blue"], ["RedBottle", 43.0, RED, "red"]]:
		GreyBox.solid(self, Vector3(0.9, 0.7, 0.8), Vector3(info[1], 0.7, -1.7), METAL)
		var bottle := _thing(info[0], Vector3(info[1], 1.0, -1.7), Vector3(0.3, 0.55, 0.3), info[2], 0.8)
		var label := _colour_sign(bottle, Vector3(0, 0.05, 0.2), info[3])
		label.scale = Vector3.ONE * 0.4
		bottle.set_meta("colour", info[3])
	_button("Pipe", Vector3(48.4, 0, -1.2), Vector3(1.0, 1.8, 1.8), puzzle.turn_pipe)
	_button("Tap", Vector3(51.6, 0, -1.2), Vector3(1.0, 1.8, 1.8), puzzle.open_tank, YELLOW)
	puzzle.door = PowerDoor.new()
	puzzle.door.name = "Door3"
	puzzle.door.position.x = 60.4
	add_child(puzzle.door)
	add_child(puzzle)
	puzzle.level.call()
	puzzle.start()
	add_zone(40.0, 60.0, 15.5, 3.6)
	add_lamp(Vector3(44.0, 4.5, 0.0), 1.2, 7.0, BLUE)
	add_lamp(Vector3(55.5, 4.5, 0.0), 1.2, 7.0, ORANGE)


## A bowl. A bottle is poured in and stays in his hands.
class Pourer:
	extends Area3D
	signal poured(colour: String)

	func _ready() -> void:
		collision_layer = Layers.TRIGGER
		collision_mask = 0
		set_meta("takes", self)
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.4, 2.0, 2.0)
		var collider := CollisionShape3D.new()
		collider.shape = shape
		collider.position = Vector3(0, 1.0, 0.4)
		add_child(collider)

	func take(thing: Carryable, _where: Node3D) -> bool:
		if not thing.has_meta("colour"):
			return false
		poured.emit(thing.get_meta("colour"))
		# The bottle goes back to its table by itself, so both hands are free.
		thing.let_go(thing._home, Vector3.ZERO)
		return true


# --- Attack 15 -----------------------------------------------------------------------------------

func _glass_walk() -> void:
	# The other lab is behind the glass here.
	GreyBox.solid(self, Vector3(14, 1, 5), Vector3(69, 0, 0))
	GreyBox.solid(self, Vector3(14, 1, 3.5), Vector3(69, 0, -4.25))
	GreyBox.solid(self, Vector3(14, 16, 0.5), Vector3(69, 15, -6.25), LAB)
	GreyBox.barrier(self, Vector3(14, 24, 0.5), Vector3(69, 20, 2.75))
	GreyBox.barrier(self, Vector3(14, 24, 0.2), Vector3(69, 20, BACK))
	for i in 7:  # The last frame is empty.
		var x := 63.0 + i * 2.0
		GreyBox.mesh(self, Vector3(0.12, 4.0, 0.12), Vector3(x - 1.0, 2.0, BACK), METAL, 0.1)
		if i != 5:
			_glass(Vector3(1.9, 4.0, 0.04), Vector3(x, 2.0, BACK))
	GreyBox.mesh(self, Vector3(14, 0.12, 0.12), Vector3(69, 4.0, BACK), METAL, 0.1)
	add_lamp(Vector3(66.0, 3.6, -4.2), 1.2, 7.0, BLUE)
	add_lamp(Vector3(73.0, 3.6, -3.6), 1.0, 6.0, ORANGE)
	add_zone(62.0, 76.0, 10.0, 2.6)
	_somebody(Vector3(75.0, 2.2, -5.9), 6.0)
	var copy := Creatures.bone_man()
	copy.position = Vector3(63.0, 1.5, -3.6)
	add_child(copy)
	copy.visible = not Game.is_marked("attacks", "c6_a15")
	var stepped := [0.0]
	var follow := func():
		if not is_inside_tree() or not is_instance_valid(copy) or not copy.visible or Game.busy:
			return
		var old := copy.position.x
		copy.position.x = move_toward(old, clampf(player.global_position.x, 62.6, 74.0), 0.09)
		copy.rotation.y = 0.0 if player.facing > 0.0 else PI
		copy.position.y = 1.5 + 0.6 * maxf(0.0, player.global_position.y)
		copy.get_node("ArmL").rotation.z = 0.9 if player.hands_busy() or player.torch.is_on else -0.9
		copy.get_node("ArmR").rotation.z = -0.9
		stepped[0] += absf(copy.position.x - old)
		if stepped[0] > 0.7:  # Click, click, click.
			stepped[0] = 0.0
			Sounds.play(&"click", -14.0)
	get_tree().physics_frame.connect(follow)
	copy.tree_exiting.connect(func(): get_tree().physics_frame.disconnect(follow))
	var attack := HorrorAttack.new()
	attack.name = "Attack15"
	attack.id = "c6_a15"
	attack.chapter_number = 6
	attack.size = Vector3(1, 6, 8)
	attack.position.x = 72.4
	attack.needs = "c6_p23"
	attack.from = HorrorAttack.From.AWAY
	attack.ending = HorrorAttack.Ending.BREAKS
	attack.visual = Creatures.bone_man()
	attack.screamed.connect(func(): copy.visible = false)
	add_child(attack)


# --- Puzzle 24 ------------------------------------------------------------------------------------

class HeatPuzzle:
	extends Puzzle
	## Where the heat is: 0 at the beginning, 1 right, -1 left.
	var heat := 0
	var filled := false
	var lid_open := false
	var key: Carryable
	var show: Callable

	func send(to: int) -> void:
		if state == State.SOLVED:
			return
		heat = to
		lid_open = heat == -1
		Sounds.play(&"creak", -4.0)
		Sounds.play(&"bubbles", -10.0)
		progress()
		if heat == 1 and key.freeze and key != Game.chapter.player.carried and key.global_position.y > 1.6:
			key.let_go(Vector3(98.5, 1.6, -0.3), Vector3(0, 0, 0.6))
		show.call()

	func fill() -> void:
		filled = true
		Sounds.play(&"bubbles", -4.0)
		progress()
		show.call()

	## The high lock takes the key.
	func take(thing: Carryable, _where: Node3D) -> bool:
		if thing != key or not lid_open:
			Sounds.play(&"click", -4.0)
			Game.chapter.player.set_deferred("carried", thing)  # It stays in his hand.
			return true
		thing.pick_up()
		thing.visible = false
		solve()
		return true

	func _show_solved() -> void:
		filled = true
		heat = -1
		lid_open = true
		key.pick_up()
		key.visible = false
		show.call()


func _heat() -> void:
	var puzzle := HeatPuzzle.new()
	puzzle.name = "Heat"
	puzzle.id = "c6_p24"
	puzzle.clue = "C6_P24_CLUE"
	puzzle.next_place = Vector3(107.0, 0.05, 0.6)
	GreyBox.solid(self, Vector3(0.6, 14, 5), Vector3(105.3, 13.5, 0), LAB)
	_glass_wall(91.2)

	# Left: the high shelf with the exit, and the tank with pipes like tall steps.
	GreyBox.solid(self, Vector3(4.4, 0.25, 2.2), Vector3(78.4, 5.2, BACK + 1.1), METAL)
	GreyBox.mesh(self, Vector3(1.5, 2.2, 0.1), Vector3(77.4, 6.35, BACK + 0.06), Color(0.32, 0.36, 0.4), 0.1)
	var steps: Array[StaticBody3D] = []
	var ice: Array[MeshInstance3D] = []
	for i in 4:
		var top: float = [1.05, 2.1, 3.15, 4.2][i]
		var x := 86.4 - i * 1.5
		var step := GreyBox.solid(self, Vector3(1.5, top - 0.02, 2.0), Vector3(x, top, BACK + 1.1), COLD)
		var look: MeshInstance3D = step.get_child(1)
		look.material_override = GreyBox.material(COLD, 0.25)
		steps.append(step)
		ice.append(look)
		for z: float in [-0.7, 0.7]:
			GreyBox.mesh(self, Vector3(0.12, top, 0.12), Vector3(x, top * 0.5, BACK + 1.1 + z), METAL, 0.15)
		GreyBox.mesh(self, Vector3(1.4, 0.1, 0.1), Vector3(x, top - 0.05, BACK + 1.8), METAL, 0.2)
	var tank := GreyBox.solid(self, Vector3(6.2, 4.6, 2.2), Vector3(84.1, 4.6, BACK + 1.1))
	(tank.get_child(1) as MeshInstance3D).visible = false
	_glass(Vector3(6.2, 4.6, 0.04), Vector3(84.1, 2.3, BACK + 2.2))
	var water := _glass(Vector3(6.1, 4.2, 2.1), Vector3(84.1, 2.1, BACK + 1.1), Color(0.2, 0.5, 0.9, 0.3))
	_button("Valve", Vector3(88.9, 0, -1.2), Vector3(0.9, 1.8, 1.8), puzzle.fill, BLUE)

	# The machine between the labs. Its lights show where the heat is.
	GreyBox.mesh(self, Vector3(2.2, 1.5, 0.8), Vector3(92.6, 5.6, BACK + 0.6), METAL)
	var lamps: Array[MeshInstance3D] = []
	for side: float in [-1.0, 1.0]:
		lamps.append(GreyBox.mesh(self, Vector3(0.7, 0.9, 0.1), Vector3(92.6 + side * 0.55, 5.6, BACK + 1.05), COLD))
	_button("HeatLever", Vector3(92.6, 0, -1.2), Vector3(0.9, 1.8, 1.8), func(): puzzle.send(-1 if puzzle.heat == 1 else 1), RED)

	# Right: the key in the ice, and a small light in more ice.
	var key := _thing("LabKey", Vector3(98.5, 2.2, -1.5), Vector3(0.2, 0.5, 0.2), Color(0.95, 0.8, 0.4), 0.9)
	key.pick_up.call_deferred()
	puzzle.key = key
	var blocks: Array[MeshInstance3D] = [
		_glass(Vector3(1.6, 2.8, 1.4), Vector3(98.5, 1.6, -1.5), Color(0.6, 0.85, 1.0, 0.35)),
		_glass(Vector3(1.3, 2.0, 1.2), Vector3(102.6, 1.0, -1.5), Color(0.6, 0.85, 1.0, 0.35))]
	var melted := _glass(Vector3(5.6, 0.02, 2.4), Vector3(100.4, 0.015, -1.0), Color(0.4, 0.6, 0.9, 0.25))
	var solids: Array[StaticBody3D] = []
	for info: Array in [[98.5, 1.6, 3.0, 1.4], [102.6, 1.3, 2.0, 1.2]]:
		var body := GreyBox.solid(self, Vector3(info[1], info[2], info[3]), Vector3(info[0], info[2], -1.5))
		(body.get_child(1) as MeshInstance3D).visible = false
		solids.append(body)
	add_light("c6_ice", Vector3(102.6, 1.0, -1.5))

	# On the shelf: the lock under its icy lid, and the long chain.
	var lock := Node3D.new()
	lock.position = Vector3(77.4, 5.2, BACK + 0.6)
	add_child(lock)
	GreyBox.mesh(lock, Vector3(0.8, 0.7, 0.5), Vector3(0, 0.35, 0), METAL)
	GreyBox.mesh(lock, Vector3(0.14, 0.3, 0.05), Vector3(0, 0.4, 0.27), Color(0.02, 0.02, 0.02))
	var lid := GreyBox.mesh(lock, Vector3(0.9, 0.8, 0.12), Vector3(0, 0.4, 0.34), Color(0.5, 0.75, 0.95), 0.5)
	var slot := Area3D.new()
	slot.name = "KeySlot"
	slot.collision_layer = Layers.TRIGGER
	slot.collision_mask = 0
	slot.set_meta("takes", puzzle)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.2, 1.6, 2.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0, 0.8, 0.5)
	slot.add_child(collider)
	lock.add_child(slot)
	var chain := Usable.new()
	chain.name = "Chain"
	chain.size = Vector3(0.7, 1.8, 2.0)
	chain.position = Vector3(80.2, 5.2, BACK + 1.0)
	chain.set_meta("takes", ChainPull.new(func(): puzzle.send(-1)))
	chain.used.connect(func(): puzzle.send(-1))
	GreyBox.mesh(chain, Vector3(0.08, 6.0, 0.08), Vector3(0, 3.6, -0.5), RED, 0.5)
	GreyBox.mesh(chain, Vector3(0.3, 0.2, 0.2), Vector3(0, 0.8, -0.5), RED, 0.8)
	add_child(chain)

	puzzle.show = func():
		var frozen := puzzle.filled and puzzle.heat == 1
		water.visible = puzzle.filled and not frozen
		var at := puzzle.key.global_position
		if not frozen and at.x > 80.8 and at.x < 87.4 and at.z < 0.0 and not puzzle.key.freeze:
			puzzle.key.let_go(Vector3(at.x, 0.6, 0.7), Vector3.ZERO)  # The ice under it is gone.
		tank.collision_layer = 0 if frozen else Layers.WORLD
		for i in 4:
			steps[i].collision_layer = Layers.WORLD if frozen else 0
			ice[i].visible = frozen
		lid.visible = not puzzle.lid_open
		for i in 2:
			blocks[i].visible = puzzle.heat != 1 and (i == 1 or puzzle.key.global_position.y > 1.6)
			solids[i].collision_layer = Layers.WORLD if blocks[i].visible and puzzle.heat == 0 else 0
		if puzzle.heat == -1:
			for block in blocks:
				block.visible = false
		melted.visible = puzzle.heat != 0
		lamps[0].material_override = GreyBox.material(COLD if puzzle.heat == 1 else RED, 1.0)
		lamps[1].material_override = GreyBox.material(RED if puzzle.heat == 1 else COLD, 1.0)
	add_child(puzzle)
	puzzle.show.call()
	puzzle.start()
	add_zone(76.0, 105.0, 17.0, 4.6)
	add_lamp(Vector3(81.5, 7.2, 0.4), 1.4, 8.0, BLUE)
	add_lamp(Vector3(99.0, 5.0, 0.2), 1.4, 8.0, ORANGE)

	# The small scare: a hand hits the glass from the other side.
	add_trigger("c6_scare", 90.0, func():
		Sounds.play(&"thump", 5.0)
		var hand := GreyBox.mesh(self, Vector3(0.05, 0.42, 0.34), Vector3(91.26, 1.7, -1.4), Color(0.8, 0.85, 0.85), 0.8)
		hand.create_tween().tween_property(hand, "position:y", 0.8, 1.5).set_delay(0.6)
		await get_tree().create_timer(2.2, false).timeout
		if is_instance_valid(hand):
			hand.queue_free()).needs = "c6_a15"


## Lets him pull the chain also with the key in his hands.
class ChainPull:
	var action: Callable

	func _init(what: Callable) -> void:
		action = what

	func take(thing: Carryable, _where: Node3D) -> bool:
		action.call()
		Game.chapter.player.set_deferred("carried", thing)
		return true


# --- Puzzle 25 --------------------------------------------------------------------------------------

class TrayPuzzle:
	extends Puzzle
	enum Step { READY, COUNTING, GOING, WAITING, LEAVING, AT_EXIT }
	const FIRST_START := Vector3(112.5, 0.02, 0)
	const MIDDLE := Vector3(117.6, 2.3, 0)
	const SECOND_NEAR := 120.5
	const SECOND_FAR := 126.9
	const COUNT := 10.0
	var step := Step.READY
	var first: FlyingTray
	var second: FlyingTray
	var watch_look: MeshInstance3D
	var watch_off := false
	var time := 0.0
	var second_step := 0
	var second_waits := 0.0
	var lamps: Array[MeshInstance3D] = []

	func press_button() -> void:
		if step == Step.READY:
			step = Step.COUNTING
			time = COUNT
			progress()

	func use_watch() -> void:
		if step == Step.AT_EXIT:
			_wear(true)
			solve()
		elif step in [Step.READY, Step.COUNTING]:
			_wear(watch_off)
			progress()

	func _wear(on: bool) -> void:
		watch_off = not on
		watch_look.visible = watch_off
		Sounds.play(&"tick")

	func _physics_process(delta: float) -> void:
		super(delta)
		var chapter := Game.chapter
		if chapter == null or state == State.SOLVED or Game.busy:
			return
		var player := chapter.player
		watch_look.global_position = first.global_position + Vector3(-0.7, 0.14, -0.5)
		time -= delta
		for i in lamps.size():
			lamps[i].visible = step == Step.COUNTING and time > i
		match step:
			Step.COUNTING:
				if fmod(time, 1.0) < delta:
					Sounds.play(&"tick", -8.0)
				if time <= 0.0:
					if not watch_off:  # The magnet pulls his hand, and nothing flies.
						Sounds.play(&"thump", 2.0)
						if first.carries(player):
							player.model.act = &"stand"
							player.velocity.y = 3.5
						step = Step.READY
					else:
						step = Step.GOING
						first.goal = MIDDLE
			Step.GOING:
				if first.there():
					step = Step.WAITING
					time = 7.0
			Step.WAITING:
				if first.carries(player):
					time = 2.0 if time < 2.0 else time
				elif player.global_position.x < 112.0 and time < 0.0:  # It left without him.
					first.goal = FIRST_START
					if first.there():
						step = Step.READY
				elif second.carries(player) and second_step == 2:
					step = Step.LEAVING
					first.collision_layer = 0
					first.goal = Vector3(117.6, 5.4, -1.7)
			Step.LEAVING:
				if first.there():
					if first.goal.x < 120.0:
						first.goal = Vector3(131.4, 5.4, -1.7)
					elif first.goal.y > 5.0:
						first.goal = Vector3(131.4, 0.7, -1.7)
					else:
						step = Step.AT_EXIT
						Sounds.play(&"click")
		_move_second(player, delta)

	## The second magnet comes and goes, until he stands on its tray.
	func _move_second(player: Player, delta: float) -> void:
		if second.carries(player) and second_step < 2 and second.global_position.x < 126.0:
			second_step = 2
			second.goal = Vector3(SECOND_FAR, 2.3, 0)
		elif second.there():
			if second_step == 2:
				second_step = 3
				second.goal = Vector3(SECOND_FAR, 0.02, 0)
			elif second_step < 2:
				second_waits += delta
				if second_waits < 1.0:  # The moment to jump.
					return
				second_waits = 0.0
				second_step = 1 - second_step
				second.goal = Vector3(SECOND_NEAR if second_step == 1 else SECOND_FAR, 2.3, 0)

	func _show_solved() -> void:
		watch_off = false
		watch_look.visible = false
		step = Step.AT_EXIT
		second_step = 3


func _magnets() -> void:
	var puzzle := TrayPuzzle.new()
	puzzle.name = "Trays"
	puzzle.id = "c6_p25"
	puzzle.clue = "C6_P25_CLUE"
	puzzle.next_place = Vector3(135.6, 0.05, 0.6)
	for x: float in [111.2, 128.2]:
		GreyBox.hole_edge(self, x, 0.0, 5.0)
	GreyBox.solid(self, Vector3(17, 16, 0.5), Vector3(119.7, 15, BACK - 0.25), LAB)
	GreyBox.barrier(self, Vector3(17, 24, 0.5), Vector3(119.7, 20, 2.75))
	GreyBox.solid(self, Vector3(17, 1, 5), Vector3(119.7, -1.2, 0), Color(0.1, 0.12, 0.14))
	for i in 9:  # Broken glass and electricity.
		var line := GreyBox.mesh(self, Vector3(1.5, 0.03, 0.06), Vector3(112.4 + i * 1.85, -1.17, -1.4 + 1.1 * (i % 3)), Color(0.6, 0.85, 1.0), 1.8)
		line.rotation.y = 0.5 if i % 2 else -0.6
	var danger := Area3D.new()
	danger.name = "ElectricFloor"
	danger.collision_layer = 0
	danger.collision_mask = Layers.PLAYER
	var shape := BoxShape3D.new()
	shape.size = Vector3(16.6, 0.7, 5)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	danger.add_child(collider)
	danger.position = Vector3(119.7, -0.9, 0)
	danger.body_entered.connect(func(_body):
		Sounds.play(&"buzz", 4.0)
		Game.caught.call_deferred())
	add_child(danger)
	for name_of: String in ["Tray1", "Tray2"]:
		var tray := FlyingTray.new()
		tray.name = name_of
		tray.position = TrayPuzzle.FIRST_START if name_of == "Tray1" else Vector3(TrayPuzzle.SECOND_FAR, 2.3, 0)
		add_child(tray)
	puzzle.first = get_node("Tray1")
	puzzle.second = get_node("Tray2")
	puzzle.watch_look = GreyBox.mesh(self, Vector3(0.24, 0.1, 0.24), Vector3.ZERO, Color(1.0, 0.85, 0.45), 1.6)
	puzzle.watch_look.visible = false
	for i in 10:
		puzzle.lamps.append(GreyBox.mesh(self, Vector3(0.14, 0.14, 0.06), Vector3(108.0 + i * 0.24, 3.0, BACK + 0.05), ORANGE, 1.6))
	_button("Timer", Vector3(109.2, 0, -1.2), Vector3(0.8, 1.8, 1.8), puzzle.press_button, RED)
	# The place on the tray for his watch.
	var spot := Usable.new()
	spot.name = "WatchSpot"
	spot.size = Vector3(1.8, 1.6, 1.6)
	spot.position.y = 0.05
	spot.used.connect(puzzle.use_watch)
	puzzle.first.add_child(spot)
	GreyBox.mesh(puzzle.first, Vector3(0.5, 0.02, 0.4), Vector3(-0.7, 0.09, -0.5), Color(1.0, 0.85, 0.45), 0.5)
	add_child(puzzle)
	puzzle.start()
	GreyBox.solid(self, Vector3(0.6, 14, 5), Vector3(134.2, 13.5, 0), LAB)
	add_zone(105.6, 134.0, 14.5, 3.4)
	add_lamp(Vector3(109.0, 4.0, 0.0), 1.2, 6.0, ORANGE)
	add_lamp(Vector3(119.2, 5.5, 0.4), 1.5, 9.0, BLUE)


# --- Attack 16 -----------------------------------------------------------------------------------------

func _dark_tv() -> void:
	for i in 3:
		var x := 139.5 + i * 2.6
		GreyBox.mesh(self, Vector3(1.9, 1.5, 0.7), Vector3(x, 1.7, BACK + 0.5), Color(0.3, 0.2, 0.14), 0.05)
		GreyBox.mesh(self, Vector3(1.6, 0.95, 0.5), Vector3(x, 0.48, BACK + 0.5), METAL)
		GreyBox.mesh(self, Vector3(1.55, 1.1, 0.04), Vector3(x, 1.7, BACK + 0.88), Color(0.35, 0.5, 0.5) if i != 1 else Color(0.03, 0.04, 0.06), 0.7 if i != 1 else 0.05)
	var lamp := add_lamp(Vector3(141.0, 4.0, 0.0), 1.6, 8.0, BLUE)
	add_zone(135.0, 146.0, 9.0, 2.4)
	# What he sees in the glass: himself, and then a face above his shoulder.
	var mirror := Node3D.new()
	mirror.position = Vector3(142.1, 1.2, BACK + 0.92)
	GreyBox.mesh(mirror, Vector3(0.26, 0.3, 0.02), Vector3(0, 0.42, 0), Color(0.36, 0.28, 0.24), 0.45)
	GreyBox.mesh(mirror, Vector3(0.34, 0.1, 0.03), Vector3(0, 0.23, 0), Color(0.42, 0.06, 0.07), 0.6)
	GreyBox.mesh(mirror, Vector3(0.4, 0.2, 0.02), Vector3(0, 0.08, 0), Color(0.4, 0.42, 0.48), 0.45)
	var ghost := Node3D.new()
	GreyBox.mesh(ghost, Vector3(0.42, 0.6, 0.02), Vector3(-0.42, 0.55, 0.01), Color(0.01, 0.01, 0.02))
	GreyBox.mesh(ghost, Vector3(0.24, 0.3, 0.02), Vector3(-0.42, 0.62, 0.03), Color(0.78, 0.86, 0.92), 0.9)
	ghost.visible = false
	mirror.add_child(ghost)
	mirror.visible = false
	add_child(mirror)
	var attack := HorrorAttack.new()
	attack.name = "Attack16"
	attack.id = "c6_a16"
	attack.chapter_number = 6
	attack.size = Vector3(1, 6, 8)
	attack.position.x = 141.8
	attack.needs = "c6_p25"
	attack.from = HorrorAttack.From.BEHIND
	attack.ending = HorrorAttack.Ending.DISAPPEARS
	attack.warning_seconds = 2.6
	attack.visual = Creatures.ghost_girl()
	attack.warned.connect(func():
		lamp.visible = false
		Sounds.play(&"click")
		mirror.visible = true
		mirror.position.x = clampf(player.global_position.x, 141.5, 142.6)
		await get_tree().create_timer(1.3, false).timeout
		if is_inside_tree():
			ghost.visible = true)
	attack.escaped.connect(func():
		mirror.visible = false
		await get_tree().create_timer(1.6, false).timeout
		if is_inside_tree():
			lamp.visible = true
			_glass(Vector3(3.4, 0.02, 0.3), Vector3(player.global_position.x + 1.2, 0.02, 0.1), Color(0.5, 0.7, 0.9, 0.5)))
	add_child(attack)


# --- Puzzle 26 --------------------------------------------------------------------------------------------

const STANDS := [149.6, 152.5, 155.4, 166.0, 168.9, 171.8]
const LOCKERS := [158.4, 163.2]


class TvPuzzle:
	extends Puzzle
	signal wrong
	var stands: Array[Holder] = []
	var tvs: Array[OldTv] = []
	var looked := false
	var eye_time := 0.0
	var eye: Node3D
	var lights: Array[Light3D] = []

	func _physics_process(delta: float) -> void:
		super(delta)
		var chapter := Game.chapter
		if chapter == null:
			return
		if not looked:  # After a checkpoint every TV is found again, before it can fall.
			looked = true
			for stand in stands:
				if stand.thing == null:
					stand.find_again(tvs)
		if eye_time > 0.0 and not Game.busy and not Loader.busy:
			_look_for_him(chapter, delta)

	func order() -> Array:
		return stands.map(func(stand): return stand.thing.number if stand.thing else -1)

	func join_wires() -> void:
		if state == State.SOLVED or eye_time > 0.0:
			return
		if order() == [0, 1, 2, 3, 4, 5]:
			solve()
			return
		Sounds.play(&"buzz", 2.0)
		if chapter_is_ready():
			Game.silent_checkpoint()  # His work with the TVs is never lost.
		eye_time = 15.0
		for tv in tvs:
			tv.set_on(false)
		for light in lights:
			light.visible = false
		wrong.emit()

	func chapter_is_ready() -> bool:
		return Game.chapter != null and Game.chapter.player.is_on_floor()

	## Five seconds of dark to hide, then ten seconds of the eye in the window.
	func _look_for_him(chapter: Chapter, delta: float) -> void:
		var before := eye_time
		eye_time -= delta
		if before > 10.0 and eye_time <= 10.0:
			eye.visible = true
			Sounds.play(&"thump", 2.0)
		if eye.visible:
			if fmod(eye_time, 0.8) < delta:
				Sounds.play(&"tick", -4.0)
			eye.global_position.x = lerpf(eye.global_position.x, clampf(chapter.player.global_position.x, 150.0, 171.0), 0.05)
			if eye_time < 9.4 and not chapter.player.hidden:
				eye_time = 0.0
				Game.caught()
				return
		if eye_time <= 0.0:
			eye.visible = false
			for tv in tvs:
				tv.set_on(true)
			for light in lights:
				light.visible = true

	func _show_solved() -> void:
		for i in 6:
			for tv in tvs:
				if tv.number == i:
					stands[i].put(tv)


func _six_tvs() -> void:
	var puzzle := TvPuzzle.new()
	puzzle.name = "SixTvs"
	puzzle.id = "c6_p26"
	puzzle.clue = "C6_P26_CLUE"
	puzzle.next_place = Vector3(168.0, 0.05, 1.0)
	_glass_wall(160.8)
	var pictures := [Memories.morning_classroom(), Memories.clapping(), Memories.watch_gift(),
			Memories.stairs_down(), Memories.machine(false), Memories.machine(true)]
	var begin := [5, 1, 3, 2, 0, 4]
	for i in 6:
		var x: float = STANDS[i]
		GreyBox.mesh(self, Vector3(1.4, 0.8, 0.8), Vector3(x, 0.4, BACK + 0.7), METAL)
		var stand := Holder.new()
		stand.name = "Stand%d" % (i + 1)
		stand.position = Vector3(x, 0, BACK + 0.7)
		stand.hold_at = Vector3(0, 1.24, 0)
		stand.accepts = func(thing: Carryable): return thing is OldTv
		add_child(stand)
		puzzle.stands.append(stand)
		var tv := OldTv.new()
		tv.name = "Tv%d" % (begin[i] + 1)
		tv.number = begin[i]
		tv.picture = pictures[begin[i]]
		tv.position = Vector3(x, 1.24, BACK + 0.7)
		add_child(tv)
		puzzle.tvs.append(tv)
		stand.changed.connect(puzzle.progress)
	# One wire goes from the first stand to the last, from the sun to the moon.
	GreyBox.mesh(self, Vector3(24.6, 0.06, 0.06), Vector3(160.7, 2.2, BACK + 0.1), ORANGE, 0.4)
	GreyBox.mesh(self, Vector3(0.6, 0.6, 0.05), Vector3(148.0, 2.2, BACK + 0.1), Color(1.0, 0.85, 0.35), 1.2)
	var moon := GreyBox.mesh(self, Vector3(0.6, 0.6, 0.05), Vector3(173.4, 2.2, BACK + 0.1), Color(0.6, 0.7, 1.0), 0.8)
	GreyBox.mesh(moon, Vector3(0.42, 0.42, 0.06), Vector3(0.16, 0.12, 0.01), LAB)
	_button("JoinWires", Vector3(175.4, 0, -1.2), Vector3(1.0, 1.8, 1.8), puzzle.join_wires, ORANGE)
	for x: float in LOCKERS:
		var locker := HidingPlace.new()
		locker.name = "Locker%d" % (LOCKERS.find(x) + 1)
		locker.position = Vector3(x, 0, BACK + 0.6)
		add_child(locker)
	# The high window, and the eye behind it.
	GreyBox.mesh(self, Vector3(27, 3.0, 0.06), Vector3(161, 5.6, BACK + 0.04), Color(0.05, 0.08, 0.13), 0.3)
	puzzle.eye = Node3D.new()
	puzzle.eye.position = Vector3(161, 5.6, BACK + 0.2)
	GreyBox.mesh(puzzle.eye, Vector3(3.4, 2.4, 0.06), Vector3.ZERO, Color(0.92, 0.94, 0.9), 0.9)
	GreyBox.mesh(puzzle.eye, Vector3(1.1, 1.5, 0.08), Vector3(0, -0.15, 0.02), Color(0.02, 0.02, 0.03))
	var beam := SpotLight3D.new()
	beam.position.z = 1.0
	beam.rotation.x = -1.0
	beam.light_energy = 8.0
	beam.spot_range = 12.0
	beam.spot_angle = 38.0
	puzzle.eye.add_child(beam)
	puzzle.eye.visible = false
	add_child(puzzle.eye)
	puzzle.lights = [add_lamp(Vector3(152.5, 4.2, 0.2), 1.3, 7.0, BLUE), add_lamp(Vector3(169.0, 4.2, 0.2), 1.3, 7.0, GREEN)]
	add_child(puzzle)
	puzzle.start()
	add_light("c6_tv", Vector3(172.9, 0.7, BACK + 0.35))
	add_zone(146.0, 178.0, 13.0, 3.2)
	_somebody(Vector3(163.9, 4.0, BACK + 0.12), 6.0)
	add_trigger("c6_scene_9_start", 168.0, _scene_9, Vector3(6, 9, 8)).needs = "c6_p26"


# --- Scene 9 -------------------------------------------------------------------------------------------------

func _scene_9() -> void:
	var model := player.model
	var teacher := Creatures.kael()
	teacher.position = Vector3(player.global_position.x + 1.5, 0.0, BACK + 0.35)
	teacher.visible = false
	add_child(teacher)
	await story.play("c6_scene_9", [
		{"close": 0.75},
		{"do": func():
			player.facing = 1.0
			for face: Face in teacher.find_children("*", "Face", true, false):
				face.blinks = false},
		{"feel": &"confused"},
		{"tv": 0.45, "clarity": 0.8, "time": 2.4, "picture": Memories.clapping()},
		{"say": "C6_S9_BEST", "by": &"teacher_tv"},
		{"do": func(): model.act = &"look"},  # He touches the screen.
		{"learn": &"aran"},
		{"close": 1.0},
		{"feel": &"happy", "tears": true},
		{"say": "C6_S9_NAME", "by": &"aran"},
		{"memory": 50.0},
		{"wait": 2.2},
		{"do": func():
			model.act = &""
			teacher.visible = true
			Sounds.play(&"breath", -6.0)},
		{"close": 0.35},
		{"wait": 1.3},  # The smile disappears slowly.
		{"feel": &"calm", "tears": true},
		{"wait": 1.3},
		{"learn": &"kael"},
		{"close": 0.85},
		{"feel": &"sad", "tears": true},
		{"say": "C6_S9_KAEL", "by": &"aran"},
		{"close": 0.4},
		{"say": "C6_S9_SLEPT", "by": &"kael", "pause": 1.4},
		{"feel": &"angry", "tears": true},
		{"close": 0.95},
		{"say": "C6_S9_WHY", "by": &"aran"},
		{"say": "C6_S9_ASK", "by": &"kael", "pause": 1.4},
		{"tv": 0.45, "clarity": 0.9, "time": 3.4, "picture": Memories.machine(true)},
		{"do": func():
			teacher.visible = false
			model.act = &"look"},  # At his own hands.
		{"feel": &"surprise"},
		{"close": 1.0},
		{"wait": 2.6},
	])
	if is_inside_tree():
		await Hud.fade_to_dark(1.4)
		Game.finish_chapter()
