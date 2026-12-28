extends SceneTree
## Makes the memory pictures. Each one is a small stage with the people of the game.
## It needs a window, because the pictures are photographed:
## (Godot first says that it does not find "Game". That is normal: the script starts before it.)
## godot --path . --resolution 1280x720 -s art_source/make_memories.gd -- [folder] [part/parts]

const GREY := Color(0.3, 0.31, 0.35)
const GOLD := Color(0.9, 0.7, 0.3)
const WARM := Color(1.0, 0.8, 0.52)
const COLD := Color(0.55, 0.7, 1.0)
const METAL := Color(0.3, 0.33, 0.38)
const TROUSERS := Color(0.13, 0.14, 0.2)
const SCARF := Color(0.8, 0.07, 0.08)

var stage: Node3D
var camera: Camera3D
var air: Environment


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var words := OS.get_cmdline_user_args()
	var folder := words[0] if words.size() > 0 else "res://props/memories"
	var part := words[1].split("/") if words.size() > 1 else PackedStringArray(["0", "1"])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	GreyBox.clean = true
	var all := {
		"watch_gift": watch_gift, "tall_shape": tall_shape, "sunny_day": sunny_day,
		"shouting_girl": shouting_girl, "running_in_rain": running_in_rain,
		"morning_classroom": morning_classroom, "clapping": clapping, "stairs_down": stairs_down,
		"machine_off": machine.bind(false), "machine_on": machine.bind(true), "nila": nila,
		"radio_lesson": radio_lesson, "sad_teacher": sad_teacher,
		"empty_chairs_1": empty_chairs.bind(1), "empty_chairs_2": empty_chairs.bind(2),
		"empty_chairs_3": empty_chairs.bind(3), "empty_chairs_4": empty_chairs.bind(4),
		"sleeping_students": sleeping_students, "stolen_lights": stolen_lights,
		"the_chair": the_chair.bind(false), "the_chair_sparks": the_chair.bind(true),
		"second_chair": second_chair, "happy_father": happy_father, "empty_bed": empty_bed,
		"funny_show_1": funny_show.bind(false), "funny_show_2": funny_show.bind(true),
		"school_photo": school_photo,
	}
	var number := 0
	for title: String in all:
		number += 1
		if number % int(part[1]) != int(part[0]):
			continue
		seed(7)
		_new_stage()
		all[title].call()
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if title == "tall_shape":  # Nothing is clear.
			image.resize(26, 15, Image.INTERPOLATE_LANCZOS)
			image.resize(640, 360, Image.INTERPOLATE_CUBIC)
		image.resize(640, 360, Image.INTERPOLATE_LANCZOS)
		image.save_png(folder.path_join(title + ".png"))
		stage.free()
	quit()


func _new_stage() -> void:
	stage = Node3D.new()
	root.add_child(stage)
	camera = Camera3D.new()
	stage.add_child(camera)
	camera.current = true
	air = Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	air.glow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = air
	stage.add_child(world)


func _view(from: Vector3, to: Vector3, wide := 40.0) -> void:
	camera.fov = wide
	camera.look_at_from_position(from, to)


func _air(back: Color, light: Color, strength: float) -> void:
	air.background_color = back
	air.ambient_light_color = light
	air.ambient_light_energy = strength


func _sun(turn: Vector3, color: Color, strength: float) -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = turn
	sun.light_color = color
	sun.light_energy = strength
	sun.shadow_enabled = true
	stage.add_child(sun)


func _lamp(place: Vector3, color: Color, strength: float, far := 8.0) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = place
	lamp.light_color = color
	lamp.light_energy = strength
	lamp.omni_range = far
	lamp.shadow_enabled = true
	stage.add_child(lamp)


func _box(size: Vector3, place: Vector3, color: Color, glow := 0.0, parent: Node3D = null) -> MeshInstance3D:
	return GreyBox.mesh(parent if parent else stage, size, place, color, glow)


func _ball(size: Vector3, place: Vector3, color: Color, glow := 0.0, parent: Node3D = null) -> MeshInstance3D:
	return Face.ball(parent if parent else stage, size, place, color, glow)


func _bar(from: Vector3, to: Vector3, thick: float, color: Color, glow := 0.0, parent: Node3D = null) -> void:
	SchoolThings.round_bar(parent if parent else stage, from, to, thick, color, -1.0, glow)


func _room(wall: Color, floor_color: Color, back := -2.0) -> void:
	_box(Vector3(16, 0.2, 12), Vector3(0, -0.1, 2), floor_color)
	_box(Vector3(16, 6, 0.2), Vector3(0, 3, back - 0.1), wall)


func _window(place: Vector3, size: Vector2, sky: Color, glow := 1.2) -> void:
	_box(Vector3(size.x, size.y, 0.04), place, sky, glow)
	var wood := Color(0.42, 0.29, 0.18)
	for i in 3:
		_box(Vector3(0.07, size.y + 0.1, 0.1), place + Vector3((i - 1) * size.x * 0.5, 0, 0.04), wood)
		_box(Vector3(size.x + 0.1, 0.07, 0.1), place + Vector3(0, (i - 1) * size.y * 0.5, 0.04), wood)


func _put(who: Person, place: Vector3, look: float, arms := Vector2.ZERO, legs := Vector2.ZERO, feeling := &"calm", out := Vector2.ZERO) -> Person:
	stage.add_child(who)
	who.set_physics_process(false)
	who.position = place
	who.rotation.y = deg_to_rad(look)
	for i in 2:
		who._arms[i].rotation = Vector3(out[i] * (1 if i == 0 else -1), 0, arms[i])
		who._legs[i].rotation.z = legs[i]
	who.head.stop(feeling)
	if feeling in [&"happy", &"laugh"]:
		_smile(who.head, feeling == &"laugh")
	return who


## A soft smile in one piece, because these faces are seen from near.
func _smile(face: Face, open: bool) -> void:
	for piece in face._mouth:
		piece.scale = Vector3.ZERO
		piece.layers = 0
	if open:
		_ball(Vector3(0.03, 0.06, 0.09), Vector3(0.104, -0.088, 0), Color(0.3, 0.08, 0.08), 0.0, face)
		_ball(Vector3(0.03, 0.02, 0.075), Vector3(0.109, -0.07, 0), Color(0.95, 0.95, 0.92), 0.0, face)
		return
	var last := Vector3.ZERO
	for k in 9:
		var side := (k - 4) / 4.0
		var place := Vector3(0.117 - 0.014 * side * side, -0.094 + 0.021 * side * side, side * 0.047)
		if k > 0:
			_bar(last, place, 0.0055, Color(0.42, 0.13, 0.12), 0.0, face)
		last = place


