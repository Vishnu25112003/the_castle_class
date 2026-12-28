class_name PlayerModel
extends Node3D
## A plain block figure of Aran with simple movement. The real model comes in Phase 17.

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
var _walk := 0.0
var _tilt := 0.0
var _breath := 0.0
## For story scenes: &"lie", &"kneel" (holding his head), &"look" (at his hands), or empty.
var act := &""
## Story scenes: 1 turns him to us.
var to_us := 0.0
## Story scenes that move him themselves: how fast his legs walk.
var pretend := 0.0
## He sits while he does something with his hands.
var seated := false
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
	GreyBox.mesh(_upper, Vector3(0.3, 0.5, 0.2), Vector3(0.0, 0.25, 0.0), SHIRT, 0.03)
	GreyBox.mesh(_upper, Vector3(0.34, 0.12, 0.26), Vector3(0.0, 0.5, 0.0), SCARF, 0.25)
	GreyBox.mesh(_upper, Vector3(0.08, 0.3, 0.05), Vector3(-0.16, 0.33, 0.11), SCARF, 0.25)
	GreyBox.mesh(_upper, Vector3(0.23, 0.25, 0.23), Vector3(0.0, 0.69, 0.0), SKIN, 0.03)
	GreyBox.mesh(_upper, Vector3(0.26, 0.1, 0.26), Vector3(-0.02, 0.81, 0.0), HAIR)
	for side: float in [-1.0, 1.0]:
		_legs.append(_limb(self, Vector3(0.0, 0.75, side * 0.07), Vector3(0.12, 0.75, 0.11), TROUSERS, 0.12))
		_arms.append(_limb(_upper, Vector3(0.0, 0.46, side * 0.15), Vector3(0.09, 0.48, 0.09), SHIRT, 0.03))
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		part.layers = LAYER


func _limb(parent: Node3D, joint: Vector3, size: Vector3, color: Color, glow: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = joint
	parent.add_child(pivot)
	GreyBox.mesh(pivot, size, Vector3(0.0, -size.y * 0.5, 0.0), color, glow)
	return pivot


func pose(player: Player, delta: float) -> void:
	var flat := Vector3(player.velocity.x, 0.0, player.velocity.z)
	var speed := flat.length()
	var turn := 0.0 if player.facing > 0.0 else PI
	if player.state == Player.State.NORMAL and absf(flat.z) > absf(flat.x) and speed > 0.4:
		turn = signf(-flat.z) * PI * 0.5
	elif player.state == Player.State.CLIMB:
		turn = PI * 0.5
	turn = lerp_angle(turn, -PI * 0.5, to_us)
	rotation.y = lerp_angle(rotation.y, turn, 1.0 - exp((-16.0 if to_us == 0.0 else -5.0) * delta))

	speed = maxf(speed, pretend)
	_walk += speed * delta * 3.4
	var stride := clampf(speed / Player.RUN_SPEED, 0.0, 1.0) * 0.85
	var swing := sin(_walk) * stride
	var lean := -0.1 - 0.16 * stride
	var arms := Vector2(-swing, swing)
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
			hop = -0.32
		&"remote":
			legs = Vector2(1.5, 1.5)
			arms = Vector2(0.9, 1.5)
			lean = 0.12
			hop = -0.32
		&"sun":  # His face to the sky.
			arms = Vector2(-0.35, -0.35)
			lean = 0.2
		&"reach":
			arms = Vector2(0.1, 1.6)
		&"no":  # Hands in his hair. He shakes his head.
			arms = Vector2(2.7, 2.7)
			lean = -0.2
			no = 0.4 * sin(Time.get_ticks_msec() * 0.011)
		&"lie":
			tilt = -PI * 0.5
			hop = 0.12
		&"kneel":
			squash = 0.62
			lean = -0.5
			arms = Vector2(2.5, 2.5)
		&"stand":  # Standing in a boat, with no hands up.
			arms = Vector2(0.5, 0.3)
		&"sit":
			squash = 0.8
			arms = Vector2(0.7, 0.7)
		&"hush":  # Both hands over his mouth.
			arms = Vector2(2.15, 2.15)
			lean = 0.12
		&"look":
			arms = Vector2(1.5, 1.3)
			lean = -0.3
	if seated:
		legs = Vector2(1.5, 1.5)
		hop = -0.32
	_tilt = lerpf(_tilt, tilt, 1.0 - exp(-5.0 * delta))
	rotation.z = _tilt
	if player.shaking > 0.0:  # Fast breath and shaking hands.
		_breath += delta
		var fear := minf(player.shaking / 3.0, 1.0)
		lean -= (0.06 + 0.05 * sin(_breath * 15.0)) * fear
		arms += Vector2(sin(_breath * 61.0), sin(_breath * 53.0)) * 0.14 * fear
	var ease_in := 1.0 - exp(-22.0 * delta)
	position.y = hop
	scale.y = lerpf(scale.y, squash, ease_in)
	_upper.rotation.z = lerpf(_upper.rotation.z, lean, ease_in)
	_upper.rotation.y = no
	for i in 2:
		_arms[i].rotation.z = lerpf(_arms[i].rotation.z, arms[i], ease_in)
		_legs[i].rotation.z = lerpf(_legs[i].rotation.z, legs[i], ease_in)
