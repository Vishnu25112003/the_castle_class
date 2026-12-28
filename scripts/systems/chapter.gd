class_name Chapter
extends Node3D
## Base of every chapter. It can always be built again from the last checkpoint,
## so being caught or closing the game gives exactly the same place.

@export var number := 1

var player := Player.new()
var camera := SideCamera.new()
var story := StoryPlayer.new()
var environment := Environment.new()
## The first scene opens its own eyes, so loading must not fade in.
var starts_dark := false
## The Little Lights that he found fly around him.
var lights_follow := true


## Each chapter builds its rooms here.
func _build() -> void:
	pass


## Where the chapter begins.
func _start_place() -> Vector3:
	return Vector3(0.0, 0.1, 0.0)


## Called once, only when the chapter begins for the first time.
func _begin() -> void:
	pass


func _init() -> void:
	GreyBox.clean = false


func _ready() -> void:
	Game.chapter = self
	_make_dark()
	_build()
	Scenery.dress(self)
	add_child(story)
	player.position = _start_place()
	add_child(player)
	camera.target = player
	add_child(camera)
	player.fell.connect(Game.caught)
	Sounds.start_place(int(Game.now["chapter"]) if mood else Sounds.NOWHERE)
	if DisplayServer.is_touchscreen_available() or OS.has_feature("mobile"):
		var layer := CanvasLayer.new()
		layer.layer = 10
		layer.add_child(TouchControls.new())
		add_child(layer)
	var fresh: bool = Game.now["place"].is_empty()
	if not fresh:
		_read_state(Game.now)
	for i in Game.now["lights"].size() if lights_follow else 0:
		LittleLight.follow(self, player, i)
	camera.jump_to_target()
	_draw_monsters_once()
	if fresh:
		_begin.call_deferred()


## The first picture of a shape can take a moment. So every monster of the attacks is
## drawn small and once while the screen is still dark, and never waits later.
func _draw_monsters_once() -> void:
	var shown: Array[HorrorAttack] = []
	for attack: HorrorAttack in find_children("*", "HorrorAttack", true, false):
		if attack.state == HorrorAttack.State.WAITING:
			shown.append(attack)
			attack.visual.visible = true
			attack.visual.global_position = camera.global_position - camera.global_basis.z * 3.0
			attack.visual.scale = Vector3.ONE * 0.01
	for i in 2:
		await get_tree().process_frame
	for attack in shown:
		if is_instance_valid(attack) and attack.state == HorrorAttack.State.WAITING:
			attack.visual.visible = false


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	Sounds.stop_music()
	if Game.chapter == self:
		Game.chapter = null


## Real life in the last part of the story is bright and clean.
var mood := true
var air := RoomAir.new()
## Where the ground is sand, from x to x. Only for the sound of his steps.
var sand: Array[Vector2] = []


## Far things sink into dark blue. Small lights shine softly. Dust floats in the light.
func _make_mood() -> void:
	if not mood:
		return
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_light_color = Color(0.03, 0.05, 0.1)
	environment.fog_light_energy = 1.0
	environment.fog_depth_begin = 13.0
	environment.fog_depth_end = 46.0
	environment.fog_density = 0.85
	environment.fog_sky_affect = 0.0
	environment.glow_enabled = true
	environment.glow_intensity = 0.4
	environment.glow_bloom = 0.0
	environment.glow_hdr_threshold = 1.25
	add_child(air)


func _make_dark() -> void:
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.004, 0.006, 0.012)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.3, 0.42, 0.75)
	environment.ambient_light_energy = 0.13
	environment.adjustment_enabled = true
	_make_mood()
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	_use_brightness()
	Settings.changed.connect(_use_brightness)


## A warm lamp. Rooms have only one or two real lights.
func add_lamp(place: Vector3, energy := 2.0, reach := 6.0, color := Color(1.0, 0.72, 0.38)) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.position = place
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.add_to_group(&"lamps")
	add_child(lamp)
	return lamp


