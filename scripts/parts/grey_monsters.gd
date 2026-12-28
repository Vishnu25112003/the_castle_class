class_name GreyMonsters
## Plain shapes for the eight horror characters. Final ones come in Phase 17.
## Each looks along +x, and its middle is about 1.4 metres above the floor.


## Long grey arms with no body, reaching forward.
static func hands(count: int) -> Node3D:
	var monster := Node3D.new()
	var skin := Color(0.45, 0.46, 0.48)
	for i in count:
		var arm := Node3D.new()
		arm.position = Vector3(-1.2, -0.9 + 2.0 * i / maxf(count - 1, 1), 0.7 * sin(i * 2.3))
		arm.rotation = Vector3(0.0, 0.25 * sin(i * 1.7), 0.22 * cos(i * 2.9))
		GreyBox.mesh(arm, Vector3(2.4, 0.13, 0.13), Vector3(0.6, 0, 0), skin, 0.06)
		for finger in 4:
			var bone := GreyBox.mesh(arm, Vector3(0.36, 0.04, 0.04), Vector3(1.95, (finger - 1.5) * 0.09, 0.0), skin, 0.08)
			bone.rotation.z = (finger - 1.5) * 0.22
		monster.add_child(arm)
	return monster


## Thin black body, four long legs, a smooth white face with no eyes.
static func scratcher(size := 1.0) -> Node3D:
	var monster := Node3D.new()
	var black := Color(0.02, 0.02, 0.025)
	var white := Color(0.9, 0.9, 0.87)
	GreyBox.mesh(monster, Vector3(1.7, 0.5, 0.45), Vector3(-0.8, 0.1, 0), black)
	GreyBox.mesh(monster, Vector3(0.5, 0.95, 0.75), Vector3(0.3, 0.3, 0), white, 0.35)
	GreyBox.mesh(monster, Vector3(0.52, 0.16, 0.7), Vector3(0.31, 0.05, 0), Color(0.05, 0.0, 0.0))
	for i in 4:
		var leg := Node3D.new()
		leg.position = Vector3(-0.1 if i < 2 else -1.5, 0.1, 0.25 if i % 2 else -0.25)
		leg.rotation.z = 0.75 if i < 2 else -0.35
		GreyBox.mesh(leg, Vector3(0.1, 1.5, 0.1), Vector3(0, -0.75, 0), black)
		GreyBox.mesh(leg, Vector3(0.3, 0.08, 0.2), Vector3(0.1, -1.5, 0), white, 0.3)
		monster.add_child(leg)
	monster.scale = Vector3.ONE * size
	return monster


## A grey person in a torn old uniform, with open arms.
static func zombie() -> Node3D:
	var monster := Node3D.new()
	var skin := Color(0.42, 0.44, 0.42)
	var cloth := Color(0.24, 0.26, 0.28)
	GreyBox.mesh(monster, Vector3(0.35, 0.85, 0.6), Vector3(0, -0.1, 0), cloth, 0.05)
	GreyBox.mesh(monster, Vector3(0.36, 0.4, 0.36), Vector3(0.1, 0.55, 0), skin, 0.12)
	GreyBox.mesh(monster, Vector3(0.05, 0.14, 0.2), Vector3(0.29, 0.47, 0), Color(0.03, 0.02, 0.02))
	for side: float in [-1.0, 1.0]:
		var arm := GreyBox.mesh(monster, Vector3(0.95, 0.13, 0.13), Vector3(0.5, 0.2, side * 0.38), skin, 0.1)
		arm.rotation.z = 0.2 * side
		GreyBox.mesh(monster, Vector3(0.18, 0.85, 0.18), Vector3(-0.05, -0.95, side * 0.16), cloth, 0.03)
	return monster


