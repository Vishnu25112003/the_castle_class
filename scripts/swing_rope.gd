class_name SwingRope
extends Node3D
## A rope or chain that hangs from this node and swings with Aran's weight.

signal weight_changed(holding: bool)

const GRAVITY := 14.0
const DAMPING := 0.25
const PUMP := 2.6
const MAX_ANGLE := 1.15

@export var length := 4.0
## The rope goes on below his hands.
@export var tail := 0.6

var angle := 0.0
var angular_speed := 0.0
## From -1 to 1: which way the person hanging here is leaning.
var pump := 0.0
var occupied := false:
	set(value):
		if occupied != value:
			occupied = value
			weight_changed.emit(value)

var _pivot := Node3D.new()
var _grip := Area3D.new()


func _ready() -> void:
	process_physics_priority = -1
	add_child(_pivot)
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.05
	mesh.bottom_radius = 0.05
	mesh.height = length + tail
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = GreyBox.material(Color(0.5, 0.44, 0.34), 0.05)
	visual.position.y = -(length + tail) * 0.5
	_pivot.add_child(visual)

	_grip.collision_layer = Layers.TRIGGER
	_grip.collision_mask = 0
	_grip.set_meta("swing", self)
	# Deep, because judging depth in the air is hard and a near miss feels unfair.
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.6, 0.7, 3.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	_grip.add_child(collider)
	_grip.position.y = -length
	_pivot.add_child(_grip)


func _physics_process(delta: float) -> void:
	var push := pump * PUMP / length if occupied else 0.0
	angular_speed += (-GRAVITY / length * sin(angle) - DAMPING * angular_speed + push) * delta
	angle += angular_speed * delta
	if absf(angle) > MAX_ANGLE:
		angle = clampf(angle, -MAX_ANGLE, MAX_ANGLE)
		angular_speed = 0.0
	_pivot.rotation.z = angle


func grip_position() -> Vector3:
	return _pivot.global_transform * Vector3(0.0, -length, 0.0)


func grip_velocity() -> Vector3:
	var speed := angular_speed * length
	return global_basis * Vector3(speed * cos(angle), speed * sin(angle), 0.0)
