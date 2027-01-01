class_name Scenery
extends Node3D
## The background of every chapter: only a look, never solid. It finds out where
## the wall already has something, such as a clue, and leaves that place free.

var chapter: Chapter
## What stands near the back wall: [from x, to x, from y, to y].
var _taken: Array[Vector4] = []


static func dress(for_chapter: Chapter) -> void:
	var scenery := Scenery.new()
	scenery.name = "Scenery"
	scenery.chapter = for_chapter
	for_chapter.add_child(scenery)
	var work := "_chapter_%d" % for_chapter.number
	if scenery.has_method(work):
		scenery.call(work)


# --- Tools --------------------------------------------------------------------------------------

## Looks at everything that is nearer to the wall than `front`.
func _look(back: float, front: float) -> void:
	_taken.clear()
	for thing: VisualInstance3D in chapter.find_children("*", "VisualInstance3D", true, false):
		if thing is Light3D or thing.has_meta(&"piece") or is_ancestor_of(thing) or not (thing is MeshInstance3D or thing is Label3D or thing is SpriteBase3D):
			continue
		var box: AABB = thing.global_transform * thing.get_aabb()
		if box.position.z > front or box.end.z < back - 0.1 or box.size.x > 7.0 and box.size.y > 5.0:
			continue
		_taken.append(Vector4(box.position.x, box.end.x, box.position.y, box.end.y))


func _free(from: float, to: float, low: float, high: float) -> bool:
	for box in _taken:
		if box.x < to and box.y > from and box.z < high and box.w > low:
			return false
	return true


## One shape in many places, for the price of one.
func _many(shape: Mesh, places: Array[Transform3D], look: Material, colors: Array[Color] = []) -> void:
	if places.is_empty():
		return
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = not colors.is_empty()
	many.mesh = shape
	many.instance_count = places.size()
	for i in places.size():
		many.set_instance_transform(i, places[i])
		if not colors.is_empty():
			many.set_instance_color(i, colors[i])
	var visual := MultiMeshInstance3D.new()
	visual.multimesh = many
	visual.material_override = look
	add_child(visual)


static func _surface(color: Color, surface: StringName, own_colors := false) -> StandardMaterial3D:
	var look := GreyBox.material(color)
	GreyBox.dress(look, Vector3.ONE, surface)
	look.vertex_color_use_as_albedo = own_colors
	return look


## Black shapes far away. The fog does not change them.
static func _flat(color: Color) -> StandardMaterial3D:
	var look := GreyBox.material(color)
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.disable_fog = true
	return look


static func _at(place: Vector3, size := Vector3.ONE, turn := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK, turn).scaled_local(size), place)


## Some boxes as one shape: [size, middle, turn].
static func _joined(boxes: Array) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for box: Array in boxes:
		tool.append_from(GreyBox.soft_box(box[0]), 0, Transform3D(Basis(Vector3.BACK, box[2] if box.size() > 2 else 0.0), box[1]))
	return tool.commit()


## Castle pillars and pointed arches on the wall.
func _arches(from: float, to: float, y: float, back: float, color: Color, step := 7.0, high := 7.0) -> void:
	var places: Array[Transform3D] = []
	var tops: Array[Transform3D] = []
	var x := from + step * 0.5
	while x < to:
		var here := INF
		for try: float in [0.0, 0.9, -0.9, 1.8, -1.8, 2.7, -2.7]:
			if x + try > from + 0.6 and x + try < to - 0.6 and _free(x + try - 0.75, x + try + 0.75, y + 0.1, y + high):
				here = x + try
				break
		if here != INF:
			places.append(_at(Vector3(here, y, back)))
		tops.append(_at(Vector3(x, y, back)))
		x += step
	var stone := _surface(color, &"stone")
	_many(_joined([[Vector3(0.75, high, 0.36), Vector3(0, high * 0.5, 0.12)], [Vector3(1.1, 0.5, 0.52), Vector3(0, 0.25, 0.14)],
			[Vector3(1.15, 0.3, 0.56), Vector3(0, high, 0.16)], [Vector3(0.95, 0.24, 0.46), Vector3(0, high - 0.4, 0.14)]]), places, stone)
	var half := step * 0.5
	var rise := 2.6
	var length := Vector2(half, rise).length()
	_many(_joined([[Vector3(length + 0.2, 0.5, 0.34), Vector3(-half * 0.5, high + rise * 0.5 + 0.2, 0.1), atan2(rise, half)],
			[Vector3(length + 0.2, 0.5, 0.34), Vector3(half * 0.5, high + rise * 0.5 + 0.2, 0.1), -atan2(rise, half)],
			[Vector3(0.7, 0.8, 0.42), Vector3(0, high + rise + 0.2, 0.14)]]), tops, stone)