## As big as a car, with eight red eyes and hairy legs.
static func spider() -> Node3D:
	var monster := Node3D.new()
	var black := Color(0.03, 0.025, 0.03)
	GreyBox.mesh(monster, Vector3(1.3, 0.8, 1.0), Vector3(-1.0, 0.15, 0), black)
	GreyBox.mesh(monster, Vector3(0.7, 0.6, 0.7), Vector3(0, 0, 0), Color(0.05, 0.04, 0.045))
	for i in 8:
		GreyBox.mesh(monster, Vector3.ONE * (0.12 if i < 4 else 0.07),
				Vector3(0.36, 0.16 - 0.2 * (i / 4), (i % 4 - 1.5) * 0.17), Color(1.0, 0.06, 0.03), 3.0)
		var leg := Node3D.new()
		leg.position = Vector3(0.2 - 0.35 * (i / 2), 0.1, 0.35 if i % 2 else -0.35)
		leg.rotation.z = 0.9 - 0.45 * (i / 2)
		GreyBox.mesh(leg, Vector3(0.09, 1.5, 0.09), Vector3(0, 0.6, 0), black)
		GreyBox.mesh(leg, Vector3(1.0, 0.08, 0.08), Vector3(0.45, 1.3, 0), black)
		monster.add_child(leg)
	return monster


## Two giant shoes and legs that disappear into the dark. Nobody sees who wears them.
static func shoes() -> Node3D:
	var monster := Node3D.new()
	for side in 2:
		var foot := Node3D.new()
		foot.name = "Foot%d" % side
		foot.position = Vector3(1.4 * side, 0, -0.7 + 1.0 * side)
		GreyBox.mesh(foot, Vector3(3.0, 1.0, 1.1), Vector3(0.5, 0.5, 0), Color(0.1, 0.07, 0.05), 0.12)
		GreyBox.mesh(foot, Vector3(3.2, 0.16, 1.2), Vector3(0.5, 0.08, 0), Color(0.2, 0.16, 0.12), 0.1)
		GreyBox.mesh(foot, Vector3(1.2, 9.0, 1.0), Vector3(-0.4, 5.4, 0), Color(0.05, 0.05, 0.06))
		monster.add_child(foot)
	return monster


## A very tall woman. Skin like old paper, huge ears, a calm face. Her feet are at the origin.
static func librarian() -> Node3D:
	var monster := Node3D.new()
	var paper := Color(0.72, 0.68, 0.56)
	var dress := Color(0.16, 0.14, 0.17)
	GreyBox.mesh(monster, Vector3(0.7, 2.3, 0.7), Vector3(0, 1.15, 0), dress, 0.04)
	GreyBox.mesh(monster, Vector3(0.5, 0.6, 0.5), Vector3(0, 2.5, 0), dress, 0.04)
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.05, 3.15, 0)
	GreyBox.mesh(head, Vector3(0.42, 0.6, 0.4), Vector3.ZERO, paper, 0.12)
	GreyBox.mesh(head, Vector3(0.36, 0.2, 0.42), Vector3(-0.08, 0.36, 0), Color(0.3, 0.3, 0.3))
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(head, Vector3(0.12, 0.62, 0.42), Vector3(0, 0.05, side * 0.38), paper, 0.12)
		GreyBox.mesh(head, Vector3(0.03, 0.03, 0.09), Vector3(0.22, 0.07, side * 0.1), Color(0.05, 0.05, 0.05))
		GreyBox.mesh(monster, Vector3(0.14, 1.5, 0.14), Vector3(0.1, 1.85, side * 0.42), paper, 0.06)
	monster.add_child(head)
	return monster


