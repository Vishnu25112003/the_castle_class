class_name ShinyLid
extends PushBlock
## A metal lid that throws a line of light back. Hold it, then turn it with away and near.

signal light_moved

## From -1 to 1: where the light falls.
var aim := -0.95


func _ready() -> void:
	super()
	GreyBox.fill(self, Vector3(0.45, 1.1, 1.2), Color(0.72, 0.76, 0.82))
	GreyBox.mesh(self, Vector3(0.47, 0.8, 0.9), Vector3.ZERO, Color(0.85, 0.9, 1.0), 0.12)
	for side: float in [-0.5, 0.5]:  # A raised rim, and a dent from an old fall.
		GreyBox.mesh(self, Vector3(0.5, 0.07, 1.22), Vector3(0, side * 1.05, 0), Color(0.5, 0.54, 0.6))
		GreyBox.mesh(self, Vector3(0.5, 1.1, 0.07), Vector3(0, 0, side * 1.15), Color(0.5, 0.54, 0.6))
	GreyBox.mesh(self, Vector3(0.48, 0.16, 0.22), Vector3(0, -0.2, 0.25), Color(0.6, 0.65, 0.72)).rotation.x = 0.5


func turn(amount: float) -> void:
	if absf(amount) < 0.0001:
		return
	aim = clampf(aim - amount * 0.55, -1.0, 1.0)
	light_moved.emit()
