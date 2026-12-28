class_name GiantClock
extends Area3D
## A stopped clock. Aran holds the long hand, and his weight walks it around.
## Each full turn moves the short hand by one hour.

signal moved
signal reached

@export var radius := 3.2
@export var hour := 9.0
@export var goal := 11.0

var user: Player

var _long := Node3D.new()
var _short := Node3D.new()
var _wait := 0.0
var _still := 0.0
var _ledge := Vector3.ZERO


func _ready() -> void:
	collision_layer = Layers.TRIGGER
	collision_mask = 0
	set_meta("usable", self)
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.2, 1.8, 3.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(-2.3, radius - 0.4, 0.6)
	add_child(collider)
	var face := CylinderMesh.new()
	face.top_radius = radius + 0.4
	face.bottom_radius = radius + 0.4
	face.height = 0.2
	var visual := MeshInstance3D.new()
	visual.mesh = face
	visual.rotation.x = PI * 0.5
	visual.material_override = GreyBox.material(Color(0.62, 0.6, 0.52), 0.05)
	add_child(visual)
	for i in 12:
		var angle := TAU * (i + 1) / 12.0
		var number := Label3D.new()
		number.text = str(i + 1)
		number.font_size = 130
		number.pixel_size = 0.005
		number.modulate = Color(0.08, 0.07, 0.06)
		number.outline_size = 0
		number.position = Vector3(sin(angle), cos(angle), 0) * (radius - 0.25) + Vector3(0, 0, 0.13)
		add_child(number)
	for hand: Array in [[_long, radius - 0.1, 0.16, 0.24], [_short, radius * 0.55, 0.24, 0.18]]:
		GreyBox.mesh(hand[0], Vector3(hand[2], hand[1], 0.06), Vector3(0, hand[1] * 0.5, hand[3]), Color(0.1, 0.08, 0.07), 0.02)
		add_child(hand[0])
	# He holds a long peg at the end of the hand.
	GreyBox.mesh(_long, Vector3(0.1, 0.1, 1.1), Vector3(0, radius - 0.3, 0.75), Color(0.5, 0.42, 0.25), 0.1)
	_show()


func _show() -> void:
	_long.rotation.z = -TAU * fposmod(hour, 1.0)
	_short.rotation.z = -TAU * hour / 12.0


func _tip() -> Vector3:
	return _long.global_transform * Vector3(0, radius - 0.3, 1.2)


func use(player: Player) -> void:
	if user or player.carried or hour == goal:
		return
	user = player
	_ledge = player.global_position
	_wait = 0.25
	player.hold_still()


func _physics_process(delta: float) -> void:
	if user == null:
		return
	if user.state != Player.State.HELD:
		user = null
		return
	_wait -= delta
	var side := Input.get_axis("move_left", "move_right") if user.control else 0.0
	if absf(side) > 0.2:
		_still = 0.0
		hour = clampf(hour + signf(side) * delta / 3.4, 1.0, 12.9)
		user.facing = signf(side)
		moved.emit()
	elif absf(hour - goal) < 0.05:
		hour = goal  # He must stop here himself. Then the hands catch.
	_show()
	user.global_position = _tip() + Vector3.DOWN * 1.6
	if hour == goal:
		_still += delta
		if _still > 0.7:
			_leave()
			reached.emit()
			return
	if _wait <= 0.0 and user.control and (Input.is_action_just_pressed("grab") or Input.is_action_just_pressed("jump")):
		_leave()


func _leave() -> void:
	user.global_position = _ledge
	user.let_go()
	user = null


func show_goal() -> void:
	hour = goal
	_show()
