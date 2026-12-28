class_name PowerDoor
extends AnimatableBody3D
## An electric door that slides up. It cannot close while something is under it.

const HEIGHT := 3.4

var powered := false
## How high something under the door is. 0 when nothing is there.
var blocked := Callable()
var up := 0.0

var _lamp: MeshInstance3D
var _home := 0.0
var _shown := -1


func _ready() -> void:
	sync_to_physics = false
	collision_layer = Layers.WORLD
	collision_mask = 0
	GreyBox.fill(self, Vector3(0.35, HEIGHT, 4.9), Color(0.4, 0.42, 0.46))
	position.y += HEIGHT * 0.5
	_home = position.y
	var frame := get_parent()
	GreyBox.mesh(frame, Vector3(0.5, 0.35, 5.0), Vector3(position.x, HEIGHT + 0.2, 0), Color(0.22, 0.24, 0.28))
	_lamp = GreyBox.mesh(frame, Vector3(0.35, 0.22, 0.4), Vector3(position.x - 0.3, HEIGHT + 0.55, 0.9), Color(0.15, 0.15, 0.15))
	# Above the door is wall.
	GreyBox.solid(frame, Vector3(0.5, 9.0, 5.0), Vector3(position.x, HEIGHT + 9.38, 0), GreyBox.WALL)


func is_open() -> bool:
	return up > 1.8


func open_now() -> void:
	powered = true
	up = HEIGHT - 0.1
	position.y = _home + up


func _physics_process(delta: float) -> void:
	if _shown != int(powered):
		_shown = int(powered)
		_lamp.material_override = GreyBox.material(Color(0.3, 1.0, 0.4) if powered else Color(0.5, 0.1, 0.08), 1.6 if powered else 0.6)
	var low: float = blocked.call() if blocked.is_valid() else 0.0
	if Game.chapter:
		var player := Game.chapter.player
		if absf(player.global_position.x - global_position.x) < 0.55:
			low = maxf(low, 1.85)
	var goal := HEIGHT - 0.1 if powered else minf(low, up)
	if absf(goal - up) > 0.01:
		up = move_toward(up, goal, (3.0 if powered else 2.4) * delta)
		position.y = _home + up
		if is_equal_approx(up, goal):
			Sounds.play(&"thump", -8.0)
