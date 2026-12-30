extends Chapter
## After Chapter 10, in grey. No puzzles and no attacks. Order: S18, S19, S20, S21, S22.
## The room under the school -4 to 18, the stairs 18-22.5, the school 22.5-92,
## the way home 92-400, home 470-484, a small room 570-582.

const BACK := -2.5
const LOW := -3.0
const STAIRS := Vector2(18.0, 22.5)
const OUT := 92.0
const HOME_DOOR := 400.0
const HOME := 470.0
const BED := 570.0
const WALL := Color(0.86, 0.83, 0.74)
const TILE := Color(0.62, 0.6, 0.55)
const WOOD := Color(0.5, 0.35, 0.22)
const CREAM := Color(0.93, 0.89, 0.8)

var tara := Person.tara()
var sun := DirectionalLight3D.new()
var kael: Person
var police: Array[Person] = []
var students: Array[Person] = []

var _disc := MeshInstance3D.new()
var _white := ColorRect.new()
var _over := CanvasLayer.new()
var _doors: Array[Node3D] = []
var _hands: Array[Node3D] = []
var _bird := 0.0
var _tick := 0.0
var _day := true  ## The light outside and inside follows where he walks.


func _init() -> void:
	mood = false
	GreyBox.clean = true


func _start_place() -> Vector3:
	return Vector3(5.0, LOW + 0.05, 0.4)


func _build() -> void:
	lights_follow = false
	starts_dark = Game.now["place"].is_empty()
	player.set_ability(&"torch", false)
	player.model.glow.light_energy = 0.0
	_over.layer = 60
	_white.color = Color(1, 1, 1, 0)
	_white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.add_child(_white)
	_white.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_over)
	_sunrise()
	_room_below()
	_school()
	_way_home()
	_home()
	_bedroom()


# --- Light -----------------------------------------------------------------------------------

func _sunrise() -> void:
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)
	var ball := SphereMesh.new()
	ball.radius = 4.5
	ball.height = 9.0
	_disc.mesh = ball
	_disc.material_override = GreyBox.material(Color(1.0, 0.86, 0.55), 1.6)
	_disc.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_disc)


## The sun rises while he walks home.
func _process(delta: float) -> void:
	var x := player.global_position.x
	if _day:
		var part := clampf((x - OUT) / (HOME_DOOR - OUT), 0.0, 1.0)
		var outside := smoothstep(OUT - 8.0, OUT + 4.0, x) * float(x < HOME - 10.0)
		_disc.visible = outside > 0.0
		_disc.position = Vector3(camera.global_position.x + 16.0, lerpf(3.0, 19.0, part), -85.0)
		sun.light_color = Color(1.0, 0.72, 0.45).lerp(Color(1.0, 0.94, 0.84), part)
		sun.light_energy = lerpf(0.0, lerpf(0.9, 1.05, part), outside)
		sun.visible = outside > 0.0
		sun.rotation = Vector3(deg_to_rad(lerpf(-24.0, -48.0, part)), deg_to_rad(28.0), 0)
		environment.background_color = Color(0.2, 0.2, 0.2).lerp(Color(0.6, 0.57, 0.5), _ground(x) / 3.0 + 1.0).lerp(Color(0.95, 0.72, 0.55).lerp(Color(0.55, 0.78, 0.95), sqrt(part)), outside)
		environment.ambient_light_color = Color(1.0, 0.95, 0.88)
		environment.ambient_light_energy = lerpf(0.55, 0.45, outside)
		Sounds.start_place(11 if outside > 0.5 else Sounds.NOWHERE)
		_bird += delta
		if outside > 0.5 and _bird > 2.6:
			_bird = randf() * 1.4
			Sounds.play(&"bird", -10.0)
	_tick += delta
	if _tick >= 1.0:  # The school clock works.
		_tick = 0.0
		for hand in _hands:
			hand.rotation.z -= TAU / 60.0
		if absf(x - 40.0) < 9.0:
			Sounds.play(&"tick", -14.0)


func _ground(x: float) -> float:
	return clampf(remap(x, STAIRS.x, STAIRS.y, LOW, 0.0), LOW, 0.0)


func _lamp(place: Vector3, reach := 9.0, energy := 1.3) -> OmniLight3D:
	return add_lamp(place, energy, reach, Color(1.0, 0.93, 0.8))


func _floor(from: float, to: float, y := 0.0, color := TILE, wall: Variant = WALL, high := 3.6) -> void:
	var pieces := maxi(1, ceili((to - from) / 14.0))
	var length := (to - from) / pieces
	for i in pieces:
		var x := from + (i + 0.5) * length
		GreyBox.solid(self, Vector3(length, 1, 5), Vector3(x, y, 0), color)
		if wall is Color:
			GreyBox.solid(self, Vector3(length + 0.1, high + 0.5, 0.3), Vector3(x, y + high, BACK - 0.13), wall)
	GreyBox.barrier(self, Vector3(to - from, 9, 0.5), Vector3((from + to) * 0.5, y + 9, 2.75))
	if not wall is Color:
		GreyBox.barrier(self, Vector3(to - from, 9, 0.5), Vector3((from + to) * 0.5, y + 9, BACK - 0.25))


