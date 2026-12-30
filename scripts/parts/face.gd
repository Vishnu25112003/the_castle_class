class_name Face
extends Node3D
## One head for every person: moving eyes, eyebrows, eyelids and a mouth. It
## looks along +x. The middle of the head is at the origin.

## [eyebrow height, eyebrow angle (plus is afraid, minus is angry), eye opening, mouth width, mouth opening, mouth curve]
const FEELINGS := {
	&"calm": [0.0, 0.0, 0.85, 1.0, 0.0, 0.0],
	&"fear": [0.014, 0.45, 1.25, 0.75, 0.55, -0.4],
	&"surprise": [0.024, 0.1, 1.35, 0.55, 0.9, 0.0],
	&"pain": [-0.012, 0.5, 0.08, 1.1, 0.35, -0.7],
	&"sad": [0.004, 0.55, 0.6, 0.8, 0.05, -0.8],
	&"happy": [0.008, 0.05, 0.7, 1.35, 0.15, 1.0],
	&"laugh": [0.012, 0.0, 0.25, 1.45, 0.8, 1.0],
	&"angry": [-0.012, -0.45, 0.75, 1.0, 0.1, -0.5],
	&"confused": [-0.004, -0.2, 1.05, 0.7, 0.3, -0.1],
	&"hopeful": [0.018, 0.15, 1.0, 1.05, 0.05, 0.6],
	&"brave": [-0.006, -0.22, 0.8, 0.95, 0.0, 0.0],
	&"asleep": [0.0, 0.0, 0.0, 0.9, 0.0, 0.0],
}

var feeling := &"calm"
var tears := false
## Wet from a bad dream.
var sweat := false
## Where the eyes look: x is up, and y is to his left.
var gaze := Vector2.ZERO
var blinks := true
## How much the mouth moves in words. Mr. Kael's face hardly moves.
var moves := 1.0
## A little light of its own, so a face can be read in the dark.
var warmth := 0.0

var _eyes: Array[Node3D] = []
var _pupils: Array[MeshInstance3D] = []
var _brows: Array[MeshInstance3D] = []
var _mouth: Array[MeshInstance3D] = []
var _drops: Array[MeshInstance3D] = []
var _sweat: Array[MeshInstance3D] = []
var _now: Array = FEELINGS[&"calm"].duplicate()
var _blink := randf() * 4.0
var _glance := 0.0
var _eye_goal := Vector2.ZERO
var _talking := 0.0
var _shaking := 0.0


