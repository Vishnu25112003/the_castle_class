class_name TurningRoom
extends Puzzle
## A classroom that rolls over like a wheel. Every place in it is kept as a place
## in the room, so a thing always falls straight from the floor to the ceiling.
## `along` is that place: 0 is the middle, and plus is to the right when normal.

const HIGH := 7.0
const HALF := 11.0
const SAND := 60.0
const CLOCK := 0.0
const CURTAIN := 4.0
const GLASS := -6.0
const DOOR := 9.3
const NEAR_GLASS := 0.7
const NEAR_DOOR := 1.1

var flipped := false
var turning := false
var broken := false
var sand := -1.0  ## Below zero: the clock does not run yet.
var turns := 0
var room := Node3D.new()
var book: PushBlock
var key: Carryable
var glass: StaticBody3D
var holding := false
var _soon := -1.0
var _top: MeshInstance3D
var _bottom: MeshInstance3D


func _ready() -> void:
	room.position.y = HIGH * 0.5
	add_child(room)
	for i in 2:  # The floor and the ceiling are the same size.
		var side := 1.0 if i == 0 else -1.0
		GreyBox.solid(room, Vector3(HALF * 2.0, 1, 5), Vector3(0, -HIGH * 0.5 if i == 0 else HIGH * 0.5 + 1.0, 0),
				Color(0.36, 0.33, 0.3) if i == 0 else Color(0.34, 0.37, 0.43))
		GreyBox.solid(room, Vector3(0.6, HIGH, 5), Vector3(side * (HALF + 0.3), HIGH * 0.5, 0), GreyBox.WALL)
	GreyBox.solid(room, Vector3(HALF * 2.0, HIGH, 0.5), Vector3(0, HIGH * 0.5, -2.75), Color(0.22, 0.24, 0.3))
	GreyBox.barrier(room, Vector3(HALF * 2.0, HIGH, 0.5), Vector3(0, HIGH * 0.5, 2.75))
	var floor_y := -HIGH * 0.5
	for i in 21:  # Wide cracks between the old boards. A key is lost in them.
		if absf(i - 10.0 - DOOR) > NEAR_DOOR:
			GreyBox.mesh(room, Vector3(0.09, 0.02, 5), Vector3(i - 10.0, floor_y + 0.012, 0), Color(0.02, 0.02, 0.03))
	GreyBox.mesh(room, Vector3(NEAR_DOOR * 2.0, 0.03, 2.6), Vector3(DOOR, floor_y + 0.015, -0.6), Color(0.5, 0.2, 0.18), 0.15)
	for x: float in [-9.0, -7.4, -3.0, 2.0, 6.6]:  # Desks, fixed to the floor.
		GreyBox.mesh(room, Vector3(1.1, 0.12, 0.6), Vector3(x, floor_y + 0.9, -2.1), GreyBox.FURNITURE)
		for side: float in [-0.45, 0.45]:
			GreyBox.mesh(room, Vector3(0.1, 0.9, 0.5), Vector3(x + side, floor_y + 0.45, -2.1), GreyBox.FURNITURE)
	GreyBox.mesh(room, Vector3(5.0, 1.9, 0.08), Vector3(-4.2, -0.6, -2.45), Color(0.1, 0.2, 0.16), 0.08)
	GreyBox.mesh(room, Vector3(1.7, 3.2, 0.1), Vector3(DOOR, floor_y + 1.6, -2.44), Color(0.36, 0.25, 0.17), 0.12)
	GreyBox.mesh(room, Vector3(0.14, 0.2, 0.1), Vector3(DOOR - 0.55, floor_y + 1.4, -2.36), Color(0.8, 0.65, 0.3), 0.6)
	GreyBox.mesh(room, Vector3(0.9, HIGH, 0.14), Vector3(CURTAIN, 0, -1.9), Color(0.5, 0.14, 0.14), 0.14)
	# The sand clock reaches from the floor to the ceiling.
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(room, Vector3(1.9, 0.25, 1.0), Vector3(CLOCK, side * (HIGH * 0.5 - 0.13), -1.7), Color(0.4, 0.28, 0.16), 0.1)
		GreyBox.mesh(room, Vector3(0.12, HIGH, 0.12), Vector3(CLOCK + side * 0.8, 0, -1.7), Color(0.4, 0.28, 0.16), 0.1)
	_top = GreyBox.mesh(self, Vector3(1.0, 1.0, 0.6), Vector3.ZERO, Color(0.9, 0.75, 0.4), 0.5)
	_bottom = GreyBox.mesh(self, Vector3(1.0, 1.0, 0.6), Vector3.ZERO, Color(0.9, 0.75, 0.4), 0.5)
	glass = GreyBox.solid(room, Vector3(0.9, 0.7, 0.9), Vector3(GLASS, HIGH * 0.5, 0.3), Color(0.55, 0.75, 0.85))
	(glass.get_child(1) as MeshInstance3D).material_override = GreyBox.material(Color(0.6, 0.8, 0.9, 0.35), 0.35)
	(glass.get_child(1) as MeshInstance3D).material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	GreyBox.mesh(glass, Vector3(0.4, 0.12, 0.12), Vector3(0, 0.1, 0), Color(1.0, 0.8, 0.3), 1.6)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(0.7, 0.85, 1.0)
	lamp.light_energy = 0.9
	lamp.omni_range = 3.5
	lamp.position = Vector3(GLASS, HIGH * 0.5 - 1.2, 0.8)
	room.add_child(lamp)
	_use_at(CLOCK, "SandClock", _turn_soon)
	_use_at(CURTAIN, "Curtain", _hold_curtain)
	_use_at(DOOR, "ClassDoor", func(): Sounds.play(&"thump", -8.0))
	(get_node("ClassDoor") as Usable).set_meta("takes", self)
	_show_sand()


