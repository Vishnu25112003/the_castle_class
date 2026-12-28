class_name FlyingTray
extends AnimatableBody3D
## A metal tray under a moving magnet.

const SIZE := Vector3(2.2, 0.16, 1.8)

var speed := 2.6
var goal := Vector3.ZERO

var _magnet: MeshInstance3D


func _ready() -> void:
	sync_to_physics = false
	collision_layer = Layers.WORLD
	collision_mask = 0
	GreyBox.fill(self, SIZE, Color(0.55, 0.58, 0.63))
	(get_child(1) as MeshInstance3D).material_override = GreyBox.material(Color(0.55, 0.58, 0.63), 0.12)
	_magnet = GreyBox.mesh(get_parent(), Vector3(1.4, 0.5, 1.2), Vector3(position.x, 7.4, position.z), Color(0.75, 0.16, 0.12), 0.35)
	goal = position


func there() -> bool:
	return position.is_equal_approx(goal)


func carries(player: Player) -> bool:
	var gap := player.global_position - global_position
	return absf(gap.x) < SIZE.x * 0.5 + 0.2 and absf(gap.z) < SIZE.z * 0.5 + 0.2 and gap.y > -0.1 and gap.y < 0.6 and player.is_on_floor()


func _physics_process(delta: float) -> void:
	position = position.move_toward(goal, speed * delta)
	_magnet.position.x = position.x
	_magnet.position.z = position.z
