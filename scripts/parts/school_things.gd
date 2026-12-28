class_name SchoolThings
## The shared school objects. They are only the look: every solid part stays the
## plain block that Aran stands on, so the rooms play exactly as before.

const BRASS := Color(0.75, 0.6, 0.3)
const OLD_WOOD := Color(0.4, 0.29, 0.2)
const DARK_WOOD := Color(0.27, 0.19, 0.14)
const PAPER := Color(0.78, 0.74, 0.62)


## Hides the plain look of a block, but keeps the block.
static func hide_look(body: Node3D) -> void:
	for child in body.get_children():
		if child is MeshInstance3D:
			child.visible = false


static func round_bar(parent: Node, from: Vector3, to: Vector3, radius: float, color: Color, end := -1.0, glow := 0.0) -> MeshInstance3D:
	var bar := CylinderMesh.new()
	bar.bottom_radius = radius
	bar.top_radius = radius if end < 0.0 else end
	bar.height = from.distance_to(to)
	bar.radial_segments = 12
	bar.rings = 1
	var visual := MeshInstance3D.new()
	visual.mesh = bar
	visual.material_override = GreyBox.material(color, glow)
	if glow < 0.5:
		GreyBox.dress(visual.material_override, Vector3.ONE, GreyBox.surface_of(Vector3.ONE, color))
	visual.position = (from + to) * 0.5
	visual.basis = Basis(Quaternion(Vector3.UP, (to - from).normalized()))
	parent.add_child(visual)
	return visual


## A desk with solid parts: a worn top, legs that become thin, bars and a shelf.
static func desk(parent: Node3D, from: float, to: float, top: float, z: float, depth: float) -> void:
	var middle := (from + to) * 0.5
	var wide := to - from
	hide_look(GreyBox.solid(parent, Vector3(wide, 0.3, depth), Vector3(middle, top, z), OLD_WOOD))
	GreyBox.mesh(parent, Vector3(wide, 0.2, depth), Vector3(middle, top - 0.1, z), OLD_WOOD)
	GreyBox.mesh(parent, Vector3(wide - 0.3, 0.34, depth - 0.3), Vector3(middle, top - 0.37, z), DARK_WOOD)
	for x: float in [from + 0.3, to - 0.3]:
		var body := GreyBox.solid(parent, Vector3(0.3, top - 0.3, 0.3), Vector3(x, top - 0.3, z - depth * 0.5 + 0.3), OLD_WOOD)
		hide_look(body)
		for side: float in [-1.0, 1.0]:
			var foot := Vector3(x, 0, z + side * (depth * 0.5 - 0.3))
			if side < 0.0:  # Near legs would hide Aran.
				round_bar(parent, foot, foot + Vector3.UP * (top - 0.3), 0.13, OLD_WOOD, 0.2)
				round_bar(parent, foot, foot + Vector3.UP * 0.22, 0.19, Color(0.1, 0.1, 0.11))
	var low := top * 0.32
	round_bar(parent, Vector3(from + 0.3, low, z - depth * 0.5 + 0.3), Vector3(to - 0.3, low, z - depth * 0.5 + 0.3), 0.09, DARK_WOOD)
	# Somebody cut small lines into the edge, as if to count days.
	for i in 7:
		GreyBox.mesh(parent, Vector3(0.025, 0.1, 0.02), Vector3(middle - 0.6 + i * 0.09, top - 0.09, z + depth * 0.5 + 0.004), Color(0.08, 0.05, 0.03))


## A book lying flat. `size` is the same as its solid block. The middle is at the origin.
static func book(parent: Node3D, size: Vector3, color: Color) -> void:
	var cover := minf(size.y * 0.13, 0.12)
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(parent, Vector3(size.x, cover, size.z), Vector3(0, side * (size.y - cover) * 0.5, 0), color)
	GreyBox.mesh(parent, Vector3(cover, size.y, size.z), Vector3(-size.x * 0.5 + cover * 0.5, 0, 0), color)
	GreyBox.mesh(parent, Vector3(size.x - cover * 1.8, size.y - cover * 2.0, size.z - cover), Vector3(cover * 0.1, 0, 0), PAPER)
	var lines := int(clampf(size.y / 0.1, 3, 12))
	for i in lines:  # The edges of the pages.
		var y := lerpf(-0.5, 0.5, (i + 0.5) / lines) * (size.y - cover * 2.4)
		GreyBox.mesh(parent, Vector3(size.x - cover * 1.8, 0.012, 0.012), Vector3(cover * 0.1, y, (size.z - cover) * 0.5), PAPER.darkened(0.45))
	for part: float in [-0.32, 0.32]:
		GreyBox.mesh(parent, Vector3(0.02, size.y * 0.92, size.z * 0.05), Vector3(-size.x * 0.5 - 0.004, 0, part * size.z), BRASS)