func _use_at(place: float, title: String, action: Callable) -> void:
	var usable := Usable.new()
	usable.name = title
	usable.size = Vector3(1.2, 2.0, 1.6)
	usable.set_meta("along", place)
	usable.used.connect(action)
	add_child(usable)
	usable.position = Vector3(place, 0, -1.4)


## From a place in the room to x in the world, and back. It is the same sum.
func x_of(place: float) -> float:
	return global_position.x + (-place if flipped else place)


func along(x: float) -> float:
	return (x - global_position.x) * (-1.0 if flipped else 1.0)


## The key in the lock.
func take(thing: Carryable, _where: Node3D) -> bool:
	if thing != key or flipped or turning or state != State.ACTIVE:
		return false
	thing.queue_free()
	key = null
	Sounds.play(&"click")
	solve()
	return true


func _turn_soon() -> void:
	if turning or _soon > 0.0 or state != State.ACTIVE:
		return
	_soon = 4.0
	Sounds.play(&"creak")
	progress()


func _hold_curtain() -> void:
	var player := Game.chapter.player
	if turning or holding or player.carried:
		return
	holding = true
	player.hold_still()
	player.global_position = Vector3(x_of(CURTAIN), global_position.y + 0.05, -1.35)


func _physics_process(delta: float) -> void:
	super(delta)
	if state != State.ACTIVE or Game.chapter == null or Game.busy or Loader.busy or turning:
		return
	var player := Game.chapter.player
	if absf(player.global_position.x - global_position.x) > HALF + 1.0:
		return
	if holding and player.control and (Input.is_action_just_pressed("jump") or (Input.is_action_just_pressed("grab") and player.state_time() > 0.3)):
		holding = false
		player.let_go()
	var before := maxf(sand, _soon)
	if _soon > 0.0:
		_soon -= delta
		if _soon <= 0.0:
			_turn()
			return
	elif sand > 0.0:
		sand -= delta
		if sand <= 0.0:
			_turn()
			return
	var left := _soon if _soon > 0.0 else sand
	if left > 0.0 and left < 8.0 and floori(left * 2.0) != floori(before * 2.0):
		Sounds.play(&"click", lerpf(-2.0, -14.0, left / 8.0))
	_show_sand()


func _show_sand() -> void:
	var part := clampf(sand / SAND, 0.0, 1.0) if sand >= 0.0 else 1.0
	_top.visible = part > 0.01
	_bottom.visible = part < 0.99
	_top.scale.y = maxf(0.01, part * 2.6)
	_top.position = Vector3(CLOCK, HIGH * 0.5 + 0.1 + part * 1.3, -1.7)
	_bottom.scale.y = maxf(0.01, (1.0 - part) * 2.6)
	_bottom.position = Vector3(CLOCK, 0.3 + (1.0 - part) * 1.3, -1.7)


