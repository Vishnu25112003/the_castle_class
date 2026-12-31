extends Node3D
## Grey room for trying Aran's controls. Not part of the story.
## From left to right: things to carry, book and giant chair and desk, steps,
## two gaps, low tunnel, ladder, pipe, swing over a wide hole, full darkness.

const DEPTH := 4.0

var player := Player.new()
var camera := SideCamera.new()


func _ready() -> void:
	_build_world()
	_build_things()
	player.position = Vector3(-4.0, 0.1, 0.0)
	add_child(player)
	camera.target = player
	add_child(camera)
	if DisplayServer.is_touchscreen_available() or OS.has_feature("mobile"):
		var layer := CanvasLayer.new()
		layer.add_child(TouchControls.new())
		add_child(layer)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Loader.go(Loader.TITLE)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Loader.go(Loader.TITLE)


func _floor(from: float, to: float, y := 0.0, edges := true) -> void:
	GreyBox.solid(self, Vector3(to - from, 1.0, DEPTH), Vector3((from + to) * 0.5, y, 0.0))
	if edges:
		GreyBox.hole_edge(self, from + 0.04, y, DEPTH)
		GreyBox.hole_edge(self, to - 0.04, y, DEPTH)


func _lamp(place: Vector3, energy := 2.2) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = place
	lamp.light_color = Color(1.0, 0.72, 0.38)
	lamp.light_energy = energy
	lamp.omni_range = 6.5
	add_child(lamp)
	var bulb := GreyBox.mesh(self, Vector3.ONE * 0.18, place, Color(1.0, 0.75, 0.4), 2.0)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _zone(x: float, y: float, size: Vector3, distance: float, height: float, yaw := 0.0) -> void:
	var zone := CameraZone.new()
	zone.position = Vector3(x, y, 0.0)
	zone.size = size
	zone.distance = distance
	zone.height = height
	zone.yaw = yaw
	add_child(zone)


