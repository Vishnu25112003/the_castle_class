class_name PlayerModel
extends Node3D
## Aran: a handmade doll with a red scarf over his mouth. His body shows what he feels.
## The parts come from art_source/character_3d/make_aran.py.

## Aran is on his own picture layer.
const LAYER := 2
const PUPPET := preload("res://characters/aran.glb")
const TAIL := preload("res://shaders/scarf_tail.gdshader")
## Where the joints are. The same numbers are in make_aran.py.
const HIP := 0.64
const KNEE := 0.245
const ANKLE := 0.10
const SHIN := HIP - KNEE - ANKLE
const SHOULDER := 0.36
const ELBOW := 0.19
const HEAD := 0.715
## How far his arms are from the middle, and how much they stand away from his wide shirt.
const ARM_SIDE := 0.122
const ARM_AWAY := 0.3

var _upper := Node3D.new()
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _elbows: Array[Node3D] = []
var _knees: Array[Node3D] = []
var _feet: Array[Node3D] = []
var _open_hand: Node3D
var _grip: Node3D
var _scarf := Node3D.new()
var _walk := 0.0
var _fall := 0.0
## 1 when he comes down from a jump, then quickly 0: his knees take the weight.
var _land := 0.0
## How high his hips are above his ankles, and 1 while his feet stand on the floor.
var _hips := HIP - ANKLE
var _plant := 0.0
var _tilt := 0.0
var _breath := 0.0
var _in_dark := false
var _afraid := false
var _wind := 0.0
var _torch: Node3D
var _tails: Array[ShaderMaterial] = []
var _look_time := 3.0
var _back := 0.0
## For story scenes: &"lie", &"kneel" (holding his head), &"care" (kneeling, something small in his hands),
## &"look" (at his hands), &"face" (touches his own face), &"bed" (touches the bed), &"write", or empty.
var act := &""
var face: Face
## Story scenes can choose his feeling. Empty: his face follows what happens.
var feeling := &""
## Story scenes: 1 turns him to us.
var to_us := 0.0
## Story scenes that move him themselves: how fast his legs walk.
var pretend := 0.0
## He sits while he does something with his hands.
var seated := false
## How high the place is that he sits on, from his feet.
var seat := 0.43
## Keeps him visible in full darkness.
var glow := OmniLight3D.new()


func _ready() -> void:
	# A weak cool light that never goes out, so Aran and the floor in front of
	# him are visible in full darkness, even with the torch off.
	glow.light_color = Color(0.55, 0.68, 1.0)
	glow.light_energy = 0.9
	glow.omni_range = 3.0
	glow.position = Vector3(0.0, 1.5, 0.9)
	add_child(glow)

	var parts: Node3D = PUPPET.instantiate()
	add_child(_upper)
	_upper.position.y = HIP
	_take(parts, "Body", _upper, Vector3(0, HIP, 0))
	_take(parts, "ScarfWrap", _upper, Vector3(0, HIP, 0))
	var knot := Vector3(-0.142, 0.375, 0)
	_scarf.position = knot
	_upper.add_child(_scarf)
	for each: String in ["ScarfTailA", "ScarfTailB"]:
		_soft(_take(parts, each, _scarf, knot + Vector3(0, HIP, 0)))
	var head := Vector3(0, HEAD, 0)
	face = DollFace.of(_take(parts, "Head", null), _take(parts, "Hair", null), _take(parts, "EyeL", null), _take(parts, "EyeR", null), head + Vector3(0, HIP, 0))
	face.position = head
	_upper.add_child(face)
	for side: float in [-1.0, 1.0]:  # First the arm far from us when he walks to the right.
		var tag := "L" if side < 0.0 else "R"
		_legs.append(_pivot(self, Vector3(0, HIP, side * 0.086)))
		_take(parts, "LegUp" + tag, _legs[-1], _legs[-1].position)
		_knees.append(_pivot(_legs[-1], Vector3(0, -KNEE, 0)))
		_take(parts, "LegLow" + tag, _knees[-1], _legs[-1].position - Vector3(0, KNEE, 0))
		_feet.append(_pivot(_knees[-1], Vector3(0, -SHIN, 0)))
		_take(parts, "Shoe" + tag, _feet[-1], Vector3(0, ANKLE, side * 0.086))
		_arms.append(_pivot(_upper, Vector3(0, SHOULDER, side * ARM_SIDE)))
		var shoulder := _arms[-1].position + Vector3(0, HIP, 0)
		_take(parts, "ArmUp" + tag, _arms[-1], shoulder)
		_elbows.append(_pivot(_arms[-1], Vector3(0, -ELBOW, 0)))
		var elbow := shoulder - Vector3(0, ELBOW, 0)
		_take(parts, "ArmLow" + tag, _elbows[-1], elbow)
		var hand := _take(parts, "Hand" + tag, _elbows[-1], elbow)
		if tag == "R":
			_open_hand = hand
			_grip = _take(parts, "HandRGrip", _elbows[-1], elbow)
			_torch = _take(parts, "Torch", _elbows[-1], elbow)
	parts.free()
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		part.layers = LAYER


