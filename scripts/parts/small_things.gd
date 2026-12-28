class_name SmallThings
## The look of the things Aran carries and uses. Their solid boxes stay the same.

const IRON := Color(0.16, 0.17, 0.19)


## Chooses a shape by the name of the thing. An unknown thing stays a soft block.
static func dress(thing: Node3D, title: String, size: Vector3, color: Color, glow := 0.2) -> void:
	var kinds := {"Battery": _battery, "Lantern": _lantern, "LabKey": _key, "Pillows": _pillows, "Sheet": _cloth, "Cloth": _cloth,
			"Speaker": _speaker, "Antenna": _antenna, "Wire": _wire, "Big": _book, "Spare": _book, "Small": _book, "BigBook": _book,
			"EmptyJar": _empty_jar, "Bag": _bag}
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


# --- Jars, tables and other things of the rooms ------------------------------------------------------

## A glass jar with a light inside. `place` is the middle. Returns the light.
static func jar(parent: Node3D, place: Vector3, size: Vector3, color: Color, glow: float) -> MeshInstance3D:
	var half := size.y * 0.5
	var wide := size.x * 0.5
	_bar(parent, place - Vector3(0, half, 0), place - Vector3(0, half * 0.86, 0), wide * 0.96, IRON)
	_bar(parent, place + Vector3(0, half * 0.72, 0), place + Vector3(0, half, 0), wide * 0.8, Color(0.42, 0.33, 0.2))
	var glass := _bar(parent, place - Vector3(0, half * 0.86, 0), place + Vector3(0, half * 0.72, 0), wide, Color(0.7, 0.85, 1.0), 0.12, wide * 0.92)
	glass.material_override = _glass()
	return Face.ball(parent, Vector3(size.x * 0.6, size.y * 0.5, size.x * 0.6), place - Vector3(0, half * 0.12, 0), color, glow)


static func _glass() -> StandardMaterial3D:
	var glass := GreyBox.material(Color(0.7, 0.85, 1.0, 0.24), 0.1)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.15
	return glass


static func _empty_jar(thing: Node3D, size: Vector3, _color: Color, _glow: float) -> void:
	jar(thing, Vector3.ZERO, size, Color(0.3, 0.36, 0.45), 0.1)


static func _bag(thing: Node3D, size: Vector3, color: Color, _glow: float) -> void:
	var dark := color.darkened(0.35)
	GreyBox.mesh(thing, Vector3(size.x, size.y * 0.82, size.z * 0.8), Vector3(0, -size.y * 0.09, 0), color)
	Face.ball(thing, Vector3(size.x, size.y * 0.45, size.z * 0.85), Vector3(0, size.y * 0.27, 0), color)
	GreyBox.mesh(thing, Vector3(size.x * 0.76, size.y * 0.4, size.z * 0.2), Vector3(0, -size.y * 0.22, size.z * 0.42), dark)
	for side: float in [-0.26, 0.26]:
		GreyBox.mesh(thing, Vector3(size.x * 0.09, size.y * 0.5, 0.03), Vector3(side * size.x, size.y * 0.1, size.z * 0.44), dark)
		GreyBox.mesh(thing, Vector3(size.x * 0.12, size.y * 0.09, 0.03), Vector3(side * size.x, -size.y * 0.08, size.z * 0.55), SchoolThings.BRASS)
	_ring(thing, Vector3(0, size.y * 0.5, 0), size.x * 0.14, 0.025, dark, 0.0, Vector3(PI * 0.5, 0, 0))


## An old school table with a drawer. `place` is the middle of its top.
static func table(parent: Node3D, place: Vector3, wide: float, deep: float) -> void:
	var wood := SchoolThings.OLD_WOOD
	GreyBox.mesh(parent, Vector3(wide, 0.08, deep), place - Vector3(0, 0.04, 0), wood)
	GreyBox.mesh(parent, Vector3(wide - 0.16, 0.24, deep - 0.16), place - Vector3(0, 0.2, 0), SchoolThings.DARK_WOOD)
	GreyBox.mesh(parent, Vector3(wide * 0.45, 0.17, 0.04), place + Vector3(0, -0.2, deep * 0.5 - 0.07), wood)
	Face.ball(parent, Vector3.ONE * 0.06, place + Vector3(0, -0.2, deep * 0.5 - 0.03), SchoolThings.BRASS)
	for side: float in [-0.5, 0.5]:
		for near: float in [-0.5, 0.5]:
			var foot := place + Vector3(side * (wide - 0.18), -place.y, near * (deep - 0.18))
			_bar(parent, foot, foot + Vector3(0, place.y - 0.1, 0), 0.045, wood, 0.0, 0.07)