## Sitting, with bent knees. The seat is 0.4 high for a person of size 1.
func _seat(who: Person, legs: Color) -> void:
	who._body.position.y = 0.48
	for i in 2:
		who._legs[i].visible = false
		var side := -0.09 if i == 0 else 0.09
		_bar(Vector3(0, 0.46, side), Vector3(0.38, 0.46, side), 0.066, legs, 0.0, who)
		_bar(Vector3(0.38, 0.46, side), Vector3(0.4, 0.06, side), 0.058, legs, 0.0, who)
		_ball(Vector3(0.22, 0.09, 0.11), Vector3(0.45, 0.045, side), Color(0.08, 0.06, 0.05), 0.0, who)


## The boy with the red scarf. The watch is on one arm: 0 or 1.
func _boy(watch := -1) -> Person:
	var boy := Person.make(1.0, Color(0.86, 0.87, 0.9), TROUSERS)
	for i in 3:
		_ball(Vector3(0.28 - i * 0.03, 0.085, 0.28 - i * 0.03), Vector3(0, 0.48 + i * 0.037, 0), SCARF, 0.1, boy._body)
	for i in 3:
		_box(Vector3(0.035, 0.12, 0.08), Vector3(-0.13 - i * 0.02, 0.42 - i * 0.1, 0.08), SCARF, 0.1, boy._body)
	if watch >= 0:
		_ball(Vector3(0.12, 0.035, 0.12), Vector3(0, -0.38, 0), Color(0.3, 0.18, 0.1), 0.0, boy._arms[watch])
		_ball(Vector3(0.09, 0.09, 0.14), Vector3(0, -0.38, 0), GOLD, 0.7, boy._arms[watch])
	return boy


func _glasses(man: Person) -> void:
	for side: float in [-1.0, 1.0]:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.03
		ring.outer_radius = 0.037
		var frame := MeshInstance3D.new()
		frame.mesh = ring
		frame.material_override = GreyBox.material(Color(0.4, 0.4, 0.43))
		frame.rotation.z = PI * 0.5
		frame.position = Vector3(0.132, 0.016, side * 0.048)
		man.head.add_child(frame)


func _table(x: float, z: float, wide: float, high := 0.72, deep := 0.6) -> void:
	var wood := Color(0.45, 0.3, 0.18)
	_box(Vector3(wide, 0.05, deep), Vector3(x, high, z), wood)
	for side: float in [-0.5, 0.5]:
		for near: float in [-0.4, 0.4]:
			_box(Vector3(0.05, high, 0.05), Vector3(x + side * (wide - 0.1), high * 0.5, z + near * deep), wood)


## A plain chair. `turn` is the way that the person looks.
func _chair(place: Vector3, turn: float, color := Color(0.4, 0.26, 0.15)) -> void:
	var chair := Node3D.new()
	chair.position = place
	chair.rotation.y = deg_to_rad(turn)
	stage.add_child(chair)
	_box(Vector3(0.4, 0.05, 0.4), Vector3(0, 0.38, 0), color, 0.0, chair)
	_box(Vector3(0.04, 0.24, 0.4), Vector3(-0.2, 0.76, 0), color, 0.0, chair)
	for x: float in [-0.18, 0.18]:
		for z: float in [-0.17, 0.17]:
			_box(Vector3(0.04, 0.38 if x > 0.0 else 0.88, 0.04), Vector3(x, 0.19 if x > 0.0 else 0.44, z), color, 0.0, chair)


func _radio(place: Vector3, turn := 0.0) -> Node3D:
	var radio := Node3D.new()
	radio.position = place
	radio.rotation.y = turn
	stage.add_child(radio)
	_box(Vector3(0.44, 0.27, 0.16), Vector3(0, 0.135, 0), Color(0.5, 0.17, 0.12), 0.0, radio)
	_ball(Vector3(0.18, 0.18, 0.04), Vector3(-0.1, 0.13, 0.08), Color(0.75, 0.66, 0.45), 0.0, radio)
	_box(Vector3(0.14, 0.05, 0.02), Vector3(0.11, 0.19, 0.08), WARM, 1.0, radio)
	_ball(Vector3(0.05, 0.05, 0.04), Vector3(0.11, 0.09, 0.085), Color(0.8, 0.75, 0.6), 0.0, radio)
	_bar(Vector3(0.18, 0.27, 0), Vector3(0.32, 0.62, 0), 0.007, Color(0.8, 0.8, 0.82), 0.0, radio)
	return radio


func _machine(place: Vector3, on: bool, size := 1.0) -> void:
	var it := Node3D.new()
	it.position = place
	it.scale = Vector3.ONE * size
	stage.add_child(it)
	_box(Vector3(3.6, 2.6, 0.9), Vector3(0, 1.3, 0), METAL, 0.0, it)
	for side: float in [-1.0, 1.0]:
		_bar(Vector3(side * 2.1, 0, 0), Vector3(side * 2.1, 3.0, 0), 0.32, Color(0.24, 0.26, 0.31), 0.0, it)
		for i in 4:
			_bar(Vector3(side * 2.1, 0.4 + i * 0.7, 0), Vector3(side * 2.1, 0.48 + i * 0.7, 0), 0.36, Color(0.45, 0.34, 0.2), 0.0, it)
		_bar(Vector3(side * 2.1, 2.9, 0), Vector3(side * 0.9, 3.4, 0), 0.07, Color(0.45, 0.34, 0.2), 0.0, it)
	_box(Vector3(1.5, 0.9, 0.1), Vector3(0, 1.75, 0.46), Color(0.1, 0.11, 0.14), 0.0, it)
	for i in 15:
		var color: Color = [WARM, Color(1.0, 0.6, 0.25), COLD][i % 3]
		_ball(Vector3(0.17, 0.17, 0.1), Vector3(-0.56 + (i % 5) * 0.28, 1.47 + (i / 5) * 0.28, 0.51), color if on else Color(0.09, 0.09, 0.11), 2.6 if on else 0.0, it)
	for side: float in [-1.0, 1.0]:
		_ball(Vector3(0.56, 0.56, 0.12), Vector3(side * 1.25, 1.75, 0.45), GOLD if on else Color(0.2, 0.2, 0.22), 0.7 if on else 0.0, it)
		_box(Vector3(0.03, 0.2, 0.03), Vector3(side * 1.25, 1.83, 0.52), Color(0.1, 0.08, 0.06), 0.0, it).rotation.z = 0.5 if on else 1.4
	for i in 6:
		_bar(Vector3(-1.5 + i * 0.6, 0.9, 0.48), Vector3(-1.4 + i * 0.6, 0.0, 0.7 + 0.1 * (i % 2)), 0.025, [Color(0.5, 0.15, 0.1), Color(0.12, 0.12, 0.14)][i % 2], 0.0, it)


