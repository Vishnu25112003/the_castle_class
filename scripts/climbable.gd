class_name Climbable
extends Area3D
## A ladder, pipe or still rope. The origin is the foot of the climb.

@export var height := 4.0
## Where Aran steps off at the top, measured from the origin.
@export var top_exit := Vector3(0.0, 4.0, -0.8)


func _ready() -> void:
	collision_layer = Layers.TRIGGER
	collision_mask = 0
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.7, height, 0.7)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = height * 0.5
	add_child(collider)
