class_name CameraZone
extends Area3D
## While Aran is inside, the camera uses this distance and angle.

@export var size := Vector3(6.0, 8.0, 6.0)
@export var distance := 9.0
@export var height := 2.2
## Degrees. Turns the camera a little to one side.
@export var yaw := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.PLAYER
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	add_child(collider)
	body_entered.connect(func(_body): get_tree().call_group("side_camera", "enter_zone", self))
	body_exited.connect(func(_body): get_tree().call_group("side_camera", "leave_zone", self))
