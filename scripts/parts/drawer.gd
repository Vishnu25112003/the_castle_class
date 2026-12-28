class_name Drawer
extends PushBlock
## One drawer of the tall cupboard. It slides to the left, out of the cupboard.

signal moved(drawer: Drawer)

const LONGEST := 3.4

var closed_x := 0.0
var size := Vector3(3.4, 0.8, 2.2)


func _ready() -> void:
	super()
	collision_mask = 0
	weight = 0.8
	GreyBox.fill(self, size - Vector3(0.0, 0.01, 0.0), Color(0.4, 0.33, 0.27))
	GreyBox.mesh(self, Vector3(0.05, size.y - 0.16, size.z - 0.2), Vector3(-size.x * 0.5 - 0.015, 0, 0), SchoolThings.OLD_WOOD)
	for side: float in [-0.5, 0.5]:
		GreyBox.mesh(self, Vector3(size.x, 0.05, 0.05), Vector3(0, size.y * 0.5 - 0.05, side * size.z), SchoolThings.DARK_WOOD)
	GreyBox.mesh(self, Vector3(0.08, 0.14, 0.7), Vector3(-size.x * 0.5 - 0.04, 0.0, 0.0), Color(0.75, 0.6, 0.3), 0.15)


func _physics_process(_delta: float) -> void:
	pass  # A drawer never falls.


## How far it is pulled out, in metres.
func out() -> float:
	return closed_x - position.x


func is_steady() -> bool:
	return true


func can_be_held(from: Vector3) -> bool:
	var above := global_position.y - from.y
	var front := global_position.x - size.x * 0.5
	return above > 0.1 and above < 1.7 and from.x < front and front - from.x < 0.75 \
			and absf(from.z - global_position.z) < size.z * 0.5


func can_move(motion: Vector3) -> bool:
	var next := out() - motion.x
	if next < 0.0 or next > LONGEST:
		return false
	moved.emit.call_deferred(self)
	return true