## A pail with a handle. The middle is at the origin of the returned holder.
static func bucket(parent: Node3D, place: Vector3) -> Node3D:
	var pail := Node3D.new()
	pail.position = place
	parent.add_child(pail)
	var tin := Color(0.4, 0.44, 0.5)
	_bar(pail, Vector3(0, -0.3, 0), Vector3(0, 0.3, 0), 0.23, tin, 0.08, 0.31)
	_bar(pail, Vector3(0, 0.302, 0), Vector3(0, 0.306, 0), 0.27, Color(0.05, 0.06, 0.08))
	_ring(pail, Vector3(0, 0.3, 0), 0.3, 0.018, tin.lightened(0.2), 0.1)
	_ring(pail, Vector3(0, -0.05, 0), 0.268, 0.014, tin.darkened(0.3))
	_ring(pail, Vector3(0, 0.24, 0.1), 0.31, 0.012, IRON, 0.0, Vector3(1.1, 0, 0))
	return pail


## A pot of ink with a long feather pen.
static func ink(parent: Node3D, place: Vector3) -> void:
	_bar(parent, place, place + Vector3(0, 0.4, 0), 0.3, Color(0.06, 0.07, 0.13), 0.0, 0.26)
	_bar(parent, place + Vector3(0, 0.4, 0), place + Vector3(0, 0.6, 0), 0.13, Color(0.06, 0.07, 0.13), 0.0, 0.16)
	_ring(parent, place + Vector3(0, 0.6, 0), 0.15, 0.025, SchoolThings.BRASS)
	var from := place + Vector3(0, 0.5, 0)
	var way := Vector3(0.3, 0.95, 0).normalized()
	_bar(parent, from, from + way * 1.6, 0.02, Color(0.85, 0.8, 0.65), 0.1)
	for i in 9:
		for side: float in [-1.0, 1.0]:
			var start := from + way * (0.55 + i * 0.115)
			var part := GreyBox.mesh(parent, Vector3(0.24 - 0.018 * absi(i - 3), 0.1, 0.015), start + Vector3(side * 0.09, 0.05 - side * 0.03, 0), Color(0.8, 0.78, 0.68), 0.12)
			part.rotation.z = -0.3 + side * 0.75


## An iron cupboard for electricity, with bolts and a pipe into the floor. `place` is on the floor.
static func power_box(parent: Node3D, place: Vector3, size: Vector3) -> void:
	var metal := Color(0.3, 0.32, 0.38)
	GreyBox.mesh(parent, size, place + Vector3(0, size.y * 0.5, 0), metal)
	GreyBox.mesh(parent, Vector3(size.x * 0.8, size.y * 0.6, 0.05), place + Vector3(0, size.y * 0.45, size.z * 0.5), metal.darkened(0.25))
	GreyBox.mesh(parent, Vector3(size.x + 0.1, 0.09, size.z + 0.1), place + Vector3(0, 0.045, 0), IRON)
	for side: float in [-1.0, 1.0]:
		for high: float in [0.2, 0.7]:
			Face.ball(parent, Vector3.ONE * 0.05, place + Vector3(side * size.x * 0.34, size.y * high, size.z * 0.5 + 0.03), SchoolThings.BRASS)
		_bar(parent, place + Vector3(side * (size.x * 0.5 + 0.07), 0, 0), place + Vector3(side * (size.x * 0.5 + 0.07), size.y * 0.8, 0), 0.05, SchoolThings.BRASS.darkened(0.4))
	for i in 3:
		GreyBox.mesh(parent, Vector3(size.x * 0.5, 0.03, 0.02), place + Vector3(0, size.y * (0.3 + 0.07 * i), size.z * 0.5 + 0.03), Color(0.05, 0.05, 0.06))