## A low stone line where the wall meets the floor.
func _foot(from: float, to: float, y: float, back: float, color: Color) -> void:
	var x := from
	while x < to - 0.5:
		var long := minf(8.0, to - x)
		GreyBox.mesh(self, Vector3(long, 0.36, 0.07), Vector3(x + long * 0.5, y + 0.18, back + 0.03), color)
		x += long


## Hides the look of the back wall, so we see far. The wall itself stays solid.
func _open(from: float, to: float) -> void:
	for body in chapter.get_children():
		if not body is StaticBody3D or body.position.z > -2.4 or body.position.x < from or body.position.x > to:
			continue
		for part in body.get_children():
			if part is CollisionShape3D and part.shape is BoxShape3D and part.shape.size.z < 0.6 and part.shape.size.y > 6.0:
				SchoolThings.hide_look(body)


## A real lamp around every warm light that hangs high enough.
func _hang_lamps(low: float, cold := false) -> void:
	for lamp in chapter.get_children():
		if lamp is OmniLight3D and lamp.position.z < 0.9 and lamp.position.z > -2.1 and lamp.omni_range > 4.4 \
				and lamp.position.y > low and (cold or lamp.light_color.r >= lamp.light_color.b):
			add_child(HangingLamp.around(lamp))


func _pipes(from: float, to: float, y: float, back: float, color: Color, count := 3) -> void:
	for i in count:
		var high := y + i * 0.42
		SchoolThings.round_bar(self, Vector3(from, high, back + 0.2 + 0.1 * (i % 2)), Vector3(to, high, back + 0.2 + 0.1 * (i % 2)), 0.1 + 0.05 * (i % 2), color)
	var rings: Array[Transform3D] = []
	var x := from + 1.5
	while x < to:
		rings.append(_at(Vector3(x, y + 0.42 * (count - 1) * 0.5, back + 0.2)))
		x += 5.5
	_many(GreyBox.soft_box(Vector3(0.14, 0.42 * count + 0.2, 0.42)), rings, _surface(color.darkened(0.3), &"paint"))


## Far castle towers with pointed roofs, and a few small windows.
func _towers(from: float, to: float, ground: float, depth: float, color: Color, windows := true) -> void:
	var walls: Array[Transform3D] = []
	var roofs: Array[Transform3D] = []
	var lights: Array[Transform3D] = []
	var x := from
	var i := 0
	while x < to:
		var wide: float = [4.0, 6.5, 3.2, 8.0, 5.0][i % 5]
		var high: float = [11.0, 7.0, 15.0, 8.5, 12.5][i % 5]
		var place := Vector3(x, ground, depth - 2.0 * (i % 3))
		walls.append(_at(place + Vector3(0, high * 0.5 - 4.0, 0), Vector3(wide, high + 8.0, 1.0)))
		if i % 5 in [0, 2, 4]:
			roofs.append(_at(place + Vector3(0, high + wide * 0.75, 0), Vector3(wide * 0.62, wide * 1.5, 1.0)))
		else:
			for k in 4:
				walls.append(_at(place + Vector3((k - 1.5) * wide * 0.29, high + 0.4, 0), Vector3(wide * 0.14, 1.0, 1.0)))
		if windows and i % 3 == 0:
			lights.append(_at(place + Vector3(wide * 0.12, high * 0.72, 0.8), Vector3(0.35, 0.7, 0.1)))
		x += wide * 0.8 + [2.0, 0.5, 3.0, 1.0][i % 4]
		i += 1
	var box := BoxMesh.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 1.0
	cone.height = 1.0
	cone.radial_segments = 8
	_many(box, walls, _flat(color))
	_many(cone, roofs, _flat(color))
	_many(box, lights, _flat(Color(0.75, 0.5, 0.22)))


