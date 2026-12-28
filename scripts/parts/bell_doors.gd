class_name BellDoors
extends Node3D
## Doors that look the same. Only one is right, and the watch ticks near it.
## When the bell rings, the right one changes.

signal chosen(right: bool)
signal rang

const HEAR := 2.2

@export var places: Array[Vector3] = []
## Seconds between bells. 0 means it rings only when something calls ring().
@export var every := 0.0
@export var locked := false
## How far from the wall a door can be opened. Less when other things lie near.
@export var deep := 2.4
## False when something else than the watch must show the right door.
@export var ticks := true

var right := 0
var active := true
var left := 0.0

var _panels: Array[Node3D] = []


class Door:
	extends Area3D
	var owner_doors: BellDoors
	var number := 0

	func use(_player: Player) -> void:
		owner_doors.open(number)


func _ready() -> void:
	left = every
	for i in places.size():
		var door := Door.new()
		door.owner_doors = self
		door.number = i
		door.collision_layer = Layers.TRIGGER
		door.collision_mask = 0
		door.set_meta("usable", door)
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.5, 3.0, deep)
		var collider := CollisionShape3D.new()
		collider.shape = shape
		collider.position = Vector3(0, 1.5, deep * 0.5 - 0.2)
		door.add_child(collider)
		door.position = places[i]
		GreyBox.mesh(door, Vector3(1.95, 4.3, 0.1), Vector3(0, 2.15, 0.0), Color(0.12, 0.14, 0.14))
		for side: float in [-1.0, 1.0]:
			GreyBox.mesh(door, Vector3(0.24, 4.6, 0.2), Vector3(side * 1.08, 2.3, 0.02), Color(0.2, 0.15, 0.12))
		GreyBox.mesh(door, Vector3(2.6, 0.3, 0.26), Vector3(0, 4.55, 0.03), Color(0.2, 0.15, 0.12))
		_panels.append(GreyBox.mesh(door, Vector3(1.9, 4.2, 0.12), Vector3(0, 2.1, 0.08), Color(0.3, 0.24, 0.19)))
		var panel: Node3D = _panels.back()
		for place: Vector3 in [Vector3(-0.42, 0.95, 0.08), Vector3(0.42, 0.95, 0.08), Vector3(-0.42, -0.95, 0.08), Vector3(0.42, -0.95, 0.08)]:
			GreyBox.mesh(panel, Vector3(0.64, 1.6, 0.05), place, Color(0.25, 0.19, 0.15))
		for y: float in [-1.5, 0.0, 1.5]:
			GreyBox.mesh(panel, Vector3(0.4, 0.1, 0.03), Vector3(-0.72, y, 0.075), Color(0.13, 0.13, 0.14))
		GreyBox.mesh(door, Vector3(0.16, 0.4, 0.05), Vector3(0.7, 1.5, 0.17), Color(0.3, 0.24, 0.14))
		Face.ball(door, Vector3(0.15, 0.15, 0.12), Vector3(0.7, 1.55, 0.24), Color(0.75, 0.6, 0.3), 0.2)
		add_child(door)
	right = randi() % maxi(places.size(), 1)


func _physics_process(delta: float) -> void:
	if not active or Game.busy or Game.chapter == null:
		return
	if every > 0.0:
		left -= delta
		if left <= 0.0:
			ring()
	var player := Game.chapter.player
	if locked or not ticks or not player.control:
		return
	var away := absf(player.global_position.x - (global_position + places[right]).x)
	if away < HEAR and absf(player.global_position.y - (global_position + places[right]).y) < 3.0:
		player.watch.strength = maxf(player.watch.strength, 1.0 - 0.6 * away / HEAR)


## The doors change places. The right one is never the same twice in a row.
func ring() -> void:
	left = every
	Sounds.play(&"bell", -8.0)
	right = (right + 1 + randi() % maxi(places.size() - 1, 1)) % places.size()
	for panel in _panels:  # All doors shake, so nobody can see which one is right.
		var tween := create_tween()
		for k in 4:
			tween.tween_property(panel, "position:x", 0.07 if k % 2 == 0 else -0.07, 0.05)
		tween.tween_property(panel, "position:x", 0.0, 0.05)
	rang.emit()


func open(number: int) -> void:
	if not active or Game.busy:
		return
	if locked:
		Sounds.play(&"thump", -6.0)
		return
	chosen.emit(number == right)
