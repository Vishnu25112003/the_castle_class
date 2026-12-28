class_name HidingPlace
extends Area3D
## A safe locker. It always has a soft line of light, so it never looks like the
## zombie's locker. Grab to go in, and grab or jump to come out.

var _user: Player
var _wait := 0.0


func _ready() -> void:
	collision_layer = Layers.TRIGGER | Layers.HIDING_PLACE
	collision_mask = 0
	set_meta("usable", self)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.3, 2.6, 1.4)  # Short, so it never takes the grab meant for a mat.
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0, 1.3, 0.4)
	add_child(collider)
	GreyBox.mesh(self, Vector3(1.5, 3.2, 0.1), Vector3(0, 1.6, -0.5), Color(0.14, 0.2, 0.19))
	for side: float in [-0.75, 0.75]:
		GreyBox.mesh(self, Vector3(0.08, 3.2, 1.0), Vector3(side, 1.6, 0), Color(0.2, 0.3, 0.28))
		GreyBox.mesh(self, Vector3(0.03, 3.0, 0.03), Vector3(side * 0.95, 1.6, 0.5), Style.WARM, 0.35)


func use(player: Player) -> void:
	if _user or player.carried:
		return
	_user = player
	_wait = 0.2
	player.hold_still()
	player.hidden = true
	player.global_position = global_position + Vector3(0, 0.02, 0.0)


func _physics_process(delta: float) -> void:
	if _user == null:
		return
	if _user.state != Player.State.HELD:
		_user = null
		return
	_wait -= delta
	if _wait <= 0.0 and _user.control and (Input.is_action_just_pressed("grab") or Input.is_action_just_pressed("jump")
			or Input.is_action_just_pressed("jump_back")):
		_user.global_position = global_position + Vector3(0, 0.02, 1.1)
		_user.let_go()
		_user = null