# --- The chapters --------------------------------------------------------------------------------

func _chapter_1() -> void:
	_look(-2.5, -2.0)
	_arches(-2.0, 70.0, 0.0, -2.5, Color(0.22, 0.24, 0.3), 9.0, 8.4)
	_foot(-2.0, 70.0, 0.0, -2.5, Color(0.2, 0.22, 0.28))


func _chapter_2() -> void:
	_look(-2.5, -1.9)
	var green := Color(0.15, 0.23, 0.2)
	for part: Array in [[-3.0, 83.0], [85.0, 139.0]]:
		_arches(part[0], part[1], 0.0, -2.5, green, 7.0, 6.6)
		_foot(part[0], part[1], 0.0, -2.5, Color(0.2, 0.15, 0.11))
	_pipes(86.0, 139.0, 7.6, -2.5, Color(0.3, 0.24, 0.2), 2)
	_hang_lamps(4.8)


func _chapter_3() -> void:
	_look(-2.5, -1.9)
	_books(13.4, 104.0, 7.6, 15.0, -2.5)
	_books(-2.4, 8.8, 4.4, 14.0, -2.5)
	_open(104.0, 146.0)
	# The tops of other shelves, like a city at night.
	var towers: Array[Transform3D] = []
	var books: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in 19:
		var place := Vector3(84.0 + i * 5.4, 7.0 + 3.4 * ((i * 5) % 4), -10.0 - 5.0 * (i % 3))
		towers.append(_at(place, Vector3(4.2, 26.0, 2.0)))
		for row in 7:
			for k in 9:
				var high := 1.0 + 0.45 * fmod(k * 0.37 + row * 0.61, 1.0)
				books.append(_at(place + Vector3(-1.75 + k * 0.43, 12.0 - row * 1.8 - (1.45 - high) * 0.5, 1.05), Vector3(0.36, high, 0.2)))
				colors.append(_book_color(i * 63 + row * 9 + k))
		if i % 4 == 1:
			GreyBox.mesh(self, Vector3(0.6, 0.2, 0.4), place + Vector3(0.6, 13.3, 0.8), Color(0.45, 0.95, 0.5), 1.0)
	var box := BoxMesh.new()
	_many(box, towers, _surface(Color(0.15, 0.11, 0.08), &"wood"))
	_many(box, books, _surface(Color.WHITE, &"paint", true), colors)


static func _book_color(i: int) -> Color:
	return Color.from_hsv([0.02, 0.09, 0.6, 0.36, 0.95, 0.12, 0.55][i * 3 % 7], 0.42, 0.13 + 0.05 * (i % 4))


## Books as big as beds, on long boards. Near the floor there is place for clues.
func _books(from: float, to: float, y: float, high: float, back: float) -> void:
	var books: Array[Transform3D] = []
	var colors: Array[Color] = []
	var boards: Array[Transform3D] = []
	var row := 0
	var low := y + 0.25
	while low < y + high - 2.0:
		var tall := 2.3
		var x := from
		var i := row * 31
		while x < to:
			var wide: float = [0.42, 0.6, 0.36, 0.74, 0.5][i * 7 % 5]
			var top: float = tall * [0.92, 0.78, 0.86, 0.7, 0.96, 0.82][i * 5 % 6]
			if i % 13 != 5 and _free(x - 0.25, x + wide + 0.25, low - 0.2, low + tall):
				books.append(_at(Vector3(x + wide * 0.5, low + top * 0.5, back + 0.09), Vector3(wide * 0.94, top, 0.2)))
				colors.append(_book_color(i))
			x += wide
			i += 1
		x = from + 1.5
		while x < to:
			if _free(x - 1.5, x + 1.5, low - 0.3, low + 0.02):
				boards.append(_at(Vector3(x, low - 0.1, back + 0.12)))
			x += 3.0
		low += tall + 0.3
		row += 1
	_many(BoxMesh.new(), books, _surface(Color.WHITE, &"paint", true), colors)
	_many(GreyBox.soft_box(Vector3(3.0, 0.2, 0.32)), boards, _surface(Color(0.24, 0.17, 0.12), &"wood"))


