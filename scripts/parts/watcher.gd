class_name Watcher
extends Node3D
## One big eye and a clock for a neck. It looks left, centre, right, centre, and
## its head moves on every fourth tick. It sees movement, and a burning torch.

signal saw_him
signal turned

const TICK := 0.8
const ORDER := [0, 1, 2, 1]
const SEEN_SECONDS := 0.35

## Where each part of the hall ends: left, centre and right.
@export var edges: Array[float] = [0.0, 17.0, 33.0, 58.0]
## To the right of this it sometimes turns one tick early, after a click.
@export var early_from := INF

var active := true:
	set(value):
		active = value
		visible = value
		_pool.visible = value
var step := 0
var ticks := 0

var _time := 0.0
var _seen := 0.0
var _started := false
var _early := false
var _aim := 0.0
var _visual := Creatures.watcher()
var _spot := SpotLight3D.new()
var _sign := MeshInstance3D.new()
## The part of the hall he looks at is clearly lit, so being seen is always fair.
var _pool := SpotLight3D.new()


func _ready() -> void:
	add_child(_visual)
	_spot.light_color = Color(0.9, 0.95, 1.0)
	_spot.light_energy = 14.0
	_spot.spot_range = 75.0
	_spot.spot_attenuation = 0.4
	_spot.shadow_enabled = true
	add_child(_spot)
	_pool.light_color = _spot.light_color
	_pool.light_energy = 7.0
	_pool.spot_range = 24.0
	_pool.spot_attenuation = 0.3
	_pool.spot_angle_attenuation = 0.35
	add_child(_pool)
	_pool.top_level = true
	_sign = GreyBox.mesh(self, Vector3(0.1, 0.35, 2.4), Vector3(-0.1, 2.2, 0), Color(1, 0.25, 0.1), 2.5)
	_sign.visible = false
	_aim = _middle(ORDER[step])
	_point()


func _middle(part: int) -> float:
	return (edges[part] + edges[part + 1]) * 0.5


func looks_at() -> int:
	return ORDER[step]


func part_of(x: float) -> int:
	return 0 if x < edges[1] else (1 if x < edges[2] else 2)


func _point() -> void:
	_spot.look_at(Vector3(_aim, 0.8, 0.3))
	var goal := Vector3(_aim, 0.0, 0.0)
	_pool.look_at_from_position(goal + Vector3(0, 13.0, 0.01), goal)
	var wide := (edges[looks_at() + 1] - edges[looks_at()]) * 0.5
	_pool.spot_angle = lerpf(_pool.spot_angle, rad_to_deg(atan2(wide, 13.0)), 0.15)
	var part := looks_at()
	var near := global_position.x - edges[part + 1]
	var far := global_position.x - edges[part]
	var spread := absf(atan2(global_position.y, maxf(near, 0.5)) - atan2(global_position.y, far)) * 0.5
	_spot.spot_angle = clampf(rad_to_deg(spread) + 1.5, 4.0, 35.0)
	_visual.get_node("Head").rotation.y = [-0.25, 0.0, 0.25][part]


func _physics_process(delta: float) -> void:
	if not active or Game.chapter == null or Game.busy or Loader.busy or Game.chapter.story.playing:
		return
	if not _started:  # He never begins by looking at the place where Aran wakes up.
		_started = true
		var here := part_of(Game.chapter.player.global_position.x)
		step = [3, 0, 1][here]  # The next turn is his part.
		if not Game.now["place"].is_empty():
			ticks = -4  # After a restart it comes later, so he can look around first.
	_time += delta
	if _time >= TICK:
		_time -= TICK
		_tick()
	_aim = lerpf(_aim, _middle(looks_at()), 1.0 - exp(-9.0 * delta))
	_point()
	_seen = _seen + delta if sees(Game.chapter.player) else 0.0
	if _seen > SEEN_SECONDS:
		_seen = 0.0
		Sounds.play(&"watcher_breath", 2.0)
		saw_him.emit()
		Game.caught()


func _tick() -> void:
	ticks += 1
	Sounds.play(&"tick", -9.0 if ticks < 4 else -3.0)
	var player := Game.chapter.player
	if ticks == 1:
		_early = player.global_position.x > early_from and randf() < 0.5
	if ticks == 2 and _early:  # The warning: a click, and a red line over the eye.
		Sounds.play(&"click")
		_sign.visible = true
	if ticks >= (3 if _early else 4):
		ticks = 0
		_early = false
		_sign.visible = false
		step = (step + 1) % ORDER.size()
		turned.emit()


func sees(player: Player) -> bool:
	if not player.control or player.hidden or part_of(player.global_position.x) != looks_at() \
			or player.global_position.x > edges[3] or player.global_position.x < edges[0]:
		return false
	# A horror attack is never made unfair by the eye.
	if player.danger != 0.0 or Sounds.silent or player.is_waking() or player.state == Player.State.JUMP_BACK:
		return false
	var moving := Vector2(player.velocity.x, player.velocity.z).length() > 0.5 or absf(player.velocity.y) > 1.5
	return (moving or player.torch.is_on) and not is_covered(player)


func is_covered(player: Player) -> bool:
	for height: float in ([0.3, 0.75] if player.crouching else [0.5, 1.35]):
		var query := PhysicsRayQueryParameters3D.create(global_position,
				player.global_position + Vector3.UP * height, Layers.SOLID, [player.get_rid()])
		if get_world_3d().direct_space_state.intersect_ray(query).is_empty():
			return false
	return true