static func ball(parent: Node, size: Vector3, place: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 20
	sphere.rings = 10
	var visual := MeshInstance3D.new()
	visual.mesh = sphere
	visual.scale = size
	visual.position = place
	visual.material_override = GreyBox.material(color, glow)
	parent.add_child(visual)
	return visual


## A body in cloth: wide shoulders that become one piece with the shirt.
static func shirt(parent: Node3D, bottom: float, top: float, wide: float, color: Color) -> void:
	var chest := ball(parent, Vector3(wide * 0.66, 0.2, wide), Vector3(0, top, 0), color)
	GreyBox.dress(chest.material_override, Vector3.ONE, &"paint")
	SchoolThings.round_bar(parent, Vector3(0, bottom, 0), Vector3(0, top, 0), wide * 0.36, color, wide * 0.33).scale.z = 1.45


## `hair` is &"short", &"long", &"cap" or &"none". `who` is the name in the story scenes.
static func make(skin: Color, hair: StringName, hair_color: Color, who := &"", own_light := 0.0) -> Face:
	var face := Face.new()
	face.warmth = own_light
	face.called(who)
	face._build(skin, hair, hair_color)
	return face


## The mouth moves when this person speaks in a story scene.
func called(who: StringName) -> void:
	if who != &"":
		add_to_group("face_" + who)


func talk(seconds: float) -> void:
	_talking = seconds


## Mr. Kael's mouth shakes for a moment when somebody says the name Arjun.
func tremble(seconds: float) -> void:
	_shaking = seconds


## One feeling that never changes, and eyes that never close.
func stop(only: StringName) -> void:
	feeling = only
	_now = FEELINGS[only].duplicate()
	blinks = false
	gaze = Vector2.ZERO
	_eye_goal = Vector2.ZERO


func _build(skin: Color, hair: StringName, hair_color: Color) -> void:
	ball(self, Vector3(0.25, 0.27, 0.24), Vector3.ZERO, skin, warmth)
	ball(self, Vector3(0.19, 0.15, 0.17), Vector3(0.025, -0.075, 0), skin, warmth)  # Chin and cheeks.
	ball(self, Vector3(0.035, 0.045, 0.034), Vector3(0.128, -0.022, 0), skin.lightened(0.04), warmth)
	for side: float in [-1.0, 1.0]:
		ball(self, Vector3(0.05, 0.07, 0.025), Vector3(-0.005, -0.015, side * 0.12), skin.darkened(0.06), warmth)
		var eye := Node3D.new()
		eye.position = Vector3(0.106, 0.018, side * 0.048)
		eye.rotation.y = -side * 0.3
		ball(eye, Vector3(0.026, 0.044, 0.052), Vector3.ZERO, Color(0.92, 0.93, 0.95), 0.08)
		_pupils.append(ball(eye, Vector3(0.014, 0.026, 0.026), Vector3(0.0095, 0, 0), Color(0.05, 0.03, 0.02)))
		add_child(eye)
		_eyes.append(eye)
		var brow := GreyBox.mesh(self, Vector3(0.014, 0.012, 0.058), Vector3(0.119, 0.062, side * 0.05), hair_color)
		_brows.append(brow)
		var drop := ball(self, Vector3(0.012, 0.03, 0.012), Vector3(0.115, -0.04, side * 0.055), Color(0.75, 0.88, 1.0), 0.5)
		drop.visible = false
		_drops.append(drop)
	for place: Vector3 in [Vector3(0.121, 0.078, 0.03), Vector3(0.123, 0.084, -0.022), Vector3(0.098, 0.0, 0.092), Vector3(0.1, -0.03, -0.09)]:
		var wet := ball(self, Vector3(0.01, 0.017, 0.01), place, Color(0.8, 0.9, 1.0), 0.4)
		wet.visible = false
		_sweat.append(wet)
	for i in 3:
		_mouth.append(GreyBox.mesh(self, Vector3(0.012, 0.01, 0.024), Vector3(0.112, -0.085, (i - 1) * 0.02), Color(0.32, 0.12, 0.11)))
	if hair == &"none":
		return
	if hair == &"cap":
		ball(self, Vector3(0.29, 0.16, 0.28), Vector3(-0.005, 0.09, 0), hair_color)
		GreyBox.mesh(self, Vector3(0.13, 0.016, 0.2), Vector3(0.15, 0.062, 0), hair_color.darkened(0.3))
		return
	ball(self, Vector3(0.275, 0.2, 0.265), Vector3(-0.022, 0.062, 0), hair_color)
	ball(self, Vector3(0.16, 0.24, 0.25), Vector3(-0.07, 0.0, 0), hair_color)
	for i in 5:  # Untidy points over his forehead.
		var tuft := GreyBox.mesh(self, Vector3(0.05, 0.022, 0.045), Vector3(0.09, 0.115 - 0.012 * absi(i - 2), (i - 2) * 0.045), hair_color)
		tuft.rotation = Vector3(0.2 * (i - 2), 0, -0.75 - 0.12 * (i % 2))
	if hair == &"long":
		ball(self, Vector3(0.15, 0.46, 0.27), Vector3(-0.095, -0.12, 0), hair_color)
		for side: float in [-1.0, 1.0]:
			ball(self, Vector3(0.09, 0.34, 0.05), Vector3(0.015, -0.05, side * 0.125), hair_color)


func _process(delta: float) -> void:
	var soft := 1.0 - exp(-9.0 * delta)
	var goal: Array = FEELINGS[feeling]
	for i in _now.size():
		_now[i] = lerpf(_now[i], goal[i], soft)
	_blink -= delta
	if _blink < 0.0:
		_blink = randf_range(1.6, 4.6) if feeling != &"fear" else randf_range(0.7, 1.8)
	_glance -= delta
	if _glance < 0.0:
		_glance = randf_range(0.8, 2.8) if feeling != &"fear" else randf_range(0.2, 0.7)
		_eye_goal = gaze + Vector2(randf_range(-0.3, 0.3), randf_range(-1.0, 1.0)) * (0.7 if blinks else 0.0)
	var open: float = _now[2] * (0.05 if _blink < 0.13 and blinks else 1.0)
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		_eyes[i].scale.y = maxf(open, 0.07)
		_pupils[i].position = _pupils[i].position.lerp(Vector3(0.0095, _eye_goal.x * 0.008, _eye_goal.y * 0.011), soft)
		_brows[i].position.y = 0.062 + _now[0]
		_brows[i].rotation.x = side * _now[1]
		_drops[i].visible = tears
		if tears:
			_drops[i].position.y = -0.02 - 0.1 * fmod(Time.get_ticks_msec() * 0.0006 + i * 0.45, 1.0)
	for i in _sweat.size():
		_sweat[i].visible = sweat
	var wide: float = _now[4]
	_talking -= delta
	_shaking -= delta
	var now := Time.get_ticks_msec() * 0.001
	if _talking > 0.0:
		wide += moves * absf(sin(now * 10.5)) * (0.45 + 0.35 * sin(now * 3.7))
	var shake := 0.0035 * sin(now * 47.0) if _shaking > 0.0 or feeling == &"fear" else 0.0
	for i in 3:
		var side := float(i - 1)
		_mouth[i].position = Vector3(0.112 - 0.006 * absf(side), -0.085 + 0.011 * _now[5] * absf(side) + shake * (1.0 + side), side * 0.021 * _now[3])
		_mouth[i].scale = Vector3(1.0, 1.0 + 3.6 * wide * (1.0 - 0.45 * absf(side)), _now[3])
		_mouth[i].rotation.x = -side * 0.45 * _now[5]
