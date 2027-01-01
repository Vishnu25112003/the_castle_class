class_name GreyBox
## Makes the blocks that every room is built from: soft edges, and a surface of
## stone, wood or old paint that fits their colour.

const FLOOR := Color(0.36, 0.38, 0.43)
const WALL := Color(0.25, 0.27, 0.33)
const FURNITURE := Color(0.42, 0.38, 0.34)
const EDGE := Color(0.2, 0.27, 0.38)
## One picture covers this many metres.
const METERS := {&"stone": 5.0, &"wood": 2.4, &"paint": 2.6}
## A phone calculates every lamp that touches a shape for all of its pixels. So the look of a solid that is
## wider than WIDE is made of pieces, and each has only the lamps near it.
const WIDE := 14.0
const PIECE := 6.0
const LAP := 0.05  # Longer than a soft edge, so no line is seen where two pieces meet.

## Real life has clean walls, with no cracks. Every chapter sets this when it starts.
static var clean := false
static var _meshes := {}
static var _pictures := {}


static func material(color: Color, glow := 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.95
	if glow > 0.0:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = glow
	return result


## Stone for large grey things, wood for brown ones, and paint for the rest.
static func surface_of(size: Vector3, color: Color) -> StringName:
	if color.h > 0.02 and color.h < 0.14 and color.s > 0.22 and color.v < 0.75:
		return &"wood"
	return &"stone" if not clean and color.s < 0.45 and maxf(size.x, maxf(size.y, size.z)) > 2.6 \
			and minf(size.x, minf(size.y, size.z)) > 0.15 else &"paint"


## Gives a material its surface. The size decides which way the wood lines go.
static func dress(look: StandardMaterial3D, size: Vector3, surface: StringName) -> void:
	if not _pictures.has(surface):
		_pictures[surface] = [load("res://props/surfaces/%s.png" % surface), load("res://props/surfaces/%s_normal.png" % surface)]
	look.albedo_texture = _pictures[surface][0]
	look.normal_enabled = true
	look.normal_texture = _pictures[surface][1]
	look.normal_scale = 0.8
	look.uv1_triplanar = true
	look.uv1_triplanar_sharpness = 8.0
	look.uv1_scale = Vector3.ONE / METERS[surface]
	look.roughness = 0.72 if surface == &"wood" else 0.92


## A box with soft edges that catch the light. Same corners count as a plain box.
static func soft_box(size: Vector3) -> ArrayMesh:
	var key := size.snappedf(0.001)
	if _meshes.has(key):
		return _meshes[key]
	var half := size * 0.5
	var least := minf(size.x, minf(size.y, size.z))
	var edge := clampf(least * 0.14, 0.001, 0.045)
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	for corner in 8:
		var side := Vector3(1 if corner & 1 else -1, 1 if corner & 2 else -1, 1 if corner & 4 else -1)
		for axis in 3:
			var point := side * (half - Vector3.ONE * edge)
			point[axis] = side[axis] * half[axis]
			var normal := Vector3.ZERO
			normal[axis] = side[axis]
			points.append(point)
			normals.append(normal)
			var other := Vector2(side[(axis + 1) % 3], side[(axis + 2) % 3])
			uvs.append(other * 0.5 + Vector2(0.5, 0.5))
	var faces := PackedInt32Array()
	var add := func(a: int, b: int, c: int):
		var out := (points[b] - points[a]).cross(points[c] - points[a]).dot(normals[a] + normals[b] + normals[c])
		faces.append_array([a, c, b] if out > 0.0 else [a, b, c])
	for axis in 3:
		var u := 1 << ((axis + 1) % 3)
		var v := 1 << ((axis + 2) % 3)
		for side in 2:
			var base := side << axis
			add.call(base * 3 + axis, (base | u) * 3 + axis, (base | v) * 3 + axis)
			add.call((base | u | v) * 3 + axis, (base | u) * 3 + axis, (base | v) * 3 + axis)
		for k in 4:  # The four soft edges along this axis.
			var start := (u if k & 1 else 0) | (v if k & 2 else 0)
			var end := start | (1 << axis)
			var one := (axis + 1) % 3
			var two := (axis + 2) % 3
			add.call(start * 3 + one, end * 3 + one, start * 3 + two)
			add.call(end * 3 + two, end * 3 + one, start * 3 + two)
	for corner in 8:
		add.call(corner * 3, corner * 3 + 1, corner * 3 + 2)
	var parts := []
	parts.resize(Mesh.ARRAY_MAX)
	parts[Mesh.ARRAY_VERTEX] = points
	parts[Mesh.ARRAY_NORMAL] = normals
	parts[Mesh.ARRAY_TEX_UV] = uvs
	parts[Mesh.ARRAY_INDEX] = faces
	var made := ArrayMesh.new()
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts)
	_meshes[key] = made
	return made


static func mesh(parent: Node, size: Vector3, place: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.mesh = soft_box(size)
	var look := material(color, glow)
	if glow < 0.5 and color.a == 1.0 and minf(size.x, minf(size.y, size.z)) > 0.02:
		var shown := size
		dress(look, shown, surface_of(size, color))
		if look.albedo_texture == _pictures.get(&"wood", [null])[0] and size.y > maxf(size.x, size.z):
			look.uv1_scale = Vector3(0.12, 0.12, 0.12) * Vector3(4.0, 0.7, 4.0)  # Long lines go up.
	visual.material_override = look
	visual.position = place
	parent.add_child(visual)
	return visual


## A solid block. `place` is the centre of its top, which makes heights easy to read.
static func solid(parent: Node, size: Vector3, place: Vector3, color := FLOOR) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = Layers.WORLD
	body.collision_mask = 0
	body.position = place - Vector3(0.0, size.y * 0.5, 0.0)
	fill(body, size, color)
	parent.add_child(body)
	return body


static func fill(body: Node3D, size: Vector3, color: Color) -> void:
	body.set_meta(&"ground", surface_of(size, color))
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	var look := mesh(body, size, Vector3.ZERO, color)
	if size.x > WIDE:
		_cut(look, size)


static func _cut(whole: MeshInstance3D, size: Vector3) -> void:
	var count := ceili(size.x / PIECE)
	var look: StandardMaterial3D = whole.material_override
	for i in count:
		var from := size.x * (float(i) / count - 0.5) - (LAP if i > 0 else 0.0)
		var to := size.x * (float(i + 1) / count - 0.5) + (LAP if i < count - 1 else 0.0)
		var piece := whole if i == 0 else MeshInstance3D.new()
		piece.mesh = soft_box(Vector3(to - from, size.y, size.z))
		piece.position.x = (from + to) * 0.5
		piece.material_override = look.duplicate()
		piece.material_override.uv1_offset.x = piece.position.x * look.uv1_scale.x  # The picture goes on over the cut.
		piece.set_meta(&"piece", true)
		if i > 0:
			whole.get_parent().add_child(piece)


## A solid that nobody can see. Keeps Aran inside the room's depth.
static func barrier(parent: Node, size: Vector3, place: Vector3) -> void:
	var body := solid(parent, size, place)
	for child in body.get_children():
		if child is MeshInstance3D:
			child.queue_free()


## A dim line on the edge of a hole, seen even with no light at all.
static func hole_edge(parent: Node, x: float, y: float, depth: float) -> void:
	var line := mesh(parent, Vector3(0.07, 0.02, depth), Vector3(x, y + 0.01, 0.0), EDGE)
	(line.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