## A child-sized doll with a cracked face and one missing eye.
static func doll() -> Node3D:
	var monster := Node3D.new()
	var china := Color(0.88, 0.82, 0.76)
	GreyBox.mesh(monster, Vector3(0.3, 0.55, 0.45), Vector3(0, -0.35, 0), Color(0.4, 0.16, 0.2), 0.05)
	GreyBox.mesh(monster, Vector3(0.6, 0.65, 0.6), Vector3(0.05, 0.25, 0), china, 0.2)
	GreyBox.mesh(monster, Vector3(0.62, 0.2, 0.66), Vector3(-0.03, 0.55, 0), Color(0.25, 0.12, 0.06))
	GreyBox.mesh(monster, Vector3(0.03, 0.13, 0.13), Vector3(0.36, 0.3, -0.14), Color(0.02, 0.02, 0.02))
	GreyBox.mesh(monster, Vector3(0.03, 0.1, 0.1), Vector3(0.36, 0.3, 0.14), Color(0.2, 0.5, 0.8), 0.6)
	var crack := GreyBox.mesh(monster, Vector3(0.03, 0.5, 0.03), Vector3(0.36, 0.25, 0.03), Color(0.1, 0.05, 0.05))
	crack.rotation.x = 0.5
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(monster, Vector3(0.65, 0.11, 0.11), Vector3(0.35, -0.2, side * 0.28), china, 0.15)
		GreyBox.mesh(monster, Vector3(0.12, 0.5, 0.12), Vector3(0, -0.85, side * 0.12), china, 0.1)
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
	var monster := Node3D.new()
	var pale := Color(0.78, 0.86, 0.92)
	GreyBox.mesh(monster, Vector3(0.35, 1.2, 0.55), Vector3(0, -0.35, 0), pale, 0.25)
	GreyBox.mesh(monster, Vector3(0.36, 0.45, 0.36), Vector3(0.08, 0.5, 0), pale, 0.4)
	GreyBox.mesh(monster, Vector3(0.05, 0.2, 0.16), Vector3(0.27, 0.4, 0), Color(0.02, 0.02, 0.03))
	GreyBox.mesh(monster, Vector3(0.4, 0.14, 0.44), Vector3(0.03, 0.75, 0), Color(0.03, 0.04, 0.05))
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(monster, Vector3(0.34, 1.1, 0.1), Vector3(0, 0.2, side * 0.24), Color(0.03, 0.04, 0.05))
		var arm := GreyBox.mesh(monster, Vector3(0.9, 0.1, 0.1), Vector3(0.5, 0.05, side * 0.32), pale, 0.25)
		arm.rotation.z = 0.15 * side
	return monster


## A giant with one big eye. His neck is a clock. The eye is at the origin.
static func watcher() -> Node3D:
	var monster := Node3D.new()
	var skin := Color(0.3, 0.32, 0.36)
	var head := Node3D.new()
	head.name = "Head"
	GreyBox.mesh(head, Vector3(3.0, 3.0, 3.0), Vector3(1.6, 0.2, 0), skin, 0.03)
	GreyBox.mesh(head, Vector3(0.12, 1.5, 1.7), Vector3(0.05, 0, 0), Color(0.95, 0.95, 0.9), 1.6)
	GreyBox.mesh(head, Vector3(0.14, 0.6, 0.6), Vector3(0.0, 0, 0), Color(0.02, 0.02, 0.04))
	monster.add_child(head)
	GreyBox.mesh(monster, Vector3(1.3, 1.3, 1.3), Vector3(1.6, -1.9, 0), Color(0.65, 0.6, 0.45), 0.15)
	GreyBox.mesh(monster, Vector3(4.0, 3.4, 4.4), Vector3(2.0, -4.1, 0), Color(0.12, 0.13, 0.17), 0.02)
	return monster


## Only a hand, as big as a bus. We never see all of the Stone Giant.
static func stone_hand() -> Node3D:
	var monster := Node3D.new()
	var stone := Color(0.4, 0.39, 0.37)
	# Far enough from the origin that Aran is never hidden behind it.
	GreyBox.mesh(monster, Vector3(1.1, 0.9, 1.7), Vector3(-1.1, 0.1, 0), stone, 0.05)
	GreyBox.mesh(monster, Vector3(0.9, 5.0, 1.1), Vector3(-1.4, 2.8, -0.5), stone, 0.03)
	for i in 4:
		var finger := GreyBox.mesh(monster, Vector3(1.0, 0.32, 0.34), Vector3(-0.3, -0.25, (i - 1.5) * 0.46), stone, 0.05)
		finger.rotation.z = -0.55
	return monster


