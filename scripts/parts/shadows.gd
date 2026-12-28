class_name Shadows
extends Node3D
## Shadows of children on the ground. They run to Aran when he stands in the
## dark, and stop where a safe light starts. Their touch pulls him down.

const SPEED := 4.4
const TOUCH := 0.5

@export var from_x := 0.0
@export var to_x := 20.0
@export var count := 5
@export var speed := SPEED

var active := true:
	set(value):
		active = value
		visible = value

var _children: Array[Node3D] = []
var _time := 0.0


func _ready() -> void:
	for i in count:
		var child := GreyMonsters.child_shadow(0.9 + 0.12 * (i % 3))
		child.position = Vector3(lerpf(from_x, to_x, (i + 0.7) / count), 0, -1.2 + 0.7 * (i % 4))
		add_child(child)
		_children.append(child)


func in_danger(player: Player) -> bool:
	var place := player.global_position
	return place.x > from_x and place.x < to_x and place.y < global_position.y + 0.7 \
			and player.state != Player.State.HELD and not SafeLight.covered(place, get_tree())


func _physics_process(delta: float) -> void:
	if not active or Game.busy or Loader.busy or Game.chapter == null:
		return
	_time += delta
	var player := Game.chapter.player
	var hunting := in_danger(player) and player.control
	for i in _children.size():
		var child := _children[i]
		var x := child.global_position.x
		var goal := player.global_position.x if hunting else player.global_position.x + (i - count * 0.5 + 0.5) * 1.9
		goal = clampf(goal, from_x, to_x)
		if SafeLight.covered(child.global_position, get_tree()):
			# A light came here. It runs out on the nearer side.
			child.global_position.x += (signf(x - _middle(x)) if x != _middle(x) else 1.0) * SPEED * 2.0 * delta
		else:
			var next := move_toward(x, goal, (speed if hunting else minf(speed, 2.4)) * delta)
			if not SafeLight.covered(Vector3(next, 0, 0), get_tree()):
				child.global_position.x = next
		var gap := player.global_position.x - child.global_position.x
		var moved := absf(child.global_position.x - x) > 0.005
		child.position.y = absf(sin(_time * 9.0 + i)) * 0.12 if moved else 0.0
		child.rotation.z = 0.12 * sin(_time * 9.0 + i) if moved else 0.0
		if hunting:
			child.global_position.z = move_toward(child.global_position.z, player.global_position.z, 3.0 * delta)
			if absf(gap) < TOUCH:
				Game.caught()
				return


## The middle of the light that covers this place.
func _middle(x: float) -> float:
	for light: SafeLight in get_tree().get_nodes_in_group(SafeLight.GROUP):
		if light.on and absf(light.global_position.x - x) < light.radius:
			return light.global_position.x
	return x
