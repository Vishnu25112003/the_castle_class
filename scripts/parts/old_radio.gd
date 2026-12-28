class_name OldRadio
extends Node3D
## The old radio on the small stage. Four parts go in, one at a time. Then its
## antenna turns toward the moon until the noise becomes a voice.

signal part_added(part: String)
signal tuned

const PARTS := ["Battery", "Wire", "Speaker", "Antenna"]
const MOON := 0.62
const NEAR := 0.07

var inside: Array[String] = []
var aim := -0.7
var user: Player
var is_tuned := false

var _lamps: Array[MeshInstance3D] = []
var _antenna := Node3D.new()
var _good := 0.0
var _wait := 0.0
var _noise := AudioStreamPlayer3D.new()


func _ready() -> void:
	GreyBox.mesh(self, Vector3(1.9, 1.1, 0.7), Vector3(0, 0.55, 0), Color(0.42, 0.27, 0.16), 0.06)
	GreyBox.mesh(self, Vector3(0.8, 0.7, 0.05), Vector3(-0.4, 0.55, 0.36), Color(0.2, 0.17, 0.14))
	for i in 7:  # Cloth and thin wooden lines over the speaker.
		GreyBox.mesh(self, Vector3(0.03, 0.66, 0.03), Vector3(-0.7 + i * 0.1, 0.55, 0.39), Color(0.36, 0.23, 0.14))
	GreyBox.mesh(self, Vector3(0.72, 0.16, 0.02), Vector3(0.5, 0.6, 0.36), Color(0.75, 0.65, 0.4), 0.3)
	for side: float in [0.28, 0.72]:
		SchoolThings.round_bar(self, Vector3(side, 0.3, 0.35), Vector3(side, 0.3, 0.44), 0.1, Color(0.16, 0.1, 0.07))
	GreyBox.mesh(self, Vector3(2.0, 0.08, 0.78), Vector3(0, 1.1, 0), Color(0.34, 0.21, 0.12))
	for i in 4:
		_lamps.append(GreyBox.mesh(self, Vector3(0.12, 0.12, 0.05), Vector3(0.25 + 0.18 * i, 0.85, 0.36), Color(0.12, 0.12, 0.12)))
	_antenna.position = Vector3(0.6, 1.1, 0)
	GreyBox.mesh(_antenna, Vector3(0.05, 2.0, 0.05), Vector3(0, 1.0, 0), Color(0.75, 0.78, 0.82), 0.2)
	_antenna.visible = false
	add_child(_antenna)
	var area := Area3D.new()
	area.collision_layer = Layers.TRIGGER
	area.collision_mask = 0
	area.set_meta("takes", self)
	area.set_meta("usable", self)
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 1.8, 2.2)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0, 0.7, 0.8)
	area.add_child(collider)
	add_child(area)
	_noise.stream = Sounds.stream(&"noise")
	_noise.bus = &"Effects"
	_noise.volume_db = -14.0
	add_child(_noise)


func take(part: Carryable, _where: Node3D) -> bool:
	if not String(part.name) in PARTS or String(part.name) in inside:
		return false
	add_part(part)
	part_added.emit(String(part.name))
	return true


func add_part(part: Carryable) -> void:
	inside.append(String(part.name))
	part.pick_up()
	part.visible = false
	part.global_position = global_position
	_lamps[inside.size() - 1].material_override = GreyBox.material(Style.WARM, 1.6)
	_antenna.visible = "Antenna" in inside
	Sounds.play(&"click", -4.0)


func use(player: Player) -> void:
	if user or is_tuned or inside.size() < PARTS.size():
		return
	user = player
	_wait = 0.25
	user.hold_still()
	user.model.act = &"look"
	_noise.play()


func _physics_process(delta: float) -> void:
	_antenna.rotation.z = -aim
	if user == null:
		return
	if user.state != Player.State.HELD:
		_leave()
		return
	_wait -= delta
	var side := Input.get_axis("move_left", "move_right") if user.control else 0.0
	aim = clampf(aim + side * 0.55 * delta, -1.1, 1.1)
	var gap := absf(aim - MOON)
	_noise.volume_db = lerpf(-30.0, -10.0, clampf(gap, 0.0, 1.0))
	# The small lamps show how near he is, for players who cannot hear the noise.
	for i in 4:
		_lamps[i].material_override.emission_energy_multiplier = 2.6 if gap < NEAR + 0.22 * (3 - i) else 0.25
	_good = _good + delta if gap < NEAR and absf(side) < 0.2 else 0.0
	if _good > 0.9:
		is_tuned = true
		_leave()
		tuned.emit()
	elif _wait <= 0.0 and user.control and (Input.is_action_just_pressed("grab") or Input.is_action_just_pressed("jump")):
		_leave()


func _leave() -> void:
	_noise.stop()
	if user:
		user.model.act = &""
		user.let_go()
	user = null


func burn_out() -> void:
	for lamp in _lamps:
		lamp.material_override = GreyBox.material(Color(0.1, 0.1, 0.1))