## The chair of the machine: a high back, arms, and wires to a metal cap.
func _machine_chair(place: Vector3, turn: float) -> void:
	var chair := Node3D.new()
	chair.position = place
	chair.rotation.y = deg_to_rad(turn)
	stage.add_child(chair)
	_box(Vector3(0.55, 0.1, 0.56), Vector3(0.05, 0.36, 0), METAL, 0.0, chair)
	_box(Vector3(0.1, 1.35, 0.5), Vector3(-0.27, 0.95, 0), METAL, 0.0, chair)
	_box(Vector3(0.3, 0.36, 0.3), Vector3(0, 0.16, 0), Color(0.2, 0.21, 0.25), 0.0, chair)
	for side: float in [-0.31, 0.31]:
		_box(Vector3(0.5, 0.06, 0.08), Vector3(0.05, 0.62, side), METAL, 0.0, chair)


func _cap(who: Person) -> void:
	_ball(Vector3(0.33, 0.2, 0.32), Vector3(-0.01, 0.1, 0), Color(0.72, 0.74, 0.8), 0.0, who.head)
	_ball(Vector3(0.36, 0.05, 0.35), Vector3(-0.01, 0.075, 0), GOLD, 0.2, who.head)
	for i in 3:
		_bar(Vector3(-0.02, 0.18, (i - 1) * 0.07), Vector3(-0.35, 1.2, (i - 1) * 0.3), 0.012, Color(0.5, 0.2, 0.12), 0.1, who.head)
	_ball(Vector3.ONE * 0.06, Vector3(0, 0.21, 0), COLD, 2.0, who.head)


## An arm with an open hand. It points along +x of its own holder.
func _hand(place: Vector3, turn: Vector3, sleeve: Color) -> void:
	var hand := Node3D.new()
	hand.position = place
	hand.rotation = turn
	stage.add_child(hand)
	_bar(Vector3(-2.4, 0, 0), Vector3(-0.5, 0, 0), 0.24, sleeve, 0.0, hand)
	_bar(Vector3(-0.56, 0, 0), Vector3(-0.42, 0, 0), 0.26, sleeve.lightened(0.15), 0.0, hand)
	_skin(Vector3(-0.45, 0, 0), Vector3(-0.15, 0, 0), 0.13, hand)
	_ball(Vector3(0.56, 0.2, 0.46), Vector3(0.04, 0, 0), Person.SKIN, 0.0, hand)
	for i in 4:
		var z := -0.16 + i * 0.107
		_skin(Vector3(0.2, 0.0, z), Vector3(0.44, 0.05, z * 1.1), 0.052, hand)
		_skin(Vector3(0.44, 0.05, z * 1.1), Vector3(0.58 - 0.05 * absf(i - 1.5), 0.13, z * 1.1), 0.046, hand)
	_skin(Vector3(-0.05, 0.02, 0.2), Vector3(0.18, 0.12, 0.33), 0.055, hand)


## Skin is smooth, with no surface picture.
func _skin(from: Vector3, to: Vector3, thick: float, parent: Node3D) -> void:
	SchoolThings.round_bar(parent, from, to, thick, Person.SKIN).material_override = GreyBox.material(Person.SKIN)


func watch_gift() -> void:
	_air(Color(0.05, 0.045, 0.05), Color(0.6, 0.6, 0.75), 0.35)
	_box(Vector3(12, 7, 0.2), Vector3(0, 0, -3), Color(0.2, 0.17, 0.16))
	_hand(Vector3(-0.38, -0.2, 0), Vector3(0.45, 0, 0.1), GREY)
	_hand(Vector3(1.15, -0.5, 0.05), Vector3(0.45, PI, -0.1), Color(0.85, 0.86, 0.9))
	var watch := Node3D.new()
	watch.position = Vector3(-0.02, 0.16, 0.12)
	watch.rotation = Vector3(1.0, 0.0, 0.12)
	watch.scale = Vector3.ONE * 1.25
	stage.add_child(watch)
	for side: float in [-1.0, 1.0]:  # A soft strap that hangs over the hand.
		for k in 12:
			var far := 0.19 + k * 0.028
			_ball(Vector3(0.06, 0.03, 0.15), Vector3(side * far, -0.03 - 0.0035 * k * k * 0.6, 0.0014 * k * k), Color(0.42, 0.22, 0.1), 0.0, watch)
	_bar(Vector3(0, -0.03, 0), Vector3(0, 0.05, 0), 0.21, GOLD, 0.15, watch)
	_bar(Vector3(0, 0.05, 0), Vector3(0, 0.056, 0), 0.175, Color(0.95, 0.94, 0.88), 0.35, watch)
	for i in 12:
		_ball(Vector3.ONE * 0.018, Vector3(cos(i * TAU / 12) * 0.145, 0.06, sin(i * TAU / 12) * 0.145), Color(0.15, 0.1, 0.08), 0.0, watch)
	_bar(Vector3(0, 0.065, 0), Vector3(0.05, 0.065, -0.1), 0.009, Color.BLACK, 0.0, watch)
	_bar(Vector3(0, 0.065, 0), Vector3(-0.08, 0.065, -0.03), 0.011, Color.BLACK, 0.0, watch)
	_lamp(Vector3(-1.2, 2.2, 2.0), WARM, 2.6)
	_view(Vector3(0.3, 0.85, 2.7), Vector3(0.3, -0.12, 0))


func tall_shape() -> void:
	_air(Color(0.05, 0.06, 0.08), COLD, 0.05)
	for i in 9:  # Weak light behind him, like fog.
		_ball(Vector3(2.0 + i * 1.1, 1.2 + i * 0.55, 0.02), Vector3(0.5, 0.9, -1.5 - i * 0.05), Color(0.27, 0.31, 0.4).lerp(Color(0.05, 0.06, 0.08), i / 9.0), 0.45 * (1.0 - i / 9.0))
	_put(Person.teacher(), Vector3.ZERO, -90)
	_view(Vector3(0, 1.0, 4.2), Vector3(0, 1.0, 0))