func _box(size: Vector3, place: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	return GreyBox.mesh(self, size, place, color, glow)


# --- Scene 18 ----------------------------------------------------------------------------------

const CHAIRS := [5.0, 10.0]
var _cap: MeshInstance3D
var _radio: Node3D


func _room_below() -> void:
	_floor(-4.0, STAIRS.x, LOW, Color(0.5, 0.5, 0.5), Color(0.68, 0.68, 0.66), 3.6)
	GreyBox.solid(self, Vector3(0.4, 3.6, 5), Vector3(-4.2, LOW + 3.6, 0), Color(0.6, 0.6, 0.58))
	add_zone(-4.0, 16.0, 7.6, 2.0)
	add_zone(16.0, 24.0, 8.5, 2.6)
	for x: float in [1.5, 8.5, 14.5]:
		_lamp(Vector3(x, LOW + 3.3, 1.0), 8.5, 1.5)
		_box(Vector3(1.4, 0.06, 0.3), Vector3(x, LOW + 3.4, -1.6), Color(1.0, 0.97, 0.9), 1.4)
	for x: float in CHAIRS:  # Two chairs with metal arms.
		GreyBox.solid(self, Vector3(0.6, 0.42, 0.6), Vector3(x, LOW + 0.42, -0.6), Color(0.4, 0.42, 0.46))
		_box(Vector3(0.1, 1.5, 0.6), Vector3(x - 0.35, LOW + 0.75, -0.6), Color(0.45, 0.47, 0.52))
	_box(Vector3(3.4, 2.4, 0.8), Vector3(7.5, LOW + 1.2, -2.0), Color(0.36, 0.38, 0.43))  # The machine. It is off.
	for i in 6:
		_box(Vector3(0.16, 0.16, 0.05), Vector3(6.4 + i * 0.44, LOW + 1.8, -1.58), Color(0.16, 0.16, 0.17))
	for i in 4:
		var x := 11.6 + i * 1.55 if i > 1 else -2.4 + i * 2.6
		_box(Vector3(2.0, 0.34, 0.8), Vector3(x, LOW + 0.17, -1.9), Color(0.8, 0.82, 0.85))
		var child := Person.student(i)
		child.position = Vector3(x + 0.8, LOW + 0.34, -1.9)
		child.act = &"lie"
		add_child(child)
		child.settle()
		students.append(child)
	for i in 10:
		var height := LOW + 0.3 * (i + 1)
		GreyBox.solid(self, Vector3(0.45, 0.3 * (i + 1) + 1.0, 5), Vector3(STAIRS.x + 0.225 + 0.45 * i, height, 0), Color(0.55, 0.55, 0.54))
	GreyBox.solid(self, Vector3(STAIRS.y - STAIRS.x, 7.0, 0.3), Vector3((STAIRS.x + STAIRS.y) * 0.5, 2.6 + 1.0, BACK - 0.15), Color(0.72, 0.71, 0.68))
	for z: float in [2.75, BACK - 0.25]:
		GreyBox.barrier(self, Vector3(STAIRS.y - STAIRS.x, 12, 0.5), Vector3((STAIRS.x + STAIRS.y) * 0.5, 9, z))
	tara.ground = _ground
	add_child(tara)
	if Game.is_marked("seen", "end_scene_18"):
		_everyone_awake()
	else:
		_two_men()


func _two_men() -> void:
	kael = Person.teacher()
	kael.position = Vector3(CHAIRS[1], LOW, -0.45)
	kael.act = &"sit"
	kael.look = -70.0
	kael.ground = _ground
	add_child(kael)
	kael.settle()
	_cap = GreyBox.mesh(self, Vector3(0.36, 0.14, 0.36), Vector3(CHAIRS[1], LOW + 1.42, -0.42), Color(0.72, 0.74, 0.78))
	for i in 2:
		var officer := Person.police()
		officer.ground = _ground
		officer.position = Vector3(23.5 + i * 1.1, 0, 0.1 - 0.6 * i)
		officer.speed = 2.3
		officer.visible = false
		add_child(officer)
		police.append(officer)
	_radio = Node3D.new()
	GreyBox.mesh(_radio, Vector3(0.12, 0.26, 0.4), Vector3.ZERO, Color(0.55, 0.2, 0.15))
	GreyBox.mesh(_radio, Vector3(0.02, 0.14, 0.16), Vector3(-0.07, 0, -0.08), Color(0.9, 0.85, 0.7))
	GreyBox.mesh(_radio, Vector3(0.02, 0.36, 0.02), Vector3(0, 0.3, 0.16), Color(0.8, 0.8, 0.82))
	# It looks out of her bag.
	GreyBox.mesh(_radio, Vector3(0.2, 0.26, 0.52), Vector3(0, -0.14, 0), Color(0.24, 0.3, 0.4))
	GreyBox.mesh(_radio, Vector3(0.21, 0.03, 0.53), Vector3(0, -0.02, 0), Color(0.34, 0.4, 0.5))
	for side: float in [-0.2, 0.2]:
		GreyBox.mesh(_radio, Vector3(0.02, 0.42, 0.04), Vector3(-0.11, -0.06, side), Color(0.16, 0.2, 0.27))
	_radio.position = Vector3(0.5, 1.12, 0.2)
	_radio.visible = false
	tara.add_child(_radio)


func _begin() -> void:
	player.facing = 1.0
	await _scene_18()


func _wake(number: int) -> void:
	var child := students[number]
	child.act = &"sit"
	child.position = Vector3(child.position.x - 0.8, LOW, -1.35)
	child.look = -90.0
	child.head.feeling = &"happy" if number == 0 else &"surprise"


## They sit on the beds. Later nobody stands in the way.
func _everyone_awake() -> void:
	for i in 4:
		if students[i].act == &"lie":
			_wake(i)
	for man: Person in police + [kael]:
		if man:
			man.queue_free()
	police.clear()
	kael = null
	if _cap:
		_cap.position = Vector3(CHAIRS[1] + 0.7, LOW + 0.07, 0.3)
	if _radio:
		_radio.visible = false
	tara.act = &""
	tara.head.tears = false
	tara.head.feeling = &"happy"
	player.model.feeling = &""
	if students[0].act == &"hands":
		students[0].act = &"sit"
	tara.friend = player


func _pan(x: float, seconds := 1.6) -> void:
	create_tween().tween_property(camera, "h_offset", x, seconds).set_trans(Tween.TRANS_SINE)


func _scene_18() -> void:
	var model := player.model
	await story.play("end_scene_18", [
		{"do": func():
			Hud.set_dark(true)
			model.act = &"chair"
			tara.position = Vector3(5.85, LOW, 0.4)
			tara.look = 180.0
			tara.act = &"hold"
			tara.head.feeling = &"sad"
			model.feeling = &"asleep"
			tara.settle()
			camera.close = 0.75
			camera.jump_to_target()},
		{"wait": 1.8},
		{"do": func():
			Hud.fade_from_dark(2.2)
			model.feeling = &"calm"},
		{"wait": 2.6},
		{"say": "END_S18_KNOW", "by": &"tara"},
		{"wait": 2.6},  # He looks at her for a long time.
		{"say": "END_S18_TARA", "by": &"aran", "pause": 0.4},
		{"do": func():
			Sounds.play(&"laugh", -16.0)
			tara.head.feeling = &"laugh"
			tara.head.tears = true
			model.feeling = &"happy"
			tara.create_tween().tween_property(tara, "position:x", 5.55, 0.7)},
		{"wait": 2.4},
		{"do": func():
			tara.act = &"tap"
			tara.position.x = 6.0
			_radio.visible = true},
		{"say": "END_S18_RADIO", "by": &"tara"},
		{"wait": 0.8},
		{"do": func():
			_radio.visible = false
			tara.act = &""
			camera.close = 0.0
			_pan(-4.6)
			_wake(0)
			students[0].act = &"hands"
			students[0].head.feeling = &"confused"},  # Nila looks at her hands.
		{"wait": 2.2},
		{"do": func(): _wake(1)},
		{"say": "END_S18_NILA_1", "by": &"nila", "pause": 0.4},
		{"do": func():
			_wake(2)
			students[0].head.feeling = &"happy"},
		{"say": "END_S18_NILA_2", "by": &"nila", "pause": 0.3},
		{"do": func():
			_wake(3)
			students[0].act = &"sit"
			students[0].head.feeling = &"laugh"
			students[0].head.tears = true},
		{"say": "END_S18_NILA_2", "by": &"nila", "pause": 0.2},
		{"do": _pan.bind(5.4, 2.4)},
		{"wait": 2.6},
		{"do": func():  # The cap falls.
			var fall := _cap.create_tween().set_parallel()
			fall.tween_property(_cap, "position", Vector3(CHAIRS[1] + 0.7, LOW + 0.07, 0.3), 0.55).set_ease(Tween.EASE_IN)
			fall.tween_property(_cap, "rotation:z", -2.9, 0.55)
			fall.chain().tween_callback(Sounds.play.bind(&"click", -4.0))
			for i in 2:
				police[i].visible = true
				police[i].walk_to(CHAIRS[1] + 1.0 + 0.9 * i)},
		{"wait": 6.4},
		{"do": func():
			for man in police + [kael]:
				man.speed = 1.25
				man.walk_to(24.0 + man.position.x - CHAIRS[1])},
		{"wait": 2.6},
		{"do": func():  # He looks back once, but says nothing.
			for man in police + [kael]:
				man.stop()
			kael.look = 180.0},
		{"wait": 2.4},
		{"do": func():
			for man in police + [kael]:
				man.speed = 1.6
				man.walk_to(27.0)},
		{"wait": 3.4},
		{"do": _pan.bind(0.0, 1.4)},
		{"wait": 1.0},
	])
	if not is_inside_tree():
		return
	Hud.fade_from_dark(0.3)
	model.act = &""
	_pan(0.0, 0.3)
	# They go up the stairs before him.
	var leaving := police + [kael]
	police = []
	kael = null
	_everyone_awake()
	for man: Person in leaving:
		if story.skipped or man.position.x > 21.0:
			man.queue_free()
		else:
			man.speed = 2.4
			get_tree().create_timer(7.0, false).timeout.connect(man.queue_free)
	Game.silent_checkpoint()


# --- Scene 19: the school --------------------------------------------------------------------------

func _door(x: float) -> void:
	_box(Vector3(0.2, 1.4, 5), Vector3(x, 2.9, 0), WALL)
	var door := Node3D.new()
	door.position = Vector3(x, 0, -2.4)
	GreyBox.mesh(door, Vector3(0.08, 2.15, 1.0), Vector3(0, 1.08, 0.5), WOOD)
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(door, Vector3(0.05, 0.05, 0.16), Vector3(side * 0.07, 1.0, 0.85), Color(0.85, 0.75, 0.45))
	add_child(door)
	_doors.append(door)


func _open(number: int) -> void:
	_doors[number].create_tween().tween_property(_doors[number], "rotation:y", -1.45, 0.8).set_trans(Tween.TRANS_SINE)


func _school() -> void:
	_floor(STAIRS.y, OUT)
	add_zone(24.0, 62.0, 8.0, 2.0)
	add_zone(62.0, OUT - 3.0, 7.5, 2.0)
	for x: float in [28.0, 41.0, 54.0, 69.0, 83.0]:
		_lamp(Vector3(x, 3.2, 1.0), 9.5, 1.3)
	for i in 14:  # Lockers of a normal height.
		var x := 27.0 + i * 0.62
		_box(Vector3(0.58, 1.75, 0.45), Vector3(x, 0.88, BACK + 0.24), Color(0.32, 0.5, 0.6))
		_box(Vector3(0.05, 0.14, 0.04), Vector3(x + 0.18, 1.0, BACK + 0.49), Color(0.8, 0.8, 0.8))
	# The clock works.
	var face := CylinderMesh.new()
	face.top_radius = 0.42
	face.bottom_radius = 0.42
	face.height = 0.06
	var clock := MeshInstance3D.new()
	clock.mesh = face
	clock.material_override = GreyBox.material(Color(0.97, 0.96, 0.92), 0.15)
	clock.rotation.x = PI * 0.5
	clock.position = Vector3(40.0, 2.75, BACK + 0.05)
	add_child(clock)
	for part: Array in [[0.2, 0.04, -3.35], [0.3, 0.03, -1.2], [0.34, 0.015, 0.0]]:
		var hand := Node3D.new()
		hand.position = Vector3(40.0, 2.75, BACK + 0.1)
		hand.rotation.z = part[2]
		GreyBox.mesh(hand, Vector3(part[1], part[0], 0.01), Vector3(0, part[0] * 0.5, 0), Color(0.1, 0.1, 0.1))
		add_child(hand)
		if part[1] < 0.02:
			_hands.append(hand)
	for x: float in [45.0, 50.0, 55.0]:  # Windows with the first light, and children's pictures.
		_box(Vector3(1.8, 1.3, 0.04), Vector3(x, 2.0, BACK + 0.02), Color(1.0, 0.8, 0.6), 0.55)
		for bar: float in [-0.9, 0.0, 0.9]:
			_box(Vector3(0.06, 1.36, 0.06), Vector3(x + bar, 2.0, BACK + 0.04), CREAM)
		_box(Vector3(0.5, 0.36, 0.03), Vector3(x + 2.0, 1.9, BACK + 0.02), Color.from_hsv(x * 0.13, 0.5, 0.95), 0.1)
	_door(60.0)
	# The library is small and friendly.
	for i in 5:
		var x := 63.6 + i * 2.5
		_box(Vector3(1.9, 1.9, 0.4), Vector3(x, 0.95, BACK + 0.22), WOOD)
		for shelf in 3:
			for book in 7:
				var high := 0.34 + 0.07 * ((book * 5 + i + shelf) % 3)
				_box(Vector3(0.18, high, 0.2), Vector3(x - 0.74 + book * 0.245, 0.24 + shelf * 0.58 + high * 0.5, BACK + 0.38),
						Color.from_hsv(fmod((book * 3 + shelf * 5 + i) * 0.13, 1.0), 0.55, 0.75))
	for x: float in [66.0, 71.5]:
		_box(Vector3(1.5, 0.08, 0.8), Vector3(x, 0.72, -1.1), Color(0.7, 0.52, 0.34))
		for side: float in [-0.6, 0.6]:
			_box(Vector3(0.08, 0.7, 0.6), Vector3(x + side, 0.35, -1.1), WOOD)
		_box(Vector3(0.36, 0.05, 0.28), Vector3(x + 0.2, 0.79, -1.1), Color(0.85, 0.3, 0.25))
	for x: float in [79.0, 84.0]:
		_box(Vector3(1.6, 1.0, 0.04), Vector3(x, 1.9, BACK + 0.02), Color(0.25, 0.42, 0.34))
	_door(77.0)
	_door(OUT - 0.2)
	add_trigger("end_lockers", 31.0, _touch.bind("end_lockers_scene", -1))
	add_trigger("end_handle", 58.9, _touch.bind("end_handle_scene", 0))
	for i in 2:
		add_trigger("end_door_%d" % (i + 1), [75.6, OUT - 1.6][i], _open.bind(i + 1))
	for i in 3:
		if player_was_past([60.0, 77.0, OUT][i]):
			_doors[i].rotation.y = -1.45


func player_was_past(x: float) -> bool:
	var place: Array = Game.now["place"]
	return not place.is_empty() and place[0] > x


## He touches it and smiles, because it is at a normal height.
func _touch(id: String, door: int) -> void:
	await story.play(id, [
		{"close": 0.45},
		{"do": func():
			player.model.act = &"reach"
			player.model.feeling = &"happy"},
		{"wait": 2.2},
		{"do": func():
			player.model.act = &""
			player.model.feeling = &""
			if door >= 0:
				Sounds.play(&"click", -8.0)
				_open(door)},
		{"wait": 1.0},
	])


# --- Scene 19: the way home ---------------------------------------------------------------------------

func _way_home() -> void:
	var grass := Color(0.42, 0.58, 0.32)
	var road := Color(0.62, 0.57, 0.5)
	_floor(OUT, HOME_DOOR + 8.0, 0.0, road, null)
	add_zone(OUT - 3.0, HOME_DOOR + 8.0, 10.5, 2.6)
	var pieces := 12
	for i in pieces:
		var length := (HOME_DOOR + 40.0 - OUT) / pieces
		_box(Vector3(length, 0.4, 44), Vector3(OUT + (i + 0.5) * length, -0.28, -24.6), grass)
		_box(Vector3(length, 0.4, 14), Vector3(OUT + (i + 0.5) * length, -0.4, 9.6), grass)
	for i in 15:  # Far hills.
		_box(Vector3(46, 7 + (i * 7) % 6, 4), Vector3(OUT - 20 + i * 28, 1.5, -62 - (i % 3) * 3), Color(0.5, 0.62, 0.66)).rotation.z = 0.04 * ((i % 3) - 1)
	_box(Vector3(0.4, 7.5, 24), Vector3(OUT - 0.4, 3.75, -14.7), CREAM)  # The school from outside.
	_box(Vector3(0.6, 0.4, 24.4), Vector3(OUT - 0.4, 7.6, -14.7), Color(0.65, 0.3, 0.22))
	# The school ground, with a swing of a normal size.
	for side: float in [-1.4, 1.4]:
		for lean: float in [-0.35, 0.35]:
			_box(Vector3(0.09, 2.7, 0.09), Vector3(112.0 + side, 1.3, -6.5 + lean * 1.8), Color(0.75, 0.25, 0.2)).rotation.x = -lean * 0.75
	_box(Vector3(3.0, 0.09, 0.09), Vector3(112.0, 2.6, -6.5), Color(0.75, 0.25, 0.2))
	for side: float in [-0.25, 0.25]:
		_box(Vector3(0.03, 2.0, 0.03), Vector3(112.0 + side, 1.6, -6.5), Color(0.3, 0.3, 0.3))
	_box(Vector3(0.6, 0.06, 0.25), Vector3(112.0, 0.6, -6.5), WOOD)
	for x: float in [98.0, 105.0, 121.0, 128.0]:
		_tree(x, -8.0 - fmod(x, 5.0))
	_wall(94.0, 137.0)
	for x: float in [137.4, 142.6]:  # The school gate.
		_box(Vector3(0.6, 2.8, 0.6), Vector3(x, 1.4, -3.4), CREAM)
	_box(Vector3(5.6, 0.5, 0.3), Vector3(140.0, 3.0, -3.4), Color(0.65, 0.3, 0.22))
	# Houses, trees and small shops along the street.
	for i in 18:
		var x := 150.0 + i * 14.0
		if i % 4 == 2:
			_shop(x, i)
		else:
			_house(x, i)
		_tree(x + 7.2, -5.0 - (i % 3) * 1.4)
	for i in 11:
		_box(Vector3(0.12, 4.6, 0.12), Vector3(148.0 + i * 24.0, 2.3, -3.2), Color(0.35, 0.35, 0.36))
		_box(Vector3(24.0, 0.03, 0.03), Vector3(160.0 + i * 24.0, 4.5, -3.2), Color(0.15, 0.15, 0.15))
	for x: float in [172.0, 246.0, 340.0]:  # Benches.
		_box(Vector3(1.7, 0.08, 0.5), Vector3(x, 0.5, -2.9), WOOD)
		_box(Vector3(1.7, 0.5, 0.07), Vector3(x, 0.85, -3.15), WOOD)
	_box(Vector3(0.1, 0.9, 0.9), Vector3(221.0, 0.5, -2.9), Color(0.15, 0.15, 0.15))  # A bicycle by the wall.
	_box(Vector3(0.1, 0.9, 0.9), Vector3(222.2, 0.5, -2.9), Color(0.15, 0.15, 0.15))
	_box(Vector3(1.2, 0.08, 0.08), Vector3(221.6, 0.85, -2.9), Color(0.7, 0.2, 0.2))
	# His home.
	_house(HOME_DOOR + 2.0, 0, -3.4, Color(0.95, 0.75, 0.5))
	_box(Vector3(1.1, 2.1, 0.12), Vector3(HOME_DOOR + 2.0, 1.05, -3.0), Color(0.3, 0.45, 0.6))
	GreyBox.barrier(self, Vector3(0.5, 9, 5), Vector3(HOME_DOOR + 6.0, 9, 0))
	add_trigger("end_sun", OUT + 7.0, _the_sun)
	add_trigger("end_talk", 240.0, _talk)
	add_trigger("end_at_home", HOME_DOOR + 1.0, _go_inside)


func _tree(x: float, z: float) -> void:
	_box(Vector3(0.35, 2.4, 0.35), Vector3(x, 1.2, z), Color(0.4, 0.28, 0.18))
	for i in 3:
		_box(Vector3(2.5 - i * 0.6, 1.0, 2.3 - i * 0.6), Vector3(x, 2.7 + i * 0.85, z), Color(0.3 + 0.05 * i, 0.55 + 0.04 * i, 0.26))


func _wall(from: float, to: float) -> void:
	_box(Vector3(to - from, 1.0, 0.25), Vector3((from + to) * 0.5, 0.5, -3.4), Color(0.86, 0.8, 0.68))


func _house(x: float, number: int, z := -7.5, color := Color.TRANSPARENT) -> void:
	var paint := color if color.a > 0.0 else Color.from_hsv(fmod(0.08 + number * 0.17, 1.0), 0.28, 0.93)
	var high := 3.4 + (number % 3) * 1.1
	var front := z + 0.42
	_box(Vector3(7.6, high, 5), Vector3(x, high * 0.5, z - 2.1), paint)
	_box(Vector3(8.2, 0.35, 5.6), Vector3(x, high + 0.15, z - 2.1), Color(0.62, 0.32, 0.24))
	for side: float in [-2.4, 2.4]:
		_box(Vector3(1.3, 1.1, 0.06), Vector3(x + side, 1.7, front), Color(0.5, 0.66, 0.78))
		_box(Vector3(1.5, 0.1, 0.12), Vector3(x + side, 1.1, front), CREAM)
	if color.a == 0.0:
		_box(Vector3(1.0, 2.0, 0.06), Vector3(x, 1.0, front), WOOD)


func _shop(x: float, number: int) -> void:
	_box(Vector3(6.0, 3.2, 4), Vector3(x, 1.6, -7.6), Color(0.88, 0.86, 0.8))
	_box(Vector3(5.0, 2.0, 0.08), Vector3(x, 1.1, -5.55), Color(0.55, 0.57, 0.6))  # Still closed.
	for i in 6:
		_box(Vector3(0.9, 0.08, 1.2), Vector3(x - 2.25 + i * 0.9, 2.55, -5.1), Color(0.9, 0.35, 0.25) if (i + number) % 2 else CREAM).rotation.x = 0.35


## Outside he closes his eyes and lifts his face to the sun, like in his first memory.
func _the_sun() -> void:
	await story.play("end_sun_scene", [
		{"close": 0.35},
		{"do": func(): player.model.act = &"sun"},
		{"wait": 4.4},
		{"do": func():
			tara.act = &"tap"
			tara.look = 0.0 if tara.position.x < player.global_position.x else 180.0},
		{"wait": 0.7},
		{"do": func():
			Sounds.play(&"clap", -16.0)
			tara.act = &""
			player.model.act = &""},
		{"wait": 0.5},
		{"do": func():
			Sounds.play(&"laugh", -9.0)
			player.model.feeling = &"laugh"},
		{"wait": 1.8},
	])
	tara.act = &""
	player.model.act = &""
	player.model.feeling = &""


func _talk() -> void:
	await story.play("end_talk_scene", [
		{"walk": true},
		{"say": "END_S19_FIRST", "by": &"tara", "pause": 0.2},
		{"say": "END_S19_NOTHING", "by": &"aran", "pause": 1.0},
	])


func _go_inside() -> void:
	tara.friend = null
	await Game.big_checkpoint(Vector3(HOME + 4.2, 0.05, 0.3), _evening)
	if is_inside_tree():
		_watch_tv()


# --- Scenes 20 and 21: home ------------------------------------------------------------------------------

const TV_X := HOME + 8.4
var _screen := MeshInstance3D.new()
var _tv_light: OmniLight3D
var _wire: MeshInstance3D
var _remote: MeshInstance3D
var _home_lamps: Array[OmniLight3D] = []
var _window: MeshInstance3D
var _show_time := -1.0
var _pictures: Array[Texture2D] = []


func _home() -> void:
	_floor(HOME, HOME + 14.0, 0.0, Color(0.58, 0.42, 0.3), Color(0.93, 0.83, 0.66), 4.2)
	for x: float in [HOME - 0.2, HOME + 14.2]:
		GreyBox.solid(self, Vector3(0.4, 4.2, 5), Vector3(x, 4.2, 0), Color(0.85, 0.74, 0.58))
	var zone := CameraZone.new()
	zone.size = Vector3(16, 8, 8)
	zone.position = Vector3(HOME + 7.0, 3, 0)
	zone.distance = 9.6
	zone.height = 2.3
	add_child(zone)
	_home_lamps = [_lamp(Vector3(HOME + 2.6, 2.6, 0.2), 7.0, 1.5), _lamp(Vector3(HOME + 9.5, 3.2, 1.2), 8.0, 1.1)]
	_box(Vector3(0.08, 1.7, 0.08), Vector3(HOME + 2.6, 0.85, -1.6), Color(0.4, 0.3, 0.2))
	_box(Vector3(0.7, 0.5, 0.7), Vector3(HOME + 2.6, 1.9, -1.6), Color(1.0, 0.85, 0.6), 0.8)
	_window = _box(Vector3(2.2, 1.5, 0.05), Vector3(HOME + 5.6, 2.3, BACK + 0.03), Color(0.95, 0.55, 0.35), 0.6)
	for bar: float in [-1.1, 0.0, 1.1]:
		_box(Vector3(0.07, 1.6, 0.08), Vector3(HOME + 5.6 + bar, 2.3, BACK + 0.06), CREAM)
	_box(Vector3(5.4, 0.03, 3.0), Vector3(HOME + 6.0, 0.02, 0.2), Color(0.6, 0.25, 0.22))
	# A deep chair.
	var red := Color(0.35, 0.45, 0.5)
	_box(Vector3(0.95, 0.42, 1.0), Vector3(HOME + 4.3, 0.21, 0.3), red)
	_box(Vector3(0.25, 1.15, 1.0), Vector3(HOME + 3.75, 0.6, 0.3), red)
	_box(Vector3(0.9, 0.25, 0.16), Vector3(HOME + 4.3, 0.55, -0.25), red)
	_box(Vector3(0.9, 0.5, 1.3), Vector3(TV_X, 0.25, -0.7), WOOD)
	var tv := Node3D.new()
	tv.position = Vector3(TV_X, 0.95, -0.7)
	tv.rotation.y = -0.85  # Turned to the chair, and a little to us.
	GreyBox.mesh(tv, Vector3(1.35, 0.95, 0.5), Vector3.ZERO, Color(0.2, 0.17, 0.15))
	GreyBox.mesh(tv, Vector3(0.09, 0.09, 0.04), Vector3(0.58, -0.3, 0.26), Color(0.8, 0.2, 0.15))
	var quad := QuadMesh.new()
	quad.size = Vector2(1.05, 0.75)
	_screen.mesh = quad
	_screen.position = Vector3(-0.08, 0.02, 0.262)
	tv.add_child(_screen)
	add_child(tv)
	_tv_light = add_lamp(Vector3(TV_X - 0.9, 1.2, 0.3), 0.0, 5.0, Color(0.7, 0.8, 1.0))
	_wire = _box(Vector3(2.1, 0.04, 0.04), Vector3(TV_X + 1.7, 0.5, -1.5), Color(0.08, 0.08, 0.08))
	_wire.rotation.y = 0.55
	_box(Vector3(0.05, 0.18, 0.14), Vector3(TV_X + 2.7, 0.5, BACK + 0.06), CREAM)
	_remote = _box(Vector3(0.18, 0.04, 0.07), Vector3(HOME + 4.75, 0.98, 0.45), Color(0.1, 0.1, 0.1))
	_remote.visible = false
	_tv_off()
	if player_was_past(HOME - 10.0) and not player_was_past(BED - 10.0):
		_evening()
		_watch_tv.call_deferred()


func _tv_off() -> void:
	_show_time = -1.0
	_screen.material_override = GreyBox.material(Color(0.03, 0.035, 0.04))
	_tv_light.light_energy = 0.0


func _evening() -> void:
	_day = false
	sun.visible = false
	_disc.visible = false
	tara.friend = null
	tara.visible = false
	environment.background_color = Color(0.05, 0.05, 0.07)
	environment.ambient_light_color = Color(1.0, 0.88, 0.72)
	environment.ambient_light_energy = 0.42
	player.model.act = &"chair"
	player.facing = 1.0


func _physics_process(delta: float) -> void:
	if _show_time >= 0.0:
		_show_time += delta
		_screen.material_override.albedo_texture = _pictures[int(_show_time * 2.5) % 2]
		_screen.position.x = -0.08


func _show_on() -> void:
	if _pictures.is_empty():
		_pictures = [Memories.funny_show(false), Memories.funny_show(true)]
	Sounds.play(&"click", -8.0)
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_screen.material_override = look
	_show_time = 0.0
	_tv_light.light_energy = 0.7


func _grey_dots() -> void:
	_show_time = -1.0
	_screen.material_override = NoiseWall.noise_look()
	_tv_light.light_energy = 1.1


## Moves him in a scene, with walking legs.
func _stroll(x: float, z: float, seconds: float) -> void:
	player.facing = signf(x - player.global_position.x)
	player.model.pretend = absf(x - player.global_position.x) / seconds
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(player, "global_position", Vector3(x, 0.02, z), seconds)
	tween.tween_callback(func(): player.model.pretend = 0.0)


func _watch_tv() -> void:
	var model := player.model
	player.control = false
	await story.play("end_scene_20", [
		{"do": func():
			player.control = false
			model.act = &"chair"
			model.feeling = &"asleep"},
		{"wait": 5.0},
		{"do": func():
			model.act = &"remote"
			model.feeling = &"calm"
			_remote.visible = true},
		{"wait": 1.2},
		{"do": func():
			_show_on()
			Sounds.play_music(Sounds.stream(&"song_home"))
			model.feeling = &"happy"},
		{"wait": 2.0},
		{"do": func():
			model.act = &"chair"
			_remote.visible = false},
		{"wait": 17.0},  # The camera stays far away and still.
	])
	if is_inside_tree():
		await _not_again()


func _not_again() -> void:
	var model := player.model
	await story.play("end_scene_21", [
		{"do": func():  # The picture shakes once.
			_screen.position.x = 0.05
			create_tween().tween_property(_screen, "position:x", -0.08, 0.25).set_trans(Tween.TRANS_ELASTIC)
			Sounds.play(&"buzz", -10.0)
			Sounds.stop_music()},
		{"wait": 1.3},
		{"do": func():
			_grey_dots()
			Sounds.start_noise(-20.0)},
		{"wait": 2.2},
		{"do": func(): camera.close = 0.8},
		{"wait": 1.0},
		{"do": func(): model.feeling = &"surprise"},
		{"wait": 2.0},
		{"do": func():
			model.seated = true
			model.feeling = &""
			model.act = &"no"},
		{"say": "END_S21_NO", "by": &"aran", "pause": 0.6},
		{"do": func():
			camera.close = 0.15
			model.seated = false
			model.act = &""
			_stroll(TV_X - 1.35, 0.4, 1.6)},
		{"wait": 1.8},
		{"do": func(): model.act = &"reach"},
		{"wait": 0.5},
		{"do": Sounds.play.bind(&"click")},  # He presses the button. The TV stays on.
		{"wait": 0.7},
		{"do": Sounds.play.bind(&"click", 2.0)},
		{"wait": 0.9},
		{"do": func():
			model.act = &""
			_stroll(TV_X + 1.5, 0.35, 1.3)},
		{"wait": 1.4},
		{"do": func(): model.act = &"reach"},
		{"wait": 0.5},
		{"do": func():  # He pulls out the wire. The TV still stays on.
			Sounds.play(&"creak", -4.0)
			_wire.create_tween().tween_property(_wire, "position", Vector3(TV_X + 1.3, 0.05, -0.7), 0.3)},
		{"wait": 1.2},
		{"do": func():
			model.act = &""
			player.facing = -1.0
			Sounds.start_noise(-13.0)
			_room_dark(2.4)},
		{"wait": 2.4},
		{"do": func():
			player.shake()
			camera.close = 0.85
			model.to_us = 0.85
			model.act = &"no"},
		{"say": "END_S21_REAL", "by": &"aran", "pause": 1.0},
		{"wait": 0.6},
		{"say": "END_S21_CALL_1", "by": &"mother", "pause": 0.4},
		{"do": func():  # He turns around. Nobody is there.
			model.act = &""
			model.to_us = 0.0
			camera.close = 0.35
			player.facing = 1.0},
		{"wait": 1.8},
		{"do": func():
			Hud.show_tv(0.3, 0.0, 1.6)
			Sounds.start_noise(-8.0)},
		{"say": "END_S21_CALL_2", "by": &"mother", "pause": 0.5},
		{"do": func():
			player.facing = -1.0
			Hud.show_tv(0.85, 0.0, 1.2)
			Sounds.start_noise(-3.0)},
		{"wait": 1.0},
		{"say": "END_S21_CALL_3", "by": &"mother", "pause": 0.0},
	])
	if not is_inside_tree():
		return
	player.control = false
	_white.color.a = 1.0  # White. Silence.
	Sounds.stop_noise()
	Sounds.stop_music()
	Hud.hide_tv(0.0)
	model.act = &""
	model.to_us = 0.0
	model.pretend = 0.0
	model.feeling = &""
	player.shaking = 0.0
	camera.close = 0.0
	await get_tree().create_timer(3.2, false).timeout
	if is_inside_tree():
		await _good_morning()


func _room_dark(seconds: float) -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(player.model.glow, "light_energy", 0.9, seconds)
	for lamp in _home_lamps:
		tween.tween_property(lamp, "light_energy", 0.0, seconds)
	tween.tween_property(environment, "ambient_light_energy", 0.03, seconds)
	tween.tween_property(_window, "material_override:emission_energy_multiplier", 0.0, seconds)
	tween.tween_property(_window, "material_override:albedo_color", Color(0.03, 0.03, 0.05), seconds)


# --- Scene 22 ----------------------------------------------------------------------------------------------

const TABLE := Vector3(BED + 6.6, 0.8, -1.7)
var _mother := Person.mother()


func _bedroom() -> void:
	_floor(BED, BED + 12.0, 0.0, Color(0.66, 0.5, 0.36), Color(0.72, 0.84, 0.88), 6.4)
	for x: float in [BED - 0.2, BED + 12.2]:
		GreyBox.solid(self, Vector3(0.5, 6.9, 5.7), Vector3(x, 6.4, 0), Color(0.66, 0.78, 0.83))
	var zone := CameraZone.new()
	zone.size = Vector3(14, 8, 8)
	zone.position = Vector3(BED + 6.0, 3, 0)
	zone.distance = 7.2
	zone.height = 2.0
	add_child(zone)
	GreyBox.solid(self, Vector3(2.5, 0.45, 1.2), Vector3(BED + 2.2, 0.45, 0.2), Color(0.9, 0.9, 0.95))
	_box(Vector3(0.12, 1.0, 1.3), Vector3(BED + 0.9, 0.5, 0.2), WOOD)
	_box(Vector3(0.5, 0.16, 0.8), Vector3(BED + 1.3, 0.52, 0.2), Color.WHITE)
	_box(Vector3(1.9, 1.4, 0.05), Vector3(BED + 3.4, 2.1, BACK + 0.03), Color(1.0, 0.95, 0.78), 1.0)
	for bar: float in [-0.95, 0.0, 0.95]:
		_box(Vector3(0.06, 1.5, 0.08), Vector3(BED + 3.4 + bar, 2.1, BACK + 0.06), Color.WHITE)
	_lamp(Vector3(BED + 3.4, 2.7, 0.6), 7.0, 1.3)
	_lamp(Vector3(BED + 8.4, 2.9, 1.0), 7.0, 1.1)
	# His table, with the photo and the notebook.
	_box(Vector3(2.4, 0.08, 1.0), TABLE - Vector3(0, 0.04, 0), Color(0.72, 0.54, 0.36))
	for side: float in [-1.1, 1.1]:
		_box(Vector3(0.08, 0.76, 0.9), TABLE + Vector3(side, -0.42, 0), WOOD)
	_box(Vector3(1.04, 0.62, 0.05), TABLE + Vector3(-0.5, 0.33, -0.2), WOOD).rotation.x = -0.15
	var photo := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.94, 0.53)
	photo.mesh = quad
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_texture = Memories.school_photo()
	photo.material_override = look
	photo.position = TABLE + Vector3(-0.5, 0.335, -0.17)
	photo.rotation.x = -0.15
	add_child(photo)
	var notebook := Node3D.new()
	notebook.position = TABLE + Vector3(0.5, 0.17, 0.12)
	notebook.rotation.x = -0.95
	GreyBox.mesh(notebook, Vector3(0.78, 0.56, 0.03), Vector3.ZERO, Color(0.97, 0.96, 0.9), 0.1)
	GreyBox.mesh(notebook, Vector3(0.05, 0.56, 0.04), Vector3(-0.39, 0, 0), Color(0.2, 0.4, 0.65))
	for line: Array in [["END_NOTE", 0.07], ["NAME_KAEL", -0.07]]:
		var words := Label3D.new()
		words.text = line[0]
		words.font_size = 64
		words.pixel_size = 0.0012
		words.outline_size = 0
		words.modulate = Color(0.8, 0.06, 0.06)
		words.position = Vector3(0.02, line[1], 0.02)
		notebook.add_child(words)
	add_child(notebook)
	# The old TV in the corner. It is off.
	_box(Vector3(1.0, 0.5, 0.8), Vector3(BED + 9.6, 0.25, -1.8), WOOD)
	_box(Vector3(0.9, 0.66, 0.5), Vector3(BED + 9.6, 0.83, -1.8), Color(0.3, 0.2, 0.14))
	_box(Vector3(0.66, 0.48, 0.03), Vector3(BED + 9.55, 0.84, -1.54), Color(0.06, 0.07, 0.08))
	_box(Vector3(0.12, 2.1, 1.1), Vector3(BED + 11.95, 1.05, 0.3), WOOD)
	_mother.position = Vector3(BED + 4.3, 0, 0.35)
	_mother.look = 180.0
	_mother.act = &"hips"
	_mother.visible = false
	add_child(_mother)
	_mother.settle()
	_mother.head.feeling = &"angry"


