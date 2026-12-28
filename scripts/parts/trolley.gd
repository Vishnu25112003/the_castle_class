class_name Trolley
extends Area3D
## A book trolley. Aran pushes it, jumps on, and it rolls down the slope.

signal started

@export var path: Array[Vector3] = []

var speed := 0.0

var _user: Player
var _next := 0
var _done := false


func _ready() -> void:
	collision_layer = Layers.TRIGGER
	collision_mask = Layers.PLAYER
	set_meta("usable", self)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.6, 2.2, 5.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 1.1
	add_child(collider)
	GreyBox.mesh(self, Vector3(1.8, 0.14, 1.2), Vector3(0, 0.5, 0), Color(0.45, 0.35, 0.25), 0.08)
	GreyBox.mesh(self, Vector3(0.1, 1.1, 1.2), Vector3(0.9, 1.0, 0), Color(0.45, 0.35, 0.25), 0.08)
	for x: float in [-0.7, 0.7]:
		GreyBox.mesh(self, Vector3(0.3, 0.3, 1.3), Vector3(x, 0.2, 0), Color(0.1, 0.1, 0.1))


func use(player: Player) -> void:
	if _user or _done:
		return
	_user = player
	speed = 3.0
	player.hold_still()
	started.emit()


func _physics_process(delta: float) -> void:
	if _user == null:
		if not _done:
			for body in get_overlapping_bodies():  # Running into it is enough.
				if body is Player and body.control and body.global_position.y > global_position.y - 0.2:
					use(body)
		return
	if _user.state != Player.State.HELD:
		_user = null
		return
	speed = minf(speed + 5.0 * delta, 9.5)
	global_position = global_position.move_toward(path[_next], speed * delta)
	_user.facing = 1.0
	_user.global_position = global_position + Vector3(0, 0.58, 0)
	if global_position.is_equal_approx(path[_next]):
		_next += 1
		if _next >= path.size():
			_done = true
			_user.let_go(Vector3(4.0, 3.0, 0.0))
			_user = null