func sunny_day() -> void:
	_air(Color(0.55, 0.77, 0.96), Color(0.8, 0.88, 1.0), 0.5)
	_sun(Vector3(-42, 35, 0), Color(1.0, 0.9, 0.68), 1.05)
	_box(Vector3(60, 0.2, 40), Vector3(0, -0.1, -8), Color(0.5, 0.62, 0.28))
	_box(Vector3(60, 0.22, 3.4), Vector3(0, -0.1, 0.6), Color(0.78, 0.64, 0.42))
	_box(Vector3(8.5, 3.4, 2), Vector3(-3.2, 1.7, -9), Color(0.93, 0.84, 0.66))
	_box(Vector3(9.0, 0.35, 2.6), Vector3(-3.2, 3.5, -9), Color(0.66, 0.28, 0.18))
	for i in 10:
		_box(Vector3(0.85, 0.75, 0.1), Vector3(-6.4 + (i % 5) * 1.6, 0.95 + (i / 5) * 1.4, -7.98), Color(0.4, 0.58, 0.75))
	_bar(Vector3(4.7, 0, -5), Vector3(4.7, 1.9, -5), 0.2, Color(0.4, 0.27, 0.16))
	for i in 7:
		_ball(Vector3.ONE * randf_range(1.3, 2.0), Vector3(4.7 + randf_range(-1, 1), 2.6 + randf_range(-0.5, 0.8), -5 + randf_range(-0.5, 0.5)), Color(0.28, 0.5, 0.2))
	_put(Person.student(0), Vector3(-2.3, 0, 0.2), -25, Vector2(1.0, -1.0), Vector2(0.7, -0.7), &"laugh")
	_put(Person.student(1), Vector3(-1.1, 0, -0.5), -20, Vector2(-1.0, 1.2), Vector2(-0.7, 0.7), &"laugh")
	_put(Person.student(2), Vector3(0.5, 0.2, 0.0), -90, Vector2(2.7, 2.7), Vector2(0.2, -0.3), &"laugh", Vector2(0.4, 0.4))
	_put(Person.student(3), Vector3(2.0, 0, -0.3), 200, Vector2(1.6, 0.6), Vector2(0.5, -0.5), &"laugh")
	_ball(Vector3.ONE * 0.3, Vector3(1.2, 1.75, -0.1), Color(0.95, 0.35, 0.2))
	_view(Vector3(0, 1.4, 5.4), Vector3(0, 1.15, 0), 44)


func shouting_girl() -> void:
	_air(Color(0.05, 0.055, 0.07), COLD, 0.3)
	var girl := _put(Person.tara(), Vector3.ZERO, -90)
	girl.head._now = [0.004, 0.55, 0.62, 0.95, 0.0, -0.7]
	girl.head._process(0.0)
	girl.head.set_process(false)
	for piece in girl.head._mouth:
		piece.visible = false
	_ball(Vector3(0.03, 0.105, 0.085), Vector3(0.1, -0.098, 0), Color(0.2, 0.04, 0.05), 0.0, girl.head)
	_ball(Vector3(0.03, 0.03, 0.05), Vector3(0.106, -0.132, 0), Color(0.55, 0.2, 0.2), 0.0, girl.head)
	for side: float in [-1.0, 1.0]:  # Red eyes and wet cheeks.
		_ball(Vector3(0.026, 0.042, 0.06), Vector3(0.1, 0.004, side * 0.049), Color(0.66, 0.38, 0.32), 0.0, girl.head)
		_ball(Vector3(0.012, 0.085, 0.008), Vector3(0.106, -0.045, side * 0.062), Color(0.75, 0.85, 0.95), 0.2, girl.head)
	_lamp(Vector3(-0.8, 2.1, 1.2), Color(0.85, 0.9, 1.0), 1.5)
	_view(Vector3(0, 1.53, 1.15), Vector3(0, 1.52, 0), 26)


func running_in_rain() -> void:
	_air(Color(0.27, 0.33, 0.42), Color(0.65, 0.75, 0.95), 0.7)
	_sun(Vector3(-35, 30, 0), Color(0.85, 0.9, 1.0), 0.6)
	_box(Vector3(40, 0.2, 14), Vector3(0, -0.1, -3), Color(0.2, 0.23, 0.28)).material_override.roughness = 0.15
	for i in 7:
		_box(Vector3(2.1, 3.0 + i % 3, 2), Vector3(-7 + i * 2.4, 1.5, -7.5), Color(0.3, 0.33, 0.4).lerp(Color(0.42, 0.33, 0.3), (i % 2) * 0.6))
		_box(Vector3(0.6, 0.7, 0.1), Vector3(-7.2 + i * 2.4, 1.5, -6.45), WARM, 0.9 if i % 2 == 0 else 0.1)
	_put(Person.tara(), Vector3(0.5, 0.06, 0), -22, Vector2(0.9, -0.95), Vector2(-0.75, 0.8), &"laugh")
	_put(_boy(), Vector3(-0.42, 0.06, 0), -22, Vector2(-0.8, 0.95), Vector2(0.8, -0.75), &"laugh")
	for i in 260:
		var place := Vector3(randf_range(-4, 4), randf_range(0, 3.4), randf_range(-3, 1.6))
		_bar(place, place + Vector3(-0.03, -0.2, 0), 0.003, Color(0.78, 0.86, 1.0), 0.35)
	for i in 30:
		_ball(Vector3(0.3, 0.012, 0.12), Vector3(randf_range(-3.5, 3.5), 0.005, randf_range(-2, 1.2)), Color(0.55, 0.65, 0.8), 0.15)
	_view(Vector3(0, 1.25, 3.9), Vector3(0, 0.95, 0), 38)


func _class_room(light: float) -> void:
	_room(Color(0.8, 0.77, 0.62), Color(0.5, 0.36, 0.23))
	_box(Vector3(2.9, 1.25, 0.06), Vector3(1.5, 1.85, -1.96), Color(0.1, 0.23, 0.17))
	_box(Vector3(3.05, 0.08, 0.14), Vector3(1.5, 1.2, -1.92), Color(0.45, 0.3, 0.18))
	for i in 4:
		_box(Vector3(0.7 - 0.12 * (i % 2), 0.025, 0.01), Vector3(0.7, 2.2 - i * 0.16, -1.92), Color(0.85, 0.88, 0.85), light)


func morning_classroom() -> void:
	_air(Color(0.9, 0.85, 0.7), Color(1.0, 0.93, 0.78), 0.65)
	_class_room(0.3)
	_window(Vector3(-1.75, 1.8, -1.95), Vector2(2.1, 1.6), Color(0.98, 0.84, 0.6), 0.75)
	_ball(Vector3(0.5, 0.5, 0.03), Vector3(-1.95, 1.4, -1.92), Color(1.0, 0.9, 0.5), 2.4)
	for row in 2:
		for i in 4:
			var x := -2.4 + i * 1.6 + row * 0.25
			_table(x, -0.7 + row * 1.2, 0.95, 0.68, 0.5)
			_chair(Vector3(x, 0, -0.2 + row * 1.2), 90)
	_lamp(Vector3(-1.9, 2.0, -1.0), Color(1.0, 0.82, 0.5), 2.2, 7.0)
	_view(Vector3(0.2, 1.9, 4.3), Vector3(-0.1, 1.1, -1), 44)


