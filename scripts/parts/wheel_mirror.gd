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
	var gold := Color(0.42, 0.33, 0.18)
	for side: float in [-1.0, 1.0]:
		SchoolThings.round_bar(self, Vector3(side * 0.46, -1.2, 0.66), Vector3(side * 0.46, 1.22, 0.66), 0.045, gold)
		SchoolThings.round_bar(self, Vector3(-0.48, side * 1.2, 0.66), Vector3(0.48, side * 1.2, 0.66), 0.045, gold)
		for z: float in [-0.5, 0.5]:
			Face.ball(self, Vector3(0.2, 0.2, 0.08), Vector3(side * 0.38, -1.24, z * 1.3), Color(0.07, 0.07, 0.08))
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
