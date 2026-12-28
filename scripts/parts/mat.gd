class_name Mat
extends Carryable
## A door mat. Nobody hears a step on it.

const HALF := 0.65


func _ready() -> void:
	super()
	reach = HALF
	GreyBox.fill(self, Vector3(HALF * 2.0, 0.08, 1.5), Color(0.5, 0.36, 0.22))
	GreyBox.mesh(self, Vector3(HALF * 2.0 - 0.2, 0.085, 1.3), Vector3.ZERO, Color(0.62, 0.45, 0.27), 0.08)
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true


func is_under(place: Vector3, extra := 0.15) -> bool:
	return not freeze and absf(place.x - global_position.x) < HALF + extra \
			and absf(place.z - global_position.z) < 0.95 and absf(place.y - global_position.y) < 0.4


func can_take(player: Player) -> bool:
	return not is_under(player.global_position, 0.0)
