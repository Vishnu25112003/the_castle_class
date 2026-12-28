class_name GreyBox
## Makes plain blocks for building rooms before the final art.

const FLOOR := Color(0.36, 0.38, 0.43)
const WALL := Color(0.25, 0.27, 0.33)
const FURNITURE := Color(0.42, 0.38, 0.34)
const EDGE := Color(0.2, 0.27, 0.38)


static func material(color: Color, glow := 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.95
	if glow > 0.0:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = glow
	return result


static func mesh(parent: Node, size: Vector3, place: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	var visual := MeshInstance3D.new()
	visual.mesh = box
	visual.material_override = material(color, glow)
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
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	mesh(body, size, Vector3.ZERO, color)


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
