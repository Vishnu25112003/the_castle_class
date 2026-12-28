class_name SmallThings
## The look of the things Aran carries and uses. Their solid boxes stay the same.

const IRON := Color(0.16, 0.17, 0.19)


## Chooses a shape by the name of the thing. An unknown thing stays a soft block.
static func dress(thing: Node3D, title: String, size: Vector3, color: Color, glow := 0.2) -> void:
	var kinds := {"Battery": _battery, "Lantern": _lantern, "LabKey": _key, "Pillows": _pillows, "Sheet": _cloth, "Cloth": _cloth,
			"Speaker": _speaker, "Antenna": _antenna, "Wire": _wire, "Big": _book, "Spare": _book, "Small": _book, "BigBook": _book}
	for kind: String in kinds:
		if title.begins_with(kind):
			SchoolThings.hide_look(thing)
			kinds[kind].call(thing, size, color, glow)
			return


static func _bar(parent: Node3D, from: Vector3, to: Vector3, thick: float, color: Color, glow := 0.0, end := -1.0) -> MeshInstance3D:
	return SchoolThings.round_bar(parent, from, to, thick, color, end, glow)


static func _ring(parent: Node3D, place: Vector3, radius: float, thick: float, color: Color, glow := 0.0, turn := Vector3.ZERO) -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = radius - thick
	ring.outer_radius = radius + thick
	ring.rings = 20
	ring.ring_segments = 8
	var visual := MeshInstance3D.new()
	visual.mesh = ring
	visual.material_override = GreyBox.material(color, glow)
	visual.position = place
	visual.rotation = turn
	parent.add_child(visual)


static func _battery(thing: Node3D, size: Vector3, color: Color, glow: float) -> void:
	var half := size.y * 0.5
	var wide := size.x * 0.5
	_bar(thing, Vector3(0, -half, 0), Vector3(0, half * 0.35, 0), wide, Color(0.1, 0.1, 0.12))
	_bar(thing, Vector3(0, half * 0.3, 0), Vector3(0, half * 0.8, 0), wide * 1.01, color, glow)
	_bar(thing, Vector3(0, half * 0.8, 0), Vector3(0, half * 0.86, 0), wide * 0.9, Color(0.5, 0.52, 0.55))
	_bar(thing, Vector3(0, half * 0.86, 0), Vector3(0, half * 1.05, 0), wide * 0.3, Color(0.75, 0.72, 0.6), 0.1)
	GreyBox.mesh(thing, Vector3(wide * 0.6, half * 0.12, 0.01), Vector3(0, -half * 0.3, wide), color, glow)
	GreyBox.mesh(thing, Vector3(half * 0.12, wide * 0.6, 0.01), Vector3(0, -half * 0.3, wide), color, glow)


static func lantern_frame(thing: Node3D, size: Vector3) -> void:
	var half := size * 0.5
	_bar(thing, Vector3(0, -half.y, 0), Vector3(0, -half.y * 0.72, 0), half.x * 1.05, IRON, 0.0, half.x * 0.95)
	_bar(thing, Vector3(0, half.y * 0.66, 0), Vector3(0, half.y * 1.1, 0), half.x * 1.05, IRON, 0.0, half.x * 0.3)
	for i in 4:
		var angle := TAU * i / 4.0 + PI * 0.25
		var side := Vector3(cos(angle), 0, sin(angle)) * half.x * 0.92
		_bar(thing, side - Vector3(0, half.y * 0.75, 0), side + Vector3(0, half.y * 0.7, 0), 0.012, IRON)
	_ring(thing, Vector3(0, half.y * 1.3, 0), half.x * 0.5, 0.01, IRON, 0.0, Vector3(PI * 0.5, 0, 0))


static func _lantern(thing: Node3D, size: Vector3, color: Color, _glow: float) -> void:
	_bar(thing, Vector3(0, -size.y * 0.36, 0), Vector3(0, size.y * 0.33, 0), size.x * 0.36, color, 1.7)
	lantern_frame(thing, size)


static func _key(thing: Node3D, size: Vector3, color: Color, glow: float) -> void:
	var half := size.y * 0.5
	_ring(thing, Vector3(0, half * 0.62, 0), 0.075, 0.018, color, glow, Vector3(PI * 0.5, 0, 0))
	_bar(thing, Vector3(0, -half, 0), Vector3(0, half * 0.35, 0), 0.02, color, glow)
	for i in 2:
		GreyBox.mesh(thing, Vector3(0.09, 0.035, 0.03), Vector3(0.05, -half * (0.92 - 0.3 * i), 0), color, glow)