## The camera leaves him slowly, looks at the table, and comes back.
func _look_at_table() -> void:
	var eye := Camera3D.new()
	eye.fov = camera.fov
	add_child(eye)
	eye.global_transform = camera.global_transform
	eye.h_offset = camera.h_offset
	eye.v_offset = camera.v_offset
	eye.current = true
	var over := func(x: float) -> Transform3D:
		var place := TABLE + Vector3(x, 0.75, 1.45)
		return Transform3D(Basis.IDENTITY, place).looking_at(TABLE + Vector3(x, 0.24, -0.1))
	var tween := eye.create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(eye, "h_offset", 0.0, 0.6)
	tween.parallel().tween_property(eye, "v_offset", 0.0, 0.6)
	tween.parallel().tween_property(eye, "global_transform", over.call(-0.5), 3.0)
	tween.tween_interval(3.0)
	tween.tween_property(eye, "global_transform", over.call(0.5), 2.0)
	tween.tween_interval(3.2)
	tween.tween_callback(func(): tween.kill())
	eye.name = "TableEye"


func _camera_back() -> void:
	var eye: Camera3D = get_node_or_null("TableEye")
	if eye == null:
		return
	var from := eye.global_transform
	var tween := eye.create_tween()
	tween.tween_method(func(part: float):
		eye.global_transform = from.interpolate_with(camera.global_transform, part), 0.0, 1.0, 2.2).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		camera.current = true
		eye.queue_free())


