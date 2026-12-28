class_name InkBoat
extends Area3D
## A wooden pencil box that floats on the rising ink. Left and right push it
## with a ruler. The ink is one simple dark block that rises.

signal boarded

@export var from_x := 0.0
@export var to_x := 10.0

var level := 0.0
var user: Player
var speed := 0.0

var _surface: MeshInstance3D
var _time := 0.0
var _floor_y := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.PLAYER
	_floor_y = global_position.y
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 2.0, 3.2)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 1.0
	add_child(collider)
	var wood := Color(0.6, 0.42, 0.2)
	GreyBox.mesh(self, Vector3(2.4, 0.12, 1.4), Vector3(0, 0.06, 0), wood, 0.05)
	for z: float in [-0.7, 0.7]:
		GreyBox.mesh(self, Vector3(2.4, 0.4, 0.08), Vector3(0, 0.25, z), wood, 0.08)
	for x: float in [-1.2, 1.2]:
		GreyBox.mesh(self, Vector3(0.08, 0.4, 1.4), Vector3(x, 0.25, 0), wood, 0.08)
	_surface = GreyBox.mesh(self, Vector3(to_x - from_x + 6.0, 12.0, 5.0), Vector3.ZERO, Color(0.01, 0.01, 0.03))
	(_surface.material_override as StandardMaterial3D).roughness = 0.08
	_surface.top_level = true
	_surface.visible = false


func surface_y() -> float:
	return _floor_y + level


func _physics_process(delta: float) -> void:
	_time += delta
	_surface.visible = level > 0.01
	_surface.global_position = Vector3((from_x + to_x) * 0.5, surface_y() - 6.0, 0)
	global_position.y = surface_y() - (0.08 + 0.03 * sin(_time * 1.7) if level > 0.1 else 0.0)
	if user == null:
		if level > 0.02 and not Game.busy:  # Only when there is ink to float on.
			for body in get_overlapping_bodies():
				if body is Player and body.control and body.state == Player.State.NORMAL and body.carried == null:
					user = body
					user.hold_still()
					user.model.act = &"stand"
					boarded.emit()
					break
		return
	if user.state != Player.State.HELD:
		user = null
		return
	var push := Input.get_axis("move_left", "move_right") if user.control else 0.0
	speed = lerpf(speed, push * 2.2, 1.0 - exp(-1.8 * delta))
	global_position.x = clampf(global_position.x + speed * delta, from_x, to_x)
	if absf(push) > 0.2:
		user.facing = signf(push)
	user.global_position = global_position + Vector3(0, 0.13, 0)


func leave(place: Vector3) -> void:
	if user:
		user.model.act = &""
		user.global_position = place
		user.let_go()
	user = null