func _pivot(parent: Node3D, place: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = place
	parent.add_child(pivot)
	return pivot


## Moves one part of the puppet to its joint. `joint` is where that joint stands in the whole puppet.
func _take(parts: Node3D, part_name: String, parent: Node3D, joint := Vector3.ZERO) -> MeshInstance3D:
	var part: MeshInstance3D = parts.get_node(part_name)
	part.owner = null
	parts.remove_child(part)
	part.position -= joint
	if parent:
		parent.add_child(part)
	for i in part.mesh.get_surface_count():  # A little light of his own, so he can be seen in the dark.
		var look: StandardMaterial3D = part.mesh.surface_get_material(i)
		if look.albedo_texture and not look.emission_enabled:
			look.emission_enabled = true
			look.emission = Color.WHITE
			look.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			look.emission_texture = look.albedo_texture
			look.emission_energy_multiplier = 0.14
	return part


## The ends of the scarf move like cloth.
func _soft(part: MeshInstance3D) -> void:
	var old: StandardMaterial3D = part.mesh.surface_get_material(0)
	var look := ShaderMaterial.new()
	look.shader = TAIL
	look.set_shader_parameter("picture", old.albedo_texture)
	look.set_shader_parameter("bumps", old.normal_texture)
	look.set_shader_parameter("late", _tails.size() * 1.3)
	part.material_override = look
	_tails.append(look)


## An arm that can bend. Returns the elbow. Plus bends the hand forward and up.
static func arm(shoulder: Node3D, length: float, thick: float, sleeve: Color, skin: Color, light := 0.0) -> Node3D:
	var half := length * 0.5
	Face.ball(shoulder, Vector3.ONE * thick * 2.1, Vector3.ZERO, sleeve, light)
	SchoolThings.round_bar(shoulder, Vector3(0, -half, 0), Vector3.ZERO, thick * 0.86, sleeve, thick * 1.05, light)
	var elbow := Node3D.new()
	elbow.position.y = -half
	shoulder.add_child(elbow)
	Face.ball(elbow, Vector3.ONE * thick * 1.72, Vector3.ZERO, sleeve, light)
	SchoolThings.round_bar(elbow, Vector3(0, -half + 0.05, 0), Vector3.ZERO, thick * 0.7, sleeve, thick * 0.86, light)
	Face.ball(elbow, Vector3(0.075, 0.1, 0.055), Vector3(0, -half + 0.02, 0), skin)
	return elbow


func pose(player: Player, delta: float) -> void:
	var flat := Vector3(player.velocity.x, 0.0, player.velocity.z)
	var speed := flat.length()
	var turn := 0.0 if player.facing > 0.0 else PI
	if player.state == Player.State.NORMAL and absf(flat.z) > absf(flat.x) and speed > 0.4:
		turn = signf(-flat.z) * PI * 0.5
	elif player.state == Player.State.CLIMB:
		turn = PI * 0.5
	else:  # A little toward us, so we see his face.
		turn = -0.42 if player.facing > 0.0 else PI + 0.42
	if act == &"write":  # To the wall, but we still see a part of his face.
		turn = PI * 0.5 - 0.6
	var shown := 0.0  # Near scenes show his face, and not only one ear.
	if Game.chapter and not act in [&"sleep", &"lie", &"write"]:
		shown = 0.5 * Game.chapter.camera.face_part()
	turn = lerp_angle(turn, -PI * 0.5, maxf(to_us, shown))
	rotation.y = lerp_angle(rotation.y, turn, 1.0 - exp((-16.0 if to_us == 0.0 and shown == 0.0 else -5.0) * delta))

	speed = maxf(speed, pretend)
	# How fast his legs turn for each metre, and the part of the time that each foot is on the floor.
	var running := clampf(inverse_lerp(Player.WALK_SPEED, Player.RUN_SPEED, speed), 0.0, 1.0)
	var pace := 7.0 if player.crouching else lerpf(4.9, 3.6, running)
	var down := 0.5 if player.crouching else lerpf(0.4, 0.3, running)
	var along := flat.normalized().dot(global_basis.x.normalized()) if flat.length() > 0.1 else 1.0
	_walk += speed * delta * pace * (-1.0 if player.state == Player.State.PUSH and along < 0.0 else 1.0)
	var stride := clampf(speed / Player.RUN_SPEED, 0.0, 1.0) * 0.85
	var swing := cos(_walk) * stride
	# His back is bent at first. The more he remembers, the straighter he stands.
	var brave := clampf(float(Game.now.get("memory", 0.0)) / 100.0, 0.0, 1.0)
	var lean := -0.17 + 0.15 * brave - 0.16 * stride
	_torch.visible = act == &"" and not seated and player.abilities[&"torch"] and not player.hands_busy()
	_grip.visible = _torch.visible
	_open_hand.visible = not _torch.visible
	var arms := Vector2(-swing, swing)
	var bend := Vector2.ONE * (0.12 + 0.9 * stride)
	var legs := Vector2.ZERO
	var knees := Vector2.ZERO
	var hop := 0.0
	var squash := 1.0
	match player.state:
		Player.State.JUMP_BACK:
			var part := clampf(player.state_time() / Player.JUMP_BACK_TIME, 0.0, 1.0)
			hop = sin(part * PI) * 0.22
			lean = 0.3
			arms = Vector2(1.4, 1.7)
			legs = Vector2(0.6, 0.2)
			knees = Vector2(-0.5, -0.9)
		Player.State.LEDGE:
			arms = Vector2(2.4, 2.4)
		Player.State.CLIMB:
			var pull := sin(player.global_position.y * 5.0) * 0.4
			arms = Vector2(2.6 + pull, 2.6 - pull)
			legs = Vector2(0.9 + pull, 0.9 - pull)
			knees = Vector2(-1.3 - pull, -1.3 + pull)
			lean = 0.0
		Player.State.SWING:
			arms = Vector2(3.0, 3.0)
			lean = 0.0
			legs = Vector2(0.4, 0.1)
			knees = Vector2(-0.9, -0.5)
		Player.State.HELD:
			arms = Vector2(2.7, 2.7) if not player.hidden else Vector2(0.4, 0.4)
		Player.State.PUSH:
			arms = Vector2(1.4, 1.4)
			lean = -0.35
		_:
			if not player.is_on_floor():
				var up := clampf(player.velocity.y / 7.5, -1.0, 1.0) * 0.5 + 0.5  # 1 when he leaves the floor, 0 when he falls.
				legs = Vector2(0.3, 0.1).lerp(Vector2(1.2, -0.3), up)
				knees = Vector2(-0.45, -0.3).lerp(Vector2(-1.5, -0.9), up)
				arms = Vector2(1.7, 1.4).lerp(Vector2(0.4, -0.3), up)
			elif player.carried:
				arms = Vector2(1.3, 1.3)
			else:
				if _afraid:  # One hand holds his scarf.
					arms.x = 0.9
					bend.x = 2.2
				if _torch.visible:
					arms.y = 0.45 + 0.25 * swing
					bend.y = 1.05
	if player.state in [Player.State.LEDGE, Player.State.CLIMB, Player.State.SWING, Player.State.HELD, Player.State.PUSH] or player.carried:
		bend = Vector2.ZERO
	if player.crouching:
		squash = 0.86
		lean = -0.62
	var tilt := 0.0
	var no := 0.0
	match act:
		&"sleep":  # On his back.
			tilt = PI * 0.5
			hop = 0.12
			lean = 0.0
		&"chair":
			legs = Vector2(1.5, 1.5)
			knees = Vector2(-1.5, -1.5)
			arms = Vector2(0.9, 0.9)
			lean = 0.12
			hop = seat - HIP
		&"remote":
			legs = Vector2(1.5, 1.5)
			knees = Vector2(-1.5, -1.5)
			arms = Vector2(0.9, 1.5)
			bend = Vector2(0.4, 0.1)
			lean = 0.12
			hop = seat - HIP
		&"sun":  # His face to the sky.
			arms = Vector2(-0.35, -0.35)
			lean = 0.2
		&"write":  # His hand makes the letters.
			var now := Time.get_ticks_msec() * 0.001
			bend = Vector2(0.1, 0.0)
			arms = Vector2(0.1, 1.75 + 0.2 * sin(now * 13.0) + 0.12 * sin(now * 4.3))
			lean = -0.12
		&"reach":
			arms = Vector2(0.1, 1.6)
			bend = Vector2(0.1, 0.0)
		&"no":  # Hands in his hair. He shakes his head.
			arms = Vector2(2.35, 2.35)
			bend = Vector2(1.5, 1.5)
			lean = -0.2
			no = 0.4 * sin(Time.get_ticks_msec() * 0.011)
		&"lie":
			tilt = -PI * 0.5
			hop = 0.12
		&"kneel":
			squash = 0.92
			hop = -0.36
			legs = Vector2(2.06, 2.06)
			knees = Vector2(-2.06, -2.06)
			lean = -0.5
			arms = Vector2(2.3, 2.3)
			bend = Vector2(1.5, 1.5)
		&"care":
			squash = 0.92
			hop = -0.36
			legs = Vector2(2.06, 2.06)
			knees = Vector2(-2.06, -2.06)
			lean = -0.4
			arms = Vector2(0.75, 0.7)
			bend = Vector2(1.6, 1.5 + 0.2 * sin(Time.get_ticks_msec() * 0.004))
		&"face":  # As if it is new to him.
			arms = Vector2(1.6, 1.6 + 0.08 * sin(Time.get_ticks_msec() * 0.003))
			bend = Vector2(1.65, 1.65)
			lean = -0.1
		&"bed":
			arms = Vector2(-0.5, 0.35 + 0.2 * sin(Time.get_ticks_msec() * 0.004))
			bend = Vector2(0.1, 0.1)
		&"stand":  # Standing in a boat, with no hands up.
			arms = Vector2(0.5, 0.3)
		&"sit":
			hop = -0.44
			legs = Vector2(2.5, 2.5)
			knees = Vector2(-2.5, -2.5)
			arms = Vector2(0.7, 0.7)
			bend = Vector2(0.6, 0.6)
		&"hush":  # Both hands over his mouth.
			arms = Vector2(1.25, 1.25)
			bend = Vector2(1.75, 1.75)
			lean = 0.12
		&"look":
			arms = Vector2(0.8, 0.7)
			bend = Vector2(1.75, 1.65)
			lean = -0.3
	if seated:
		legs = Vector2(1.5, 1.5)
		knees = Vector2(-1.5, -1.5)
		hop = seat - HIP
	_tilt = lerpf(_tilt, tilt, 1.0 - exp(-5.0 * delta))
	rotation.z = _tilt
	if player.shaking > 0.0:  # Fast breath and shaking hands.
		_breath += delta
		var fear := minf(player.shaking / 3.0, 1.0)
		lean -= (0.06 + 0.05 * sin(_breath * 15.0)) * fear
		arms += Vector2(sin(_breath * 61.0), sin(_breath * 53.0)) * 0.14 * fear
	_feel(player)
	_scarf.rotation.z = lerpf(_scarf.rotation.z, -clampf(speed * 0.17, 0.0, 0.8) - 0.05 * sin(_walk * 0.9), 1.0 - exp(-5.0 * delta))
	_scarf.rotation.x = 0.08 * sin(_walk * 0.7)
	_wind = lerpf(_wind, clampf(speed / Player.RUN_SPEED, 0.0, 1.0), 1.0 - exp(-4.0 * delta))
	for tail in _tails:
		tail.set_shader_parameter("wind", _wind)
	var ease_in := 1.0 - exp(-22.0 * delta)
	_habits(player, speed, brave, delta)
	var walks := legs == Vector2.ZERO and tilt == 0.0 and (player.is_on_floor() or pretend > 0.0)  # No pose has taken his legs.
	if player.is_on_floor() and _fall < -4.0:
		_land = 1.0
	_fall = 0.0 if player.is_on_floor() else player.velocity.y
	_land = move_toward(_land, 0.0, 5.0 * delta)
	_plant = move_toward(_plant, 1.0 if walks else 0.0, (30.0 if _land > 0.0 else 8.0) * delta)
	scale.y = lerpf(scale.y, squash, ease_in)
	_upper.rotation.z = lerpf(_upper.rotation.z, lean, ease_in)
	_upper.rotation.y = no
	var open := down * PI / pace / maxf(absf(along), 0.5) * clampf(speed, 0.0, 1.0)
	var lift := (0.07 if player.crouching else lerpf(0.12, 0.16, running)) * clampf(speed, 0.0, 1.0)
	_hips = lerpf(_hips, 0.18 if player.crouching else sqrt(pow(KNEE + SHIN - 0.003, 2.0) - open * open) - 0.1 * _land, ease_in)
	var leg_ease := lerpf(ease_in, 1.0, _plant)
	var feet := Vector2.ZERO
	if walks:
		for i in 2:
			var step := _step(_walk + i * PI, down, open, lift)
			legs[i] = step.x
			knees[i] = step.y
			feet[i] = step.z
		hop = (_hips + ANKLE - HIP) * scale.y
	elif not player.is_on_floor():  # Level shoes, ready for the floor.
		feet = -(legs + knees)
	for i in 2:
		_arms[i].rotation.z = lerpf(_arms[i].rotation.z, arms[i], ease_in)
		_elbows[i].rotation.z = lerpf(_elbows[i].rotation.z, bend[i], ease_in)
		# Hands above his big head: the arms go around it, and straight arms become longer to reach.
		var above := smoothstep(1.9, 2.4, _arms[i].rotation.z)
		_arms[i].position.z = (i * 2 - 1) * (ARM_SIDE + 0.07 * above)
		_arms[i].scale.y = 1.0 + 0.4 * above * smoothstep(0.6, 0.1, _elbows[i].rotation.z)
		_legs[i].rotation.z = lerpf(_legs[i].rotation.z, legs[i], leg_ease)
		_knees[i].rotation.z = lerpf(_knees[i].rotation.z, knees[i], leg_ease)
		_feet[i].rotation.z = lerpf(_feet[i].rotation.z, feet[i], leg_ease)
	position.y = lerpf(position.y, hop, leg_ease)


## The angles of his hip, knee and ankle for one moment of a step. A foot on the floor goes back
## exactly as fast as he goes forward, so it stays in its place.
func _step(turn: float, down: float, open: float, lift: float) -> Vector3:
	var part := fposmod(turn / TAU, 1.0)
	var foot := Vector2(open * (1.0 - 2.0 * part / down), -_hips)
	var toe := 0.0
	if part > down:  # In the air.
		part = (part - down) / (1.0 - down)
		foot = Vector2(-open * cos(part * PI), -_hips + lift * sin(part * PI))
		toe = -1.5 * lift * sin(part * TAU)
	var far := clampf(foot.length(), 0.06, KNEE + SHIN - 0.0005)
	var hip := atan2(foot.x, -foot.y) + acos((KNEE * KNEE + far * far - SHIN * SHIN) / (2.0 * KNEE * far))
	var knee := acos((KNEE * KNEE + SHIN * SHIN - far * far) / (2.0 * KNEE * SHIN)) - PI
	return Vector3(hip, knee, toe - hip - knee)


## In the dark he looks behind him, lifts his shoulders and touches the wall.
## Near a lamp his shoulders go down.
func _habits(player: Player, speed: float, brave: float, delta: float) -> void:
	_look_time -= delta
	if _look_time < -1.1:
		_look_time = randf_range(4.5, 9.0)
		_in_dark = true
		for lamp: OmniLight3D in get_tree().get_nodes_in_group(&"lamps"):
			if lamp.visible and lamp.light_energy > 0.3 and lamp.global_position.distance_to(player.global_position) < lamp.omni_range:
				_in_dark = false
				break
	var free := act == &"" and player.control and player.state == Player.State.NORMAL and to_us == 0.0
	var afraid := free and _in_dark and Game.chapter != null and Game.chapter.mood
	_afraid = afraid and speed < 3.3
	var behind := 1.0 if afraid and _look_time < 0.0 and speed < 3.3 else 0.0
	var soft := 1.0 - exp(-6.0 * delta)
	_back = lerpf(_back, behind, soft)
	face.rotation.y = 2.0 * _back
	face.rotation.z = (lerpf(-0.08, 0.08, brave) if free else 0.0) + (0.45 if player.crouching else 0.0)
	for i in 2:
		_arms[i].position.y = lerpf(_arms[i].position.y, SHOULDER + (0.03 if afraid else 0.0), soft)
	var wall := afraid and speed > 0.3 and player.global_position.z < -0.6 and player.facing > 0.0
	for i in 2:
		var side := i * 2 - 1
		# Hands that come to his scarf or his face go to the middle.
		var away := -side * ARM_AWAY * cos(_arms[i].rotation.z) * (1.0 - clampf(_elbows[i].rotation.z - 0.9, 0.0, 1.0))
		_arms[i].rotation.x = lerpf(_arms[i].rotation.x, 1.0 if wall and i == 0 else away, soft)


## His face says what happens to him, without words.
func _feel(player: Player) -> void:
	var now := &"calm"
	if feeling != &"":
		now = feeling
	elif act in [&"sleep", &"lie", &"sun"]:
		now = &"asleep"
	elif act == &"kneel":
		now = &"pain"
	elif act in [&"no", &"hush"] or player.state == Player.State.JUMP_BACK or player.danger != 0.0:
		now = &"fear"
	elif player.shaking > 0.0:
		now = &"fear"
	elif act == &"look":
		now = &"confused"
	elif player.state in [Player.State.PUSH, Player.State.CLIMB]:
		now = &"angry"  # He works hard.
	elif float(Game.now.get("memory", 0.0)) >= 60.0:
		now = &"brave"
	face.feeling = now
