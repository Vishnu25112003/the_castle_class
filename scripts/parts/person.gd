class_name Person
extends Node3D
## A normal person with a face.
## The feet are at the origin, and the person looks along +x.

const SKIN := Color(0.66, 0.48, 0.36)
const DARK := Color(0.07, 0.06, 0.06)

## &"sit", &"lie" (on the back), &"hold" (both hands to a face), &"hips", &"tap",
## &"hands" (sits and looks at both hands) or empty.
var act := &""
## Degrees: 0 looks right, 180 looks left, -90 looks at us.
var look := 0.0
## Where the ground is at each x. Without it, he stays at his height.
var ground := Callable()
var speed := 1.5
## Somebody to walk beside. The offset is behind him, and nearer to us or farther away.
var friend: Player
var beside := Vector2(0.9, 0.7)
var head: Face
var tall := 1.0

var _body := Node3D.new()
var _arms: Array[Node3D] = []
var _elbows: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _goal := INF
var _walk := 0.0
var _side := 1.0


## `hair` is &"short", &"long" or &"cap".
static func make(size: float, clothes: Color, legs: Color, hair := &"short", hair_color := DARK) -> Person:
	var person := Person.new()
	person.tall = size
	person._build(clothes, legs, hair, hair_color)
	return person


func _named(who: StringName) -> Person:
	head.called(who)
	return self


static func tara() -> Person:
	return make(1.08, Color(0.75, 0.5, 0.2), Color(0.2, 0.2, 0.3), &"long")._named(&"tara")


static func mother() -> Person:
	return make(1.14, Color(0.2, 0.5, 0.45), Color(0.2, 0.5, 0.45), &"long", Color(0.12, 0.09, 0.08))._named(&"mother")


static func police() -> Person:
	return make(1.2, Color(0.55, 0.46, 0.3), Color(0.5, 0.42, 0.28), &"cap", Color(0.3, 0.12, 0.1))


## The four students: Nila, Ravi, Leela and Sam.
static func student(number: int) -> Person:
	return make([0.98, 1.02, 0.95, 1.0][number], Color(0.88, 0.88, 0.9), Color(0.16, 0.2, 0.36),
			&"long" if number % 2 == 0 else &"short", [DARK, DARK, Color(0.2, 0.11, 0.06), Color(0.12, 0.08, 0.05)][number])._named([&"nila", &"ravi", &"leela", &"sam"][number])


## Mr. Kael in real life. His glasses do not shine.
static func teacher() -> Person:
	var man := make(1.25, Color(0.3, 0.31, 0.35), Color(0.2, 0.2, 0.23), &"short", Color(0.34, 0.34, 0.34))
	GreyBox.mesh(man._body, Vector3(0.24, 0.55, 0.36), Vector3(0, -0.2, 0), Color(0.3, 0.31, 0.35))
	for side: float in [-1.0, 1.0]:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.03
		ring.outer_radius = 0.037
		ring.rings = 16
		ring.ring_segments = 6
		var frame := MeshInstance3D.new()
		frame.mesh = ring
		frame.material_override = GreyBox.material(Color(0.55, 0.57, 0.6))
		frame.rotation.z = PI * 0.5
		frame.position = Vector3(0.132, 0.016, side * 0.048)
		man.head.add_child(frame)
	return man


func _build(clothes: Color, legs: Color, hair: StringName, hair_color: Color) -> void:
	scale = Vector3.ONE * tall
	_body.position.y = 0.75
	add_child(_body)
	Face.shirt(_body, -0.05, 0.44, 0.35, clothes)
	SchoolThings.round_bar(_body, Vector3(0, 0.45, 0), Vector3(0, 0.6, 0), 0.045, SKIN)
	head = Face.make(SKIN, hair, hair_color)
	head.position.y = 0.69
	_body.add_child(head)
	for side: float in [-1.0, 1.0]:
		_legs.append(_limb(self, Vector3(0, 0.75, side * 0.08), Vector3(0.13, 0.75, 0.12), legs))
		_arms.append(_limb(_body, Vector3(0, 0.48, side * 0.2), Vector3(0.09, 0.5, 0.09), clothes))