## A wooden chair, seen from the side. Its back is on the right.
static func chair_back(parent: Node3D, x: float, seat: float, z: float, depth: float, high: float) -> void:
	for side: float in [-0.5, 0.5]:
		round_bar(parent, Vector3(x, seat, z + side * (depth - 0.3)), Vector3(x + 0.25, seat + high, z + side * (depth - 0.3)), 0.11, OLD_WOOD, 0.08)
	for i in 3:
		GreyBox.mesh(parent, Vector3(0.1, 0.4, depth - 0.3), Vector3(x + 0.08 + i * 0.075, seat + high * (0.35 + i * 0.27), z), DARK_WOOD).rotation.z = -0.1


## A blackboard with a wooden frame, old chalk dust and a shelf for chalk.
static func blackboard(parent: Node3D, place: Vector3, size: Vector2) -> void:
	GreyBox.mesh(parent, Vector3(size.x, size.y, 0.08), place, Color(0.035, 0.05, 0.045))
	for side: float in [-0.5, 0.5]:
		GreyBox.mesh(parent, Vector3(size.x + 0.5, 0.24, 0.16), place + Vector3(0, side * (size.y + 0.2), 0.03), OLD_WOOD)
		GreyBox.mesh(parent, Vector3(0.24, size.y + 0.2, 0.16), place + Vector3(side * (size.x + 0.24), 0, 0.03), OLD_WOOD)
	GreyBox.mesh(parent, Vector3(size.x * 0.8, 0.08, 0.34), place + Vector3(0, -size.y * 0.5 - 0.26, 0.2), DARK_WOOD)
	for i in 4:
		round_bar(parent, place + Vector3(-1.9 + i * 1.1, -size.y * 0.5 - 0.17, 0.24), place + Vector3(-1.6 + i * 1.1, -size.y * 0.5 - 0.17, 0.27), 0.045, Color(0.85, 0.86, 0.84))


## A tall window frame with bars, around a pane that already exists.
static func window(parent: Node3D, place: Vector3, size: Vector2) -> void:
	var stone := Color(0.33, 0.35, 0.42)
	GreyBox.mesh(parent, Vector3(size.x + 1.0, 0.35, 0.7), place + Vector3(0, -size.y * 0.5 - 0.15, 0.2), stone)
	GreyBox.mesh(parent, Vector3(size.x + 0.9, 0.4, 0.4), place + Vector3(0, size.y * 0.5 + 0.2, 0.1), stone)
	for side: float in [-0.5, 0.5]:
		GreyBox.mesh(parent, Vector3(0.35, size.y + 0.2, 0.4), place + Vector3(side * (size.x + 0.35), 0, 0.1), stone)


## A tall castle door with panels, iron bands and a frame. The middle is at the origin.
## It is thin in x, because Aran walks along x.
static func door(parent: Node3D, high: float, wide: float, thick: float, side := -1.0) -> void:
	var wood := Color(0.24, 0.17, 0.13)
	var iron := Color(0.13, 0.13, 0.15)
	var face := side * thick * 0.5
	for i in 5:
		GreyBox.mesh(parent, Vector3(0.1, high, wide / 5.0 - 0.05), Vector3(face, 0, (i - 2) * wide / 5.0), wood)
	for y: float in [-0.36, -0.05, 0.3]:
		GreyBox.mesh(parent, Vector3(0.08, 0.36, wide), Vector3(face + side * 0.07, y * high, 0), iron)
		for i in 6:
			GreyBox.mesh(parent, Vector3(0.09, 0.11, 0.11), Vector3(face + side * 0.13, y * high, (i - 2.5) * wide / 6.0), iron.lightened(0.12))


## An open school bag as tall as Aran: a lid, straps and a pocket.
static func bag(parent: Node3D, place: Vector3, color: Color) -> void:
	var dark := color.darkened(0.35)
	for side: float in [-0.55, 0.55]:
		GreyBox.mesh(parent, Vector3(0.17, 1.75, 0.05), place + Vector3(side, 0.87, -0.42), dark)
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(parent, Vector3(0.05, 0.8, 0.9), place + Vector3(side * 0.94, 0.5, 0.15), dark)
	GreyBox.mesh(parent, Vector3(1.9, 0.12, 0.9), place + Vector3(0, 2.15, -0.35), color).rotation.x = -0.75
	for side: float in [-0.55, 0.55]:
		GreyBox.mesh(parent, Vector3(0.22, 0.16, 0.05), place + Vector3(side, 1.95, 0.12), BRASS)