# --- What is left of a monster -----------------------------------------------------------------------

static var _bone_mesh: Mesh


## One loose bone, made one time and used for all.
static func _loose_bone() -> MeshInstance3D:
	var color := Color(0.8, 0.78, 0.68)
	if _bone_mesh == null:
		var parts := Node3D.new()
		Face.ball(parts, Vector3(0.6, 0.06, 0.06), Vector3.ZERO, color, 0.1)
		for side: float in [-1.0, 1.0]:
			for near: float in [-0.028, 0.028]:
				Face.ball(parts, Vector3(0.09, 0.075, 0.075), Vector3(side * 0.26, 0, near), color, 0.1)
		Joiner.join(parts)
		_bone_mesh = parts.get_child(0).mesh
		parts.free()
	var bone := MeshInstance3D.new()
	bone.mesh = _bone_mesh
	bone.material_override = GreyBox.material(color, 0.1)
	bone.scale = Vector3(randf_range(0.5, 1.1), randf_range(0.7, 1.0), 1.0)
	return bone


## Bones, china or dust around `place`. They fall to `floor_y`, lie there and disappear.
static func break_apart(parent: Node3D, place: Vector3, floor_y: float, who: String, count := 16) -> void:
	for i in count:
		var piece: Node3D
		var size := 1.0
		var low := 0.05
		match who:
			"bone":
				if i == 0:  # The head.
					piece = Node3D.new()
					Face.ball(piece, Vector3(0.36, 0.34, 0.3), Vector3.ZERO, Color(0.8, 0.78, 0.68), 0.15)
					for side: float in [-1.0, 1.0]:
						Face.ball(piece, Vector3(0.09, 0.1, 0.095), Vector3(0.14, 0.0, side * 0.073), Color(0.02, 0.02, 0.02))
					low = 0.17
				else:
					piece = _loose_bone()
			"doll":  # Thin broken china, some of it with cloth on it.
				piece = GreyBox.mesh(parent, Vector3(randf_range(0.12, 0.34), 0.03, randf_range(0.1, 0.24)), Vector3.ZERO, [Color(0.88, 0.83, 0.76), Color(0.88, 0.83, 0.76), Color(0.55, 0.3, 0.33)][i % 3], 0.1)
			"zombie", "spider":  # Grey dust.
				var dust := GreyBox.material(Color(0.42, 0.42, 0.4, 0.34))
				dust.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				piece = Face.ball(parent, Vector3.ONE * randf_range(0.35, 0.7), Vector3.ZERO, Color.WHITE)
				piece.material_override = dust
				size = 2.0
			_:
				piece = GreyBox.mesh(parent, Vector3.ONE * randf_range(0.1, 0.3), Vector3.ZERO, Color(0.5, 0.5, 0.48))
		if piece.get_parent() == null:
			parent.add_child(piece)
		piece.top_level = true
		piece.global_position = place + Vector3(randf_range(-0.5, 0.5), randf_range(-0.9, 0.9), randf_range(-0.5, 0.5))
		piece.rotation = Vector3(randf(), randf(), randf()) * TAU
		piece.reset_physics_interpolation()
		var fall := piece.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		fall.tween_property(piece, "global_position", Vector3(piece.global_position.x + randf_range(-0.8, 0.8), floor_y + low, piece.global_position.z), randf_range(0.35, 0.6)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		if size > 1.0:
			fall.parallel().tween_property(piece, "scale", Vector3(2.0, 0.5, 1.6) * piece.scale.x, 0.6)
			fall.tween_property(piece.material_override, "albedo_color:a", 0.0, 1.3)
		else:
			fall.parallel().tween_property(piece, "rotation", Vector3(0, randf() * TAU, 0), 0.4)
			fall.tween_interval(1.6)
			fall.tween_property(piece, "scale", Vector3.ONE * 0.01, 0.5)
		fall.tween_callback(piece.queue_free)
