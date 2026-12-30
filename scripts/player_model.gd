class_name PlayerModel
extends Node3D
## Aran: thin, white shirt, dark trousers, red scarf and a face that shows what he feels.

## Aran is on his own picture layer.
const LAYER := 2
const SHIRT := Color(0.8, 0.81, 0.84)
const TROUSERS := Color(0.13, 0.14, 0.2)
const SKIN := Color(0.66, 0.48, 0.36)
const HAIR := Color(0.07, 0.06, 0.06)
const SCARF := Color(0.8, 0.07, 0.08)

var _upper := Node3D.new()
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _elbows: Array[Node3D] = []
var _scarf := Node3D.new()
var _walk := 0.0
var _tilt := 0.0
var _breath := 0.0
var _in_dark := false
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

	add_child(_upper)
	_upper.position.y = 0.75
	# A thin body in a loose school shirt.
	Face.shirt(_upper, -0.03, 0.42, 0.31, SHIRT)
	SchoolThings.round_bar(_upper, Vector3(0, -0.06, 0), Vector3(0, 0.0, 0), 0.115, TROUSERS, 0.12)
	for i in 3:
		Face.ball(_upper, Vector3.ONE * 0.018, Vector3(0.115, 0.1 + i * 0.1, 0), Color(0.5, 0.5, 0.52))
	for i in 3:  # The red scarf goes around his neck two times.
		Face.ball(_upper, Vector3(0.27 - i * 0.03, 0.085, 0.27 - i * 0.03), Vector3(0.004 * i, 0.47 + i * 0.037, 0), SCARF, 0.25)
	for i in 4:
		var end := GreyBox.mesh(_scarf, Vector3(0.035, 0.11, 0.085 - i * 0.006), Vector3(-0.012 * i, -0.05 - i * 0.1, 0), SCARF, 0.25)
		end.rotation.z = 0.06 * (i % 2)
	_scarf.position = Vector3(-0.1, 0.49, 0.09)
	_upper.add_child(_scarf)
	face = Face.make(SKIN, &"short", HAIR, &"aran", 0.16)
	face.position = Vector3(0.01, 0.69, 0)
	_upper.add_child(face)
	for side: float in [-1.0, 1.0]:
		_legs.append(_limb(self, Vector3(0.0, 0.75, side * 0.07), Vector3(0.12, 0.75, 0.11), TROUSERS, 0.12))
		_arms.append(_limb(_upper, Vector3(0.0, 0.46, side * 0.15), Vector3(0.09, 0.48, 0.09), SHIRT, 0.03))
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		part.layers = LAYER
	Joiner.join(self)