## A cupboard around a solid block: boards, a top edge, a base and hinges.
static func cupboard(parent: Node3D, size: Vector3, place: Vector3) -> void:
	GreyBox.mesh(parent, Vector3(size.x + 0.24, 0.24, size.z + 0.2), place + Vector3(0, size.y - 0.08, 0), DARK_WOOD)
	GreyBox.mesh(parent, Vector3(size.x + 0.16, 0.3, size.z + 0.14), place + Vector3(0, 0.15, 0), DARK_WOOD)
	for side: float in [-0.5, 0.5]:
		GreyBox.mesh(parent, Vector3(0.18, size.y, 0.12), place + Vector3(side * size.x, size.y * 0.5, size.z * 0.5), DARK_WOOD)


## Black shapes very near to us. They stay low or high, so Aran is never hidden.
static func near_shapes(parent: Node3D, from: float, to: float, floor_y := 0.0) -> void:
	var black := GreyBox.material(Color(0.004, 0.005, 0.009))
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.disable_fog = true
	var x := from
	var number := 0
	while x < to:
		var shape := GreyBox.mesh(parent, Vector3([2.6, 0.5, 1.7][number % 3], [0.7, 1.5, 1.0][number % 3], 0.4),
				Vector3(x, floor_y - 1.15, 4.4), Color.BLACK)
		shape.rotation.z = [0.05, 0.16, -0.22][number % 3]
		shape.material_override = black
		shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		x += [7.0, 4.6, 9.4][number % 3]
		number += 1


## A hanging lamp with a metal shade. Put it where a warm light is.
static func hanging_lamp(parent: Node3D, place: Vector3, rope := 5.0) -> void:
	round_bar(parent, place + Vector3(0, 0.3, 0), place + Vector3(0, rope, 0), 0.02, Color(0.05, 0.05, 0.05))
	round_bar(parent, place + Vector3(0, 0.02, 0), place + Vector3(0, 0.34, 0), 0.42, Color(0.17, 0.2, 0.2), 0.08)
	round_bar(parent, place + Vector3(0, -0.12, 0), place + Vector3(0, 0.05, 0), 0.09, Style.WARM, 0.12, 1.8)


## A row of tall lockers with slits and handles, against the wall behind him.
static func lockers(parent: Node3D, from: float, count: int, high: float, back: float, color := Color(0.17, 0.25, 0.26)) -> void:
	var wide := high * 0.36
	for i in count:
		var x := from + (i + 0.5) * wide
		GreyBox.mesh(parent, Vector3(wide - 0.05, high, 0.5), Vector3(x, high * 0.5, back + 0.25), color)
		GreyBox.mesh(parent, Vector3(wide * 0.8, high * 0.94, 0.05), Vector3(x, high * 0.5, back + 0.51), color.lightened(0.05))
		for k in 3:
			GreyBox.mesh(parent, Vector3(wide * 0.45, 0.05, 0.03), Vector3(x, high * (0.84 - k * 0.035), back + 0.54), Color(0.02, 0.02, 0.025))
		GreyBox.mesh(parent, Vector3(0.09, high * 0.07, 0.09), Vector3(x + wide * 0.3, high * 0.5, back + 0.57), Color(0.4, 0.41, 0.43))


## A metal dustbin around a solid block. Its foot is at `place`.
static func dustbin(parent: Node3D, place: Vector3, high: float, radius: float) -> void:
	var metal := Color(0.24, 0.27, 0.27)
	round_bar(parent, place, place + Vector3.UP * high, radius * 0.8, metal, radius)
	for part: float in [0.3, 0.65, 0.98]:
		var wide := radius * lerpf(0.82, 1.03, part)
		round_bar(parent, place + Vector3.UP * (high * part - 0.05), place + Vector3.UP * (high * part + 0.03), wide, metal.lightened(0.08), wide)
	for i in 3:  # Paper balls.
		var ball := GreyBox.mesh(parent, Vector3.ONE * 0.36, place + Vector3(-0.3 + i * 0.3, high + 0.05, 0.1 * (i % 2)), PAPER)
		ball.rotation = Vector3(i, i * 1.7, 0.6)