func _build_world() -> void:
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_COLOR
	sky.environment.background_color = Color(0.004, 0.006, 0.012)
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color = Color(0.3, 0.42, 0.75)
	sky.environment.ambient_light_energy = 0.05
	add_child(sky)

	# Back wall you can see, and a front wall you cannot.
	GreyBox.solid(self, Vector3(76.0, 18.0, 0.5), Vector3(28.0, 14.0, -DEPTH * 0.5 - 0.25), GreyBox.WALL)
	GreyBox.barrier(self, Vector3(76.0, 30.0, 0.5), Vector3(28.0, 20.0, DEPTH * 0.5 + 0.25))
	GreyBox.solid(self, Vector3(1.0, 18.0, DEPTH), Vector3(-7.5, 14.0, 0.0), GreyBox.WALL)
	GreyBox.solid(self, Vector3(1.0, 18.0, DEPTH), Vector3(64.5, 14.0, 0.0), GreyBox.WALL)

	_floor(-7.0, 17.0)
	# Giant chair and desk. Aran needs the book to reach the chair.
	GreyBox.solid(self, Vector3(2.6, 0.3, 2.4), Vector3(5.0, 3.3, -0.6), GreyBox.FURNITURE)
	for x: float in [3.85, 6.15]:
		GreyBox.solid(self, Vector3(0.25, 3.0, 0.25), Vector3(x, 3.0, -1.6), GreyBox.FURNITURE)
	GreyBox.solid(self, Vector3(4.6, 0.3, 2.8), Vector3(8.8, 5.6, -0.5), GreyBox.FURNITURE)
	for x: float in [6.8, 10.9]:
		GreyBox.solid(self, Vector3(0.3, 5.3, 0.3), Vector3(x, 5.3, -1.6), GreyBox.FURNITURE)
	_lamp(Vector3(8.8, 7.4, 0.2), 2.6)
	_zone(6.8, 4.0, Vector3(9.0, 8.0, DEPTH), 12.5, 3.4)

	for i in 4:
		GreyBox.solid(self, Vector3(0.6, 0.3 * (i + 1), DEPTH), Vector3(12.8 + i * 0.6, 0.3 * (i + 1), 0.0))
	GreyBox.solid(self, Vector3(1.9, 1.2, DEPTH), Vector3(16.05, 1.2, 0.0))
	GreyBox.hole_edge(self, 16.96, 1.2, DEPTH)
	_lamp(Vector3(15.6, 3.4, -1.4))

	_floor(18.3, 21.5, 1.2)   # A gap of 1.3 metres: walk and jump.
	_floor(24.2, 36.0, 1.2)   # A gap of 2.7 metres: run and jump.
	_lamp(Vector3(20.0, 3.4, -1.4), 1.6)

	# Low tunnel. Its front wall must open, so that Aran is never hidden.
	GreyBox.solid(self, Vector3(3.0, 2.4, DEPTH), Vector3(28.0, 4.8, 0.0), GreyBox.WALL)
	GreyBox.solid(self, Vector3(3.0, 1.2, 0.2), Vector3(28.0, 2.4, DEPTH * 0.5 - 0.1), GreyBox.WALL)

	# Ladder up, then a pipe further up.
	GreyBox.solid(self, Vector3(4.0, 0.4, 2.0), Vector3(33.0, 5.2, -1.0), GreyBox.FURNITURE)
	_climbable(Vector3(32.0, 1.2, 0.3), 4.0, Vector3(0.0, 4.0, -0.8), 0.5)
	GreyBox.solid(self, Vector3(3.0, 0.4, 1.0), Vector3(36.0, 8.4, -1.5), GreyBox.FURNITURE)
	_climbable(Vector3(34.7, 5.2, -0.75), 3.2, Vector3(0.4, 3.2, -0.7), 0.14)
	_lamp(Vector3(33.6, 7.0, -1.4), 1.8)
	_zone(33.5, 6.0, Vector3(6.0, 10.0, DEPTH), 11.0, 2.8, -8.0)

	# A hole that is too wide to jump. Swing over it.
	var rope := SwingRope.new()
	rope.length = 5.0
	rope.position = Vector3(39.0, 9.0, 0.0)
	add_child(rope)
	GreyBox.solid(self, Vector3(0.5, 0.5, DEPTH), Vector3(39.0, 9.5, 0.0), GreyBox.FURNITURE)
	_lamp(Vector3(39.0, 7.0, -1.5), 1.6)
	_zone(39.0, 5.0, Vector3(5.0, 10.0, DEPTH), 12.0, 2.4)

	# Full darkness with a hole. No lamp is allowed here.
	_floor(42.0, 52.0, 1.2)
	_floor(53.3, 64.0, 1.2)


func _climbable(place: Vector3, height: float, exit: Vector3, width: float) -> void:
	var climb := Climbable.new()
	climb.position = place
	climb.height = height
	climb.first_bar = 0.3
	climb.top_exit = exit
	add_child(climb)
	var color := Color(0.5, 0.42, 0.3)
	if width < 0.3:
		GreyBox.mesh(climb, Vector3(width, height, width), Vector3(0.0, height * 0.5, 0.0), color, 0.06)
		return
	for side: float in [-0.5, 0.5]:
		GreyBox.mesh(climb, Vector3(0.07, height, 0.07), Vector3(side * width, height * 0.5, 0.0), color, 0.06)
	for i in int(height / 0.4):
		GreyBox.mesh(climb, Vector3(width, 0.06, 0.06), Vector3(0.0, 0.3 + i * 0.4, 0.0), color, 0.06)


func _build_things() -> void:
	var book := PushBlock.new()
	book.name = "Book"
	GreyBox.fill(book, Vector3(1.6, 1.0, 1.8), Color(0.42, 0.2, 0.18))
	book.position = Vector3(1.0, 0.52, -0.5)
	add_child(book)
	_carryable("Ball", 0.18, false, Vector3(-2.4, 0.3, 0.5), Color(0.75, 0.6, 0.25))
	_carryable("Key", 0.24, true, Vector3(-1.3, 0.35, 0.9), Color(0.6, 0.55, 0.42))


func _carryable(label: String, half: float, heavy: bool, place: Vector3, color: Color) -> void:
	var thing := Carryable.new()
	thing.name = label
	thing.heavy = heavy
	thing.reach = half
	GreyBox.fill(thing, Vector3.ONE * half * 2.0, color)
	thing.position = place
	add_child(thing)
