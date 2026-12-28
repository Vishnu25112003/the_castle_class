class_name Creatures
## The big monsters, the eight horror characters and Mr. Kael.
## Each one looks along +x, and its middle is about 1.4 metres above the floor,
## unless its own words say something else.

const INK := Color(0.02, 0.02, 0.025)


static func _ball(parent: Node, size: Vector3, place: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	return Face.ball(parent, size, place, color, glow)


## A long part between two points. It can become thinner.
static func _bone(parent: Node3D, from: Vector3, to: Vector3, thick: float, end: float, color: Color, glow := 0.0) -> MeshInstance3D:
	if to.y < from.y:  # Always built from the bottom, so the thin end is the right one.
		return SchoolThings.round_bar(parent, to, from, end, color, thick, glow)
	return SchoolThings.round_bar(parent, from, to, thick, color, end, glow)


static func _joint(parent: Node3D, place: Vector3, turn := Vector3.ZERO) -> Node3D:
	var joint := Node3D.new()
	joint.position = place
	joint.rotation = turn
	parent.add_child(joint)
	return joint


## Long grey arms with no body, reaching forward.
static func hands(count: int) -> Node3D:
	var monster := Living.new()
	for i in count:
		var skin := Color(0.45, 0.46, 0.48).darkened(0.12 * (i % 3))
		var arm := _joint(monster, Vector3(-1.2, -0.9 + 2.0 * i / maxf(count - 1, 1), 0.7 * sin(i * 2.3)),
				Vector3(0.0, 0.25 * sin(i * 1.7), 0.22 * cos(i * 2.9)))
		var bend := 0.16 * sin(i * 4.1)
		_bone(arm, Vector3(-0.8, 0, 0), Vector3(0.6, bend, 0), 0.075, 0.055, skin, 0.05)
		_bone(arm, Vector3(0.6, bend, 0), Vector3(1.68, 0, 0), 0.06, 0.038, skin, 0.06)
		_ball(arm, Vector3.ONE * 0.13, Vector3(0.6, bend, 0), skin, 0.05)
		_ball(arm, Vector3(0.24, 0.21, 0.08), Vector3(1.76, 0, 0), skin, 0.08)
		for finger in 4:
			var root := _joint(arm, Vector3(1.85, (finger - 1.5) * 0.05, 0), Vector3(0, 0, (finger - 1.5) * 0.24))
			_bone(root, Vector3.ZERO, Vector3(0.17, 0.02, 0), 0.02, 0.016, skin, 0.08)
			_bone(root, Vector3(0.17, 0.02, 0), Vector3(0.36, -0.03, 0.02), 0.016, 0.007, skin, 0.1)
			monster.moves(root, Vector3(0, 0.3, 0.14), 5.0, finger * 0.7 + i)
		_bone(arm, Vector3(1.7, -0.07, 0), Vector3(1.86, -0.21, 0.03), 0.02, 0.008, skin, 0.08)
		monster.moves(arm, Vector3(0.12, 0.07, 0.09), 2.3 + 0.2 * (i % 4), i * 1.9)
	return monster


## Thin black body, four long legs, and a smooth white face with no eyes. The
## mouth is too wide, and the claws are like chalk. It grows when he remembers.
static func scratcher(size := 0.0) -> Node3D:
	var monster := Living.new()
	var chalk := Color(0.9, 0.9, 0.87)
	_ball(monster, Vector3(0.95, 0.5, 0.42), Vector3(-0.5, 0.12, 0), INK)
	_ball(monster, Vector3(0.6, 0.3, 0.26), Vector3(-1.1, 0.16, 0), INK)
	_ball(monster, Vector3(0.5, 0.38, 0.34), Vector3(-1.55, 0.12, 0), INK)
	for i in 8:  # Sharp bones along its back.
		_bone(monster, Vector3(-0.1 - i * 0.21, 0.24, 0), Vector3(-0.2 - i * 0.21, 0.5 - 0.02 * i, 0), 0.045, 0.004, INK)
	for i in 4:  # Its ribs.
		_ball(monster, Vector3(0.05, 0.46, 0.45), Vector3(-0.25 - i * 0.15, 0.1, 0), Color(0.07, 0.07, 0.08))
	_bone(monster, Vector3(-0.15, 0.2, 0), Vector3(0.2, 0.36, 0), 0.12, 0.09, INK)
	var head := _joint(monster, Vector3(0.3, 0.36, 0))
	_ball(head, Vector3(0.52, 0.92, 0.66), Vector3.ZERO, chalk, 0.32)
	_ball(head, Vector3(0.5, 0.2, 0.69), Vector3(0.035, -0.16, 0), Color(0.05, 0.0, 0.0))
	for i in 9:
		var side := (i - 4) / 4.0
		var out := 0.27 * sqrt(1.0 - 0.72 * side * side) + 0.012
		for row: float in [-1.0, 1.0]:
			_bone(head, Vector3(out, -0.16 + row * 0.085, side * 0.29), Vector3(out + 0.01, -0.16 + row * 0.012, side * 0.29), 0.022, 0.003, chalk, 0.4)
	monster.moves(head, Vector3(0.28, 0.1, 0.06), 6.5)
	for i in 4:
		var front := i < 2
		var side := 1.0 if i % 2 else -1.0
		var leg := _joint(monster, Vector3(-0.2 if front else -1.55, 0.12, side * 0.17))
		var knee := Vector3(0.35 if front else -0.4, 0.62, side * 0.38)
		var foot := Vector3(0.75 if front else -0.55, -1.38, side * 0.5)
		_bone(leg, Vector3.ZERO, knee, 0.07, 0.045, INK)
		_bone(leg, knee, foot, 0.05, 0.025, INK)
		_ball(leg, Vector3.ONE * 0.11, knee, INK)
		for claw in 3:
			_bone(leg, foot, foot + Vector3(0.3, -0.07, (claw - 1) * 0.12), 0.024, 0.003, chalk, 0.35)
		monster.moves(leg, Vector3(0.05, 0.12, 0.2), 9.0, i * 1.7)
	monster.scale = Vector3.ONE * (size if size > 0.0 else 1.0 + 0.4 * float(Game.now.get("memory", 0.0)) / 100.0)
	return monster


## A grey person in a torn old uniform, with open arms. Dust falls from the mouth.
static func zombie() -> Node3D:
	var monster := Living.new()
	var skin := Color(0.42, 0.44, 0.42)
	var cloth := Color(0.25, 0.27, 0.29)
	_ball(monster, Vector3(0.34, 0.5, 0.56), Vector3(0.02, 0.12, 0), cloth, 0.05)
	_bone(monster, Vector3(-0.04, -0.5, 0), Vector3(0, 0.12, 0), 0.2, 0.19, cloth, 0.05)
	for i in 7:  # The torn edge of his shirt.
		var angle := TAU * i / 7.0
		_bone(monster, Vector3(cos(angle) * 0.17 - 0.04, -0.46, sin(angle) * 0.17), Vector3(cos(angle) * 0.2 - 0.04, -0.62 - 0.09 * (i % 3), sin(angle) * 0.2), 0.055, 0.004, cloth, 0.05)
	GreyBox.mesh(monster, Vector3(0.02, 0.34, 0.05), Vector3(0.19, 0.0, 0.02), Color(0.3, 0.09, 0.1)).rotation.x = 0.25  # An old school tie.
	_bone(monster, Vector3(0.02, 0.3, 0), Vector3(0.09, 0.45, 0), 0.07, 0.06, skin, 0.08)
	var head := _joint(monster, Vector3(0.12, 0.58, 0), Vector3(0.22, 0, -0.1))
	_ball(head, Vector3(0.34, 0.38, 0.31), Vector3.ZERO, skin, 0.12)
	_ball(head, Vector3(0.24, 0.17, 0.2), Vector3(0.05, -0.17, 0), skin, 0.12)
	_ball(head, Vector3(0.1, 0.17, 0.13), Vector3(0.14, -0.13, 0), Color(0.02, 0.015, 0.015))
	for side: float in [-1.0, 1.0]:
		_ball(head, Vector3(0.07, 0.085, 0.09), Vector3(0.14, 0.04, side * 0.07), Color(0.04, 0.04, 0.04))
		_ball(head, Vector3(0.03, 0.03, 0.03), Vector3(0.165, 0.04, side * 0.07), Color(0.75, 0.78, 0.7), 0.7)
		_ball(head, Vector3(0.12, 0.2, 0.05), Vector3(-0.02, 0.08, side * 0.14), Color(0.2, 0.2, 0.19))
		var arm := _joint(monster, Vector3(0.04, 0.27, side * 0.27), Vector3(0, -side * 0.12, 0.2 * side - 0.05))
		_bone(arm, Vector3.ZERO, Vector3(0.42, -0.05, 0), 0.085, 0.09, cloth, 0.05)
		_bone(arm, Vector3(0.38, -0.05, 0), Vector3(0.82, 0.02, 0), 0.05, 0.035, skin, 0.1)
		_ball(arm, Vector3(0.15, 0.06, 0.12), Vector3(0.87, 0.02, 0), skin, 0.1)
		for finger in 4:
			_bone(arm, Vector3(0.92, 0.02, (finger - 1.5) * 0.032), Vector3(1.08, -0.05, (finger - 1.5) * 0.06), 0.014, 0.007, skin, 0.1)
		monster.moves(arm, Vector3(0.05, 0.07, 0.12), 2.1, side)
		var hip := Vector3(-0.04, -0.45, side * 0.1)
		var knee := Vector3(0.05, -0.92, side * 0.15)
		_bone(monster, hip, knee, 0.105, 0.085, cloth.darkened(0.25), 0.03)
		_bone(monster, knee, Vector3(-0.08, -1.32, side * 0.16), 0.08, 0.075, cloth.darkened(0.25), 0.03)
		_ball(monster, Vector3(0.26, 0.1, 0.12), Vector3(-0.02, -1.36, side * 0.16), Color(0.07, 0.06, 0.05))
	monster.moves(head, Vector3(0.12, 0.08, 0.07), 1.6)
	var dust := CPUParticles3D.new()
	var speck := SphereMesh.new()
	speck.radius = 0.012
	speck.height = 0.024
	speck.radial_segments = 6
	speck.rings = 3
	speck.material = GreyBox.material(Color(0.6, 0.58, 0.5), 0.25)
	dust.mesh = speck
	dust.amount = 18
	dust.lifetime = 1.1
	dust.direction = Vector3(1, 0, 0)
	dust.spread = 22.0
	dust.initial_velocity_min = 0.2
	dust.initial_velocity_max = 0.5
	dust.gravity = Vector3(0, -2.2, 0)
	dust.position = Vector3(0.2, -0.17, 0)
	head.add_child(dust)
	return monster


## As big as a car, with eight red eyes and hairy legs.
static func spider() -> Node3D:
	var monster := Living.new()
	var black := Color(0.035, 0.028, 0.034)
	_ball(monster, Vector3(1.75, 1.15, 1.3), Vector3(-1.25, 0.3, 0), black)
	_ball(monster, Vector3(0.85, 0.62, 0.75), Vector3(-0.15, 0.05, 0), Color(0.06, 0.048, 0.055))
	_ball(monster, Vector3(0.5, 0.46, 0.56), Vector3(0.2, 0.06, 0), Color(0.06, 0.048, 0.055))
	for i in 26:  # Hair.
		var angle := i * 2.4
		var along := -0.6 - 1.25 * i / 26.0
		var out := Vector3(-0.2, absf(cos(angle)), sin(angle)).normalized()
		var from := Vector3(along, 0.3, 0) + Vector3(0, out.y * 0.52, out.z * 0.6) * sqrt(maxf(0.1, 1.0 - pow((along + 1.25) / 0.9, 2)))
		_bone(monster, from, from + out * 0.2, 0.014, 0.002, Color(0.13, 0.1, 0.11))
	for i in 8:
		var big := i < 4
		_ball(monster, Vector3.ONE * (0.125 if big else 0.07), Vector3(0.42 if big else 0.36, 0.13 if big else 0.25, ((i % 4) - 1.5) * (0.125 if big else 0.14)),
				Color(1.0, 0.06, 0.03), 2.6)
	for side: float in [-1.0, 1.0]:
		var fang := _joint(monster, Vector3(0.38, -0.08, side * 0.1))
		_bone(fang, Vector3.ZERO, Vector3(0.1, -0.16, 0), 0.06, 0.045, black)
		_bone(fang, Vector3(0.1, -0.16, 0), Vector3(0.03, -0.38, -side * 0.05), 0.035, 0.004, Color(0.5, 0.42, 0.36), 0.1)
		monster.moves(fang, Vector3(side * 0.3, 0, 0.15), 7.0)
		for i in 4:
			var angle := 0.95 - 0.62 * i
			var way := Vector3(sin(angle), 0, side * cos(angle))
			var leg := _joint(monster, Vector3(0.1 - 0.17 * i, 0.08, side * 0.28))
			var knee := way * 0.95 + Vector3(0, 0.95, 0)
			var shin := way * 1.6 + Vector3(0, 0.1, 0)
			var foot := way * 1.95 + Vector3(0, -1.35, 0)
			_bone(leg, Vector3.ZERO, knee, 0.085, 0.065, black)
			_bone(leg, knee, shin, 0.065, 0.045, black)
			_bone(leg, shin, foot, 0.045, 0.01, black)
			_ball(leg, Vector3.ONE * 0.16, knee, Color(0.09, 0.05, 0.05))
			for hair in 6:
				var place := knee.lerp(shin, hair / 6.0)
				_bone(leg, place, place + Vector3(way.x * 0.1, 0.13, way.z * 0.1), 0.01, 0.002, Color(0.13, 0.1, 0.11))
			monster.moves(leg, Vector3(0.07, 0.14, 0.07), 8.0, i * 1.6 + side)
	return monster


## One old, heavy shoe. Its heel is behind the origin, and the ground is at y 0.
static func _shoe(parent: Node3D, size: float, laces := true) -> void:
	var leather := Color(0.13, 0.085, 0.06)
	GreyBox.mesh(parent, Vector3(1.6, 0.09, 0.62) * size, Vector3(0.27, 0.045, 0) * size, Color(0.17, 0.14, 0.11), 0.08)
	GreyBox.mesh(parent, Vector3(0.42, 0.13, 0.6) * size, Vector3(-0.3, 0.065, 0) * size, Color(0.11, 0.09, 0.07), 0.05)
	_ball(parent, Vector3(0.95, 0.56, 0.62) * size, Vector3(0.62, 0.27, 0) * size, leather, 0.1)
	_ball(parent, Vector3(1.15, 0.66, 0.58) * size, Vector3(0.1, 0.34, 0) * size, leather, 0.1)
	_bone(parent, Vector3(-0.18, 0.4, 0) * size, Vector3(-0.2, 0.78, 0) * size, 0.29 * size, 0.27 * size, leather, 0.08)
	if laces:
		for i in 4:
			var place := Vector3(0.52 - i * 0.14, 0.52 + i * 0.055, 0) * size
			for side: float in [-1.0, 1.0]:
				_bone(parent, place + Vector3(0, 0, -side * 0.13) * size, place + Vector3(-0.1, 0.055, side * 0.13) * size, 0.018 * size, 0.018 * size, Color(0.62, 0.58, 0.48), 0.12)


## Two giant shoes and legs that disappear into the dark. Nobody sees who wears them.
static func shoes() -> Node3D:
	var monster := Node3D.new()
	for side in 2:
		var foot := _joint(monster, Vector3(1.4 * side, 0, -0.7 + 1.0 * side))
		foot.name = "Foot%d" % side
		_shoe(foot, 1.9)
		_bone(foot, Vector3(-0.38, 1.35, 0), Vector3(-0.45, 9.9, 0), 0.62, 0.8, Color(0.05, 0.05, 0.06))
	return monster


## A very tall woman. Skin like old paper, huge ears, a calm face. Her feet are at the origin.
static func librarian() -> Node3D:
	var monster := Living.new()
	var paper := Color(0.72, 0.68, 0.56)
	var dress := Color(0.17, 0.145, 0.18)
	_bone(monster, Vector3.ZERO, Vector3(0, 1.75, 0), 0.52, 0.24, dress, 0.04)
	for i in 9:  # The long folds of her dress.
		var angle := TAU * i / 9.0
		_bone(monster, Vector3(cos(angle) * 0.5, 0, sin(angle) * 0.5), Vector3(cos(angle) * 0.22, 1.7, sin(angle) * 0.22), 0.05, 0.02, dress.lightened(0.05), 0.04)
	_ball(monster, Vector3(0.46, 1.0, 0.66), Vector3(0, 2.05, 0), dress, 0.04)
	_ball(monster, Vector3(0.36, 0.26, 0.42), Vector3(0.01, 2.5, 0), Color(0.55, 0.52, 0.44), 0.06)  # An old collar.
	_bone(monster, Vector3(0, 2.45, 0), Vector3(0.04, 2.95, 0), 0.085, 0.075, paper, 0.1)
	var head := _joint(monster, Vector3(0.05, 3.15, 0))
	head.name = "Head"
	_ball(head, Vector3(0.38, 0.58, 0.36), Vector3.ZERO, paper, 0.12)
	_ball(head, Vector3(0.24, 0.2, 0.22), Vector3(0.04, -0.2, 0), paper, 0.12)
	_ball(head, Vector3(0.09, 0.16, 0.06), Vector3(0.19, -0.03, 0), paper, 0.12)
	_ball(head, Vector3(0.36, 0.34, 0.38), Vector3(-0.07, 0.17, 0), Color(0.33, 0.33, 0.33))
	_ball(head, Vector3.ONE * 0.24, Vector3(-0.17, 0.36, 0), Color(0.33, 0.33, 0.33))
	_bone(head, Vector3(-0.2, 0.26, 0.2), Vector3(-0.15, 0.47, -0.2), 0.012, 0.012, Color(0.6, 0.5, 0.3), 0.1)  # A pencil in her hair.
	GreyBox.mesh(head, Vector3(0.015, 0.012, 0.1), Vector3(0.165, -0.19, 0), Color(0.3, 0.2, 0.17))
	for i in 5:  # Thin lines, like folded paper.
		GreyBox.mesh(head, Vector3(0.012, 0.008, 0.15 - 0.02 * i), Vector3(0.183 - 0.008 * i, 0.12 + 0.022 * i, 0), paper.darkened(0.35))
	for side: float in [-1.0, 1.0]:
		_ball(head, Vector3(0.05, 0.028, 0.1), Vector3(0.17, 0.05, side * 0.085), Color(0.05, 0.05, 0.05))  # Her eyes are nearly closed.
		var ear := _joint(head, Vector3(-0.02, 0.03, side * 0.16), Vector3(0, side * 0.5, 0))
		_ball(ear, Vector3(0.09, 0.78, 0.5), Vector3(0, 0.08, side * 0.22), paper, 0.12)
		_ball(ear, Vector3(0.05, 0.56, 0.32), Vector3(0.035, 0.09, side * 0.23), paper.darkened(0.45), 0.05)
		_ball(ear, Vector3(0.05, 0.14, 0.11), Vector3(0.05, -0.02, side * 0.1), Color(0.06, 0.04, 0.03))
		monster.moves(ear, Vector3(0, side * 0.2, 0.05), 2.4, side)
		var arm := _joint(monster, Vector3(0.02, 2.38, side * 0.31), Vector3(-side * 0.1, 0, 0.12))
		_bone(arm, Vector3.ZERO, Vector3(-0.03, -0.75, 0), 0.085, 0.07, dress, 0.04)
		_bone(arm, Vector3(-0.03, -0.72, 0), Vector3(0.14, -1.42, 0), 0.045, 0.032, paper, 0.08)
		for finger in 4:
			_bone(arm, Vector3(0.14, -1.42, (finger - 1.5) * 0.028), Vector3(0.2, -1.78, (finger - 1.5) * 0.05), 0.016, 0.006, paper, 0.1)
		monster.moves(arm, Vector3(0.02, 0, 0.05), 1.2, side)
	return monster


## A child-sized doll with a cracked face and one missing eye.
static func doll() -> Node3D:
	var monster := Living.new()
	var china := Color(0.88, 0.82, 0.76)
	var dress := Color(0.42, 0.15, 0.2)
	_bone(monster, Vector3(0, -0.72, 0), Vector3(0, -0.18, 0), 0.34, 0.14, dress, 0.05)
	_ball(monster, Vector3(0.3, 0.34, 0.36), Vector3(0, -0.18, 0), dress, 0.05)
	for i in 10:  # Old lace.
		var angle := TAU * i / 10.0
		_ball(monster, Vector3(0.13, 0.07, 0.13), Vector3(cos(angle) * 0.33, -0.71, sin(angle) * 0.33), Color(0.6, 0.55, 0.48), 0.05)
	var head := _joint(monster, Vector3(0.05, 0.27, 0), Vector3(0.16, 0, 0))
	_ball(head, Vector3(0.6, 0.62, 0.6), Vector3.ZERO, china, 0.18)
	_ball(head, Vector3(0.65, 0.5, 0.66), Vector3(-0.07, 0.12, 0), Color(0.25, 0.12, 0.06))
	for side: float in [-1.0, 1.0]:
		for i in 4:  # Curls.
			_ball(head, Vector3.ONE * (0.19 - 0.02 * i), Vector3(-0.05, 0.0 - i * 0.12, side * (0.31 + 0.02 * (i % 2))), Color(0.27, 0.13, 0.07))
		_ball(head, Vector3(0.05, 0.1, 0.13), Vector3(0.24, -0.1, side * 0.16), Color(0.85, 0.42, 0.4), 0.1)  # Painted cheeks.
	_ball(head, Vector3(0.1, 0.17, 0.16), Vector3(0.255, 0.03, -0.12), Color(0.015, 0.01, 0.01))  # The missing eye.
	_ball(head, Vector3(0.08, 0.14, 0.14), Vector3(0.262, 0.03, 0.12), Color(0.93, 0.93, 0.92), 0.25)
	_ball(head, Vector3(0.03, 0.08, 0.08), Vector3(0.298, 0.03, 0.12), Color(0.2, 0.5, 0.8), 0.5)
	_ball(head, Vector3(0.02, 0.035, 0.035), Vector3(0.31, 0.03, 0.12), Color(0.01, 0.01, 0.01))
	_ball(head, Vector3(0.04, 0.045, 0.09), Vector3(0.275, -0.16, 0), Color(0.6, 0.08, 0.1), 0.1)
	var last := Vector3(0.24, 0.17, -0.17)
	for point: Vector2 in [Vector2(0.09, -0.12), Vector2(-0.03, -0.05), Vector2(-0.09, -0.12), Vector2(-0.2, -0.09), Vector2(-0.24, -0.16)]:
		var next := Vector3(0.303 * sqrt(maxf(0.2, 1.0 - 9.0 * (point.x * point.x + point.y * point.y))), point.x, point.y)
		_bone(head, last, next, 0.009, 0.006, Color(0.07, 0.03, 0.03))
		last = next
	monster.moves(head, Vector3(0.22, 0.05, 0), 3.0)
	for side: float in [-1.0, 1.0]:
		var arm := _joint(monster, Vector3(0.02, -0.1, side * 0.19), Vector3(0, -side * 0.15, 0))
		_bone(arm, Vector3.ZERO, Vector3(0.28, -0.05, 0), 0.075, 0.06, dress, 0.05)
		_bone(arm, Vector3(0.28, -0.05, 0), Vector3(0.62, 0.0, 0), 0.05, 0.035, china, 0.15)
		_ball(arm, Vector3.ONE * 0.12, Vector3(0.28, -0.05, 0), china, 0.12)
		_ball(arm, Vector3(0.13, 0.08, 0.1), Vector3(0.67, 0, 0), china, 0.15)
		monster.moves(arm, Vector3(0, 0, 0.2), 4.0, side * 1.5)
		_bone(monster, Vector3(0, -0.7, side * 0.12), Vector3(0, -1.14, side * 0.12), 0.062, 0.05, china, 0.1)
		_ball(monster, Vector3(0.2, 0.11, 0.12), Vector3(0.04, -1.16, side * 0.12), Color(0.06, 0.04, 0.05))
	return monster


## Three zombies that come up together.
static func three_zombies() -> Node3D:
	var monster := Node3D.new()
	for i in 3:
		var one := zombie()
		one.position = Vector3(-0.5 * i, -0.35 * (i % 2), (i - 1) * 0.75)
		monster.add_child(one)
	return monster


## A pale girl with long wet hair. Her feet do not touch the floor.
static func ghost_girl() -> Node3D:
	var monster := Living.new()
	var pale := Color(0.78, 0.86, 0.92)
	var hair := Color(0.03, 0.04, 0.05)
	_bone(monster, Vector3(-0.06, -0.85, 0), Vector3(0, 0.18, 0), 0.27, 0.14, pale, 0.2)
	_ball(monster, Vector3(0.28, 0.36, 0.42), Vector3(0, 0.12, 0), pale, 0.22)
	for i in 9:  # The wet edge of her dress.
		var angle := TAU * i / 9.0
		var from := Vector3(cos(angle) * 0.25 - 0.06, -0.8, sin(angle) * 0.25)
		_bone(monster, from, from + Vector3(-0.05, -0.2 - 0.07 * (i % 3), 0), 0.055, 0.004, pale, 0.18)
	var head := _joint(monster, Vector3(0.07, 0.5, 0), Vector3(0, 0, -0.14))
	_ball(head, Vector3(0.32, 0.4, 0.3), Vector3.ZERO, pale, 0.38)
	_ball(head, Vector3(0.09, 0.19, 0.12), Vector3(0.12, -0.12, 0), Color(0.015, 0.015, 0.025))
	for side: float in [-1.0, 1.0]:
		_ball(head, Vector3(0.05, 0.08, 0.075), Vector3(0.135, 0.03, side * 0.062), Color(0.02, 0.02, 0.03))
	_ball(head, Vector3(0.38, 0.3, 0.37), Vector3(-0.04, 0.12, 0), hair)
	for i in 13:  # Long, thin and wet, some of it over her face.
		var angle := lerpf(-2.75, 2.75, i / 12.0)
		var strand := _joint(head, Vector3(-0.02 - cos(angle) * 0.15, 0.1, sin(angle) * 0.17))
		var length := 0.95 + 0.25 * sin(i * 2.6)
		if absf(angle) > 2.2:
			strand.position = Vector3(0.135, 0.13, signf(angle) * (0.05 + 0.03 * (i % 2)))
			length *= 0.55
		_bone(strand, Vector3.ZERO, Vector3(-0.03, -length, 0.02 * sin(i)), 0.045, 0.006, hair)
		monster.moves(strand, Vector3(0.06, 0, 0.09), 1.5, i * 0.8)
	for side: float in [-1.0, 1.0]:
		var arm := _joint(monster, Vector3(0.02, 0.2, side * 0.21), Vector3(0, -side * 0.1, 0.12 * side))
		_bone(arm, Vector3.ZERO, Vector3(0.45, -0.07, 0), 0.05, 0.036, pale, 0.22)
		_bone(arm, Vector3(0.45, -0.07, 0), Vector3(0.88, 0, 0), 0.036, 0.024, pale, 0.25)
		for finger in 4:
			_bone(arm, Vector3(0.88, 0, (finger - 1.5) * 0.022), Vector3(1.1, -0.07, (finger - 1.5) * 0.06), 0.013, 0.004, pale, 0.28)
		monster.moves(arm, Vector3(0, 0.08, 0.13), 1.8, side)
		_bone(monster, Vector3(-0.08, -0.85, side * 0.08), Vector3(-0.16, -1.12, side * 0.08), 0.035, 0.028, pale, 0.2)
		_bone(monster, Vector3(-0.16, -1.12, side * 0.08), Vector3(-0.1, -1.27, side * 0.08), 0.03, 0.014, pale, 0.2)
	return monster


## A giant with one big eye. His neck is a clock. The eye is at the origin.
static func watcher() -> Node3D:
	var monster := Living.new()
	var skin := Color(0.3, 0.32, 0.36)
	var head := _joint(monster, Vector3.ZERO)
	head.name = "Head"
	_ball(head, Vector3(3.1, 3.1, 3.0), Vector3(1.6, 0.25, 0), skin, 0.03)
	_ball(head, Vector3(1.9, 1.3, 2.0), Vector3(1.35, -1.0, 0), skin, 0.03)
	_ball(head, Vector3(0.9, 1.75, 1.95), Vector3(0.33, 0, 0), Color(0.93, 0.93, 0.88), 1.3)
	_ball(head, Vector3(0.3, 0.82, 0.82), Vector3(0.0, 0, 0), Color(0.45, 0.33, 0.12), 0.7)
	_ball(head, Vector3(0.18, 0.44, 0.44), Vector3(-0.1, 0, 0), Color(0.01, 0.01, 0.02))
	for i in 9:  # Thin red lines in the eye.
		var angle := TAU * i / 9.0
		var way := Vector3(0, sin(angle) * 0.87, cos(angle) * 0.97)
		_bone(head, Vector3(-0.075, 0, 0) + way * 0.53, Vector3(0.1, 0, 0) + way * 0.86, 0.008, 0.014, Color(0.6, 0.12, 0.1), 0.6)
	for part: float in [-1.0, 1.0]:  # Heavy eyelids.
		var lid := _ball(head, Vector3(1.0, 0.62, 2.15), Vector3(0.35, part * 0.88, 0), skin.darkened(0.15), 0.03)
		lid.rotation.z = -part * 0.3
	GreyBox.mesh(head, Vector3(0.12, 0.07, 1.2), Vector3(0.45, -1.32, 0), Color(0.04, 0.04, 0.05))
	for side: float in [-1.0, 1.0]:
		_ball(head, Vector3(0.6, 0.9, 0.3), Vector3(1.7, 0, side * 1.5), skin, 0.03)
	# The clock.
	var clock := _joint(monster, Vector3(0.95, -2.2, 0), Vector3(0, 0, PI * 0.5))
	var wood := Color(0.3, 0.2, 0.12)
	SchoolThings.round_bar(clock, Vector3(0, -0.85, 0), Vector3(0, 0.1, 0), 0.8, wood, 0.8, 0.04)
	SchoolThings.round_bar(clock, Vector3(0, 0.1, 0), Vector3(0, 0.14, 0), 0.68, Color(0.75, 0.7, 0.55), 0.68, 0.25)
	for i in 12:
		var angle := TAU * i / 12.0
		GreyBox.mesh(clock, Vector3(0.11, 0.02, 0.03), Vector3(cos(angle) * 0.57, 0.15, sin(angle) * 0.57), INK).rotation.y = -angle
	for hand: Array in [[0.5, 0.35], [0.34, 2.1]]:
		var pointer := _joint(clock, Vector3(0, 0.17, 0), Vector3(0, hand[1], 0))
		GreyBox.mesh(pointer, Vector3(hand[0], 0.02, 0.05), Vector3(hand[0] * 0.5, 0, 0), INK)
		monster.moves(pointer, Vector3(0, 0.12, 0), 3.9, hand[1])
	# His old teacher's coat.
	_ball(monster, Vector3(3.6, 3.0, 5.2), Vector3(2.1, -4.0, 0), Color(0.12, 0.13, 0.17), 0.02)
	GreyBox.mesh(monster, Vector3(3.2, 3.2, 4.2), Vector3(2.1, -5.2, 0), Color(0.12, 0.13, 0.17), 0.02)
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(monster, Vector3(0.14, 1.7, 0.7), Vector3(0.45, -3.6, side * 0.6), Color(0.17, 0.18, 0.23), 0.03).rotation.x = side * 0.4
	return monster


## Cracks and small stones, so a stone thing looks old.
static func _broken(parent: Node3D, from: Vector3, way: Vector3, steps: int) -> void:
	var last := from
	for i in steps:
		var next := last + way + Vector3(0, 0.16 * sin(i * 3.1), 0.16 * cos(i * 2.3))
		_bone(parent, last, next, 0.028, 0.02, Color(0.09, 0.085, 0.08))
		last = next


## Only a hand, as big as a bus. We never see all of the Stone Giant.
static func stone_hand() -> Node3D:
	var monster := Living.new()
	var stone := Color(0.42, 0.41, 0.39)
	# Far enough from the origin that Aran is never hidden behind it.
	GreyBox.mesh(monster, Vector3(1.15, 0.75, 1.75), Vector3(-1.1, 0.12, 0), stone, 0.05)
	_ball(monster, Vector3(1.5, 0.95, 1.9), Vector3(-1.25, 0.25, 0), stone, 0.05)
	_bone(monster, Vector3(-1.35, 0.4, -0.3), Vector3(-1.6, 6.0, -0.7), 0.48, 0.75, stone, 0.03)
	for i in 3:
		GreyBox.mesh(monster, Vector3(0.7, 0.4, 0.6), Vector3(-1.2 - 0.15 * i, 1.3 + i * 1.2, 0.15 - 0.3 * (i % 2)), stone.darkened(0.1), 0.03).rotation = Vector3(0.3 * i, 0.5, 0.2)
	for i in 4:
		var finger := _joint(monster, Vector3(-0.62, 0.12, (i - 1.5) * 0.45), Vector3(0, -(i - 1.5) * 0.08, -0.12))
		GreyBox.mesh(finger, Vector3(0.62, 0.36, 0.37), Vector3(0.28, 0, 0), stone, 0.05)
		_ball(finger, Vector3(0.42, 0.42, 0.42), Vector3(0.6, 0, 0), stone.darkened(0.08), 0.05)
		var tip := _joint(finger, Vector3(0.6, 0, 0), Vector3(0, 0, -0.85))
		GreyBox.mesh(tip, Vector3(0.56, 0.31, 0.33), Vector3(0.28, 0, 0), stone, 0.05)
		GreyBox.mesh(tip, Vector3(0.2, 0.06, 0.24), Vector3(0.46, 0.15, 0), stone.lightened(0.15), 0.06)
		monster.moves(finger, Vector3(0, 0, 0.16), 3.0, i * 0.5)
	var thumb := _joint(monster, Vector3(-0.95, -0.12, 0.85), Vector3(0, 0.5, -0.7))
	GreyBox.mesh(thumb, Vector3(0.85, 0.36, 0.38), Vector3(0.35, 0, 0), stone, 0.05)
	_broken(monster, Vector3(-1.2, 0.72, 0.5), Vector3(-0.02, 0.35, -0.1), 6)
	return monster


## The shadow of a child, standing up. It has no face. Its feet are at the origin.
static func child_shadow(size := 1.0) -> Node3D:
	var shadow := Node3D.new()
	var ink := Color(0.13, 0.19, 0.38)  # Darker than the light, but clear in the dark.
	var flat := Vector3(1, 1, 0.2)
	_ball(shadow, Vector3(0.26, 0.42, 0.2) * flat, Vector3(0, 0.62, 0), ink)
	_bone(shadow, Vector3(0, 0.36, 0), Vector3(0, 0.62, 0), 0.13, 0.09, ink).scale.z = 0.25
	var head := _ball(shadow, Vector3(0.25, 0.27, 0.2) * flat, Vector3(0, 0.94, 0), ink)
	head.name = "Head"
	for i in 4:  # Untidy hair, so each head has an outline.
		_bone(head, Vector3((i - 1.5) * 0.22, 0.3, 0), Vector3((i - 1.5) * 0.26 + 0.1, 0.56, 0), 0.15, 0.03, ink)
	for side: float in [-1.0, 1.0]:
		var arm := _joint(shadow, Vector3(side * 0.1, 0.77, 0), Vector3(0, 0, side * 0.35))
		arm.name = "ArmL" if side < 0.0 else "ArmR"
		_bone(arm, Vector3.ZERO, Vector3(0, -0.38, 0), 0.035, 0.022, ink)
		_ball(arm, Vector3(0.07, 0.08, 0.04), Vector3(0, -0.4, 0), ink)
		_bone(shadow, Vector3(side * 0.06, 0.42, 0), Vector3(side * 0.09, 0.03, 0), 0.045, 0.03, ink)
		_ball(shadow, Vector3(0.12, 0.06, 0.05), Vector3(side * 0.11, 0.03, 0), ink)
	for part in shadow.find_children("*", "MeshInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.material_override = GreyBox.material(ink)
		part.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.scale = Vector3.ONE * size
	return shadow


## The class skeleton, tall and loose, with wires in his bones.
static func bone_man() -> Node3D:
	var monster := Living.new()
	var bone := Color(0.8, 0.78, 0.68)
	var wire := Color(0.7, 0.35, 0.15)
	var dark := Color(0.02, 0.02, 0.02)
	var head := _joint(monster, Vector3(0.05, 0.88, 0))
	_ball(head, Vector3(0.36, 0.34, 0.3), Vector3(-0.02, 0.04, 0), bone, 0.15)
	_ball(head, Vector3(0.2, 0.2, 0.2), Vector3(0.08, -0.08, 0), bone, 0.15)
	var jaw := _joint(head, Vector3(-0.02, -0.12, 0), Vector3(0, 0, -0.18))
	GreyBox.mesh(jaw, Vector3(0.2, 0.05, 0.17), Vector3(0.11, -0.06, 0), bone, 0.15)
	for i in 6:
		for row in 2:
			GreyBox.mesh(jaw if row else head, Vector3(0.025, 0.04, 0.022), Vector3(0.2 if row else 0.175, -0.02 if row else -0.165, (i - 2.5) * 0.026), Color(0.9, 0.88, 0.78), 0.2)
	monster.moves(jaw, Vector3(0, 0, 0.13), 11.0)
	_ball(head, Vector3(0.04, 0.06, 0.04), Vector3(0.17, -0.045, 0), dark)
	for side: float in [-1.0, 1.0]:
		_ball(head, Vector3(0.09, 0.1, 0.095), Vector3(0.13, 0.03, side * 0.073), dark)
		_ball(head, Vector3.ONE * 0.022, Vector3(0.165, 0.03, side * 0.073), Color(1.0, 0.3, 0.1), 2.5)
	for i in 9:  # The spine.
		_ball(monster, Vector3(0.09, 0.075, 0.1), Vector3(-0.03 + 0.03 * sin(i * 0.5), 0.67 - i * 0.125, 0), bone, 0.1)
	for i in 5:  # Ribs, open at the front.
		for part in 9:
			var a := lerpf(0.45, TAU - 0.45, part / 9.0)
			var b := lerpf(0.45, TAU - 0.45, (part + 1) / 9.0)
			var wide := 0.25 - 0.018 * absf(i - 2)
			var y := 0.5 - i * 0.105
			_bone(monster, Vector3(cos(a) * wide * 0.72 + 0.05, y - 0.05 * cos(a), sin(a) * wide), Vector3(cos(b) * wide * 0.72 + 0.05, y - 0.05 * cos(b), sin(b) * wide), 0.016, 0.016, bone, 0.1)
	_bone(monster, Vector3(0.2, 0.08, 0), Vector3(0.21, 0.5, 0), 0.025, 0.03, bone, 0.1)
	_ball(monster, Vector3(0.2, 0.2, 0.4), Vector3(0, -0.42, 0), bone, 0.1)
	_ball(monster, Vector3(0.22, 0.12, 0.2), Vector3(0.02, -0.36, 0), Color(0.12, 0.11, 0.1))
	for side: float in [-1.0, 1.0]:
		_bone(monster, Vector3(0.1, 0.56, side * 0.03), Vector3(0, 0.58, side * 0.29), 0.02, 0.024, bone, 0.1)
		# The arm turns around his shoulder.
		var arm := _joint(monster, Vector3(0, 0.55, side * 0.31), Vector3(0, 0, 0.25 * side))
		arm.name = "ArmL" if side < 0.0 else "ArmR"
		_ball(arm, Vector3.ONE * 0.09, Vector3.ZERO, bone, 0.1)
		_bone(arm, Vector3.ZERO, Vector3(0.44, -0.03, 0), 0.03, 0.026, bone, 0.1)
		_ball(arm, Vector3.ONE * 0.075, Vector3(0.44, -0.03, 0), bone, 0.1)
		for part: float in [-1.0, 1.0]:
			_bone(arm, Vector3(0.45, -0.03 + part * 0.018, 0), Vector3(0.84, 0.02 + part * 0.014, 0), 0.015, 0.012, bone, 0.1)
		_bone(arm, Vector3(0.02, 0.04, 0), Vector3(0.86, 0.06, 0), 0.006, 0.006, wire, 0.4)
		for finger in 5:
			_bone(arm, Vector3(0.86, 0.02, (finger - 2) * 0.018), Vector3(1.1 - 0.02 * absi(finger - 2), -0.03, (finger - 2) * 0.05), 0.011, 0.007, bone, 0.12)
		var knee := Vector3(0.04, -0.92, side * 0.15)
		_bone(monster, Vector3(0, -0.45, side * 0.13), knee, 0.035, 0.032, bone, 0.1)
		_ball(monster, Vector3.ONE * 0.1, knee, bone, 0.1)
		_bone(monster, knee, Vector3(-0.02, -1.35, side * 0.15), 0.028, 0.022, bone, 0.1)
		_bone(monster, knee + Vector3(0, 0.45, side * 0.05), knee + Vector3(-0.04, -0.4, side * 0.05), 0.006, 0.006, wire, 0.4)
		_ball(monster, Vector3(0.24, 0.06, 0.09), Vector3(0.06, -1.38, side * 0.15), bone, 0.1)
	return monster


## Mr. Kael: tall, a long grey coat, and round glasses that shine white.
## His feet are at the origin, and he looks at us.
static func kael() -> Node3D:
	var man := Node3D.new()
	var coat := Color(0.3, 0.31, 0.35)
	var skin := Color(0.6, 0.52, 0.46)
	var body := _joint(man, Vector3.ZERO, Vector3(0, -PI * 0.5, 0))  # Built along +x, like everybody.
	_bone(body, Vector3(0, 0.22, 0), Vector3(0, 1.3, 0), 0.34, 0.2, coat, 0.07)
	_ball(body, Vector3(0.36, 0.95, 0.62), Vector3(0, 1.5, 0), coat, 0.07)
	for i in 6:  # The coat falls in long folds.
		var angle := 0.6 + (TAU - 1.2) * i / 5.0
		_bone(body, Vector3(cos(angle) * 0.33, 0.22, sin(angle) * 0.33), Vector3(cos(angle) * 0.19, 1.25, sin(angle) * 0.19), 0.03, 0.012, coat.lightened(0.05), 0.07)
	GreyBox.mesh(body, Vector3(0.03, 0.62, 0.13), Vector3(0.175, 1.6, 0), Color(0.62, 0.63, 0.66), 0.08)  # Shirt.
	GreyBox.mesh(body, Vector3(0.03, 0.55, 0.05), Vector3(0.192, 1.57, 0), Color(0.08, 0.08, 0.1))  # A thin black tie.
	GreyBox.mesh(body, Vector3(0.02, 0.95, 0.02), Vector3(0.26, 0.75, 0), Color(0.12, 0.12, 0.14)).rotation.z = 0.13
	for i in 3:
		_ball(body, Vector3.ONE * 0.04, Vector3(0.225 + 0.02 * i, 1.12 - i * 0.2, 0.06), Color(0.09, 0.09, 0.1))
	_bone(body, Vector3(0, 1.88, 0), Vector3(0.01, 2.06, 0), 0.065, 0.058, skin, 0.08)
	var face := Face.make(skin, &"short", Color(0.33, 0.33, 0.33), &"kael")
	face.scale = Vector3(1.15, 1.32, 1.12)  # A long, thin face.
	face.position = Vector3(0.015, 2.17, 0)
	face.moves = 0.3
	body.add_child(face)
	for side: float in [-1.0, 1.0]:
		var collar := GreyBox.mesh(body, Vector3(0.05, 0.3, 0.13), Vector3(0.17, 1.76, side * 0.11), coat.lightened(0.07), 0.07)
		collar.rotation.x = -side * 0.35
		_bone(body, Vector3(0, 1.8, side * 0.27), Vector3(0.02, 1.28, side * 0.35), 0.085, 0.07, coat, 0.06)
		_bone(body, Vector3(0.02, 1.3, side * 0.35), Vector3(0.1, 0.86, side * 0.33), 0.072, 0.068, coat, 0.06)
		_ball(body, Vector3(0.09, 0.15, 0.06), Vector3(0.12, 0.78, side * 0.33), skin, 0.08)
		for finger in 4:
			_bone(body, Vector3(0.1 + finger * 0.018, 0.74, side * 0.33), Vector3(0.11 + finger * 0.022, 0.6, side * 0.33), 0.012, 0.008, skin, 0.08)
		_bone(body, Vector3(0, 0.3, side * 0.11), Vector3(0, 0.08, side * 0.12), 0.07, 0.06, Color(0.1, 0.1, 0.12))
		_ball(body, Vector3(0.3, 0.12, 0.13), Vector3(0.05, 0.06, side * 0.12), Color(0.04, 0.04, 0.045))
	var glasses := glasses_only()
	glasses.name = "Glasses"
	glasses.position = Vector3(0, 2.19, 0.172)
	man.add_child(glasses)
	return man


## Two round lights in the dark. Players may or may not notice them.
static func glasses_only(glow := 2.0) -> Node3D:
	var glasses := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var disc := CylinderMesh.new()
		disc.top_radius = 0.058
		disc.bottom_radius = 0.058
		disc.height = 0.012
		var visual := MeshInstance3D.new()
		visual.mesh = disc
		visual.material_override = GreyBox.material(Color(0.9, 0.95, 1.0), glow)
		visual.rotation.x = PI * 0.5
		visual.position.x = side * 0.068
		glasses.add_child(visual)
	GreyBox.mesh(glasses, Vector3(0.04, 0.01, 0.01), Vector3.ZERO, Color(0.35, 0.36, 0.4))
	return glasses


## A giant with a lantern, a very long coat and heavy shoes. His feet are at the origin.
static func warden() -> Node3D:
	var monster := Living.new()
	var coat := Color(0.18, 0.155, 0.145)
	var skin := Color(0.55, 0.47, 0.42)
	_bone(monster, Vector3(0, 0.95, 0), Vector3(0, 3.4, 0), 0.98, 0.72, coat, 0.06)
	_ball(monster, Vector3(1.6, 2.3, 2.0), Vector3(0, 3.7, 0), coat, 0.06)
	for i in 9:
		var angle := TAU * i / 9.0
		_bone(monster, Vector3(cos(angle) * 0.96, 0.95, sin(angle) * 0.96), Vector3(cos(angle) * 0.72, 3.3, sin(angle) * 0.72), 0.07, 0.03, coat.darkened(0.15), 0.05)
	_bone(monster, Vector3(0, 2.72, 0), Vector3(0, 2.92, 0), 0.84, 0.82, Color(0.09, 0.07, 0.06), 0.05)  # His belt.
	GreyBox.mesh(monster, Vector3(0.08, 0.24, 0.3), Vector3(0.83, 2.82, 0), Color(0.55, 0.45, 0.25), 0.15)
	for i in 5:  # A ring with keys.
		_bone(monster, Vector3(0.62, 2.72, 0.62), Vector3(0.56 + 0.04 * i, 2.3, 0.66), 0.018, 0.026, Color(0.5, 0.42, 0.26), 0.15)
	for i in 3:
		_ball(monster, Vector3.ONE * 0.13, Vector3(0.78, 3.3 + i * 0.35, 0.1), Color(0.55, 0.45, 0.25), 0.15)
	var head := _joint(monster, Vector3(0.12, 5.15, 0))
	_ball(monster, Vector3(1.05, 0.55, 1.2), Vector3(0.02, 4.72, 0), coat.lightened(0.05), 0.06)  # A high collar.
	_ball(head, Vector3(0.86, 0.95, 0.84), Vector3.ZERO, skin, 0.12)
	_ball(head, Vector3(0.7, 0.45, 0.8), Vector3(0.1, -0.27, 0), skin.darkened(0.12), 0.1)
	_ball(head, Vector3(0.3, 0.26, 0.26), Vector3(0.45, -0.02, 0), skin, 0.14)
	for i in 7:  # A thick moustache.
		_bone(head, Vector3(0.44 - 0.015 * absi(i - 3), -0.13, (i - 3) * 0.07), Vector3(0.45 - 0.03 * absi(i - 3), -0.32 - 0.02 * absi(i - 3), (i - 3) * 0.1), 0.05, 0.012, Color(0.2, 0.18, 0.17))
	for side: float in [-1.0, 1.0]:
		_ball(head, Vector3(0.1, 0.09, 0.16), Vector3(0.39, 0.11, side * 0.18), Color(0.04, 0.03, 0.03))
		_ball(head, Vector3.ONE * 0.05, Vector3(0.435, 0.105, side * 0.17), Color(1.0, 0.8, 0.4), 0.9)
		_ball(head, Vector3(0.2, 0.3, 0.12), Vector3(-0.03, 0.0, side * 0.42), skin, 0.1)
	SchoolThings.round_bar(head, Vector3(0, 0.27, 0), Vector3(0, 0.36, 0), 0.62, Color(0.09, 0.085, 0.1), 0.6, 0.05)
	SchoolThings.round_bar(head, Vector3(0, 0.34, 0), Vector3(-0.03, 0.72, 0), 0.44, Color(0.1, 0.09, 0.11), 0.5, 0.05)
	monster.moves(head, Vector3(0, 0.12, 0.04), 1.1)
	for side in 2:
		var foot := _joint(monster, Vector3(0, 0, -0.4 + 0.8 * side))
		foot.name = "Foot%d" % side
		_shoe(foot, 1.02)
		_bone(foot, Vector3(-0.2, 0.7, 0), Vector3(-0.1, 1.3, 0), 0.27, 0.32, coat.darkened(0.3))
	_bone(monster, Vector3(0, 4.35, -0.85), Vector3(0.12, 2.6, -1.05), 0.32, 0.24, coat, 0.06)
	_ball(monster, Vector3(0.38, 0.5, 0.36), Vector3(0.14, 2.4, -1.05), skin, 0.1)
	var arm := _joint(monster, Vector3(0.1, 4.3, 0.75))
	_bone(arm, Vector3.ZERO, Vector3(0.8, -0.5, 0), 0.31, 0.25, coat, 0.06)
	_bone(arm, Vector3(0.8, -0.5, 0), Vector3(1.7, -0.35, -0.2), 0.25, 0.2, coat, 0.06)
	_ball(arm, Vector3(0.36, 0.38, 0.34), Vector3(1.82, -0.36, -0.2), skin, 0.12)
	var lantern := _joint(arm, Vector3(1.82, -0.5, -0.2))
	var iron := Color(0.1, 0.1, 0.11)
	SchoolThings.round_bar(lantern, Vector3(0, -0.42, 0), Vector3(0, -0.18, 0), 0.28, iron, 0.05)
	SchoolThings.round_bar(lantern, Vector3(0, -1.06, 0), Vector3(0, -0.96, 0), 0.29, iron, 0.27)
	_ball(lantern, Vector3(0.38, 0.5, 0.38), Vector3(0, -0.7, 0), Color(1.0, 0.75, 0.3), 2.2)
	for i in 4:
		var angle := TAU * i / 4.0 + 0.6
		_bone(lantern, Vector3(cos(angle) * 0.25, -1.0, sin(angle) * 0.25), Vector3(cos(angle) * 0.25, -0.4, sin(angle) * 0.25), 0.022, 0.022, iron)
	monster.moves(lantern, Vector3(0.12, 0, 0.16), 2.6)
	monster.moves(arm, Vector3(0, 0, 0.03), 1.3)
	return monster


## A school uniform with nobody inside.
static func uniform() -> Node3D:
	var clothes := Living.new()
	var shirt := Color(0.75, 0.76, 0.8)
	_bone(clothes, Vector3(0, 0.72, 0), Vector3(0, 1.3, 0), 0.19, 0.17, shirt, 0.08).scale.x = 1.35
	_ball(clothes, Vector3(0.52, 0.34, 0.3), Vector3(0, 1.33, 0), shirt, 0.08)
	_ball(clothes, Vector3(0.2, 0.06, 0.2), Vector3(0, 1.5, 0), Color(0.05, 0.05, 0.06))  # The empty neck.
	for i in 4:
		_ball(clothes, Vector3.ONE * 0.025, Vector3(0, 0.85 + i * 0.13, 0.175), Color(0.4, 0.4, 0.42))
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(clothes, Vector3(0.12, 0.06, 0.03), Vector3(side * 0.06, 1.46, 0.13), shirt.lightened(0.1), 0.08).rotation.z = side * 0.5
		var arm := _joint(clothes, Vector3(side * 0.23, 1.4, 0), Vector3(0, 0, side * 0.3))
		_bone(arm, Vector3.ZERO, Vector3(0, -0.64, 0), 0.075, 0.085, shirt.darkened(0.06), 0.08)
		clothes.moves(arm, Vector3(0.06, 0, 0.05), 1.3, side)
		_bone(clothes, Vector3(side * 0.1, 0.74, 0), Vector3(side * 0.13, 0.03, 0), 0.115, 0.1, Color(0.18, 0.2, 0.27), 0.06)
	return clothes


## A stone foot as big as a house.
static func stone_foot() -> Node3D:
	var monster := Node3D.new()
	var stone := Color(0.42, 0.41, 0.39)
	_ball(monster, Vector3(3.7, 1.9, 2.7), Vector3(-1.3, 0.15, 0), stone, 0.05)
	GreyBox.mesh(monster, Vector3(3.1, 0.7, 2.5), Vector3(-1.3, -0.2, 0), stone, 0.05)
	_bone(monster, Vector3(-1.9, 0.5, 0), Vector3(-2.0, 7.0, 0), 0.95, 1.35, stone, 0.03)
	for i in 5:
		var big := 1.25 if i == 0 else 1.0 - 0.06 * i
		var toe := Vector3(0.42 - 0.08 * i, -0.2, 1.05 - i * 0.52)
		_ball(monster, Vector3(1.0, 0.75, 0.56) * big, toe, stone, 0.07)
		GreyBox.mesh(monster, Vector3(0.26, 0.07, 0.3) * big, toe + Vector3(0.3, 0.24, 0) * big, stone.lightened(0.14), 0.08).rotation.z = -0.5
	for i in 4:
		GreyBox.mesh(monster, Vector3(1.0, 0.7, 0.9), Vector3(-1.4 - 0.2 * (i % 2), 1.6 + i * 1.2, 0.55 - 0.9 * (i % 2)), stone.darkened(0.1), 0.03).rotation = Vector3(0.3 * i, 0.4, 0.2)
	_broken(monster, Vector3(-0.9, 0.95, 0.6), Vector3(-0.09, 0.45, 0.03), 7)
	return monster


## She looks like his sister. Her smile never changes, and she never blinks.
## Her feet are at the origin, and she looks at us.
static func false_tara() -> Node3D:
	var girl := Node3D.new()
	var tara := Person.tara()
	tara.look = -90.0
	girl.add_child(tara)
	tara.settle()
	tara.head.remove_from_group(&"face_tara")
	tara.head.called(&"false_tara")
	tara.head.stop(&"happy")
	var crack := Node3D.new()  # The doll's face under hers.
	crack.name = "Crack"
	crack.visible = false
	crack.position = Vector3(0, 1.54, 0.16)
	var last := Vector3(-0.09, 0.12, -0.02)
	for point: Vector2 in [Vector2(-0.03, 0.07), Vector2(-0.05, 0.02), Vector2(0.02, -0.02), Vector2(0.01, -0.08), Vector2(0.07, -0.12)]:
		var next := Vector3(point.x, point.y, -0.6 * (point.x * point.x + point.y * point.y))
		_bone(crack, last, next, 0.007, 0.005, Color.BLACK)
		last = next
	_ball(crack, Vector3(0.06, 0.075, 0.03), Vector3(-0.05, 0.02, 0), Color.BLACK)
	girl.add_child(crack)
	return girl
