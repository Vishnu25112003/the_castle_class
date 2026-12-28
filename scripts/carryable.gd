class_name Carryable
extends RigidBody3D
## A thing that Aran can pick up, carry, put down and throw.

## Heavy things make Aran slower and stop high jumps.
@export var heavy := false
## Half of the largest side. Used to find free space when it is put down.
@export var reach := 0.25


func _ready() -> void:
	collision_layer = Layers.MOVABLE
	collision_mask = Layers.SOLID | Layers.PLAYER


## A mat cannot be taken while he stands on it.
func can_take(_player: Player) -> bool:
	return true


var _home := Vector3.INF


## A thing the story needs can never be lost.
func _physics_process(_delta: float) -> void:
	if _home == Vector3.INF:
		_home = global_position
	elif not freeze and global_position.y < _home.y - 12.0:
		let_go(_home, Vector3.ZERO)


func pick_up() -> void:
	freeze = true
	collision_layer = 0
	collision_mask = 0


func let_go(place: Vector3, speed: Vector3) -> void:
	global_position = place
	reset_physics_interpolation()
	collision_layer = Layers.MOVABLE
	collision_mask = Layers.SOLID | Layers.PLAYER
	freeze = false
	linear_velocity = speed
	angular_velocity = Vector3.ZERO