func clapping() -> void:
	_air(Color(0.9, 0.9, 0.85), Color(0.95, 0.97, 1.0), 0.55)
	_class_room(0.3)
	_window(Vector3(-0.95, 1.95, -1.95), Vector2(1.2, 1.3), Color(0.75, 0.9, 1.0), 1.2)
	_put(Person.teacher(), Vector3(-0.8, 0, 0), -25, Vector2(1.35, 1.35), Vector2.ZERO, &"happy", Vector2(-0.32, -0.32))
	_put(_boy(), Vector3(0.75, 0, 0), 205, Vector2(0.25, 0.15), Vector2.ZERO, &"happy")
	_sun(Vector3(-60, 25, 0), Color(1.0, 0.98, 0.92), 0.5)
	_view(Vector3(0, 1.35, 3.1), Vector3(0, 1.12, 0), 40)


func stairs_down() -> void:
	_air(Color(0.03, 0.025, 0.035), Color(0.6, 0.5, 0.7), 0.22)
	_box(Vector3(14, 9, 0.2), Vector3(0, 0, -1.3), Color(0.3, 0.27, 0.28))
	for i in 11:
		_box(Vector3(0.56, 4, 2.4), Vector3(-2.5 + i * 0.5, -1.25 - i * 0.24, 0), Color(0.36, 0.33, 0.35))
	_box(Vector3(1.0, 2.1, 0.1), Vector3(-2.35, 1.8, -1.2), Color(1.0, 0.45, 0.16), 1.5)
	_box(Vector3(1.25, 0.14, 0.2), Vector3(-2.35, 2.9, -1.15), Color(0.4, 0.27, 0.17))
	_put(_boy(1), Vector3(-1.0, 0.03, 0), -20, Vector2(-0.2, 0.75), Vector2(0.3, -0.25), &"confused")
	var man := _put(Person.teacher(), Vector3(1.0, -0.93, 0), -25, Vector2(0.1, 1.1), Vector2(0.3, -0.25))
	_box(Vector3(0.16, 0.22, 0.16), Vector3(0, -0.6, 0), Color(1.0, 0.8, 0.4), 2.6, man._arms[1])
	_lamp(Vector3(1.75, 0.35, 0.7), Color(1.0, 0.72, 0.36), 2.2, 6.0)
	_lamp(Vector3(-2.3, 1.9, 0.2), Color(1.0, 0.5, 0.2), 1.8, 4.0)
	_view(Vector3(0, 0.95, 4.6), Vector3(0, 0.35, 0), 42)


func machine(on: bool) -> void:
	_air(Color(0.02, 0.025, 0.04), COLD, 0.35 if on else 0.3)
	_room(Color(0.22, 0.24, 0.3), Color(0.2, 0.2, 0.24))
	_machine(Vector3(0.5, 0, -1.2), on)
	if on:
		_lamp(Vector3(0.5, 1.8, 0.4), WARM, 2.6)
		var boy := _put(_boy(1), Vector3(-1.15, 0, 0.3), 32, Vector2(0.6, 1.45), Vector2(0.1, -0.1), &"hopeful")
		_bar(Vector3(0, -0.5, 0), Vector3(0.0, -0.78, 0), 0.02, Color(0.8, 0.82, 0.88), 0.2, boy._arms[1])
	else:
		_lamp(Vector3(-2.2, 2.8, 2.4), COLD, 1.3)
	_view(Vector3(0, 1.5, 4.9), Vector3(0, 1.5, 0), 40)


## Small birds, drawn with a coloured pencil.
func _birds(book: Node3D) -> void:
	for i in 6:
		var color: Color = [Color(0.85, 0.2, 0.15), Color(0.15, 0.4, 0.85), Color(0.9, 0.62, 0.05)][i % 3]
		var place := Vector3(-0.17 + (i % 3) * 0.055 + (0.19 if i > 2 else 0.0), 0.022, -0.05 + 0.05 * ((i * 2) % 3))
		_ball(Vector3(0.045, 0.004, 0.02), place, color, 0.2, book)
		for side: float in [-1.0, 1.0]:
			_bar(place, place + Vector3(-0.015, 0.002, side * 0.03), 0.004, color, 0.2, book)


func nila() -> void:
	_air(Color(0.8, 0.85, 0.85), Color(0.95, 0.96, 1.0), 0.5)
	_class_room(0.3)
	_window(Vector3(-1.5, 1.7, -1.95), Vector2(1.7, 1.5), Color(0.8, 0.92, 1.0), 1.1)
	_chair(Vector3(0, 0, -0.42), -90)
	var girl := _put(Person.student(0), Vector3(0, 0, -0.4), -90, Vector2(0.95, 0.95), Vector2.ZERO, &"happy", Vector2(-0.25, -0.25))
	_seat(girl, Color(0.16, 0.2, 0.36))
	girl.head.rotation.z = -0.28
	_table(0, 0.1, 1.2, 0.62, 0.62)
	var book := Node3D.new()
	book.position = Vector3(0, 0.66, 0.16)
	book.rotation.x = 0.25
	book.scale = Vector3.ONE * 1.35
	stage.add_child(book)
	_box(Vector3(0.42, 0.015, 0.28), Vector3.ZERO, Color(0.25, 0.4, 0.6), 0.0, book)
	for side: float in [-0.1, 0.1]:
		_box(Vector3(0.19, 0.02, 0.26), Vector3(side, 0.01, 0), Color(0.98, 0.97, 0.9), 0.1, book)
	_birds(book)
	for i in 2:  # The other places are empty.
		_table(-2.0 + i * 4.0, -0.5, 1.1, 0.62, 0.55)
	_sun(Vector3(-50, -30, 0), Color(1.0, 0.97, 0.9), 0.55)
	_view(Vector3(0.15, 1.75, 1.9), Vector3(0, 0.83, -0.1), 44)