func _chapter_4() -> void:
	_look(-2.5, -1.9)
	# Hundreds of desks in straight lines, until the dark.
	_open(-3.0, 58.0)
	GreyBox.mesh(self, Vector3(74.0, 0.2, 26.0), Vector3(27.0, -0.12, -15.4), GreyBox.FLOOR)
	var desk := _joined([[Vector3(1.9, 0.12, 1.2), Vector3(0, 2.5, 0)], [Vector3(0.12, 2.45, 1.1), Vector3(-0.8, 1.22, 0)],
			[Vector3(0.12, 2.45, 1.1), Vector3(0.8, 1.22, 0)], [Vector3(1.5, 0.7, 0.08), Vector3(0, 2.0, -0.5)],
			[Vector3(0.1, 1.9, 0.9), Vector3(-1.75, 0.95, 0)], [Vector3(0.9, 0.1, 0.9), Vector3(-1.35, 1.4, 0)]])
	var desks: Array[Transform3D] = []
	for row in 6:
		for i in 18:
			desks.append(_at(Vector3(-6.0 + i * 3.9, 0, -5.2 - row * 3.4)))
	_many(desk, desks, _surface(Color(0.3, 0.23, 0.17), &"wood"))
	var windows: Array[Transform3D] = []
	for i in 11:
		windows.append(_at(Vector3(-6.0 + i * 6.6, 9.0, -28.0), Vector3(1.6, 9.0, 0.1)))
	_many(BoxMesh.new(), windows, _flat(Color(0.03, 0.045, 0.085)))
	for part: Array in [[70.0, 114.0], [122.0, 143.0], [150.0, 178.0]]:
		_arches(part[0], part[1], 0.0, -2.5, Color(0.2, 0.23, 0.28), 7.5, 7.4)
		_foot(part[0], part[1], 0.0, -2.5, Color(0.18, 0.2, 0.25))
	_hang_lamps(4.0, true)


func _chapter_5() -> void:
	_towers(-40.0, 225.0, 0.0, -34.0, Color(0.016, 0.023, 0.045))
	_towers(-30.0, 215.0, -2.0, -24.0, Color(0.009, 0.013, 0.027), false)
	var teeth: Array[Transform3D] = []
	var x := -4.0
	while x < 182.0:
		teeth.append(_at(Vector3(x, 4.35, -2.75)))
		x += 1.9
	_many(GreyBox.soft_box(Vector3(1.0, 0.75, 0.55)), teeth, _surface(Color(0.17, 0.19, 0.25), &"stone"))
	# Dry grass at the foot of the wall.
	var grass: Array[Transform3D] = []
	for i in 420:
		grass.append(Transform3D(Basis(Vector3.BACK, 0.5 * sin(i * 2.3)).scaled_local(Vector3(1, 0.5 + 0.6 * fmod(i * 0.37, 1.0), 1)),
				Vector3(-3.0 + fmod(i * 7.31, 184.0), 0.0, -2.42 + 0.25 * fmod(i * 0.71, 1.0))))
	var blade := CylinderMesh.new()
	blade.top_radius = 0.0
	blade.bottom_radius = 0.03
	blade.height = 0.9
	blade.radial_segments = 4
	blade.rings = 0
	_many(blade, grass, GreyBox.material(Color(0.17, 0.22, 0.17)))
	for place: float in [17.0, 57.0, 106.0, 147.6, 179.0]:
		_dry_tree(Vector3(place, 0, -5.5))