func _limb(parent: Node3D, joint: Vector3, size: Vector3, color: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = joint
	parent.add_child(pivot)
	var thick := size.x * 0.5
	if parent != self:
		_elbows.append(PlayerModel.arm(pivot, size.y, thick, color, SKIN))
		return pivot
	SchoolThings.round_bar(pivot, Vector3(0, -size.y + 0.05, 0), Vector3.ZERO, thick * 0.78, color, thick * 1.05)
	Face.ball(pivot, Vector3.ONE * thick * 2.1, Vector3.ZERO, color)
	Face.ball(pivot, Vector3(0.2, 0.09, 0.11), Vector3(0.035, -size.y + 0.045, 0), Color(0.08, 0.06, 0.05))
	return pivot


func _ready() -> void:
	Joiner.join(self)


func walk_to(x: float) -> void:
	act = &""
	_goal = x


func is_walking() -> bool:
	return _goal != INF


func stop() -> void:
	_goal = INF


func _physics_process(delta: float) -> void:
	var moved := 0.0
	if friend and act == &"":
		if absf(friend.velocity.x) > 0.3:
			_side = signf(friend.velocity.x)
		var goal := friend.global_position.x - _side * beside.x
		var gap := goal - position.x
		if absf(gap) > 0.25 or absf(moved) > 0.0:
			# A little quicker when she is far behind, so she never gets lost.
			var pace := minf(absf(gap) * 2.2, maxf(2.7, absf(gap) * 1.6))
			moved = signf(gap) * pace * delta
			position.x += moved
		position.z = lerpf(position.z, clampf(friend.global_position.z - beside.y, -1.7, 1.7), 1.0 - exp(-2.0 * delta))
		if absf(moved) < 0.4 * delta:
			moved = 0.0
			look = 0.0 if friend.global_position.x > position.x else 180.0
	elif is_walking():
		moved = signf(_goal - position.x) * minf(speed * delta, absf(_goal - position.x))
		position.x += moved
		if absf(_goal - position.x) < 0.01:
			stop()
	if moved != 0.0:
		look = 0.0 if moved > 0.0 else 180.0
	if ground.is_valid():
		position.y = lerpf(position.y, ground.call(position.x), 1.0 - exp(-14.0 * delta))
	_pose(absf(moved) / delta, delta)


func _pose(pace: float, delta: float) -> void:
	_walk += pace * delta * 3.4
	var swing := sin(_walk) * clampf(pace / 4.0, 0.0, 0.8)
	var arms := Vector2(-swing, swing)
	var legs := Vector2(swing, -swing)
	var tilt := 0.0
	var drop := 0.0
	var out := 0.0
	var nod := 0.0
	var bend := 0.12
	var fold := 0.0
	match act:
		&"sit":
			legs = Vector2(1.5, 1.5)
			arms = Vector2(0.8, 0.8)
			bend = 0.5
			drop = -0.32
		&"hands":
			legs = Vector2(1.5, 1.5)
			arms = Vector2(0.8, 0.7)
			bend = 1.7
			drop = -0.32
			nod = -0.4
		&"lie":
			tilt = PI * 0.5
			drop = 0.14
		&"hold":
			bend = 0.0
			arms = Vector2(1.9, 1.9)  # On her knees beside him.
			legs = Vector2(-1.45, -1.45)
			drop = -0.4
		&"hips":
			arms = Vector2(-0.1, -0.1)
			out = 0.8
			fold = -1.75
		&"tap":
			arms = Vector2(0.0, 1.5)
	if act == &"lie":
		head.feeling = &"asleep"
	elif head.feeling == &"asleep":
		head.feeling = &"calm"
	var soft := 1.0 - exp(-7.0 * delta)
	rotation.y = lerp_angle(rotation.y, deg_to_rad(look), soft)
	rotation.z = lerpf(rotation.z, tilt, soft)
	head.rotation.z = lerpf(head.rotation.z, nod, soft)
	for i in 2:
		_arms[i].rotation.z = lerpf(_arms[i].rotation.z, arms[i], soft)
		_arms[i].rotation.x = lerpf(_arms[i].rotation.x, (out if i == 0 else -out), soft)
		_elbows[i].rotation.z = lerpf(_elbows[i].rotation.z, bend, soft)
		_elbows[i].rotation.x = lerpf(_elbows[i].rotation.x, (fold if i == 0 else -fold), soft)
		_legs[i].rotation.z = lerpf(_legs[i].rotation.z, legs[i], soft)
		_legs[i].position.y = lerpf(_legs[i].position.y, 0.75 + drop, soft)
	_body.position.y = lerpf(_body.position.y, 0.75 + drop, soft)


## Takes the pose at once, for a scene that begins in the dark.
func settle() -> void:
	for i in 60:
		_pose(0.0, 0.1)