func radio_lesson() -> void:
	_air(Color(0.6, 0.42, 0.22), Color(1.0, 0.84, 0.6), 0.6)
	_room(Color(0.75, 0.6, 0.4), Color(0.45, 0.31, 0.2))
	_window(Vector3(1.9, 1.85, -1.95), Vector2(1.5, 1.4), Color(1.0, 0.66, 0.3), 1.2)
	for i in 5:  # A shelf with old radios.
		_box(Vector3(0.36, 0.26 + 0.05 * (i % 2), 0.2), Vector3(-2.2 + i * 0.5, 1.82, -1.8), [Color(0.4, 0.25, 0.15), Color(0.3, 0.38, 0.4), Color(0.5, 0.42, 0.3)][i % 3])
	_box(Vector3(2.7, 0.06, 0.32), Vector3(-1.2, 1.66, -1.8), Color(0.4, 0.27, 0.16))
	_seat(_put(Person.teacher(), Vector3(-0.75, 0, -0.35), -35, Vector2(0.9, 1.0), Vector2.ZERO, &"laugh", Vector2(-0.1, -0.1)), Color(0.2, 0.2, 0.23))
	_seat(_put(_boy(), Vector3(0.72, 0, -0.35), 215, Vector2(1.1, 1.0), Vector2.ZERO, &"laugh", Vector2(-0.1, -0.1)), TROUSERS)
	_table(0, 0.0, 1.9, 0.6, 0.6)
	_radio(Vector3(0, 0.63, 0.02))
	for i in 4:  # Small tools.
		_bar(Vector3(-0.55 + i * 0.09, 0.64, 0.12), Vector3(-0.5 + i * 0.09, 0.64, 0.26), 0.012, [Color(0.8, 0.2, 0.12), METAL][i % 2])
	_lamp(Vector3(0.7, 2.3, 1.3), WARM, 1.7)
	_view(Vector3(0, 1.35, 2.75), Vector3(0, 0.98, 0), 40)


func sad_teacher() -> void:
	_air(Color(0.05, 0.045, 0.07), Color(0.6, 0.6, 0.85), 0.32)
	_room(Color(0.33, 0.29, 0.33), Color(0.28, 0.21, 0.17))
	_box(Vector3(1.05, 2.2, 0.06), Vector3(1.55, 1.1, -1.96), Color(0.95, 0.66, 0.36), 0.9)
	for side: float in [-0.58, 0.58]:
		_box(Vector3(0.12, 2.3, 0.2), Vector3(1.55 + side, 1.15, -1.9), Color(0.35, 0.23, 0.14))
	_put(_boy(), Vector3(1.5, 0, -1.4), 215, Vector2.ZERO, Vector2.ZERO, &"sad")
	_chair(Vector3(-0.6, 0, -0.42), -90)
	_seat(_put(Person.teacher(), Vector3(-0.6, 0, -0.35), -90, Vector2(2.0, 2.0), Vector2.ZERO, &"sad", Vector2(-0.12, -0.12)), Color(0.2, 0.2, 0.23))
	_table(-0.6, 0.12, 1.6, 0.6, 0.6)
	# The photo of a small boy hides his face.
	_box(Vector3(0.44, 0.52, 0.03), Vector3(-0.6, 1.32, 0.24), Color(0.5, 0.33, 0.16))
	_box(Vector3(0.37, 0.45, 0.02), Vector3(-0.6, 1.32, 0.255), Color(0.62, 0.78, 0.88), 0.35)
	var son := _put(Person.make(0.62, Color(0.25, 0.5, 0.8), Color(0.3, 0.26, 0.2)), Vector3(-0.6, 0.87, 0.275), -90, Vector2(0.1, 0.1), Vector2.ZERO, &"happy")
	son.scale = Vector3(0.05, 0.4, 0.4)  # As flat as paper.
	for i in 2:
		son._legs[i].visible = false
	_lamp(Vector3(-1.5, 1.9, 1.2), WARM, 1.0, 5.0)
	_lamp(Vector3(1.5, 1.9, -0.6), Color(1.0, 0.65, 0.35), 0.8, 3.0)
	_view(Vector3(0.35, 1.45, 3.1), Vector3(0.3, 1.05, -0.3), 40)


func empty_chairs(empty: int) -> void:
	var grey := empty * 0.14  # The room loses its colours.
	_air(Color(0.6, 0.63, 0.65), Color(0.9, 0.94, 1.0), 0.8 - grey)
	_room(Color(0.68, 0.68, 0.6).darkened(grey), Color(0.42, 0.33, 0.24).darkened(grey))
	_window(Vector3(-1.6, 2.0, -1.95), Vector2(1.6, 1.1), Color(0.75, 0.82, 0.88), 0.9 - grey)
	_window(Vector3(1.6, 2.0, -1.95), Vector2(1.6, 1.1), Color(0.75, 0.82, 0.88), 0.9 - grey)
	for i in 4:
		var x := -1.65 + i * 1.1
		_chair(Vector3(x, 0, -0.42), -90)
		if i >= empty:
			_seat(_put(Person.student(i), Vector3(x, 0, -0.38), -90, Vector2(0.95, 0.95), Vector2.ZERO, &"sad" if empty > 1 else &"calm", Vector2(-0.2, -0.2)), Color(0.16, 0.2, 0.36))
		_table(x, 0.12, 0.9, 0.6, 0.5)
	_lamp(Vector3(0, 2.7, 1.6), Color(0.95, 0.97, 1.0), 1.3 - grey * 1.5)
	_view(Vector3(0, 1.6, 3.9), Vector3(0, 0.95, -0.3), 40)


func sleeping_students() -> void:
	_air(Color(0.02, 0.03, 0.05), COLD, 0.35)
	_room(Color(0.2, 0.23, 0.3), Color(0.17, 0.18, 0.22), -3.2)
	_machine(Vector3(0, 0, -2.6), true, 0.85)
	for i in 4:
		var x := -2.25 + i * 1.5
		_box(Vector3(0.72, 0.1, 1.75), Vector3(x, 0.5, 0.0), Color(0.42, 0.46, 0.54))
		_box(Vector3(0.6, 0.44, 0.2), Vector3(x, 0.24, 0.55), METAL)
		_box(Vector3(0.6, 0.44, 0.2), Vector3(x, 0.24, -0.55), METAL)
		_box(Vector3(0.45, 0.1, 0.3), Vector3(x, 0.6, -0.65), Color(0.85, 0.87, 0.92))
		var one := _put(Person.student(i), Vector3(x, 0.68, 0.8), 0, Vector2.ZERO, Vector2.ZERO, &"asleep")
		# On the back, with the head at the machine.
		one.basis = Basis(Vector3.UP, Vector3.FORWARD, Vector3.RIGHT) * Basis.from_scale(Vector3.ONE * one.tall)
		_ball(Vector3(0.05, 0.31, 0.3), Vector3(-0.0, 0.1, 0), GOLD, 0.4, one.head).rotation.z = PI * 0.5
		var from := Vector3(x, 0.8, -0.85)
		var to := Vector3(x * 0.42, 1.5, -2.2)
		var last := from
		for k in range(1, 9):  # A wire that hangs a little.
			var next := from.lerp(to, k / 8.0) - Vector3(0, sin(k / 8.0 * PI) * 0.25, 0)
			_bar(last, next, 0.02, Color(1.0, 0.72, 0.3), 1.2)
			last = next
	_lamp(Vector3(0, 2.4, -0.6), Color(0.75, 0.85, 1.0), 1.6)
	_view(Vector3(0, 2.35, 3.7), Vector3(0, 0.85, -0.6), 44)