## A tree without leaves, behind the wall.
func _dry_tree(place: Vector3) -> void:
	var look := _flat(Color(0.006, 0.009, 0.017))
	var parts: Array[MeshInstance3D] = [SchoolThings.round_bar(self, place, place + Vector3(0.4, 6.5, 0), 0.42, Color.BLACK, 0.2)]
	for i in 9:
		var from := place + Vector3(0.1 + 0.03 * i, 3.4 + i * 0.36, 0)
		var side := 1.0 if i % 2 else -1.0
		var bend := from + Vector3(side * (1.9 - 0.13 * i), 1.0 + 0.1 * i, 0)
		parts.append(SchoolThings.round_bar(self, from, bend, 0.15, Color.BLACK, 0.08))
		parts.append(SchoolThings.round_bar(self, bend, bend + Vector3(side * 0.5, 1.3, 0), 0.08, Color.BLACK, 0.01))
		parts.append(SchoolThings.round_bar(self, bend, bend + Vector3(side * 1.2, 0.45, 0), 0.07, Color.BLACK, 0.01))
	for part in parts:
		part.material_override = look


func _chapter_6() -> void:
	_look(-2.5, -1.9)
	var parts := [[-3.0, 25.0], [26.0, 60.0], [76.0, 105.0], [106.0, 134.0], [135.0, 146.0]]
	for part: Array in parts:
		_pipes(part[0], part[1], 7.4, -2.5, Color(0.36, 0.4, 0.45), 4)
		_foot(part[0], part[1], 0.0, -2.5, Color(0.17, 0.2, 0.24))
	# Giant bottles on high shelves shine softly.
	var x := 2.0
	var i := 0
	while x < 145.0:
		if _free(x - 1.7, x + 1.7, 5.3, 7.3) and not (x > 60.0 and x < 76.0):
			GreyBox.mesh(self, Vector3(3.2, 0.14, 0.7), Vector3(x, 5.4, -2.2), Color(0.3, 0.33, 0.38))
			for k in 3:
				var color: Color = [Color(0.2, 0.9, 0.4), Color(0.25, 0.5, 1.0), Color(1.0, 0.5, 0.15)][(i + k) % 3]
				_bottle(Vector3(x - 1.05 + k * 1.05, 5.47, -2.15), 0.3 + 0.07 * ((i + k) % 2), color)
		x += 7.3
		i += 1
	add_child(Sparks.new())


func _bottle(place: Vector3, wide: float, color: Color) -> void:
	SchoolThings.round_bar(self, place, place + Vector3(0, wide * 2.0, 0), wide, color, wide * 0.94, 0.5)
	var glass := SchoolThings.round_bar(self, place + Vector3(0, wide * 2.0, 0), place + Vector3(0, wide * 3.2, 0), wide * 0.92, color.lerp(Color.WHITE, 0.5), wide * 0.3)
	glass.material_override = GreyBox.material(Color(color.lerp(Color.WHITE, 0.5), 0.25), 0.15)
	glass.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	SchoolThings.round_bar(self, place + Vector3(0, wide * 3.2, 0), place + Vector3(0, wide * 3.6, 0), wide * 0.3, Color(0.4, 0.29, 0.18))


func _chapter_7() -> void:
	_look(-5.1, -4.6)
	var stone := Color(0.16, 0.17, 0.21)
	_arches(0.5, 56.0, 0.0, -5.1, stone, 7.2, 5.4)
	_foot(0.0, 57.0, 0.0, -5.1, Color(0.22, 0.17, 0.13))
	for part: Array in [[60.0, 77.0], [98.0, 150.0]]:
		_arches(part[0], part[1], -10.0, -5.1, stone, 7.2, 5.4)
	_pipes(60.0, 150.0, -2.7, -5.1, Color(0.33, 0.3, 0.28), 2)
	_hang_lamps(-6.6)


func _chapter_8() -> void:
	_look(-2.5, -1.9)
	var stone := Color(0.16, 0.17, 0.21)
	for floor_here in 4:
		_arches(0.0, 19.0, floor_here * 8.0, -2.5, stone, 6.3, 5.2)
	_arches(20.0, 33.0, 32.0, -2.5, stone, 6.0, 5.4)
	_arches(68.0, 99.5, 32.0, -2.5, stone, 6.3, 5.4)
	_arches(104.0, 180.0, 42.0, -2.5, stone, 7.0, 5.6)
	_foot(104.0, 180.0, 42.0, -2.5, Color(0.15, 0.16, 0.2))
	# Other towers in the storm, much lower than this one.
	_towers(26.0, 78.0, 28.0, -13.0, Color(0.012, 0.018, 0.036), false)


