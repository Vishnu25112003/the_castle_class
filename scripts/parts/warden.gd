class_name Warden
extends Node3D
## The Warden walks behind the beds and counts. He sees what his lantern lights,
## and the circle of light on the floor is exactly as wide as his sight.

signal finished

const SEE := 3.6
const HEAR := 7.5
const GRACE := 0.7

## Asked for the player's place: true when he is under something.
var is_covered := Callable()
## Asked at every stop. Returns how many seconds he stays.
var at_stop := Callable()
var speed := 4.0
## In the washroom he half sleeps. There he only hears steps.
var only_ears := false
## True while something louder than steps is running.
var is_noisy := Callable()
var away := true
## Scripted moments, such as the end of the chase.
var blind := false
var seen := 0.0

var _route: Array[float] = []
var _next := 0
var _wait := 0.0
var _step := 0.0
var _visual := GreyMonsters.warden()
var _pool := SpotLight3D.new()
var _glow := OmniLight3D.new()
var _sign := Label3D.new()


func _ready() -> void:
	add_child(_visual)
	_pool.position = Vector3(0, 7.5, 3.2)
	_pool.rotation.x = -PI * 0.5
	_pool.spot_range = 11.0
	_pool.spot_angle = rad_to_deg(atan2(SEE, 7.5))
	_pool.spot_angle_attenuation = 0.3
	_pool.spot_attenuation = 0.4
	_pool.light_energy = 3.6
	_pool.light_color = Color(1.0, 0.76, 0.36)
	add_child(_pool)
	_glow.position = Vector3(0, 3.2, 1.6)
	_glow.omni_range = 5.5
	_glow.light_energy = 1.2
	_glow.light_color = _pool.light_color
	add_child(_glow)
	_sign.font_size = 160
	_sign.pixel_size = 0.006
	_sign.position.y = 6.8
	_sign.modulate = Style.WARM
	add_child(_sign)
	visible = false


func walk(route: Array[float], new_speed: float) -> void:
	_route = route
	_next = 1
	_wait = 0.0
	speed = new_speed
	global_position.x = route[0]
	reset_physics_interpolation()
	away = false
	visible = true
	seen = 0.0


func leave() -> void:
	away = true
	visible = false
	_route = []
	say("")


func say(words: String) -> void:
	_sign.text = words


func roar() -> void:
	Sounds.play(&"scream", -8.0)
	Sounds.play(&"step", 4.0)


func step_to(x: float, delta: float) -> bool:
	var gap := x - global_position.x
	if absf(gap) < 0.03:
		return true
	global_position.x = move_toward(global_position.x, x, speed * delta)
	_visual.rotation.y = lerp_angle(_visual.rotation.y, 0.0 if gap > 0.0 else PI, minf(1.0, 8.0 * delta))
	var before := _step
	_step += speed * delta / 2.2
	if floori(_step) != floori(before):
		var far := absf(Game.chapter.player.global_position.x - global_position.x)
		Sounds.play(&"step", clampf(-0.7 * far, -18.0, 0.0))
	for side in 2:
		_visual.get_node("Foot%d" % side).position.y = maxf(0.0, sin((_step + side) * PI)) * 0.5
	return false


func _physics_process(delta: float) -> void:
	if away or Game.chapter == null or Game.busy or Loader.busy or Game.chapter.story.playing:
		return
	if not _route.is_empty():
		_wait -= delta
		if _wait <= 0.0 and step_to(_route[_next], delta):
			_wait = at_stop.call(_next) if at_stop.is_valid() else 0.0
			_next += 1
			if _next >= _route.size():
				_route = []
				finished.emit()
	_notice(Game.chapter.player, delta)


func _notice(player: Player, delta: float) -> void:
	seen = seen + delta if not blind and notices(player) else maxf(0.0, seen - 2.0 * delta)
	_glow.light_color = Color(1.0, 0.76, 0.36).lerp(Color(1.0, 0.2, 0.1), minf(1.0, seen / GRACE))
	if seen > GRACE:
		seen = 0.0
		roar()
		Game.caught()


func notices(player: Player) -> bool:
	if not player.control or player.hidden or player.danger != 0.0 or player.state == Player.State.JUMP_BACK \
			or absf(player.global_position.y - global_position.y) > 5.0:
		return false
	var gap := absf(player.global_position.x - global_position.x)
	if only_ears:
		var steps := Vector2(player.velocity.x, player.velocity.z).length() > 0.6 and not player.crouching
		return gap < HEAR and steps and not is_noisy.call()
	return gap < SEE and not is_covered.call(player)