static func _pillows(thing: Node3D, size: Vector3, color: Color, glow: float) -> void:
	for i in 2:
		Face.ball(thing, Vector3(size.x * 1.08, size.y * 0.62, size.z * 1.1), Vector3(0.02 * i, (i - 0.5) * size.y * 0.48, 0), color.darkened(0.08 * i), glow)


static func _cloth(thing: Node3D, size: Vector3, color: Color, glow: float) -> void:
	for i in 4:  # Folded four times.
		var layer := GreyBox.mesh(thing, Vector3(size.x - 0.02 * i, size.y * 0.23, size.z - 0.015 * i), Vector3(0.008 * (i % 2), (i - 1.5) * size.y * 0.25, 0), color.darkened(0.07 * (i % 2)), glow)
		layer.rotation.y = 0.03 * sin(i * 2.1)
		Face.ball(thing, Vector3(0.05, size.y * 0.23, size.z * 0.96), Vector3(size.x * 0.5 - 0.01 * i, (i - 1.5) * size.y * 0.25, 0), color, glow)


static func _speaker(thing: Node3D, size: Vector3, color: Color, _glow: float) -> void:
	var half := size.y * 0.5
	_bar(thing, Vector3(0, -half, 0), Vector3(0, half * 0.6, 0), size.x * 0.22, Color(0.1, 0.1, 0.11), 0.0, size.x * 0.5)
	_ring(thing, Vector3(0, half * 0.6, 0), size.x * 0.48, 0.03, color, 0.15)
	Face.ball(thing, Vector3(size.x * 0.36, 0.09, size.x * 0.36), Vector3(0, half * 0.6, 0), Color(0.5, 0.42, 0.3), 0.15)


static func _antenna(thing: Node3D, size: Vector3, color: Color, glow: float) -> void:
	for i in 3:
		_bar(thing, Vector3(0, (-0.5 + 0.33 * i) * size.y, 0), Vector3(0, (-0.17 + 0.33 * i) * size.y, 0), 0.03 - 0.008 * i, color, glow)
	Face.ball(thing, Vector3.ONE * 0.05, Vector3(0, size.y * 0.5, 0), color, glow)


static func _wire(thing: Node3D, size: Vector3, color: Color, glow: float) -> void:
	for i in 4:
		_ring(thing, Vector3(0.008 * (i % 2), (i - 1.5) * size.y * 0.24, 0), size.x * (0.4 - 0.015 * (i % 2)), 0.028, color, glow)


static func _book(thing: Node3D, size: Vector3, color: Color, _glow: float) -> void:
	SchoolThings.book(thing, size, color)


## A post with a round handle, for everything he turns, presses or pulls.
static func button(parent: Node3D, color: Color, kind: String) -> void:
	var metal := Color(0.34, 0.37, 0.42)
	_bar(parent, Vector3(0, 0, -0.5), Vector3(0, 0.1, -0.5), 0.24, metal, 0.0, 0.2)
	_bar(parent, Vector3(0, 0.1, -0.5), Vector3(0, 1.0, -0.5), 0.09, metal)
	if kind.contains("Lever"):
		_bar(parent, Vector3(0, 0.95, -0.45), Vector3(0.16, 1.4, -0.4), 0.03, metal)
		Face.ball(parent, Vector3.ONE * 0.16, Vector3(0.17, 1.42, -0.4), color, 1.2)
	elif kind in ["Pipe", "Tap", "Valve"]:  # A wheel.
		_ring(parent, Vector3(0, 1.12, -0.36), 0.2, 0.03, color, 1.0, Vector3(PI * 0.5, 0, 0))
		for i in 2:
			GreyBox.mesh(parent, Vector3(0.4, 0.035, 0.03), Vector3(0, 1.12, -0.36), color, 1.0).rotation.z = PI * 0.5 * i + 0.4
		_bar(parent, Vector3(0, 1.12, -0.5), Vector3(0, 1.12, -0.34), 0.05, metal)
	else:
		GreyBox.mesh(parent, Vector3(0.36, 0.36, 0.2), Vector3(0, 1.12, -0.5), metal)
		Face.ball(parent, Vector3(0.26, 0.26, 0.16), Vector3(0, 1.12, -0.38), color, 1.2)
