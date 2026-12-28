class_name PushBlock
extends CharacterBody3D
## A heavy thing that Aran can push and pull, such as the fallen book.

## 1 is normal. A heavier block moves more slowly.
@export var weight := 1.0

const GRAVITY := 22.0


func _ready() -> void:
	collision_layer = Layers.MOVABLE
	collision_mask = Layers.SOLID | Layers.PLAYER


func _physics_process(delta: float) -> void:
	velocity = Vector3(0.0, velocity.y - GRAVITY * delta, 0.0)
	move_and_slide()


## False while it falls. Drawers are always steady.
func is_steady() -> bool:
	return is_on_floor()


## `from` is where Aran's feet are. He must stand at the side, not on it or behind it.
func can_be_held(from: Vector3) -> bool:
	var chest := from + Vector3.UP * 0.4
	var query := PhysicsRayQueryParameters3D.create(chest,
			Vector3(global_position.x, chest.y, from.z), Layers.SOLID)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == self


## Away and near while holding it. Only some things turn, such as the shiny lid.
func turn(_amount: float) -> void:
	pass


func can_move(motion: Vector3) -> bool:
	return is_steady() and not test_move(global_transform.translated(Vector3.UP * 0.03), motion)
