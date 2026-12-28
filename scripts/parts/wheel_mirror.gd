class_name WheelMirror
extends PushBlock
## A big mirror on wheels. The last one is turned with away and near.

signal placed

@export var goal_x := 0.0
@export var turns := false

var is_placed := false
var aim := 0.0

var _glass: MeshInstance3D


func _ready() -> void:
	super()
	weight = 1.2
	GreyBox.fill(self, Vector3(1.0, 2.6, 1.3), Color(0.24, 0.2, 0.16))
	_glass = GreyBox.mesh(self, Vector3(0.84, 2.3, 0.04), Vector3(0, 0, 0.66), Color(0.5, 0.6, 0.72), 0.25)


func can_move(motion: Vector3) -> bool:
	if is_placed or turns:
		return false
	if (global_position.x - goal_x) * signf(motion.x) > -0.05 and motion.x > 0.0:
		_place()
		return false
	return super(motion)


func turn(amount: float) -> void:
	if not turns or is_placed or absf(amount) < 0.0001:
		return
	aim = clampf(aim + absf(amount) * 0.7, 0.0, 1.0)
	_glass.rotation.y = 0.5 * aim
	if aim >= 1.0:
		_place()


func _place() -> void:
	is_placed = true
	Sounds.play(&"tick")
	placed.emit()


func show_placed() -> void:
	is_placed = true
	if not turns:
		global_position.x = goal_x
	else:
		_glass.rotation.y = 0.5