func stolen_lights() -> void:
	_air(Color(0.012, 0.016, 0.035), COLD, 0.15)
	air.glow_intensity = 1.2
	for i in 90:
		var place := Vector3(randf_range(-3.6, 3.6), randf_range(-2.0, 2.0), randf_range(-4.0, 1.5))
		var color := [WARM, COLD, Color(1.0, 0.65, 0.5), Color(0.75, 1.0, 0.8)][i % 4] as Color
		_ball(Vector3.ONE * randf_range(0.06, 0.2), place, color, 2.2)
	for i in 7:  # The glass and the metal inside of the machine.
		var x := -4.2 + i * 1.4
		_bar(Vector3(x, -3, -4.3), Vector3(x, 3, -4.3), 0.09, Color(0.2, 0.22, 0.28))
	for y: float in [-1.7, 1.7]:
		_bar(Vector3(-5, y, -4.1), Vector3(5, y, -4.1), 0.11, Color(0.36, 0.27, 0.16))
	_lamp(Vector3(0, 0, -2), WARM, 2.0)
	_view(Vector3(0, 0, 4.4), Vector3.ZERO, 42)


func the_chair(sparks: bool) -> void:
	_air(Color(0.02, 0.022, 0.04), COLD, 0.3)
	_room(Color(0.19, 0.21, 0.27), Color(0.17, 0.17, 0.21), -2.4)
	_machine(Vector3(-0.5, 0, -1.9), true, 0.85)
	var x := -0.9 if sparks else -0.5
	_machine_chair(Vector3(x, 0, 0), -45)
	var boy := _put(_boy(1), Vector3(x, 0, 0), -45, Vector2(0.75, 0.75), Vector2.ZERO, &"asleep" if sparks else &"fear", Vector2(0.18, 0.18))
	_seat(boy, TROUSERS)
	_cap(boy)
	if sparks:
		var ways := [Vector3(0.1, 2.1, 0.3), Vector3(0.8, 1.72, 0.4), Vector3(1.4, 1.25, 0.4), Vector3(1.75, 0.65, 0.4)]
		for i in 4:  # The watch, the photo, the radio and the paper bird.
			var from := Vector3(x + 0.1, 1.5, 0.1)
			for k in 16:
				var place := from.lerp(ways[i], k / 16.0) + Vector3(0, sin(k / 16.0 * PI) * 0.12, 0)
				_ball(Vector3.ONE * (0.012 + 0.0016 * k), place, GOLD, 2.0)
			var thing := Node3D.new()
			thing.position = ways[i]
			stage.add_child(thing)
			match i:
				0:
					_ball(Vector3(0.2, 0.2, 0.05), Vector3.ZERO, WARM, 1.0, thing)
					_box(Vector3(0.07, 0.42, 0.02), Vector3(0, 0, -0.02), Color(0.6, 0.35, 0.15), 0.6, thing)
					_box(Vector3(0.012, 0.07, 0.01), Vector3(0, 0.03, 0.03), Color.BLACK, 0.0, thing)
				1:
					_box(Vector3(0.3, 0.22, 0.02), Vector3.ZERO, WARM, 0.9, thing)
					for side: float in [-0.06, 0.06]:
						_ball(Vector3(0.06, 0.07, 0.02), Vector3(side, 0.02, 0.012), Color(0.35, 0.2, 0.12), 0.0, thing)
						_box(Vector3(0.08, 0.06, 0.01), Vector3(side, -0.05, 0.012), Color(0.35, 0.2, 0.12), 0.0, thing)
				2:
					var radio := _radio(ways[i] - Vector3(0, 0.1, 0))
					radio.scale = Vector3.ONE * 0.75
				3:
					for side: float in [-1.0, 1.0]:
						_box(Vector3(0.26, 0.012, 0.13), Vector3(side * 0.11, 0.05, 0), Color(0.95, 0.95, 1.0), 0.9, thing).rotation.z = side * 0.5
					_box(Vector3(0.05, 0.05, 0.26), Vector3.ZERO, Color(0.95, 0.95, 1.0), 0.9, thing)
	else:
		var man := _put(Person.teacher(), Vector3(0.75, 0, 0.1), 197, Vector2(1.25, 1.15), Vector2(0.15, -0.15), &"sad")
		man.head.tears = true
	_lamp(Vector3(0.6, 2.4, 1.6), Color(0.8, 0.87, 1.0), 1.6)
	_view(Vector3(0.15, 1.45, 3.5), Vector3(0.15, 1.12, 0), 40)


func second_chair() -> void:
	_air(Color(0.015, 0.018, 0.03), COLD, 0.25)
	_room(Color(0.16, 0.18, 0.24), Color(0.15, 0.15, 0.19), -2.4)
	_machine(Vector3(0, 0, -1.9), true, 0.85)
	for i in 2:
		var x := -0.75 + i * 1.5
		_machine_chair(Vector3(x, 0, 0), -62 if i == 0 else -118)
		var who := _boy(1) if i == 0 else Person.teacher()
		_put(who, Vector3(x, 0, 0), -62 if i == 0 else -118, Vector2(0.75, 0.75), Vector2.ZERO, &"asleep" if i == 0 else &"calm", Vector2(0.18, 0.18))
		_seat(who, TROUSERS if i == 0 else Color(0.2, 0.2, 0.23))
		_cap(who)
	_lamp(Vector3(0.9, 2.5, 1.7), Color(0.75, 0.83, 1.0), 1.3)
	_view(Vector3(0, 1.4, 3.5), Vector3(0, 1.08, 0), 40)


func happy_father() -> void:
	_air(Color(1.0, 0.82, 0.52), Color(1.0, 0.92, 0.75), 0.5)
	_sun(Vector3(-30, 38, 0), Color(1.0, 0.86, 0.6), 0.85)
	_box(Vector3(60, 0.2, 40), Vector3(0, -0.1, -8), Color(0.52, 0.6, 0.27))
	for i in 9:
		_ball(Vector3(5, 2.4, 2), Vector3(-14 + i * 3.6, 0.5, -14), Color(0.55, 0.6, 0.32))
	_ball(Vector3(2.2, 2.2, 0.1), Vector3(3.6, 3.6, -15), Color(1.0, 0.95, 0.75), 1.8)
	var man := Person.make(1.25, Color(0.3, 0.45, 0.68), Color(0.25, 0.22, 0.22))
	_glasses(man)
	_put(man, Vector3(-0.3, 0, 0), -72, Vector2(0.2, 0.2), Vector2(0.15, -0.15), &"laugh", Vector2(1.35, 1.35))
	_put(Person.make(0.7, Color(0.9, 0.42, 0.2), Color(0.25, 0.35, 0.5)), Vector3(-0.35, 1.38, -0.1), -72, Vector2(0.3, 0.3), Vector2(0.55, 0.55), &"laugh", Vector2(1.9, 1.9))
	_view(Vector3(0, 1.6, 4.3), Vector3(0, 1.62, 0), 38)


