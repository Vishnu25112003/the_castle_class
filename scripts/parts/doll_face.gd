class_name DollFace
extends Face
## Aran's head. The scarf hides his mouth, so only his eyes and the way he
## holds his head show what he feels.

## How he holds his head: plus is up.
const HOLD := {&"sad": -0.22, &"pain": -0.3, &"fear": -0.1, &"asleep": 0.0, &"hopeful": 0.1, &"happy": 0.06, &"laugh": 0.12, &"brave": 0.06}

var _head := Node3D.new()
var _places: Array[Vector3] = []


## `middle` is where the head stands in the whole puppet.
static func of(head: Node3D, hair: Node3D, left: Node3D, right: Node3D, middle: Vector3) -> DollFace:
	var doll := DollFace.new()
	doll.called(&"aran")
	doll.add_child(doll._head)
	for part: Node3D in [head, hair, left, right]:
		part.position -= middle
		doll._head.add_child(part)
	for eye: Node3D in [left, right]:
		doll._eyes.append(eye)
		doll._places.append(eye.position)
		var side := signf(eye.position.z)
		doll._drops.append(ball(doll._head, Vector3(0.012, 0.026, 0.012), Vector3(0.140, 0, side * 0.084), Color(0.75, 0.88, 1.0), 0.5))
		doll._sweat.append(ball(doll._head, Vector3(0.010, 0.018, 0.010), Vector3(0.112, -0.03, side * 0.108), Color(0.8, 0.9, 1.0), 0.4))
	return doll


func _process(delta: float) -> void:
	var soft := 1.0 - exp(-9.0 * delta)
	_now[2] = lerpf(_now[2], FEELINGS[feeling][2], soft)
	var afraid := feeling == &"fear"
	_blink -= delta
	if _blink < 0.0:
		_blink = randf_range(0.7, 1.8) if afraid else randf_range(1.6, 4.6)
	_glance -= delta
	if _glance < 0.0:
		_glance = randf_range(0.2, 0.7) if afraid else randf_range(0.8, 2.8)
		_eye_goal = gaze + Vector2(randf_range(-0.3, 0.3), randf_range(-1.0, 1.0)) * (0.7 if blinks else 0.0)
	_talking -= delta
	_shaking -= delta
	var now := Time.get_ticks_msec() * 0.001
	var open: float = clampf(_now[2], 0.0, 1.15) * (0.05 if _blink < 0.13 and blinks else 1.0)
	for i in 2:
		_eyes[i].scale.y = maxf(open, 0.07)
		_eyes[i].position = _eyes[i].position.lerp(_places[i] + Vector3(0, _eye_goal.x * 0.005, _eye_goal.y * 0.006), soft)
		_drops[i].visible = tears
		_drops[i].position.y = -0.055 - 0.04 * fmod(now * 0.6 + i * 0.45, 1.0)
		_sweat[i].visible = sweat
	var nod := 0.035 * sin(now * 7.0) * (0.6 + 0.4 * sin(now * 2.9)) if _talking > 0.0 else 0.0
	_head.rotation.z = lerpf(_head.rotation.z, HOLD.get(feeling, 0.0) + nod, soft)
	_head.rotation.x = 0.018 * sin(now * 43.0) if afraid or _shaking > 0.0 else 0.0