## The shadow of a child, standing up. It has no face. Its feet are at the origin.
static func child_shadow(size := 1.0) -> Node3D:
	var shadow := Node3D.new()
	var ink := Color(0.13, 0.19, 0.38)  # Darker than the light, but clear in the dark.
	GreyBox.mesh(shadow, Vector3(0.26, 0.4, 0.05), Vector3(0, 0.6, 0), ink)
	var head := GreyBox.mesh(shadow, Vector3(0.24, 0.25, 0.05), Vector3(0, 0.94, 0), ink)
	head.name = "Head"
	for side: float in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.name = "ArmL" if side < 0.0 else "ArmR"
		arm.position = Vector3(side * 0.16, 0.76, 0)
		GreyBox.mesh(arm, Vector3(0.07, 0.36, 0.05), Vector3(0, -0.17, 0), ink)
		arm.rotation.z = side * 0.35
		shadow.add_child(arm)
		GreyBox.mesh(shadow, Vector3(0.09, 0.42, 0.05), Vector3(side * 0.08, 0.2, 0), ink)
	for part in shadow.find_children("*", "MeshInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.scale = Vector3.ONE * size
	return shadow


## The class skeleton, tall and loose.
static func bone_man() -> Node3D:
	var monster := Node3D.new()
	var bone := Color(0.8, 0.78, 0.68)
	GreyBox.mesh(monster, Vector3(0.34, 0.38, 0.32), Vector3(0.05, 0.85, 0), bone, 0.15)
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(monster, Vector3(0.06, 0.1, 0.09), Vector3(0.22, 0.88, side * 0.08), Color(0.02, 0.02, 0.02))
		var arm := GreyBox.mesh(monster, Vector3(1.0, 0.07, 0.07), Vector3(0.45, 0.4, side * 0.36), bone, 0.1)
		arm.rotation.z = 0.25 * side
		arm.name = "ArmL" if side < 0.0 else "ArmR"
		GreyBox.mesh(monster, Vector3(0.08, 1.1, 0.08), Vector3(0, -0.95, side * 0.16), bone, 0.1)
	GreyBox.mesh(monster, Vector3(0.08, 1.1, 0.08), Vector3(0, 0.15, 0), bone, 0.1)
	for i in 4:
		GreyBox.mesh(monster, Vector3(0.3, 0.05, 0.56 - i * 0.05), Vector3(0.05, 0.5 - i * 0.16, 0), bone, 0.1)
	GreyBox.mesh(monster, Vector3(0.24, 0.12, 0.42), Vector3(0, -0.38, 0), bone, 0.1)
	return monster


## Mr. Kael: tall, a long grey coat, and round glasses that shine white.
## His feet are at the origin, and he looks at us.
static func kael() -> Node3D:
	var man := Node3D.new()
	var coat := Color(0.3, 0.31, 0.35)
	GreyBox.mesh(man, Vector3(0.62, 1.75, 0.4), Vector3(0, 1.05, 0), coat, 0.08)
	GreyBox.mesh(man, Vector3(0.3, 0.38, 0.3), Vector3(0, 2.15, 0), Color(0.6, 0.52, 0.46), 0.12)
	GreyBox.mesh(man, Vector3(0.33, 0.1, 0.33), Vector3(0, 2.36, 0), Color(0.3, 0.3, 0.3), 0.05)
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(man, Vector3(0.16, 1.1, 0.2), Vector3(side * 0.4, 1.35, 0), coat, 0.06)
		GreyBox.mesh(man, Vector3(0.14, 0.2, 0.2), Vector3(side * 0.14, 0.1, 0.02), Color(0.05, 0.05, 0.05))
	var glasses := glasses_only()
	glasses.name = "Glasses"
	glasses.position = Vector3(0, 2.18, 0.17)
	man.add_child(glasses)
	return man


## Two round lights in the dark. Players may or may not notice them.
static func glasses_only(glow := 2.0) -> Node3D:
	var glasses := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var disc := CylinderMesh.new()
		disc.top_radius = 0.065
		disc.bottom_radius = 0.065
		disc.height = 0.02
		var visual := MeshInstance3D.new()
		visual.mesh = disc
		visual.material_override = GreyBox.material(Color(0.9, 0.95, 1.0), glow)
		visual.rotation.x = PI * 0.5
		visual.position.x = side * 0.085
		glasses.add_child(visual)
	return glasses


## A giant with a lantern, a very long coat and heavy shoes. His feet are at the origin.
static func warden() -> Node3D:
	var monster := Node3D.new()
	var coat := Color(0.17, 0.15, 0.14)
	GreyBox.mesh(monster, Vector3(1.5, 3.9, 1.3), Vector3(0, 2.75, 0), coat, 0.06)
	GreyBox.mesh(monster, Vector3(0.95, 0.95, 0.9), Vector3(0.1, 5.2, 0), Color(0.55, 0.47, 0.42), 0.12)
	GreyBox.mesh(monster, Vector3(0.05, 0.1, 0.55), Vector3(0.59, 5.3, 0), Color(0.05, 0.04, 0.04))
	GreyBox.mesh(monster, Vector3(1.15, 0.3, 1.1), Vector3(0.05, 5.75, 0), Color(0.1, 0.09, 0.1), 0.05)
	for side in 2:
		var foot := Node3D.new()
		foot.name = "Foot%d" % side
		foot.position = Vector3(0, 0, -0.4 + 0.8 * side)
		GreyBox.mesh(foot, Vector3(1.6, 0.55, 0.62), Vector3(0.25, 0.28, 0), Color(0.12, 0.08, 0.06), 0.12)
		GreyBox.mesh(foot, Vector3(0.6, 0.9, 0.5), Vector3(-0.2, 0.9, 0), coat)
		monster.add_child(foot)
	var arm := GreyBox.mesh(monster, Vector3(1.5, 0.4, 0.4), Vector3(1.1, 3.9, 0.5), coat, 0.06)
	arm.rotation.z = -0.25
	GreyBox.mesh(monster, Vector3(0.5, 0.7, 0.5), Vector3(1.9, 3.1, 0.5), Color(1.0, 0.75, 0.3), 2.2)
	return monster


## A school uniform with nobody inside.
static func uniform() -> Node3D:
	var clothes := Node3D.new()
	GreyBox.mesh(clothes, Vector3(0.5, 0.8, 0.3), Vector3(0, 1.1, 0), Color(0.75, 0.76, 0.8), 0.08)
	for side: float in [-1.0, 1.0]:
		var arm := GreyBox.mesh(clothes, Vector3(0.16, 0.7, 0.18), Vector3(side * 0.36, 1.1, 0), Color(0.7, 0.71, 0.76), 0.08)
		arm.rotation.z = side * 0.3
		GreyBox.mesh(clothes, Vector3(0.2, 0.7, 0.22), Vector3(side * 0.13, 0.35, 0), Color(0.18, 0.2, 0.27), 0.06)
	return clothes


## A stone foot as big as a house.
static func stone_foot() -> Node3D:
	var monster := Node3D.new()
	var stone := Color(0.4, 0.39, 0.37)
	GreyBox.mesh(monster, Vector3(3.2, 1.3, 2.6), Vector3(-1.3, 0.1, 0), stone, 0.05)
	GreyBox.mesh(monster, Vector3(1.9, 6.0, 2.0), Vector3(-1.9, 3.6, 0), stone, 0.03)
	for i in 4:
		GreyBox.mesh(monster, Vector3(0.6, 0.8, 0.55), Vector3(0.45, -0.15, (i - 1.5) * 0.62), stone, 0.07)
	return monster


## She looks like his sister. Her smile never changes. Her feet are at the origin.
static func false_tara() -> Node3D:
	var girl := Node3D.new()
	var skin := Color(0.66, 0.5, 0.4)
	GreyBox.mesh(girl, Vector3(0.42, 0.75, 0.3), Vector3(0, 0.95, 0), Color(0.75, 0.5, 0.2), 0.1)
	GreyBox.mesh(girl, Vector3(0.36, 0.38, 0.32), Vector3(0, 1.55, 0), skin, 0.12)
	GreyBox.mesh(girl, Vector3(0.42, 0.3, 0.2), Vector3(0, 1.66, -0.12), Color(0.1, 0.07, 0.06))
	GreyBox.mesh(girl, Vector3(0.2, 0.035, 0.02), Vector3(0, 1.44, 0.165), Color(0.95, 0.95, 0.9), 0.5)
	for side: float in [-1.0, 1.0]:
		GreyBox.mesh(girl, Vector3(0.055, 0.075, 0.02), Vector3(side * 0.08, 1.58, 0.165), Color(0.03, 0.03, 0.03))
		GreyBox.mesh(girl, Vector3(0.11, 0.6, 0.12), Vector3(side * 0.28, 0.98, 0), skin, 0.08)
		GreyBox.mesh(girl, Vector3(0.14, 0.58, 0.14), Vector3(side * 0.1, 0.29, 0), Color(0.2, 0.2, 0.3))
	var crack := GreyBox.mesh(girl, Vector3(0.03, 0.42, 0.02), Vector3(0.02, 1.55, 0.175), Color(0, 0, 0))
	crack.rotation.z = 0.35
	crack.name = "Crack"
	crack.visible = false
	return girl