func _chapter_9() -> void:
	_look(-2.5, -1.9)
	# Old wallpaper in Arjun's room.
	var stripes: Array[Transform3D] = []
	var x := 0.4
	while x < 24.8:
		stripes.append(_at(Vector3(x, 3.5, -2.495), Vector3(0.28, 7.0, 0.02)))
		x += 0.75
	_many(BoxMesh.new(), stripes, _surface(Color(0.21, 0.23, 0.33), &"paint"))
	_foot(0.0, 25.0, 0.0, -2.5, Color(0.36, 0.28, 0.2))
	_foot(57.0, 80.0, 0.0, -2.5, Color(0.22, 0.17, 0.13))
	_arches(56.0, 80.0, 0.0, -2.5, Color(0.15, 0.16, 0.22), 7.5, 5.6)
	# The dark road: wires, poles and trees at the side.
	for i in 9:
		var place := Vector3(109.0 + i * 8.5, 0, -4.4)
		var pole := SchoolThings.round_bar(self, place, place + Vector3(0, 7.0, 0), 0.12, Color.BLACK, 0.09)
		pole.material_override = _flat(Color(0.008, 0.011, 0.022))
		var arm := GreyBox.mesh(self, Vector3(1.6, 0.1, 0.1), place + Vector3(0, 6.5, 0), Color.BLACK)
		arm.material_override = pole.material_override
		if i < 8:
			for side: float in [-0.7, 0.7]:
				for k in 6:  # The wire hangs down a little.
					var a := k / 6.0
					var b := (k + 1) / 6.0
					var wire := SchoolThings.round_bar(self, place + Vector3(side + a * 8.5, 6.5 - 2.4 * a * (1.0 - a), 0), place + Vector3(side + b * 8.5, 6.5 - 2.4 * b * (1.0 - b), 0), 0.02, Color.BLACK)
					wire.material_override = pole.material_override
		if i % 2:
			_dry_tree(place + Vector3(4.0, 0, -3.0))


func _chapter_10() -> void:
	_look(-2.5, -1.9)
	# Giant pillars in a circle, and cables that all go to the machine.
	var stone := Color(0.13, 0.14, 0.19)
	for i in 13:
		var place := Vector3(4.0 + i * 19.0, -0.5, -10.6)
		SchoolThings.round_bar(self, place, place + Vector3(0, 22.0, 0), 1.3, stone, 1.1)
		SchoolThings.round_bar(self, place, place + Vector3(0, 1.2, 0), 1.9, stone, 1.6)
	for i in 4:
		SchoolThings.round_bar(self, Vector3(-5.0, 7.6 + i * 0.5, -8.4 + 0.3 * (i % 2)), Vector3(236.0, 7.6 + i * 0.5, -8.4 + 0.3 * (i % 2)), 0.14 + 0.05 * (i % 2), Color(0.12, 0.13, 0.16))
	var machine := Vector3(239.0, 0, -4.0)
	for i in 6:
		var bottom := machine + Vector3(-5.0 + i * 2.0, 6.2, 0.2)
		SchoolThings.round_bar(self, bottom, bottom + Vector3(0, 4.5, 0), 0.32, Color(0.25, 0.27, 0.32), 0.32)
		SchoolThings.round_bar(self, bottom + Vector3(0, 1.2, 0), bottom + Vector3(0, 1.45, 0), 0.4, Color(0.5, 0.42, 0.25), 0.4)
	for i in 5:
		var middle := machine + Vector3(-4.0 + i * 2.0, 3.6, 0.1)
		SchoolThings.round_bar(self, middle, middle + Vector3(0, 0, 0.1), 0.55, Color(0.3, 0.32, 0.38))
		SchoolThings.round_bar(self, middle + Vector3(0, 0, 0.1), middle + Vector3(0, 0, 0.12), 0.46, Color(0.8, 0.78, 0.65), -1.0, 0.25)
		var needle := GreyBox.mesh(self, Vector3(0.04, 0.4, 0.02), middle + Vector3(0.1, 0.1, 0.14), Color(0.7, 0.1, 0.08))
		needle.rotation.z = -0.8 + i * 0.4
