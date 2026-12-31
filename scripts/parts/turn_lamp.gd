class_name TurnLamp
extends Node3D
## A lamp post to climb. Grab at the top turns the lamp to its next direction.

signal turned(number: int)

const TOP := 3.2

@export var places: Array[float] = []  ## Where its light can fall.
@export var radius := 4.2

var number := 0
var light := SafeLight.new()

var _head := Node3D.new()


func _ready() -> void:
	var iron := Color(0.2, 0.22, 0.25)
	GreyBox.solid(self, Vector3(1.4, 0.2, 1.1), Vector3(0, TOP, -1.9), iron)
	SchoolThings.round_bar(self, Vector3(0, 0, -2.2), Vector3(0, 5.4, -2.2), 0.11, iron, 0.07)
	SchoolThings.round_bar(self, Vector3(0, 0, -2.2), Vector3(0, 0.5, -2.2), 0.26, iron, 0.13)
	for x: float in [-1.32, -0.88]:
		SchoolThings.round_bar(self, Vector3(x, 0, -1.92), Vector3(x, TOP + 0.6, -1.92), 0.03, Color(0.45, 0.42, 0.35))
	for i in 8:
		GreyBox.mesh(self, Vector3(0.4, 0.05, 0.05), Vector3(-1.1, 0.35 + i * 0.4, -1.9), Color(0.45, 0.42, 0.35), 0.1)
	var ladder := Climbable.new()
	ladder.name = "Ladder"
	ladder.height = TOP + 0.9
	ladder.depth = 0.2
	ladder.top_exit = Vector3(0.9, TOP, -0.2)
	ladder.position = Vector3(-1.1, 0, -1.7)
	add_child(ladder)
	_head.position = Vector3(0, 5.3, -1.9)
	SchoolThings.round_bar(_head, Vector3(-0.2, 0, 0), Vector3(0.5, 0, 0), 0.16, iron, 0.42)
	Face.ball(_head, Vector3(0.24, 0.72, 0.72), Vector3(0.49, 0, 0), Color(1.0, 0.85, 0.5), 1.6)
	add_child(_head)
	var handle := Usable.new()
	handle.name = "Handle"
	handle.size = Vector3(1.2, 1.6, 1.4)
	handle.position = Vector3(0.1, TOP + 0.1, -1.9)
	handle.used.connect(func(): turn_to((number + 1) % places.size()))
	add_child(handle)
	light.radius = radius
	add_child(light)
	turn_to(0, false)


func turn_to(value: int, sound := true) -> void:
	number = value
	light.global_position = Vector3(places[number], global_position.y, 0)
	_head.rotation.y = 0.0 if places[number] > global_position.x else PI
	_head.rotation.z = -0.5
	if sound:
		Sounds.play(&"creak", -6.0)
		turned.emit(number)