func _limb(parent: Node3D, joint: Vector3, size: Vector3, color: Color, glow: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = joint
	parent.add_child(pivot)
	var foot := parent == self
	var thick := size.x * 0.5
	if not foot:
		_elbows.append(arm(pivot, size.y, thick, color, SKIN, glow))
		return pivot
	SchoolThings.round_bar(pivot, Vector3(0, -size.y + 0.05, 0), Vector3.ZERO, thick * 0.78, color, thick * 1.05, glow)
	Face.ball(pivot, Vector3.ONE * thick * 2.1, Vector3.ZERO, color, glow)
	Face.ball(pivot, Vector3(0.2, 0.09, 0.1), Vector3(0.035, -size.y + 0.045, 0), Color(0.06, 0.05, 0.05), glow)
	return pivot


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
	_walk += speed * delta * 3.4
	var stride := clampf(speed / Player.RUN_SPEED, 0.0, 1.0) * 0.85
	var swing := sin(_walk) * stride
	# His back is bent at first. The more he remembers, the straighter he stands.
	var brave := clampf(float(Game.now.get("memory", 0.0)) / 100.0, 0.0, 1.0)
	var lean := -0.17 + 0.15 * brave - 0.16 * stride
	var arms := Vector2(-swing, swing)
	var bend := Vector2.ONE * (0.12 + 0.9 * stride)
	var legs := Vector2(swing, -swing)
	var hop := 0.0
	var squash := 1.0
	match player.state:
		Player.State.JUMP_BACK:
			var part := clampf(player.state_time() / Player.JUMP_BACK_TIME, 0.0, 1.0)
			hop = sin(part * PI) * 0.22
			lean = 0.3
			arms = Vector2(1.4, 1.7)
			legs = Vector2(0.6, 0.2)
		Player.State.LEDGE:
			arms = Vector2(2.4, 2.4)
		Player.State.CLIMB:
			var pull := sin(player.global_position.y * 5.0) * 0.4
			arms = Vector2(2.6 + pull, 2.6 - pull)
			legs = Vector2(0.4 + pull, 0.4 - pull)
			lean = 0.0
		Player.State.SWING:
			arms = Vector2(3.0, 3.0)
			lean = 0.0
			legs = Vector2(0.3, 0.1)
		Player.State.HELD:
			arms = Vector2(2.7, 2.7) if not player.hidden else Vector2(0.4, 0.4)
		Player.State.PUSH:
			arms = Vector2(1.4, 1.4)
			lean = -0.35
		_:
			if not player.is_on_floor():
				legs = Vector2(0.5, -0.4)
				arms = Vector2(0.9, 0.5)
			elif player.carried:
				arms = Vector2(1.3, 1.3)
	if player.state in [Player.State.LEDGE, Player.State.CLIMB, Player.State.SWING, Player.State.HELD, Player.State.PUSH] or player.carried:
		bend = Vector2.ZERO
	if player.crouching:
		squash = Player.CROUCH_HEIGHT / Player.STAND_HEIGHT
		lean -= 0.25
	var tilt := 0.0
	var no := 0.0
	match act:
		&"sleep":  # On his back.
			tilt = PI * 0.5
			hop = 0.12
			lean = 0.0
		&"chair":
			legs = Vector2(1.5, 1.5)
			arms = Vector2(0.9, 0.9)
			lean = 0.12
			hop = seat - 0.75
		&"remote":
			legs = Vector2(1.5, 1.5)
			arms = Vector2(0.9, 1.5)
			bend = Vector2(0.4, 0.1)
			lean = 0.12
			hop = seat - 0.75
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
			squash = 0.62
			lean = -0.5
			arms = Vector2(2.3, 2.3)
			bend = Vector2(1.5, 1.5)
		&"care":
			squash = 0.62
			lean = -0.4
			arms = Vector2(0.75, 0.7)
			bend = Vector2(1.6, 1.5 + 0.2 * sin(Time.get_ticks_msec() * 0.004))
		&"face":  # As if it is new to him.
			arms = Vector2(1.6, 1.6 + 0.08 * sin(Time.get_ticks_msec() * 0.003))
			bend = Vector2(2.1, 2.1)
			lean = -0.1
		&"bed":
			arms = Vector2(-0.5, 0.35 + 0.2 * sin(Time.get_ticks_msec() * 0.004))
			bend = Vector2(0.1, 0.1)
		&"stand":  # Standing in a boat, with no hands up.
			arms = Vector2(0.5, 0.3)
		&"sit":
			squash = 0.8
			arms = Vector2(0.7, 0.7)
			bend = Vector2(0.6, 0.6)
		&"hush":  # Both hands over his mouth.
			arms = Vector2(1.25, 1.25)
			bend = Vector2(2.15, 2.15)
			lean = 0.12
		&"look":
			arms = Vector2(0.8, 0.7)
			bend = Vector2(1.75, 1.65)
			lean = -0.3
	if seated:
		legs = Vector2(1.5, 1.5)
		hop = seat - 0.75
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
	var ease_in := 1.0 - exp(-22.0 * delta)
	_habits(player, speed, brave, delta)
	position.y = hop
	scale.y = lerpf(scale.y, squash, ease_in)
	_upper.rotation.z = lerpf(_upper.rotation.z, lean, ease_in)
	_upper.rotation.y = no
	for i in 2:
		_arms[i].rotation.z = lerpf(_arms[i].rotation.z, arms[i], ease_in)
		_elbows[i].rotation.z = lerpf(_elbows[i].rotation.z, bend[i], ease_in)
		_legs[i].rotation.z = lerpf(_legs[i].rotation.z, legs[i], ease_in)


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
	var behind := 1.0 if afraid and _look_time < 0.0 and speed < 3.3 else 0.0
	var soft := 1.0 - exp(-6.0 * delta)
	_back = lerpf(_back, behind, soft)
	face.rotation.y = 2.0 * _back
	face.rotation.z = lerpf(-0.08, 0.08, brave) if free else 0.0
	for i in 2:
		_arms[i].position.y = lerpf(_arms[i].position.y, 0.485 if afraid else 0.455, soft)
	var wall := afraid and speed > 0.3 and player.global_position.z < -0.6 and player.facing > 0.0
	_arms[0].rotation.x = lerpf(_arms[0].rotation.x, 1.0 if wall else 0.0, soft)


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