func empty_bed() -> void:
	_air(Color(0.04, 0.05, 0.09), Color(0.6, 0.7, 1.0), 0.32)
	_room(Color(0.3, 0.34, 0.44), Color(0.27, 0.22, 0.2))
	_window(Vector3(1.4, 1.85, -1.95), Vector2(1.2, 1.3), Color(0.35, 0.46, 0.75), 0.8)
	var wood := Color(0.38, 0.26, 0.17)
	_box(Vector3(2.1, 0.25, 0.95), Vector3(-0.35, 0.4, -0.9), wood)
	_box(Vector3(2.0, 0.16, 0.88), Vector3(-0.35, 0.58, -0.9), Color(0.86, 0.88, 0.94))
	_box(Vector3(1.3, 0.05, 0.92), Vector3(0.0, 0.68, -0.9), Color(0.32, 0.45, 0.7))
	_box(Vector3(0.45, 0.13, 0.6), Vector3(-1.08, 0.72, -0.9), Color(0.95, 0.96, 1.0))
	_box(Vector3(0.1, 1.15, 1.0), Vector3(-1.43, 0.58, -0.9), wood)
	_box(Vector3(0.1, 0.8, 1.0), Vector3(0.73, 0.4, -0.9), wood)
	var kite := _box(Vector3(0.5, 0.5, 0.03), Vector3(-0.7, 1.95, -1.93), Color(0.75, 0.3, 0.22))
	kite.rotation.z = PI * 0.25
	_ball(Vector3.ONE * 0.26, Vector3(1.15, 0.13, -0.1), Color(0.75, 0.55, 0.2))
	_lamp(Vector3(1.2, 2.2, 0.2), Color(0.65, 0.77, 1.0), 1.2)
	_view(Vector3(0.1, 1.55, 3.2), Vector3(0, 0.95, -0.9), 40)


## A round man runs after his hat.
func funny_show(second: bool) -> void:
	_air(Color(1.0, 0.84, 0.3), Color.WHITE, 0.6)
	_sun(Vector3(-45, 25, 0), Color(1.0, 0.97, 0.9), 0.6)
	_box(Vector3(30, 0.2, 14), Vector3(0, -0.1, -4), Color(0.35, 0.75, 0.38))
	for i in 5:
		_ball(Vector3(2.4, 1.5, 1), Vector3(-6 + i * 3, 0.1, -6), Color(0.45, 0.82, 0.45))
	var up := 0.14 if second else 0.0
	var skin := Color(0.98, 0.76, 0.6)
	_ball(Vector3(1.0, 0.95, 0.9), Vector3(-0.8, 0.85 + up, 0), Color(0.9, 0.25, 0.22))
	_ball(Vector3(1.02, 0.16, 0.92), Vector3(-0.8, 0.62 + up, 0), Color(0.2, 0.25, 0.65))
	_ball(Vector3.ONE * 0.58, Vector3(-0.65, 1.52 + up, 0), skin)
	_ball(Vector3.ONE * 0.17, Vector3(-0.36, 1.5 + up, 0.05), Color(0.95, 0.35, 0.3))
	for z: float in [0.08, 0.24]:
		_ball(Vector3(0.12, 0.17, 0.08), Vector3(-0.44, 1.63 + up, z), Color.WHITE)
		_ball(Vector3(0.05, 0.08, 0.05), Vector3(-0.38, 1.63 + up, z + 0.03), Color.BLACK)
	_ball(Vector3(0.16, 0.07 + up, 0.2), Vector3(-0.42, 1.36 + up, 0.08), Color(0.45, 0.1, 0.1))
	_bar(Vector3(-0.5, 1.0 + up, 0.35), Vector3(0.12, 1.3 + up, 0.3), 0.09, Color(0.9, 0.25, 0.22))
	_ball(Vector3.ONE * 0.2, Vector3(0.18, 1.33 + up, 0.3), skin)
	for i in 2:
		var way := 0.4 if (i == 0) != second else -0.45
		_bar(Vector3(-0.8, 0.5 + up, 0.15), Vector3(-0.8 + way, 0.12 + up * 0.5, 0.15), 0.1, Color(0.2, 0.25, 0.65))
		_ball(Vector3(0.34, 0.17, 0.2), Vector3(-0.72 + way, 0.1 + up * 0.5, 0.15), Color(0.25, 0.14, 0.08))
	var hat := Node3D.new()
	hat.position = Vector3(1.05, 1.75 if second else 1.4, 0.1)
	hat.rotation.z = -0.5 if second else 0.35
	stage.add_child(hat)
	_bar(Vector3.ZERO, Vector3(0, 0.05, 0), 0.36, Color(0.15, 0.15, 0.4), 0.0, hat)
	_bar(Vector3(0, 0.05, 0), Vector3(0, 0.36, 0), 0.22, Color(0.15, 0.15, 0.4), 0.0, hat)
	_bar(Vector3(0, 0.06, 0), Vector3(0, 0.13, 0), 0.23, Color(0.95, 0.75, 0.2), 0.0, hat)
	_view(Vector3(0, 1.2, 4.1), Vector3(0, 1.05, 0), 38)


func school_photo() -> void:
	_air(Color(0.62, 0.82, 0.97), Color(0.95, 0.97, 1.0), 0.5)
	_sun(Vector3(-38, 25, 0), Color(1.0, 0.94, 0.8), 0.6)
	_box(Vector3(40, 0.2, 20), Vector3(0, -0.1, -8), Color(0.5, 0.66, 0.32))
	_box(Vector3(9, 3, 1), Vector3(0, 1.5, -7), Color(0.92, 0.83, 0.66))
	for i in 5:
		_box(Vector3(0.9, 0.9, 0.1), Vector3(-3.4 + i * 1.7, 1.55, -6.46), Color(0.42, 0.6, 0.76))
	for i in 4:
		_put(Person.student(i), Vector3(-0.84 + i * 0.56, 0, 0), -90, Vector2.ZERO, Vector2.ZERO, &"happy", Vector2(0.12, 0.12))
	_view(Vector3(0, 1.36, 2.15), Vector3(0, 1.22, 0), 34)