## Everything that is loose falls. What is fixed to the room stays.
func _turn() -> void:
	turning = true
	_soon = -1.0
	turns += 1
	var player := Game.chapter.player
	var soft := holding
	player.control = false
	if player.state == Player.State.PUSH:
		player.let_go_of_block()
	if player.carried:  # He needs both hands now.
		var dropped := player.carried
		player.carried = null
		dropped.let_go(player.global_position + Vector3(0, 0.3, 0.5), Vector3.ZERO)
	var book_at := along(book.global_position.x)
	var key_at := along(key.global_position.x) if key else 0.0
	var things: Array[Node3D] = [book]
	if key:
		things.append(key)
	for thing in things:
		thing.set_physics_process(false)
		if thing is Carryable:
			thing.pick_up()
	Sounds.play(&"creak", 2.0)
	Sounds.play(&"step", 2.0)
	var gentle: bool = Settings.read("less_motion") or not soft
	if not soft:  # He falls, and wakes up beside the curtain.
		player.hold_still()
	if gentle:
		await Hud.fade_to_dark(0.4)
	else:
		var from := room.rotation.z
		var time := 0.0
		_top.visible = false
		_bottom.visible = false
		while time < 1.7 and is_inside_tree():
			time += get_physics_process_delta_time()
			var angle := PI * smoothstep(0.0, 1.0, time / 1.7)
			room.rotation.z = from + angle
			var middle := room.global_position
			var hang := Vector3(x_of(CURTAIN), global_position.y + 0.05, 0) - middle
			player.global_position = middle + hang.rotated(Vector3.BACK, angle) * Vector3(1, 0.86, 1) + Vector3(0, 0, -1.35)
			for thing in things:
				var at := book_at if thing == book else key_at
				var low := Vector3(x_of(at), global_position.y + (0.42 if thing == book else 0.2), 0) - middle
				thing.global_position = middle + low.rotated(Vector3.BACK, angle) + Vector3(0, 0, 0.3)
			await get_tree().physics_frame
	if not is_inside_tree():
		return
	flipped = not flipped
	room.rotation.z = PI if flipped else 0.0
	sand = SAND
	for title: String in ["SandClock", "Curtain", "ClassDoor"]:
		var usable: Usable = get_node(title)
		usable.global_position.x = x_of(usable.get_meta("along"))
	# He slides down the curtain, and the loose things fall.
	var floor_y := global_position.y
	player.global_position = Vector3(x_of(CURTAIN), floor_y + (0.05 if gentle else HIGH - 2.0), -1.35)
	var fall := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	if not gentle:
		fall.tween_property(player, "global_position:y", floor_y + 0.05, 1.1)
	book.global_position = Vector3(x_of(book_at), floor_y + HIGH - 0.6, 0.3)
	fall.tween_property(book, "global_position:y", floor_y + 0.42, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	if key:
		key.global_position = Vector3(x_of(key_at), floor_y + HIGH - 0.4, 0.3)
		fall.tween_property(key, "global_position:y", floor_y + 0.2, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	fall.tween_interval(1.1)
	if gentle:
		Hud.fade_from_dark(0.4)
	await fall.finished
	if not is_inside_tree():
		return
	Sounds.play(&"thump", 0.0)
	for thing in things:
		thing.set_physics_process(true)
		thing.reset_physics_interpolation()
	if key:
		_key_landed(key_at)
	if flipped and not broken and absf(book_at - GLASS) < NEAR_GLASS:
		_break_glass()
	elif flipped and not broken and absf(book_at - GLASS) < 1.2:
		book.global_position.x = x_of(GLASS + 1.3 * signf(book_at - GLASS + 0.001))  # Beside the box, never in it.
	holding = false
	player.let_go()
	player.control = true
	if not soft:
		player.shake()
	turning = false
	progress()


func _break_glass() -> void:
	broken = true
	Sounds.play(&"glass", 2.0)
	glass.queue_free()
	key = Carryable.new()
	key.name = "Key"
	for axis: String in ["x", "y", "z"]:
		key.set("axis_lock_angular_" + axis, true)
	GreyBox.fill(key, Vector3(0.45, 0.14, 0.16), Color(1.0, 0.8, 0.3))
	(key.get_child(1) as MeshInstance3D).material_override = GreyBox.material(Color(1.0, 0.8, 0.3), 1.2)
	add_child(key)
	key.global_position = Vector3(x_of(GLASS + 1.3), global_position.y + 0.3, 0.6)


## On the normal floor a key is lost in the cracks, but not on the carpet
## beside the door. A lost key lies on the ceiling again, where it came from.
func _key_landed(place: float) -> void:
	if not flipped and absf(place - DOOR) > NEAR_DOOR:
		Sounds.play(&"click", 2.0)
		key.global_position = Vector3(x_of(GLASS + 1.3), global_position.y + HIGH - 0.2, 0.6)
		key.visible = true
		return  # It stays there, held by the ceiling, until the next turn.
	key.let_go(key.global_position, Vector3.ZERO)


func _show_solved() -> void:
	flipped = false
	sand = -1.0
	room.rotation.z = 0.0
	if glass and is_instance_valid(glass) and not broken:
		glass.queue_free()
		broken = true
