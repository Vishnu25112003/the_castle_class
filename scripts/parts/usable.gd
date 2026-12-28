class_name Usable
extends Area3D
## Something Aran can use with grab: a ring, a pen or a ruler.

signal used

@export var size := Vector3(1.2, 1.8, 2.0)
@export var enabled := true


func _ready() -> void:
	collision_layer = Layers.TRIGGER if enabled else 0
	collision_mask = 0
	set_meta("usable", self)
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = size.y * 0.5
	add_child(collider)


func set_enabled(value: bool) -> void:
	enabled = value
	collision_layer = Layers.TRIGGER if enabled else 0


func use(_player: Player) -> void:
	if enabled:
		used.emit()