## A piece of floor with the wall behind it. Short pieces, because a phone can
## only light one block with a few lamps.
func add_corridor(from: float, to: float, y := 0.0, depth := 5.0, wall := GreyBox.WALL) -> void:
	var pieces := maxi(1, ceili((to - from) / 14.0))
	var length := (to - from) / pieces
	for i in pieces:
		var x := from + (i + 0.5) * length
		GreyBox.solid(self, Vector3(length, 1, depth), Vector3(x, y, 0))
		GreyBox.solid(self, Vector3(length, 16, 0.5), Vector3(x, y + 15, -depth * 0.5 - 0.25), wall)
	GreyBox.barrier(self, Vector3(to - from, 24, 0.5), Vector3((from + to) * 0.5, y + 20, depth * 0.5 + 0.25))


## Dark for a moment, and he is somewhere else. Not a checkpoint.
func blink_to(place: Vector3) -> void:
	player.control = false
	await Hud.fade_to_dark(0.35)
	if not is_inside_tree() or Game.busy:
		return
	player.return_to(place)
	camera.jump_to_target()
	player.control = true
	await Hud.fade_from_dark(0.35)


func add_zone(from: float, to: float, distance: float, height: float, yaw := 0.0) -> void:
	var zone := CameraZone.new()
	zone.size = Vector3(to - from, 16.0, 8.0)
	zone.position = Vector3((from + to) * 0.5, 6.0, 0.0)
	zone.distance = distance
	zone.height = height
	zone.yaw = yaw
	add_child(zone)


func add_light(id: String, place: Vector3) -> void:
	var light := LittleLight.new()
	light.id = id
	light.position = place
	add_child(light)


## Something that happens once when Aran walks here.
func add_trigger(id: String, x: float, action: Callable, size := Vector3(1.0, 9.0, 8.0)) -> SmallScare:
	var trigger := SmallScare.new()
	trigger.id = id
	trigger.size = size
	trigger.position.x = x
	trigger.happened.connect(action)
	add_child(trigger)
	return trigger


func _use_brightness() -> void:
	environment.adjustment_brightness = Settings.read("brightness")
	if mood:
		environment.glow_enabled = Settings.quality() > 0


func write_state(data: Dictionary) -> void:
	var place := player.global_position
	data["chapter"] = number
	data["place"] = [place.x, place.y, place.z]
	data["facing"] = player.facing
	data["carried"] = String(player.carried.name) if player.carried else ""
	var things := {}
	for thing in _saved_things():
		var at: Vector3 = thing.global_position
		things[String(thing.name)] = [at.x, at.y, at.z]
	data["things"] = things


func _read_state(data: Dictionary) -> void:
	for puzzle in find_children("*", "Puzzle", true, false):
		if Game.is_marked("solved", puzzle.id):
			puzzle.restore()
	for thing in _saved_things():
		var at: Variant = data["things"].get(String(thing.name))
		if at is Array and at.size() == 3:
			thing.global_position = Vector3(at[0], at[1], at[2])
	var place: Array = data["place"]
	player.return_to(Vector3(place[0], place[1], place[2]))
	player.last_safe_place = player.global_position
	player.facing = data["facing"]
	var held := find_child(data["carried"], true, false) if data["carried"] else null
	if held is Carryable:
		player.carried = held
		held.pick_up()


func _saved_things() -> Array[Node]:
	return find_children("*", "Carryable", true, false) + find_children("*", "PushBlock", true, false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and pause():
		get_viewport().set_input_as_handled()


## Not in the dark of a checkpoint, and not while something loads.
func pause() -> bool:
	if Game.busy or Loader.busy or get_tree().paused:
		return false
	add_child(PauseMenu.new())
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		pause()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		# A call or another app. The last checkpoint is already saved. Test windows on a PC go on.
		if is_inside_tree() and (OS.has_feature("mobile") or not OS.is_debug_build()):
			pause()
