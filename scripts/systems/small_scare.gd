class_name SmallScare
extends Area3D
## Frightens the player between real attacks. It never hurts Aran, and it makes
## no checkpoint. Connect `happened` to the thing that moves.

signal happened

@export var id := ""
## A puzzle or attack that must be finished first.
@export var needs := ""
@export var size := Vector3(1.0, 4.0, 4.0)


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.PLAYER
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = size.y * 0.5
	add_child(collider)


func _physics_process(_delta: float) -> void:
	if Game.busy or Loader.busy or Game.is_marked("seen", id) or not Game.is_finished(needs):
		return
	for body in get_overlapping_bodies():
		if body is Player and body.control:
			_happen()
			return


func _happen() -> void:
	Game.mark("seen", id)
	happened.emit()