func _good_morning() -> void:
	var model := player.model
	Hud.set_dark(true)
	_white.color.a = 0.0
	_day = false
	sun.visible = false
	tara.friend = null
	tara.visible = false
	model.seated = false
	model.seat = 0.1  # He sits up on the bed, with his legs in front of him.
	model.glow.light_energy = 0.0
	player.return_to(Vector3(BED + 2.9, 0.47, 0.2))
	player.facing = 1.0
	player.control = false
	environment.background_color = Color(0.7, 0.85, 0.95)
	environment.ambient_light_color = Color(1.0, 0.97, 0.9)
	environment.ambient_light_energy = 0.6
	_mother.visible = true
	model.face.sweat = true
	model.act = &"sleep"
	camera.close = 1.0
	camera.eye = 1.0
	camera.jump_to_target()
	await get_tree().create_timer(1.2, false).timeout
	if not is_inside_tree():
		return
	camera.jump_to_target()
	await story.play("end_scene_22", [
		{"do": func():
			Hud.fade_from_dark(0.5)
			Sounds.play(&"bird", -12.0)},
		{"wait": 1.4},
		{"do": func(): model.feeling = &"surprise"},  # His eyes open, as in the first scene.
		{"wait": 1.0},
		{"do": func(): model.feeling = &"fear"},
		{"do": func(): Game.learn_name(&"mother")},
		{"do": func():
			camera.eye = 0.0
			camera.close = 0.25
			_offset(0.6, 0.0)},
		{"say": "END_S22_UP", "by": &"mother", "pause": 0.4},
		{"do": func():
			model.act = &"chair"
			player.shaking = 3.0},
		{"wait": 2.4},
		{"do": func():
			model.seated = true
			model.act = &"look"},
		{"do": func(): model.feeling = &"confused"},
		{"wait": 2.0},
		{"close": 0.8},
		{"do": func(): model.act = &"bed"},  # Is it real?
		{"wait": 1.6},
		{"do": func(): model.act = &"face"},
		{"wait": 1.6},
		{"close": 0.25},
		{"do": _offset.bind(3.4, 0.0)},  # He looks at the old TV in the corner. It is off.
		{"wait": 3.0},
		{"do": func():
			_offset(0.6, 0.0)
			model.act = &"chair"},
		{"say": "END_S22_WAS", "by": &"aran", "pause": 1.2},
		{"say": "END_S22_WHAT", "by": &"mother", "pause": 0.5},
		{"do": func(): _mother.head.feeling = &"happy"},  # Her eyes are kind.
		{"wait": 0.8},
		{"say": "END_S22_HURRY", "by": &"tara", "pause": 0.4},
		{"do": func(): model.feeling = &"surprise"},
		{"wait": 1.0},
		{"do": func(): model.feeling = &"happy"},
		{"wait": 1.0},
		{"do": _look_at_table},
		{"wait": 11.6},
		{"do": func():
			_camera_back()
			_mother.speed = 1.7
			_mother.walk_to(BED + 11.4)},
		{"wait": 3.4},
		{"do": func():
			model.seated = false
			model.act = &"sleep"
			model.feeling = &"laugh"
			model.face.tears = true
			_offset(-0.8, -0.4)},
		{"wait": 0.9},
		{"do": Sounds.play.bind(&"laugh", -8.0)},
		{"wait": 2.6},
	])
	if not is_inside_tree():
		return
	player.control = false
	_finish()


func _offset(x: float, y: float) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(camera, "h_offset", x, 1.4)
	tween.tween_property(camera, "v_offset", y, 1.4)


## The picture closes like an old TV. Then "The end.", and only then the credits.
func _finish() -> void:
	Hud.set_dark(false)
	Sounds.play(&"click")
	var off := PictureOff.new()
	_over.add_child(off)
	await off.finished
	var page := CreditsPage.new()
	_over.add_child(page)
	await page.closed
	if is_inside_tree():
		Hud.set_dark(true)
		Game.finish_chapter()
