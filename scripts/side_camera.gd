class_name SideCamera
extends Camera3D
## Looks into the room from the side, like a toy house with no front wall.

const LOOK_AHEAD := 0.9
const FOLLOW := 4.5
const FOLLOW_UP := 3.0
const TURN := 1.8

@export var target: Player
@export var distance := 9.0
@export var height := 2.2

## Story scenes: 0 is the normal distance, and 1 is close to Aran's face.
var close := 0.0
## Horror attacks: 1 brings the camera near very quickly.
var rush := 0.0
## Story scenes: degrees to walk slowly around Aran, as if somebody is there.
var around := 0.0
## Story scenes: 1 is very close to his eyes, also when he lies on the floor.
var eye := 0.0

var _near := 0.0
var _eye := 0.0
var _zones: Array[CameraZone] = []
var _focus := Vector3.ZERO
var _distance := 9.0
var _height := 2.2
var _yaw := 0.0
var _hidden: Array[GeometryInstance3D] = []


func _ready() -> void:
	add_to_group("side_camera")
	fov = 42.0
	jump_to_target()


func enter_zone(zone: CameraZone) -> void:
	_zones.append(zone)


func leave_zone(zone: CameraZone) -> void:
	_zones.erase(zone)


func jump_to_target() -> void:
	_distance = distance
	_height = height
	_near = close
	_eye = eye
	if target:
		_focus = target.global_position
		_place()
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if not target:
		return
	var zone: CameraZone = _zones.back() if not _zones.is_empty() else null
	var turn := 1.0 - exp(-TURN * delta)
	_distance = lerpf(_distance, zone.distance if zone else distance, turn)
	_height = lerpf(_height, zone.height if zone else height, turn)
	_yaw = lerpf(_yaw, deg_to_rad(zone.yaw) if zone else 0.0, turn)

	var place := target.global_position
	# Do not look ahead during a jump back, or the danger would leave the screen.
	var ahead := 0.0
	if rush > 0.0:
		ahead = target.danger * 1.1  # Aran and the attacker share the screen.
	elif target.state != Player.State.JUMP_BACK:
		ahead = target.facing * LOOK_AHEAD * (1.0 - _near)  # Close scenes keep his face in the middle.
	var side := 1.0 - exp(-FOLLOW * (3.0 if rush > 0.0 else 1.0) * delta)
	_focus.x = lerpf(_focus.x, place.x + ahead, side)
	_focus.z = lerpf(_focus.z, place.z * 0.4, side)
	_focus.y = lerpf(_focus.y, place.y, 1.0 - exp(-FOLLOW_UP * delta))
	# Scenes move slowly and never cut. Attacks are sudden.
	if rush > 0.0:
		_near = lerpf(_near, (0.3 if Settings.read("less_motion") else 0.62) * rush, 1.0 - exp(-14.0 * delta))
	else:
		_near = lerpf(_near, close, 1.0 - exp(-1.6 * delta))
	_eye = lerpf(_eye, eye, 1.0 - exp(-1.6 * delta))
	_place()
	_open_walls()


## Story scenes near him look at his real face. 0 is not at all.
func face_part() -> float:
	if rush > 0.0 or Game.chapter == null or not Game.chapter.story.playing:
		return 0.0
	return smoothstep(0.55, 0.97, _near)


func _place() -> void:
	var look := _focus + Vector3.UP * 1.3
	var offset := Vector3(0.0, lerpf(_height - 1.3, 0.1, _near), lerpf(_distance, 2.6, _near)).rotated(Vector3.UP, _yaw + deg_to_rad(around))
	var part := face_part()
	if part > 0.0 and target.model.face.is_inside_tree():
		var face := target.model.face.global_position
		look = look.lerp(face + Vector3(0.0, -0.12, 0.0), part)
		offset = offset.lerp(offset.normalized() * 1.5, part)
		if _eye > 0.001:  # In front of his eyes, and a little on our side.
			look = look.lerp(face, _eye)
			offset = offset.lerp((target.model.face.global_basis.x.normalized() + Vector3(0, 0, 0.75)).normalized() * 0.62, _eye)
	global_position = look + offset
	if part > 0.0:  # He may lie on the floor. Never look from under it.
		global_position.y = maxf(global_position.y, lerpf(global_position.y, target.global_position.y + 0.3, part))
	look_at(look)


## A wall between the camera and Aran disappears, but its shadow stays.
func _open_walls() -> void:
	var now: Array[GeometryInstance3D] = []
	var space := get_world_3d().direct_space_state
	for part: float in [0.2, 0.9, 1.5]:
		var skip: Array[RID] = [target.get_rid()]
		for i in 4:
			var query := PhysicsRayQueryParameters3D.create(global_position,
					target.global_position + Vector3.UP * part, Layers.WORLD, skip)
			var hit := space.intersect_ray(query)
			if hit.is_empty():
				break
			skip.append(hit.rid)
			for child in (hit.collider as Node).get_children():
				if child is GeometryInstance3D and not now.has(child):
					now.append(child)
	for visual in _hidden:
		if is_instance_valid(visual) and not now.has(visual):
			visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for visual in now:
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	_hidden = now
