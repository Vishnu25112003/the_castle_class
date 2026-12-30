class_name BookLift
extends Node3D
## Two baskets on one rope. Books go into the left one, and Aran stands in the
## right one. He weighs as much as two small books.

signal reached_top
signal too_fast

const ARAN := 2

@export var rise := 7.0
@export var other_x := -3.0
## The white face on the rope. It is gone after Attack 30.
@export var climber := true

var weight := 0
var moving := false
var speed := 0.0

var _a := Node3D.new()
var _b := Node3D.new()
var _beam := Node3D.new()
var _inside: Array[Carryable] = []
var _wait := 0.0
var _beast := Creatures.scratcher()


func _ready() -> void:
	for basket: Node3D in [_a, _b]:
		add_child(basket)
		GreyBox.mesh(basket, Vector3(1.7, 0.08, 1.7), Vector3(0, 0.03, 0), Color(0.45, 0.34, 0.2))
		for side: float in [-0.85, 0.85]:
			GreyBox.mesh(basket, Vector3(0.05, 0.3, 1.7), Vector3(side, 0.18, 0), Color(0.5, 0.38, 0.22), 0.05)
		GreyBox.mesh(basket, Vector3(0.05, 16.0, 0.05), Vector3(0, 8.2, -0.7), Color(0.5, 0.44, 0.34), 0.05)
	_b.position.x = other_x
	GreyBox.mesh(self, Vector3(1.9, 0.02, 1.9), Vector3(other_x, 0.012, 0), Color(0.01, 0.01, 0.015))
	# The beam shows which side is heavier.
	_beam.position = Vector3(other_x * 0.5, 3.4, -1.6)
	GreyBox.mesh(_beam, Vector3(absf(other_x), 0.12, 0.12), Vector3.ZERO, Color(0.7, 0.56, 0.3), 0.25)
	add_child(_beam)
	var area := Area3D.new()
	area.collision_layer = Layers.TRIGGER
	area.collision_mask = 0
	area.set_meta("takes", self)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.7, 1.4, 1.7)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.7
	area.add_child(collider)
	_b.add_child(area)
	_beast.visible = false
	_beast.rotation.z = PI * 0.5
	add_child(_beast)


## A book from his hands goes into the first free place in the basket.
func take(book: Carryable, _where: Node3D) -> bool:
	if moving or not book.is_in_group(&"lift_books"):
		return false
	for place: Vector3 in [Vector3(-0.45, 0, -0.35), Vector3(0.45, 0, -0.35), Vector3(-0.45, 0, 0.35), Vector3(0.45, 0, 0.35)]:
		var goal := _b.global_position + place + Vector3(0, 0.12 + 0.5 * (book.get_child(0).shape as BoxShape3D).size.y, 0)
		if _inside.any(func(other: Node3D): return Vector2(other.global_position.x - goal.x, other.global_position.z - goal.z).length() < 0.3):
			continue
		book.pick_up()
		book.collision_layer = Layers.MOVABLE  # He can take it out again.
		book.global_position = goal
		book.reset_physics_interpolation()
		_inside.append(book)
		Sounds.play(&"creak", -10.0)
		return true
	return false


func _books() -> Array[Node]:
	return get_tree().get_nodes_in_group(&"lift_books")


func _physics_process(delta: float) -> void:
	if Game.chapter == null or Game.busy:
		return
	var player := Game.chapter.player
	if moving:
		_ride(player, delta)
		return
	_inside.clear()
	weight = 0
	for book: Carryable in _books():
		if book == player.carried:
			continue
		var from := book.global_position - _b.global_position
		if absf(from.x) < 1.0 and absf(from.z) < 1.1 and from.y < 1.5:
			_inside.append(book)
			weight += int(book.get_meta("weight"))
	var place := player.global_position - _a.global_position
	var standing := absf(place.x) < 0.7 and absf(place.z) < 0.95 and place.y < 0.4 and player.is_on_floor() \
			and player.carried == null and player.control
	var difference := weight - (ARAN if standing else 0)
	_beam.rotation.z = lerpf(_beam.rotation.z, clampf(difference * 0.09, -0.3, 0.3), 1.0 - exp(-5.0 * delta))
	_wait = _wait + delta if standing else 0.0
	if standing and difference > 0 and _wait > 0.7:
		moving = true
		speed = 0.9 if difference == 1 else 9.0
		player.hold_still()
		for book in _inside:
			book.pick_up()
			book.reparent(_b)
		Sounds.play(&"creak", -6.0)


func _ride(player: Player, delta: float) -> void:
	if player.state != Player.State.HELD:
		return
	_a.position.y = move_toward(_a.position.y, rise, speed * delta)
	_b.position.y = -_a.position.y
	player.global_position = _a.global_position + Vector3(0, 0.08, 0)
	var slow := speed < 2.0
	# Halfway, a white face is climbing the rope under him.
	_beast.visible = climber and slow and _a.position.y > rise * 0.4
	_beast.position = Vector3(0, _a.position.y - lerpf(6.0, 3.4, _a.position.y / rise), -0.3)
	if _a.position.y >= rise:
		moving = false
		set_physics_process(false)
		_beast.visible = false
		if slow:
			_top_floor()
			player.let_go()
			reached_top.emit()
		else:
			Sounds.play(&"bell")
			too_fast.emit()


## Now he can stand in the basket. Before this he would fall through it.
func _top_floor() -> void:
	GreyBox.barrier(self, Vector3(1.7, 0.1, 1.7), Vector3(0, rise + 0.02, 0))


func show_done() -> void:
	set_physics_process(false)
	if not climber:  # It stays at the top.
		_a.position.y = rise
		_b.position.y = -rise
		_top_floor()
		return
	_a.position.y = -6.0  # The basket fell with the beast.
	_b.position.y = 14.0
