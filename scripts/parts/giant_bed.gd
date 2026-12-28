class_name GiantBed
extends Node3D
## A bed as tall as Aran. He can stand under it, and nobody sees him there.

signal changed(bed: GiantBed)

const WIDTH := 2.4
const TOP := 2.05

enum Inside { NOBODY, CHILD, PILLOWS }

var inside := Inside.CHILD
## "blanket", "curtain" or "" when the child is not covered.
var cover := "blanket"
var lift := 0.0
var user: Player
## Called with the bed and the thing in his hands. Returns true when it is used.
var gets := Callable()
## Called when he grabs with empty hands. Returns true when something happened.
var grabbed := Callable()

var _wait := 0.0
var _body: StaticBody3D
var _child := Node3D.new()
var _cover: MeshInstance3D


func _ready() -> void:
	var wood := Color(0.27, 0.2, 0.16)
	_body = GreyBox.solid(self, Vector3(WIDTH, 0.3, 1.9), Vector3(0, TOP, -1.45), Color(0.5, 0.5, 0.52))
	for x: float in [-1.12, 1.12]:
		for z: float in [-2.3, -0.6]:
			SchoolThings.round_bar(_body, Vector3(x, 0.15 - TOP, z + 1.45), Vector3(x, 1.15 if x < 0.0 else 0.4, z + 1.45), 0.075, wood, 0.06, 0.05)
			Face.ball(_body, Vector3.ONE * 0.2, Vector3(x, 1.2 if x < 0.0 else 0.44, z + 1.45), wood, 0.05)
	GreyBox.mesh(_body, Vector3(0.1, 0.62, 1.7), Vector3(-1.13, 0.62, 0), wood, 0.05)
	GreyBox.mesh(_body, Vector3(2.2, 0.16, 0.08), Vector3(0, -0.2, 0.86), wood, 0.05)
	for side: float in [-0.5, 0.42]:
		Face.ball(_body, Vector3(0.62, 0.28, 0.8), Vector3(-0.78, 0.2, side), Color(0.7, 0.71, 0.74), 0.05)
	_child.position = Vector3(0, 0.15, 0)
	_body.add_child(_child)
	Face.ball(_child, Vector3(0.44, 0.44, 0.42), Vector3(-0.8, 0.3, 0), Color(0.6, 0.52, 0.47), 0.08)  # No face.
	Face.ball(_child, Vector3(0.36, 0.42, 0.44), Vector3(-0.93, 0.33, -0.04), Color(0.09, 0.07, 0.06), 0.03)
	Face.ball(_child, Vector3(1.5, 0.42, 0.66), Vector3(0.1, 0.2, 0), Color(0.62, 0.64, 0.7), 0.04)
	_cover = GreyBox.mesh(_body, Vector3(1.75, 0.5, 1.85), Vector3(0.28, 0.4, 0.02), Color(0.4, 0.44, 0.55), 0.06)
	var area := Area3D.new()
	area.collision_layer = Layers.TRIGGER
	area.collision_mask = 0
	area.set_meta("usable", self)
	area.set_meta("takes", self)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.6, 2.4, 1.2)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0, 1.2, 0.2)
	area.add_child(collider)
	add_child(area)
	show_state()


func show_state() -> void:
	_child.visible = inside == Inside.CHILD
	_cover.visible = cover != "" and inside != Inside.NOBODY
	_cover.material_override = GreyBox.material(Color(0.4, 0.44, 0.55) if cover == "blanket" else Color(0.5, 0.2, 0.2), 0.08)


func is_over(place: Vector3) -> bool:
	return lift < 0.3 and absf(place.x - global_position.x) < WIDTH * 0.5 + 0.1 and place.z < -0.35 \
			and place.y < global_position.y + 0.6 and place.y > global_position.y - 0.5


func is_full() -> bool:
	return inside != Inside.NOBODY or user != null


func take(thing: Carryable, _where: Node3D) -> bool:
	return gets.is_valid() and gets.call(self, thing)


func use(player: Player) -> void:
	if grabbed.is_valid() and grabbed.call(self):
		return
	if inside == Inside.NOBODY and user == null:
		user = player
		_wait = 0.25
		player.hold_still()
		player.hidden = true
		player.model.act = &"lie"
		player.global_position = global_position + Vector3(0.4, TOP + 0.05, -1.4)
		changed.emit(self)


func _physics_process(delta: float) -> void:
	_body.position.y = TOP - 0.15 + lift
	if user == null:
		return
	if user.state != Player.State.HELD:
		_empty()
		return
	_wait -= delta
	if _wait <= 0.0 and user.control and (Input.is_action_just_pressed("grab") or Input.is_action_just_pressed("jump")):
		user.global_position = global_position + Vector3(0, 0.05, 0.6)
		user.let_go()
		_empty()


func _empty() -> void:
	user.model.act = &""
	user = null
	changed.emit(self)
